import 'champions_build.dart';
import 'champions_damage.dart';
import 'champions_dex.dart';
import 'stat_calc.dart';

/// Defensa de un Pokémon frente a un tipo: multiplicador de daño y, si una
/// habilidad u objeto lo cambia, cuál.
class DefenseCell {
  const DefenseCell(this.mult, {this.changedBy = ''});

  /// 0, 0.25, 0.5, 1, 2 o 4 (otros valores si una habilidad lo escala).
  final double mult;

  /// Id de la habilidad (o del objeto) que modifica el multiplicador, o vacío.
  final String changedBy;

  bool get weak => mult > 1;
  bool get resists => mult < 1;
}

/// Un movimiento del equipo que es supereficaz contra un tipo.
class CoverageHit {
  const CoverageHit(this.member, this.move);
  final int member;
  final ChampionsMove move;
}

/// Cobertura y debilidades de un equipo con las reglas de Champions
/// (tabla de tipos de [ChampionsDamage], habilidades que la calculadora
/// de daño ya modela).
abstract final class ChampionsAnalysis {
  /// Los 18 tipos (sin Astral).
  static final List<String> types = [
    for (final t in ChampionsDamage.types)
      if (t != 'Stellar') t,
  ];

  // Inmunidades por habilidad (mismas que `ChampionsDamage`).
  static const _immune = <String, Set<String>>{
    'levitate': {'Ground'},
    'eelevate': {'Ground'},
    'eartheater': {'Ground'},
    'flashfire': {'Fire'},
    'wellbakedbody': {'Fire'},
    'waterabsorb': {'Water'},
    'stormdrain': {'Water'},
    'dryskin': {'Water'},
    'voltabsorb': {'Electric'},
    'lightningrod': {'Electric'},
    'motordrive': {'Electric'},
    'sapsipper': {'Grass'},
  };

  // Habilidades que reducen a la mitad el daño de ciertos tipos.
  static const _halve = <String, Set<String>>{
    'thickfat': {'Fire', 'Ice'},
    'heatproof': {'Fire'},
    'purifyingsalt': {'Ghost'},
    'waterbubble': {'Fire'},
  };

  /// Multiplicador de un tipo de ataque contra [types] (dos tipos como mucho).
  static double typeMultiplier(String attack, List<String> defTypes) {
    var m = 1.0;
    for (final t in defTypes) {
      final e = ChampionsDamage.effectiveness(attack, t);
      if (e == null) return 0;
      m *= e > 0 ? 2 : (e < 0 ? 0.5 : 1);
    }
    return m;
  }

  /// Defensa de [m] (con su Mega si la lleva) frente al tipo [attack].
  static DefenseCell defense(ChampionsBuild m, String attack) {
    final s = m.battleSpecies;
    if (s == null) return const DefenseCell(1);
    final base = typeMultiplier(attack, s.types);
    final ab = m.battleAbility;
    final item = m.item;
    if (_immune[ab]?.contains(attack) ?? false) {
      return DefenseCell(0, changedBy: base == 0 ? '' : ab);
    }
    if (attack == 'Ground' && item == 'airballoon' && base != 0) {
      return const DefenseCell(0, changedBy: 'airballoon');
    }
    if (ab == 'wonderguard' && base <= 1) {
      return DefenseCell(0, changedBy: base == 0 ? '' : ab);
    }
    if (base != 0 && (_halve[ab]?.contains(attack) ?? false)) {
      return DefenseCell(base / 2, changedBy: ab);
    }
    return DefenseCell(base);
  }

  /// Matriz [tipo][miembro] de [defense].
  static List<List<DefenseCell>> matrix(List<ChampionsBuild> team) => [
    for (final t in types) [for (final m in team) defense(m, t)],
  ];

  /// Cuántos miembros son débiles / resisten (o son inmunes) por tipo.
  static ({int weak, int resist, int immune}) totals(List<DefenseCell> row) => (
    weak: row.where((c) => c.weak).length,
    resist: row.where((c) => c.mult > 0 && c.mult < 1).length,
    immune: row.where((c) => c.mult == 0).length,
  );

  /// Movimientos ofensivos de cada miembro que son supereficaces contra cada
  /// tipo (por tipo defensor, de uno solo). Los movimientos de estado y de
  /// daño fijo no cuentan.
  static Map<String, List<CoverageHit>> offense(List<ChampionsBuild> team) {
    final out = {for (final t in types) t: <CoverageHit>[]};
    for (final (i, b) in team.indexed) {
      final seen = <String>{};
      for (final id in b.moves) {
        final mv = ChampionsDex.move(id);
        if (mv == null ||
            mv.isStatus ||
            mv.extra['fixed'] != null ||
            mv.extra['ohko'] != null ||
            !seen.add(id)) {
          continue;
        }
        for (final t in types) {
          final e = ChampionsDamage.effectiveness(mv.type, t);
          if ((e != null && e > 0) || (mv.id == 'freezedry' && t == 'Water')) {
            out[t]!.add(CoverageHit(i, mv));
          }
        }
      }
    }
    return out;
  }

  /// Tipos que el equipo no golpea supereficaz con ningún movimiento.
  static List<String> uncovered(List<ChampionsBuild> team) {
    final o = offense(team);
    return [
      for (final t in types)
        if (o[t]!.isEmpty) t,
    ];
  }
}

/// Velocidad de una especie a nivel 50 con tres valores de referencia.
class SpeedEntry {
  const SpeedEntry(this.species, this.min, this.neutral, this.max);
  final ChampionsSpecies species;

  /// 0 puntos y naturaleza que baja la Velocidad.
  final int min;

  /// 32 puntos y naturaleza neutra.
  final int neutral;

  /// 32 puntos y naturaleza que sube la Velocidad.
  final int max;
}

/// Orden de velocidad con las estadísticas de Champions ([ChampionsStats]).
abstract final class ChampionsSpeed {
  /// Referencias de comparación.
  static const benchmarks = ['min', 'neutral', 'max'];

  static final int _plusNature = _findNature(11);
  static final int _minusNature = _findNature(9);

  /// Una naturaleza que sube / baja la Velocidad (para las referencias).
  static int get plusNature => _plusNature;
  static int get minusNature => _minusNature;

  static int _findNature(int tenths) {
    for (var n = 0; n < 25; n++) {
      if (StatCalc.natureTenths(n, 5) == tenths) return n;
    }
    return -1;
  }

  static int speedOf(ChampionsSpecies s, {required int sp, int nature = -1}) =>
      ChampionsStats.stat(5, base: s.baseStats[5], sp: sp, nature: nature);

  static SpeedEntry entry(ChampionsSpecies s) => SpeedEntry(
    s,
    speedOf(s, sp: 0, nature: _minusNature),
    speedOf(s, sp: ChampionsStats.maxPerStat),
    speedOf(s, sp: ChampionsStats.maxPerStat, nature: _plusNature),
  );

  /// Valor de referencia [bench] (`min`, `neutral` o `max`) de [e].
  static int benchmark(SpeedEntry e, String bench) => switch (bench) {
    'min' => e.min,
    'neutral' => e.neutral,
    _ => e.max,
  };

  /// Todas las especies permitidas en la regulación vigente, con sus Megas
  /// permitidas.
  static List<SpeedEntry> entries() => [
    for (final s in ChampionsDex.allowedSpecies()) ...[
      entry(s),
      for (final m in ChampionsDex.allowedMegas(s)) entry(m),
    ],
  ];

  /// Ordenadas de más rápida a más lenta (al revés con Espacio Raro) según
  /// la referencia [bench].
  static List<SpeedEntry> sorted(
    List<SpeedEntry> list, {
    String bench = 'max',
    bool trickRoom = false,
  }) {
    final out = [...list]
      ..sort((a, b) {
        final c = benchmark(b, bench).compareTo(benchmark(a, bench));
        return c != 0 ? c : a.species.num.compareTo(b.species.num);
      });
    return trickRoom ? out.reversed.toList() : out;
  }

  /// Aplica Pañuelo Elegido (×1,5), Viento Afín (×2) y parálisis (×0,5) con el
  /// redondeo de Showdown (modificadores de 4096 encadenados).
  static int modify(
    int speed, {
    bool scarf = false,
    bool tailwind = false,
    bool paralysis = false,
  }) {
    var mod = 4096;
    int chain(int next) => (mod * next + 2048) >> 12;
    if (scarf) mod = chain(6144);
    if (tailwind) mod = chain(8192);
    if (paralysis) mod = chain(2048);
    return (speed * mod + 2048 - 1) ~/ 4096;
  }

  /// Velocidad final de un miembro del equipo.
  static int buildSpeed(ChampionsBuild b) => b.stats[5];
}
