import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

void main() {
  Pkm mon(PkFormat f, int version) {
    final pk = Pkm.fromDecrypted(f, Uint8List(f.partySize));
    pk.version = version;
    return pk;
  }

  OriginSymbol? sym(PkFormat f, int v, GameVersion g) => OriginSymbols.of(mon(f, v), g);

  test('cada origen da su símbolo', () {
    const cases = <(PkFormat, int, GameVersion, OriginSymbol)>[
      (PkFormat.pk6, 24, GameVersion.xy, OriginSymbol.pentagon),
      (PkFormat.pk6, 27, GameVersion.omegaRubyAlphaSapphire, OriginSymbol.pentagon),
      (PkFormat.pk7, 30, GameVersion.sunMoon, OriginSymbol.alola),
      (PkFormat.pk7, 33, GameVersion.ultraSunUltraMoon, OriginSymbol.alola),
      (PkFormat.pk7, 41, GameVersion.ultraSunUltraMoon, OriginSymbol.gameBoy), // Cristal VC
      (PkFormat.pk8, 34, GameVersion.swordShield, OriginSymbol.goSymbol),
      (PkFormat.pk8, 42, GameVersion.swordShield, OriginSymbol.letsGo),
      (PkFormat.pk8, 44, GameVersion.swordShield, OriginSymbol.galar),
      (PkFormat.pb8, 48, GameVersion.brilliantDiamondShiningPearl, OriginSymbol.sinnoh),
      (PkFormat.pa8, 47, GameVersion.legendsArceus, OriginSymbol.hisui),
      (PkFormat.pk9, 50, GameVersion.scarletViolet, OriginSymbol.paldea),
      (PkFormat.pa9, 52, GameVersion.legendsZA, OriginSymbol.luminalia),
    ];
    for (final (f, v, g, s) in cases) {
      expect(sym(f, v, g), s, reason: '$f v$v');
    }
  });

  test('Gen 3–5, GameCube y Gen 1–2: sin símbolo', () {
    for (final v in [1, 2, 3, 4, 5, 7, 8, 10, 11, 12, 15, 20, 21, 22, 23]) {
      expect(sym(PkFormat.pk3, v, GameVersion.emerald), isNull, reason: 'pk3 v$v');
      expect(sym(PkFormat.pk4, v, GameVersion.platinum), isNull, reason: 'pk4 v$v');
      expect(sym(PkFormat.pk5, v, GameVersion.black2White2), isNull, reason: 'pk5 v$v');
      // Aunque se transfiera a un juego moderno, el formato de origen no lo cambia: los PK8 con versión de Gen 3–5 tampoco.
      expect(sym(PkFormat.pk8, v, GameVersion.swordShield), isNull, reason: 'pk8 v$v');
    }
    expect(sym(PkFormat.pk3, 15, GameVersion.colosseum), isNull); // CXD
    expect(sym(PkFormat.pk3, 15, GameVersion.xd), isNull);
    expect(sym(PkFormat.pk2, 41, GameVersion.crystal), isNull);
    expect(sym(PkFormat.pk1, 35, GameVersion.redBlue), isNull);
  });

  test('Let\'s Go y Game Boy no salen en su propio juego', () {
    expect(sym(PkFormat.pb7, 42, GameVersion.letsGo), isNull);
    expect(sym(PkFormat.pb7, 43, GameVersion.letsGo), isNull);
    expect(sym(PkFormat.pk8, 43, GameVersion.swordShield), OriginSymbol.letsGo);
    expect(sym(PkFormat.pk7, 36, GameVersion.crystal), isNull);
    expect(sym(PkFormat.pk7, 36, GameVersion.sunMoon), OriginSymbol.gameBoy);
  });

  test('En Espada/Escudo, Sinnoh/Hisui/Paldea salen como Galar', () {
    expect(sym(PkFormat.pk8, 48, GameVersion.swordShield), OriginSymbol.galar);
    expect(sym(PkFormat.pk8, 49, GameVersion.swordShield), OriginSymbol.galar);
    expect(sym(PkFormat.pk8, 47, GameVersion.swordShield), OriginSymbol.galar);
    expect(sym(PkFormat.pk8, 50, GameVersion.swordShield), OriginSymbol.galar);
    expect(sym(PkFormat.pk8, 48, GameVersion.brilliantDiamondShiningPearl), OriginSymbol.sinnoh);
  });

  test('listo para combatir: solo PK8 con BattleVersion', () {
    final pk = mon(PkFormat.pk8, 44);
    expect(OriginSymbols.battleReady(pk), isFalse);
    pk.data[0xDF] = 44;
    expect(OriginSymbols.battleReady(pk), isTrue);
    expect(OriginSymbols.battleReady(mon(PkFormat.pk9, 50)), isFalse);
  });

  test('nombres de juego de origen', () {
    expect(OriginSymbols.gameName(41, es: false), 'Pokémon Crystal');
    expect(OriginSymbols.gameName(34, es: true), 'Pokémon GO');
    expect(OriginSymbols.gameName(44, es: false), 'Pokémon Sword');
  });
}
