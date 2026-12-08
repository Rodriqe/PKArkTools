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
import 'package:pkarktools/data/steps/step_source.dart';
import 'package:pkarktools/data/walker_providers.dart';
import 'package:pkarktools/data/walker_store.dart';
import 'package:pkarktools/providers.dart';
import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'arca_folder_test.dart' show memoryDb;
import 'paseo_ui_test.dart' show FakeSteps;
import 'shots_i18n.dart';

/// Capturas de la 2.4 (`<SHOTS_OUT>/v2.4/*.png`): PokéWalker en la cabecera del Arca (escritorio),
/// nuevo paseo con el aviso de HGSS, paseo en curso y resumen al volver (teléfono).
///
///   flutter test test/release24_screenshots_test.dart --dart-define=SHOTS_V24=true
///
/// Sin la define se omite (el CI no reescribe capturas).
const _enabled = bool.fromEnvironment('SHOTS_V24');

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
  testWidgets('capturas de la 2.4', skip: !_enabled, timeout: const Timeout(Duration(minutes: 20)), (tester) async {
    await _loadFonts();
    HttpOverrides.global = null;
    final cacheDir = Directory('../../.scratch/sprite-cache')..createSync(recursive: true);
    SpriteCache.instance = SpriteCache(directory: () async => cacheDir);
    await tester.runAsync(() => SpriteCache.instance.downloadAll());
    addTearDown(tester.view.reset);

    final fs = MemoryFolderFs();
    final repo = ArcaRepository(memoryDb(), ArcaFolder(fs));
    // Partida de HeartGold: Typhlosion nv. 38 al frente, 1 240 vatios guardados.
    final ed = SaveEditor.open(
      SyntheticSaves.gen4(
        layout: Gen4Layout.hgss,
        trainer: const SynthTrainer(name: 'ETHAN', tid: 4242, sid: 77),
        party: const [SynthMon(157, level: 38), SynthMon(25, level: 20), SynthMon(54, level: 22), SynthMon(39, level: 12)],
      ),
    );
    ed.pokewalker!
      ..watts = 1240
      ..steps = 80000;
    final bytes = englishBoxNames(ed).build();
    final added =
        (await tester.runAsync(() => repo.importBytes(bytes, fileName: 'HeartGold.sav', origin: ImportOrigin.demo)))! as ImportAdded;

    // Paseo en curso (Refreshing Field), con 6 412 pasos y lo capturado / encontrado.
    final s = WalkStart.begin(
      bytes,
      walkerAt: const SlotRef.party(0),
      courseId: 0,
      snapshotSha256: ArcaFolder.sha256Of(bytes),
      saveKey: added.save.identityKey,
      versionId: 7,
      now: DateTime(2026, 12, 3, 18, 20),
      random: Random(2),
      source: WalkStepSource.sensor,
    );
    s.steps = 6412;
    s.radarUses = 2;
    s.dowsingUses = 3;
    const t = WalkerTrainer(name: 'ETHAN', tid: 4242, sid: 77, gender: 0, language: 7, version: 7);
    for (final (slot, minute) in [(4, 12), (5, 40)]) {
      s.captures.add(
        WalkCapture(
          WalkerCapture.create(s.course.slots[slot], t, now: DateTime(2026, 12, 3, 18, minute, 7), random: Random(slot)),
          DateTime(2026, 12, 3, 18, minute),
          slot,
        ),
      );
    }
    s.items.addAll([149, 150, 17]);
    final store = WalkerStore(repo.folder);

    final boundary = GlobalKey();
    Future<void> settle([int frames = 40]) async {
      for (var i = 0; i < frames; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> write(String name) async {
      final ro = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final png = await tester.runAsync(() async {
        final image = await ro.toImage(pixelRatio: 2);
        return image.toByteData(format: ui.ImageByteFormat.png);
      });
      shotFile('v2.4/$name').writeAsBytesSync(png!.buffer.asUint8List());
    }

    void sizeTo(Size size, {bool phone = true}) {
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2;
      tester.view.padding = phone ? const FakeViewPadding(top: 47 * 2, bottom: 34 * 2) : FakeViewPadding.zero;
      tester.view.viewPadding = tester.view.padding;
    }

    Future<void> open(String at, Size size, {bool phone = true, ThemeMode? mode}) async {
      sizeTo(size, phone: phone);
      tester.platformDispatcher.localesTestValue = [shotsLocale];
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: ProviderScope(
            key: UniqueKey(),
            overrides: [
              arcaRepositoryProvider.overrideWithValue(repo),
              stepSourceProvider.overrideWithValue(FakeSteps(state: StepAccess.granted)..raw = 5),
              walkRandomProvider.overrideWithValue(Random(5)),
              if (mode != null) settingsProvider.overrideWith(() => _Settings(mode)),
            ],
            child: PKArkToolsApp(initialLocation: at),
          ),
        ),
      );
      await settle();
    }

    const phone = Size(390, 844);
    await open('/arca', const Size(1280, 800), phone: false);
    await write('01_arca_header_pokewalker');
    await open('/arca/paseo/nuevo', phone);
    await write('phone_01_new_walk');
    await tester.runAsync(() => store.save(s));
    await open('/arca/paseo/ver/${s.id}', phone);
    await write('phone_02_walk');
    await open('/arca/paseo/ver/${s.id}/volver', phone);
    await write('phone_03_summary');
    tester.platformDispatcher.clearLocalesTestValue();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}

class _Settings extends SettingsNotifier {
  _Settings(this.mode);
  final ThemeMode mode;

  @override
  AppSettings build() => AppSettings(themeMode: mode);
}
