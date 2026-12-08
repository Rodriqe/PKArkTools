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
import 'package:pkarktools/ui/legalize/legalize_screen.dart' show legalizeInIsolate;
import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'arca_folder_test.dart' show memoryDb;
import 'shots_i18n.dart';

/// Capturas de la 2.6 (Legalizar en un toque, alternativas cuando no se puede y crear desde un set de Showdown) con los sprites, iconos de objetos y medallas
/// reales (la caché se llena con `SpriteCache.downloadAll`, como en las demás capturas):
///
///   flutter test test/release26_screenshots_test.dart --dart-define=SHOTS_V26=true \
///       --dart-define=SHOTS_LANG=es --dart-define=SHOTS_OUT=../../.scratch/check
///
/// Sin la define se omite (el CI no reescribe capturas).
const _enabled = bool.fromEnvironment('SHOTS_V26');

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
  testWidgets('capturas de la 2.6', skip: !_enabled, timeout: const Timeout(Duration(minutes: 30)), (tester) async {
    await _loadFonts();
    HttpOverrides.global = null;
    legalizeInIsolate = false;
    addTearDown(() => legalizeInIsolate = true);
    final cacheDir = Directory('../../.scratch/sprite-cache')..createSync(recursive: true);
    SpriteCache.instance = SpriteCache(directory: () async => cacheDir);
    await tester.runAsync(() => SpriteCache.instance.downloadAll());
    addTearDown(tester.view.reset);

    // ---- partida de ejemplo (entrenadora ficticia): Platino
    const game = GameVersion.platinum;
    final ed = SaveEditor.open(SyntheticSaves.gen4(layout: Gen4Layout.pt, trainer: const SynthTrainer(name: 'Dawn', tid: 4242, sid: 31337)));
    final trainer = ed.readTrainer();
    final table = GameDataTable.forGame(game);
    // Garchomp variocolor de nivel 50, Alegre, con Restos y una Ente Ball que Platino no tenía: lugar y nivel de encuentro rotos.
    Pkm garchomp() {
      final pk = PkmFactory.create(game, trainer, species: 445, level: 50, random: Random(11))..dataGame = game;
      pk.setShiny(true, random: Random(11));
      pk.nature = 13; // Alegre
      pk.heldItem = 234; // Restos
      pk.metLocation = 28;
      pk.metLevel = 50;
      pk.ball = 26; // Ente Ball
      pk.setMove(0, 89, context: table.context); // Terremoto
      pk.setMove(1, 200, context: table.context); // Enfado
      pk.setMove(2, 444, context: table.context); // Roca Afilada
      pk.setMove(3, 337, context: table.context); // Garra Dragón
      pk.refreshChecksum();
      return pk;
    }

    final broken = garchomp();
    // El segundo: con Danza Dragón, que Garchomp no puede tener en Platino (alternativas).
    final impossible = garchomp()..setMove(3, 349, context: table.context);
    impossible.refreshChecksum();
    ed.set(const SlotRef.party(0), broken);
    ed.set(const SlotRef.party(1), impossible);
    final legal = LivingDex.generate(ed, LivingDex.plan(ed), language: 2, random: Random(4), today: DateTime(2026, 11, 29)).pokemon;
    var i = 0;
    for (final sp in [25, 133, 94, 448, 143, 6]) {
      final pk = legal.firstWhere((p) => p.species == sp && p.form == 0);
      ed.set(SlotRef.box(0, i++), pk);
    }
    // ignore: avoid_print
    print('STEP save');

    final repo = ArcaRepository(memoryDb(), ArcaFolder(MemoryFolderFs()));
    final imp = (await tester.runAsync(() => repo.importBytes(englishBoxNames(ed).build(), fileName: 'Platinum.sav', origin: ImportOrigin.demo)))! as ImportAdded;

    final boundary = GlobalKey();
    Future<void> settle([int frames = 30]) async {
      for (var i = 0; i < frames; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> write(String name) async {
      final ro = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final png = await tester.runAsync(() async {
        final image = await ro.toImage(pixelRatio: 2);
        return image.toByteData(format: ui.ImageByteFormat.png);
      });
      shotFile(name).writeAsBytesSync(png!.buffer.asUint8List());
    }

    void sizeTo(Size size, {bool phone = true}) {
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2;
      tester.view.padding = phone ? const FakeViewPadding(top: 47 * 2, bottom: 20 * 2) : FakeViewPadding.zero;
      tester.view.viewPadding = tester.view.padding;
    }

    Future<void> open(String at, Size size, {bool phone = true}) async {
      sizeTo(size, phone: phone);
      tester.platformDispatcher.localesTestValue = [shotsLocale];
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: ProviderScope(
            key: UniqueKey(),
            overrides: [arcaRepositoryProvider.overrideWithValue(repo)],
            child: PKArkToolsApp(initialLocation: at),
          ),
        ),
      );
      await settle();
    }

    Future<void> scrollTo(Finder f, {double alignment = 0.1}) async {
      await tester.ensureVisible(f);
      await tester.pump();
      await Scrollable.ensureVisible(tester.element(f), alignment: alignment, duration: Duration.zero);
      await settle(6);
    }

    final saveRoute = '/arca/save/${imp.slotId}';
    const phone = Size(360, 800);

    // ---- 1: el editor con los avisos y el botón Legalizar
    await open(saveRoute, phone);
    await scrollTo(find.text('Garchomp').first, alignment: 0.3);
    await tester.tap(find.text('Garchomp').first);
    await settle(30);
    await scrollTo(find.byKey(const ValueKey('legalize-button')), alignment: 0.6);
    await write('v26-1-editor');

    // ---- 2: antes y después
    await tester.tap(find.byKey(const ValueKey('legalize-button')));
    await settle(40);
    await write('v26-2-antes-despues');

    // ---- 3: cuando no se puede (Danza Dragón en Platino)
    await open(saveRoute, phone);
    await scrollTo(find.text('Garchomp').first, alignment: 0.3);
    await tester.tap(find.text('Garchomp').at(1));
    await settle(30);
    await scrollTo(find.byKey(const ValueKey('legalize-button')), alignment: 0.85);
    await tester.tap(find.byKey(const ValueKey('legalize-button')));
    await settle(40);
    await write('v26-3-alternativas');

    // ---- 4: crear desde un set de Showdown
    await open(saveRoute, phone);
    await scrollTo(find.byKey(const ValueKey('tool-create-set')), alignment: 0.3);
    await tester.tap(find.byKey(const ValueKey('tool-create-set')));
    await settle(30);
    await tester.enterText(
        find.byKey(const ValueKey('cs-text')),
        'Gengar @ Life Orb\nAbility: Levitate\nTimid Nature\nEVs: 252 SpA / 4 SpD / 252 Spe\n- Shadow Ball\n- Focus Blast\n- Sludge Bomb\n- Thunderbolt');
    await tester.pump(const Duration(seconds: 1));
    await settle(40);
    await write('v26-4-set');

    // ---- escritorio: el editor con Legalizar
    await open(saveRoute, const Size(1280, 800), phone: false);
    await scrollTo(find.text('Garchomp').first, alignment: 0.3);
    await tester.tap(find.text('Garchomp').first);
    await settle(30);
    await scrollTo(find.byKey(const ValueKey('legalize-button')), alignment: 0.5);
    await write('v26-desktop-editor');

    tester.platformDispatcher.clearLocalesTestValue();
    tester.platformDispatcher.clearPlatformBrightnessTestValue();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
