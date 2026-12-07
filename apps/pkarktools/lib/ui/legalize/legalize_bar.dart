import 'package:flutter/material.dart';
import 'package:pkcore/pkcore.dart';

import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../editor/pickers.dart' show GameTextX;

/// «Legalizar» bajo el resumen de legalidad del editor: solo se pinta cuando hay problemas.
/// «Ver detalles» enseña, uno a uno, qué falla y por qué.
class LegalizeBar extends StatelessWidget {
  const LegalizeBar({
    super.key,
    required this.issues,
    required this.onLegalize,
  });
  final List<LegalityIssue> issues;
  final VoidCallback onLegalize;

  void _details(BuildContext context) {
    final lang = context.dataLang;
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Text(ctx.l10n.lzDetailsTitle, style: ctx.text.titleLarge),
            const SizedBox(height: 12),
            for (final i in issues.where(
              (i) => i.severity == LegalitySeverity.warning,
            )) ...[
              Text(i.message(lang), style: ctx.text.titleSmall),
              const SizedBox(height: 4),
              Text(
                i.detail(lang),
                style: ctx.text.bodySmall!.copyWith(
                  color: ctx.tokens.muted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            key: const ValueKey('legalize-button'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            onPressed: onLegalize,
            icon: const Icon(Icons.verified_user_rounded, size: 20),
            label: Text(l10n.lzButton),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            key: const ValueKey('legalize-details'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
            ),
            onPressed: () => _details(context),
            child: Text(l10n.lzDetails),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.lzButtonHint,
            style: context.text.bodySmall!.copyWith(
              color: context.tokens.muted,
            ),
          ),
        ],
      ),
    );
  }
}
