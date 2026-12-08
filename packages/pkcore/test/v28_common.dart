import 'dart:math';
import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'v26_saves.dart';
import 'v27_common.dart';

/// Saves de ejemplo de 2.8 (código → juego, bytes), con los de 2.6 incluidos.
Map<String, (GameVersion, Uint8List)> v28Saves(SynthTrainer t) => {
      for (final (code, game, raw) in v26Saves(t))
        if (!game.isColosseumOrXd) code: (game, raw),
    };

/// Todos los Pokémon de las cajas de [ed].
List<Pkm> allBoxMons(SaveEditor ed) => [
      for (var b = 0; b < ed.boxCount; b++)
        for (var s = 0; s < ed.boxSlotCount; s++)
          if (ed.get(SlotRef.box(b, s)) != null) ed.get(SlotRef.box(b, s))!,
    ];

/// Dos padres de la guardería de [mons] con un Ditto (si hay), de la especie [species].
(Pkm, Pkm)? dittoPair(List<Pkm> mons, int species) {
  final p = mons.where((m) => m.species == species && m.form == 0).firstOrNull;
  final d = mons.where((m) => m.species == 132).firstOrNull;
  if (p == null || d == null) return null;
  return (p, d);
}

/// Un macho y una hembra de la misma especie (los sexos salen del PID, así que se buscan en las cajas).
(Pkm, Pkm)? sexPair(List<Pkm> mons, GameVersion game) {
  for (final a in mons) {
    for (final b in mons) {
      if (a.gender == 0 && b.gender == 1 && EggMaker.check(a, b, game).ok && a.species != 132 && b.species != 132) return (a, b);
    }
  }
  return null;
}

Random seeded(int s) => Random(s);
