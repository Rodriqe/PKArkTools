import 'dart:typed_data';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/app.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/db/arca_database.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/folder_fs.dart';
import 'package:pkarktools/data/team_store.dart';
import 'package:pkarktools/providers.dart';
import 'package:pkarktools/ui/competitive/teams_screen.dart' show teamsProvider;
import 'package:pkarktools/ui/legalize/legalize_screen.dart' show legalizeInIsolate;
import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'arca_screen_test.dart' show settle;

/// Legalizar en un toque y crear desde un set (2.6): la interfaz sobre el motor de pkcore.
void main() {
  late ArcaDatabase db;
  late Directory tmp;
  late ArcaRepository repo;
  final today = DateTime(2026, 12, 7);

  setUp(() async {
    legalizeInIsolate = false;
    db = ArcaDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    tmp = await Directory.systemTemp.createTemp('v26_ui');
    repo = ArcaRepository(db, ArcaFolder(IoFolderFs(tmp)));
  });

  tearDown(() async {
    legalizeInIsolate = true;
    await db.close();
    await tmp.delete(recursive: true);
  });

  Future<void> pumpApp(WidgetTester tester, {List<Override> overrides = const []}) async {
    tester.view.physicalSize = const Size(1400, 2200);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.localesTestValue = const [Locale('es')];
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(ProviderScope(
      overrides: [arcaRepositoryProvider.overrideWithValue(repo), ...overrides],
      child: const PKArkToolsApp(),
    ));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
    await settle(tester);
  }

  /// Save de Platino con un Garchomp roto (lugar y nivel de encuentro, Ball inexistente) y, si se pide, un
  /// movimiento imposible; y un Pokémon legal de la Living Dex en el hueco 2.
  Uint8List platinum({bool brokenMove = false, bool shiny = true}) {
    final ed = SaveEditor.open(SyntheticSaves.gen4(layout: Gen4Layout.pt, trainer: const SynthTrainer(name: 'DAWN', tid: 4242, sid: 31337)));
    final t = ed.readTrainer();
    final pk = PkmFactory.create(GameVersion.platinum, t, species: 445, level: 50, random: Random(5))..dataGame = GameVersion.platinum;
    pk.metLocation = 28;
    pk.metLevel = 50;
    pk.ball = 26;
    if (shiny) pk.setShiny(true, random: Random(5));
    if (brokenMove) pk.setMove(0, 5, context: GameDataTable.forGame(GameVersion.platinum).context); // Megapuño
    pk.refreshChecksum();
    ed.set(const SlotRef.party(0), pk);
    final legal = LivingDex.generate(ed, LivingDex.plan(ed), language: 2, random: Random(4), today: today).pokemon.firstWhere((p) => p.species == 25);
    ed.set(const SlotRef.party(1), legal);
    return ed.build();
  }

  Future<void> openPlatinum(WidgetTester tester, Uint8List bytes, {List<Override> overrides = const []}) async {
    await tester.runAsync(() => repo.importBytes(bytes, fileName: 'Platino.sav', origin: ImportOrigin.demo));
    await pumpApp(tester, overrides: overrides);
    await tester.tap(find.text('DAWN'));
    await settle(tester, until: find.text('Equipo'));
  }

  testWidgets('el botón Legalizar solo sale cuando hay problemas', (tester) async {
    await openPlatinum(tester, platinum());
    await tester.tap(find.text('Pikachu'));
    await settle(tester, until: find.text('Editar Pokémon'));
    expect(find.byKey(const ValueKey('legalize-button')), findsNothing);
    await tester.tap(find.text('Cancelar'));
    await settle(tester, until: find.text('Garchomp'));
    await tester.tap(find.text('Garchomp'));
    await settle(tester, until: find.text('Editar Pokémon'));
    expect(find.byKey(const ValueKey('legalize-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('legalize-details')), findsOneWidget);
  });

  testWidgets('legalizar: antes y después, aplicar y guardar copia (el original no se toca)', (tester) async {
    await openPlatinum(tester, platinum());
    await tester.tap(find.text('Garchomp'));
    await settle(tester, until: find.text('Editar Pokémon'));
    final btn = find.byKey(const ValueKey('legalize-button'));
    await tester.ensureVisible(btn);
    await tester.tap(btn);
    await settle(tester, until: find.byKey(const ValueKey('legalize-apply')));
    // «Se mantiene» (variocolor, naturaleza, objeto…) y «Cambia» (lugar, nivel de encuentro, Ball).
    expect(find.text('SE MANTIENE'), findsOneWidget);
    expect(find.text('CAMBIA'), findsOneWidget);
    expect(find.byKey(const ValueKey('kept-shiny')), findsOneWidget);
    expect(find.byKey(const ValueKey('kept-nature')), findsOneWidget);
    expect(find.text('Lugar'), findsOneWidget);
    expect(find.text('Poké Ball'), findsWidgets);
    expect(find.text('Legal según el validador'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('legalize-apply')));
    await settle(tester, until: find.textContaining('Sin cambios'));
    final snaps = await tester.runAsync(() => repo.watchSnapshots(1).first);
    expect(snaps!.length, 2);
    final edited = snaps.firstWhere((s) => s.origin == 'edit');
    expect(edited.note, contains('Legalizado'));
    final fixed = SaveEditor.open((await tester.runAsync(() => repo.snapshotBytes(edited)))!).get(const SlotRef.party(0))!
      ..dataGame = GameVersion.platinum;
    expect(Legality.check(fixed, GameVersion.platinum).where((i) => i.severity == LegalitySeverity.warning), isEmpty);
    expect(fixed.isShiny, isTrue);
    final original = snaps.firstWhere((s) => s.origin == 'demo');
    final orig = SaveEditor.open((await tester.runAsync(() => repo.snapshotBytes(original)))!).get(const SlotRef.party(0))!
      ..dataGame = GameVersion.platinum;
    expect(orig.ball, 26);
    expect(Legality.check(orig, GameVersion.platinum).where((i) => i.severity == LegalitySeverity.warning), isNotEmpty);
  });

  testWidgets('cuando no se puede: explica por qué, ofrece opciones y no cambia nada sin preguntar', (tester) async {
    await openPlatinum(tester, platinum(brokenMove: true));
    await tester.tap(find.text('Garchomp'));
    await settle(tester, until: find.text('Editar Pokémon'));
    final btn = find.byKey(const ValueKey('legalize-button'));
    await tester.ensureVisible(btn);
    await tester.tap(btn);
    await settle(tester, until: find.byKey(const ValueKey('legalize-cant')));
    expect(find.text('No hay forma legal con todo lo que elegiste'), findsOneWidget);
    expect(find.textContaining('Megapuño'), findsWidgets);
    expect(find.byKey(const ValueKey('legalize-alt-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('legalize-keep')), findsOneWidget);
    // Nada guardado todavía.
    expect((await tester.runAsync(() => repo.watchSnapshots(1).first))!.length, 1);
    // Elegir la primera opción: antes y después, y aplicar.
    await tester.tap(find.byKey(const ValueKey('legalize-alt-0')));
    await settle(tester, until: find.byKey(const ValueKey('legalize-apply')));
    expect(find.byKey(const ValueKey('kept-shiny')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('legalize-apply')));
    await settle(tester, until: find.textContaining('Sin cambios'));
    final snaps = await tester.runAsync(() => repo.watchSnapshots(1).first);
    expect(snaps!.length, 2);
    final edited = snaps.firstWhere((s) => s.origin == 'edit');
    final pk = SaveEditor.open((await tester.runAsync(() => repo.snapshotBytes(edited)))!).get(const SlotRef.party(0))!;
    expect(pk.moves, isNot(contains(5)));
    expect(pk.isShiny, isTrue);
  });

  testWidgets('«Dejarlo como está» no guarda nada', (tester) async {
    await openPlatinum(tester, platinum(brokenMove: true));
    await tester.tap(find.text('Garchomp'));
    await settle(tester, until: find.text('Editar Pokémon'));
    final btn = find.byKey(const ValueKey('legalize-button'));
    await tester.ensureVisible(btn);
    await tester.tap(btn);
    await settle(tester, until: find.byKey(const ValueKey('legalize-keep')));
    await tester.tap(find.byKey(const ValueKey('legalize-keep')));
    await settle(tester, until: find.text('Editar Pokémon'));
    expect((await tester.runAsync(() => repo.watchSnapshots(1).first))!.length, 1);
  });

  testWidgets('crear desde un set: pegar, ver origen y legal, y poner en la primera caja libre', (tester) async {
    await openPlatinum(tester, platinum());
    final create = find.byKey(const ValueKey('tool-create-set'));
    await tester.ensureVisible(create);
    await tester.tap(create);
    await settle(tester, until: find.byKey(const ValueKey('cs-text')));
    await tester.enterText(
        find.byKey(const ValueKey('cs-text')),
        'Gengar @ Life Orb\nAbility: Levitate\nTimid Nature\nEVs: 252 SpA / 4 SpD / 252 Spe\n- Shadow Ball\n- Focus Blast\n- Sludge Bomb\n- Thunderbolt');
    await tester.pump(const Duration(seconds: 1));
    await settle(tester, until: find.byKey(const ValueKey('cs-card-0')));
    expect(find.textContaining('Legal en'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cs-place')));
    await settle(tester, until: find.textContaining('creado y puesto'));
    expect(find.textContaining('1 Pokémon creado y puesto en la caja.'), findsOneWidget);
    expect(find.textContaining('1 cambio sin guardar'), findsOneWidget);
  });

  testWidgets('crear desde un set imposible: explica y ofrece la opción legal más cercana', (tester) async {
    await openPlatinum(tester, platinum());
    final create = find.byKey(const ValueKey('tool-create-set'));
    await tester.ensureVisible(create);
    await tester.tap(create);
    await settle(tester, until: find.byKey(const ValueKey('cs-text')));
    await tester.enterText(find.byKey(const ValueKey('cs-text')),
        'Garchomp @ Choice Scarf\nJolly Nature\nShiny: Yes\n- Earthquake\n- Outrage\n- Mega Punch\n- Stone Edge');
    await tester.pump(const Duration(seconds: 1));
    await settle(tester, until: find.byKey(const ValueKey('cs-card-0')));
    expect(find.textContaining('No es posible tal cual'), findsOneWidget);
    expect(find.byKey(const ValueKey('cs-alt-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('cs-skip')), findsOneWidget);
  });

  testWidgets('crear desde un set de Mis equipos', (tester) async {
    final team = ChampionsTeam(name: 'Lluvia', members: [
      ChampionsBuild(speciesId: 'gengar', nature: 10, ability: 'cursedbody', item: 'lifeorb', moves: ['Shadow Ball', 'Sludge Bomb']),
    ]);
    await openPlatinum(tester, platinum(),
        overrides: [teamsProvider.overrideWith((ref) async => (teams: [StoredTeam(team, 'Competitive/Teams/Lluvia.json')], unreadable: <String>[]))]);
    final create = find.byKey(const ValueKey('tool-create-set'));
    await tester.ensureVisible(create);
    await tester.tap(create);
    await settle(tester, until: find.byKey(const ValueKey('cs-text')));
    await tester.tap(find.byKey(const ValueKey('cs-tab-1')));
    await settle(tester, until: find.byKey(const ValueKey('cs-member-0-0')));
    await tester.tap(find.byKey(const ValueKey('cs-member-0-0')));
    await settle(tester, until: find.byKey(const ValueKey('cs-card-0')));
    expect(find.byKey(const ValueKey('cs-card-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('cs-place')), findsOneWidget);
  });
}
