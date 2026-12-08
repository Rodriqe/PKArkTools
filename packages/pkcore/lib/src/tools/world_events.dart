
import '../data/game_data.dart';
import '../edit/events.dart';
import '../edit/save_edits.dart';
import '../edit/save_editor.dart';
import '../model/game.dart';
import '../util/bytes.dart';

/// Tipo de acción de «Eventos del mundo».
enum WorldKind { clock, staticEncounter, official }

/// Un cambio de flag, con el nombre en inglés que PKHeX le da (se comprueba antes de aplicarlo).
class WorldFlag {
  const WorldFlag(this.index, this.label, this.value);
  final int index;
  final String label;
  final bool value;
}

/// Un cambio de constante (variable de eventos).
class WorldWork {
  const WorldWork(this.index, this.label, this.value);
  final int index;
  final String label;
  final int value;
}

/// Una acción del mundo: flags, constantes y objetos clave que cambian, ya validados contra las etiquetas de PKHeX.
class WorldAction {
  const WorldAction({
    required this.id,
    required this.kind,
    required this.titleEs,
    required this.titleEn,
    required this.noteEs,
    required this.noteEn,
    this.flags = const [],
    this.work = const [],
    this.items = const [],
    this.species = 0,
    required this.done,
  });

  final String id;
  final WorldKind kind;
  final String titleEs, titleEn, noteEs, noteEn;
  final List<WorldFlag> flags;
  final List<WorldWork> work;

  /// Objetos clave que se añaden (nombre en inglés).
  final List<String> items;

  /// Especie que sale en el icono (0 = ninguna).
  final int species;

  /// El save ya está así: no hay nada que hacer.
  final bool done;

  String title(DataLanguage l) => l == DataLanguage.es ? titleEs : titleEn;
  String note(DataLanguage l) => l == DataLanguage.es ? noteEs : noteEn;
}

/// Un legendario errante (Gen 4).
class RoamerInfo {
  const RoamerInfo({required this.species, required this.active, required this.level, required this.hp, required this.map, required this.pid, required this.ivs, required this.status});
  final int species, level, hp, map, pid, status;
  final bool active;
  final List<int> ivs;
}

/// «Eventos del mundo» (2.8): reloj interno de Rubí/Zafiro/Esmeralda, errantes de Gen 4, encuentros fijos que se pueden volver a
/// activar y eventos oficiales con objeto (Ticket Eón, Ticket Aurora/Místico, GS Ball).
///
/// Todo sale de las flags y constantes con nombre de PKHeX: antes de ofrecer una acción se comprueba que cada flag existe en el save
/// con el nombre esperado; si no coincide, la acción no se ofrece. Nada de esto crea Pokémon: el juego los genera al jugarlo. Los
/// cambios se escriben como una copia nueva del Arca (el original no se toca).
abstract final class WorldEvents {
  static bool supports(GameVersion game) => actions(null, game).isNotEmpty || game.generation == 4;

  // ---- datos por juego (índices de PKHeX `Resources/text/script`)

  static const _e = 'e', _rs = 'rs', _frlg = 'frlg', _c = 'c';

  static const _clock = [
    WorldWork(0x2C, 'Reset RTC', 2336),
  ];

  static List<WorldAction> _static(String key) => switch (key) {
        _e => [
            _stat('e-kyogre', 'Kyogre (Cueva Marina)', 'Kyogre (Marine Cave)', 382, [const WorldFlag(782, "Don't spawn Kyogre in Marine Cave", false)]),
            _stat('e-groudon', 'Groudon (Cueva Terrestre)', 'Groudon (Terra Cave)', 383, [const WorldFlag(783, "Don't spawn Groudon in Terra Cave", false)]),
            _stat('e-rayquaza', 'Rayquaza (Pilar Celeste)', 'Rayquaza (Sky Pillar)', 384, [const WorldFlag(773, "Don't spawn Rayquaza on Sky Pillar", false)]),
            _stat('e-regirock', 'Regirock (Ruinas del Desierto)', 'Regirock (Desert Ruins)', 377, [const WorldFlag(935, "Don't spawn Regirock in Desert Ruins", false)]),
            _stat('e-lugia', 'Lugia (Roca Naval)', 'Lugia (Navel Rock)', 249, [const WorldFlag(800, "Don't spawn Lugia in Navel Rock", false)]),
            _stat('e-hooh', 'Ho-Oh (Roca Naval)', 'Ho-Oh (Navel Rock)', 250, [const WorldFlag(801, "Don't spawn Ho-Oh on Navel Rock", false)]),
          ],
        _frlg => [
            _stat('frlg-moltres', 'Moltres (Monte Ascuas)', 'Moltres (Mt. Ember)', 146, [const WorldFlag(82, "Don't spawn Moltres on Mt. Ember", false)]),
            _stat('frlg-zapdos', 'Zapdos (Central Energía)', 'Zapdos (Power Plant)', 145, [const WorldFlag(93, "Don't spawn Zapdos in Power Plant", false)]),
            _stat('frlg-articuno', 'Articuno (Islas Espuma)', 'Articuno (Seafoam Islands)', 144, [const WorldFlag(130, "Don't spawn Articuno in Seafoam Islands", false)]),
            _stat('frlg-mewtwo', 'Mewtwo (Cueva Celeste)', 'Mewtwo (Cerulean Cave)', 150, [const WorldFlag(129, "Don't spawn Mewtwo in Cerulean Cave", false)]),
            _stat('frlg-snorlax12', 'Snorlax (Ruta 12)', 'Snorlax (Route 12)', 143, [const WorldFlag(84, "Don't spawn Snorlax on Route 12", false)]),
            _stat('frlg-snorlax16', 'Snorlax (Ruta 16)', 'Snorlax (Route 16)', 143, [const WorldFlag(128, "Don't spawn Snorlax on Route 16", false)]),
            _stat('frlg-lugia', 'Lugia (Roca Naval)', 'Lugia (Navel Rock)', 249, [const WorldFlag(155, "Don't spawn Lugia in Navel Rock", false)]),
            _stat('frlg-hooh', 'Ho-Oh (Roca Naval)', 'Ho-Oh (Navel Rock)', 250, [const WorldFlag(156, "Don't spawn Ho-Oh on Navel Rock", false)]),
          ],
        _ => const [],
      };

  static WorldAction _stat(String id, String es, String en, int species, List<WorldFlag> flags) => WorldAction(
        id: id,
        kind: WorldKind.staticEncounter,
        titleEs: es,
        titleEn: en,
        noteEs: 'Vuelve a aparecer en el mapa. Hay que capturarlo o vencerlo otra vez en el juego.',
        noteEn: 'It appears on the map again. You have to catch or defeat it again in the game.',
        flags: flags,
        species: species,
        done: false,
      );

  static List<WorldAction> _official(String key) => switch (key) {
        _rs => [
            const WorldAction(
              id: 'rs-eon',
              kind: WorldKind.official,
              titleEs: 'Ticket Eón',
              titleEn: 'Eon Ticket',
              noteEs: 'Evento oficial (e-Reader / Mystery Event, 2003): el Ticket Eón llega a las Llaves y el juego lo da por recibido.',
              noteEn: 'Official event (e-Reader / Mystery Event, 2003): the Eon Ticket goes to Key Items and the game counts it as received.',
              flags: [WorldFlag(0x853, 'Received Eon Ticket', true)],
              items: ['Eon Ticket'],
              species: 381,
              done: false,
            ),
          ],
        _e => [
            const WorldAction(
              id: 'e-eon',
              kind: WorldKind.official,
              titleEs: 'Ticket Eón',
              titleEn: 'Eon Ticket',
              noteEs: 'Evento oficial: el Ticket Eón llega a las Llaves y se borra la marca de «ya mostrado» para que el marinero lo vea.',
              noteEn: 'Official event: the Eon Ticket goes to Key Items and the "already shown" mark is cleared so the sailor sees it.',
              flags: [WorldFlag(430, 'Shown Eon Ticket', false)],
              items: ['Eon Ticket'],
              species: 381,
              done: false,
            ),
            const WorldAction(
              id: 'e-aurora',
              kind: WorldKind.official,
              titleEs: 'Ticket Aurora',
              titleEn: 'Aurora Ticket',
              noteEs: 'Evento oficial del Regalo Misterioso (no salió en Japón): el ticket llega a las Llaves y el juego lo da por recibido.',
              noteEn: 'Official Mystery Gift event (not released in Japan): the ticket goes to Key Items and the game counts it as received.',
              flags: [WorldFlag(314, 'Received Aurora Ticket from Mystery Gift (Unreleased for Japanese)', true), WorldFlag(431, 'Shown Aurora Ticket (Unreleased for Japanese)', false)],
              items: ['AuroraTicket'],
              species: 386,
              done: false,
            ),
            const WorldAction(
              id: 'e-mystic',
              kind: WorldKind.official,
              titleEs: 'Ticket Místico',
              titleEn: 'Mystic Ticket',
              noteEs: 'Evento oficial del Regalo Misterioso: el ticket llega a las Llaves y el juego lo da por recibido.',
              noteEn: 'Official Mystery Gift event: the ticket goes to Key Items and the game counts it as received.',
              flags: [WorldFlag(315, 'Received Mystic Ticket from Mystery Gift', true), WorldFlag(475, 'Shown Mystic Ticket', false)],
              items: ['MysticTicket'],
              species: 250,
              done: false,
            ),
          ],
        _frlg => [
            const WorldAction(
              id: 'frlg-aurora',
              kind: WorldKind.official,
              titleEs: 'Ticket Aurora',
              titleEn: 'Aurora Ticket',
              noteEs: 'Evento oficial: el ticket llega a las Llaves y el juego lo da por recibido.',
              noteEn: 'Official event: the ticket goes to Key Items and the game counts it as received.',
              flags: [WorldFlag(679, 'Received Aurora Ticket from Mystery Gift (GBA)/Hall of Fame (Switch)', true), WorldFlag(753, 'Shown Aurora Ticket', false)],
              items: ['AuroraTicket'],
              species: 386,
              done: false,
            ),
            const WorldAction(
              id: 'frlg-mystic',
              kind: WorldKind.official,
              titleEs: 'Ticket Místico',
              titleEn: 'Mystic Ticket',
              noteEs: 'Evento oficial: el ticket llega a las Llaves y el juego lo da por recibido.',
              noteEn: 'Official event: the ticket goes to Key Items and the game counts it as received.',
              flags: [WorldFlag(680, 'Received Mystic Ticket from Mystery Gift (GBA)/Hall of Fame (Switch)', true), WorldFlag(752, 'Shown Mystic Ticket', false)],
              items: ['MysticTicket'],
              species: 250,
              done: false,
            ),
          ],
        _c => [
            const WorldAction(
              id: 'c-gsball',
              kind: WorldKind.official,
              titleEs: 'GS Ball',
              titleEn: 'GS Ball',
              noteEs: 'Evento oficial de Cristal (Mobile Adapter / Consola Virtual): la GS Ball llega a las Llaves para llevársela a Kurt.',
              noteEn: 'Official Crystal event (Mobile Adapter / Virtual Console): the GS Ball goes to Key Items to take to Kurt.',
              flags: [WorldFlag(0x340, 'Received GS Ball', true)],
              items: ['GS Ball'],
              species: 251,
              done: false,
            ),
          ],
        _ => const [],
      };

  static String? _key(GameVersion game) => switch (game) {
        GameVersion.rubySapphire => _rs,
        GameVersion.emerald => _e,
        GameVersion.fireRedLeafGreen => _frlg,
        GameVersion.crystal => _c,
        _ => null,
      };

  static bool _flagOk(EventStore ev, WorldFlag f) => f.index < ev.flagCount && ev.flagName(f.index, EventLanguage.en) == f.label;

  /// Las constantes de Gen 3 se nombran con el id de variable del juego (0x4000 + posición).
  static bool _workOk(EventStore ev, WorldWork w) {
    if (w.index >= ev.workCount) return false;
    final labels = EventLabels.work(ev.labelKey, EventLanguage.en);
    return labels.any((l) => (l.index == w.index || l.index == 0x4000 + w.index) && l.text == w.label);
  }

  /// Las acciones que se pueden ofrecer en [ed] (null = solo la lista de las que existen para [game], sin comprobar el save).
  static List<WorldAction> actions(SaveEditor? ed, GameVersion game) {
    final key = _key(game);
    if (key == null) return const [];
    final ev = ed?.events;
    final out = <WorldAction>[];
    void add(WorldAction a) {
      if (ev != null) {
        if (a.flags.any((f) => !_flagOk(ev, f)) || a.work.any((w) => !_workOk(ev, w))) return;
        final done = a.flags.every((f) => ev.getFlag(f.index) == f.value) && a.work.every((w) => ev.getWork(w.index) == w.value) && a.items.isEmpty;
        out.add(WorldAction(
          id: a.id,
          kind: a.kind,
          titleEs: a.titleEs,
          titleEn: a.titleEn,
          noteEs: a.noteEs,
          noteEn: a.noteEn,
          flags: a.flags,
          work: a.work,
          items: a.items,
          species: a.species,
          done: done,
        ));
      } else {
        out.add(a);
      }
    }

    if (key == _rs || key == _e) {
      add(WorldAction(
        id: '$key-clock',
        kind: WorldKind.clock,
        titleEs: 'Reloj interno',
        titleEn: 'Internal clock',
        noteEs: 'Si la pila del cartucho se agotó, activa el reinicio del reloj del juego. Después, en el juego, pulsa Arriba + Select + B en la pantalla de título y pon la hora.',
        noteEn: 'If the cartridge battery ran dry, this enables the game\'s own clock reset. Then, in the game, hold Up + Select + B on the title screen and set the time.',
        flags: [WorldFlag(key == _e ? 2242 : 0x862, 'Reset RTC Enabled', true)],
        work: _clock,
        done: false,
      ));
    }
    for (final a in _static(key)) {
      add(a);
    }
    for (final a in _official(key)) {
      add(a);
    }
    return out;
  }

  /// Aplica [action] a [ed] (el editor ya trae el save). Devuelve `false` si algo no se pudo (nada queda a medias: se comprueba antes).
  static bool apply(SaveEditor ed, WorldAction action, GameVersion game) {
    final ev = ed.events;
    if (ev == null) return false;
    if (action.flags.any((f) => !_flagOk(ev, f)) || action.work.any((w) => !_workOk(ev, w))) return false;
    // Los objetos: primero se comprueba que caben, para no dejar el save a medias.
    List<InventoryPouch>? pouches;
    if (action.items.isNotEmpty) {
      final cur = ed.readInventory();
      if (cur == null) return false;
      pouches = _withItems(cur, action.items, game);
      if (pouches == null) return false;
    }
    for (final f in action.flags) {
      ev.setFlag(f.index, f.value);
    }
    for (final w in action.work) {
      ev.setWork(w.index, w.value);
    }
    if (pouches != null) ed.writeInventory(pouches);
    return true;
  }

  /// Nombre en inglés sin el asterisco con que PKHeX marca los objetos de evento («GS Ball*»).
  static String _itemName(int id, GameVersion game) => GameStrings.itemFor(id, game, DataLanguage.en).replaceAll('*', '').trim();

  /// Las ediciones del borrador para [action] (eventos y, si hace falta, objetos clave); null si no se puede.
  static List<SaveEditOp>? edits(SaveEditor ed, WorldAction action, GameVersion game) {
    final ev = ed.events;
    if (ev == null) return null;
    if (action.flags.any((f) => !_flagOk(ev, f)) || action.work.any((w) => !_workOk(ev, w))) return null;
    final out = <SaveEditOp>[
      EventEdit(flags: {for (final f in action.flags) f.index: f.value}, work: {for (final w in action.work) w.index: w.value}),
    ];
    if (action.items.isNotEmpty) {
      final cur = ed.readInventory();
      if (cur == null) return null;
      final pouches = _withItems(cur, action.items, game);
      if (pouches == null) return null;
      out.add(SetInventoryEdit(pouches));
    }
    return out;
  }

  static List<InventoryPouch>? _withItems(List<InventoryPouch> pouches, List<String> names, GameVersion game) {
    final out = [...pouches];
    for (final name in names) {
      final pi = out.indexWhere((p) => p.type == 'KeyItems' && p.legalItems.any((id) => _itemName(id, game) == name));
      if (pi < 0) return null;
      final pouch = out[pi];
      final id = pouch.legalItems.firstWhere((id) => _itemName(id, game) == name);
      final items = [...pouch.items];
      if (items.any((e) => e.item == id)) continue; // ya lo tiene
      if (items.length >= pouch.capacity) return null;
      items.add(InventoryItem(id, 1));
      out[pi] = pouch.withItems(items);
    }
    return out;
  }

  // ---- errantes (Gen 4)

  /// Los legendarios errantes del save (Gen 4); vacío si el juego no los guarda en un formato conocido.
  static List<RoamerInfo> roamers(SaveEditor ed) {
    final b = ed.roamerBlock;
    if (b == null) return const [];
    final d = b.data;
    final out = <RoamerInfo>[];
    for (var i = 0; i < b.count; i++) {
      final o = b.offset + i * 0x14;
      final species = d.u16le(o + 0xC);
      if (species == 0) continue;
      final iv32 = d.u32le(o + 4);
      out.add(RoamerInfo(
        species: species,
        active: d[o + 0x12] != 0,
        level: d[o + 0x10],
        hp: d.u16le(o + 0xE),
        map: d.u32le(o) & 0x7FFFFFFF,
        pid: d.u32le(o + 8),
        status: d[o + 0x11],
        // Orden de PKHeX `Roamer4`: PS, Atq, Def, Vel, AtqEsp, DefEsp → orden API.
        ivs: [iv32 & 31, (iv32 >> 5) & 31, (iv32 >> 10) & 31, (iv32 >> 20) & 31, (iv32 >> 25) & 31, (iv32 >> 15) & 31],
      ));
    }
    return out;
  }
}
