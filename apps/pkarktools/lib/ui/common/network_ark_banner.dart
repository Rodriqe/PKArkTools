import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../onboarding/folder_flows.dart';
import 'format.dart';

/// Aviso para un Arca que está en una carpeta de red (NAS) de una versión
/// anterior: la app la abre en solo lectura (no escribe nada) y pide elegir
/// otra carpeta, copiando sin borrar nada del NAS.
class NetworkArkBanner extends ConsumerWidget {
  const NetworkArkBanner({super.key, this.padding = const EdgeInsets.only(top: 10)});

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(arcaSetupProvider);
    final repo = ref.watch(arcaRepositoryProvider);
    if (!repo.hasFolder || !repo.folder.networkReadOnly) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Padding(
      padding: padding,
      child: Container(
        key: const ValueKey('network-ark-banner'),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.colors.error.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.colors.error.withValues(alpha: 0.35)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.lan_rounded, size: 20, color: context.colors.error),
            const SizedBox(width: 10),
            Expanded(child: Text(l10n.networkArkReadOnly, style: context.text.bodyMedium)),
          ]),
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton.tonalIcon(
              key: const ValueKey('network-ark-copy'),
              onPressed: () => changeArcaFolder(context, ref),
              icon: const Icon(Icons.drive_file_move_rounded),
              label: Text(l10n.networkArkCopy),
            ),
          ),
        ]),
      ),
    );
  }
}
