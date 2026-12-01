import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'format.dart';

/// Aviso de que iOS no deja a las apps leer carpetas de servidores de red (SMB).
class NetworkShareNotice extends StatelessWidget {
  const NetworkShareNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.cloud_off_rounded, size: 20, color: context.colors.error),
      const SizedBox(width: 10),
      Expanded(child: Text(context.l10n.networkShareIos, style: context.text.bodyMedium)),
    ]);
  }
}
