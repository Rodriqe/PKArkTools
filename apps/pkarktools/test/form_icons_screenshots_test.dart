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
import 'package:pkarktools/ui/common/species_avatar.dart';
import 'package:pkcore/pkcore.dart';

/// Cuadrícula offscreen con los iconos reales de las formas que fallaban
/// (nombres de Limitless/Showdown): `.scratch/check/form-icons.png`.
///
///   flutter test test/form_icons_screenshots_test.dart --dart-define=SHOTS_FORMS=true
const _enabled = bool.fromEnvironment('SHOTS_FORMS');
const _out = '../../.scratch/check/form-icons.png';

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
  testWidgets('form icons grid', skip: !_enabled, timeout: const Timeout(Duration(minutes: 5)), (tester) async {
    await _loadFonts();
    HttpOverrides.global = null;
    final cacheDir = Directory('../../.scratch/sprite-cache')..createSync(recursive: true);
    SpriteCache.instance = SpriteCache(directory: () async => cacheDir);
    await tester.runAsync(() => SpriteCache.instance.downloadAll());

    const names = [
      'Hisuian Typhlosion', 'Alolan Ninetales', 'Eternal Flower Floette', 'Hisuian Arcanine', 'Hisuian Zoroark',
      'Hisuian Samurott', 'Hisuian Decidueye', 'Hisuian Goodra', 'Hisuian Avalugg', 'Alolan Raichu', 'Alolan Persian',
      'Galarian Slowbro', 'Galarian Slowking', 'Galarian Stunfisk', 'Tauros-Paldea-Aqua', 'Tauros-Paldea-Blaze',
      'Tauros-Paldea-Combat', 'Tatsugiri Droopy Form', 'Tatsugiri Stretchy Form', 'Vivillon', 'Raichu', 'Raichu-Mega-X', 'Raichu-Mega-Y', 'Absol-Mega-Z', 'Garchomp-Mega-Z', 'Lucario-Mega-Z', 'Greninja-Mega', 'Clefable-Mega', 'Victreebel-Mega', 'Starmie-Mega', 'Dragonite-Mega', 'Meganium-Mega', 'Feraligatr-Mega', 'Skarmory-Mega', 'Froslass-Mega', 'Heatran-Mega', 'Emboar-Mega', 'Excadrill-Mega', 'Scolipede-Mega', 'Scrafty-Mega', 'Eelektross-Mega', 'Chandelure-Mega', 'Chesnaught-Mega', 'Delphox-Mega', 'Pyroar-Mega', 'Malamar-Mega', 'Barbaracle-Mega', 'Dragalge-Mega', 'Hawlucha-Mega', 'Drampa-Mega', 'Falinks-Mega', 'Chimecho-Mega', 'Staraptor-Mega', 'Golurk-Mega', 'Meowstic-M-Mega', 'Meowstic-F-Mega', 'Crabominable-Mega', 'Golisopod-Mega', 'Scovillain-Mega', 'Baxcalibur-Mega', 'Tatsugiri-Mega', 'Tatsugiri-Droopy-Mega', 'Tatsugiri-Stretchy-Mega', 'Glimmora-Mega',
      'Floette-Mega', 'Indeedee ♀', 'Basculegion ♀', 'Rotom-Wash', 'Maushold-Four',
    ];
    final cells = <Widget>[];
    for (final n in names) {
      final set = Showdown.parse('$n\n- Protect').first;
      final k = ChampionsBuild.fromShowdown(set)?.build.battleSpecies?.iconKey;
      cells.add(
        SizedBox(
          width: 96,
          child: Column(
            children: [
              k == null
                  ? const SizedBox(height: 56, child: Center(child: Text('???')))
                  : SpeciesAvatar(species: k.$1, form: k.$2, game: GameVersion.scarletViolet, size: 56),
              const SizedBox(height: 4),
              Text(n, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: Colors.black87)),
            ],
          ),
        ),
      );
    }
    tester.view.physicalSize = const Size(720, 1000);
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
            body: Padding(padding: const EdgeInsets.all(12), child: Wrap(spacing: 4, runSpacing: 10, children: cells)),
          ),
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pump();
    }
    final ro = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final png = await tester.runAsync(() async => (await ro.toImage(pixelRatio: 2)).toByteData(format: ui.ImageByteFormat.png));
    File(_out)
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}
