import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/app.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/db/arca_database.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/folder_fs.dart';
import 'package:pkarktools/providers.dart';
import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'arca_screen_test.dart' show settle;

/// Tiempos de fotograma (2.8): construir + maquetar + pintar un fotograma (lo que cuesta `pump`) y, como aproximación del
/// trabajo de rasterizado, lo que tarda `toImage` de la pantalla entera. Se mide en la pantalla de cajas (cambiar de caja) y
/// al cambiar de sección. `flutter test` no usa la GPU: los números sirven para comparar antes y después, no como milisegundos
/// de un teléfono.
///
///   flutter test test/perf_frames_test.dart --dart-define=PERF_LABEL=despues --dart-define=PERF_OUT=../../.scratch/perf_despues.txt
const _label = String.fromEnvironment('PERF_LABEL');
const _out = String.fromEnvironment('PERF_OUT');
const _reduced = bool.fromEnvironment('PERF_REDUCED');

class _Stats {
  final build = <double>[];
  final raster = <double>[];
  static String fmt(List<double> v) {
    if (v.isEmpty) return 'sin datos';
    final s = [...v]..sort();
    final avg = v.reduce((a, b) => a + b) / v.length;
    final p95 = s[(s.length * 0.95).floor().clamp(0, s.length - 1)];
    return 'media ${avg.toStringAsFixed(2)} ms · p95 ${p95.toStringAsFixed(2)} ms · máx ${s.last.toStringAsFixed(2)} ms (${v.length} fotogramas)';
  }
}

void main() {
  testWidgets('tiempos de fotograma: cambiar de caja y de sección', skip: _label.isEmpty, timeout: const Timeout(Duration(minutes: 10)), (tester) async {
    final db = ArcaDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    final tmp = (await tester.runAsync(() => Directory.systemTemp.createTemp('perf')))!;
    final repo = ArcaRepository(db, ArcaFolder(IoFolderFs(tmp)));
    addTearDown(() => tester.runAsync(() async {
      await db.close();
      await tmp.delete(recursive: true);
    }));
    final ed = SaveEditor.open(SyntheticSaves.gen4(layout: Gen4Layout.pt, trainer: const SynthTrainer(name: 'DAWN', tid: 4242, sid: 31337)));
    // Cuatro cajas llenas y el equipo (con más, la importación en un isolate se atasca bajo `flutter test`).
    final legal = LivingDex.generate(ed, LivingDex.plan(ed), language: 2, random: Random(3), today: DateTime(2026, 12, 7)).pokemon;
    for (var i = 0; i < 6; i++) {
      ed.set(SlotRef.party(i), legal[i * 11]);
    }
    for (var i = 0; i < 120; i++) {
      ed.set(SlotRef.box(i ~/ 30, i % 30), legal[100 + i]);
    }
    await tester.runAsync(() => repo.importBytes(ed.build(), fileName: 'Platino.sav', origin: ImportOrigin.demo));
    tester.view.physicalSize = const Size(360 * 2, 800 * 2);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.localesTestValue = const [Locale('es')];
    if (_reduced) {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    }
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final boundary = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(
      key: boundary,
      child: ProviderScope(overrides: [arcaRepositoryProvider.overrideWithValue(repo)], child: const PKArkToolsApp()),
    ));
    await settle(tester);
    await tester.tap(find.text('DAWN').first);
    await settle(tester, until: find.text('Equipo'));

    // Un fotograma: lo que cuesta construir/maquetar/pintar y, aparte, rasterizar la pantalla.
    Future<void> frames(_Stats st, int n, {Duration step = const Duration(milliseconds: 24)}) async {
      for (var i = 0; i < n; i++) {
        final sw = Stopwatch()..start();
        await tester.pump(step);
        sw.stop();
        st.build.add(sw.elapsedMicroseconds / 1000);
        final ro = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final r = Stopwatch()..start();
        final img = await tester.runAsync(() => ro.toImage(pixelRatio: 1));
        r.stop();
        img?.dispose();
        st.raster.add(r.elapsedMicroseconds / 1000);
      }
    }

    // ---- cajas: llegar a la sección Cajas y cambiar de caja con la flecha, 8 veces
    final pokemon = find.text('Cajas');
    if (pokemon.evaluate().isNotEmpty) {
      await tester.ensureVisible(pokemon.first);
      await tester.tap(pokemon.first);
      await settle(tester);
    }
    final next = find.byTooltip('Caja siguiente');
    final boxes = _Stats();
    for (var i = 0; i < 3 && next.evaluate().isNotEmpty; i++) {
      await tester.ensureVisible(next.first);
      await tester.pump();
      await tester.tap(next.first);
      await frames(boxes, 14);
    }

    // ---- secciones: Arca → Dex → Combate → Arca → Ajustes, dos vueltas
    final sections = _Stats();
    final go = find.byType(NavigationBar);
    for (var round = 0; round < 1 && go.evaluate().isNotEmpty; round++) {
      for (final label in ['Dex', 'Combate', 'Arca', 'Ajustes']) {
        await tester.tap(find.descendant(of: go, matching: find.text(label)).first);
        await frames(sections, 14);
      }
    }
    final text = 'PERF $_label\n  cajas (cambiar de caja): construir/maquetar/pintar ${_Stats.fmt(boxes.build)}\n'
        '  cajas: rasterizar (toImage) ${_Stats.fmt(boxes.raster)}\n'
        '  secciones (cambiar de sección): construir/maquetar/pintar ${_Stats.fmt(sections.build)}\n'
        '  secciones: rasterizar (toImage) ${_Stats.fmt(sections.raster)}\n';
    // ignore: avoid_print
    print(text);
    if (_out.isNotEmpty) File(_out).writeAsStringSync(text);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
