import 'save_editor.dart';

/// Región de un juego de medallas de gimnasio.
enum BadgeRegion { kanto, johto, hoenn, sinnoh, unova, kalos }

/// Una medalla de gimnasio de una región.
///
/// [key] es un identificador estable (`region-nombre`, p. ej. `johto-zephyr`)
/// que usa la interfaz para elegir su icono. [bit] es la posición que ocupa en
/// el campo del save; [slot] el orden de los gimnasios (0 = primero).
class BadgeDef {
  const BadgeDef(this.region, this.key, this.nameEn, this.nameEs);

  final BadgeRegion region;
  final String key;
  final String nameEn;
  final String nameEs;

  String name(bool es) => es ? nameEs : nameEn;

  @override
  String toString() => key;
}

/// Medallas de cada región en el orden de los gimnasios.
///
/// Nombres en español de WikiDex / los textos de los juegos (los de Teselia,
/// Sinnoh y Kalos varían en la traducción; ver docs/usuario/editor.md).
abstract final class BadgeTables {
  static const kanto = [
    BadgeDef(BadgeRegion.kanto, 'kanto-boulder', 'Boulder', 'Roca'),
    BadgeDef(BadgeRegion.kanto, 'kanto-cascade', 'Cascade', 'Cascada'),
    BadgeDef(BadgeRegion.kanto, 'kanto-thunder', 'Thunder', 'Trueno'),
    BadgeDef(BadgeRegion.kanto, 'kanto-rainbow', 'Rainbow', 'Arcoíris'),
    BadgeDef(BadgeRegion.kanto, 'kanto-soul', 'Soul', 'Alma'),
    BadgeDef(BadgeRegion.kanto, 'kanto-marsh', 'Marsh', 'Pantano'),
    BadgeDef(BadgeRegion.kanto, 'kanto-volcano', 'Volcano', 'Volcán'),
    BadgeDef(BadgeRegion.kanto, 'kanto-earth', 'Earth', 'Tierra'),
  ];

  static const johto = [
    BadgeDef(BadgeRegion.johto, 'johto-zephyr', 'Zephyr', 'Céfiro'),
    BadgeDef(BadgeRegion.johto, 'johto-hive', 'Hive', 'Colmena'),
    BadgeDef(BadgeRegion.johto, 'johto-plain', 'Plain', 'Planicie'),
    BadgeDef(BadgeRegion.johto, 'johto-fog', 'Fog', 'Niebla'),
    BadgeDef(BadgeRegion.johto, 'johto-storm', 'Storm', 'Tormenta'),
    BadgeDef(BadgeRegion.johto, 'johto-mineral', 'Mineral', 'Mineral'),
    BadgeDef(BadgeRegion.johto, 'johto-glacier', 'Glacier', 'Glaciar'),
    BadgeDef(BadgeRegion.johto, 'johto-rising', 'Rising', 'Dragón'),
  ];

  static const hoenn = [
    BadgeDef(BadgeRegion.hoenn, 'hoenn-stone', 'Stone', 'Piedra'),
    BadgeDef(BadgeRegion.hoenn, 'hoenn-knuckle', 'Knuckle', 'Puño'),
    BadgeDef(BadgeRegion.hoenn, 'hoenn-dynamo', 'Dynamo', 'Dinamo'),
    BadgeDef(BadgeRegion.hoenn, 'hoenn-heat', 'Heat', 'Calor'),
    BadgeDef(BadgeRegion.hoenn, 'hoenn-balance', 'Balance', 'Equilibrio'),
    BadgeDef(BadgeRegion.hoenn, 'hoenn-feather', 'Feather', 'Pluma'),
    BadgeDef(BadgeRegion.hoenn, 'hoenn-mind', 'Mind', 'Mente'),
    BadgeDef(BadgeRegion.hoenn, 'hoenn-rain', 'Rain', 'Lluvia'),
  ];

  static const sinnoh = [
    BadgeDef(BadgeRegion.sinnoh, 'sinnoh-coal', 'Coal', 'Lignito'),
    BadgeDef(BadgeRegion.sinnoh, 'sinnoh-forest', 'Forest', 'Bosque'),
    BadgeDef(BadgeRegion.sinnoh, 'sinnoh-cobble', 'Cobble', 'Adoquín'),
    BadgeDef(BadgeRegion.sinnoh, 'sinnoh-fen', 'Fen', 'Ciénaga'),
    BadgeDef(BadgeRegion.sinnoh, 'sinnoh-relic', 'Relic', 'Reliquia'),
    BadgeDef(BadgeRegion.sinnoh, 'sinnoh-mine', 'Mine', 'Mina'),
    BadgeDef(BadgeRegion.sinnoh, 'sinnoh-icicle', 'Icicle', 'Carámbano'),
    BadgeDef(BadgeRegion.sinnoh, 'sinnoh-beacon', 'Beacon', 'Faro'),
  ];

  /// Negro y Blanco.
  static const unovaBw = [
    BadgeDef(BadgeRegion.unova, 'unova-trio', 'Trio', 'Trío'),
    BadgeDef(BadgeRegion.unova, 'unova-basic', 'Basic', 'Base'),
    BadgeDef(BadgeRegion.unova, 'unova-insect', 'Insect', 'Élitro'),
    BadgeDef(BadgeRegion.unova, 'unova-bolt', 'Bolt', 'Voltio'),
    BadgeDef(BadgeRegion.unova, 'unova-quake', 'Quake', 'Temblor'),
    BadgeDef(BadgeRegion.unova, 'unova-jet', 'Jet', 'Jet'),
    BadgeDef(BadgeRegion.unova, 'unova-freeze', 'Freeze', 'Candelizo'),
    BadgeDef(BadgeRegion.unova, 'unova-legend', 'Legend', 'Leyenda'),
  ];

  /// Negro 2 y Blanco 2.
  static const unovaB2w2 = [
    BadgeDef(BadgeRegion.unova, 'unova-basic', 'Basic', 'Base'),
    BadgeDef(BadgeRegion.unova, 'unova-toxic', 'Toxic', 'Ponzoña'),
    BadgeDef(BadgeRegion.unova, 'unova-insect', 'Insect', 'Élitro'),
    BadgeDef(BadgeRegion.unova, 'unova-bolt', 'Bolt', 'Voltio'),
    BadgeDef(BadgeRegion.unova, 'unova-quake', 'Quake', 'Temblor'),
    BadgeDef(BadgeRegion.unova, 'unova-jet', 'Jet', 'Jet'),
    BadgeDef(BadgeRegion.unova, 'unova-legend', 'Legend', 'Leyenda'),
    BadgeDef(BadgeRegion.unova, 'unova-wave', 'Wave', 'Ola'),
  ];

  static const kalos = [
    BadgeDef(BadgeRegion.kalos, 'kalos-bug', 'Bug', 'Insecto'),
    BadgeDef(BadgeRegion.kalos, 'kalos-cliff', 'Cliff', 'Muro'),
    BadgeDef(BadgeRegion.kalos, 'kalos-rumble', 'Rumble', 'Lid'),
    BadgeDef(BadgeRegion.kalos, 'kalos-plant', 'Plant', 'Hoja'),
    BadgeDef(BadgeRegion.kalos, 'kalos-voltage', 'Voltage', 'Voltaje'),
    BadgeDef(BadgeRegion.kalos, 'kalos-fairy', 'Fairy', 'Hada'),
    BadgeDef(BadgeRegion.kalos, 'kalos-psychic', 'Psychic', 'Psique'),
    BadgeDef(BadgeRegion.kalos, 'kalos-iceberg', 'Iceberg', 'Iceberg'),
  ];

  /// Todas las medallas con icono (para comprobar la cobertura).
  static List<BadgeDef> get all => [
        ...kanto,
        ...johto,
        ...hoenn,
        ...sinnoh,
        ...unovaBw,
        ...unovaB2w2.where((b) => !unovaBw.any((o) => o.key == b.key)),
        ...kalos,
      ];
}

/// Medallas de una región tal y como las guarda el juego.
///
/// [bits] da, para cada medalla de [defs] (en orden de gimnasio), la posición
/// que ocupa en el campo del save (en Oro/Plata/Cristal, Mineral va antes que
/// Tormenta).
class BadgeGroup {
  BadgeGroup(this.region, this.defs, this.bits, this._get, this._set) : assert(defs.length == bits.length);

  final BadgeRegion region;
  final List<BadgeDef> defs;
  final List<int> bits;
  final bool Function(int bit) _get;
  final void Function(int bit, bool value) _set;

  bool isSet(int slot) => _get(bits[slot]);
  void setBadge(int slot, bool value) => _set(bits[slot], value);
  int get count => [for (var i = 0; i < defs.length; i++) if (isSet(i)) i].length;

  /// Estado de cada medalla, en orden de gimnasio.
  List<bool> get states => [for (var i = 0; i < defs.length; i++) isSet(i)];
}

/// Medallas editables de un save. Solo toca los flags de medalla: el resto de
/// la historia (líderes vencidos, eventos, Pokédex…) no cambia.
class BadgeStore {
  const BadgeStore(this.groups);
  final List<BadgeGroup> groups;

  BadgeGroup? group(BadgeRegion r) {
    for (final g in groups) {
      if (g.region == r) return g;
    }
    return null;
  }

  /// Estado de la medalla [key] o null si el juego no la guarda.
  bool? get(String key) {
    for (final g in groups) {
      for (var i = 0; i < g.defs.length; i++) {
        if (g.defs[i].key == key) return g.isSet(i);
      }
    }
    return null;
  }

  /// Pone o quita la medalla [key]. Lanza [SaveEditException] si no existe en el juego.
  void set(String key, bool value) {
    for (final g in groups) {
      for (var i = 0; i < g.defs.length; i++) {
        if (g.defs[i].key == key) return g.setBadge(i, value);
      }
    }
    throw SaveEditException('Este juego no guarda la medalla $key.');
  }

  /// Todas las medallas de [r] (o de todas las regiones si es null).
  void setAll(bool value, {BadgeRegion? region}) {
    for (final g in groups) {
      if (region != null && g.region != region) continue;
      for (var i = 0; i < g.defs.length; i++) {
        g.setBadge(i, value);
      }
    }
  }
}

const List<int> _identityBits = [0, 1, 2, 3, 4, 5, 6, 7];

/// Campo de 8 bits en un byte de [data] (bit = posición de la medalla).
BadgeGroup byteBadges(BadgeRegion region, List<BadgeDef> defs, int Function() read, void Function(int) write,
        {List<int> bits = _identityBits}) =>
    BadgeGroup(region, defs, bits, (b) => (read() >> b) & 1 == 1, (b, v) {
      final cur = read();
      write(v ? cur | (1 << b) : cur & ~(1 << b));
    });

/// Medallas de Gen 2: Johto (Mineral antes que Tormenta) y Kanto.
const List<int> gen2JohtoBits = [0, 1, 2, 3, 5, 4, 6, 7];
