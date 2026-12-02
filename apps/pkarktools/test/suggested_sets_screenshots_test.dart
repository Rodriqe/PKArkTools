import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/data/team_store.dart';
import 'package:pkarktools/data/update/champions_meta.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/competitive/teams_screen.dart';
import 'package:pkcore/pkcore.dart';

import 'suggested_sets_support.dart';

/// Capturas de «Sets sugeridos» y de la lista de equipo, offscreen y con las
/// fuentes reales: `.scratch/check/sets-preview-*.png`.
///
///   flutter test test/suggested_sets_screenshots_test.dart --dart-define=SHOTS_SETS=true
const _enabled = bool.fromEnvironment('SHOTS_SETS');
const _lang = String.fromEnvironment('SHOTS_SETS_LANG', defaultValue: 'es');
const _out = '../../.scratch/check';

ChampionsTeam _team() => ChampionsTeam(name: 'Equipo de ejemplo')
  ..members.addAll([
    buildOf(
      'Greninja @ Focus Sash\nAbility: Protean\nEVs: 2 HP / 32 SpA / 32 Spe\nTimid Nature\n- Hydro Pump\n- Dark Pulse\n- Ice Beam\n- Protect',
    ),
    buildOf(
      'Latios @ Life Orb\nAbility: Levitate\nEVs: 2 HP / 32 SpA / 32 Spe\nTimid Nature\n- Draco Meteor\n- Psychic\n- Aura Sphere\n- Protect',
    ),
    buildOf(
      'Garchomp @ Garchompite\nAbility: Rough Skin\nEVs: 2 HP / 32 Atk / 32 Spe\nJolly Nature\n- Earthquake\n- Dragon Claw\n- Rock Slide\n- Protect',
    ),
    buildOf(
      'Ceruledge @ Sitrus Berry\nAbility: Flash Fire\nEVs: 20 HP / 32 Atk / 14 Spe\nAdamant Nature\n- Bitter Blade\n- Shadow Sneak\n- Poltergeist\n- Protect',
    ),
  ]);

void main() {
  testWidgets('capturas de sets sugeridos', skip: !_enabled, timeout: const Timeout(Duration(minutes: 5)), (
    tester,
  ) async {
    await loadShotFonts();
    HttpOverrides.global = null;
    Directory(_out).createSync(recursive: true);
    addTearDown(tester.view.reset);
    final key = GlobalKey();

    Future<void> shot(String name) async {
      await tester.pumpAndSettle();
      final ro = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final png = await tester.runAsync(
        () async => (await ro.toImage(pixelRatio: 2)).toByteData(format: ui.ImageByteFormat.png),
      );
      File('$_out/sets-preview-$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    }

    Future<void> open(Size size, ChampionsTeam team, {bool dark = false}) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: ProviderScope(
            key: UniqueKey(),
            overrides: [championsMetaUpdaterProvider.overrideWithValue(metaUpdaterWith(setsMetaJson()))],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: dark ? AppTheme.dark() : AppTheme.light(),
              locale: const Locale(_lang),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: TeamEditorScreen(stored: StoredTeam(team, 'Competitive/Teams/x.json')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    for (final (tag, size) in [('360', const Size(360, 800)), ('1280', const Size(1280, 800))]) {
      await open(size, _team());
      await shot('teamlist-$tag');
    }

    final darkTeam = ChampionsTeam(name: 'Equipo de ejemplo')
      ..members.add(buildOf('Incineroar\nAbility: Intimidate\n- Fake Out'));
    await open(const Size(360, 800), darkTeam, dark: true);
    await tester.tap(find.byKey(const ValueKey('member-0-0')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('member0-sets-tile')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('member0-sets-tile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('member0-sets-tile')));
    await tester.pumpAndSettle();
    await Scrollable.ensureVisible(tester.element(find.byKey(const ValueKey('member0-sets-tile'))), alignment: 0.02);
    await shot('section-dark-360');

    for (final (tag, size) in [('360', const Size(360, 800)), ('1280', const Size(1280, 800))]) {
      // 1) Sección «Sets sugeridos» abierta en Sneasler.
      final team = ChampionsTeam(name: 'Equipo de ejemplo')
        ..members.add(buildOf('Sneasler\nAbility: Poison Touch\n- Close Combat'));
      await open(size, team);
      await tester.ensureVisible(find.byKey(const ValueKey('member0-sets-tile')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('member0-sets-tile')));
      await tester.pumpAndSettle();
      await Scrollable.ensureVisible(tester.element(find.byKey(const ValueKey('member0-sets-tile'))), alignment: 0.02);
      await shot('section-$tag');
      // 2) Tras aplicar el primer set.
      await tester.ensureVisible(find.byKey(const ValueKey('member0-sets-apply-0')));
      await tester.tap(find.byKey(const ValueKey('member0-sets-apply-0')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await Scrollable.ensureVisible(tester.element(find.byKey(const ValueKey('member0-sets-tile'))), alignment: 0.02);
      await shot('applied-$tag');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(minutes: 2));
    }
  });
}
