import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/data/folder/native_tree.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/common/network_share_notice.dart';

void main() {
  test('detects iOS SMB shares by path', () {
    expect(isIosNetworkShare('/private/var/mobile/Library/LiveFiles/com.apple.filesystems.smbclientd/X/PKArkTools'), isTrue);
    expect(isIosNetworkShare('/private/var/mobile/Library/Mobile Documents/com~apple~CloudDocs/Ark'), isFalse);
  });

  for (final (code, width, fragment) in [
    ('en', 320.0, 'iOS does not let apps read folders on network servers (SMB)'),
    ('es', 1280.0, 'iOS no permite a las apps leer carpetas de servidores de red (SMB)'),
    ('en', 1280.0, 'Move the folder to iCloud Drive or On My iPad'),
    ('es', 320.0, 'Mueve la carpeta a iCloud Drive'),
  ]) {
    testWidgets('notice $code at $width', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        locale: Locale(code),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: Padding(padding: EdgeInsets.all(16), child: NetworkShareNotice())),
      ));
      expect(find.textContaining(fragment), findsOneWidget);
    });
  }
}
