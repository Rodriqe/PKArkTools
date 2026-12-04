import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/data/team_store.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/competitive/build_editor.dart';
import 'package:pkarktools/ui/competitive/teams_screen.dart';
import 'package:pkcore/pkcore.dart';

import 'suggested_sets_support.dart';

/// Capturas de la habilidad de la Mega, offscreen y con las fuentes e iconos
/// reales: `.scratch/check/mega-ability-*.png`.
///
///   flutter test test/mega_ability_screenshots_test.dart --dart-define=SHOTS_MEGA=true
const _enabled = bool.fromEnvironment('SHOTS_MEGA');
const _lang = String.fromEnvironment('SHOTS_MEGA_LANG', defaultValue: 'es');
const _out = '../../.scratch/check';

ChampionsBuild _salamence() => buildOf(
  'Salamence @ Salamencite\nAbility: Intimidate\nEVs: 2 HP / 32 Atk / 32 Spe\nJolly Nature\n- Dragon Dance\n- Return\n- Earthquake\n- Protect',
);
ChampionsBuild _charizard() =>
    buildOf(
        'Charizard @ Charizardite X\nAbility: Blaze\nEVs: 2 HP / 32 Atk / 32 Spe\nJolly Nature\n- Dragon Claw\n- Flare Blitz\n- Roost\n- Protect',
      )
      ..megaId = 'charizardmegax';

void main() {
  testWidgets('capturas de la habilidad de la Mega', skip: !_enabled, timeout: const Timeout(Duration(minutes: 5)), (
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
      File('$_out/mega-ability-$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    }

    Future<void> open(Size size, Widget home) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: ProviderScope(
            key: UniqueKey(),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.dark(),
              locale: const Locale(_lang),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: home,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    for (final (tag, size) in [('1280', const Size(1280, 900)), ('360', const Size(360, 1200))]) {
      final a = _salamence()..megaId = 'salamencemega';
      final b = _charizard();
      await open(
        size,
        Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ChampionsBuildEditor(build: a, onChanged: () {}, keyPrefix: 'a'),
                const Divider(height: 32),
                ChampionsBuildEditor(build: b, onChanged: () {}, keyPrefix: 'b'),
              ],
            ),
          ),
        ),
      );
      await shot('editor-$tag');
    }

    final team = ChampionsTeam(name: 'Equipo de ejemplo')
      ..members.addAll([
        _salamence()..megaId = 'salamencemega',
        _charizard(),
        buildOf('Incineroar @ Sitrus Berry\nAbility: Intimidate\nCareful Nature\n- Fake Out\n- Flare Blitz'),
      ]);
    await open(const Size(360, 900), TeamEditorScreen(stored: StoredTeam(team, 'Competitive/Teams/x.json')));
    await shot('teamlist-360');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 2));
  });
}
