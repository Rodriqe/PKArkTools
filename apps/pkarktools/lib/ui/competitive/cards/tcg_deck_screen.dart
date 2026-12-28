import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/tcg/tcg_image_cache.dart';
import '../../../data/tcg/tcg_live.dart';
import '../../../data/tcg/tcg_meta.dart';
import '../../../data/update/tcg_meta_update.dart';
import '../../../theme/app_theme.dart';
import '../../common/format.dart';
import 'tcg_card_viewer.dart';
import 'tcg_format.dart';
import 'tcg_images.dart';

/// Lista completa de un mazo: la mejor lista reciente de un mazo del Top
/// ([deckId]) o la del mazo ganador de un torneo ([tournamentId]).
class TcgDeckScreen extends ConsumerWidget {
  const TcgDeckScreen.deck({super.key, required String this.deckId}) : tournamentId = null;
  const TcgDeckScreen.tournament({super.key, required String this.tournamentId}) : deckId = null;

  final String? deckId, tournamentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(tcgMetaProvider);
    final meta = status.value?.meta;
    TcgList? list;
    String? title;
    if (meta != null) {
      if (deckId != null) {
        final d = meta.deckById(deckId!);
        list = d == null ? null : meta.listOf(d);
        title = d?.name;
      } else {
        final t = meta.tournamentById(tournamentId!);
        list = t == null ? null : meta.winnerList(t);
        title = t?.winnerDeckName;
      }
    }
    return Scaffold(
      appBar: AppBar(title: Text(title ?? context.l10n.tcgModeTcgFull)),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: meta == null || list == null
                ? Center(
                    child: status.isLoading
                        ? const CircularProgressIndicator()
                        : Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              context.l10n.tcgDeckNotFound,
                              key: const ValueKey('tcg-deck-notfound'),
                              textAlign: TextAlign.center,
                              style: context.text.bodyLarge!.copyWith(color: context.tokens.muted),
                            ),
                          ),
                  )
                : TcgListView(meta: meta, list: list),
          ),
        ),
      ),
    );
  }
}

/// Detalle de una lista: resultado, legalidad, cartas por sección con su
/// imagen y copias, y «Copiar lista» (formato de texto de TCG Live).
class TcgListView extends StatelessWidget {
  const TcgListView({super.key, required this.meta, required this.list});

  final TcgMeta meta;
  final TcgList list;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.text.bodyMedium!.copyWith(color: context.tokens.muted);
    final t = meta.tournamentById(list.tournamentId);
    final place = list.placing;
    final result = [
      if (place != null) l10n.tcgPlacingOf(tcgOrdinal(context, place), list.players) else l10n.tcgPlayers(list.players),
      l10n.tcgRecordFull(list.wins, list.losses, list.ties),
      tcgShortDate(context, list.date),
    ].join(' · ');
    final total = l10n.tcgCards(list.total);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        if (t != null) Text(t.name, key: const ValueKey('tcg-list-tournament'), style: context.text.titleSmall),
        Text(result, key: const ValueKey('tcg-list-result'), style: muted),
        const SizedBox(height: 2),
        Row(
          key: const ValueKey('tcg-list-legal'),
          children: [
            Icon(list.legal ? Icons.verified_outlined : Icons.warning_amber_rounded, size: 16, color: list.legal ? context.colors.primary : context.colors.error),
            const SizedBox(width: 6),
            Expanded(child: Text(list.legal ? l10n.tcgLegalStandard(total) : l10n.tcgNotLegal(total), style: muted)),
          ],
        ),
        const SizedBox(height: 8),
        for (final s in TcgSection.values)
          if (list.section(s).isNotEmpty) _SectionGrid(meta: meta, list: list, section: s),
        const SizedBox(height: 20),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            key: const ValueKey('tcg-copy'),
            onPressed: () => copyTcgList(context, meta, list),
            icon: const Icon(Icons.content_copy_rounded),
            label: Text(l10n.tcgCopyList),
          ),
        ),
        const SizedBox(height: 8),
        Text(l10n.tcgCopyHint, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
      ],
    );
  }
}

/// Copia la lista en el formato de texto de TCG Live y avisa.
Future<void> copyTcgList(BuildContext context, TcgMeta meta, TcgList list) async {
  final messenger = ScaffoldMessenger.of(context);
  final text = context.l10n.tcgListCopied;
  await Clipboard.setData(ClipboardData(text: tcgLiveText(list, meta)));
  messenger.showSnackBar(SnackBar(content: Text(text)));
}

class _SectionGrid extends StatelessWidget {
  const _SectionGrid({required this.meta, required this.list, required this.section});
  final TcgMeta meta;
  final TcgList list;
  final TcgSection section;

  @override
  Widget build(BuildContext context) {
    final entries = list.section(section);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 8),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: section.label(context), style: context.text.titleSmall!.copyWith(color: context.colors.primary)),
                TextSpan(text: '  ${list.totalOf(section)}', style: context.text.titleSmall!.copyWith(color: context.tokens.muted)),
              ],
            ),
            key: ValueKey('tcg-section-${section.name}'),
          ),
        ),
        LayoutBuilder(
          builder: (context, c) {
            const gap = 8.0;
            final cols = (c.maxWidth / 76).floor().clamp(3, 8);
            final w = (c.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final e in entries)
                  SizedBox(
                    width: w,
                    child: _CardCell(card: meta.cards[e.key]!, copies: e.count, onTap: () => showTcgCardViewer(context, meta.cards[e.key]!, copies: e.count)),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _CardCell extends StatelessWidget {
  const _CardCell({required this.card, required this.copies, required this.onTap});
  final TcgCard card;
  final int copies;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = card.text(spanish: context.isSpanish).name;
    return Semantics(
      button: true,
      label: l10n.tcgCardLabel(name, l10n.tcgCardCopies(copies)),
      excludeSemantics: true,
      child: Tooltip(
        message: name,
        child: InkWell(
          key: ValueKey('tcg-card-${card.key}'),
          borderRadius: BorderRadius.circular(6),
          onTap: onTap,
          child: Stack(
            children: [
              TcgCardImage(card: card, quality: TcgImageQuality.low),
              Positioned(
                right: 3,
                bottom: 3,
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.3,
                  child: Container(
                    key: ValueKey('tcg-copies-${card.key}'),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: context.tokens.sunken,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: context.colors.primary, width: 1.5),
                    ),
                    child: Text('$copies', style: context.text.labelMedium!.copyWith(fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
