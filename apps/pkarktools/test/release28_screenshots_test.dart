import 'dart:io' hide Platform;
import 'dart:io' as io show Platform;
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/app.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/collection/nuzlocke_store.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/memory_folder_fs.dart';
import 'package:pkarktools/data/sprites/sprite_cache.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/providers.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/gametools/qr_screens.dart';
import 'package:pkarktools/ui/legalize/legalize_screen.dart' show legalizeInIsolate;
import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'arca_folder_test.dart' show memoryDb;
import 'shots_i18n.dart';

/// Capturas de la 2.8 (Guardería y huevos, RNG, equipos por QR, Nuzlocke y dónde atrapar, eventos del mundo) con los sprites,
/// Poké Balls e iconos de objetos reales:
///
///   flutter test test/release28_screenshots_test.dart --dart-define=SHOTS_V28=true \
///       --dart-define=SHOTS_LANG=es --dart-define=SHOTS_OUT=../../.scratch/check
///
/// Sin la define se omite (el CI no reescribe capturas).
const _enabled = bool.fromEnvironment('SHOTS_V28');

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
  testWidgets('capturas de la 2.8', skip: !_enabled, timeout: const Timeout(Duration(minutes: 30)), (tester) async {
    await _loadFonts();
    HttpOverrides.global = null;
    legalizeInIsolate = false;
    qrUseCamera = false;
    addTearDown(() {
      legalizeInIsolate = true;
      qrUseCamera = true;
    });
    final cacheDir = Directory('../../.scratch/sprite-cache')..createSync(recursive: true);
    SpriteCache.instance = SpriteCache(directory: () async => cacheDir);
    await tester.runAsync(() => SpriteCache.instance.downloadAll());
    addTearDown(tester.view.reset);

    final today = DateTime(2026, 12, 7);
    final repo = ArcaRepository(memoryDb(), ArcaFolder(MemoryFolderFs()));

    // ---- Platino de la entrenadora ficticia DAWN: padres de la guardería y capturas para el Nuzlocke
    const game = GameVersion.platinum;
    final pt = SaveEditor.open(SyntheticSaves.gen4(layout: Gen4Layout.pt, trainer: const SynthTrainer(name: 'DAWN', tid: 4242, sid: 31337)));
    final trainer = pt.readTrainer();
    final dex = LivingDex.generate(pt, LivingDex.plan(pt), language: 2, random: Random(4), today: today).pokemon;
    Pkm legalMon(int species) => dex.firstWhere((x) => x.species == species && x.form == 0).clone();

    final items = GameStrings.itemList(4, DataLanguage.en);
    final garchomp = legalMon(445)
      ..heldItem = items.indexOf('Everstone')
      ..dataGame = game;
    // Macho (PID con el byte bajo de macho y la misma naturaleza): el padre de la guardería pasa el movimiento huevo.
    for (var b = 127; b < 256; b++) {
      final np = (garchomp.pid & ~0xFF) | b;
      if (np % 25 == garchomp.nature && (np & 1) == (garchomp.pid & 1) && !(((garchomp.tid ^ garchomp.sid ^ (np >> 16) ^ (np & 0xFFFF)) & 0xFFFF) < 8)) {
        garchomp.pid = np;
        garchomp.data[0x40] = garchomp.data[0x40] & ~0x06; // género macho
        break;
      }
    }
    garchomp.setMove(3, 200, context: GameDataTable.forGame(game).context); // Enfado: movimiento huevo de Gible
    garchomp.refreshChecksum();
    final ditto = legalMon(132)
      ..heldItem = items.indexOf('Destiny Knot')
      ..dataGame = game;
    ditto.refreshChecksum();
    pt.set(const SlotRef.party(0), garchomp);
    pt.set(const SlotRef.party(1), ditto);
    pt.set(const SlotRef.party(2), legalMon(448));
    // Capturas por ruta de la entrenadora (Nuzlocke): algunas en la caja de caídos.
    final v = LivingDexDb.versionsOf(game).first;
    // Primeros encuentros reales de Platino (id de lugar, especie): Ruta 201 Starly, Ruta 202 Shinx, Ruta 203 Abra, Puerta Pirita Geodude.
    final firsts = <(int, int)>[(16, 396), (17, 403), (18, 63), (59, 74)];
    final wild = <EncounterSlot>[
      for (final (loc, sp) in firsts)
        EncounterTables.forVersion(v).firstWhere((s) => s.kind == EncounterKind.wild && s.location == loc && s.species == sp),
    ];
    for (var i = 0; i < wild.length; i++) {
      final s = wild[i];
      final pk = PkmFactory.create(game, trainer, species: s.species, level: s.minLevel)
        ..metLocation = s.location
        ..dataGame = game;
      // Caídos (caja 2): Abra y Geodude.
      pt.set(SlotRef.box(i == 2 || i == 3 ? 1 : 0, i), pk);
    }
    final ptSlot = (await tester.runAsync(() => repo.importBytes(englishBoxNames(pt).build(), fileName: 'Platinum.sav', origin: ImportOrigin.demo)))! as ImportAdded;

    // ---- Esmeralda de MAY con una Ralts variocolor de un encuentro con método del RNG
    final eRaw = SyntheticSaves.gen3(trainer: const SynthTrainer(name: 'MAY', tid: 4242, sid: 31337));
    final em = SaveEditor.open(eRaw);
    Pkm? ralts; // el Pokémon con método del RNG (Seedot u otro)
    for (final sp in [273, 265, 279, 178, 305, 346, 357, 364, 65]) {
      for (var sd = 1; sd < 12 && ralts == null; sd++) {
        final r = Legalizer.create(LzWanted(species: sp, level: 20, nature: 3, ivs: [31, 24, 30, 31, 28, 31]), GameVersion.emerald, em.readTrainer(), random: Random(sd), today: today);
        final p = r.pokemon;
        if (p != null && !p.hatchedFromEgg && RngTool.analyze(p).method != RngMethod.unknown) ralts = p;
      }
      if (ralts != null) break;
    }
    if (ralts == null) throw StateError('sin un Pokémon con método');
    em.set(const SlotRef.party(0), ralts);
    final eSlot = (await tester.runAsync(() => repo.importBytes(englishBoxNames(em).build(), fileName: 'Emerald.sav', origin: ImportOrigin.demo)))! as ImportAdded;
    // La caja de caídos de Platino (Nuzlocke): la caja 2.
    final entries = (await tester.runAsync(() => repo.watchArca().first))!;
    final ptIdentity = entries.firstWhere((e) => e.slot.id == ptSlot.slotId).slot.identityKey;
    await tester.runAsync(() => NuzlockeStore(repo.folder).save(ptIdentity, {1}));
    // ignore: avoid_print
    print('DBG load ${await tester.runAsync(() => NuzlockeStore(repo.folder).load(ptIdentity))} exists ${await tester.runAsync(() => repo.folder.exists(NuzlockeStore.pathFor(ptIdentity)))} slots ${entries.map((e) => '${e.slot.id}:${e.slot.identityKey}').toList()} ptSlot ${ptSlot.slotId}');
    // ignore: avoid_print
    print('STEP saves');

    final boundary = GlobalKey();
    Future<void> settle([int frames = 30]) async {
      for (var i = 0; i < frames; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> until(Finder f, {int tries = 400}) async {
      for (var i = 0; i < tries && f.evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
        await tester.pump(const Duration(milliseconds: 60));
      }
      await settle(6);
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

    Future<void> tool(String key) async {
      final f = find.byKey(ValueKey(key));
      await tester.ensureVisible(f);
      await tester.pump();
      await tester.tap(f);
    }

    const phone = Size(360, 800);
    final ptRoute = '/arca/save/${ptSlot.slotId}';

    // ---- 1: Guardería
    Future<void> daycare(Size size, {bool isPhone = true}) async {
      await open(ptRoute, size, phone: isPhone);
      await tool('tool-daycare');
      await until(find.byKey(const ValueKey('day-make')));
      await tester.tap(find.byKey(const ValueKey('day-parent-0')));
      await until(find.byKey(const ValueKey('gt-pick--1-0')));
      await tester.tap(find.byKey(const ValueKey('gt-pick--1-0')));
      await settle(8);
      await tester.tap(find.byKey(const ValueKey('day-parent-1')));
      await until(find.byKey(const ValueKey('gt-pick--1-1')));
      await tester.tap(find.byKey(const ValueKey('gt-pick--1-1')));
      await settle(8);
      await tester.tap(find.byKey(const ValueKey('day-make')));
      await until(find.byKey(const ValueKey('day-egg')));
      await tester.ensureVisible(find.byKey(const ValueKey('day-hatch')));
      await settle(10);
      // Desde arriba (el título y los dos padres a la vista); la pantalla es más alta para que quepa todo el resultado.
      tester.state<ScrollableState>(find.byType(Scrollable).first).position.jumpTo(0);
      await settle(10);
    }

    await daycare(const Size(360, 960));
    await write('v28-1-guarderia');
    await daycare(const Size(1280, 800), isPhone: false);
    await write('v28-desktop-guarderia');

    // ---- 2: RNG (naturaleza que se puede cambiar conservando el variocolor)
    await open('/arca/save/${eSlot.slotId}', phone);
    final mon = find.text(Species.name(ralts.species, SpeciesLanguage.es)).first;
    await tester.ensureVisible(mon);
    await tester.pump();
    await tester.tap(mon);
    await until(find.text('Editar Pokémon'));
    final rngBtn = find.byKey(const ValueKey('rng-button'));
    await tester.ensureVisible(rngBtn);
    await tester.tap(rngBtn);
    await until(find.byKey(const ValueKey('rng-nature-0')), tries: 1200);
    final chips = [for (var n = 0; n < 25; n++) find.byKey(ValueKey('rng-nature-$n'))];
    final possible = chips.where((f) => tester.widget<ChoiceChip>(f).onSelected != null).toList();
    await tester.ensureVisible(possible.first);
    await tester.tap(possible.first);
    await settle(10);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 900));
    await settle(10);
    await write('v28-2-rng');

    // ---- 3: Compartir equipo por QR
    sizeTo(phone);
    tester.platformDispatcher.localesTestValue = [shotsLocale];
    const team = 'Garchomp @ Choice Scarf\nAbility: Rough Skin\nEVs: 4 HP / 252 Atk / 252 Spe\nJolly Nature\n- Earthquake\n- Outrage\n- Stone Edge\n- Swords Dance\n\n'
        'Gengar @ Life Orb\nAbility: Levitate\nEVs: 252 SpA / 4 SpD / 252 Spe\nTimid Nature\n- Shadow Ball\n- Focus Blast\n- Sludge Bomb\n- Thunderbolt';
    await tester.pumpWidget(RepaintBoundary(
      key: boundary,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.dark,
        locale: shotsLocale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        home: const QrShareScreen(name: 'Lluvia Reg H', showdown: team, count: 2),
      ),
    ));
    await settle(10);
    await write('v28-3-qr');

    // ---- 4: Nuzlocke
    await open(ptRoute, phone);
    await tool('tool-nuzlocke');
    await until(find.byKey(const ValueKey('nuz-box')));
    await until(find.textContaining('2 caídos'), tries: 150);
    await settle(10);
    await write('v28-4-nuzlocke');

    // ---- 5: Eventos del mundo (Esmeralda)
    await open('/arca/save/${eSlot.slotId}', phone);
    await tool('tool-world-events');
    await until(find.byKey(const ValueKey('wev-e-clock')));
    await settle(10);
    await write('v28-5-eventos');

    tester.platformDispatcher.clearLocalesTestValue();
    tester.platformDispatcher.clearPlatformBrightnessTestValue();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
