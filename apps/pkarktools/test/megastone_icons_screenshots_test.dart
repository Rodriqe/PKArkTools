import 'dart:io' hide Platform;
import 'dart:io' as io show Platform;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/data/sprites/sprite_cache.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/common/game_icons.dart';
import 'package:pkarktools/ui/editor/pickers.dart';
import 'package:pkcore/pkcore.dart';

/// Selector de objetos de Champions filtrado a unas Megapiedras fijas (con
/// Greninjite), offscreen y con los iconos reales: `.scratch/check/megastones.png`.
///
///   flutter test test/megastone_icons_screenshots_test.dart --dart-define=SHOTS_STONES=true
const _enabled = bool.fromEnvironment('SHOTS_STONES');
const _out = '../../.scratch/check/megastones.png';

Future<void> _loadFonts() async {
  final root = io.Platform.environment['FLUTTER_ROOT'];
  for (final (family, file) in [
    ('Manrope', 'assets/fonts/Manrope.ttf'),
    ('Bricolage', 'assets/fonts/BricolageGrotesque.ttf'),
    ('NotoSansSymbols', 'assets/fonts/NotoSansSymbols-Subset.ttf'),
    ('NotoSansSymbols2', 'assets/fonts/NotoSansSymbols2-Subset.ttf'),
    if (root != null) ('MaterialIcons', '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'),
  ]) {
    final f = File(file);
    if (f.existsSync()) await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
  }
}

void main() {
  testWidgets('selector de objetos con Megapiedras', skip: !_enabled, timeout: const Timeout(Duration(minutes: 5)), (
    tester,
  ) async {
    await _loadFonts();
    HttpOverrides.global = null;
    final cacheDir = Directory('../../.scratch/sprite-cache')..createSync(recursive: true);
    SpriteCache.instance = SpriteCache(directory: () async => cacheDir);
    await tester.runAsync(() => SpriteCache.instance.downloadAll());

    const names = ['Greninjite', 'Clefablite', 'Raichunite X', 'Absolite Z', 'Venusaurite', 'Mirror Herb'];
    final items = [for (final n in names) ChampionsDex.itemByName(n)!];
    tester.view.physicalSize = const Size(400, 520);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: SearchPicker(
                label: 'Item',
                value: 0,
                allowNone: true,
                onSelected: (_) {},
                options: [
                  for (final (i, it) in items.indexed)
                    PickOption(
                      i + 1,
                      it.name,
                      subtitle: it.shortDesc,
                      leading: ItemIcon(item: Showdown.itemId(it.name, 9)!, size: 28),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
      await tester.pump();
    }
    final ro = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final png = await tester.runAsync(() async => (await ro.toImage(pixelRatio: 2)).toByteData(format: ui.ImageByteFormat.png));
    File(_out)
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}
