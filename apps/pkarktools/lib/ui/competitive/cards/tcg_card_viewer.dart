import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';

import '../../../data/tcg/tcg_image_cache.dart';
import '../../../data/tcg/tcg_meta.dart';
import '../../../theme/app_theme.dart';
import '../../common/format.dart';
import 'tcg_images.dart';
import 'tcg_symbols.dart';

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
    final stage = switch (card.stage) {
      TcgStage.basic => l10n.tcgStageBasic,
      TcgStage.stage1 => l10n.tcgStage1,
      TcgStage.stage2 => l10n.tcgStage2,
      null => '',
    };
    final energy = switch (card.energy) {
      TcgEnergyKind.basic => l10n.tcgEnergyBasic,
      TcgEnergyKind.special => l10n.tcgEnergySpecial,
      null => '',
    };
    final sub = [
      if (stage.isNotEmpty) stage,
      if (text.trainerType.isNotEmpty) text.trainerType,
      if (energy.isNotEmpty) energy,
      if (text.evolveFrom.isNotEmpty && card.stage != TcgStage.basic) l10n.tcgEvolvesFrom(text.evolveFrom),
    ].join(' · ');
    final printed = [if (text.set.isNotEmpty) l10n.tcgSetNumber(text.set, card.number)].join(' · ');
    Widget labeled(String label, Widget value, {String? semantics}) => Padding(
      padding: const EdgeInsets.only(right: 16, top: 6),
      child: Semantics(
        container: true,
        label: semantics == null ? null : '$label: $semantics',
        excludeSemantics: semantics != null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [Text(label, style: context.text.labelSmall!.copyWith(color: context.tokens.muted)), value],
        ),
      ),
    );
    // Debilidad/resistencia: símbolo del tipo y valor («×2», «-30»).
    Widget typeValues(List<TcgTypeValue> list) => Wrap(
      spacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final w in list)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (TcgType.fromCode(w.type) case final t?) TcgSymbol(t, size: MediaQuery.textScalerOf(context).scale(22)),
              const SizedBox(width: 4),
              Text(w.value, style: context.text.bodyMedium),
            ],
          ),
      ],
    );
    String typeValuesLabel(List<TcgTypeValue> list) => [
      for (final w in list) '${TcgType.fromCode(w.type)?.label(l10n) ?? ''} ${w.value}'.trim(),
    ].join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 40),
          child: Text(text.name, key: const ValueKey('tcg-viewer-name'), style: context.text.titleLarge),
        ),
        if (text.hp != null || text.types.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Wrap(
              key: const ValueKey('tcg-viewer-hp'),
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                if (text.hp != null) Text(l10n.tcgHp(text.hp!), style: context.text.titleSmall!.copyWith(color: context.colors.primary)),
                if (text.types.isNotEmpty) TcgSymbolRow(text.types, size: 22),
              ],
            ),
          ),
        if (sub.isNotEmpty) Text(sub, style: muted),
        if (copies != null) Text(l10n.tcgCardCopies(copies!), key: const ValueKey('tcg-viewer-copies'), style: muted),
        for (final a in text.abilities) ...[
          const SizedBox(height: 12),
          Text('${a.type.isEmpty ? '' : '${a.type}: '}${a.name}', style: context.text.titleSmall),
          if (a.effect.isNotEmpty) TcgRichText(a.effect, style: context.text.bodyMedium),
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
                  if (a.cost.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2, bottom: 2),
                      child: TcgSymbolRow(a.cost, key: const ValueKey('tcg-attack-cost'), size: 22, label: l10n.tcgAttackCost(_typeNames(l10n, a.cost))),
                    ),
                  if (a.effect.isNotEmpty) TcgRichText(a.effect, style: context.text.bodyMedium),
                ],
              ),
            ),
        ],
        if (text.effect.isNotEmpty) ...[const SizedBox(height: 12), TcgRichText(text.effect, key: const ValueKey('tcg-viewer-effect'), style: context.text.bodyMedium)],
        if (text.weakness.isNotEmpty || text.resistance.isNotEmpty || text.retreat != null) ...[
          const SizedBox(height: 8),
          Wrap(
            children: [
              if (text.weakness.isNotEmpty) labeled(l10n.tcgWeakness, typeValues(text.weakness), semantics: typeValuesLabel(text.weakness)),
              if (text.resistance.isNotEmpty) labeled(l10n.tcgResistance, typeValues(text.resistance), semantics: typeValuesLabel(text.resistance)),
              if (text.retreat != null)
                labeled(
                  l10n.tcgRetreat,
                  text.retreat == 0 ? Text('0', style: context.text.bodyMedium) : TcgSymbolRow(List.filled(text.retreat!, 'C'), key: const ValueKey('tcg-retreat-cost'), size: 22),
                  semantics: text.retreat == 0 ? l10n.tcgRetreatNone : l10n.tcgRetreatCost(text.retreat!),
                ),
            ],
          ),
        ],
        if (printed.isNotEmpty) ...[const SizedBox(height: 12), Text(printed, key: const ValueKey('tcg-viewer-printed'), style: context.text.bodySmall!.copyWith(color: context.tokens.muted))],
      ],
    );
  }
}

/// «Agua, Agua, Metálico» para los lectores de pantalla.
String _typeNames(AppLocalizations l10n, List<String> codes) => [
  for (final c in codes) ?TcgType.fromCode(c)?.label(l10n),
].join(', ');
