import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pkcore/pkcore.dart';

import '../../editing/draft.dart';
import '../../theme/app_theme.dart';
import '../common/adaptive.dart';
import '../common/format.dart';
import '../common/game_icons.dart';

String badgeRegionName(BuildContext context, BadgeRegion r) {
  final l10n = context.l10n;
  return switch (r) {
    BadgeRegion.kanto => l10n.regionKanto,
    BadgeRegion.johto => l10n.regionJohto,
    BadgeRegion.hoenn => l10n.regionHoenn,
    BadgeRegion.sinnoh => l10n.regionSinnoh,
    BadgeRegion.unova => l10n.regionUnova,
    BadgeRegion.kalos => l10n.regionKalos,
  };
}

/// Medallas de gimnasio del juego (2.5): una cuadrícula por región con el icono
/// real de cada medalla; tocar una la pone o la quita. Solo cambia los flags de
/// medalla. La segunda región (Kanto en Oro/Plata/Cristal y HeartGold/SoulSilver)
/// empieza plegada.
class BadgesSection extends ConsumerStatefulWidget {
  const BadgesSection({super.key, required this.snapshotId, required this.editor});
  final int snapshotId;
  final SaveEditor editor;

  @override
  ConsumerState<BadgesSection> createState() => _BadgesSectionState();
}

class _BadgesSectionState extends ConsumerState<BadgesSection> {
  final Set<BadgeRegion> _open = {};

  void _apply(Map<String, bool> changes) {
    if (changes.isEmpty) return;
    ref.read(draftProvider(widget.snapshotId).notifier).apply(SetBadgesEdit(changes));
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.editor.badges;
    if (store == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final tokens = context.tokens;
    final es = context.isSpanish;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var gi = 0; gi < store.groups.length; gi++) ...[
        Builder(builder: (context) {
          final g = store.groups[gi];
          final expanded = gi == 0 || _open.contains(g.region);
          final region = badgeRegionName(context, g.region);
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(
                child: Text(l10n.badgesRegion(g.count, region, g.defs.length).toUpperCase(),
                    key: ValueKey('badges-${g.region.name}-title'),
                    style: context.text.labelMedium!.copyWith(color: context.colors.primary, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
              ),
              if (gi > 0)
                ActionChip(
                  key: ValueKey('badges-${g.region.name}-toggle'),
                  label: Text(expanded ? l10n.badgesHide : l10n.badgesShow),
                  onPressed: () => setState(() => expanded ? _open.remove(g.region) : _open.add(g.region)),
                ),
              if (expanded) ...[
                TextButton(
                  key: ValueKey('badges-${g.region.name}-all'),
                  onPressed: g.count == g.defs.length ? null : () => _apply({for (final d in g.defs) d.key: true}),
                  child: Text(l10n.badgesAll),
                ),
                TextButton(
                  key: ValueKey('badges-${g.region.name}-none'),
                  onPressed: g.count == 0 ? null : () => _apply({for (final d in g.defs) d.key: false}),
                  child: Text(l10n.badgesNone),
                ),
              ],
            ]),
            if (expanded) ...[
              const SizedBox(height: 10),
              LayoutBuilder(builder: (context, c) {
                final cols = c.maxWidth >= 560 ? 8 : 4;
                const gap = 10.0;
                final w = (c.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(spacing: gap, runSpacing: gap, children: [
                  for (var i = 0; i < g.defs.length; i++)
                    SizedBox(
                      width: w,
                      child: _BadgeTile(
                        key: ValueKey(g.defs[i].key),
                        def: g.defs[i],
                        earned: g.isSet(i),
                        name: g.defs[i].name(es),
                        onTap: () => _apply({g.defs[i].key: !g.isSet(i)}),
                      ),
                    ),
                ]);
              }),
            ],
          ]);
        }),
        const SizedBox(height: 18),
      ],
      Text(l10n.badgesNote, style: context.text.bodySmall!.copyWith(color: tokens.muted)),
    ]);
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({super.key, required this.def, required this.earned, required this.name, required this.onTap});
  final BadgeDef def;
  final bool earned;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      selected: earned,
      label: name,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
          decoration: BoxDecoration(
            color: earned ? tokens.raised : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: earned ? context.colors.primary.withValues(alpha: 0.6) : tokens.hairline),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            BadgeIcon(badge: def, size: 48, earned: earned),
            const SizedBox(height: 4),
            Text(name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.text.labelSmall!.copyWith(color: earned ? context.colors.onSurface : tokens.muted)),
          ]),
        ),
      ),
    );
  }
}

/// «Pokédex de esta partida»: cuántas especies hay vistas y capturadas y los
/// dos atajos para marcarlas todas (solo cambia las marcas, no agrega Pokémon).
class DexMarksCard extends ConsumerWidget {
  const DexMarksCard({super.key, required this.snapshotId, required this.editor});
  final int snapshotId;
  final SaveEditor editor;

  Future<void> _mark(BuildContext context, WidgetRef ref, PokedexBulk bulk, int total) async {
    final l10n = context.l10n;
    final seen = bulk == PokedexBulk.markAllSeen;
    final ok = await confirmAdaptive(
      context,
      icon: Icons.auto_stories_rounded,
      title: seen ? l10n.dexMarkSeenTitle : l10n.dexMarkCaughtTitle,
      body: seen ? l10n.dexMarkSeenBody(total) : l10n.dexMarkCaughtBody(total),
      confirm: seen ? l10n.dexMarkSeen : l10n.dexMarkCaught,
      cancel: l10n.cancel,
    );
    if (ok) ref.read(draftProvider(snapshotId).notifier).apply(PokedexEdit.bulk(bulk));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dex = editor.pokedex;
    if (dex == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final tokens = context.tokens;
    final counts = dex.counts;
    final total = dex.species.length;
    Widget row(String label, int n) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label),
          Text('$n / $total', style: context.text.titleSmall!.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
        ]);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(l10n.dexOfSave.toUpperCase(),
          style: context.text.labelMedium!.copyWith(color: context.colors.primary, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: tokens.raised, borderRadius: BorderRadius.circular(14), border: Border.all(color: tokens.hairline)),
        child: Column(children: [row(l10n.dexSeen, counts.seen), const SizedBox(height: 8), row(l10n.dexCaught, counts.caught)]),
      ),
      const SizedBox(height: 10),
      OutlinedButton(
        key: const ValueKey('dex-mark-seen'),
        onPressed: () => _mark(context, ref, PokedexBulk.markAllSeen, total),
        child: Text(l10n.dexMarkSeen),
      ),
      const SizedBox(height: 8),
      OutlinedButton(
        key: const ValueKey('dex-mark-caught'),
        onPressed: () => _mark(context, ref, PokedexBulk.markAllCaught, total),
        child: Text(l10n.dexMarkCaught),
      ),
      const SizedBox(height: 8),
      Text(l10n.dexMarkNote, style: context.text.bodySmall!.copyWith(color: tokens.muted)),
    ]);
  }
}
