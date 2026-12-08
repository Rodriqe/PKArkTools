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

/// Vídeos de las animaciones de la 2.8, renderizados fuera de pantalla (sin ventanas, simuladores ni adb): se avanza la app
/// en pasos de 1000/60 ms y cada fotograma se guarda como PNG a 720×1600 en `<SHOTS_VIDEO_OUT>/<clip>/0001.png`…; después
/// `tool/encode_videos.sh` los codifica con ffmpeg (H.264 a 60 fps y un GIF de respaldo).
///
///   flutter test test/video_capture_test.dart --dart-define=SHOTS_VIDEO=true --dart-define=SHOTS_LANG=es \
///       [--dart-define=SHOTS_VIDEO_ONLY=cajas] [--dart-define=SHOTS_VIDEO_OUT=../../.scratch/video]
///
/// Cada clip se ejecuta primero una vez en seco (para que los iconos reales ya estén en memoria, como en la app tras un rato de
/// uso) y después grabando. Sin la define se omite (el CI no genera vídeos).
const _enabled = bool.fromEnvironment('SHOTS_VIDEO');
const _only = String.fromEnvironment('SHOTS_VIDEO_ONLY');
const _out = String.fromEnvironment('SHOTS_VIDEO_OUT', defaultValue: '../../.scratch/video');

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
  testWidgets('vídeos de las animaciones', skip: !_enabled, timeout: const Timeout(Duration(minutes: 40)), (tester) async {
    await _loadFonts();
    HttpOverrides.global = null;
    final cacheDir = Directory('../../.scratch/sprite-cache')..createSync(recursive: true);
    SpriteCache.instance = SpriteCache(directory: () async => cacheDir);
    await tester.runAsync(() => SpriteCache.instance.downloadAll());
    addTearDown(tester.view.reset);
    addTearDown(() => LaunchAnimation.enabled = false);

    final repo = ArcaRepository(memoryDb(), ArcaFolder(MemoryFolderFs()));
    final ed = SaveEditor.open(SyntheticSaves.gen4(layout: Gen4Layout.pt, trainer: const SynthTrainer(name: 'DAWN', tid: 4242, sid: 31337)));
    final legal = LivingDex.generate(ed, LivingDex.plan(ed), language: 2, random: Random(4), today: DateTime(2026, 12, 7)).pokemon;
    for (var i = 0; i < 6; i++) {
      ed.set(SlotRef.party(i), legal[[24, 5, 133, 148, 442, 94][i]]);
    }
    for (var i = 0; i < 120; i++) {
      ed.set(SlotRef.box(i ~/ 30, i % 30), legal[100 + i]);
    }
    final pt = (await tester.runAsync(() => repo.importBytes(ed.build(), fileName: 'Platinum.sav', origin: ImportOrigin.demo)))! as ImportAdded;
    final hg = SaveEditor.open(SyntheticSaves.gen4(layout: Gen4Layout.hgss, trainer: const SynthTrainer(name: 'ETHAN', tid: 4242, sid: 31337)));
    await tester.runAsync(() => repo.importBytes(hg.build(), fileName: 'HeartGold.sav', origin: ImportOrigin.demo));
    final ep = SaveEditor.open(SyntheticSaves.gen3(trainer: const SynthTrainer(name: 'MAY', tid: 4242, sid: 31337)));
    await tester.runAsync(() => repo.importBytes(ep.build(), fileName: 'Emerald.sav', origin: ImportOrigin.demo));

    final boundary = GlobalKey();
    tester.view.physicalSize = const Size(720, 1600);
    tester.view.devicePixelRatio = 2;
    tester.view.padding = const FakeViewPadding(top: 47 * 2, bottom: 20 * 2);
    tester.view.viewPadding = tester.view.padding;
    tester.platformDispatcher.localesTestValue = [shotsLocale];
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;

    // El logo ya decodificado (en la app real lo está desde el splash nativo).
    await tester.pumpWidget(const MaterialApp(home: Placeholder()));
    await tester.runAsync(() => precacheImage(const AssetImage('assets/branding/logo_mark.png'), tester.element(find.byType(Placeholder))));
    await tester.pumpWidget(const SizedBox());

    // ---- grabadora
    var recording = false;
    var n = 0;
    late Directory dir;
    File frameFile(int i) => File('${dir.path}/${i.toString().padLeft(4, '0')}.png');

    Future<Uint8List> grab() async {
      final ro = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final bytes = await tester.runAsync(() async {
        final img = await ro.toImage(pixelRatio: 2);
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        img.dispose();
        return data!.buffer.asUint8List();
      });
      return bytes!;
    }

    /// Avanza la app [ms] milisegundos de reloj de la app; grabando, a 60 fotogramas por segundo exactos (un PNG por fotograma).
    Future<void> step(int ms) async {
      if (!recording) {
        for (var t = 0; t < ms; t += 100) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 12)));
          await tester.pump(Duration(milliseconds: min(100, ms - t)));
        }
        return;
      }
      final frames = (ms * 60 / 1000).round();
      for (var i = 0; i < frames; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
        await tester.pump(const Duration(microseconds: 16667));
        frameFile(++n).writeAsBytesSync(await grab());
      }
    }

    /// El estado actual quieto durante [ms] (una sola captura repetida).
    Future<void> still(int ms) async {
      if (!recording) return;
      final bytes = await grab();
      for (var i = 0; i < (ms * 60 / 1000).round(); i++) {
        frameFile(++n).writeAsBytesSync(bytes);
      }
    }

    Future<void> pumpApp(String at) async {
      await tester.pumpWidget(RepaintBoundary(
        key: boundary,
        child: ProviderScope(key: UniqueKey(), overrides: [arcaRepositoryProvider.overrideWithValue(repo)], child: PKArkToolsApp(initialLocation: at)),
      ));
      await tester.pump();
    }

    Future<void> tapNav(String label) async {
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
    }

    Future<void> openBoxes() async {
      await pumpApp('/arca/save/${pt.slotId}');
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
      await settle(tester);
    }

    final clips = <String, Future<void> Function()>{
      // El logo, el brillo, el nombre, el vuelo al Arca y las partidas entrando.
      'inicio': () async {
        LaunchAnimation.enabled = true;
        LaunchAnimation.resetForTests();
        await pumpApp('/arca');
        await still(400);
        await step(2400);
        await still(400);
        LaunchAnimation.enabled = false;
      },
      // Arca → Dex → Combate → Arca con la barra inferior (fundido entre secciones).
      'secciones': () async {
        LaunchAnimation.enabled = false;
        await pumpApp('/arca');
        await settle(tester);
        await still(400);
        for (final s in ['Dex', 'Combate', 'Arca']) {
          await tapNav(s);
          await step(900);
        }
        await still(400);
      },
      // Caja 1 → 2 → 3 y de vuelta.
      'cajas': () async {
        LaunchAnimation.enabled = false;
        await openBoxes();
        await still(400);
        for (final tip in ['Caja siguiente', 'Caja siguiente', 'Caja anterior', 'Caja anterior']) {
          await tester.tap(find.byTooltip(tip).first);
          await step(800);
        }
        await still(400);
      },
      // El icono de un Pokémon vuela al editor y vuelve.
      'editor': () async {
        LaunchAnimation.enabled = false;
        await openBoxes();
        final mon = find.byWidgetPredicate((w) => w is Hero && w.tag == 'mon-0-0');
        await tester.ensureVisible(mon.first);
        await tester.pump();
        await settle(tester);
        await still(400);
        await tester.tap(mon.first);
        await step(1400);
        await tester.binding.handlePopRoute();
        await step(1200);
        await still(400);
      },
      // Entrada escalonada de la lista del Arca y de la Dex (primera visita a cada sección).
      'listas': () async {
        LaunchAnimation.enabled = false;
        await pumpApp('/competitivo');
        await settle(tester);
        await still(400);
        for (final s in ['Arca', 'Dex']) {
          await tapNav(s);
          await step(1500);
        }
        await still(400);
      },
      // Extra: en un teléfono de 800 dp la cuadrícula de la Dex queda bajo el pliegue; con la pantalla más alta se ve entrar.
      'listas-dex-alta': () async {
        LaunchAnimation.enabled = false;
        tester.view.physicalSize = const Size(720, 2400);
        addTearDown(() => tester.view.physicalSize = const Size(720, 1600));
        await pumpApp('/competitivo');
        await settle(tester);
        await still(400);
        await tapNav('Dex');
        await step(1800);
        await still(400);
        tester.view.physicalSize = const Size(720, 1600);
      },
    };

    for (final entry in clips.entries) {
      if (_only.isNotEmpty && _only != entry.key) continue;
      // Pasada en seco: los iconos reales pasan a memoria (como en la app tras un rato de uso).
      recording = false;
      await entry.value();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      // Pasada grabando.
      dir = Directory('$_out/${entry.key}');
      if (dir.existsSync()) dir.deleteSync(recursive: true);
      dir.createSync(recursive: true);
      n = 0;
      recording = true;
      await entry.value();
      recording = false;
      // ignore: avoid_print
      print('CLIP ${entry.key}: $n fotogramas (${(n / 60).toStringAsFixed(2)} s)');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }

    tester.platformDispatcher.clearLocalesTestValue();
    tester.platformDispatcher.clearPlatformBrightnessTestValue();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
