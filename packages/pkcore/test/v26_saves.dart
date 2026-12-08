import 'dart:math';
import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'living_dex_test.dart' show syntheticSaves;

/// Saves de ejemplo de las pruebas de 2.6: los de la Living Dex y los juegos que comparten formato con ellos
/// pero tienen su propia versión (Amarillo, Oro/Plata, Rubí/Zafiro, Diamante/Perla, Negro/Blanco, Sol/Luna).
List<(String, GameVersion, Uint8List)> v26Saves(SynthTrainer t) {
  SynthTrainer gb(SynthTrainer t) => SynthTrainer(name: t.name.toUpperCase().substring(0, min(7, t.name.length)), tid: t.tid, gender: t.gender);
  SynthTrainer v(SynthTrainer t, int id) => SynthTrainer(name: t.name, tid: t.tid, sid: t.sid, gender: t.gender, versionId: id);
  return [
    ...syntheticSaves(t),
    ('y', GameVersion.yellow, SyntheticSaves.gen1(yellow: true, trainer: gb(t))),
    ('gs', GameVersion.goldSilver, SyntheticSaves.gen2(trainer: gb(t))),
    ('rs', GameVersion.rubySapphire, SyntheticSaves.gen3(game: GameVersion.rubySapphire, trainer: t)),
    ('dp', GameVersion.diamondPearl, SyntheticSaves.gen4(layout: Gen4Layout.dp, trainer: t)),
    ('bw', GameVersion.blackWhite, SyntheticSaves.gen5(layout: Gen5Layout.bw, trainer: v(t, 21))),
    ('sm', GameVersion.sunMoon, SyntheticSaves.ctr(layout: CtrLayout.sm, trainer: v(t, 30))),
  ];
}
