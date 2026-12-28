import 'package:flutter/material.dart';

import '../../../data/tcg/tcg_image_cache.dart';
import '../../../data/tcg/tcg_meta.dart';
import '../../../theme/app_theme.dart';
import '../../common/format.dart';
import 'tcg_images.dart';

/// Abre una carta en grande con sus datos (ataques, texto…), en el idioma de
/// la app (inglés si TCGdex no la tiene en español).
Future<void> showTcgCardViewer(BuildContext context, TcgCard card, {int? copies}) => showDialog<void>(
  context: context,
  builder: (_) => TcgCardViewer(card: card, copies: copies),
);

class TcgCardViewer extends StatelessWidget {
  const TcgCardViewer({super.key, required this.card, this.copies});

  final TcgCard card;
  final int? copies;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 640;
    final t = card.text(spanish: context.isSpanish);
    final imageWidth = wide ? 300.0 : (size.width - 80).clamp(180.0, 320.0);
    final image = SizedBox(
      width: imageWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TcgCardImage(key: const ValueKey('tcg-viewer-image'), card: card, quality: TcgImageQuality.high, showLabels: true),
          if (card.imageFrom != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l10n.tcgImageOtherPrint,
                key: const ValueKey('tcg-viewer-otherprint'),
                textAlign: TextAlign.center,
                style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
              ),
            ),
        ],
      ),
    );
    final details = _Details(card: card, text: t, copies: copies);
    return Dialog(
      key: const ValueKey('tcg-viewer'),
      insetPadding: EdgeInsets.symmetric(horizontal: wide ? 40 : 16, vertical: 24),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 760, maxHeight: size.height - 48),
        child: Stack(
          children: [
            SingleChildScrollView(
              // En vertical, la carta empieza bajo el botón de cerrar para no taparla.
              padding: EdgeInsets.fromLTRB(20, wide ? 20 : 56, 20, 20),
              child: wide
                  ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [image, const SizedBox(width: 20), Expanded(child: details)])
                  : Column(crossAxisAlignment: CrossAxisAlignment.center, children: [image, const SizedBox(height: 16), Align(alignment: Alignment.centerLeft, child: details)]),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                key: const ValueKey('tcg-viewer-close'),
                tooltip: l10n.tcgCardClose,
                icon: const Icon(Icons.close_rounded),
                style: IconButton.styleFrom(backgroundColor: context.tokens.sunken.withValues(alpha: 0.85)),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.card, required this.text, required this.copies});

  final TcgCard card;
  final TcgCardText text;
  final int? copies;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.text.bodyMedium!.copyWith(color: context.tokens.muted);
    final sub = [
      if (text.stage.isNotEmpty) text.stage,
      if (text.trainerType.isNotEmpty) text.trainerType,
      if (text.energyType.isNotEmpty && card.category == TcgSection.energy) text.energyType,
      if (text.evolveFrom.isNotEmpty) l10n.tcgEvolvesFrom(text.evolveFrom),
    ].join(' · ');
    final printed = [if (text.set.isNotEmpty) l10n.tcgSetNumber(text.set, card.number)].join(' · ');
    Widget labeled(String label, String value) => Padding(
      padding: const EdgeInsets.only(right: 16, top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [Text(label, style: context.text.labelSmall!.copyWith(color: context.tokens.muted)), Text(value, style: context.text.bodyMedium)],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 40),
          child: Text(text.name, key: const ValueKey('tcg-viewer-name'), style: context.text.titleLarge),
        ),
        if (text.hp != null || text.types.isNotEmpty)
          Text([if (text.hp != null) l10n.tcgHp(text.hp!), ...text.types].join(' · '), key: const ValueKey('tcg-viewer-hp'), style: context.text.titleSmall!.copyWith(color: context.colors.primary)),
        if (sub.isNotEmpty) Text(sub, style: muted),
        if (copies != null) Text(l10n.tcgCardCopies(copies!), key: const ValueKey('tcg-viewer-copies'), style: muted),
        for (final a in text.abilities) ...[
          const SizedBox(height: 12),
          Text('${a.type.isEmpty ? '' : '${a.type}: '}${a.name}', style: context.text.titleSmall),
          if (a.effect.isNotEmpty) Text(a.effect, style: context.text.bodyMedium),
        ],
        if (text.attacks.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(l10n.tcgAttacks, style: context.text.labelLarge!.copyWith(color: context.colors.primary)),
          for (final a in text.attacks)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Text(a.name, style: context.text.titleSmall)),
                      if (a.damage != null) Text(a.damage!, style: context.text.titleSmall),
                    ],
                  ),
                  if (a.cost.isNotEmpty) Text(a.cost.join(' · '), style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
                  if (a.effect.isNotEmpty) Text(a.effect, style: context.text.bodyMedium),
                ],
              ),
            ),
        ],
        if (text.effect.isNotEmpty) ...[const SizedBox(height: 12), Text(text.effect, key: const ValueKey('tcg-viewer-effect'), style: context.text.bodyMedium)],
        if (text.weakness.isNotEmpty || text.resistance.isNotEmpty || text.retreat != null) ...[
          const SizedBox(height: 8),
          Wrap(
            children: [
              if (text.weakness.isNotEmpty) labeled(l10n.tcgWeakness, text.weakness.map((w) => '${w.type} ${w.value}').join(', ')),
              if (text.resistance.isNotEmpty) labeled(l10n.tcgResistance, text.resistance.map((w) => '${w.type} ${w.value}').join(', ')),
              if (text.retreat != null) labeled(l10n.tcgRetreat, '${text.retreat}'),
            ],
          ),
        ],
        if (printed.isNotEmpty) ...[const SizedBox(height: 12), Text(printed, key: const ValueKey('tcg-viewer-printed'), style: context.text.bodySmall!.copyWith(color: context.tokens.muted))],
      ],
    );
  }
}
