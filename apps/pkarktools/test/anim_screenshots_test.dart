import 'dart:io' hide Platform;
import 'dart:io' as io show Platform;
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/app.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/memory_folder_fs.dart';
import 'package:pkarktools/data/sprites/sprite_cache.dart';
import 'package:pkarktools/providers.dart';
import 'package:pkarktools/ui/common/launch_animation.dart';
import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'arca_folder_test.dart' show memoryDb;
import 'arca_screen_test.dart' show settle;
import 'shots_i18n.dart';

/// Tiras de fotogramas de la 2.8 (animación de inicio y navegación), renderizadas fuera de pantalla con los sprites reales:
///
///   flutter test test/anim_screenshots_test.dart --dart-define=SHOTS_ANIM=true --dart-define=SHOTS_LANG=es \
///       --dart-define=SHOTS_OUT=../../.scratch/check
///
/// Sin la define se omite (el CI no reescribe capturas).
const _enabled = bool.fromEnvironment('SHOTS_ANIM');

Future<void> _loadFonts() async {
  final flutterRoot = io.Platform.environment['FLUTTER_ROOT'];
  for (final (family, file) in [
    ('Manrope', 'assets/fonts/Manrope.ttf'),
    ('Bricolage', 'assets/fonts/BricolageGrotesque.ttf'),
    ('NotoSansSymbols', 'assets/fonts/NotoSansSymbols-Subset.ttf'),
    ('NotoSansSymbols2', 'assets/fonts/NotoSansSymbols2-Subset.ttf'),
    if (flutterRoot != null) ('MaterialIcons', '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'),
  ]) {
    final f = File(file);
    if (f.existsSync()) await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
  }
}

void main() {
  testWidgets('tiras de fotogramas de la 2.8', skip: !_enabled, timeout: const Timeout(Duration(minutes: 20)), (tester) async {
    await _loadFonts();
    HttpOverrides.global = null;
    final cacheDir = Directory('../../.scratch/sprite-cache')..createSync(recursive: true);
    SpriteCache.instance = SpriteCache(directory: () async => cacheDir);
    await tester.runAsync(() => SpriteCache.instance.downloadAll());
    addTearDown(tester.view.reset);

    final repo = ArcaRepository(memoryDb(), ArcaFolder(MemoryFolderFs()));
    final ed = SaveEditor.open(SyntheticSaves.gen4(layout: Gen4Layout.pt, trainer: const SynthTrainer(name: 'DAWN', tid: 4242, sid: 31337)));
    final legal = LivingDex.generate(ed, LivingDex.plan(ed), language: 2, random: Random(4), today: DateTime(2026, 12, 7)).pokemon;
    for (var i = 0; i < 6; i++) {
      ed.set(SlotRef.party(i), legal[[24, 5, 133, 148, 442, 94][i]]);
    }
    for (var i = 0; i < 120; i++) {
      ed.set(SlotRef.box(i ~/ 30, i % 30), legal[100 + i]);
    }
    await tester.runAsync(() => repo.importBytes(ed.build(), fileName: 'Platinum.sav', origin: ImportOrigin.demo));
    final hg = SaveEditor.open(SyntheticSaves.gen4(layout: Gen4Layout.hgss, trainer: const SynthTrainer(name: 'ETHAN', tid: 4242, sid: 31337)));
    await tester.runAsync(() => repo.importBytes(hg.build(), fileName: 'HeartGold.sav', origin: ImportOrigin.demo));
    final ep = SaveEditor.open(SyntheticSaves.gen3(trainer: const SynthTrainer(name: 'MAY', tid: 4242, sid: 31337)));
    await tester.runAsync(() => repo.importBytes(ep.build(), fileName: 'Emerald.sav', origin: ImportOrigin.demo));

    final boundary = GlobalKey();
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 47, bottom: 20);
    tester.view.viewPadding = tester.view.padding;
    tester.platformDispatcher.localesTestValue = [shotsLocale];
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;

    // El logo ya decodificado (en la app real lo está desde el splash nativo / el primer fotograma).
    await tester.pumpWidget(const MaterialApp(home: Placeholder()));
    await tester.runAsync(() => precacheImage(const AssetImage('assets/branding/logo_mark.png'), tester.element(find.byType(Placeholder))));
    await tester.pumpWidget(const SizedBox());

    Future<ui.Image> grab() async {
      final ro = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      return (await tester.runAsync(() => ro.toImage(pixelRatio: 1)))!;
    }

    Future<void> pumpApp(String at) async {
      await tester.pumpWidget(RepaintBoundary(
        key: boundary,
        child: ProviderScope(key: UniqueKey(), overrides: [arcaRepositoryProvider.overrideWithValue(repo)], child: PKArkToolsApp(initialLocation: at)),
      ));
    }

    /// Une los fotogramas en una tira con la hora de cada uno.
    Future<void> strip(String name, List<(ui.Image, String)> frames) async {
      const w = 360.0, h = 800.0, gap = 10.0, label = 26.0;
      final rec = ui.PictureRecorder();
      final c = Canvas(rec);
      final total = Size(frames.length * (w + gap) - gap, h + label);
      c.drawRect(Offset.zero & total, Paint()..color = const Color(0xFF0D0F18));
      for (var i = 0; i < frames.length; i++) {
        final x = i * (w + gap);
        c.drawImage(frames[i].$1, Offset(x, label), Paint());
        final tp = TextPainter(
          text: TextSpan(text: frames[i].$2, style: const TextStyle(color: Color(0xFFF3C24F), fontSize: 15, fontFamily: 'Manrope', fontWeight: FontWeight.w700)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(c, Offset(x + 6, 3));
      }
      final img = await rec.endRecording().toImage(total.width.round(), total.height.round());
      final png = await tester.runAsync(() => img.toByteData(format: ui.ImageByteFormat.png));
      shotFile(name).writeAsBytesSync(png!.buffer.asUint8List());
    }

    // ---- animación de inicio: el logo, el brillo, el destello, el nombre, el vuelo y las partidas entrando
    LaunchAnimation.enabled = true;
    LaunchAnimation.resetForTests();
    await pumpApp('/arca');
    final frames = <(ui.Image, String)>[];
    var t = 0;
    for (final ms in [60, 260, 460, 640, 960, 1120, 1300, 1700]) {
      await tester.pump(Duration(milliseconds: ms - t));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump();
      t = ms;
      frames.add((await grab(), '${(ms / 1000).toStringAsFixed(2)} s'));
    }
    await strip('anim-inicio', frames);
    LaunchAnimation.enabled = false;
    await settle(tester);

    // ---- navegación: cambio de sección (Arca → Dex), cambio de caja con deslizamiento y vuelo del icono al editor
    await tester.pumpWidget(const SizedBox());
    await pumpApp('/arca');
    await settle(tester);
    final nav = <(ui.Image, String)>[];
    await tester.tap(find.byType(NavigationBar).evaluate().isEmpty ? find.text('Dex').last : find.descendant(of: find.byType(NavigationBar), matching: find.text('Dex')));
    var u = 0;
    for (final ms in [40, 120, 240]) {
      await tester.pump(Duration(milliseconds: ms - u));
      u = ms;
      nav.add((await grab(), 'Sección · $ms ms'));
    }
    await settle(tester);
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Arca')));
    await settle(tester);
    await tester.scrollUntilVisible(find.text('DAWN'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('DAWN').first);
    await settle(tester, until: find.text('Equipo'));
    final cajas = find.text('Cajas');
    if (cajas.evaluate().isNotEmpty) {
      await tester.ensureVisible(cajas.first);
      await tester.tap(cajas.first);
      await settle(tester);
    }
    final next = find.byTooltip('Caja siguiente');
    await tester.ensureVisible(next.first);
    await tester.pump();
    await tester.tap(next.first);
    u = 0;
    for (final ms in [50, 130, 240]) {
      await tester.pump(Duration(milliseconds: ms - u));
      u = ms;
      nav.add((await grab(), 'Caja · $ms ms'));
    }
    await settle(tester);
    final firstMon = find.byWidgetPredicate((w) => w is Hero && w.tag == 'mon-1-0');
    await tester.ensureVisible(firstMon.first);
    await tester.pump();
    await tester.tap(firstMon.first);
    u = 0;
    for (final ms in [70, 190]) {
      await tester.pump(Duration(milliseconds: ms - u));
      u = ms;
      nav.add((await grab(), 'Icono → editor · $ms ms'));
    }
    await strip('anim-navegacion', nav);

    tester.platformDispatcher.clearLocalesTestValue();
    tester.platformDispatcher.clearPlatformBrightnessTestValue();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
