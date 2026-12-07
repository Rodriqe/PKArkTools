import 'dart:math';

/// EVs de Gen 3–4 y la experiencia que PKHeX exige para haberlos ganado
/// (`EffortExpLegality`, PKHeX GPL-3.0): las vitaminas dan EVs de 10 en 10 hasta 100 por
/// estadística; el resto exige haber vencido Pokémon, y eso da experiencia.
abstract final class EffortRules {
  /// Experiencia mínima que debe haber ganado un Pokémon de Gen 3–4 con [evs] (orden API:
  /// PS, Atq, Def, AtqE, DefE, Vel). [originGen] es la generación del juego de origen.
  static int requiredExp(List<int> evs, int originGen, int currentFormat, {bool pokerus = false}) {
    // Orden de PKHeX: PS, Atq, Def, Vel, AtqE, DefE.
    final order = [evs[0], evs[1], evs[2], evs[5], evs[3], evs[4]];
    var need = 0;
    for (var stat = 0; stat < 6; stat++) {
      final ev = order[stat];
      final vitamin = min((ev ~/ 10) * 10, 100);
      final remaining = ev - vitamin;
      if (remaining == 0) continue;
      need += _minExp(stat, remaining, pokerus, originGen == 3, currentFormat >= 4 && originGen <= 4);
    }
    return need;
  }

  /// `true` si los EVs se explican solo con vitaminas (no exigen experiencia).
  static bool vitaminsOnly(List<int> evs) => evs.every((v) => v == 0 || (v <= 100 && v % 10 == 0));

  static int _minExp(int stat, int required, bool pokerus, bool gen3, bool gen4) {
    final options = <(int, int)>[];
    if (gen4) {
      options.addAll([(1, 1), (5, 1)]);
      if (pokerus) options.addAll([(2, 1), (10, 1)]);
    }
    if (gen3) {
      switch (stat) {
        case 0 || 1 || 3:
          options.addAll([(1, 1), (2, 1)]);
          if (pokerus) options.add((4, 1));
        case 2:
          options.addAll([(1, 4), (2, 3), (4, 3)]);
          if (pokerus) options.add((8, 3));
        case 4:
          options.addAll([(1, 3), (2, 3)]);
          if (pokerus) options.add((4, 3));
        default:
          options.addAll([(1, 2), (2, 2)]);
          if (pokerus) options.add((4, 2));
      }
    }
    const inf = 1 << 28;
    final best = List<int>.filled(required + 1, inf)..[0] = 0;
    for (var ev = 0; ev <= required; ev++) {
      if (best[ev] >= inf) continue;
      for (final (e, x) in options) {
        final next = ev + e;
        if (next > required) continue;
        if (best[ev] + x < best[next]) best[next] = best[ev] + x;
      }
    }
    return best[required];
  }
}
