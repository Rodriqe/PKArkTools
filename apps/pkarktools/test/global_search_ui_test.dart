// Búsqueda global del Arca, «Todas mis partidas» en la Dex y marca de evento
// (junto a la de oscuro y la variocolor), sin desbordes a 320×640 y 1280×800.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pkcore/pkcore.dart';
import 'package:pkarktools/app.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/db/arca_database.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/folder_fs.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/providers.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/common/event_mark.dart';
import 'package:pkarktools/ui/common/shadow_mark.dart';
import 'package:pkarktools/ui/shell.dart';

import 'arca_folder_test.dart' show memoryDb;
import 'arca_screen_test.dart' show settle;
import 'phone_layout_test.dart' show loadAppFonts;

GlobalDex sampleDex() {
  final swsh = SaveDexScan(
    game: GameVersion.swordShield,
    hasPokedex: true,
    caught: {6, 25},
    specimens: const [
      DexSpecimen(species: 25, level: 12, box: -1, slot: 0),
      DexSpecimen(species: 6, level: 50, shiny: true, box: 0, slot: 3, ribbons: ['RibbonChampionGalar']),
      DexSpecimen(species: 25, level: 30, box: 1, slot: 1, event: 'Pikachu Cap', heldItem: 1),
    ],
  );
  final xd = SaveDexScan(
    game: GameVersion.xd,
    specimens: const [DexSpecimen(species: 37, level: 20, shadow: true, box: -1, slot: 1)],
  );
  return GlobalDex.build([
    DexSource(id: 11, game: GameVersion.swordShield, versionId: 44, trainer: 'Leon', scan: swsh),
    DexSource(id: 12, game: GameVersion.xd, trainer: 'Michael', scan: xd),
  ]);
}

void main() {
  late ArcaDatabase db;
  late Directory tmp;
  late ArcaRepository repo;

  setUpAll(loadAppFonts);
  setUp(() async {
    db = memoryDb();
    tmp = await Directory.systemTemp.createTemp('gs_ui');
    repo = ArcaRepository(db, ArcaFolder(IoFolderFs(tmp)));
  });
  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  Future<void> pump(WidgetTester t, String at, Size size, String lang) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.localesTestValue = [Locale(lang)];
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearLocalesTestValue);
    final d = sampleDex();
    await t.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [
        arcaRepositoryProvider.overrideWithValue(repo),
        globalDexProvider.overrideWith((ref) async => d),
      ],
      child: PKArkToolsApp(initialLocation: at),
    ));
    addTearDown(() async {
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    });
    await settle(t);
  }

  String location(WidgetTester t) =>
      GoRouter.of(t.element(find.byType(AppShell))).routerDelegate.currentConfiguration.uri.toString();

  shadowFlameTests();

  const sizes = {'320×640': Size(320, 640), '1280×800': Size(1280, 800)};
  for (final MapEntry(key: label, value: size) in sizes.entries) {
    for (final lang in ['es', 'en']) {
      testWidgets('búsqueda global y Dex combinada sin desbordes ($label, $lang)', (t) async {
        await pump(t, '/arca/buscar', size, lang);
        expect(t.takeException(), isNull);
        expect(find.byKey(const ValueKey('gs-11-0-3')), findsOneWidget);
        await t.tap(find.byKey(const ValueKey('gs-event')));
        await settle(t);
        expect(find.byKey(const ValueKey('gs-11-1-1')), findsOneWidget);
        expect(find.byKey(const ValueKey('gs-11-0-3')), findsNothing);
        expect(find.byKey(const ValueKey('event-mark')), findsOneWidget);
        expect(t.takeException(), isNull);
        await pump(t, '/dex', size, lang);
        expect(find.byKey(const ValueKey('dex-combined')), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }
  }

  testWidgets('filtros de especie, variocolor, oscuro y abrir el Pokémon en su save', (t) async {
    await pump(t, '/arca/buscar', const Size(1280, 800), 'en');
    await t.enterText(find.byKey(const ValueKey('gs-name')), 'pikachu');
    await settle(t);
    expect(find.byKey(const ValueKey('gs-11--1-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('gs-11-1-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('gs-12--1-1')), findsNothing);
    await t.tap(find.byKey(const ValueKey('gs-clear')));
    await t.tap(find.byKey(const ValueKey('gs-shadow')));
    await settle(t);
    expect(find.byKey(const ValueKey('gs-12--1-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('shadow-mark')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('gs-12--1-1')));
    await t.pump();
    expect(location(t), '/arca/save/12?box=-1&slot=1');
  });

  testWidgets('la marca de evento convive con la de oscuro sin taparla', (t) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(
        body: Row(children: [ShadowBadge(), SizedBox(width: 4), EventBadge(name: 'Pikachu Cap'), SizedBox(width: 4), EventAura(size: 40)]),
      ),
    ));
    final shadow = t.getRect(find.byKey(const ValueKey('shadow-mark')));
    final event = t.getRect(find.byKey(const ValueKey('event-mark')));
    expect(shadow.overlaps(event), isFalse);
    await t.longPress(find.byKey(const ValueKey('event-mark')));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Event: Pikachu Cap'), findsOneWidget);
  });
}

// La llama negra del Pokémon oscuro va centrada en el círculo morado, en los dos temas.
void shadowFlameTests() {
  for (final dark in [false, true]) {
    testWidgets('llama del Pokémon oscuro centrada (${dark ? 'oscuro' : 'claro'})', (t) async {
      await t.pumpWidget(MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: Center(child: Row(mainAxisSize: MainAxisSize.min, children: [ShadowBadge(size: 16), ShadowBadge(size: 14)]))),
      ));
      for (final badge in t.widgetList(find.byKey(const ValueKey('shadow-mark'))).indexed) {
        final circle = t.getCenter(find.byKey(const ValueKey('shadow-mark')).at(badge.$1));
        final flame = t.getCenter(find.byKey(const ValueKey('shadow-flame')).at(badge.$1));
        expect((circle - flame).distance, lessThan(0.5));
      }
      expect(find.byIcon(Icons.local_fire_department_rounded), findsNWidgets(4));
      expect(find.byIcon(Icons.heart_broken_rounded), findsNothing);
    });
  }
}
