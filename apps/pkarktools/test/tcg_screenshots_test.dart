import 'dart:async';
import 'dart:io' hide Platform;
import 'dart:io' as io show Platform;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/app.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/arca_session.dart';
import 'package:pkarktools/data/db/arca_database.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/folder_fs.dart';
import 'package:pkarktools/data/sprites/sprite_cache.dart';
import 'package:pkarktools/data/tcg/tcg_image_cache.dart';
import 'package:pkarktools/data/tcg/tcg_meta.dart';
import 'package:pkarktools/data/tcg/tcg_sprites.dart';
import 'package:pkarktools/data/update/app_update.dart' show MemoryUpdateStore;
import 'package:pkarktools/data/update/tcg_meta_update.dart';
import 'package:pkarktools/ui/competitive/cards/tcg_card_viewer.dart';

import 'arca_folder_test.dart' show memoryDb;
import 'arca_screen_test.dart' show settle;
import 'phone_layout_test.dart' show loadAppFonts;

/// Capturas offscreen de Combate → TCG con los datos reales de la app
/// (assets/tcg/meta.json), las imágenes reales de TCGdex y los sprites reales:
/// `.scratch/out/shots/`. Necesita red (descarga a `.scratch/`).
///
///   flutter test test/tcg_screenshots_test.dart --dart-define=SHOTS_TCG=true
const _enabled = bool.fromEnvironment('SHOTS_TCG');
const _out = '../../.scratch/out/shots';

Future<void> _loadIcons() async {
  final root = io.Platform.environment['FLUTTER_ROOT'];
  final f = root == null ? null : File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (f != null && f.existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
  }
}

void main() {
  late ArcaDatabase db;
  late Directory tmp;
  late ArcaRepository repo;

  setUpAll(() async {
    await loadAppFonts();
    await _loadIcons();
  });

  setUp(() async {
    db = memoryDb();
    tmp = await Directory.systemTemp.createTemp('tcg_shots');
    repo = ArcaRepository(db, ArcaFolder(IoFolderFs(tmp)));
  });

  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  Future<void> shoot(
    WidgetTester tester, {
    required String name,
    required String lang,
    required Size size,
    required Future<void> Function() script,
    bool dark = true,
    double textScale = 1.0,
    String initial = '/competitivo',
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.localesTestValue = [Locale(lang)];
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    tester.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final key = GlobalKey();
    final store = MemoryUpdateStore()..values[TcgMetaUpdater.keyCheckedAt] = DateTime.now().toUtc().toIso8601String();
    final raw = File('assets/tcg/meta.json').readAsStringSync();
    await repo.setSetting('themeMode', dark ? 'dark' : 'light');
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          overrides: [
            arcaRepositoryProvider.overrideWithValue(repo),
            tcgMetaUpdaterProvider.overrideWithValue(TcgMetaUpdater(store: store, builtin: () async => raw, fetch: (_) async => throw const SocketException('x'))),
          ],
          child: PKArkToolsApp(initialLocation: initial),
        ),
      ),
    );
    await settle(tester);
    await script();
    // Espera a que carguen sprites e imágenes reales (hasta 90 s).
    for (var i = 0; i < 600; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byKey(const ValueKey('tcg-image-loading')).evaluate().isEmpty && i > 8) break;
    }
    // La carta grande baja la versión de alta calidad: margen extra para que se decodifique.
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 3)));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('tcg-image-offline')), findsNothing, reason: 'imágenes sin descargar');
    expect(find.byKey(const ValueKey('tcg-image-missing')), findsNothing);
    final ro = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final png = await tester.runAsync(() async => (await ro.toImage(pixelRatio: 2)).toByteData(format: ui.ImageByteFormat.png));
    File('$_out/$name-$lang.png')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump(const Duration(seconds: 60));
  }

  for (final lang in ['es', 'en']) {
    testWidgets('capturas Combate → TCG ($lang)', skip: !_enabled, timeout: const Timeout(Duration(minutes: 15)), (tester) async {
      HttpOverrides.global = null;
      final cards = Directory('../../.scratch/tcg-image-cache')..createSync(recursive: true);
      TcgImageCache.instance = TcgImageCache(directory: () async => cards);
      final sprites = Directory('../../.scratch/sprite-cache-tcg')..createSync(recursive: true);
      SpriteCache.instance = SpriteCache(directory: () async => sprites);
      final meta = TcgMeta.parse(File('assets/tcg/meta.json').readAsStringSync());
      await tester.runAsync(() async {
        for (final d in meta.decks.take(12)) {
          for (final i in d.icons) {
            final r = TcgSprites.ref(i);
            if (r != null) await SpriteCache.instance.load(r);
          }
        }
        for (final t in meta.tournaments) {
          for (final i in t.winnerIcons) {
            final r = TcgSprites.ref(i);
            if (r != null) await SpriteCache.instance.load(r);
          }
        }
      });

      Future<void> toCards() async {
        await tester.tap(find.byKey(const ValueKey('combat-mode-cards')));
        await settle(tester);
      }

      await shoot(tester, name: 'tcg-1-top', lang: lang, size: const Size(360, 800), script: toCards);
      await shoot(tester, name: 'tcg-2-winners', lang: lang, size: const Size(360, 800), script: () async {
        await toCards();
        await tester.tap(find.byKey(const ValueKey('tcg-tab-winners')));
        await settle(tester);
      });
      final first = meta.decks.first;
      final list = meta.listOf(first)!;
      await shoot(tester, name: 'tcg-3-detail', lang: lang, size: const Size(360, 1300), script: () async {
        await toCards();
        await tester.tap(find.byKey(ValueKey('tcg-deck-${first.id}')));
        await settle(tester);
      });
      await shoot(tester, name: 'tcg-3b-detail-phone', lang: lang, size: const Size(360, 800), script: () async {
        await toCards();
        await tester.tap(find.byKey(ValueKey('tcg-deck-${first.id}')));
        await settle(tester);
      });
      final attacker = list.section(TcgSection.pokemon).firstWhere((e) => meta.cards[e.key]!.en.attacks.isNotEmpty);
      await shoot(tester, name: 'tcg-4-card', lang: lang, size: const Size(360, 800), script: () async {
        await toCards();
        await tester.tap(find.byKey(ValueKey('tcg-deck-${first.id}')));
        await settle(tester);
        await tester.tap(find.byKey(ValueKey('tcg-card-${attacker.key}')));
        await settle(tester);
      });
      // Cartas con datos corregidos y símbolos: Talonflame ex (Fase 2), Kyurem, una Energía Especial y una Básica.
      Future<void> bigCard(String key) async {
        await toCards();
        final ctx = tester.element(find.byType(Scaffold).first);
        unawaited(showTcgCardViewer(ctx, meta.cards[key]!, copies: 1));
        await settle(tester);
      }

      // Cartas concretas: el JSON cambia cada día, así que solo se hacen las que siguen en el Top.
      for (final (name, key) in [('tcg-7-talonflame', 'DLR 88'), ('tcg-8-kyurem', 'SFA 47'), ('tcg-9-energia-especial', 'POR 86'), ('tcg-10-energia-basica', 'MEE 13')]) {
        if (!meta.cards.containsKey(key)) {
          // ignore: avoid_print
          print('Sin captura $name: $key ya no está en el JSON');
          continue;
        }
        await shoot(tester, name: name, lang: lang, size: const Size(360, 800), script: () => bigCard(key));
      }
      final bigKey = ['SFA 47', 'DLR 88'].firstWhere(meta.cards.containsKey, orElse: () => list.cards.first.key);
      await shoot(tester, name: 'tcg-11-kyurem-texto2x', lang: lang, size: const Size(360, 2400), textScale: 2.0, script: () => bigCard(bigKey));
      await shoot(tester, name: 'tcg-12-talonflame-desktop-light', lang: lang, size: const Size(1100, 860), dark: false, script: () => bigCard(bigKey));
      // Selector «Champions / TCG» a 360 dp con texto ×2, oscuro y claro, en las dos secciones.
      for (final dark in [true, false]) {
        final theme = dark ? 'oscuro' : 'claro';
        await shoot(tester, name: 'tcg-13-selector-champions-x2-$theme', lang: lang, size: const Size(360, 1500), dark: dark, textScale: 2.0, script: () async {});
        await shoot(tester, name: 'tcg-14-selector-tcg-x2-$theme', lang: lang, size: const Size(360, 1500), dark: dark, textScale: 2.0, script: toCards);
      }
      // Escritorio, tema claro.
      await shoot(tester, name: 'tcg-5-top-desktop-light', lang: lang, size: const Size(1100, 860), dark: false, script: toCards);
      await shoot(tester, name: 'tcg-6-detail-desktop-light', lang: lang, size: const Size(1100, 1200), dark: false, script: () async {
        await toCards();
        await tester.tap(find.byKey(ValueKey('tcg-deck-${first.id}')));
        await settle(tester);
      });
    });
  }
}
