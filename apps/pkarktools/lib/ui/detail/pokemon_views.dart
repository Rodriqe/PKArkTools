import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show HapticFeedback, HardwareKeyboard;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:pkcore/pkcore.dart';

import '../../editing/draft.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../common/adaptive.dart';
import '../common/format.dart';
import '../../data/sprites/sprites.dart';
import '../common/species_avatar.dart';
import '../common/sprite_image.dart';
import '../editor/legality_view.dart';
import '../editor/pokemon_editor.dart';
import '../legalize/create_from_set_screen.dart';
import '../common/event_mark.dart';
import '../common/launch_animation.dart';
import '../common/motion.dart';
import '../common/shadow_mark.dart';
import '../editor/shadow_panel.dart';
import '../collection/bank_flows.dart';
import '../events/event_explorer.dart';
import '../transfer/transfer_screen.dart';
import '../tools/box_sort_ui.dart';
import '../tools/showdown_ui.dart';
import '../tools/trade_evolution_screen.dart';

/// Lo que viaja al arrastrar un Pokémon.
class SlotDrag {
  const SlotDrag(this.ref, this.pk);
  final SlotRef ref;
  final Pkm pk;
}

/// Color de la marca de selección (el dorado de la maqueta de la 2.5).
const Color kSelectionGold = Color(0xFFF3C24F);

/// Selección múltiple de huecos (equipo y cajas). Se activa con una pulsación
/// larga (o Mayús/Cmd/Ctrl + clic en escritorio); estando activa, tocar o
/// arrastrar añade o quita huecos. Vacía = no hay selección.
class SlotSelection extends ChangeNotifier {
  final Set<SlotRef> _refs = {};

  Set<SlotRef> get refs => Set.unmodifiable(_refs);
  int get count => _refs.length;
  bool get active => _refs.isNotEmpty;
  bool contains(SlotRef r) => _refs.contains(r);

  void start(SlotRef r) {
    _refs
      ..clear()
      ..add(r);
    notifyListeners();
  }

  void toggle(SlotRef r) {
    if (!_refs.remove(r)) _refs.add(r);
    notifyListeners();
  }

  void add(SlotRef r) {
    if (_refs.add(r)) notifyListeners();
  }

  void addAll(Iterable<SlotRef> rs) {
    final n = _refs.length;
    _refs.addAll(rs);
    if (_refs.length != n) notifyListeners();
  }

  void clear() {
    if (_refs.isEmpty) return;
    _refs.clear();
    notifyListeners();
  }

  /// Quita de la selección los huecos que ya no tienen Pokémon (tras una edición).
  void prune(SaveEditor editor) {
    final gone = [for (final r in _refs) if (editor.get(r) == null) r];
    if (gone.isEmpty) return;
    _refs.removeAll(gone);
    // Se avisa tras el frame: prune se llama desde build.
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  /// Selecciones en orden estable: equipo primero y luego cajas.
  List<SlotRef> get ordered => [..._refs]..sort((a, b) {
      if (a.isParty != b.isParty) return a.isParty ? -1 : 1;
      return a.box != b.box ? a.box.compareTo(b.box) : a.slot.compareTo(b.slot);
    });
}

/// Mayús, Cmd o Ctrl pulsados (clic para elegir varios en escritorio).
bool get _selectModifier =>
    HardwareKeyboard.instance.isShiftPressed ||
    HardwareKeyboard.instance.isMetaPressed ||
    HardwareKeyboard.instance.isControlPressed;

/// Marca de «elegido»: círculo dorado con ✓ en la esquina superior derecha.
class SelectionCheck extends StatelessWidget {
  const SelectionCheck({super.key, this.size = 15});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: kSelectionGold, shape: BoxShape.circle),
        child: Icon(Icons.check_rounded, size: size * 0.8, color: const Color(0xFF1B1F31)),
      );
}

bool get _touchFirst =>
    defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS;

/// Acciones sobre los huecos del borrador (abrir editor, mover, importar…).
class StorageActions {
  StorageActions(this.context, this.ref, this.snapshotId, this.game, {this.slotId, this.isLatest = false, this.selection, this.onSaved});
  final BuildContext context;
  final WidgetRef ref;
  final int snapshotId;
  final GameVersion game;

  /// Partida del snapshot (para transferir; null = sin transferencia).
  final int? slotId;

  /// El snapshot es la copia más reciente (solo se transfiere desde ella).
  final bool isLatest;

  /// Selección múltiple de la vista (null = sin selección, p. ej. en tests antiguos).
  final SlotSelection? selection;

  /// Se llama con el id de la copia nueva cuando se guarda una en el Arca (p. ej. al legalizar).
  final ValueChanged<int>? onSaved;

  /// Toque en un hueco con Pokémon: con selección activa (o Mayús/Cmd/Ctrl) la
  /// alterna; si no, abre el editor.
  void tapSlot(SlotRef slot, Pkm pk) {
    final sel = selection;
    if (sel != null && (sel.active || _selectModifier)) {
      sel.toggle(slot);
      return;
    }
    edit(slot, pk);
  }

  /// Pulsación larga: empieza la selección con este hueco (o lo alterna si ya hay).
  void longPressSlot(SlotRef slot) {
    final sel = selection;
    if (sel == null) return;
    if (sel.active) {
      sel.toggle(slot);
    } else {
      // El aviso de la acción anterior taparía la barra de acciones.
      ScaffoldMessenger.of(context).removeCurrentSnackBar();
      sel.start(slot);
    }
    HapticFeedback.selectionClick();
  }

  /// Abre la transferencia a otra partida con [refs] elegidos.
  Future<void> transfer([List<SlotRef> refs = const []]) async {
    if (slotId == null) return;
    if (ref.read(draftProvider(snapshotId)).dirty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.transferDirty)));
      return;
    }
    await TransferScreen.open(context, snapshotId: snapshotId, slotId: slotId!, game: game, initial: refs);
  }

  DraftController get _draft => ref.read(draftProvider(snapshotId).notifier);
  SaveEditor get _editor => ref.read(draftProvider(snapshotId)).editor!;

  String slotLabel(SlotRef r) => r.isParty
      ? context.l10n.slotParty(r.slot + 1)
      : context.l10n.slotBox(_editor.boxName(r.box), r.slot + 1);

  bool _apply(SaveEditOp op) {
    try {
      _draft.apply(op);
      return true;
    } on SaveEditException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      return false;
    }
  }

  // ------------------------------------------------------------ acciones sobre la selección (2.5)

  List<SlotRef> get _picked => selection?.ordered ?? const [];

  void _done(String message) {
    selection?.clear();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  /// «Mover a caja»: elige la caja de destino y mueve toda la selección.
  Future<void> moveSelectionToBox() async {
    final refs = _picked;
    if (refs.isEmpty) return;
    final e = _editor;
    final l10n = context.l10n;
    final box = await showAdaptiveSheet<int>(
      context: context,
      builder: (ctx) => Material(
        type: MaterialType.transparency,
        child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.7),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 8), child: Text(l10n.selMoveTitle, style: ctx.text.titleMedium)),
            Flexible(
              child: ListView(shrinkWrap: true, children: [
                for (var b = 0; b < e.boxCount; b++)
                  Builder(builder: (ctx) {
                    var free = 0;
                    for (var sl = 0; sl < e.boxSlotCount; sl++) {
                      if (e.readBoxSlot(b, sl) == null && !e.isSlotLocked(SlotRef.box(b, sl))) free++;
                    }
                    return ListTile(
                      key: ValueKey('move-box-$b'),
                      title: Text(e.boxName(b)),
                      trailing: Text(l10n.selBoxFree(free), style: ctx.text.labelLarge!.copyWith(color: ctx.tokens.muted)),
                      enabled: free > 0,
                      onTap: () => Navigator.pop(ctx, b),
                    );
                  }),
              ]),
            ),
            const SizedBox(height: 8),
          ]),
        ),
        ),
      ),
    );
    if (box == null || !context.mounted) return;
    if (_apply(MoveSlotsToBoxEdit(refs, box))) _done(l10n.selMoved(_editor.boxName(box), refs.length));
  }

  /// «Duplicar»: una copia de cada Pokémon en el primer hueco libre de las cajas.
  void duplicateSelection() {
    final refs = _picked;
    if (refs.isEmpty) return;
    if (_apply(DuplicateSlotsEdit(refs))) _done(context.l10n.selDuplicated(refs.length));
  }

  /// «Liberar»: pide confirmar; se puede deshacer hasta guardar.
  Future<void> releaseSelection() async {
    final refs = _picked;
    if (refs.isEmpty) return;
    final l10n = context.l10n;
    final ok = await confirmAdaptive(
      context,
      title: l10n.selReleaseTitle(refs.length),
      body: l10n.selReleaseBody,
      confirm: l10n.selRelease,
      cancel: l10n.cancel,
      icon: Icons.delete_outline_rounded,
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    if (_apply(ReleaseSlotsEdit(refs))) _done(l10n.selReleased(refs.length));
  }

  /// «Ordenar»: reparte los Pokémon elegidos de las cajas entre sus huecos según el criterio.
  Future<void> sortSelection() async {
    final refs = _picked;
    final l10n = context.l10n;
    if (refs.every((r) => r.isParty)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.selSortBoxOnly)));
      return;
    }
    final mode = await showAdaptiveSheet<BoxSortMode>(
      context: context,
      builder: (ctx) => Material(
        type: MaterialType.transparency,
        child: SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 8), child: Text(l10n.selSortTitle, style: ctx.text.titleMedium)),
          for (final m in const [BoxSortMode.dex, BoxSortMode.type, BoxSortMode.generation, BoxSortMode.level, BoxSortMode.shinyFirst])
            ListTile(key: ValueKey('sort-${m.name}'), title: Text(boxSortModeLabel(ctx, m)), onTap: () => Navigator.pop(ctx, m)),
          const SizedBox(height: 8),
        ]),
        ),
      ),
    );
    if (mode == null || !context.mounted) return;
    if (_apply(SortSlotsEdit(refs, BoxSorter.comparator(mode)))) _done(l10n.selSorted(refs.where((r) => !r.isParty).length));
  }

  /// «Exportar Showdown»: el texto de toda la selección.
  Future<void> showdownSelection() {
    final e = _editor;
    final team = [for (final r in _picked) ?e.get(r)];
    return showShowdownExport(context, team, game);
  }

  /// «A otra partida»: abre la transferencia con la selección ya elegida.
  Future<void> sendSelection() async {
    final refs = _picked;
    if (refs.isEmpty) return;
    await transfer(refs);
    if (context.mounted) selection?.clear();
  }

  /// «Banco»: lleva la selección al Banco de Pokémon (2.7).
  Future<void> bankSelection() async {
    final refs = _picked;
    if (refs.isEmpty || slotId == null) return;
    if (ref.read(draftProvider(snapshotId)).dirty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.transferDirty)));
      return;
    }
    await BankInScreen.open(context, slotId: slotId, initial: refs);
    if (context.mounted) selection?.clear();
  }

  /// Pokémon de la selección que pueden evolucionar por intercambio.
  List<SlotRef> evolvableInSelection() {
    final e = _editor;
    return [
      for (final r in _picked)
        if (e.get(r) case final pk? when TradeEvolution.options(pk, game).isNotEmpty) r,
    ];
  }

  /// «Evolucionar los que puedan».
  void evolveSelection() {
    final refs = evolvableInSelection();
    if (refs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.selNoneEvolve)));
      return;
    }
    if (_apply(EvolveSlotsEdit(refs))) _done(context.l10n.selEvolved(refs.length));
  }

  Future<void> exportPokemon(Pkm pk) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    // Colosseum/XD: el formato nativo (.ck3/.xk3) conserva el estado oscuro.
    final gc = _gcKind;
    final native = StoragePkm.extensionFor(game);
    final ext = gc?.extension ?? native ?? pk.format.extension;
    final bytes = gc != null ? GcPkm.toFile(pk, gc) : (native != null ? StoragePkm.toFile(pk, game) : pk.toFile());
    final name = '${speciesName(context, pk.species)}_${pk.level}.$ext';
    final path = await ref.read(fileSourcesProvider).exportBytes(name, bytes);
    if (path != null) messenger.showSnackBar(SnackBar(content: Text(l10n.exportDone(path))));
  }

  /// Formato de archivo suelto de GameCube del juego abierto (null si no lo es).
  GcKind? get _gcKind => switch (game) {
        GameVersion.colosseum => GcKind.ck3,
        GameVersion.xd => GcKind.xk3,
        _ => null,
      };

  /// Extensiones que acepta «Importar» en este juego.
  String get _importExts {
    final main = PkFormat.forGame(game).extension;
    final own = _gcKind?.extension ?? StoragePkm.extensionFor(game);
    return own == null ? main : '$own / .$main';
  }

  Future<void> edit(SlotRef slot, Pkm pk) async {
    final res = await PokemonEditorScreen.open(
      context,
      game: game,
      pk: pk,
      slotLabel: slotLabel(slot),
      canDelete: !_editor.isSlotLocked(slot),
      canTransfer: slotId != null && isLatest,
      canEvolve: !_editor.readOnly,
      versionId: _editor.versionId,
      canLegalize: !_editor.readOnly,
      onExport: exportPokemon,
      heroTag: monHeroTag(slot),
    );
    if (!context.mounted || res == null) return;
    switch (res) {
      case EditorApply(:final pk):
        _apply(SetSlotEdit(slot, pk));
      case EditorLegalized(:final pk, :final note):
        // Se aplica y se guarda una copia nueva en el Arca; el archivo original no se toca.
        if (_apply(SetSlotEdit(slot, pk, label: 'Legalizado'))) await saveCopy(note);
      case EditorTransfer():
        await transfer([slot]);
      case EditorEvolve(:final pk):
        // Los cambios sin aplicar del editor pasan al borrador antes de abrir la evolución.
        if (!_samePkm(pk, _editor.get(slot))) {
          if (!_apply(SetSlotEdit(slot, pk))) return;
        }
        if (!context.mounted) return;
        await TradeEvolutionScreen.open(context, snapshotId: snapshotId, game: game, focus: slot);
      case EditorDelete():
        _apply(ClearSlotEdit(slot, species: pk.species));
      case EditorClone(:final pk):
        final target = _editor.firstEmptyBoxSlot(slot.isParty ? 0 : slot.box);
        if (target == null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.boxesFull)));
          return;
        }
        _apply(SetSlotEdit(target, pk, label: 'Clonado'));
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.clonedTo(slotLabel(target)))));
    }
  }

  /// Guarda el borrador como una copia nueva del Arca (con los demás cambios pendientes, si los hay).
  Future<void> saveCopy(String note) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final id = await ref.read(draftProvider(snapshotId).notifier).saveToArca(note);
      messenger.showSnackBar(SnackBar(content: Text(l10n.lzSavedCopy)));
      if (id != null) onSaved?.call(id);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.saveFailed('$e'))));
    }
  }

  static bool _samePkm(Pkm a, Pkm? b) {
    if (b == null || a.data.length != b.data.length) return false;
    for (var i = 0; i < a.data.length; i++) {
      if (a.data[i] != b.data[i]) return false;
    }
    return true;
  }

  Future<void> emptySlot(SlotRef slot) async {
    final l10n = context.l10n;
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.add_circle_outline_rounded),
            title: Text(l10n.createPokemon),
            subtitle: Text(l10n.createPokemonDesc),
            onTap: () => Navigator.pop(ctx, 'create'),
          ),
          if (game.isColosseumOrXd)
            ListTile(
              key: const ValueKey('create-shadow'),
              leading: const Icon(Icons.heart_broken_outlined),
              title: Text(l10n.shadowCreate),
              subtitle: Text(l10n.shadowCreateDesc),
              onTap: () => Navigator.pop(ctx, 'shadow'),
            ),
          if (EventDb.creatableIn(game).isNotEmpty) ...[
            ListTile(
              key: const ValueKey('create-event'),
              leading: const Icon(Icons.card_giftcard_rounded),
              title: Text(l10n.createFromEvent),
              subtitle: Text(l10n.createFromEventDesc),
              onTap: () => Navigator.pop(ctx, 'event'),
            ),
            ListTile(
              key: const ValueKey('import-event-card'),
              leading: const Icon(Icons.redeem_rounded),
              title: Text(l10n.importEventCard),
              subtitle: Text(l10n.importEventCardDesc),
              onTap: () => Navigator.pop(ctx, 'card'),
            ),
          ],
          if (Legalizer.supports(game))
            ListTile(
              key: const ValueKey('create-set'),
              leading: const Icon(Icons.content_paste_go_rounded),
              title: Text(l10n.csEntry),
              subtitle: Text(l10n.csEntryDesc),
              onTap: () => Navigator.pop(ctx, 'set'),
            ),
          ListTile(
            leading: const Icon(Icons.file_open_outlined),
            title: Text(l10n.importPokemon(_importExts)),
            subtitle: Text(l10n.importPokemonDesc),
            onTap: () => Navigator.pop(ctx, 'import'),
          ),
          const SizedBox(height: 12),
        ]),
      ),
    );
    if (!context.mounted || choice == null) return;
    if (choice == 'create') {
      final t = _editor.readTrainer();
      final pk = PkmFactory.create(game, t, language: context.isSpanish ? 7 : 2, versionId: _editor.versionId);
      final res = await PokemonEditorScreen.open(context, game: game, pk: pk, slotLabel: slotLabel(slot), isNew: true);
      if (res is EditorApply && context.mounted) _apply(SetSlotEdit(slot, res.pk, label: 'Creado'));
    } else if (choice == 'set') {
      await runCreateFromSet(context, ref, snapshotId, _editor);
    } else if (choice == 'shadow') {
      final pick = await ShadowPicker.show(context, game);
      if (pick == null || !context.mounted) return;
      final ed = _editor;
      final pk = GcShadow.create(pick.encounter, ed.readTrainer(),
          region: ed is GcEditor ? ed.region : GcRegion.ntscU,
          language: context.isSpanish ? 7 : 2,
          purified: pick.purified)
        ..dataGame = game;
      final res = await PokemonEditorScreen.open(context, game: game, pk: pk, slotLabel: slotLabel(slot), isNew: true);
      if (res is EditorApply && context.mounted) _apply(SetSlotEdit(slot, res.pk, label: 'Creado'));
    } else if (choice == 'event') {
      final lang = guessSaveLanguage(_editor, fallback: context.isSpanish ? 7 : 2);
      final pick = await EventPicker.show(context, game, saveLanguage: lang);
      if (pick == null || !context.mounted) return;
      await _createEvent(slot, pick.gift, language: pick.language, shiny: pick.shiny);
    } else if (choice == 'card') {
      await importEventCard(slot);
    } else {
      await importInto(slot);
    }
  }

  /// Crea [gift] para el entrenador de la partida y abre el editor antes de ponerlo en [slot].
  Future<void> _createEvent(SlotRef slot, EventGift gift, {required int language, bool? shiny}) async {
    final ed = _editor;
    final pk = EventFactory.create(gift, game, ed.readTrainer(), language: language, versionId: ed.versionId, shiny: shiny);
    final res = await PokemonEditorScreen.open(context, game: game, pk: pk, slotLabel: slotLabel(slot), isNew: true);
    if (res is EditorApply && context.mounted) {
      _apply(SetSlotEdit(slot, res.pk, label: 'Evento'));
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.eventCreated(pokemonName(context, gift.species, gift.form, game)))));
    }
  }

  /// Importa una tarjeta de Regalo Misterioso y la «recibe» en [slot].
  Future<void> importEventCard(SlotRef slot) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final files = await ref.read(fileSourcesProvider).pickFiles();
    if (files.isEmpty || !context.mounted) return;
    final f = files.first;
    final ext = p.extension(f.name).replaceFirst('.', '').toLowerCase();
    final gift = EventCards.identify(ext, f.bytes);
    if (gift == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.eventCardUnknown)));
      return;
    }
    if (!EventFactory.canCreateIn(gift, game)) {
      final es = context.isSpanish;
      final games = gift.games.map((g) => es ? g.nameEs : g.nameEn).join(', ');
      messenger.showSnackBar(SnackBar(content: Text(l10n.eventCardWrongGame(games.isEmpty ? 'Gen ${gift.generation}' : games))));
      return;
    }
    // X/Y, ROZA, Sol/Luna y USUL guardan las tarjetas recibidas: se ofrece dejarla en la bandeja.
    if (GiftTray.of(_editor) != null && GiftTray.accepts(gift, game)) {
      final inTray = await showDialog<bool>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: Text(l10n.giftTrayTitle),
          children: [
            ListTile(
              key: const Key('giftTrayInGame'),
              leading: const Icon(Icons.card_giftcard_rounded),
              title: Text(l10n.giftTrayInGame),
              subtitle: Text(l10n.giftTrayInGameDesc),
              onTap: () => Navigator.pop(ctx, true),
            ),
            ListTile(
              key: const Key('giftTrayInSlot'),
              leading: const Icon(Icons.catching_pokemon_rounded),
              title: Text(l10n.giftTrayInSlot),
              subtitle: Text(l10n.giftTrayInSlotDesc),
              onTap: () => Navigator.pop(ctx, false),
            ),
          ],
        ),
      );
      if (inTray == null || !context.mounted) return;
      if (inTray) {
        try {
          _draft.apply(ReceiveGiftCardEdit(gift.rawCard!, title: gift.title));
          messenger.showSnackBar(SnackBar(content: Text(l10n.giftTrayDone(gift.title))));
        } on SaveEditException catch (e) {
          messenger.showSnackBar(SnackBar(content: Text(e.message)));
        }
        return;
      }
    }
    final lang = guessSaveLanguage(_editor, fallback: context.isSpanish ? 7 : 2);
    await _createEvent(slot, gift, language: EventFactory.languageFor(gift, lang));
  }

  Future<void> importInto(SlotRef slot) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final lang = context.isSpanish ? SpeciesLanguage.es : SpeciesLanguage.en;
    final files = await ref.read(fileSourcesProvider).pickFiles();
    if (files.isEmpty) return;
    final f = files.first;
    final want = PkFormat.forGame(game);
    final ext = p.extension(f.name).replaceFirst('.', '').toLowerCase();
    final format = PkFormat.fromExtension(ext);
    final gcFile = GcKind.fromExtension(ext);
    final native = StoragePkm.extensionFor(game);
    final isNative = native != null && ext == native;
    if (format != want && !isNative && (gcFile == null || gcFile != _gcKind)) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.importWrongFormat(ext.isEmpty ? '?' : ext, _importExts))));
      return;
    }
    final pk = gcFile != null
        ? GcPkm.fromFile(gcFile, f.bytes)
        : (isNative ? StoragePkm.fromFile(ext, f.bytes) : Pkm.fromFile(want, f.bytes));
    if (pk == null || (!want.isGameBoy && !pk.checksumValid)) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.importInvalidPokemon)));
      return;
    }
    _apply(SetSlotEdit(slot, pk..dataGame = game, label: 'Importado'));
    messenger.showSnackBar(SnackBar(content: Text(l10n.importedPokemon(Species.name(pk.species, lang)))));
  }

  void move(SlotRef from, SlotRef to) {
    if (from == to) return;
    _apply(SwapSlotsEdit(from, to));
  }

  void moveToBox(SlotRef from, int box) {
    final editor = _editor;
    for (var s = 0; s < editor.boxSlotCount; s++) {
      if (editor.get(SlotRef.box(box, s)) == null) {
        move(from, SlotRef.box(box, s));
        return;
      }
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.boxFull)));
  }
}

/// Envuelve un hueco con arrastrar (si tiene Pokémon) y soltar.
///
/// Con la selección múltiple de la 2.5, en táctil la pulsación larga empieza la
/// selección (ya no arrastra: mover varios es «Mover a caja»); en escritorio se
/// sigue arrastrando, salvo mientras hay una selección activa.
class _SlotDnD extends StatelessWidget {
  const _SlotDnD({required this.slot, required this.pk, required this.actions, required this.locked, required this.builder});
  final SlotRef slot;
  final Pkm? pk;
  final StorageActions actions;
  final bool locked;
  final Widget Function(BuildContext context, bool hovering) builder;

  @override
  Widget build(BuildContext context) {
    final sel = actions.selection;
    final selecting = sel != null && sel.active;
    final target = DragTarget<SlotDrag>(
      onWillAcceptWithDetails: (d) => !selecting && d.data.ref != slot && !locked,
      onAcceptWithDetails: (d) => actions.move(d.data.ref, slot),
      builder: (context, candidates, _) => builder(context, candidates.isNotEmpty),
    );
    final pk = this.pk;
    if (pk == null || locked || selecting) return target;
    final feedback = Material(
      color: Colors.transparent,
      child: Transform.scale(
        scale: 1.08,
        child: SpeciesAvatar(species: pk.species, form: pk.form, game: pk.dataGame, female: pk.gender == 1, shiny: pk.isShiny, egg: pk.isEgg, size: 64),
      ),
    );
    final data = SlotDrag(slot, pk);
    final dim = Opacity(opacity: 0.25, child: builder(context, false));
    if (_touchFirst) {
      // Sin selección disponible se conserva el arrastre con pulsación larga.
      return sel == null
          ? LongPressDraggable<SlotDrag>(data: data, feedback: feedback, childWhenDragging: dim, child: target)
          : target;
    }
    return Draggable<SlotDrag>(data: data, feedback: feedback, childWhenDragging: dim, child: target);
  }
}

/// Avisos graves de legalidad de un Pokémon. Se memorizan por contenido: cambiar de caja o seleccionar no vuelve a comprobar
/// los Pokémon que no han cambiado (la comprobación es lo más caro de pintar una caja).
final Map<int, int> _warningCache = {};

int _warnings(Pkm pk, GameVersion game) {
  final key = Object.hash(Object.hashAll(pk.data), game.index, pk.format.index);
  final hit = _warningCache[key];
  if (hit != null) return hit;
  if (_warningCache.length > 4000) _warningCache.clear();
  return _warningCache[key] = Legality.check(pk, game).where((i) => i.severity == LegalitySeverity.warning).length;
}

// =================================================================== equipo

/// Equipo: tarjetas con avatar, nombre, apodo y nivel. Tocar = editar; arrastrar = mover.
/// Hueco al que saltar al abrir la partida (desde la Dex): caja (-1 = equipo) y hueco.
typedef SlotFocus = ({int box, int slot});

/// Lleva a la vista el widget de [context] tras el primer frame.
void ensureVisibleSoon(BuildContext context) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (context.mounted) {
      Scrollable.ensureVisible(context, alignment: 0.2, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
    }
  });
}

class PartyGrid extends StatefulWidget {
  const PartyGrid({super.key, required this.party, required this.actions, required this.capacity, this.focusSlot});
  final List<Pkm> party;
  final StorageActions actions;
  final int capacity;

  /// Hueco resaltado (salto desde la Dex).
  final int? focusSlot;

  @override
  State<PartyGrid> createState() => _PartyGridState();
}

class _PartyGridState extends State<PartyGrid> {
  @override
  void initState() {
    super.initState();
    if (widget.focusSlot != null) ensureVisibleSoon(context);
  }

  List<Pkm> get party => widget.party;
  StorageActions get actions => widget.actions;
  int get capacity => widget.capacity;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) {
          final cols = c.maxWidth >= 760 ? 3 : (c.maxWidth >= 420 ? 2 : 1);
          const gap = 12.0;
          final w = (c.maxWidth - gap * (cols - 1)) / cols;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (var i = 0; i < party.length; i++)
                SizedBox(
                  width: w,
                  child: _SlotDnD(
                    slot: SlotRef.party(i),
                    pk: party[i],
                    actions: actions,
                    locked: false,
                    builder: (context, hover) => _PartyTile(
                      heroTag: monHeroTag(SlotRef.party(i)),
                      selected: actions.selection?.contains(SlotRef.party(i)) ?? false,
                      onLongPress: actions.selection == null ? null : () => actions.longPressSlot(SlotRef.party(i)),
                      p: party[i],
                      shadow: ShadowMark.applies(party[i], actions.game),
                      event: party[i].isEgg ? null : EventMark.nameOf(party[i]),
                      hover: hover || widget.focusSlot == i,
                      warnings: _warnings(party[i], actions.game),
                      onTap: () => actions.tapSlot(SlotRef.party(i), party[i]),
                    ),
                  ),
                ),
              if (party.length < capacity)
                SizedBox(
                  width: w,
                  child: _SlotDnD(
                    slot: SlotRef.party(party.length),
                    pk: null,
                    actions: actions,
                    locked: false,
                    builder: (context, hover) => _AddTile(hover: hover, onTap: () => actions.emptySlot(SlotRef.party(party.length))),
                  ),
                ),
            ],
          );
        },
      );
}

class _PartyTile extends StatelessWidget {
  static const _avatar = 52.0;

  /// Lo que sobresalen las insignias de la tesela.
  static final _out = SlotMarkBadges.outsetOf(_avatar);

  const _PartyTile({required this.p, required this.hover, required this.warnings, required this.onTap, this.shadow = false, this.event, this.selected = false, this.onLongPress, this.heroTag});
  final Object? heroTag;
  final bool selected;
  final VoidCallback? onLongPress;
  final Pkm p;

  /// Carta de evento reconocida (halo dorado e insignia de regalo).
  final String? event;

  /// Pokémon oscuro en Colosseum/XD: halo, borde morado e insignia.
  final bool shadow;
  final bool hover;
  final int warnings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final name = p.isEgg ? l10n.egg : pokemonName(context, p.species, p.form, p.dataGame);
    final nick = p.isNicknamed && !p.isEgg ? p.nickname : null;
    final tile = Material(
      color: hover ? context.colors.primary.withValues(alpha: 0.12) : (selected ? kSelectionGold.withValues(alpha: 0.10) : tokens.raised),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
            color: hover ? context.colors.primary : (selected ? kSelectionGold : tokens.hairline), width: hover || selected ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        onLongPress: onLongPress,
        // La zona del avatar incluye lo que sobresalen las insignias (centradas en las
        // esquinas de la tesela, que se pueden pulsar enteras); el relleno y el hueco se
        // reducen en lo mismo, así la tesela y el texto quedan donde estaban.
        child: Padding(
          padding: EdgeInsets.fromLTRB(14 - _out, 14 - _out, 14, 14 - _out),
          child: Row(children: [
            Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
              _maybeHero(
                heroTag,
                SpeciesAvatar(
                    species: p.species, form: p.form, game: p.dataGame, female: p.gender == 1, shiny: p.isShiny, egg: p.isEgg, size: _avatar,
                    mark: slotMarkColor(context, shadow: shadow, event: event != null), shinyBadge: false),
              ),
              SlotMarkBadges(avatar: _avatar, shiny: p.isShiny, shadow: shadow, event: event),
              if (warnings > 0) Positioned(left: _out - 5, bottom: _out - 5, child: LegalityDot(count: warnings)),
            ]),
            SizedBox(width: 14 - _out),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(nick ?? name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleMedium),
                const SizedBox(height: 2),
                Text(
                  nick != null ? '$name  #${p.species.toString().padLeft(4, '0')}' : '#${p.species.toString().padLeft(4, '0')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall!.copyWith(color: tokens.muted, fontFeatures: const [FontFeature.tabularFigures()]),
                ),
              ]),
            ),
            if (!p.isEgg)
              Text(l10n.level(p.level),
                  style: context.text.titleSmall!.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: tokens.muted, size: 20),
          ]),
        ),
      ),
    );
    if (!selected) return tile;
    return Stack(clipBehavior: Clip.none, children: [tile, const Positioned(top: -4, right: -4, child: SelectionCheck())]);
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.hover, required this.onTap});
  final bool hover;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Material(
      color: hover ? context.colors.primary.withValues(alpha: 0.12) : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: hover ? context.colors.primary : tokens.hairline, width: hover ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(
          height: 80,
          child: Center(
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.add_rounded, color: tokens.muted),
              const SizedBox(width: 8),
              Flexible(child: Text(context.l10n.addToTeam, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.labelLarge!.copyWith(color: tokens.muted))),
            ]),
          ),
        ),
      ),
    );
  }
}

// =================================================================== cajas

/// Navegador de cajas: selector horizontal + cuadrícula. Soltar en una caja
/// del selector manda el Pokémon a su primer hueco libre.
class BoxBrowser extends StatefulWidget {
  const BoxBrowser({
    super.key,
    required this.editor,
    required this.actions,
    required this.accent,
    required this.revision,
    this.focus,
  });
  final SaveEditor editor;
  final StorageActions actions;
  final Color accent;
  final int revision;

  /// Hueco resaltado al abrir (salto desde la Dex).
  final SlotFocus? focus;

  @override
  State<BoxBrowser> createState() => _BoxBrowserState();
}

class _BoxBrowserState extends State<BoxBrowser> {
  late int _index = widget.focus != null && widget.focus!.box >= 0 ? widget.focus!.box : 0;
  bool _forward = true;
  final _gridKey = GlobalKey();

  // Lo que se pinta de cada caja se calcula una vez por revisión del editor (no en cada reconstrucción).
  int _cacheRev = -1;
  Object? _cacheEditor;
  List<int>? _counts;
  final Map<int, List<Pkm?>> _slotCache = {};

  void _syncCache(SaveEditor e) {
    if (_cacheRev == widget.revision && identical(_cacheEditor, e)) return;
    _cacheRev = widget.revision;
    _cacheEditor = e;
    _counts = null;
    _slotCache.clear();
  }

  /// Caja y revisión para las que ya se precargaron los iconos de las cajas vecinas.
  (int, int)? _warmed;

  /// Precarga los iconos de las cajas vecinas (en memoria y decodificados) para que al deslizar a ellas se vean los
  /// Pokémon desde el primer fotograma, nunca huecos vacíos ni letras.
  void _warmNeighbours(SaveEditor e, int box) {
    if (_warmed == (box, widget.revision)) return;
    _warmed = (box, widget.revision);
    final refs = <SpriteRef>[];
    for (final b in [box - 1, box + 1]) {
      if (b < 0 || b >= e.boxCount) continue;
      final slots = _slotCache.putIfAbsent(b, () => [for (var s = 0; s < e.boxSlotCount; s++) e.get(SlotRef.box(b, s))]);
      for (final pk in slots) {
        if (pk == null) continue;
        final r = Sprites.pokemon(pk.species, form: pk.form, female: pk.gender == 1, shiny: pk.isShiny, egg: pk.isEgg);
        if (r != null) refs.add(r);
      }
    }
    if (refs.isNotEmpty) unawaited(SpriteImage.precache(refs));
  }

  int _countOf(SaveEditor e, int box) {
    final counts = _counts ??= [
      for (var b = 0; b < e.boxCount; b++) [for (var s = 0; s < e.boxSlotCount; s++) e.get(SlotRef.box(b, s))].where((p) => p != null).length,
    ];
    return box < counts.length ? counts[box] : 0;
  }

  /// Arrastrar con la selección activa añade los huecos que se atraviesan.
  void _paint(Offset global, int box, int cols, int count) {
    final sel = widget.actions.selection;
    final rb = _gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (sel == null || rb == null || !rb.hasSize) return;
    const pad = 14.0, gap = 8.0;
    final local = rb.globalToLocal(global) - const Offset(pad, pad);
    final w = rb.size.width - pad * 2;
    if (local.dx < 0 || local.dy < 0 || local.dx >= w) return;
    final cell = (w - gap * (cols - 1)) / cols;
    final col = (local.dx / (cell + gap)).floor(), row = (local.dy / (cell + gap)).floor();
    if (col >= cols) return;
    final i = row * cols + col;
    if (i < 0 || i >= count) return;
    final ref = SlotRef.box(box, i);
    if (widget.editor.get(ref) != null) sel.add(ref);
  }

  @override
  void initState() {
    super.initState();
    if (widget.focus != null && widget.focus!.box >= 0) ensureVisibleSoon(context);
  }

  void _go(int i) {
    if (i == _index || i < 0 || i >= widget.editor.boxCount) return;
    setState(() {
      _forward = i > _index;
      _index = i;
    });
  }

  @override
  Widget build(BuildContext context) {
    final sel = widget.actions.selection;
    if (sel == null) return _build(context);
    // La selección cambia sin que cambie el editor: se reconstruye con ella.
    return ListenableBuilder(listenable: sel, builder: (context, _) => _build(context));
  }

  Widget _build(BuildContext context) {
    final e = widget.editor;
    final selecting = widget.actions.selection?.active ?? false;
    if (e.boxCount == 0) return Text(context.l10n.boxEmpty);
    if (_index >= e.boxCount) _index = 0;
    final tokens = context.tokens;
    final box = _index;
    _syncCache(e);
    _warmNeighbours(e, box);
    final slots = _slotCache.putIfAbsent(box, () => [for (var s = 0; s < e.boxSlotCount; s++) e.get(SlotRef.box(box, s))]);
    final cols = e.boxSlotCount == 25 ? 5 : 6;
    final gb = e.format.isGameBoy;
    return StaggerScope(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        IconButton(
          tooltip: context.l10n.boxPrevious,
          onPressed: box > 0 ? () => _go(box - 1) : null,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: ScrollingChipRow(
            selectedIndex: box,
            children: [
              for (var i = 0; i < e.boxCount; i++)
                Builder(builder: (context) {
                  final selected = i == box;
                  final count = _countOf(e, i);
                  final name = e.boxName(i);
                  return DragTarget<SlotDrag>(
                    onWillAcceptWithDetails: (d) => d.data.ref.box != i,
                    onAcceptWithDetails: (d) => widget.actions.moveToBox(d.data.ref, i),
                    builder: (context, cand, _) => ChoiceChip(
                      selected: selected || cand.isNotEmpty,
                      onSelected: (_) => _go(i),
                      label: Text(count > 0 ? '$name  $count' : name),
                      selectedColor: widget.accent.withValues(alpha: 0.22),
                      side: BorderSide(color: selected || cand.isNotEmpty ? widget.accent : tokens.hairline),
                      showCheckmark: false,
                    ),
                  );
                }),
            ],
          ),
        ),
        IconButton(
          tooltip: context.l10n.boxNext,
          onPressed: box < e.boxCount - 1 ? () => _go(box + 1) : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ]),
      const SizedBox(height: 14),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: GestureDetector(
          // Deslizar en horizontal cambia de caja (táctil; en escritorio se arrastra).
          onHorizontalDragEnd: _touchFirst && !selecting
              ? (d) {
                  final v = d.primaryVelocity ?? 0;
                  if (v.abs() >= 250) _go(v < 0 ? box + 1 : box - 1);
                }
              : null,
          child: GestureDetector(
          key: _gridKey,
          behavior: HitTestBehavior.deferToChild,
          onPanStart: selecting ? (d) => _paint(d.globalPosition, box, cols, slots.length) : null,
          onPanUpdate: selecting ? (d) => _paint(d.globalPosition, box, cols, slots.length) : null,
          child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: tokens.sunken, borderRadius: BorderRadius.circular(22)),
          child: AnimatedSwitcher(
            // Cambio de caja: deslizamiento horizontal con los tokens de movimiento (sin animar con «reducir movimiento»).
            duration: Motion.reduced(context) ? Duration.zero : Motion.medium2,
            switchInCurve: Motion.emphasizedDecelerate,
            switchOutCurve: Motion.emphasizedAccelerate,
            layoutBuilder: (current, previous) => Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
            transitionBuilder: (child, a) {
              final dx = (child.key == ValueKey(box)) == _forward ? 0.16 : -0.16;
              return FadeTransition(
                opacity: a,
                child: SlideTransition(position: Tween(begin: Offset(dx, 0), end: Offset.zero).animate(a), child: child),
              );
            },
            child: GridView.builder(
            key: ValueKey(box),
            // Sin recorte: el resplandor de los huecos marcados de los bordes no se corta.
            clipBehavior: Clip.none,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisSpacing: 8, crossAxisSpacing: 8),
            itemCount: slots.length,
            itemBuilder: (context, i) {
              final ref = SlotRef.box(box, i);
              final pk = slots[i];
              final locked = e.isSlotLocked(ref);
              return StaggerIn(
                index: i,
                delay: LaunchAnimation.listDelay,
                child: _SlotDnD(
                slot: ref,
                pk: pk,
                actions: widget.actions,
                locked: locked,
                builder: (context, hover) => BoxSlot(
                  heroTag: pk == null ? null : monHeroTag(ref),
                  p: pk,
                  shadow: pk != null && ShadowMark.applies(pk, widget.actions.game),
                  event: pk == null || pk.isEgg ? null : EventMark.nameOf(pk),
                  hover: hover || (widget.focus?.box == box && widget.focus?.slot == i && pk != null),
                  locked: locked,
                  warnings: pk == null ? 0 : _warnings(pk, widget.actions.game),
                  selected: widget.actions.selection?.contains(ref) ?? false,
                  onLongPress: pk == null || widget.actions.selection == null ? null : () => widget.actions.longPressSlot(ref),
                  onTap: () {
                    if (pk != null) return widget.actions.tapSlot(ref, pk);
                    if (!selecting) widget.actions.emptySlot(ref);
                  },
                ),
              ),
              );
            },
          ),
          ),
        ),
        ),
        ),
      ),
      const SizedBox(height: 10),
      Text(
        gb ? context.l10n.dragHintGb : (_touchFirst ? context.l10n.dragHintTouch : context.l10n.dragHint),
        style: context.text.bodySmall!.copyWith(color: tokens.muted),
      ),
    ]));
  }
}

/// Etiqueta del vuelo del icono de un hueco al editor: la misma en el hueco y en la cabecera del editor.
Object monHeroTag(SlotRef ref) => 'mon-${ref.box}-${ref.slot}';

Widget _maybeHero(Object? tag, Widget child) => tag == null ? child : Hero(tag: tag, child: child);

/// Hueco de caja (público para las pruebas de geometría).
class BoxSlot extends StatelessWidget {
  const BoxSlot({super.key, required this.p, required this.hover, required this.locked, required this.warnings, required this.onTap, this.shadow = false, this.event, this.selected = false, this.onLongPress, this.heroTag});

  /// Etiqueta del vuelo del icono hacia el editor (el icono del hueco viaja a la cabecera del editor).
  final Object? heroTag;

  /// Elegido en la selección múltiple: aro dorado y ✓ (lo único que se añade al hueco).
  final bool selected;
  final VoidCallback? onLongPress;
  final Pkm? p;

  /// Carta de evento reconocida (halo dorado e insignia de regalo).
  final String? event;

  /// Pokémon oscuro en Colosseum/XD: halo e insignia.
  final bool shadow;
  final bool hover;
  final bool locked;
  final int warnings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final p = this.p;
    final border = hover ? context.colors.primary : tokens.hairline;
    if (p == null) {
      return Material(
        color: hover ? context.colors.primary.withValues(alpha: 0.14) : tokens.raised.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: border, width: hover ? 2 : 1)),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Center(child: Icon(Icons.add_rounded, size: 18, color: tokens.muted.withValues(alpha: 0.35))),
        ),
      );
    }
    final name = p.isEgg ? context.l10n.egg : pokemonName(context, p.species, p.form, p.dataGame);
    final nick = p.isNicknamed && !p.isEgg ? p.nickname : null;
    final markColor = slotMarkColor(context, shadow: shadow, event: event != null);
    return Tooltip(
      message: '${nick ?? name}\n${p.isEgg ? '' : context.l10n.level(p.level)}${p.isShiny ? '  ${context.l10n.shiny}' : ''}'
          '${shadow ? '\n${context.l10n.shadowMarkTooltip}' : ''}'
          '${event != null ? '\n${context.l10n.eventMarkTooltip(event!)}' : ''}',
      child: Material(
        color: hover ? context.colors.primary.withValues(alpha: 0.14) : (selected ? kSelectionGold.withValues(alpha: 0.12) : Colors.transparent),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: hover ? BorderSide(color: border, width: 2) : (selected ? const BorderSide(color: kSelectionGold, width: 2) : BorderSide.none)),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          onLongPress: onLongPress,
          child: LayoutBuilder(
            builder: (context, c) => Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
              _maybeHero(
                heroTag,
                SpeciesAvatar(
                    species: p.species, form: p.form, game: p.dataGame, female: p.gender == 1, shiny: p.isShiny, egg: p.isEgg,
                    size: SlotMarkBadges.avatarFor(c.maxWidth), mark: markColor, shinyBadge: false),
              ),
              if (!p.isEgg && c.maxWidth > 56)
                Positioned(
                  bottom: 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(color: tokens.base.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(6)),
                    child: Text('${p.level}', style: context.text.labelSmall!.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                  ),
                ),
              // Insignias con el centro en las esquinas de la tesela; caben enteras en la celda.
              SlotMarkBadges(avatar: SlotMarkBadges.avatarFor(c.maxWidth), shiny: p.isShiny, shadow: shadow, event: event),
              if (warnings > 0) Positioned(left: 0, bottom: 0, child: LegalityDot(count: warnings, size: 14)),
              if (locked) Positioned(left: 0, child: Icon(Icons.lock_rounded, size: 14, color: tokens.muted)),
              if (selected) const Positioned(top: -3, right: -3, child: SelectionCheck()),
            ]),
          ),
        ),
      ),
    );
  }
}
