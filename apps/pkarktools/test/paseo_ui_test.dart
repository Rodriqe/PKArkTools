import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/app.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/arca_layout.dart';
import 'package:pkarktools/data/folder/memory_folder_fs.dart';
import 'package:pkarktools/data/folder/volume_info.dart';
import 'package:pkarktools/data/steps/step_source.dart';
import 'package:pkarktools/data/walker_providers.dart';
import 'package:pkarktools/data/walker_store.dart';
import 'package:pkarktools/providers.dart';
import 'package:pkarktools/ui/paseo/paseo_widgets.dart' show Bush;
import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'arca_folder_test.dart' show memoryDb;

/// Paseo (Pokéwalker de HGSS): pantallas, permisos, Arca y entrega, con un podómetro falso.
class FakeSteps extends StepSource {
  FakeSteps({this.kind = WalkStepSource.sensor, this.state = StepAccess.notAsked, this.onRequest = StepAccess.granted});

  @override
  final WalkStepSource kind;
  StepAccess state;
  StepAccess onRequest;
  int raw = 100000;
  int total = 0;
  int requests = 0;

  @override
  Future<StepAccess> access() async => state;

  @override
  Future<StepAccess> request() async {
    requests++;
    state = onRequest;
    return state;
  }

  @override
  Future<StepReading?> read(DateTime since) async =>
      state == StepAccess.granted ? (kind == WalkStepSource.healthKit ? StepReading(total: total) : StepReading(raw: raw)) : null;
}

Future<void> settle(WidgetTester tester, {Finder? until, int max = 60}) async {
  for (var i = 0; i < max; i++) {
    if (i >= 4 && (until == null || until.evaluate().isNotEmpty)) break;
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pump(const Duration(milliseconds: 400));
}

Uint8List hgssSave({int watts = 1240, List<SynthMon> party = const [SynthMon(157, level: 38), SynthMon(25, level: 20)]}) {
  final ed = SaveEditor.open(
    SyntheticSaves.gen4(
      layout: Gen4Layout.hgss,
      trainer: const SynthTrainer(name: 'Rigo', tid: 7427, sid: 31337),
      party: party,
    ),
  );
  ed.pokewalker!
    ..watts = watts
    ..steps = 1000;
  return ed.build();
}

void main() {
  late ArcaRepository repo;
  late MemoryFolderFs fs;

  setUp(() {
    fs = MemoryFolderFs();
    repo = ArcaRepository(memoryDb(), ArcaFolder(fs));
  });

  Future<void> pumpApp(
    WidgetTester tester,
    StepSource steps, {
    String at = '/arca/paseo',
    Size size = const Size(390, 844),
    Random? random,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.localesTestValue = const [Locale('es')];
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          arcaRepositoryProvider.overrideWithValue(repo),
          stepSourceProvider.overrideWithValue(steps),
          walkRandomProvider.overrideWithValue(random ?? Random(1)),
        ],
        child: PKArkToolsApp(initialLocation: at),
      ),
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
    await settle(tester);
  }

  Future<ImportAdded> importSave(WidgetTester tester, Uint8List bytes) async {
    final r = await tester.runAsync(() => repo.importBytes(bytes, fileName: 'HeartGold.sav', origin: ImportOrigin.demo));
    return r! as ImportAdded;
  }

  WalkSession newSession(Uint8List bytes, {int course = 0, int steps = 0, String key = 'hgss:7427:31337:Rigo'}) {
    final s = WalkStart.begin(
      bytes,
      walkerAt: const SlotRef.party(0),
      courseId: course,
      snapshotSha256: ArcaFolder.sha256Of(bytes),
      saveKey: key,
      versionId: 7,
      now: DateTime(2026, 12, 1, 10),
      random: Random(1),
      source: WalkStepSource.sensor,
    );
    s.steps = steps;
    return s;
  }

  testWidgets('escritorio: se ve el paseo pero no se cuenta ni se empieza uno nuevo', (tester) async {
    final added = await importSave(tester, hgssSave());
    await pumpApp(tester, const NoStepSource(), size: const Size(1280, 900));
    expect(find.byKey(const ValueKey('pw-desktop-note')), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('pw-new'))).onPressed, isNull);
    expect(added.save.game, GameVersion.heartGoldSoulSilver);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el botón «PokéWalker» está arriba a la derecha de la cabecera del Arca (360 dp, sin desbordes) y abre la sección con el aviso', (tester) async {
    await importSave(tester, hgssSave());
    await pumpApp(tester, FakeSteps(), at: '/arca', size: const Size(360, 740));
    final button = find.byKey(const ValueKey('arca-paseo'));
    expect(button, findsOneWidget);
    expect(find.descendant(of: button, matching: find.text('PokéWalker')), findsOneWidget);
    expect(find.descendant(of: button, matching: find.byIcon(Icons.directions_walk_rounded)), findsOneWidget);
    // Sigue la búsqueda global y Actividad; el título no se sale.
    expect(find.byKey(const ValueKey('arca-global-search')), findsOneWidget);
    expect(find.byKey(const ValueKey('arca-activity')), findsOneWidget);
    expect(tester.getTopRight(button).dx, lessThanOrEqualTo(360));
    expect(tester.getTopLeft(find.text('Arca').first).dx, greaterThanOrEqualTo(0));
    expect(tester.takeException(), isNull);
    await tester.tap(button);
    await settle(tester, until: find.byKey(const ValueKey('pw-hgss-only')));
    expect(find.text('Solo funciona con partidas de Pokémon HeartGold y SoulSilver.'), findsOneWidget);
    expect(find.text('PokéWalker'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('escritorio: el botón está en la cabecera y la barra lateral no tiene Paseo', (tester) async {
    await importSave(tester, hgssSave());
    await pumpApp(tester, FakeSteps(), at: '/arca', size: const Size(1280, 800));
    expect(find.byKey(const ValueKey('arca-paseo')), findsOneWidget);
    expect(find.text('PokéWalker'), findsOneWidget);
    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.destinations, hasLength(6));
    expect(find.descendant(of: find.byType(NavigationRail), matching: find.byIcon(Icons.directions_walk_rounded)), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('arca-paseo')));
    await settle(tester, until: find.byKey(const ValueKey('pw-hgss-only')));
    expect(find.byKey(const ValueKey('pw-hgss-only')), findsOneWidget);
    expect(tester.widget<NavigationRail>(find.byType(NavigationRail)).selectedIndex, 0, reason: 'sigue dentro de Arca');
  });

  testWidgets('sin partidas de HGSS: aviso y botón desactivado', (tester) async {
    await pumpApp(tester, FakeSteps());
    expect(find.byKey(const ValueKey('pw-no-hgss')), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('pw-new'))).onPressed, isNull);
  });

  testWidgets('flujo: elegir ruta, permiso, caminar, Pokéradar, objetos y volver (copia nueva en el Arca)', (tester) async {
    final bytes = hgssSave();
    await importSave(tester, bytes);
    final steps = FakeSteps();
    // Azar fijo para que el Pokéradar y el combate sean reproducibles.
    await pumpApp(tester, steps, random: Random(7));
    await tester.tap(find.byKey(const ValueKey('pw-new')));
    await settle(tester, until: find.byKey(const ValueKey('pw-start')));
    // Pantalla 1: partida, Pokémon y rutas (las bloqueadas, atenuadas).
    expect(find.byKey(const ValueKey('pw-save-card')), findsOneWidget);
    await settle(tester, until: find.byKey(const ValueKey('pw-pokemon-card')));
    expect(find.byKey(const ValueKey('pw-pokemon-card')), findsOneWidget);
    expect(find.text('Prado Tranquilo'), findsOneWidget);
    expect(find.byKey(const ValueKey('pw-route-0')), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline_rounded), findsWidgets);
    // El permiso se pide solo ahora, al empezar (no antes).
    expect(steps.requests, 0);
    await tester.tap(find.byKey(const ValueKey('pw-start')));
    await settle(tester, until: find.byKey(const ValueKey('pw-perm-dialog')));
    expect(find.byKey(const ValueKey('pw-perm-dialog')), findsOneWidget);
    expect(steps.requests, 0);
    await tester.tap(find.byKey(const ValueKey('pw-perm-continue')));
    await settle(tester, until: find.byKey(const ValueKey('pw-steps')), max: 120);
    expect(steps.requests, 1);

    // Pantalla 2: paseo en curso, guardado en Pokewalker/ del Arca.
    expect(find.byKey(const ValueKey('pw-steps')), findsOneWidget);
    final files = await tester.runAsync(() => repo.folder.listFiles(ArcaLayout.pokewalkerDir));
    expect(files, hasLength(1));
    expect(files!.single, matches(RegExp(r'^Pokewalker/\d{4}-\d\d-\d\d_\d{6}_Rigo_.+\.json$')));
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('pw-radar'))).onPressed, isNull, reason: 'sin vatios');

    // El teléfono cuenta 6 412 pasos → 320 W.
    steps.raw += 6412;
    final element = tester.element(find.byKey(const ValueKey('pw-steps')));
    ProviderScope.containerOf(element).read(walkClockProvider);
    await tester.pump(const Duration(seconds: 31));
    await settle(tester, until: find.text('6.412'));
    expect(find.text('6.412'), findsOneWidget);
    expect(find.text('320 W'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('pw-radar'))).onPressed, isNotNull);

    // Pokéradar: gasta 10 W y sigue por la mata que se mueve.
    await tester.ensureVisible(find.byKey(const ValueKey('pw-radar')));
    await tester.tap(find.byKey(const ValueKey('pw-radar')));
    await settle(tester);
    expect(find.byKey(const ValueKey('pw-radar-hint')), findsOneWidget);
    expect(find.text('310 W'), findsOneWidget);
    // Una mata cualquiera: acierta o el Pokémon huye; en ambos casos se puede volver al paseo.
    await tester.tap(find.byKey(const ValueKey('pw-bush-0')));
    await settle(tester);
    expect(tester.takeException(), isNull);
    if (find.byKey(const ValueKey('pw-radar-missed')).evaluate().isEmpty) {
      expect(find.byKey(const ValueKey('pw-wild')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('pw-act-catch')));
      await settle(tester);
    }
    await tester.tap(find.byKey(const ValueKey('pw-radar-back')));
    await settle(tester);

    // Objetos: gasta 3 W.
    await tester.ensureVisible(find.byKey(const ValueKey('pw-dowse')));
    await tester.tap(find.byKey(const ValueKey('pw-dowse')));
    await settle(tester);
    expect(find.byKey(const ValueKey('pw-dowse-hint')), findsOneWidget);
    for (final i in [0, 1, 2, 3, 4, 5]) {
      final b = find.byKey(ValueKey('pw-dig-$i'));
      if (tester.widget<Bush>(b).onTap == null) continue;
      await tester.tap(b);
      await settle(tester);
    }
    await tester.tap(find.byKey(const ValueKey('pw-dowse-back')));
    await settle(tester);

    // Volver: resumen y copia nueva.
    final session = (await tester.runAsync(() => WalkerStore(repo.folder).list()))!.walks.single.session;
    expect(session.radarUses, 1);
    expect(session.dowsingUses, 1);
    await tester.ensureVisible(find.byKey(const ValueKey('pw-return')));
    await tester.tap(find.byKey(const ValueKey('pw-return')));
    await settle(tester, until: find.byKey(const ValueKey('pw-save-copy')), max: 120);
    expect(find.byKey(const ValueKey('pw-walker-summary')), findsOneWidget);
    final before = (await tester.runAsync(() => repo.db.select(repo.db.snapshots).get()))!;
    expect(before, hasLength(1));
    await tester.ensureVisible(find.byKey(const ValueKey('pw-save-copy')));
    await tester.tap(find.byKey(const ValueKey('pw-save-copy')));
    await settle(tester, until: find.byKey(const ValueKey('pw-saved')), max: 120);
    expect(find.byKey(const ValueKey('pw-saved')), findsOneWidget);
    final after = (await tester.runAsync(() => repo.db.select(repo.db.snapshots).get()))!;
    expect(after, hasLength(2), reason: 'copia nueva; la anterior se queda');
    expect(after.any((s) => s.sha256 == before.single.sha256), isTrue);
    final done = (await tester.runAsync(() => WalkerStore(repo.folder).list()))!.walks.single.session;
    expect(done.status, WalkStatus.returned);
    final newCopy = after.firstWhere((s) => s.sha256 != before.single.sha256);
    expect(done.returnedSha256, newCopy.sha256);
    // Watts del save: 1 240 + 320 − 13 gastados.
    final saved = SaveEditor.open((await tester.runAsync(() => repo.snapshotBytes(newCopy)))!);
    expect(saved.pokewalker!.watts, 1240 + 320 - 13);
    expect(saved.pokewalker!.steps, 1000 + 6412);
    // Y la anterior, intacta.
    final original = await tester.runAsync(() => repo.snapshotBytes(before.single));
    expect(original, bytes);
    expect(tester.takeException(), isNull);
  });

  testWidgets('permiso denegado: mensaje claro, no se crea ningún paseo y el resto de la app sigue', (tester) async {
    await importSave(tester, hgssSave());
    final steps = FakeSteps(onRequest: StepAccess.denied);
    await pumpApp(tester, steps);
    await tester.tap(find.byKey(const ValueKey('pw-new')));
    await settle(tester, until: find.byKey(const ValueKey('pw-pokemon-card')));
    await tester.tap(find.byKey(const ValueKey('pw-start')));
    await settle(tester, until: find.byKey(const ValueKey('pw-perm-dialog')));
    await tester.tap(find.byKey(const ValueKey('pw-perm-continue')));
    await settle(tester, until: find.byKey(const ValueKey('pw-denied')));
    expect(find.byKey(const ValueKey('pw-denied')), findsOneWidget);
    expect(find.textContaining('El resto de PKArkTools sigue igual'), findsOneWidget);
    expect(await tester.runAsync(() => repo.folder.listFiles(ArcaLayout.pokewalkerDir)), isEmpty);
    // El Arca sigue como antes: la partida y sus copias.
    expect(await tester.runAsync(() => repo.db.select(repo.db.snapshots).get()), hasLength(1));
    // Reintentar con el permiso ya concedido empieza el paseo.
    steps.onRequest = StepAccess.granted;
    await tester.tap(find.byKey(const ValueKey('pw-retry')));
    await settle(tester, until: find.byKey(const ValueKey('pw-steps')), max: 120);
    expect(find.byKey(const ValueKey('pw-steps')), findsOneWidget);
  });

  testWidgets('Arca de red: solo lectura, no se puede empezar un paseo ni se escribe nada', (tester) async {
    await importSave(tester, hgssSave());
    fs.volume = const VolumeInfo(fsType: 'smbfs', mountPoint: '/Volumes/NAS', source: '//nas/juegos');
    await pumpApp(tester, FakeSteps());
    expect(find.byKey(const ValueKey('pw-network-note')), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('pw-new'))).onPressed, isNull);
    final store = WalkerStore(repo.folder);
    expect(() => store.save(newSession(hgssSave())), throwsA(isA<ArcaReadOnlyException>()));
    expect(fs.files.keys.where((k) => k.contains('Pokewalker')), isEmpty);
  });

  testWidgets('entrega bloqueada si las cajas están llenas, con el motivo', (tester) async {
    final ed = SaveEditor.open(hgssSave());
    final filler = ed.get(const SlotRef.party(1))!;
    for (var b = 0; b < ed.boxCount; b++) {
      for (var i = 0; i < ed.boxSlotCount; i++) {
        ed.set(SlotRef.box(b, i), filler);
      }
    }
    final bytes = ed.build();
    final added = await importSave(tester, bytes);
    final s = newSession(bytes, steps: 500, key: added.save.identityKey);
    s.captures.add(
      WalkCapture(
        WalkerCapture.create(s.course.slots[4], s.trainer, now: DateTime(2026, 12, 1, 12), random: Random(1)),
        DateTime(2026, 12, 1, 12),
        4,
      ),
    );
    await tester.runAsync(() => WalkerStore(repo.folder).save(s));
    await pumpApp(tester, FakeSteps(state: StepAccess.granted), at: '/arca/paseo/ver/${s.id}/volver');
    await settle(tester, until: find.byKey(const ValueKey('pw-problem-noBoxSpace')), max: 150);
    expect(find.byKey(const ValueKey('pw-problem-noBoxSpace')), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('pw-save-copy'))).onPressed, isNull);
  });

  testWidgets('la lista del Paseo muestra el paseo en curso y el entregado', (tester) async {
    final bytes = hgssSave();
    await importSave(tester, bytes);
    final a = newSession(bytes, steps: 4000);
    final b = newSession(bytes, course: 1)
      ..status = WalkStatus.returned
      ..steps = 100;
    await tester.runAsync(() async {
      final store = WalkerStore(repo.folder);
      await store.save(a);
      await store.save(WalkSession.decode(b.encode().replaceFirst('"id": "${b.id}"', '"id": "${b.id}x"')));
    });
    await pumpApp(tester, FakeSteps(state: StepAccess.granted));
    expect(find.text('En curso'), findsOneWidget);
    expect(find.text('Entregado'), findsOneWidget);
    expect(find.textContaining('Prado Tranquilo'), findsWidgets);
  });

  // Sin desbordes (ni excepciones de layout) en cada pantalla a 320, 360 y 1280 de ancho.
  for (final size in const [Size(320, 640), Size(360, 740), Size(1280, 800)]) {
    for (final page in const ['lista', 'nuevo', 'paseo', 'entrega', 'radar', 'objetos']) {
      testWidgets('sin desbordes a ${size.width.toInt()}×${size.height.toInt()}: $page', (tester) async {
        final bytes = hgssSave();
        final added = await importSave(tester, bytes);
        final s = newSession(bytes, steps: 9000, key: added.save.identityKey);
        s.captures.add(
          WalkCapture(
            WalkerCapture.create(s.course.slots[4], s.trainer, now: DateTime(2026, 12, 1, 12), random: Random(1)),
            DateTime(2026, 12, 1, 12),
            4,
          ),
        );
        s.items.addAll([150, 17]);
        await tester.runAsync(() => WalkerStore(repo.folder).save(s));
        final steps = FakeSteps(state: StepAccess.granted)..raw = 5;
        final at = switch (page) {
          'lista' => '/arca/paseo',
          'nuevo' => '/arca/paseo/nuevo',
          'entrega' => '/arca/paseo/ver/${s.id}/volver',
          _ => '/arca/paseo/ver/${s.id}',
        };
        await pumpApp(tester, steps, at: at, size: size, random: Random(3));
        await settle(tester, until: find.byKey(const ValueKey('pw-radar')), max: 80);
        expect(tester.takeException(), isNull, reason: '$at a ${size.width}');
        if (page == 'radar') {
          await tester.ensureVisible(find.byKey(const ValueKey('pw-radar')));
          await tester.tap(find.byKey(const ValueKey('pw-radar')));
          await settle(tester);
          expect(tester.takeException(), isNull);
          for (var i = 0; i < 4; i++) {
            await tester.tap(find.byKey(ValueKey('pw-bush-$i')));
            await settle(tester, max: 6);
            if (find.byKey(const ValueKey('pw-wild')).evaluate().isNotEmpty ||
                find.byKey(const ValueKey('pw-radar-missed')).evaluate().isNotEmpty) {
              break;
            }
          }
          expect(tester.takeException(), isNull);
        } else if (page == 'objetos') {
          await tester.ensureVisible(find.byKey(const ValueKey('pw-dowse')));
          await tester.tap(find.byKey(const ValueKey('pw-dowse')));
          await settle(tester);
          expect(find.byKey(const ValueKey('pw-dowse-hint')), findsOneWidget);
          await tester.tap(find.byKey(const ValueKey('pw-dig-0')));
          await settle(tester, max: 6);
          expect(tester.takeException(), isNull);
        }
      });
    }
  }

  test('el JSON del paseo en el Arca es legible y lleva el esquema', () async {
    final bytes = hgssSave();
    final s = newSession(bytes, steps: 123);
    final store = WalkerStore(ArcaFolder(MemoryFolderFs()));
    final saved = await store.save(s);
    expect(saved.path, startsWith('${ArcaLayout.pokewalkerDir}/'));
    final j = jsonDecode(utf8.decode(await store.folder.read(saved.path))) as Map<String, Object?>;
    expect(j['schema'], 'pkarktools-pokewalker');
    expect(j['status'], 'walking');
    expect((j['steps']! as Map)['counted'], 123);
    expect(j.keys, containsAll(['save', 'walker', 'course', 'picks', 'startedAt', 'captures', 'items']));
    // Se vuelve a leer igual y un archivo ajeno no la rompe.
    await store.folder.writeReplace('${ArcaLayout.pokewalkerDir}/roto.json', Uint8List.fromList(utf8.encode('{no es json')));
    final list = await store.list();
    expect(list.walks.single.session.id, s.id);
    expect(list.unreadable, ['${ArcaLayout.pokewalkerDir}/roto.json']);
    // Guardar otra vez no crea un archivo nuevo (mismo nombre) ni borra nada.
    await store.save(s..steps = 500, path: saved.path);
    expect((await store.folder.listFiles(ArcaLayout.pokewalkerDir)).length, 2);
  });

  test('Pokewalker/ no se indexa como partidas ni cuenta como archivo sin reconocer', () {
    expect(ArcaLayout.ignoreReason('Pokewalker/2026-12-01_100000_Rigo_ab.json'), IgnoreReason.appData);
  });
}
