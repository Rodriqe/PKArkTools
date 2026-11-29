import '../pkm/pk_format.dart';
import '../pkm/pkm.dart';
import 'game.dart';

/// Símbolo regional de origen que los juegos muestran junto al Pokémon
/// (nombres de WikiDex «Símbolo regional»). Gen 3–5 y GameCube no tienen.
enum OriginSymbol { pentagon, alola, gameBoy, goSymbol, letsGo, galar, sinnoh, hisui, paldea, luminalia }

/// Qué símbolo de origen lleva un Pokémon, con la misma lógica que la marca
/// de origen de PKHeX: sale de la versión de origen y del formato del Pokémon
/// (los formatos de Gen 1–5 no muestran ninguno), nunca se adivina.
///
/// Limitación: PKHeX no distingue los Pokémon de Game Boy Advance traídos
/// desde FireRed/LeafGreen de Switch (sus ids de versión son los de Gen 3 y
/// el formato ya no es PK3), así que no hay símbolo de Game Boy Advance.
abstract final class OriginSymbols {
  /// Símbolo de [pk] cuando está en [game] (el juego del save), o null.
  ///
  /// - Let's Go y Game Boy no se muestran en su propio juego, solo tras
  ///   transferir (en Let's Go queda el formato PB7; los PK1/PK2 no tienen).
  /// - En Espada/Escudo, Sinnoh/Hisui/Paldea/Luminalia se muestran como Galar.
  static OriginSymbol? of(Pkm pk, GameVersion game) =>
      forVersion(pk.version, generation: pk.format.generation, game: game, isPb7: pk.format == PkFormat.pb7);

  static OriginSymbol? forVersion(int version, {required int generation, required GameVersion game, bool isPb7 = false}) {
    if (generation < 6) return null;
    final s = switch (version) {
      24 || 25 || 26 || 27 => OriginSymbol.pentagon,
      30 || 31 || 32 || 33 => OriginSymbol.alola,
      34 => OriginSymbol.goSymbol,
      >= 35 && <= 41 => OriginSymbol.gameBoy,
      42 || 43 => OriginSymbol.letsGo,
      44 || 45 => OriginSymbol.galar,
      47 => OriginSymbol.hisui,
      48 || 49 => OriginSymbol.sinnoh,
      50 || 51 => OriginSymbol.paldea,
      52 => OriginSymbol.luminalia,
      _ => null,
    };
    if (s == null) return null;
    if (s == OriginSymbol.letsGo && (game == GameVersion.letsGo || isPb7)) return null;
    if (s == OriginSymbol.gameBoy && game.generation <= 2) return null;
    if (game == GameVersion.swordShield &&
        (s == OriginSymbol.sinnoh || s == OriginSymbol.hisui || s == OriginSymbol.paldea || s == OriginSymbol.luminalia)) {
      return OriginSymbol.galar;
    }
    return s;
  }

  /// «Listo para combatir» de Espada/Escudo (estrella de ocho puntas): byte
  /// BattleVersion de PK8 (0xDF) distinto de 0. Solo existe en PK8.
  static bool battleReady(Pkm pk) => pk.format == PkFormat.pk8 && pk.data[0xDF] != 0;

  static const Map<int, (String es, String en)> _extra = {
    34: ('Pokémon GO', 'Pokémon GO'),
    35: ('Pokémon Rojo', 'Pokémon Red'),
    36: ('Pokémon Verde', 'Pokémon Green'),
    37: ('Pokémon Azul', 'Pokémon Blue'),
    38: ('Pokémon Amarillo', 'Pokémon Yellow'),
    39: ('Pokémon Oro', 'Pokémon Gold'),
    40: ('Pokémon Plata', 'Pokémon Silver'),
    41: ('Pokémon Cristal', 'Pokémon Crystal'),
  };

  /// Nombre del juego de origen de [version]: se
  /// devuelve tal cual lo escribe el juego (null si no se conoce).
  static String? gameName(int version, {required bool es}) {
    final e = _extra[version];
    if (e != null) return es ? e.$1 : e.$2;
    return es ? GameTitles.nameEs(version) : GameTitles.nameEn(version);
  }
}
