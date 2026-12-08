import 'dart:math';
import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'living_dex_test.dart' show syntheticSaves;

/// Entrenadores ficticios de las pruebas de 2.7 y 2.8.
const trainerA = SynthTrainer(name: 'Prueba', tid: 4242, sid: 31337, gender: 1);
const trainerB = SynthTrainer(name: 'Tester', tid: 60123, sid: 999, gender: 0);

/// Saves de ejemplo de los juegos principales (código → juego, bytes) de un entrenador.
Map<String, (GameVersion, Uint8List)> v27Saves(SynthTrainer t) => {
      for (final (code, game, raw) in syntheticSaves(t))
        if (!game.isColosseumOrXd) code: (game, raw),
    };

/// Save de [code] relleno con Pokémon legales de la Living Dex (la «partida jugada»).
Uint8List filled(Uint8List raw, {int seed = 3, DateTime? today}) {
  final ed = SaveEditor.open(raw);
  LivingDex.apply(ed, LivingDex.plan(ed), language: 2, random: Random(seed), today: today ?? DateTime(2026, 11, 29));
  return ed.build();
}

/// Primeras [n] referencias de caja ocupadas de [ed] (de la caja 0 en adelante), saltando de [step] en [step].
List<SlotRef> boxRefs(SaveEditor ed, int n, {int step = 1}) {
  final out = <SlotRef>[];
  var k = 0;
  for (var b = 0; b < ed.boxCount && out.length < n; b++) {
    for (var s = 0; s < ed.boxSlotCount && out.length < n; s++) {
      if (ed.get(SlotRef.box(b, s)) != null && k++ % step == 0) out.add(SlotRef.box(b, s));
    }
  }
  return out;
}

int idCounter = 0;
String testBoxId() => 'tb${(++idCounter).toRadixString(16).padLeft(6, '0')}';
