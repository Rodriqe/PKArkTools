import '../dex/evolutions.dart';
import 'champions_analysis.dart';
import 'champions_build.dart';
import 'champions_damage.dart';
import 'champions_dex.dart';
import 'stat_calc.dart';

const _keys = ['hp', 'atk', 'def', 'spa', 'spd', 'spe'];

/// Modificadores de la calculadora de estadísticas: objetos que cambian una
/// estadística y cambios de estadística (−6…+6; el índice 0 no se usa).
class ChampionsMods {
  ChampionsMods({this.scarf = false, this.vest = false, this.eviolite = false, List<int>? stages})
    : stages = stages ?? List.filled(6, 0);

  /// Pañuelo Elegido (×1,5 Velocidad), Chaleco Asalto (×1,5 Def. Esp.) y
  /// Mineral Evolutivo (×1,5 Defensa y Def. Esp.).
  bool scarf, vest, eviolite;
  final List<int> stages;

  /// Para `ChampionsSide.boosts`.
  Map<String, int> get boosts => {
    for (var i = 1; i < 6; i++)
      if (stages[i] != 0) _keys[i]: stages[i],
  };

  static int boost(int stat, int b) {
    final c = b.clamp(-6, 6);
    return c >= 0 ? stat * (2 + c) ~/ 2 : stat * 2 ~/ (2 - c);
  }

  static int _x15(int v) => (v * 6144 + 2047) ~/ 4096;

  /// Estadísticas con los objetos defensivos (sin cambios de estadística).
  List<int> withItems(List<int> s) => [
    s[0],
    s[1],
    eviolite ? _x15(s[2]) : s[2],
    s[3],
    vest || eviolite ? _x15(s[4]) : s[4],
    s[5],
  ];

  /// Velocidad efectiva: cambio de estadística, Pañuelo y Viento Afín.
  int speed(int stat, {bool scarf = false, bool tailwind = false}) =>
      ChampionsSpeed.modify(boost(stat, stages[5]), scarf: scarf || this.scarf, tailwind: tailwind);

  /// Estadísticas finales con objetos y cambios (PS sin tocar).
  List<int> effective(List<int> s) {
    final w = withItems(s);
    return [w[0], for (var i = 1; i < 5; i++) boost(w[i], stages[i]), speed(s[5])];
  }

  Map<String, Object?> toJson() => {'scarf': scarf, 'vest': vest, 'eviolite': eviolite, 'stages': stages};

  ChampionsMods copy() => ChampionsMods(scarf: scarf, vest: vest, eviolite: eviolite, stages: [...stages]);
}

/// Un [ChampionsBuild] con los objetos defensivos aplicados a sus
/// estadísticas, para pasárselo tal cual a la calculadora de daño (que no
/// los modela). Solo se usa dentro del solucionador.
class _ModdedBuild extends ChampionsBuild {
  _ModdedBuild(ChampionsBuild b, this.mods)
    : super(
        speciesId: b.speciesId,
        megaId: b.megaId,
        nature: b.nature,
        sp: [...b.sp],
        ability: b.ability,
        item: b.item,
        moves: [...b.moves],
      );
  final ChampionsMods mods;

  @override
  List<int> get stats => mods.withItems(super.stats);
}

enum SpreadKind {
  /// 32 puntos en lo que importa y naturaleza que lo sube.
  max,

  /// 32 puntos en lo que importa, naturaleza neutra.
  neutral,

  /// Sin puntos, naturaleza neutra.
  none,

  /// El set tal cual (de Mis equipos).
  build,
}

/// Un rival: especie (y Mega) más un reparto, o un set completo.
class RivalSpec {
  RivalSpec({this.speciesId = '', this.megaId = '', this.kind = SpreadKind.max, this.ability = '', this.build});
  String speciesId;
  String megaId;
  SpreadKind kind;
  String ability;

  /// Set de Mis equipos si [kind] es [SpreadKind.build].
  ChampionsBuild? build;

  ChampionsSpecies? get species =>
      ChampionsDex.species(kind == SpreadKind.build && build != null ? build!.speciesId : speciesId);
  ChampionsSpecies? get battleSpecies {
    if (kind == SpreadKind.build && build != null) return build!.battleSpecies;
    return ChampionsDex.species(megaId.isNotEmpty ? megaId : speciesId);
  }

  /// Un nature que sube [stat] y baja una estadística que no está en [keep].
  static int natureUp(int stat, Set<int> keep) {
    for (var n = 0; n < 25; n++) {
      if (StatCalc.natureTenths(n, stat) != 11) continue;
      for (var j = 1; j < 6; j++) {
        if (StatCalc.natureTenths(n, j) == 9 && !keep.contains(j)) return n;
      }
    }
    return 0;
  }

  /// Un nature que baja [stat].
  static int natureDown(int stat) {
    for (var n = 0; n < 25; n++) {
      if (StatCalc.natureTenths(n, stat) == 9) return n;
    }
    return 0;
  }

  /// El set concreto. [relevant] son las estadísticas que cuentan (el rival
  /// atacante: la ofensiva; el que recibe: PS y la defensa).
  ChampionsBuild resolve(List<int> relevant) {
    if (kind == SpreadKind.build && build != null) return build!.copy();
    final s = ChampionsDex.species(speciesId);
    final b = ChampionsBuild(speciesId: speciesId, megaId: megaId, ability: ability);
    final bs = b.battleSpecies ?? s;
    if (ability.isEmpty && bs != null && bs.abilities.isNotEmpty) b.ability = bs.abilities.first;
    if (kind == SpreadKind.none) return b;
    for (final i in relevant) {
      b.setSpUnchecked(i, ChampionsStats.maxPerStat);
    }
    if (kind == SpreadKind.max) {
      final main = relevant.lastWhere((i) => i > 0, orElse: () => 0);
      if (main > 0) b.nature = natureUp(main, relevant.toSet());
    }
    return b;
  }

  Map<String, Object?> toJson() => {
    'species': speciesId,
    if (megaId.isNotEmpty) 'mega': megaId,
    'kind': kind.name,
    if (ability.isNotEmpty) 'ability': ability,
    if (kind == SpreadKind.build && build != null) 'build': build!.toJson(),
  };

  static RivalSpec fromJson(Map<String, Object?> j) => RivalSpec(
    speciesId: j['species'] as String? ?? '',
    megaId: j['mega'] as String? ?? '',
    kind: SpreadKind.values.asNameMap()[j['kind']] ?? SpreadKind.max,
    ability: j['ability'] as String? ?? '',
    build: j['build'] is Map ? ChampionsBuild.fromJson((j['build']! as Map).cast<String, Object?>()) : null,
  );
}

/// Qué cuenta como «la Velocidad del rival».
enum SpeedRef { min, neutral0, neutral32, max, exact, build }

/// Resultado de mirar un objetivo por separado.
class TargetCheck {
  const TargetCheck(this.options, [this.info = const {}]);

  /// Repartos mínimos que lo cumplen (cada uno, 6 valores; los que no
  /// importan van a 0). Vacío = imposible con 32 puntos por estadística.
  final List<List<int>> options;

  /// Datos para explicar el resultado (velocidad a alcanzar, daño máximo,
  /// sugerencias…).
  final Map<String, Object?> info;
  bool get possible => options.isNotEmpty;
}

/// Un objetivo de la calculadora: de él sale cuántos puntos hacen falta.
sealed class SolverTarget {
  const SolverTarget();

  /// `outspeed`, `survive` o `ko`.
  String get kind;
  TargetCheck check(ChampionsBuild me, ChampionsMods mods);
  Map<String, Object?> toJson();

  static SolverTarget? fromJson(Map<String, Object?> j) {
    try {
      return switch (j['kind']) {
        'outspeed' => OutspeedTarget.fromJson(j),
        'survive' => SurviveTarget.fromJson(j),
        'ko' => KoTarget.fromJson(j),
        _ => null,
      };
    } catch (_) {
      return null;
    }
  }
}

/// Ser más rápido (o, con Espacio Raro, más lento) que un rival.
class OutspeedTarget extends SolverTarget {
  OutspeedTarget({
    RivalSpec? rival,
    this.ref = SpeedRef.neutral32,
    this.exact = 100,
    this.selfScarf = false,
    this.selfTailwind = false,
    this.rivalScarf = false,
    this.rivalTailwind = false,
    this.trickRoom = false,
  }) : rival = rival ?? RivalSpec();
  RivalSpec rival;
  SpeedRef ref;
  int exact;
  bool selfScarf, selfTailwind, rivalScarf, rivalTailwind, trickRoom;

  @override
  String get kind => 'outspeed';

  /// Velocidad del rival antes de Pañuelo y Viento Afín.
  int rivalBase() {
    final s = rival.battleSpecies;
    if (ref == SpeedRef.exact) return exact;
    if (s == null) return 0;
    return switch (ref) {
      SpeedRef.min => ChampionsSpeed.speedOf(s, sp: 0, nature: ChampionsSpeed.minusNature),
      SpeedRef.neutral0 => ChampionsSpeed.speedOf(s, sp: 0),
      SpeedRef.neutral32 => ChampionsSpeed.speedOf(s, sp: ChampionsStats.maxPerStat),
      SpeedRef.max => ChampionsSpeed.speedOf(s, sp: ChampionsStats.maxPerStat, nature: ChampionsSpeed.plusNature),
      SpeedRef.build => rival.build?.stats[5] ?? 0,
      SpeedRef.exact => exact,
    };
  }

  int rivalSpeed() => ChampionsSpeed.modify(rivalBase(), scarf: rivalScarf, tailwind: rivalTailwind);

  @override
  TargetCheck check(ChampionsBuild me, ChampionsMods mods) {
    final s = me.battleSpecies;
    if (s == null) return const TargetCheck([]);
    final rv = rivalSpeed();
    int mine(int sp, {int? nature, bool? scarf, bool? tailwind}) => mods.speed(
      ChampionsStats.stat(5, base: s.baseStats[5], sp: sp, nature: nature ?? me.nature),
      scarf: scarf ?? selfScarf,
      tailwind: tailwind ?? selfTailwind,
    );
    if (trickRoom) {
      var top = -1;
      for (var p = 0; p <= ChampionsStats.maxPerStat; p++) {
        if (mine(p) < rv) top = p;
      }
      return TargetCheck(top < 0 ? const [] : [List.filled(6, 0)], {'rival': rv, 'mine': mine(0), 'maxSp': top});
    }
    for (var p = 0; p <= ChampionsStats.maxPerStat; p++) {
      if (mine(p) > rv) {
        return TargetCheck(
          [
            [0, 0, 0, 0, 0, p],
          ],
          {'rival': rv, 'mine': mine(p)},
        );
      }
    }
    // Qué lo arreglaría: naturaleza, Pañuelo, Viento Afín (solos o juntos).
    final fixes = <Map<String, Object?>>[];
    final nat = ChampionsSpeed.plusNature;
    for (final n in [false, true]) {
      for (final sc in [false, true]) {
        for (final tw in [false, true]) {
          if (!n && !sc && !tw) continue;
          if (n && me.nature == nat) continue;
          if (sc && (selfScarf || mods.scarf)) continue;
          if (tw && selfTailwind) continue;
          for (var p = 0; p <= ChampionsStats.maxPerStat; p++) {
            if (mine(p, nature: n ? nat : me.nature, scarf: sc || selfScarf, tailwind: tw || selfTailwind) > rv) {
              fixes.add({'nature': n, 'scarf': sc, 'tailwind': tw, 'points': p});
              break;
            }
          }
        }
      }
    }
    fixes.sort((a, b) {
      final ca = (a['nature']! as bool ? 1 : 0) + (a['scarf']! as bool ? 1 : 0) + (a['tailwind']! as bool ? 1 : 0);
      final cb = (b['nature']! as bool ? 1 : 0) + (b['scarf']! as bool ? 1 : 0) + (b['tailwind']! as bool ? 1 : 0);
      return ca != cb ? ca.compareTo(cb) : (a['points']! as int).compareTo(b['points']! as int);
    });
    return TargetCheck(const [], {
      'rival': rv,
      'mine': mine(ChampionsStats.maxPerStat),
      'fixes': fixes.take(3).toList(),
    });
  }

  @override
  Map<String, Object?> toJson() => {
    'kind': kind,
    'rival': rival.toJson(),
    'ref': ref.name,
    'exact': exact,
    'selfScarf': selfScarf,
    'selfTailwind': selfTailwind,
    'rivalScarf': rivalScarf,
    'rivalTailwind': rivalTailwind,
    'trickRoom': trickRoom,
  };

  static OutspeedTarget fromJson(Map<String, Object?> j) => OutspeedTarget(
    rival: RivalSpec.fromJson((j['rival']! as Map).cast<String, Object?>()),
    ref: SpeedRef.values.asNameMap()[j['ref']] ?? SpeedRef.neutral32,
    exact: j['exact'] as int? ?? 100,
    selfScarf: j['selfScarf'] == true,
    selfTailwind: j['selfTailwind'] == true,
    rivalScarf: j['rivalScarf'] == true,
    rivalTailwind: j['rivalTailwind'] == true,
    trickRoom: j['trickRoom'] == true,
  );
}

int _moveStat(ChampionsMove m, {required bool offense}) {
  final key = offense
      ? (m.extra['offStat'] as String?) ?? (m.isPhysical ? 'atk' : 'spa')
      : (m.extra['defStat'] as String?) ?? (m.isPhysical ? 'def' : 'spd');
  return _keys.indexOf(key).clamp(1, 5);
}

Map<String, Object?> _fieldJson(ChampionsField f) => f.toJson();

/// Sobrevivir al ataque de un rival.
class SurviveTarget extends SolverTarget {
  SurviveTarget({
    RivalSpec? attacker,
    this.moveId = '',
    this.field = const ChampionsField(),
    this.intimidate = false,
    this.fifteenOf16 = false,
  }) : attacker = attacker ?? RivalSpec();
  RivalSpec attacker;
  String moveId;
  ChampionsField field;

  /// Intimidación del rival (Ataque −1 del atacante).
  bool intimidate;

  /// Basta con aguantar 15 de las 16 tiradas.
  bool fifteenOf16;

  @override
  String get kind => 'survive';

  ChampionsMove? get move => ChampionsDex.move(moveId);

  /// Estadística defensiva que cuenta (2 = Defensa, 4 = Def. Esp.).
  int get defStat => move == null ? 2 : _moveStat(move!, offense: false);

  /// ¿Aguanta con estos PS y defensa?
  ChampionsDamageResult run(ChampionsBuild me, ChampionsMods mods, {int? hp, int? def}) {
    final b = me.copy();
    if (hp != null) b.setSpUnchecked(0, hp);
    if (def != null) b.setSpUnchecked(defStat, def);
    final m = move!;
    final atk = attacker.resolve([_moveStat(m, offense: true)]);
    return ChampionsDamage.calculate(
      attacker: ChampionsSide(atk, boosts: intimidate ? {'atk': -1} : null),
      defender: ChampionsSide(_ModdedBuild(b, mods), boosts: mods.boosts),
      move: m,
      field: field,
    );
  }

  bool _survives(ChampionsDamageResult r) {
    if (r.immune || r.max == 0) return true;
    if (!fifteenOf16) return r.max < r.defenderHp;
    if (r.hits == 1 && r.hitRolls.length <= 1) return r.rolls[14] < r.defenderHp;
    return r.koChance(1) <= 1 / 16 + 1e-9;
  }

  @override
  TargetCheck check(ChampionsBuild me, ChampionsMods mods) {
    final m = move;
    if (m == null || !ChampionsDamage.moveSupported(m) || me.battleSpecies == null) return const TargetCheck([]);
    const top = ChampionsStats.maxPerStat;
    final d = defStat;
    bool ok(int hp, int def) => _survives(run(me, mods, hp: hp, def: def));
    final out = <List<int>>[];
    var best = top + 1;
    for (var def = 0; def <= top; def++) {
      if (!ok(top, def)) continue;
      var lo = 0, hi = top;
      while (lo < hi) {
        final mid = (lo + hi) ~/ 2;
        if (ok(mid, def)) {
          hi = mid;
        } else {
          lo = mid + 1;
        }
      }
      if (lo < best) {
        best = lo;
        out.add([for (var i = 0; i < 6; i++) i == 0 ? lo : (i == d ? def : 0)]);
      }
    }
    final r = run(me, mods, hp: top, def: top);
    return TargetCheck(out, {'min': r.percent(r.min), 'max': r.percent(r.max), 'stat': d});
  }

  @override
  Map<String, Object?> toJson() => {
    'kind': kind,
    'attacker': attacker.toJson(),
    'move': moveId,
    'field': _fieldJson(field),
    'intimidate': intimidate,
    'fifteen': fifteenOf16,
  };

  static SurviveTarget fromJson(Map<String, Object?> j) => SurviveTarget(
    attacker: RivalSpec.fromJson((j['attacker']! as Map).cast<String, Object?>()),
    moveId: j['move'] as String? ?? '',
    field: ChampionsField.fromJson((j['field'] as Map? ?? const {}).cast<String, Object?>()),
    intimidate: j['intimidate'] == true,
    fifteenOf16: j['fifteen'] == true,
  );
}

/// Debilitar a un rival con un movimiento propio (1 o 2 usos).
class KoTarget extends SolverTarget {
  KoTarget({RivalSpec? rival, this.moveId = '', this.uses = 1, this.field = const ChampionsField()})
    : rival = rival ?? RivalSpec();
  RivalSpec rival;
  String moveId;

  /// 1 = OHKO, 2 = 2HKO (siempre, con cualquier tirada).
  int uses;
  ChampionsField field;

  @override
  String get kind => 'ko';

  ChampionsMove? get move => ChampionsDex.move(moveId);

  /// Estadística ofensiva propia que cuenta.
  int get offStat => move == null ? 1 : _moveStat(move!, offense: true);

  ChampionsDamageResult run(ChampionsBuild me, ChampionsMods mods, {int? points}) {
    final b = me.copy();
    if (points != null) b.setSpUnchecked(offStat, points);
    final m = move!;
    final def = rival.resolve([0, _moveStat(m, offense: false)]);
    return ChampionsDamage.calculate(
      attacker: ChampionsSide(_ModdedBuild(b, mods), boosts: mods.boosts),
      defender: ChampionsSide(def),
      move: m,
      field: field,
    );
  }

  bool _ko(ChampionsDamageResult r) => !r.immune && r.max > 0 && r.koChance(uses) >= 1 - 1e-9;

  @override
  TargetCheck check(ChampionsBuild me, ChampionsMods mods) {
    final m = move;
    if (m == null || !ChampionsDamage.moveSupported(m) || me.battleSpecies == null) return const TargetCheck([]);
    const top = ChampionsStats.maxPerStat;
    final r = run(me, mods, points: top);
    final info = {'min': r.percent(r.min), 'max': r.percent(r.max), 'stat': offStat};
    if (!_ko(r)) return TargetCheck(const [], info);
    var lo = 0, hi = top;
    while (lo < hi) {
      final mid = (lo + hi) ~/ 2;
      if (_ko(run(me, mods, points: mid))) {
        hi = mid;
      } else {
        lo = mid + 1;
      }
    }
    return TargetCheck([
      [for (var i = 0; i < 6; i++) i == offStat ? lo : 0],
    ], info);
  }

  @override
  Map<String, Object?> toJson() => {
    'kind': kind,
    'rival': rival.toJson(),
    'move': moveId,
    'uses': uses,
    'field': _fieldJson(field),
  };

  static KoTarget fromJson(Map<String, Object?> j) => KoTarget(
    rival: RivalSpec.fromJson((j['rival']! as Map).cast<String, Object?>()),
    moveId: j['move'] as String? ?? '',
    uses: j['uses'] == 2 ? 2 : 1,
    field: ChampionsField.fromJson((j['field'] as Map? ?? const {}).cast<String, Object?>()),
  );
}

/// Resultado de buscar un reparto que cumpla varios objetivos.
class SolveResult {
  const SolveResult({
    required this.ok,
    required this.sp,
    required this.checks,
    this.impossible = const [],
    this.conflicts = const [],
  });

  /// Todos cumplidos con [sp].
  final bool ok;

  /// Reparto propuesto (null si no hay).
  final List<int>? sp;
  final List<TargetCheck> checks;

  /// Objetivos imposibles aunque se pusieran 32 puntos.
  final List<int> impossible;

  /// Objetivos posibles por separado cuyo conjunto no cabe en 66 (al
  /// quitar cualquiera de ellos sí cabría).
  final List<int> conflicts;

  int get total => sp?.fold<int>(0, (a, b) => a + b) ?? 0;
}

abstract final class ChampionsSolver {
  /// Reparto mínimo que cumple todos los [targets] a la vez, sin pasar de 32
  /// por estadística ni de 66 en total.
  static SolveResult solve(ChampionsBuild me, ChampionsMods mods, List<SolverTarget> targets, {int budget = 66}) {
    final checks = [for (final t in targets) t.check(me, mods)];
    final impossible = [
      for (var i = 0; i < checks.length; i++)
        if (!checks[i].possible) i,
    ];
    final live = [
      for (var i = 0; i < checks.length; i++)
        if (checks[i].possible) i,
    ];
    final best = _combine([for (final i in live) checks[i].options], budget);
    if (impossible.isNotEmpty || (best == null && live.isNotEmpty)) {
      final conflicts = <int>[];
      if (impossible.isEmpty) {
        for (final i in live) {
          final rest = [
            for (final k in live)
              if (k != i) checks[k].options,
          ];
          if (_combine(rest, budget) != null) conflicts.add(i);
        }
      }
      return SolveResult(ok: false, sp: best, checks: checks, impossible: impossible, conflicts: conflicts);
    }
    return SolveResult(ok: true, sp: best ?? List.filled(6, 0), checks: checks);
  }

  static List<int>? _combine(List<List<List<int>>> groups, int budget) {
    if (groups.isEmpty) return List.filled(6, 0);
    final sorted = [...groups]..sort((a, b) => a.length.compareTo(b.length));
    List<int>? best;
    var bestTotal = budget + 1;
    var nodes = 0;
    void go(int g, List<int> cur, int total) {
      if (total >= bestTotal || ++nodes > 400000) return;
      if (g == sorted.length) {
        best = cur;
        bestTotal = total;
        return;
      }
      for (final o in sorted[g]) {
        final next = [for (var i = 0; i < 6; i++) cur[i] > o[i] ? cur[i] : o[i]];
        if (next.any((v) => v > ChampionsStats.maxPerStat)) continue;
        go(g + 1, next, next.fold(0, (a, b) => a + b));
      }
    }

    go(0, List.filled(6, 0), 0);
    return best;
  }

  /// Parte de las especies de la regulación vigente con menos Velocidad base
  /// (0–1).
  static double speedPercentile(ChampionsSpecies s) {
    final all = ChampionsDex.allowedSpecies();
    if (all.isEmpty) return 0;
    final slower = all.where((x) => x.baseStats[5] < s.baseStats[5]).length;
    return slower / all.length;
  }

  /// Si la especie puede evolucionar (para el Mineral Evolutivo).
  static bool canEvolve(ChampionsSpecies s) {
    final k = s.key;
    return k != null && !s.isMega && Evolutions.from(k.$1, k.$2).isNotEmpty;
  }

  /// Presets de reparto (6 valores, suman ≤ 66).
  static List<int> preset(String name) => switch (name) {
    'fast' => [2, 32, 0, 0, 0, 32],
    'fastSpecial' => [2, 0, 0, 32, 0, 32],
    'tank' => [32, 0, 16, 0, 16, 2],
    _ => [10, 10, 10, 12, 12, 12],
  };
}
