import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/tcg/tcg_meta.dart';
import '../../../data/update/tcg_meta_update.dart';
import '../../../theme/app_theme.dart';
import '../../common/format.dart';
import 'tcg_format.dart';
import 'tcg_images.dart';

/// Rutas de las listas de mazo.
String tcgDeckRoute(String deckId) => '/competitivo/cartas/mazo/${Uri.encodeComponent(deckId)}';
String tcgTournamentRoute(String tournamentId) => '/competitivo/cartas/torneo/${Uri.encodeComponent(tournamentId)}';

/// Combate → TCG: «Top» de mazos y «Ganadores» del Estándar del JCC Pokémon
/// (datos de Limitless; docs/datos-tcg.md).
class TcgCardsView extends ConsumerStatefulWidget {
  const TcgCardsView({super.key});

  @override
  ConsumerState<TcgCardsView> createState() => _TcgCardsViewState();
}

enum _Tab { top, winners }

class _TcgCardsViewState extends ConsumerState<TcgCardsView> {
  _Tab _tab = _Tab.top;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = ref.watch(tcgMetaProvider);
    final meta = status.value?.meta;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<_Tab>(
          key: const ValueKey('tcg-tabs'),
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: _Tab.top, label: Text(l10n.tcgTabTop, key: const ValueKey('tcg-tab-top'))),
            ButtonSegment(value: _Tab.winners, label: Text(l10n.tcgTabWinners, key: const ValueKey('tcg-tab-winners'))),
          ],
          selected: {_tab},
          onSelectionChanged: (s) => setState(() => _tab = s.first),
        ),
        const SizedBox(height: 14),
        if (meta == null)
          _NoData(loading: status.isLoading)
        else ...[
          _Header(meta: meta, status: status.value!),
          const SizedBox(height: 12),
          if (_tab == _Tab.top) _TopList(meta: meta) else _WinnersList(meta: meta),
        ],
      ],
    );
  }
}

class _NoData extends StatelessWidget {
  const _NoData({required this.loading});
  final bool loading;

  @override
  Widget build(BuildContext context) => Padding(
    key: const ValueKey('tcg-nodata'),
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Center(
      child: loading
          ? const CircularProgressIndicator()
          : Text(context.l10n.tcgNoData, textAlign: TextAlign.center, style: context.text.bodyLarge!.copyWith(color: context.tokens.muted)),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.meta, required this.status});
  final TcgMeta meta;
  final TcgMetaStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.text.bodySmall!.copyWith(color: context.tokens.muted);
    return Column(
      key: const ValueKey('tcg-header'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.tcgHeaderLine(l10n.tcgTournaments(meta.tournamentCount), tcgDateRange(context, meta.from, meta.to), l10n.tcgDecks(meta.totalDecks)),
          key: const ValueKey('tcg-header-line'),
          style: context.text.bodyMedium!.copyWith(color: context.tokens.muted),
        ),
        const SizedBox(height: 2),
        Text(l10n.tcgSourceLine(meta.minPlayers), key: const ValueKey('tcg-source-line'), style: muted),
        const SizedBox(height: 2),
        Text(
          status.failed ? '${l10n.tcgUpdated(tcgNbsp(formatDate(context, meta.generatedAt.toLocal())))} · ${l10n.tcgUpdateFailed}' : l10n.tcgUpdated(tcgNbsp(formatDate(context, meta.generatedAt.toLocal()))),
          key: const ValueKey('tcg-updated'),
          style: muted,
        ),
      ],
    );
  }
}

/// Mazos que se ven antes de «Ver todos».
const tcgTopShown = 10;

class _TopList extends StatefulWidget {
  const _TopList({required this.meta});
  final TcgMeta meta;

  @override
  State<_TopList> createState() => _TopListState();
}

class _TopListState extends State<_TopList> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final decks = widget.meta.decks;
    final shown = _all ? decks : decks.take(tcgTopShown).toList();
    final maxUsage = decks.isEmpty ? 1.0 : widget.meta.usagePct(decks.first);
    // Un mismo ancho para todas las filas (también las de «Ver todos», para que no
    // cambie al desplegar): el del porcentaje de uso más ancho de la lista.
    final percentWidth = tcgWidestPercent(context, context.text.titleSmall!, [for (final d in decks) widget.meta.usagePct(d)]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, d) in shown.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _DeckTile(key: ValueKey('tcg-deck-${d.id}'), rank: i + 1, deck: d, usage: widget.meta.usagePct(d), maxUsage: maxUsage, percentWidth: percentWidth),
          ),
        if (decks.length > tcgTopShown)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: OutlinedButton(
              key: const ValueKey('tcg-view-all'),
              onPressed: () => setState(() => _all = !_all),
              child: Text(_all ? l10n.tcgViewLess : l10n.tcgViewAll),
            ),
          ),
      ],
    );
  }
}

class _DeckTile extends StatelessWidget {
  const _DeckTile({super.key, required this.rank, required this.deck, required this.usage, required this.maxUsage, required this.percentWidth});

  final int rank;
  final TcgDeck deck;
  final double usage, maxUsage;

  /// Ancho reservado al porcentaje de uso (el mismo en todas las filas).
  final double percentWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final win = deck.winRate;
    final stats = win == null ? l10n.tcgDecks(deck.count) : l10n.tcgDeckStats(l10n.tcgDecks(deck.count), tcgPercent(context, win));
    final usageText = tcgPercent(context, usage);
    final hasList = deck.listId != null;
    final usageStyle = context.text.titleSmall!.copyWith(color: context.colors.primary);
    return Semantics(
      container: true,
      button: hasList,
      label: l10n.tcgDeckSemantics(rank, deck.name, hasList ? stats : '$stats, ${l10n.tcgNoList}', usageText),
      excludeSemantics: true,
      child: Material(
        color: tokens.raised,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: hasList ? () => context.go(tcgDeckRoute(deck.id)) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 22,
                  child: Text('$rank', textAlign: TextAlign.center, style: context.text.titleSmall!.copyWith(color: tokens.muted)),
                ),
                const SizedBox(width: 6),
                TcgDeckSprites(icons: deck.icons, size: 36),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(deck.name, style: context.text.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                      Text(hasList ? stats : '$stats · ${l10n.tcgNoList}', style: context.text.bodySmall!.copyWith(color: tokens.muted)),
                      const SizedBox(height: 4),
                      _UsageBar(value: maxUsage == 0 ? 0 : usage / maxUsage),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                // Ancho fijo (el del porcentaje más ancho de la lista): así la barra de uso
                // mide lo mismo en todas las filas y el resto del sitio es para el texto.
                SizedBox(
                  width: percentWidth,
                  child: Text(usageText, textAlign: TextAlign.end, maxLines: 1, style: usageStyle),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UsageBar extends StatelessWidget {
  const _UsageBar({required this.value});
  final double value;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(3),
    child: SizedBox(
      height: 6,
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        backgroundColor: context.tokens.sunken,
        color: context.colors.primary,
        minHeight: 6,
      ),
    ),
  );
}

class _WinnersList extends StatelessWidget {
  const _WinnersList({required this.meta});
  final TcgMeta meta;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.tcgWinnersIntro, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
        const SizedBox(height: 8),
        for (final t in meta.tournaments)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _WinnerTile(key: ValueKey('tcg-winner-${t.id}'), t: t),
          ),
      ],
    );
  }
}

class _WinnerTile extends StatelessWidget {
  const _WinnerTile({super.key, required this.t});
  final TcgTournament t;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final hasList = t.listId != null;
    final meta = l10n.tcgWinnerMeta(l10n.tcgPlayers(t.players), tcgShortDate(context, t.date), tcgRecordShort(t.wins, t.losses, t.ties));
    return Semantics(
      container: true,
      button: hasList,
      label: '${t.winnerDeckName}, ${t.name}, $meta',
      excludeSemantics: true,
      child: Material(
        color: tokens.raised,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: hasList ? () => context.go(tcgTournamentRoute(t.id)) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                TcgDeckSprites(icons: t.winnerIcons, size: 36),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.winnerDeckName, style: context.text.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                      Text(t.name, style: context.text.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                      Text(meta, style: context.text.bodySmall!.copyWith(color: tokens.muted)),
                      if (!hasList) Text(l10n.tcgNoList, style: context.text.bodySmall!.copyWith(color: tokens.muted)),
                    ],
                  ),
                ),
                if (hasList) Icon(Icons.chevron_right_rounded, color: tokens.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ancho del más ancho de los porcentajes [values] con el estilo y el tamaño de
/// texto actuales (tcgPercent: «7,1 %», «12,3 %»…).
double tcgWidestPercent(BuildContext context, TextStyle style, Iterable<double> values) {
  double widest = 0;
  for (final v in values) {
    final tp = TextPainter(
      text: TextSpan(text: tcgPercent(context, v), style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    if (tp.width > widest) widest = tp.width;
  }
  return widest.ceilToDouble() + 1;
}
