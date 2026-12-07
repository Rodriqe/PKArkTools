import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

/// Save sintético de un juego principal (Gen 1–9) para los tests de la 2.5.
class V25Fixture {
  const V25Fixture(this.name, this.game, this.build);
  final String name;
  final GameVersion game;

  /// Construye el save con el equipo y las cajas dados.
  final Uint8List Function(List<SynthMon> party, Map<int, List<SynthMon?>> boxes) build;
}

/// Un save sintético por cada juego de las generaciones 1 a 9 (versión concreta
/// cuando el juego comparte editor, p. ej. Rubí/Zafiro y Esmeralda).
final List<V25Fixture> v25Fixtures = [
  V25Fixture('Rojo/Azul', GameVersion.redBlue, (p, b) => SyntheticSaves.gen1(party: p, boxes: _gb(b))),
  V25Fixture('Amarillo', GameVersion.yellow, (p, b) => SyntheticSaves.gen1(yellow: true, party: p, boxes: _gb(b))),
  V25Fixture('Oro/Plata', GameVersion.goldSilver, (p, b) => SyntheticSaves.gen2(party: p, boxes: _gb(b))),
  V25Fixture('Cristal', GameVersion.crystal, (p, b) => SyntheticSaves.gen2(crystal: true, party: p, boxes: _gb(b))),
  V25Fixture('Rubí/Zafiro', GameVersion.rubySapphire,
      (p, b) => SyntheticSaves.gen3(game: GameVersion.rubySapphire, party: p, boxes: b)),
  V25Fixture('Esmeralda', GameVersion.emerald, (p, b) => SyntheticSaves.gen3(party: p, boxes: b)),
  V25Fixture('Rojo Fuego/Verde Hoja', GameVersion.fireRedLeafGreen,
      (p, b) => SyntheticSaves.gen3(game: GameVersion.fireRedLeafGreen, party: p, boxes: b)),
  V25Fixture('Diamante/Perla', GameVersion.diamondPearl,
      (p, b) => SyntheticSaves.gen4(layout: Gen4Layout.dp, party: p, boxes: b)),
  V25Fixture('Platino', GameVersion.platinum, (p, b) => SyntheticSaves.gen4(party: p, boxes: b)),
  V25Fixture('HeartGold/SoulSilver', GameVersion.heartGoldSoulSilver,
      (p, b) => SyntheticSaves.gen4(layout: Gen4Layout.hgss, party: p, boxes: b)),
  V25Fixture('Negro/Blanco', GameVersion.blackWhite, (p, b) => SyntheticSaves.gen5(party: p, boxes: b)),
  V25Fixture('Negro 2/Blanco 2', GameVersion.black2White2,
      (p, b) => SyntheticSaves.gen5(layout: Gen5Layout.b2w2, party: p, boxes: b)),
  V25Fixture('X/Y', GameVersion.xy, (p, b) => SyntheticSaves.ctr(layout: CtrLayout.xy, party: p, boxes: b)),
  V25Fixture('Rubí Omega/Zafiro Alfa', GameVersion.omegaRubyAlphaSapphire, (p, b) => SyntheticSaves.ctr(party: p, boxes: b)),
  V25Fixture('Sol/Luna', GameVersion.sunMoon, (p, b) => SyntheticSaves.ctr(layout: CtrLayout.sm, party: p, boxes: b)),
  V25Fixture('Ultrasol/Ultraluna', GameVersion.ultraSunUltraMoon,
      (p, b) => SyntheticSaves.ctr(layout: CtrLayout.usum, party: p, boxes: b)),
  V25Fixture("Let's Go", GameVersion.letsGo, (p, b) => SyntheticSaves.letsGo(party: p, boxes: b)),
  V25Fixture('Espada/Escudo', GameVersion.swordShield, (p, b) => SyntheticSaves.swordShield(party: p, boxes: b)),
  V25Fixture('Diamante Brillante/Perla Reluciente', GameVersion.brilliantDiamondShiningPearl,
      (p, b) => SyntheticSaves.bdsp(party: p, boxes: b)),
  V25Fixture('Leyendas Arceus', GameVersion.legendsArceus, (p, b) => SyntheticSaves.legendsArceus(party: p, boxes: b)),
  V25Fixture('Escarlata/Púrpura', GameVersion.scarletViolet, (p, b) => SyntheticSaves.scarletViolet(party: p, boxes: b)),
  V25Fixture('Leyendas Z-A', GameVersion.legendsZA, (p, b) => SyntheticSaves.legendsZA(party: p, boxes: b)),
];

/// Las cajas de Gen 1/2 solo admiten `SynthMon` (sin huecos nulos).
Map<int, List<SynthMon>> _gb(Map<int, List<SynthMon?>> b) =>
    {for (final e in b.entries) e.key: [for (final m in e.value) ?m]};
