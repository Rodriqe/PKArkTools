import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pkcore/pkcore.dart';

import '../../data/update/champions_update.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import 'cards/combat_mode.dart';
import 'cards/tcg_cards_view.dart';

/// Pestaña «Competitivo»: todo lo de Pokémon Champions con la regulación
/// vigente (formato oficial, calculadoras, equipos y Showdown).
///
/// No hay selector de regulaciones: se usa siempre la de los datos en uso
/// (`champions.json`, que se actualiza solo), y cuando cambia, cambia todo.
class CompetitiveScreen extends ConsumerWidget {
  const CompetitiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Se reconstruye cuando llegan datos nuevos del formato.
    ref.watch(championsDataProvider);
    final mode = ref.watch(combatModeProvider);
    final l10n = context.l10n;
    final compact = MediaQuery.sizeOf(context).width < 720;
    final pad = compact ? 16.0 : 32.0;
    final sections = [
      _Section(
        key: const ValueKey('comp-format'),
        icon: Icons.emoji_events_outlined,
        title: l10n.toolsOfficialFormat,
        body: l10n.compFormatDesc,
        route: '/competitivo/formato',
      ),
      _Section(
        key: const ValueKey('comp-stats'),
        icon: Icons.bar_chart_rounded,
        title: l10n.compStatsTitle,
        body: l10n.compStatsDesc,
        route: '/competitivo/estadisticas',
      ),
      _Section(
        key: const ValueKey('comp-damage'),
        icon: Icons.flash_on_rounded,
        title: l10n.compDamageTitle,
        body: l10n.compDamageDesc,
        route: '/competitivo/danio',
      ),
      _Section(
        key: const ValueKey('comp-speed'),
        icon: Icons.speed_rounded,
        title: l10n.compSpeedTitle,
        body: l10n.compSpeedDesc,
        route: '/competitivo/velocidad',
      ),
      _Section(
        key: const ValueKey('comp-teams'),
        icon: Icons.groups_rounded,
        title: l10n.compTeamsTitle,
        body: l10n.compTeamsDesc,
        route: '/competitivo/equipos',
      ),
      _Section(
        key: const ValueKey('comp-showdown'),
        icon: Icons.content_paste_rounded,
        title: l10n.compShowdownTitle,
        body: l10n.compShowdownDesc,
        route: '/competitivo/showdown',
      ),
      _Section(
        key: const ValueKey('comp-top'),
        icon: Icons.leaderboard_rounded,
        title: l10n.compTopTitle,
        body: l10n.compTopDesc,
        route: '/competitivo/top',
      ),
    ];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: ListView(
              padding: EdgeInsets.fromLTRB(pad, compact ? 20 : 36, pad, 32),
              children: [
                Text(l10n.navCompetitive, style: compact ? context.text.displaySmall : context.text.displayMedium),
                const SizedBox(height: 12),
                Semantics(
                  container: true,
                  label: l10n.tcgModeLabel,
                  child: SegmentedButton<CombatMode>(
                    key: const ValueKey('combat-mode'),
                    showSelectedIcon: false,
                    segments: [
                      // Se muestra «Champions» / «TCG»; el lector de pantalla dice el nombre completo.
                      // Los valores guardados siguen siendo `game` y `cards` (ver combat_mode.dart).
                      ButtonSegment(
                        value: CombatMode.game,
                        label: Semantics(
                          label: l10n.tcgModeChampionsFull,
                          excludeSemantics: true,
                          child: _ModeLabel(l10n.tcgModeChampions, key: const ValueKey('combat-mode-game')),
                        ),
                      ),
                      ButtonSegment(
                        value: CombatMode.cards,
                        label: Semantics(
                          label: l10n.tcgModeTcgFull,
                          excludeSemantics: true,
                          child: _ModeLabel(l10n.tcgModeTcg, key: const ValueKey('combat-mode-cards')),
                        ),
                      ),
                    ],
                    selected: {mode},
                    onSelectionChanged: (s) => ref.read(combatModeProvider.notifier).set(s.first),
                  ),
                ),
                const SizedBox(height: 14),
                if (mode == CombatMode.cards)
                  const TcgCardsView()
                else ...[
                  Text(
                    l10n.compSubtitle(ChampionsFormat.formatName),
                    key: const ValueKey('comp-format-name'),
                    style: context.text.bodyLarge!.copyWith(color: context.tokens.muted),
                  ),
                  const SizedBox(height: 12),
                  const RegulationNotice(),
                  const SizedBox(height: 18),
                  LayoutBuilder(
                    builder: (context, c) {
                      final cols = c.maxWidth >= 640 ? 2 : 1;
                      final w = (c.maxWidth - (cols - 1) * 12) / cols;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [for (final s in sections) SizedBox(width: w, child: s)],
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Etiqueta de un segmento del selector: una sola línea; con el texto muy grande
/// se encoge lo justo en vez de partir la palabra («Champion / s»).
class _ModeLabel extends StatelessWidget {
  const _ModeLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, maxLines: 1, softWrap: false),
  );
}

/// Aviso de una línea: «Regulación M-C · hasta el … · siguiente: …».
class RegulationNotice extends ConsumerWidget {
  const RegulationNotice({super.key, this.now});

  /// Fecha de hoy (tests).
  final DateTime? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(championsDataProvider);
    final l10n = context.l10n;
    final reg = ChampionsFormat.regulation;
    final next = ChampionsFormat.nextRegulation;
    String date(DateTime? d) => d == null ? '?' : formatDate(context, d);
    final today = now ?? DateTime.now();
    final ended = reg.until != null && !today.isBefore(reg.until!);
    final text = ended
        ? l10n.compRegulationEnded(reg.code, date(reg.until))
        : l10n.compRegulationUntil(
            reg.code,
            date(reg.until),
            next == null
                ? l10n.toolsChampionsNextNotAnnounced
                : next.from == null
                ? next.code
                : l10n.toolsChampionsNextFrom(date(next.from), next.code),
          );
    return Row(
      key: const ValueKey('comp-regulation'),
      children: [
        Icon(
          ended ? Icons.update_rounded : Icons.event_rounded,
          size: 16,
          color: ended ? context.colors.error : context.tokens.muted,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({super.key, required this.icon, required this.title, required this.body, required this.route});
  final IconData icon;
  final String title;
  final String body;
  final String route;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.go(route),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: context.colors.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.titleMedium),
                  const SizedBox(height: 4),
                  Text(body, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: context.tokens.muted),
          ],
        ),
      ),
    ),
  );
}
