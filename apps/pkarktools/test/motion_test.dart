import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/app.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/db/arca_database.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/folder_fs.dart';
import 'package:pkarktools/providers.dart';
import 'package:pkarktools/ui/common/launch_animation.dart';
import 'package:pkarktools/ui/common/motion.dart';
import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'arca_screen_test.dart' show settle;

/// Movimiento (2.8): animación de inicio (saltar, «reducir movimiento»), cambio de sección, vuelo del icono y escalonado.
void main() {
  late ArcaDatabase db;
  late Directory tmp;
  late ArcaRepository repo;

  setUp(() async {
    db = ArcaDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    tmp = await Directory.systemTemp.createTemp('motion');
    repo = ArcaRepository(db, ArcaFolder(IoFolderFs(tmp)));
    LaunchAnimation.resetForTests();
  });

  tearDown(() async {
    LaunchAnimation.enabled = false;
    await db.close();
    await tmp.delete(recursive: true);
  });

  Future<void> pumpApp(WidgetTester tester, {Size size = const Size(360, 800)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.localesTestValue = const [Locale('es')];
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(ProviderScope(overrides: [arcaRepositoryProvider.overrideWithValue(repo)], child: const PKArkToolsApp()));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    });
  }

  Future<void> importSave(WidgetTester tester) async {
    final ed = SaveEditor.open(SyntheticSaves.gen4(layout: Gen4Layout.pt, trainer: const SynthTrainer(name: 'DAWN', tid: 4242, sid: 31337)));
    final legal = LivingDex.generate(ed, LivingDex.plan(ed), language: 2, random: Random(4), today: DateTime(2026, 12, 7)).pokemon;
    for (var i = 0; i < 6; i++) {
      ed.set(SlotRef.party(i), legal[i * 7]);
    }
    for (var i = 0; i < 60; i++) {
      ed.set(SlotRef.box(i ~/ 30, i % 30), legal[40 + i]);
    }
    await tester.runAsync(() => repo.importBytes(ed.build(), fileName: 'Platino.sav', origin: ImportOrigin.demo));
  }

  testWidgets('animación de inicio: tapar la app 1,2 s, volar el logo y entregar el Arca; en frío una sola vez', (tester) async {
    LaunchAnimation.enabled = true;
    await importSave(tester);
    await pumpApp(tester);
    await tester.pump();
    expect(find.byKey(const ValueKey('launch-overlay')), findsOneWidget);
    // A mitad de camino el telón sigue y el contenido todavía no se puede tocar.
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const ValueKey('launch-overlay')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('launch-overlay')), findsNothing);
    await settle(tester);
    expect(find.text('DAWN'), findsWidgets);
    // Una segunda app en la misma sesión (como volver desde otra app) no la repite.
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester);
    await tester.pump();
    expect(find.byKey(const ValueKey('launch-overlay')), findsNothing);
  });

  testWidgets('tocar la pantalla salta la animación al instante', (tester) async {
    LaunchAnimation.enabled = true;
    await importSave(tester);
    await pumpApp(tester);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('launch-overlay')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('launch-overlay')));
    await tester.pump();
    expect(find.byKey(const ValueKey('launch-overlay')), findsNothing);
    expect(LaunchAnimation.playing.value, isFalse);
    await settle(tester);
    expect(find.text('DAWN'), findsWidgets);
  });

  testWidgets('«reducir movimiento»: no hay animación ni telón', (tester) async {
    LaunchAnimation.enabled = true;
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await importSave(tester);
    await pumpApp(tester);
    await tester.pump();
    expect(find.byKey(const ValueKey('launch-overlay')), findsNothing);
    expect(LaunchAnimation.playing.value, isFalse);
    await settle(tester);
    expect(find.text('DAWN'), findsWidgets);
  });

  testWidgets('cambio de sección con fundido: las dos se ven un instante y luego solo la nueva; las secciones siguen vivas', (tester) async {
    await importSave(tester);
    await pumpApp(tester);
    await settle(tester);
    expect(find.text('DAWN'), findsWidgets);
    await tester.tap(find.text('Dex').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // A mitad del fundido el Arca sigue pintada (se apaga) y la Dex ya aparece.
    expect(find.text('DAWN'), findsWidgets);
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);
    expect(find.text('DAWN', skipOffstage: true), findsNothing);
    // Volver al Arca: sigue ahí con su estado.
    await tester.tap(find.text('Arca').last);
    await settle(tester);
    expect(find.text('DAWN'), findsWidgets);
  });

  testWidgets('el icono de un hueco viaja al editor (Hero) con la misma etiqueta', (tester) async {
    await importSave(tester);
    await pumpApp(tester, size: const Size(1100, 2400));
    await settle(tester);
    await tester.tap(find.text('DAWN').first);
    await settle(tester, until: find.text('Equipo'));
    final first = find.byType(Hero);
    expect(first, findsWidgets);
    final tags = {for (final h in tester.widgetList<Hero>(first)) h.tag};
    expect(tags, contains('mon--1-0'), reason: 'el equipo lleva etiquetas de vuelo');
    // Abrir el primer Pokémon del equipo: en mitad del vuelo hay un avatar volando por encima.
    final avatar = find.byWidgetPredicate((w) => w is Hero && w.tag == 'mon--1-0');
    await tester.tap(avatar.first, warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    final heroes = tester.widgetList<Hero>(find.byType(Hero)).where((h) => h.tag == 'mon--1-0').length;
    expect(heroes, greaterThanOrEqualTo(2), reason: 'el hueco y la cabecera del editor tienen el mismo Hero');
    await settle(tester, until: find.text('Editar Pokémon'));
    expect(find.text('Editar Pokémon'), findsOneWidget);
  });

  testWidgets('escalonado: los elementos entran con retraso creciente y los tardíos aparecen ya', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StaggerScope(
          child: Column(children: [for (var i = 0; i < 4; i++) StaggerIn(key: ValueKey('it$i'), index: i, child: SizedBox(height: 40, child: Text('x$i')))]),
        ),
      ),
    ));
    double opacityOf(int i) {
      final f = find.descendant(of: find.byKey(ValueKey('it$i')), matching: find.byType(FadeTransition)).first;
      return tester.widget<FadeTransition>(f).opacity.value;
    }

    await tester.pump();
    expect(opacityOf(0), lessThan(0.2));
    await tester.pump(const Duration(milliseconds: 100));
    // El primero ya ha avanzado más que el último.
    expect(opacityOf(0), greaterThan(opacityOf(3)));
    await tester.pump(const Duration(milliseconds: 300)); // el temporizador del último ya saltó
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    expect(opacityOf(3), 1.0);
  });

  testWidgets('con «reducir movimiento» los elementos no se animan', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: StaggerScope(child: StaggerIn(key: const ValueKey('only'), index: 5, child: const Text('x'))))));
    await tester.pump();
    expect(find.descendant(of: find.byKey(const ValueKey('only')), matching: find.byType(FadeTransition)), findsNothing);
  });
}
