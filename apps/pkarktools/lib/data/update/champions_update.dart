import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pkcore/pkcore.dart';

import '../arca_session.dart' show arcaRepositoryProvider;
import 'anonymous_get.dart';
import 'app_update.dart' show UpdateStore;
import 'update_notice.dart' show RepositoryUpdateStore;

/// De dónde salen los datos del formato oficial que se están usando.
enum ChampionsOrigin { builtin, cache, downloaded }

/// Resultado de la última consulta.
enum ChampionsCheck { none, updated, upToDate, failed }

@immutable
class ChampionsStatus {
  const ChampionsStatus({
    required this.data,
    required this.origin,
    this.dexOrigin = ChampionsOrigin.builtin,
    this.checkedAt,
    this.check = ChampionsCheck.none,
    this.futureSchema,
  });

  final ChampionsData data;
  final ChampionsOrigin origin;

  /// De dónde salen los datos de combate (especies, movimientos, objetos).
  final ChampionsOrigin dexOrigin;

  /// Última vez que se consultó GitHub (con o sin éxito).
  final DateTime? checkedAt;
  final ChampionsCheck check;

  /// Hay datos con un `schemaVersion` que esta versión de la app no entiende:
  /// se ignoran y se sugiere actualizar la app.
  final int? futureSchema;

  ChampionsStatus copyWith({
    ChampionsData? data,
    ChampionsOrigin? origin,
    ChampionsOrigin? dexOrigin,
    DateTime? checkedAt,
    ChampionsCheck? check,
    int? Function()? futureSchema,
  }) => ChampionsStatus(
    data: data ?? this.data,
    origin: origin ?? this.origin,
    dexOrigin: dexOrigin ?? this.dexOrigin,
    checkedAt: checkedAt ?? this.checkedAt,
    check: check ?? this.check,
    futureSchema: futureSchema != null ? futureSchema() : this.futureSchema,
  );
}

/// Descarga del repositorio los datos del formato oficial que regenera cada
/// día `.github/workflows/champions-data.yml`, los guarda en el índice local
/// y, sin conexión, usa la última copia guardada o la que lleva la app.
///
/// Solo hace un GET anónimo: sin cabeceras propias ni identificadores (ni
/// siquiera la versión de la app en el User-Agent).
class ChampionsUpdater {
  ChampionsUpdater({required this.store, Future<String> Function(Uri url)? fetch, DateTime Function()? now})
    : _fetch = fetch ?? httpGet,
      _now = now ?? DateTime.now;

  static final url = Uri.parse(
    'https://raw.githubusercontent.com/Rodriqe/PKArkTools/main/data/champions/champions.json',
  );

  /// Como mucho una consulta automática cada 12 h.
  static const interval = Duration(hours: 12);
  static const timeout = Duration(seconds: 10);

  /// Un JSON de la regulación ocupa unos 7 KB.
  static const maxBytes = 512 * 1024;

  static const keyJson = 'championsJson';
  static const keyCheckedAt = 'championsCheckedAt';

  final UpdateStore store;
  final Future<String> Function(Uri url) _fetch;
  final DateTime Function() _now;

  /// La copia guardada si es válida y más reciente que la integrada; si no,
  /// la integrada.
  Future<ChampionsStatus> load() async {
    final checked = DateTime.tryParse(await store.read(keyCheckedAt) ?? '');
    final builtin = ChampionsData.builtin;
    final cached = await store.read(keyJson);
    if (cached != null) {
      try {
        final d = ChampionsData.parse(cached);
        if (d.isNewerThan(builtin)) {
          return ChampionsStatus(data: d, origin: ChampionsOrigin.cache, checkedAt: checked);
        }
      } on ChampionsDataException {
        // Una copia guardada que ya no vale se ignora.
      }
    }
    return ChampionsStatus(data: builtin, origin: ChampionsOrigin.builtin, checkedAt: checked);
  }

  /// ¿Toca consultar? (máximo una vez cada [interval]).
  bool due(ChampionsStatus s) {
    final c = s.checkedAt;
    if (c == null) return true;
    final age = _now().difference(c);
    return age >= interval || age.isNegative;
  }

  /// Consulta GitHub. Nunca lanza: si falla, devuelve [current] con
  /// [ChampionsCheck.failed].
  Future<ChampionsStatus> check(ChampionsStatus current) async {
    final now = _now();
    await store.write(keyCheckedAt, now.toUtc().toIso8601String());
    final String text;
    try {
      text = await _fetch(url).timeout(timeout);
    } catch (_) {
      return current.copyWith(checkedAt: now, check: ChampionsCheck.failed);
    }
    final ChampionsData d;
    try {
      d = ChampionsData.parse(text);
    } on ChampionsDataException catch (e) {
      final future = e.futureSchema;
      return current.copyWith(
        checkedAt: now,
        check: future != null ? ChampionsCheck.upToDate : ChampionsCheck.failed,
        futureSchema: future != null ? () => future : null,
      );
    }
    if (!d.isNewerThan(current.data)) {
      return current.copyWith(checkedAt: now, check: ChampionsCheck.upToDate, futureSchema: () => null);
    }
    await store.write(keyJson, text);
    return ChampionsStatus(
      data: d,
      origin: ChampionsOrigin.downloaded,
      dexOrigin: current.dexOrigin,
      checkedAt: now,
      check: ChampionsCheck.updated,
    );
  }

  static Future<String> httpGet(Uri url) => anonymousGet(url, maxBytes: maxBytes, timeout: timeout);
}

/// Descarga los datos de combate (especies y Megas con sus estadísticas, tipos
/// y habilidades, movimientos, objetos y qué aprende cada una) que regenera cada
/// día `.github/workflows/champions-data.yml` desde Pokémon Showdown, para que
/// una regulación nueva no necesite una versión nueva de la app.
///
/// Como [ChampionsUpdater]: un GET anónimo (sin cabeceras ni identificadores),
/// como mucho una vez cada 24 h, copia local y, si falla o no es más reciente
/// o no se entiende, los datos integrados.
class ChampionsDexUpdater {
  ChampionsDexUpdater({required this.store, Future<String> Function(Uri url)? fetch, DateTime Function()? now})
    : _fetch = fetch ?? httpGet,
      _now = now ?? DateTime.now;

  static final url = Uri.parse(
    'https://raw.githubusercontent.com/Rodriqe/PKArkTools/main/data/champions/champions_dex.json',
  );

  static const interval = Duration(hours: 24);
  static const timeout = Duration(seconds: 20);

  /// El JSON ocupa unos 250 KB.
  static const maxBytes = 2 * 1024 * 1024;

  static const keyJson = 'championsDexJson';
  static const keyCheckedAt = 'championsDexCheckedAt';

  final UpdateStore store;
  final Future<String> Function(Uri url) _fetch;
  final DateTime Function() _now;

  /// Aplica la copia guardada si es válida y más reciente que los datos
  /// integrados; si no, los integrados. Devuelve el origen y la última consulta.
  Future<(ChampionsOrigin, DateTime?)> load() async {
    final checked = DateTime.tryParse(await store.read(keyCheckedAt) ?? '');
    final cached = await store.read(keyJson);
    if (cached != null) {
      try {
        final d = ChampionsDex.validate(cached);
        final b = ChampionsDex.builtinDate;
        if (b == null || d.isAfter(b)) {
          ChampionsDex.use(cached);
          return (ChampionsOrigin.cache, checked);
        }
      } on ChampionsDataException {
        // Una copia guardada que ya no vale se ignora.
      } catch (_) {}
    }
    ChampionsDex.use(null);
    return (ChampionsOrigin.builtin, checked);
  }

  bool due(DateTime? checkedAt) {
    if (checkedAt == null) return true;
    final age = _now().difference(checkedAt);
    return age >= interval || age.isNegative;
  }

  /// Consulta GitHub. Nunca lanza. Devuelve `true` si ha pasado a usar datos
  /// más recientes que los que estaban en uso.
  Future<bool> check() async {
    await store.write(keyCheckedAt, _now().toUtc().toIso8601String());
    try {
      final text = await _fetch(url).timeout(timeout);
      final d = ChampionsDex.validate(text);
      final cur = DateTime.tryParse(ChampionsDex.sourceDate);
      if (cur != null && !d.isAfter(cur)) return false;
      ChampionsDex.use(text);
      await store.write(keyJson, text);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<String> httpGet(Uri url) => anonymousGet(url, maxBytes: maxBytes, timeout: timeout);
}

/// Sustituible en los tests.
final championsUpdaterProvider = Provider<ChampionsUpdater>(
  (ref) => ChampionsUpdater(store: RepositoryUpdateStore(() => ref.read(arcaRepositoryProvider))),
);

/// Sustituible en los tests.
final championsDexUpdaterProvider = Provider<ChampionsDexUpdater>(
  (ref) => ChampionsDexUpdater(store: RepositoryUpdateStore(() => ref.read(arcaRepositoryProvider))),
);

/// Datos del formato oficial en uso. Al construirse (al abrir «Formato
/// oficial») carga la copia guardada y, si toca, consulta GitHub en segundo
/// plano. Aplica los datos a [ChampionsFormat].
class ChampionsDataController extends AsyncNotifier<ChampionsStatus> {
  ChampionsUpdater get _u => ref.read(championsUpdaterProvider);
  bool _checking = false;

  @override
  Future<ChampionsStatus> build() async {
    final dex = ref.read(championsDexUpdaterProvider);
    final (dexOrigin, dexChecked) = await dex.load();
    final s = (await _u.load()).copyWith(dexOrigin: dexOrigin);
    ChampionsFormat.use(s.data);
    if (_u.due(s)) unawaited(Future(() => checkNow(silent: true)));
    if (dex.due(dexChecked)) unawaited(Future(_checkDex));
    return s;
  }

  /// Datos de combate: consulta aparte (máximo cada 24 h) y, si hay datos
  /// nuevos, avisa a las pantallas para que vuelvan a leer las especies.
  Future<void> _checkDex() async {
    final updated = await ref.read(championsDexUpdaterProvider).check();
    if (!updated || !ref.mounted) return;
    final cur = state.value ?? await future;
    if (!ref.mounted) return;
    state = AsyncData(cur.copyWith(dexOrigin: ChampionsOrigin.downloaded));
  }

  /// «Buscar actualizaciones» (o la consulta automática si [silent]).
  Future<ChampionsCheck> checkNow({bool silent = false}) async {
    final cur = state.value ?? await future;
    if (_checking) return ChampionsCheck.none;
    _checking = true;
    try {
      final s = await _u.check(cur);
      if (!ref.mounted) return s.check;
      ChampionsFormat.use(s.data);
      state = AsyncData(silent && s.check == ChampionsCheck.failed ? s.copyWith(check: ChampionsCheck.none) : s);
      return s.check;
    } finally {
      _checking = false;
    }
  }
}

final championsDataProvider = AsyncNotifierProvider<ChampionsDataController, ChampionsStatus>(
  ChampionsDataController.new,
);
