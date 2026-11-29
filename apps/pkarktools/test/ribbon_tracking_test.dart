// Ribbon Hunter → Mi seguimiento: almacén en RibbonHunter/Tracking, el escáner lo ignora,
// añadir/quitar, lista con progreso, pestañas Cuadrícula/Ruta y sin desbordes (320×640, 1280×800, es/en).
import 'dart:convert';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/app.dart';
import 'package:pkarktools/data/arca_problems.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/db/arca_database.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/arca_layout.dart';
import 'package:pkarktools/data/folder/memory_folder_fs.dart';
import 'package:pkarktools/data/tracking_store.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/providers.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/editor/pokemon_editor.dart';
import 'package:pkarktools/ui/ribbons/ribbon_tracking_screen.dart' show trackingProvider;
import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'phone_layout_test.dart' show loadAppFonts;

const _key = 'c0ffee-3039-d431';

String get _firstKey {
  final route = RibbonMaster.route(25, 0)!;
  return route.steps.firstWhere((s) => s.ribbons.any((r) => r.counts)).ribbons.firstWhere((r) => r.counts).key;
}

GlobalDex _dex({bool moved = false, List<String> ribbons = const []}) {
  final route = RibbonMaster.route(25, 0)!;
  final first = route.steps.firstWhere((s) => s.ribbons.any((r) => r.counts)).ribbons.firstWhere((r) => r.counts).key;
  final sp = DexSpecimen(species: 25, level: 30, box: 1, slot: 4, nickname: 'Chispa', key: _key, ribbons: [if (ribbons.isEmpty) first else ...ribbons]);
  final game = moved ? GameVersion.omegaRubyAlphaSapphire : GameVersion.emerald;
  return GlobalDex.build([
    DexSource(id: 1, game: game, trainer: 'MAY', scan: SaveDexScan(game: game, specimens: [sp])),
  ]);
}

void main() {
  setUpAll(loadAppFonts);
  final dbs = <ArcaDatabase>[];
  tearDown(() async {
    for (final db in dbs) {
      await db.close();
    }
    dbs.clear();
  });

  ArcaRepository device(MemoryFolderFs fs) {
    final db = ArcaDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    dbs.add(db);
    return ArcaRepository(db, ArcaFolder(fs), deviceName: 'A', inboxSettle: Duration.zero);
  }

  test('el seguimiento se guarda en RibbonHunter/Tracking con schemaVersion y se vuelve a leer', () async {
    final fs = MemoryFolderFs();
    final store = TrackingStore(ArcaFolder(fs));
    expect((await store.load()).items, isEmpty);
    await store.save(TrackingFile([TrackedPokemon(key: _key, species: 25, nickname: 'Chispa')]));
    expect(fs.files.keys, contains('PKArkTools/RibbonHunter/Tracking/tracking.json'));
    final raw = jsonDecode(utf8.decode(fs.files['PKArkTools/RibbonHunter/Tracking/tracking.json']!.$1)) as Map<String, dynamic>;
    expect(raw['schemaVersion'], 2);
    final back = await store.load();
    expect(back.items.single.key, _key);
    // Un archivo ilegible no se pisa en silencio: load() lanza.
    fs.files['PKArkTools/RibbonHunter/Tracking/tracking.json'] = (utf8.encode('{no'), DateTime(2026));
    await expectLater(store.load(), throwsA(anything));
  });

  test('el Arca ignora RibbonHunter/: ni partidas ni problemas', () async {
    final fs = MemoryFolderFs();
    final repo = device(fs);
    await repo.importBytes(
      SyntheticSaves.gen3(trainer: SynthTrainer(name: 'MAY', hours: 2)),
      fileName: 'e.sav',
      origin: ImportOrigin.file,
      now: DateTime(2026, 1, 1, 10),
    );
    await TrackingStore(repo.folder).save(TrackingFile([TrackedPokemon(key: _key, species: 25)]));
    fs.files['PKArkTools/RibbonHunter/Tracking/raro.sav'] = (SyntheticSaves.gen3(trainer: SynthTrainer(name: 'X', hours: 1)), DateTime(2026));
    final report = await repo.reindex();
    expect(arcaProblemsOf(report), isEmpty);
    expect(await repo.allSlots(), hasLength(1));
    expect(ArcaLayout.ignoreReason('RibbonHunter/Tracking/tracking.json'), IgnoreReason.appData);
    expect(ArcaLayout.readme(), contains('RibbonHunter/Tracking/'));
  });

  group('pantallas', () {
    late ValueNotifier<GlobalDex> holder;
    late ArcaRepository repo;
    late MemoryFolderFs fs;

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> open(WidgetTester tester, String at, Size size, Locale locale, {bool folder = true}) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.localesTestValue = [locale];
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      fs = MemoryFolderFs();
      holder = ValueNotifier(_dex());
      repo = folder ? device(fs) : ArcaRepository((() {
        final db = ArcaDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
        dbs.add(db);
        return db;
      })(), null);
      await tester.pumpWidget(ProviderScope(
        key: UniqueKey(),
        overrides: [
          arcaRepositoryProvider.overrideWithValue(repo),
          globalDexProvider.overrideWith((ref) async => holder.value),
        ],
        child: PKArkToolsApp(initialLocation: at),
      ));
      await settle(tester);
    }

    Future<void> flow(WidgetTester tester, Size size, Locale locale) async {
      await open(tester, '/cintas/seguimiento', size, locale);
      expect(find.byKey(const ValueKey('rt-empty')), findsOneWidget);
      // Añadir desde mis saves.
      await tester.tap(find.byKey(const ValueKey('rt-add')));
      await settle(tester);
      expect(find.byKey(const ValueKey('rt-pick-$_key')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('rt-pick-track-$_key')));
      await settle(tester);
      expect(find.byKey(const ValueKey('rt-card-$_key')), findsOneWidget);
      expect(find.byKey(const ValueKey('rt-next')), findsOneWidget);
      expect(find.textContaining('Chispa'), findsWidgets);
      // Persistido en el Arca.
      final saved = await tester.runAsync(() => TrackingStore(repo.folder).load());
      expect(saved!.items.single.key, _key);
      // Detalle: Cuadrícula y Ruta.
      await tester.tap(find.byKey(const ValueKey('rt-card-$_key')));
      await settle(tester);
      expect(find.byKey(const ValueKey('rt-tab-grid')), findsOneWidget);
      final list = find.descendant(of: find.byType(TabBarView), matching: find.byType(Scrollable)).last;
      await tester.scrollUntilVisible(find.byKey(ValueKey('rt-ribbon-$_firstKey-have')), 300, scrollable: list);
      expect(find.byWidgetPredicate((w) => w.key is ValueKey && '${(w.key as ValueKey).value}'.endsWith('-missing')), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('rt-tab-route')));
      await settle(tester);
      expect(find.byKey(const ValueKey('rt-here')), findsOneWidget);
      expect(tester.takeException(), isNull);
      // El Pokémon pasa a otro save: el progreso se actualiza solo al releer.
      holder.value = _dex(moved: true);
      ProviderScope.containerOf(tester.element(find.byKey(const ValueKey('rt-tab-route')))).invalidate(globalDexProvider);
      await settle(tester);
      await tester.scrollUntilVisible(find.byKey(const ValueKey('rt-step-oras')), 300,
          scrollable: find.descendant(of: find.byType(TabBarView), matching: find.byType(Scrollable)).last);
      expect(find.byKey(const ValueKey('rt-step-oras')), findsOneWidget);
      expect(tester.takeException(), isNull);
      // Dejar de seguir.
      await tester.scrollUntilVisible(find.byKey(const ValueKey('rt-stop')), 300,
          scrollable: find.descendant(of: find.byType(TabBarView), matching: find.byType(Scrollable)).last);
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('rt-stop')));
      await settle(tester);
      expect(find.byKey(const ValueKey('rt-empty')), findsOneWidget);
      final after = await tester.runAsync(() => TrackingStore(repo.folder).load());
      expect(after!.items, isEmpty);
    }

    for (final size in const [Size(320, 640), Size(1280, 800)]) {
      for (final locale in const [Locale('es', 'ES'), Locale('en', 'US')]) {
        testWidgets('añadir, lista, Cuadrícula/Ruta y quitar · ${size.width.toInt()}×${size.height.toInt()} ${locale.languageCode}', (tester) async {
          await flow(tester, size, locale);
        });
      }
    }

    testWidgets('un Pokémon que ya no está en ningún save se marca, no se borra', (tester) async {
      await open(tester, '/cintas/seguimiento', const Size(1280, 800), const Locale('en', 'US'));
      await tester.runAsync(() => TrackingStore(repo.folder).save(TrackingFile([TrackedPokemon(key: 'gone-1-2', species: 25)])));
      ProviderScope.containerOf(tester.element(find.byKey(const ValueKey('rt-add')))).invalidate(trackingProvider);
      await settle(tester);
      expect(find.byKey(const ValueKey('rt-card-gone-1-2')), findsOneWidget);
      expect(find.text('Not found in your saves'), findsOneWidget);
    });

    testWidgets('Gen 2: buscar Cyndaquil y añadirlo sigue a Cyndaquil, no a Chikorita (mismo entrenador)', (tester) async {
      await open(tester, '/cintas/seguimiento', const Size(1280, 800), const Locale('en', 'US'));
      final scan = SaveDexScan.scan(SyntheticSaves.gen2(party: const [SynthMon(152), SynthMon(155), SynthMon(158)]));
      final cyndaKey = scan.specimens.firstWhere((s) => s.species == 155).key!;
      holder.value = GlobalDex.build([DexSource(id: 1, game: GameVersion.goldSilver, trainer: 'GOLD', scan: scan)]);
      ProviderScope.containerOf(tester.element(find.byKey(const ValueKey('rt-add')))).invalidate(globalDexProvider);
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('rt-add')));
      await settle(tester);
      await tester.enterText(find.byKey(const ValueKey('rt-pick-search')), 'Cyndaquil');
      await settle(tester);
      expect(find.byKey(ValueKey('rt-pick-track-$cyndaKey')), findsOneWidget);
      await tester.tap(find.byKey(ValueKey('rt-pick-track-$cyndaKey')));
      await settle(tester);
      final saved = await tester.runAsync(() => TrackingStore(repo.folder).load());
      expect(saved!.items.single.key, cyndaKey);
      expect(saved.items.single.species, 155);
      expect(find.byKey(ValueKey('rt-card-$cyndaKey')), findsOneWidget);
    });

    testWidgets('sin carpeta del Arca: lo explica y ofrece elegirla', (tester) async {
      await open(tester, '/cintas/seguimiento', const Size(320, 640), const Locale('es', 'ES'), folder: false);
      expect(find.byKey(const ValueKey('rt-no-folder')), findsOneWidget);
      expect(find.byKey(const ValueKey('rt-choose-folder')), findsOneWidget);
      expect(find.byKey(const ValueKey('rt-add')), findsNothing);
    });

    testWidgets('entrada desde Ribbon Hunter y botón en sus ejemplares', (tester) async {
      await open(tester, '/cintas', const Size(1280, 800), const Locale('en', 'US'));
      expect(find.byKey(const ValueKey('rm-tracking-entry')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('rm-tracking-entry')));
      await settle(tester);
      expect(find.byKey(const ValueKey('rt-empty')), findsOneWidget);
    });

    testWidgets('el editor del Pokémon de un save ofrece «Seguir sus cintas» con la misma clave estable', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      fs = MemoryFolderFs();
      repo = device(fs);
      final pk = SyntheticSaves.synthPkm(PkFormat.pk3, const SynthMon(25), const SynthTrainer(), 1, GameVersion.emerald);
      await tester.pumpWidget(ProviderScope(
        key: UniqueKey(),
        overrides: [arcaRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PokemonEditorScreen(game: GameVersion.emerald, initial: pk, slotLabel: 'Party, slot 1'),
        ),
      ));
      await tester.pump();
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('editor-track')));
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 50));
      }
      final saved = await tester.runAsync(() => TrackingStore(repo.folder).load());
      expect(saved!.items.single.key, RibbonTracking.keyOf(pk));
      expect(saved.items.single.species, 25);
    });
  });
}
