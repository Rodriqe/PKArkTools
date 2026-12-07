import '../data/generated/pokewalker_data.dart';

/// Cómo se desbloquea una ruta del Pokéwalker de HGSS.
enum WalkerUnlock {
  /// Alcanzar [WalkerCourse.watts] vatios (y, en las rutas posteriores, tener la Pokédex Nacional).
  watts,
  gts,
  jirachi,
  wifi,
  nintendo,
  event;

  /// Rutas de evento: solo se pueden usar si el save ya las tiene desbloqueadas.
  bool get isEvent => this != watts;
}

/// Una de las 6 ranuras de Pokémon de una ruta (grupos A, A, B, B, C, C).
class WalkerSlot {
  const WalkerSlot({
    required this.species,
    required this.level,
    required this.gender,
    required this.moves,
    required this.steps,
    required this.weight,
    required this.baseFriendship,
  });

  final int species;
  final int level;

  /// 0 macho, 1 hembra, 2 sin género (fijo, como en `EncounterStatic4Pokewalker`).
  final int gender;

  /// Movimientos especiales (los 4 ids; 0 = vacío).
  final List<int> moves;

  /// Pasos necesarios para poder encontrarlo.
  final int steps;

  /// Peso (0–100) frente a un `rand` de 0 a 99.
  final int weight;

  /// Amistad base del entrenador original de la especie.
  final int baseFriendship;
}

/// Un objeto de la lista de 10 de una ruta.
class WalkerItem {
  const WalkerItem(this.item, this.steps, this.weight);

  /// Id de objeto de Gen 4.
  final int item;
  final int steps;
  final int weight;
}

/// Una ruta del Pokéwalker (PKHeX `PokewalkerCourse4`).
class WalkerCourse {
  const WalkerCourse({
    required this.id,
    required this.nameEn,
    required this.nameEs,
    required this.unlock,
    required this.watts,
    required this.needsNationalDex,
    required this.types,
    required this.slots,
    required this.items,
  });

  /// Índice de PKHeX (0 = Refreshing Field … 26 = Amity Meadow); también el bit de desbloqueo del save.
  final int id;
  final String nameEn, nameEs;
  final WalkerUnlock unlock;
  final int watts;
  final bool needsNationalDex;

  /// Tres tipos ventajosos (ids de tipo de PKHeX): bajan un 25 % los pasos que exigen los Pokémon.
  final List<int> types;

  /// 6 ranuras: [0,1] grupo A, [2,3] grupo B, [4,5] grupo C.
  final List<WalkerSlot> slots;

  /// 10 objetos, de más a menos pasos (en este orden se evalúan).
  final List<WalkerItem> items;

  String name(bool spanish) => spanish ? nameEs : nameEn;

  /// Las dos ranuras del grupo [group] (0 = A, 1 = B, 2 = C).
  List<WalkerSlot> group(int group) => [slots[group * 2], slots[group * 2 + 1]];
}

/// Tablas del Pokéwalker de HGSS, generadas por `tool/gen_pokewalker_data.py`.
abstract final class WalkerCourses {
  static const count = 27;

  static List<WalkerCourse>? _all;

  static List<WalkerCourse> get all => _all ??= [for (var i = 0; i < kWalkerCourses.length; i++) _parse(i, kWalkerCourses[i])];

  static WalkerCourse byId(int id) => all[id];

  static WalkerCourse _parse(int id, String line) {
    final f = line.split('|');
    return WalkerCourse(
      id: id,
      nameEn: f[0],
      nameEs: f[1],
      unlock: switch (f[2]) {
        'w' => WalkerUnlock.watts,
        'gts' => WalkerUnlock.gts,
        'jirachi' => WalkerUnlock.jirachi,
        'wifi' => WalkerUnlock.wifi,
        'nintendo' => WalkerUnlock.nintendo,
        _ => WalkerUnlock.event,
      },
      watts: int.parse(f[3]),
      needsNationalDex: f[4] == '1',
      types: [for (final t in f[5].split('.')) int.parse(t)],
      slots: [
        for (final s in f[6].split(';'))
          () {
            final p = s.split(',');
            return WalkerSlot(
              species: int.parse(p[0]),
              level: int.parse(p[1]),
              gender: int.parse(p[2]),
              moves: [for (final m in p[3].split('.')) int.parse(m)],
              steps: int.parse(p[4]),
              weight: int.parse(p[5]),
              baseFriendship: int.parse(p[6]),
            );
          }(),
      ],
      items: [
        for (final s in f[7].split(';'))
          () {
            final p = s.split(',');
            return WalkerItem(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
          }(),
      ],
    );
  }
}
