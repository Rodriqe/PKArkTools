import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pkcore/pkcore.dart';

import '../../editing/draft.dart';
import '../common/format.dart';
import '../legalize/create_from_set_screen.dart';
import '../gametools/daycare_screen.dart';
import '../gametools/nuzlocke_screen.dart';
import '../gametools/world_events_screen.dart';
import 'box_sort_ui.dart';
import 'showdown_ui.dart';
import 'trade_evolution_screen.dart';

/// Herramientas de la sección Pokémon de una partida: Showdown (importar y
/// exportar), ordenar cajas y formato oficial.
class SaveToolsBar extends ConsumerWidget {
  const SaveToolsBar({super.key, required this.snapshotId, required this.editor, this.onTransfer});
  final int snapshotId;
  final SaveEditor editor;

  /// «Transferir Pokémon…» (solo en la última copia y si se puede escribir).
  final VoidCallback? onTransfer;

  DraftController _draft(WidgetRef ref) => ref.read(draftProvider(snapshotId).notifier);

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final r = await showShowdownImport(context, editor: editor);
    if (r == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final slots = placementFor(editor, r.pokemon.length, r.target);
    var added = 0;
    try {
      for (var i = 0; i < slots.length; i++) {
        _draft(ref).apply(SetSlotEdit(slots[i], r.pokemon[i], label: 'Importado de Showdown'));
        added++;
      }
    } on SaveEditException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
    if (added > 0 && context.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(context.l10n.toolsPokemonAddedToThe(added))));
    }
  }

  Future<void> _sort(BuildContext context, WidgetRef ref) async {
    final plan = await showBoxSort(context, editor);
    if (plan == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      _draft(ref).apply(RearrangeSlotsEdit(plan.layout));
      messenger.showSnackBar(
        SnackBar(
          content: Text(context.l10n.toolsBoxesSorted),
          action: SnackBarAction(label: context.l10n.toolsUndo, onPressed: () => _draft(ref).undo()),
        ),
      );
    } on SaveEditException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final writable = !editor.readOnly && editor.canEditStorage;
    final hasBoxes = editor.boxCount > 0;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (onTransfer != null)
          OutlinedButton.icon(
            key: const ValueKey('tool-transfer'),
            onPressed: onTransfer,
            icon: const Icon(Icons.swap_horiz_rounded),
            label: Text(context.l10n.transferPokemonMenu),
          ),
        if (writable)
          OutlinedButton.icon(
            key: const ValueKey('tool-showdown-import'),
            onPressed: () => _import(context, ref),
            icon: const Icon(Icons.content_paste_go_rounded),
            label: Text(context.l10n.toolsImportFromShowdown),
          ),
        if (writable && Legalizer.supports(editor.game))
          OutlinedButton.icon(
            key: const ValueKey('tool-create-set'),
            onPressed: () => runCreateFromSet(context, ref, snapshotId, editor),
            icon: const Icon(Icons.verified_user_rounded),
            label: Text(context.l10n.csEntry),
          ),
        if (editor.partyCapacity > 0)
          OutlinedButton.icon(
            key: const ValueKey('tool-showdown-export'),
            onPressed: () => showShowdownExport(context, editor.party, editor.game),
            icon: const Icon(Icons.ios_share_rounded),
            label: Text(context.l10n.toolsTeamToShowdown),
          ),
        if (writable && TradeEvolution.inSave(editor).isNotEmpty)
          OutlinedButton.icon(
            key: const ValueKey('tool-trade-evolution'),
            onPressed: () => TradeEvolutionScreen.open(context, snapshotId: snapshotId, game: editor.game),
            icon: const Icon(Icons.auto_awesome_rounded),
            label: Text(context.l10n.tradeEvoTitle),
          ),
        if (writable && hasBoxes)
          OutlinedButton.icon(
            key: const ValueKey('tool-sort'),
            onPressed: () => _sort(context, ref),
            icon: const Icon(Icons.sort_rounded),
            label: Text(context.l10n.toolsSortBoxes),
          ),
        // Herramientas de juego (2.8).
        if (writable && EggMaker.supports(editor.game))
          OutlinedButton.icon(
            key: const ValueKey('tool-daycare'),
            onPressed: () => DaycareScreen.open(context, snapshotId: snapshotId, game: editor.game),
            icon: const Icon(Icons.egg_outlined),
            label: Text(context.l10n.dayEntry),
          ),
        if (Nuzlocke.supports(editor.game) || WhereToCatch.supports(editor.game))
          OutlinedButton.icon(
            key: const ValueKey('tool-nuzlocke'),
            onPressed: () => NuzlockeScreen.open(context, snapshotId: snapshotId, game: editor.game),
            icon: const Icon(Icons.flag_outlined),
            label: Text(context.l10n.nuzEntry),
          ),
        if (WorldEventsScreen.available(editor, editor.game))
          OutlinedButton.icon(
            key: const ValueKey('tool-world-events'),
            onPressed: () => WorldEventsScreen.open(context, snapshotId: snapshotId, game: editor.game),
            icon: const Icon(Icons.public_rounded),
            label: Text(context.l10n.wevEntry),
          ),
        // Pokéwalker (Paseo): solo en HeartGold/SoulSilver; el Pokémon sale de esta copia.
        if (editor.game == GameVersion.heartGoldSoulSilver)
          OutlinedButton.icon(
            key: const ValueKey('tool-paseo'),
            onPressed: () => context.go('/arca/paseo/nuevo?copia=$snapshotId'),
            icon: const Icon(Icons.directions_walk_rounded),
            label: Text(context.l10n.navPaseo),
          ),
        OutlinedButton.icon(
          key: const ValueKey('tool-official'),
          onPressed: () => context.go('/competitivo/formato'),
          icon: const Icon(Icons.emoji_events_outlined),
          label: Text(context.l10n.toolsOfficialFormat),
        ),
      ],
    );
  }
}
