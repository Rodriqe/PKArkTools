import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pkcore/pkcore.dart';

import '../../data/walker_providers.dart';
import '../../data/walker_store.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/species_avatar.dart';
import 'paseo_widgets.dart';

/// Pestaña «Paseo»: los paseos del Pokéwalker de HeartGold/SoulSilver (en curso y entregados) y el botón de uno
/// nuevo. En escritorio no se cuentan pasos: se puede ver, seguir y entregar un paseo hecho en el teléfono.
class PaseoScreen extends ConsumerWidget {
  const PaseoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final compact = MediaQuery.sizeOf(context).width < 720;
    final pad = compact ? 16.0 : 32.0;
    final walks = ref.watch(walksProvider);
    final entries = ref.watch(arcaEntriesProvider).value ?? const [];
    final hasHgss = entries.any((e) => e.game == GameVersion.heartGoldSoulSilver);
    final source = ref.watch(stepSourceProvider);
    final store = ref.watch(walkerStoreProvider);
    final readOnly = store?.readOnly ?? true;
    final canStart = hasHgss && source.canCount && !readOnly;
    final data = walks.value;
    final active = [
      for (final w in data?.walks ?? const <StoredWalk>[])
        if (w.session.status == WalkStatus.walking) w,
    ];
    final done = [
      for (final w in data?.walks ?? const <StoredWalk>[])
        if (w.session.status != WalkStatus.walking) w,
    ];
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(key: const ValueKey('pw-back'), onPressed: () => context.go('/arca')),
      ),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: EdgeInsets.fromLTRB(pad, compact ? 20 : 36, pad, 32),
              children: [
                Text(l10n.pwTitle, style: compact ? context.text.displaySmall : context.text.displayMedium),
                const SizedBox(height: 6),
                Text(
                  l10n.pwSubtitle,
                  key: const ValueKey('pw-subtitle'),
                  style: context.text.bodyLarge!.copyWith(color: context.tokens.muted),
                ),
                const SizedBox(height: 14),
                const HgssNotice(key: ValueKey('pw-hgss-only')),
                if (!source.canCount)
                  _Note(key: const ValueKey('pw-desktop-note'), icon: Icons.desktop_windows_outlined, text: l10n.pwDesktopNote),
                if (readOnly && store != null)
                  _Note(key: const ValueKey('pw-network-note'), icon: Icons.lock_outline_rounded, text: l10n.pwNetworkNote),
                if (!hasHgss) _Note(key: const ValueKey('pw-no-hgss'), icon: Icons.info_outline_rounded, text: l10n.pwNoHgss),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    key: const ValueKey('pw-new'),
                    onPressed: canStart ? () => context.go('/arca/paseo/nuevo') : null,
                    icon: const Icon(Icons.directions_walk_rounded),
                    label: Text(l10n.pwNew),
                  ),
                ),
                const SizedBox(height: 8),
                if (walks.isLoading && data == null)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                if (data != null && data.unreadable.isNotEmpty)
                  _Note(icon: Icons.warning_amber_rounded, text: l10n.pwUnreadable(data.unreadable.length)),
                if (data != null && data.walks.isEmpty && hasHgss)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      l10n.pwNoWalks,
                      key: const ValueKey('pw-empty'),
                      style: context.text.bodyMedium!.copyWith(color: context.tokens.muted),
                    ),
                  ),
                if (active.isNotEmpty) PaseoLabel(l10n.pwActive),
                for (final w in active) Padding(padding: const EdgeInsets.only(bottom: 8), child: WalkTile(w.session)),
                if (done.isNotEmpty) PaseoLabel(l10n.pwFinished),
                for (final w in done) Padding(padding: const EdgeInsets.only(bottom: 8), child: WalkTile(w.session)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: context.tokens.muted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
        ),
      ],
    ),
  );
}

/// Un paseo en la lista: Pokémon, ruta, pasos y vatios.
class WalkTile extends StatelessWidget {
  const WalkTile(this.session, {super.key});
  final WalkSession session;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final w = session.walker;
    final delivered = session.status == WalkStatus.returned;
    final route = courseName(context, session.course);
    return PaseoCard(
      key: ValueKey('pw-walk-${session.id}'),
      onTap: () => context.go('/arca/paseo/ver/${session.id}'),
      child: Row(
        children: [
          SpeciesAvatar(species: w.species, size: 46, game: GameVersion.heartGoldSoulSilver, female: w.gender == 1),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${speciesName(context, w.species)} · ${l10n.pwLevel(w.level)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.pwWalkLine(route, formatMoney(context, session.steps), formatMoney(context, session.wattsEarned)),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Chip(
            visualDensity: VisualDensity.compact,
            label: Text(delivered ? l10n.pwDelivered : l10n.pwInProgress),
            backgroundColor: delivered ? context.tokens.sunken : context.tokens.glow,
          ),
        ],
      ),
    );
  }
}
