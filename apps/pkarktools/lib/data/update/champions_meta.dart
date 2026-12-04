import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pkcore/pkcore.dart';

import '../arca_session.dart' show arcaRepositoryProvider;
import 'anonymous_get.dart';
import 'app_update.dart' show UpdateStore;
import 'update_notice.dart' show RepositoryUpdateStore;

/// Un set de un equipo de torneo o del Top (texto tal cual lo da la fuente).
@immutable
class MetaSet {
  const MetaSet({
    required this.species,
    this.item = '',
    this.ability = '',
    this.nature = '',
    this.moves = const [],
    this.sp,
  });

  factory MetaSet.fromJson(Map<String, Object?> j) => MetaSet(
    species: j['species']! as String,
    item: (j['item'] as String?) ?? '',
    ability: (j['ability'] as String?) ?? '',
    nature: (j['nature'] as String?) ?? '',
    moves: [for (final m in (j['moves'] as List?) ?? const []) m as String],
    sp: j['sp'] == null ? null : [for (final v in j['sp']! as List) (v as num).toInt()],
  );

  final String species, item, ability, nature;
  final List<String> moves;

  /// Reparto de puntos (PS, At, Df, AE, DE, Ve) si la fuente lo da.
  final List<int>? sp;

  /// Set en formato Showdown (los puntos van en la línea «EVs:», como en
  /// el Showdown de Champions).
  String toShowdown() {
    final b = StringBuffer(species);
    if (item.isNotEmpty) b.write(' @ $item');
    b.writeln();
    if (ability.isNotEmpty) b.writeln('Ability: $ability');
    final s = sp;
    if (s != null) {
      const names = ['HP', 'Atk', 'Def', 'SpA', 'SpD', 'Spe'];
      final parts = [
        for (var i = 0; i < 6; i++)
          if (s[i] > 0) '${s[i]} ${names[i]}',
      ];
      if (parts.isNotEmpty) b.writeln('EVs: ${parts.join(' / ')}');
    }
    if (nature.isNotEmpty) b.writeln('$nature Nature');
    for (final m in moves) {
      b.writeln('- $m');
    }
    return b.toString();
  }

  /// La Mega que activa su objeto (la megapiedra de la especie); null si no lleva.
  ChampionsSpecies? get mega {
    if (item.isEmpty) return null;
    final b = toBuild();
    return b?.mega ?? ChampionsDex.megaForStone(b?.species, ChampionsDex.toId(item));
  }

  /// A [ChampionsBuild]; null si la especie no existe en Champions.
  ChampionsBuild? toBuild() {
    final sets = Showdown.parse(toShowdown());
    if (sets.isEmpty) return null;
    return ChampionsBuild.fromShowdown(sets.first)?.build;
  }
}

/// Equipo de torneo con su puesto.
@immutable
class MetaTeam {
  const MetaTeam({required this.event, required this.date, required this.url, required this.placing, required this.players, required this.sets});

  factory MetaTeam.fromJson(Map<String, Object?> j, {Map<String, Object?>? event}) {
    final e = event ?? j;
    return MetaTeam(
      event: e['name']! as String,
      date: e['date']! as String,
      url: e['url']! as String,
      players: (e['players'] as num?)?.toInt() ?? 0,
      placing: (j['placing']! as num).toInt(),
      sets: [for (final s in j['team']! as List) MetaSet.fromJson((s as Map).cast())],
    );
  }

  final String event, date, url;
  final int placing, players;
  final List<MetaSet> sets;

  /// Equipo de Mis equipos (los sets que no existen en Champions se omiten).
  ChampionsTeam toTeam(String name) {
    final t = ChampionsTeam(name: name);
    for (final s in sets) {
      final b = s.toBuild();
      if (b != null && t.members.length < ChampionsTeam.maxMembers) t.members.add(b);
    }
    return t;
  }
}

@immutable
class MetaUsage {
  const MetaUsage({
    required this.rank,
    required this.name,
    required this.usage,
    required this.abilities,
    required this.items,
    required this.moves,
    required this.spreads,
    this.natures = const [],
  });

  factory MetaUsage.fromJson(Map<String, Object?> j) {
    List<(String, double)> pairs(Object? v) => [
      for (final p in (v as List?) ?? const []) ((p as List)[0] as String, (p[1] as num).toDouble()),
    ];
    return MetaUsage(
      rank: (j['rank']! as num).toInt(),
      name: j['name']! as String,
      usage: (j['usage']! as num).toDouble(),
      natures: pairs(j['natures']),
      abilities: pairs(j['abilities']),
      items: pairs(j['items']),
      moves: pairs(j['moves']),
      spreads: [
        for (final s in (j['spreads'] as List?) ?? const [])
          (
            nature: (s as Map)['nature'] as String,
            sp: [for (final v in s['sp'] as List) (v as num).toInt()],
            pct: (s['pct'] as num).toDouble(),
          ),
      ],
    );
  }

  final int rank;
  final String name;
  final double usage;
  final List<(String, double)> abilities, items, moves;

  /// Naturalezas más comunes (uso calculado desde torneos, sin repartos).
  final List<(String, double)> natures;
  final List<({String nature, List<int> sp, double pct})> spreads;

  /// El set más común: primera habilidad, objeto, 4 movimientos y reparto.
  MetaSet get commonSet {
    final sp = spreads.isEmpty ? null : spreads.first;
    return MetaSet(
      species: name,
      item: items.isEmpty ? '' : items.first.$1,
      ability: abilities.isEmpty ? '' : abilities.first.$1,
      nature: sp?.nature ?? (natures.isEmpty ? '' : natures.first.$1),
      moves: [for (final m in moves.take(4)) m.$1],
      sp: sp?.sp,
    );
  }
}

/// Un set sugerido para un Pokémon: lo más común de las estadísticas de uso
/// (Smogon) o de las listas de equipos de torneo (Limitless); nunca texto de
/// análisis de nadie.
@immutable
class SuggestedSet {
  const SuggestedSet({
    this.item = '',
    this.ability = '',
    this.nature = '',
    this.moves = const [],
    this.sp,
    this.teams,
    this.pct,
    this.composite = false,
  });

  factory SuggestedSet.fromJson(Map<String, Object?> j) => SuggestedSet(
    item: (j['item'] as String?) ?? '',
    ability: (j['ability'] as String?) ?? '',
    nature: (j['nature'] as String?) ?? '',
    moves: [for (final m in (j['moves'] as List?) ?? const []) m as String],
    sp: j['sp'] == null ? null : [for (final v in j['sp']! as List) (v as num).toInt()],
    teams: (j['teams'] as num?)?.toInt(),
    pct: (j['pct'] as num?)?.toDouble(),
    composite: j['composite'] == true,
  );

  final String item, ability, nature;
  final List<String> moves;

  /// Reparto de puntos (PS, At, Df, AE, DE, Ve); null si la fuente no lo da
  /// (listas de equipos de torneo).
  final List<int>? sp;

  /// Equipos que llevan exactamente este set (torneos).
  final int? teams;

  /// % de los que llevan el Pokémon que usan este set (o este reparto, en Smogon).
  final double? pct;

  /// No es un set real repetido sino lo más común de cada campo.
  final bool composite;
}

/// Sets sugeridos de un Pokémon, con cuánto se usa.
@immutable
class SuggestedSpecies {
  const SuggestedSpecies({required this.species, required this.usage, required this.sets, this.teams});

  factory SuggestedSpecies.fromJson(Map<String, Object?> j) => SuggestedSpecies(
    species: j['species']! as String,
    usage: (j['usage'] as num?)?.toDouble() ?? 0,
    teams: (j['teams'] as num?)?.toInt(),
    sets: [for (final s in (j['sets'] as List?) ?? const []) SuggestedSet.fromJson((s as Map).cast())],
  );

  /// Nombre en Showdown (`Incineroar`, `Rotom-Wash`).
  final String species;

  /// % de equipos (torneos) o de uso (Smogon) del Pokémon.
  final double usage;
  final int? teams;
  final List<SuggestedSet> sets;
}

class MetaException implements Exception {
  MetaException(this.message, {this.futureSchema});
  final String message;
  final int? futureSchema;
  @override
  String toString() => 'MetaException: $message';
}

/// `data/champions/meta.json` ya leído y comprobado.
class ChampionsMeta {
  ChampionsMeta._({
    required this.regulationCode,
    required this.generatedAt,
    required this.usage,
    required this.usageSource,
    required this.teams,
    required this.teamsSource,
    required this.events,
    required this.eventsSource,
    this.sets = const [],
    this.setsSource,
  });

  /// 1 = uso de Smogon; 2 = además admite uso calculado desde torneos.
  static const schemaVersion = 2;

  final String regulationCode;
  final DateTime generatedAt;
  final List<MetaUsage> usage;
  final Map<String, Object?>? usageSource;
  final List<MetaTeam> teams;
  final Map<String, Object?>? teamsSource;
  final List<({String name, String date, String url, int players, List<MetaTeam> results})> events;
  final Map<String, Object?>? eventsSource;

  /// Sets sugeridos por Pokémon (más que el Top: todos los que tienen datos
  /// suficientes) y su fuente.
  final List<SuggestedSpecies> sets;
  final Map<String, Object?>? setsSource;

  bool get isEmpty => usage.isEmpty && teams.isEmpty && events.isEmpty && sets.isEmpty;

  /// Los sets salen de torneos (Limitless) y no de Smogon.
  bool get setsFromTournaments => setsSource?['kind'] == 'tournaments';

  /// Sets sugeridos para el Pokémon (o la Mega) de [b]; null si no hay.
  SuggestedSpecies? suggestionsFor(ChampionsBuild b) {
    final ids = {b.speciesId, b.megaId}..remove('');
    for (final s in sets) {
      if (s.sets.isNotEmpty && ids.contains(ChampionsDex.toId(s.species))) return s;
    }
    // Nombres con forma que Showdown escribe distinto (`Urshifu-Rapid-Strike`).
    for (final s in sets) {
      if (s.sets.isEmpty) continue;
      final id = MetaSet(species: s.species).toBuild()?.speciesId;
      if (id != null && id == b.speciesId) return s;
    }
    return null;
  }

  /// «Smogon usage stats, 2026-10».
  String? get usageMonth => usageSource?['month'] as String?;

  /// El uso sale de torneos (Limitless) y no de Smogon; sin `kind` es Smogon.
  bool get usageFromTournaments => usageSource?['kind'] == 'tournaments';

  static ChampionsMeta parse(String text) {
    try {
      final j = (jsonDecode(text) as Map).cast<String, Object?>();
      final v = j['schemaVersion'];
      if (v is! int) throw MetaException('schemaVersion');
      if (v > schemaVersion) throw MetaException('newer schema', futureSchema: v);
      final reg = ((j['regulation']! as Map)['code']! as String);
      Map<String, Object?>? src(Object? sec) => sec == null ? null : ((sec as Map)['source'] as Map).cast<String, Object?>();
      // Una sección cuya fuente es de otro formato/regulación se ignora.
      final short = reg.toLowerCase().replaceAll('-', '');
      Map? own(Object? sec) {
        if (sec == null) return null;
        final f = ((sec as Map)['source'] as Map)['format'] as String?;
        return f == reg || (f != null && f.toLowerCase().endsWith(short)) ? sec : null;
      }

      final u = own(j['usage']);
      final t = own(j['teams']);
      final e = own(j['events']);
      final st = own(j['sets']);
      return ChampionsMeta._(
        regulationCode: reg,
        generatedAt: DateTime.parse(j['generatedAt']! as String),
        usage: [for (final p in (u?['pokemon'] as List?) ?? const []) MetaUsage.fromJson((p as Map).cast())],
        usageSource: src(u),
        teams: [for (final r in (t?['list'] as List?) ?? const []) MetaTeam.fromJson((r as Map).cast())],
        teamsSource: src(t),
        events: [
          for (final ev in (e?['list'] as List?) ?? const [])
            (
              name: (ev as Map)['name'] as String,
              date: ev['date'] as String,
              url: ev['url'] as String,
              players: (ev['players'] as num).toInt(),
              results: [
                for (final r in ev['results'] as List) MetaTeam.fromJson((r as Map).cast(), event: ev.cast<String, Object?>()),
              ],
            ),
        ],
        eventsSource: src(e),
        sets: [for (final r in (st?['list'] as List?) ?? const []) SuggestedSpecies.fromJson((r as Map).cast())],
        setsSource: src(st),
      );
    } on MetaException {
      rethrow;
    } catch (e) {
      throw MetaException('$e');
    }
  }
}

/// Qué hay que enseñar en «Top».
@immutable
class MetaStatus {
  const MetaStatus({this.meta, this.checkedAt, this.failed = false});

  /// Datos de la regulación vigente; null = «aún no hay datos».
  final ChampionsMeta? meta;
  final DateTime? checkedAt;
  final bool failed;
}

/// Descarga `data/champions/meta.json` (lo regenera `champions-meta.yml`),
/// como mucho una vez cada 24 h; con copia en caché y sin conexión usa la
/// última. Solo un GET anónimo: sin cabeceras propias ni identificadores.
class ChampionsMetaUpdater {
  ChampionsMetaUpdater({required this.store, Future<String> Function(Uri url)? fetch, DateTime Function()? now})
    : _fetch = fetch ?? httpGet,
      _now = now ?? DateTime.now;

  static final url = Uri.parse('https://raw.githubusercontent.com/Rodriqe/PKArkTools/main/data/champions/meta.json');
  static const interval = Duration(hours: 24);
  static const timeout = Duration(seconds: 15);
  static const maxBytes = 2 * 1024 * 1024;
  static const keyJson = 'championsMetaJson';
  static const keyCheckedAt = 'championsMetaCheckedAt';

  final UpdateStore store;
  final Future<String> Function(Uri url) _fetch;
  final DateTime Function() _now;

  /// Solo valen datos de la regulación que la app está usando.
  ChampionsMeta? _valid(String? text) {
    if (text == null) return null;
    try {
      final m = ChampionsMeta.parse(text);
      return m.regulationCode == ChampionsFormat.regulation.code && !m.isEmpty ? m : null;
    } on MetaException {
      return null;
    }
  }

  Future<MetaStatus> load() async {
    final checked = DateTime.tryParse(await store.read(keyCheckedAt) ?? '');
    return MetaStatus(meta: _valid(await store.read(keyJson)), checkedAt: checked);
  }

  bool due(MetaStatus s) {
    final c = s.checkedAt;
    if (c == null) return true;
    final age = _now().difference(c);
    // Sin datos todavía se reintenta cada hora; con datos, cada 24 h.
    return age >= (s.meta == null ? const Duration(hours: 1) : interval) || age.isNegative;
  }

  /// Nunca lanza: si falla, devuelve lo que había con `failed`.
  Future<MetaStatus> check(MetaStatus current) async {
    final now = _now();
    await store.write(keyCheckedAt, now.toUtc().toIso8601String());
    final String text;
    try {
      text = await _fetch(url).timeout(timeout);
    } catch (_) {
      return MetaStatus(meta: current.meta, checkedAt: now, failed: true);
    }
    final m = _valid(text);
    if (m == null) return MetaStatus(meta: current.meta, checkedAt: now, failed: true);
    await store.write(keyJson, text);
    return MetaStatus(meta: m, checkedAt: now);
  }

  static Future<String> httpGet(Uri url) => anonymousGet(url, maxBytes: maxBytes, timeout: timeout);
}

final championsMetaUpdaterProvider = Provider<ChampionsMetaUpdater>(
  (ref) => ChampionsMetaUpdater(store: RepositoryUpdateStore(() => ref.read(arcaRepositoryProvider))),
);

class ChampionsMetaController extends AsyncNotifier<MetaStatus> {
  ChampionsMetaUpdater get _u => ref.read(championsMetaUpdaterProvider);

  @override
  Future<MetaStatus> build() async {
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

final championsMetaProvider = AsyncNotifierProvider<ChampionsMetaController, MetaStatus>(ChampionsMetaController.new);
