import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/app.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/db/arca_database.dart';
import 'package:pkarktools/data/collection/nuzlocke_store.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/arca_layout.dart';
import 'package:pkarktools/data/folder/folder_fs.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/providers.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/gametools/qr_screens.dart';
import 'package:pkarktools/ui/legalize/legalize_screen.dart' show legalizeInIsolate;
import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'arca_screen_test.dart' show settle;

/// Herramientas de juego (2.8): Guardería, RNG, Nuzlocke y dónde atrapar, eventos del mundo y QR.
void main() {
  late ArcaDatabase db;
  late Directory tmp;
  late ArcaRepository repo;
  final today = DateTime(2026, 12, 7);

  setUp(() async {
    legalizeInIsolate = false;
    qrUseCamera = false;
    db = ArcaDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    tmp = await Directory.systemTemp.createTemp('v28_ui');
    repo = ArcaRepository(db, ArcaFolder(IoFolderFs(tmp)));
  });

  tearDown(() async {
    legalizeInIsolate = true;
    qrUseCamera = true;
    await db.close();
    await tmp.delete(recursive: true);
  });

  Future<void> slowSettle(WidgetTester tester, Finder until, {int tries = 300}) async {
    for (var i = 0; i < tries && until.evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.localesTestValue = const [Locale('es')];
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(ProviderScope(overrides: [arcaRepositoryProvider.overrideWithValue(repo)], child: const PKArkToolsApp()));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
    await settle(tester);
  }

  Future<void> open(WidgetTester tester, Uint8List bytes, String name, String trainer) async {
    await tester.runAsync(() => repo.importBytes(bytes, fileName: name, origin: ImportOrigin.demo));
    await pumpApp(tester);
    await tester.tap(find.text(trainer));
    await settle(tester, until: find.text('Equipo'));
  }

  Future<void> tapTool(WidgetTester tester, String key) async {
    final f = find.byKey(ValueKey(key));
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
  }

  Uint8List platinum() {
    final ed = SaveEditor.open(SyntheticSaves.gen4(layout: Gen4Layout.pt, trainer: const SynthTrainer(name: 'DAWN', tid: 4242, sid: 31337)));
    final t = ed.readTrainer();
    final legal = LivingDex.generate(ed, LivingDex.plan(ed), language: 2, random: Random(4), today: today).pokemon;
    Pkm sp(int s) => legal.firstWhere((p) => p.species == s && p.form == 0);
    ed.set(const SlotRef.party(0), sp(25)); // Pikachu: sale de un huevo
    ed.set(const SlotRef.party(1), sp(132)); // Ditto
    ed.set(const SlotRef.party(2), sp(445)); // Garchomp
    // Capturas salvajes de la entrenadora en dos rutas (Nuzlocke): la segunda en la caja 3 («caídos»).
    final v = LivingDexDb.versionsOf(GameVersion.platinum).first;
    final wild = [for (final s in EncounterTables.forVersion(v)) if (s.kind == EncounterKind.wild && EncounterTables.hasLocationName(v, s.location)) s];
    final seen = <int>{};
    final picked = <EncounterSlot>[];
    for (final s in wild) {
      if (seen.add(s.location)) picked.add(s);
      if (picked.length == 2) break;
    }
    ed.set(const SlotRef.box(0, 0), PkmFactory.create(GameVersion.platinum, t, species: picked[0].species, level: picked[0].minLevel)..metLocation = picked[0].location..dataGame = GameVersion.platinum);
    ed.set(const SlotRef.box(2, 0), PkmFactory.create(GameVersion.platinum, t, species: picked[1].species, level: picked[1].minLevel)..metLocation = picked[1].location..dataGame = GameVersion.platinum);
    return ed.build();
  }

  testWidgets('Guardería: dos padres, huevo legal y ponerlo en el equipo', (tester) async {
    await open(tester, platinum(), 'Platino.sav', 'DAWN');
    await tapTool(tester, 'tool-daycare');
    await settle(tester, until: find.byKey(const ValueKey('day-make')));
    // Padre 1: Pikachu; padre 2: Ditto (los dos en el equipo, que es lo que abre el selector).
    await tester.tap(find.byKey(const ValueKey('day-parent-0')));
    await settle(tester, until: find.byKey(const ValueKey('gt-pick--1-0')));
    await tester.tap(find.byKey(const ValueKey('gt-pick--1-0')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('day-parent-1')));
    await settle(tester, until: find.byKey(const ValueKey('gt-pick--1-1')));
    await tester.tap(find.byKey(const ValueKey('gt-pick--1-1')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('day-make')));
    await slowSettle(tester, find.byKey(const ValueKey('day-egg')));
    expect(find.byKey(const ValueKey('day-egg')), findsOneWidget);
    expect(find.textContaining('Huevo de Pichu'), findsOneWidget);
    expect(find.text('✓ Legal'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('day-put-party')));
    await tester.tap(find.byKey(const ValueKey('day-put-party')));
    await settle(tester);
    expect(find.textContaining('Huevo añadido en Equipo'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6)); // el aviso se va
    await tester.pump(const Duration(seconds: 1));
    // «Eclosionar ahora» deja el Pokémon ya nacido en el hueco siguiente.
    await tester.ensureVisible(find.byKey(const ValueKey('day-hatch')));
    await tester.tap(find.byKey(const ValueKey('day-hatch')));
    await settle(tester);
    expect(find.textContaining('Pokémon eclosionado añadido'), findsOneWidget);
  });

  testWidgets('RNG: PID y método, naturaleza que se puede cambiar conservando el variocolor, y guardar copia', (tester) async {
    await open(tester, platinum(), 'Platino.sav', 'DAWN');
    await tester.tap(find.text('Pikachu'));
    await settle(tester, until: find.text('Editar Pokémon'));
    final btn = find.byKey(const ValueKey('rng-button'));
    await tester.ensureVisible(btn);
    await tester.tap(btn);
    await slowSettle(tester, find.byKey(const ValueKey('rng-nature-0')));
    expect(find.byKey(const ValueKey('rng-info')), findsOneWidget);
    expect(find.text('Huevo (el PID no sigue un método)'), findsOneWidget);
    // Una naturaleza posible distinta de la actual.
    final chips = [for (var n = 0; n < 25; n++) find.byKey(ValueKey('rng-nature-$n'))];
    final target = chips.firstWhere((f) => tester.widget<ChoiceChip>(f).onSelected != null);
    await tester.ensureVisible(target);
    await tester.tap(target);
    await settle(tester);
    expect(find.byKey(const ValueKey('rng-apply')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rng-apply')));
    await settle(tester, until: find.textContaining('Sin cambios'));
    final snaps = await tester.runAsync(() => repo.watchSnapshots(1).first);
    expect(snaps!.length, 2);
    expect(snaps.firstWhere((s) => s.origin == 'edit').note, contains('PID'));
  });

  testWidgets('Nuzlocke: primer encuentro por ruta, caja de caídos que se guarda en Nuzlocke/, y dónde atrapar', (tester) async {
    await tester.runAsync(() => repo.importBytes(platinum(), fileName: 'Platino.sav', origin: ImportOrigin.demo));
    // Una caja de caídos guardada antes (en otro momento) se vuelve a cargar al abrir la pantalla.
    final identity = (await tester.runAsync(() => repo.watchArca().first))!.first.slot.identityKey;
    await tester.runAsync(() => NuzlockeStore(repo.folder).save(identity, {2}));
    await pumpApp(tester);
    await tester.tap(find.text('DAWN'));
    await settle(tester, until: find.text('Equipo'));
    await tapTool(tester, 'tool-nuzlocke');
    await settle(tester, until: find.byKey(const ValueKey('nuz-box')));
    await slowSettle(tester, find.textContaining('1 caídos'), tries: 60);
    expect(find.textContaining('1 caídos'), findsOneWidget, reason: 'la caja guardada (Caja 3) cuenta como caídos');
    expect(find.textContaining('2 vivos'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nuz-box')));
    await settle(tester);
    await tester.tap(find.text('Ninguna').last);
    await settle(tester);
    expect(find.textContaining('3 vivos'), findsOneWidget, reason: 'las dos capturas y el Ditto del Jardín Trofeo');
    await tester.tap(find.byKey(const ValueKey('nuz-box')));
    await settle(tester);
    // La caja 3 (índice 2) pasa a ser la de caídos.
    await tester.tap(find.text('Caja 3').last);
    await settle(tester);
    expect(find.textContaining('2 vivos'), findsOneWidget);
    expect(find.textContaining('1 caídos'), findsOneWidget);
    final files = await tester.runAsync(() => repo.folder.listFiles(ArcaLayout.nuzlockeDir));
    expect(files, hasLength(1));
    // Dónde atrapar: buscar una especie y ver sus lugares.
    await tester.tap(find.text('Dónde atrapar'));
    await settle(tester, until: find.byKey(const ValueKey('catch-search')));
    await tester.enterText(find.byKey(const ValueKey('catch-search')), 'starly');
    await settle(tester, until: find.byKey(const ValueKey('catch-sp-396')));
    await tester.tap(find.byKey(const ValueKey('catch-sp-396')));
    await settle(tester);
    expect(find.textContaining('Salvaje'), findsWidgets);
    expect(find.textContaining('Nv.'), findsWidgets);
    expect(find.textContaining('#'), findsNothing, reason: 'ningún lugar sin nombre');
  });

  testWidgets('Eventos del mundo: Esmeralda, reloj y evento oficial aplicados al borrador', (tester) async {
    final raw = SyntheticSaves.gen3(trainer: const SynthTrainer(name: 'MAY', tid: 4242, sid: 31337));
    await open(tester, raw, 'Esmeralda.sav', 'MAY');
    await tapTool(tester, 'tool-world-events');
    await settle(tester, until: find.byKey(const ValueKey('wev-e-clock')));
    expect(find.byKey(const ValueKey('wev-e-kyogre')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('wev-apply-e-clock')));
    await settle(tester);
    expect(find.textContaining('Reloj interno: aplicado'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6)); // el aviso se va
    await tester.pump(const Duration(seconds: 1));
    final eon = find.byKey(const ValueKey('wev-apply-e-eon'));
    await tester.ensureVisible(eon);
    await tester.tap(eon);
    await settle(tester);
    expect(find.textContaining('Ticket Eón: aplicado'), findsOneWidget);
    // Los dos pasos al borrador: al volver a la partida hay cambios sin guardar.
    await tester.tap(find.byKey(const ValueKey('col-back')));
    await settle(tester);
    expect(find.textContaining('cambios sin guardar'), findsOneWidget);
  });

  testWidgets('QR: compartir un equipo dibuja un QR legible', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const text = 'Garchomp @ Leftovers\nAbility: Rough Skin\nJolly Nature\n- Earthquake\n- Outrage';
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      locale: const Locale('es'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
      home: const QrShareScreen(name: 'Lluvia', showdown: text, count: 1),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('qr-view')), findsOneWidget);
    expect(find.text('Compartir equipo'), findsOneWidget);
    expect(find.text('1 Pokémon · sets de Showdown'), findsOneWidget);
  });

  testWidgets('Crear desde un set: la pestaña QR (escanear)', (tester) async {
    await open(tester, platinum(), 'Platino.sav', 'DAWN');
    await tapTool(tester, 'tool-create-set');
    await settle(tester, until: find.byKey(const ValueKey('cs-text')));
    await tester.tap(find.text('QR'));
    await settle(tester, until: find.byKey(const ValueKey('cs-qr-scan')));
    expect(find.byKey(const ValueKey('cs-qr-scan')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cs-qr-scan')));
    await settle(tester, until: find.byKey(const ValueKey('qr-from-image')));
    expect(find.byKey(const ValueKey('qr-from-image')), findsOneWidget);
  });
}
