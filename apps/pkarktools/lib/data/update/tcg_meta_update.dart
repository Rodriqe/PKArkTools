import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../arca_session.dart' show arcaRepositoryProvider;
import '../tcg/tcg_meta.dart';
import 'anonymous_get.dart';
import 'app_update.dart' show UpdateStore;
import 'update_notice.dart' show RepositoryUpdateStore;

/// De dónde salen los datos que se están usando.
enum TcgOrigin { builtin, cache, downloaded }

@immutable
class TcgMetaStatus {
  const TcgMetaStatus({this.meta, this.origin = TcgOrigin.builtin, this.checkedAt, this.failed = false});

  /// Los datos en uso; null solo si ni la copia integrada ni la descargada valen.
  final TcgMeta? meta;
  final TcgOrigin origin;
  final DateTime? checkedAt;

  /// La última consulta falló (se sigue con lo que había).
  final bool failed;
}

/// Descarga `data/tcg/meta.json` (lo regenera `tcg-meta.yml` cada día) como
/// mucho una vez cada 24 h; la app lleva una copia (`assets/tcg/meta.json`) y
/// guarda la última descarga válida: sin conexión, o si la descarga viene rota,
/// sigue con la más reciente de las dos. Solo un GET anónimo: sin cabeceras
/// propias ni identificadores. La app nunca llama a Limitless ni a la API de
/// TCGdex para esto: solo a este archivo del repositorio.
class TcgMetaUpdater {
  TcgMetaUpdater({required this.store, Future<String> Function(Uri url)? fetch, Future<String> Function()? builtin, DateTime Function()? now})
    : _fetch = fetch ?? httpGet,
      _builtin = builtin ?? loadBuiltin,
      _now = now ?? DateTime.now;

  static final url = Uri.parse('https://raw.githubusercontent.com/Rodriqe/PKArkTools/main/data/tcg/meta.json');
  static const asset = 'assets/tcg/meta.json';
  static const interval = Duration(hours: 24);
  static const timeout = Duration(seconds: 20);
  static const maxBytes = 4 * 1024 * 1024;
  static const keyJson = 'tcgMetaJson';
  static const keyCheckedAt = 'tcgMetaCheckedAt';

  final UpdateStore store;
  final Future<String> Function(Uri url) _fetch;
  final Future<String> Function() _builtin;
  final DateTime Function() _now;

  static Future<String> loadBuiltin() => rootBundle.loadString(asset);

  static Future<String> httpGet(Uri url) => anonymousGet(url, maxBytes: maxBytes, timeout: timeout);

  TcgMeta? _valid(String? text) {
    if (text == null) return null;
    try {
      final m = TcgMeta.parse(text);
      return m.isEmpty ? null : m;
    } on TcgMetaException {
      return null;
    }
  }

  /// La copia guardada si es válida y más reciente que la integrada; si no, la integrada.
  Future<TcgMetaStatus> load() async {
    final checked = DateTime.tryParse(await store.read(keyCheckedAt) ?? '');
    TcgMeta? builtin;
    try {
      builtin = _valid(await _builtin());
    } catch (_) {}
    final cached = _valid(await store.read(keyJson));
    if (cached != null && (builtin == null || cached.generatedAt.isAfter(builtin.generatedAt))) {
      return TcgMetaStatus(meta: cached, origin: TcgOrigin.cache, checkedAt: checked);
    }
    return TcgMetaStatus(meta: builtin, checkedAt: checked);
  }

  bool due(TcgMetaStatus s) {
    final c = s.checkedAt;
    if (c == null) return true;
    final age = _now().difference(c);
    return age >= interval || age.isNegative;
  }

  /// Nunca lanza: si falla (sin red, JSON roto, vacío, de un esquema futuro o
  /// más viejo que lo que ya hay), devuelve lo que había con `failed`.
  Future<TcgMetaStatus> check(TcgMetaStatus current) async {
    final now = _now();
    await store.write(keyCheckedAt, now.toUtc().toIso8601String());
    final String text;
    try {
      text = await _fetch(url).timeout(timeout);
    } catch (_) {
      return TcgMetaStatus(meta: current.meta, origin: current.origin, checkedAt: now, failed: true);
    }
    final m = _valid(text);
    final cur = current.meta;
    if (m == null || (cur != null && m.generatedAt.isBefore(cur.generatedAt))) {
      return TcgMetaStatus(meta: cur, origin: current.origin, checkedAt: now, failed: m == null);
    }
    await store.write(keyJson, text);
    return TcgMetaStatus(meta: m, origin: TcgOrigin.downloaded, checkedAt: now);
  }
}

final tcgMetaUpdaterProvider = Provider<TcgMetaUpdater>(
  (ref) => TcgMetaUpdater(store: RepositoryUpdateStore(() => ref.read(arcaRepositoryProvider))),
);

class TcgMetaController extends AsyncNotifier<TcgMetaStatus> {
  TcgMetaUpdater get _u => ref.read(tcgMetaUpdaterProvider);

  @override
  Future<TcgMetaStatus> build() async {
    final s = await _u.load();
    if (_u.due(s)) unawaited(Future(refresh));
    return s;
  }

  Future<void> refresh() async {
    final cur = state.value ?? await future;
    final s = await _u.check(cur);
    if (ref.mounted) state = AsyncData(s);
  }
}

final tcgMetaProvider = AsyncNotifierProvider<TcgMetaController, TcgMetaStatus>(TcgMetaController.new);
