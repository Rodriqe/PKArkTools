import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pkcore/pkcore.dart';

import '../../editing/draft.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import 'pokemon_views.dart';

/// Barra inferior de la selección múltiple (2.5): cuántos hay elegidos y las
/// acciones sobre ellos. No ocupa nada mientras no hay selección.
class SelectionDock extends ConsumerWidget {
  const SelectionDock({
    super.key,
    required this.selection,
    required this.snapshotId,
    required this.game,
    required this.slotId,
    required this.isLatest,
  });

  final SlotSelection selection;
  final int snapshotId;
  final GameVersion game;
  final int slotId;
  final bool isLatest;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListenableBuilder(
        listenable: selection,
        builder: (context, _) {
          if (!selection.active) return const SizedBox.shrink();
          final draft = ref.watch(draftProvider(snapshotId));
          final editor = draft.editor;
          if (editor == null) return const SizedBox.shrink();
          final actions = StorageActions(context, ref, snapshotId, game, slotId: slotId, isLatest: isLatest, selection: selection);
          return SelectionBar(
            count: selection.count,
            writable: !editor.readOnly && editor.canEditStorage,
            canSend: isLatest && !editor.readOnly,
            evolvable: actions.evolvableInSelection().length,
            hasBoxMon: selection.refs.any((r) => !r.isParty),
            onClear: selection.clear,
            onMove: actions.moveSelectionToBox,
            onDuplicate: actions.duplicateSelection,
            onSend: actions.sendSelection,
            onShowdown: actions.showdownSelection,
            onSort: actions.sortSelection,
            onRelease: actions.releaseSelection,
            onEvolve: actions.evolveSelection,
            onBank: actions.bankSelection,
          );
        },
      );
}

/// La barra en sí (sin estado, para poder dibujarla en las capturas).
class SelectionBar extends StatelessWidget {
  const SelectionBar({
    super.key,
    required this.count,
    required this.writable,
    required this.canSend,
    required this.evolvable,
    required this.hasBoxMon,
    required this.onClear,
    required this.onMove,
    required this.onDuplicate,
    required this.onSend,
    required this.onShowdown,
    required this.onSort,
    required this.onRelease,
    required this.onEvolve,
    this.onBank,
  });

  final int count;
  final bool writable, canSend, hasBoxMon;
  final int evolvable;
  final VoidCallback onClear, onMove, onDuplicate, onSend, onShowdown, onSort, onRelease, onEvolve;

  /// «Banco» (2.7): llevar la selección al Banco de Pokémon.
  final VoidCallback? onBank;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final tiles = <Widget>[
      _Act(key: const ValueKey('sel-move'), icon: Icons.drive_file_move_outlined, label: l10n.selMoveToBox, onTap: writable ? onMove : null),
      _Act(key: const ValueKey('sel-duplicate'), icon: Icons.copy_rounded, label: l10n.selDuplicate, onTap: writable ? onDuplicate : null),
      _Act(key: const ValueKey('sel-send'), icon: Icons.swap_horiz_rounded, label: l10n.selSendToSave, onTap: canSend ? onSend : null),
      if (onBank != null) _Act(key: const ValueKey('sel-bank'), icon: Icons.inventory_2_outlined, label: l10n.bankSelectionAction, onTap: canSend ? onBank : null),
      _Act(key: const ValueKey('sel-showdown'), icon: Icons.ios_share_rounded, label: l10n.selShowdown, onTap: onShowdown),
      _Act(key: const ValueKey('sel-sort'), icon: Icons.sort_rounded, label: l10n.selSort, onTap: writable && hasBoxMon ? onSort : null),
      _Act(
          key: const ValueKey('sel-release'),
          icon: Icons.delete_outline_rounded,
          label: l10n.selRelease,
          color: context.colors.error,
          onTap: writable ? onRelease : null),
    ];
    return Material(
      color: tokens.raised,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        side: BorderSide(color: tokens.hairline),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  IconButton(
                    key: const ValueKey('sel-clear'),
                    tooltip: l10n.selClear,
                    onPressed: onClear,
                    icon: const Icon(Icons.close_rounded),
                  ),
                  Expanded(
                    child: Text(l10n.selCount(count),
                        key: const ValueKey('sel-count'), style: context.text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  if (count == 1)
                    Flexible(
                      child: Text(l10n.selAddHint,
                          textAlign: TextAlign.end, style: context.text.bodySmall!.copyWith(color: tokens.muted), maxLines: 2),
                    ),
                ]),
                const SizedBox(height: 6),
                LayoutBuilder(builder: (context, c) {
                  final cols = c.maxWidth >= 640 ? tiles.length : 4;
                  const gap = 6.0;
                  final w = (c.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(spacing: gap, runSpacing: gap, children: [for (final t in tiles) SizedBox(width: w, child: t)]);
                }),
                if (evolvable > 0) ...[
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    key: const ValueKey('sel-evolve'),
                    onPressed: writable ? onEvolve : null,
                    icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                    label: Text(l10n.selEvolve(evolvable)),
                  ),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _Act extends StatelessWidget {
  const _Act({super.key, required this.icon, required this.label, required this.onTap, this.color});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final c = onTap == null ? tokens.muted.withValues(alpha: 0.5) : (color ?? context.colors.onSurface);
    return Material(
      color: tokens.sunken,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 20, color: c),
            const SizedBox(height: 3),
            Text(label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelMedium!.copyWith(color: c, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }
}
