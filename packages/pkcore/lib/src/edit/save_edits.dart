import 'dart:typed_data';

import '../data/species.dart';
import '../model/save.dart';
import '../pkm/pkm.dart';
import '../write/save_writer.dart';
import '../events/gift_tray.dart';
import 'badges.dart';
import 'pokedex.dart';
import 'save_editor.dart';

/// Tipo de edición (para que la interfaz genere descripciones localizadas).
enum SaveEditKind { setSlot, clearSlot, swapSlots, trainer, inventory, boxName, pokedex, events, fillBoxes, giftCard, rearrange, badges, batch, evolve }

/// Edición aplicable sobre un [SaveEditor]. Inmutable: guarda copias de los datos.
sealed class SaveEditOp implements SaveEdit {
  const SaveEditOp();

  SaveEditKind get kind;
  void applyTo(SaveEditor editor);
}

/// Coloca (o sustituye) un Pokémon en un hueco.
class SetSlotEdit extends SaveEditOp {
  SetSlotEdit(this.ref, Pkm pk, {this.label}) : pk = pk.clone();

  final SlotRef ref;
  final Pkm pk;

  /// Texto opcional (p. ej. "importado de archivo").
  final String? label;

  @override
  SaveEditKind get kind => SaveEditKind.setSlot;

  @override
  void applyTo(SaveEditor editor) => editor.set(ref, pk.clone());

  @override
  String get description => '${label ?? 'Editado'}: ${Species.name(pk.species)} ($ref)';
}

/// Sustituye el contenido de todas las cajas (no el equipo) por [pokemon], en
/// orden desde la caja 1, hueco 1 (Living Dex). Los huecos bloqueados se saltan;
/// lo que no cabe se descarta.
class FillBoxesEdit extends SaveEditOp {
  FillBoxesEdit(List<Pkm> pokemon, {this.label}) : pokemon = [for (final p in pokemon) p.clone()];

  final List<Pkm> pokemon;
  final String? label;

  @override
  SaveEditKind get kind => SaveEditKind.fillBoxes;

  @override
  void applyTo(SaveEditor editor) {
    var i = 0;
    for (var b = 0; b < editor.boxCount; b++) {
      for (var s = 0; s < editor.boxSlotCount; s++) {
        final ref = SlotRef.box(b, s);
        if (editor.isSlotLocked(ref)) continue;
        editor.set(ref, i < pokemon.length ? pokemon[i++].clone() : null);
      }
    }
  }

  @override
  String get description => '${label ?? 'Cajas sustituidas'}: ${pokemon.length} Pokémon';
}

/// Deja una tarjeta de Regalo Misterioso en la bandeja del juego (Gen 6–7), en el
/// primer hueco libre, para recogerla en el juego como si se hubiera recibido.
class ReceiveGiftCardEdit extends SaveEditOp {
  ReceiveGiftCardEdit(Uint8List card, {this.title = ''}) : card = Uint8List.fromList(card);

  final Uint8List card;
  final String title;

  @override
  SaveEditKind get kind => SaveEditKind.giftCard;

  @override
  void applyTo(SaveEditor editor) {
    final tray = GiftTray.of(editor);
    if (tray == null) throw const SaveEditException('Este juego no guarda tarjetas de Regalo Misterioso.');
    tray.receive(card);
  }

  @override
  String get description => 'Tarjeta de Regalo Misterioso: $title';
}

/// Vacía un hueco (en el equipo, compacta).
class ClearSlotEdit extends SaveEditOp {
  const ClearSlotEdit(this.ref, {this.species = 0});

  final SlotRef ref;
  final int species;

  @override
  SaveEditKind get kind => SaveEditKind.clearSlot;

  @override
  void applyTo(SaveEditor editor) => editor.set(ref, null);

  @override
  String get description => 'Borrado: ${species > 0 ? Species.name(species) : 'Pokémon'} ($ref)';
}

/// Intercambia dos huecos (mover a vacío = mover).
class SwapSlotsEdit extends SaveEditOp {
  const SwapSlotsEdit(this.from, this.to);

  final SlotRef from;
  final SlotRef to;

  @override
  SaveEditKind get kind => SaveEditKind.swapSlots;

  @override
  void applyTo(SaveEditor editor) => editor.swap(from, to);

  @override
  String get description => 'Movido $from → $to';
}

class SetTrainerEdit extends SaveEditOp {
  const SetTrainerEdit(this.trainer);
  final TrainerData trainer;

  @override
  SaveEditKind get kind => SaveEditKind.trainer;

  @override
  void applyTo(SaveEditor editor) => editor.writeTrainer(trainer);

  @override
  String get description => 'Entrenador actualizado';
}

class SetInventoryEdit extends SaveEditOp {
  SetInventoryEdit(List<InventoryPouch> pouches) : pouches = List.unmodifiable(pouches);
  final List<InventoryPouch> pouches;

  @override
  SaveEditKind get kind => SaveEditKind.inventory;

  @override
  void applyTo(SaveEditor editor) => editor.writeInventory(pouches);

  @override
  String get description => 'Inventario actualizado';
}

class SetBoxNameEdit extends SaveEditOp {
  const SetBoxNameEdit(this.box, this.name);
  final int box;
  final String name;

  @override
  SaveEditKind get kind => SaveEditKind.boxName;

  @override
  void applyTo(SaveEditor editor) => editor.setBoxName(box, name);

  @override
  String get description => 'Caja ${box + 1} renombrada a "$name"';
}

/// Acción masiva sobre la Pokédex.
enum PokedexBulk { none, completeAll, completeAllShiny, clearAll, markAllSeen, markAllCaught }

/// Cambia registros de la Pokédex (por especie o en bloque).
class PokedexEdit extends SaveEditOp {
  PokedexEdit(List<DexEntry> entries) : entries = List.unmodifiable(entries), bulk = PokedexBulk.none;
  const PokedexEdit.bulk(this.bulk) : entries = const [];

  final List<DexEntry> entries;
  final PokedexBulk bulk;

  @override
  SaveEditKind get kind => SaveEditKind.pokedex;

  @override
  void applyTo(SaveEditor editor) {
    final dex = editor.pokedex;
    if (dex == null) throw const SaveEditException('Este juego no tiene editor de Pokédex.');
    switch (bulk) {
      case PokedexBulk.completeAll:
        dex.completeAll();
      case PokedexBulk.completeAllShiny:
        dex.completeAll(shiny: true);
      case PokedexBulk.clearAll:
        dex.clearAll();
      case PokedexBulk.markAllSeen:
        dex.markAllSeen();
      case PokedexBulk.markAllCaught:
        dex.markAllCaught();
      case PokedexBulk.none:
        entries.forEach(dex.apply);
    }
  }

  @override
  String get description => switch (bulk) {
        PokedexBulk.completeAll || PokedexBulk.completeAllShiny => 'Pokédex completada',
        PokedexBulk.clearAll => 'Pokédex limpiada',
        PokedexBulk.markAllSeen => 'Pokédex: todo visto',
        PokedexBulk.markAllCaught => 'Pokédex: todo capturado',
        PokedexBulk.none => 'Pokédex: ${entries.length} especie(s)',
      };
}

/// Cambia flags y constantes de eventos.
class EventEdit extends SaveEditOp {
  EventEdit({Map<int, bool> flags = const {}, Map<int, int> work = const {}})
      : flags = Map.unmodifiable(flags),
        work = Map.unmodifiable(work);

  final Map<int, bool> flags;
  final Map<int, int> work;

  @override
  SaveEditKind get kind => SaveEditKind.events;

  @override
  void applyTo(SaveEditor editor) {
    final ev = editor.events;
    if (ev == null) throw const SaveEditException('Este juego no tiene editor de eventos.');
    for (final i in [...flags.keys, ...work.keys]) {
      if (i < 0) throw SaveEditException('Índice de evento no válido: $i');
    }
    if (flags.keys.any((i) => i >= ev.flagCount) || work.keys.any((i) => i >= ev.workCount)) {
      throw const SaveEditException('Índice de evento fuera de rango para este juego.');
    }
    flags.forEach(ev.setFlag);
    work.forEach(ev.setWork);
  }

  @override
  String get description => 'Eventos: ${flags.length + work.length} cambio(s)';
}

/// Recoloca muchos huecos de caja de una vez (ordenar cajas): un solo paso de
/// deshacer. Los Pokémon se guardan como copias.
class RearrangeSlotsEdit extends SaveEditOp {
  RearrangeSlotsEdit(Map<SlotRef, Pkm?> layout, {this.label = 'Cajas ordenadas'})
      : layout = Map.unmodifiable({for (final e in layout.entries) e.key: e.value?.clone()});

  final Map<SlotRef, Pkm?> layout;
  final String label;

  @override
  SaveEditKind get kind => SaveEditKind.rearrange;

  @override
  void applyTo(SaveEditor editor) {
    if (layout.keys.any((r) => r.isParty)) throw const SaveEditException('Solo se pueden recolocar huecos de caja.');
    editor.checkWritable();
    if (!editor.canEditStorage) throw const SaveEditException('Este save no permite editar Pokémon.');
    for (final e in layout.entries) {
      editor.writeBoxSlot(e.key.box, e.key.slot, e.value?.clone());
    }
  }

  @override
  String get description => '$label (${layout.length} huecos)';
}

/// Pone o quita medallas de gimnasio (solo toca los flags de medalla).
class SetBadgesEdit extends SaveEditOp {
  SetBadgesEdit(Map<String, bool> badges) : badges = Map.unmodifiable(badges);

  /// Medalla (`BadgeDef.key`) → estado final.
  final Map<String, bool> badges;

  @override
  SaveEditKind get kind => SaveEditKind.badges;

  @override
  void applyTo(SaveEditor editor) {
    final store = editor.badges;
    if (store == null) throw const SaveEditException('Este juego no guarda medallas de forma conocida.');
    editor.checkWritable();
    badges.forEach(store.set);
  }

  @override
  String get description => 'Medallas: ${badges.length} cambio(s)';
}

/// Implementación de [SaveWriter] basada en [SaveEditor].
class EditorSaveWriter implements SaveWriter {
  const EditorSaveWriter();

  @override
  bool canWrite(SaveFile save) => save.support.party || save.support.boxes || save.support.trainer;

  @override
  Uint8List apply(SaveFile save, List<SaveEdit> edits) {
    final editor = SaveEditor.open(save.raw);
    for (final e in edits) {
      if (e is! SaveEditOp) throw ArgumentError('Edición no soportada: ${e.runtimeType}');
      editor.checkWritable();
      e.applyTo(editor);
    }
    return editor.buildVerified();
  }
}
