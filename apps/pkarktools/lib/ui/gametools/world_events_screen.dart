import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pkcore/pkcore.dart';

import '../../editing/draft.dart';
import '../../theme/app_theme.dart';
import '../collection/collection_common.dart';
import '../common/format.dart';
import '../common/species_avatar.dart';
import '../editor/pickers.dart' show GameTextX;

/// Eventos del mundo (2.8): reloj interno de Rubí/Zafiro/Esmeralda, errantes de Gen 4, encuentros fijos que se pueden repetir y
/// eventos oficiales con objeto. Los cambios van al borrador de la partida (se deshacen y se guardan como copia nueva).
class WorldEventsScreen extends ConsumerStatefulWidget {
  const WorldEventsScreen({super.key, required this.snapshotId, required this.game});
  final int snapshotId;
  final GameVersion game;

  static bool available(SaveEditor ed, GameVersion game) => WorldEvents.actions(ed, game).isNotEmpty || WorldEvents.roamers(ed).isNotEmpty || ed.roamerBlock != null;

  static Future<void> open(BuildContext context, {required int snapshotId, required GameVersion game}) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => WorldEventsScreen(snapshotId: snapshotId, game: game)));

  @override
  ConsumerState<WorldEventsScreen> createState() => _WorldEventsScreenState();
}

class _WorldEventsScreenState extends ConsumerState<WorldEventsScreen> {
  final Set<String> _applied = {};

  void _apply(SaveEditor ed, WorldAction a) {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final title = a.title(context.dataLang);
    final ops = WorldEvents.edits(ed, a, widget.game);
    if (ops == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.wevFailed(title))));
      return;
    }
    try {
      final draft = ref.read(draftProvider(widget.snapshotId).notifier);
      for (final op in ops) {
        draft.apply(op);
      }
    } on SaveEditException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    setState(() => _applied.add(a.id));
    messenger.showSnackBar(SnackBar(content: Text(l10n.wevApplied(title))));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.dataLang;
    final ed = ref.watch(draftProvider(widget.snapshotId)).editor;
    if (ed == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final game = widget.game;
    final writable = !ed.readOnly;
    final actions = WorldEvents.actions(ed, game);
    final roamers = WorldEvents.roamers(ed);
    final clock = actions.where((a) => a.kind == WorldKind.clock).toList();
    final stat = actions.where((a) => a.kind == WorldKind.staticEncounter).toList();
    final official = actions.where((a) => a.kind == WorldKind.official).toList();
    return ColPage(
      title: l10n.wevTitle,
      subtitle: l10n.wevIntro,
      children: [
        if (!writable) ColNote(l10n.gtNotWritable, icon: Icons.lock_outline_rounded),
        if (clock.isNotEmpty) ...[ColLabel(l10n.wevClock), for (final a in clock) _card(context, ed, a, writable)],
        if (ed.roamerBlock != null) ...[
          ColLabel(l10n.wevRoamers),
          if (roamers.isEmpty) ColNote(l10n.wevRoamersNone),
          for (final r in roamers)
            ColCard(
              key: ValueKey('wev-roamer-${r.species}'),
              child: Row(children: [
                SpeciesAvatar(species: r.species, game: game, size: 44, shinyBadge: false),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l10n.wevRoamerLine(speciesName(context, r.species), '${r.level}'), style: context.text.titleSmall),
                    Text(
                      r.active ? l10n.wevRoamerInfo('${r.map}', '${r.hp}', r.pid.toRadixString(16).toUpperCase().padLeft(8, '0')) : l10n.wevRoamerOff,
                      style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
                    ),
                  ]),
                ),
                Icon(r.active ? Icons.radar_rounded : Icons.pause_circle_outline_rounded, color: r.active ? context.tokens.shiny : context.tokens.muted),
              ]),
            ),
        ],
        if (stat.isNotEmpty) ...[ColLabel(l10n.wevStatic), for (final a in stat) _card(context, ed, a, writable)],
        if (official.isNotEmpty) ...[ColLabel(l10n.wevOfficial), for (final a in official) _card(context, ed, a, writable)],
        if (actions.isEmpty && ed.roamerBlock == null) ColNote(l10n.wevNone),
        const SizedBox(height: 8),
        ColNote(l10n.wevFoot),
        // Para el idioma de los datos de la acción.
        Offstage(child: Text(lang.name)),
      ],
    );
  }

  Widget _card(BuildContext context, SaveEditor ed, WorldAction a, bool writable) {
    final l10n = context.l10n;
    final lang = context.dataLang;
    final done = a.done || _applied.contains(a.id);
    return ColCard(
      key: ValueKey('wev-${a.id}'),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (a.species != 0) ...[SpeciesAvatar(species: a.species, game: widget.game, size: 44, shinyBadge: false), const SizedBox(width: 12)],
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a.title(lang), style: context.text.titleSmall),
            const SizedBox(height: 2),
            Text(a.note(lang), style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        FilledButton.tonal(
          key: ValueKey('wev-apply-${a.id}'),
          onPressed: done || !writable ? null : () => _apply(ed, a),
          style: FilledButton.styleFrom(visualDensity: VisualDensity.compact),
          child: Text(_applied.contains(a.id) ? l10n.wevDone : (a.done ? l10n.wevAlready : l10n.wevApply)),
        ),
      ]),
    );
  }
}
