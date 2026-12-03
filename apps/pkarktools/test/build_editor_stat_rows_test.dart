import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/competitive/build_editor.dart';
import 'package:pkcore/pkcore.dart';

import 'suggested_sets_support.dart';

/// Filas de stats del editor de miembros: etiqueta, Base, slider, puntos y stat
/// final juntos, con ancho acotado en pantallas anchas. Capturas opcionales:
///   flutter test test/build_editor_stat_rows_test.dart --dart-define=SHOTS_STATROWS=true
const _shots = bool.fromEnvironment('SHOTS_STATROWS');
const _out = '../../.scratch/check';

void main() {
  for (final w in [1920, 1280, 360]) {
    testWidgets('filas de stats juntas y sin overflow a $w', (t) async {
      if (_shots) await loadShotFonts();
      t.view.physicalSize = Size(w.toDouble(), 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final key = GlobalKey();
      final b = ChampionsBuild(
        speciesId: 'salamence',
        megaId: 'salamencemega',
        ability: 'intimidate',
        item: 'salamencite',
        moves: ['dragondance'],
      );
      await t.pumpWidget(
        RepaintBoundary(
          key: key,
          child: ProviderScope(
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.dark(),
              locale: const Locale('es'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: ChampionsBuildEditor(build: b, onChanged: () {}, keyPrefix: 'm'),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      final editor = t.getRect(find.byType(ChampionsBuildEditor));
      for (var i = 0; i < 6; i++) {
        final row = t.getRect(find.byKey(ValueKey('m-sp-bg-$i')));
        final slider = t.getRect(find.byKey(ValueKey('m-sp-slider-$i')));
        final stat = t.getRect(find.byKey(ValueKey('m-stat-$i')));
        expect(row.width, lessThanOrEqualTo(760.1));
        expect(row.left, closeTo(editor.left, 1));
        expect(row.right, lessThanOrEqualTo(editor.right + 0.5));
        expect(stat.right, lessThanOrEqualTo(row.right));
        expect(slider.width, lessThan(560));
      }
      // Resaltado al enfocar el campo de puntos.
      Color? bg(int i) =>
          ((t.widget(find.byKey(ValueKey('m-sp-bg-$i'))) as Container).decoration as BoxDecoration).color;
      final before = bg(2);
      await t.tap(find.byKey(const ValueKey('m-sp-2')));
      await t.pump();
      expect(bg(2), isNot(before));
      expect(t.takeException(), isNull);
      if (_shots) {
        await t.ensureVisible(find.byKey(const ValueKey('m-sp-bg-0')));
        await t.pumpAndSettle();
        final ro = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final png = await t.runAsync(
          () async => (await ro.toImage(pixelRatio: 1)).toByteData(format: ui.ImageByteFormat.png),
        );
        Directory(_out).createSync(recursive: true);
        File('$_out/stat-rows-$w.png').writeAsBytesSync(png!.buffer.asUint8List());
      }
    });
  }
}
