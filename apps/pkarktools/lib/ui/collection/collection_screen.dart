import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_theme.dart';
import '../common/format.dart';
import 'collection_common.dart';

/// «Tu colección» (2.7): entrada a Banco, variantes vinculadas, Living Dex con lo que tienes y Salón de la Fama.
class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget entry(String key, IconData icon, String title, String desc, String path) => ColCard(
          onTap: () => context.go(path),
          child: Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: context.tokens.sunken, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: context.tokens.shiny),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, key: ValueKey(key), style: context.text.titleMedium),
                const SizedBox(height: 2),
                Text(desc, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
              ]),
            ),
            Icon(Icons.chevron_right_rounded, color: context.tokens.muted),
          ]),
        );
    return ColPage(
      title: l10n.colTitle,
      subtitle: l10n.colSubtitle,
      back: '/arca',
      children: [
        entry('col-bank', Icons.inventory_2_outlined, l10n.colBank, l10n.colBankDesc, '/arca/coleccion/banco'),
        entry('col-variants', Icons.link_rounded, l10n.colVariants, l10n.colVariantsDesc, '/arca/coleccion/variantes'),
        entry('col-livingdex', Icons.grid_view_rounded, l10n.colLivingDex, l10n.colLivingDexDesc, '/arca/coleccion/livingdex'),
        entry('col-hof', Icons.emoji_events_outlined, l10n.colHof, l10n.colHofDesc, '/arca/coleccion/salon'),
      ],
    );
  }
}
