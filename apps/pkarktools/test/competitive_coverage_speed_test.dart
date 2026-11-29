import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/arca_session.dart';
import 'package:pkarktools/data/db/arca_database.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/folder_fs.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/competitive/speed_screen.dart';
import 'package:pkarktools/ui/competitive/team_coverage_screen.dart';
import 'package:pkcore/pkcore.dart';

import 'arca_folder_test.dart' show memoryDb;

Future<void> toTop(WidgetTester tester) async {
  tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position
      .jumpTo(0);
  await tester.pump();
}

void main() {
  late ArcaDatabase db;
  late Directory tmp;
  late ArcaRepository repo;

  setUp(() async {
    db = memoryDb();
    tmp = await Directory.systemTemp.createTemp('comp_cov');
    repo = ArcaRepository(db, ArcaFolder(IoFolderFs(tmp)));
  });

  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  ChampionsTeam team() => ChampionsTeam(
    name: 'T',
    members: [
      ChampionsBuild(
        speciesId: 'garchomp',
        ability: 'roughskin',
        moves: ['earthquake', 'swordsdance'],
      ),
      ChampionsBuild(
        speciesId: 'rotomwash',
        ability: 'levitate',
        moves: ['hydropump', 'voltswitch'],
      ),
      ChampionsBuild(
        speciesId: 'skarmory',
        ability: 'sturdy',
        moves: ['bravebird'],
      ),
    ],
  );

  Future<void> pump(
    WidgetTester tester,
    Size size,
    String lang,
    Widget home,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [arcaRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  for (final size in [const Size(320, 640), const Size(1280, 800)]) {
    for (final lang in ['es', 'en']) {
      final tag = '${size.width.toInt()}x${size.height.toInt()} $lang';

      testWidgets('coverage $tag', (tester) async {
        await pump(tester, size, lang, TeamCoverageScreen(team: team()));
        expect(tester.takeException(), isNull);
        expect(
          find.byKey(const ValueKey('coverage-cell-Ice-0')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('coverage-cell-Ice-0')),
            matching: find.text('×4'),
          ),
          findsOneWidget,
        );
        // Rotom-Wash con Levitación: Tierra → 0*.
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('coverage-cell-Ground-1')),
            matching: find.text('0*'),
          ),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('coverage-summary')),
          600,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('coverage empty $tag', (tester) async {
        await pump(
          tester,
          size,
          lang,
          TeamCoverageScreen(team: ChampionsTeam(name: 'E')),
        );
        expect(find.byKey(const ValueKey('coverage-empty')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('speed $tag', (tester) async {
        await pump(tester, size, lang, const SpeedScreen());
        expect(tester.takeException(), isNull);
        // Elegir una fila: aparece la tarjeta y los grupos.
        final first = ChampionsSpeed.sorted(ChampionsSpeed.entries()).first;
        await tester.scrollUntilVisible(
          find.byKey(ValueKey('speed-row-${first.species.id}')),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.byKey(const ValueKey('speed-list-title')), findsOneWidget);
        await tester.tap(find.byKey(ValueKey('speed-row-${first.species.id}')));
        await tester.pump();
        await toTop(tester);
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('speed-selected')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.byKey(const ValueKey('speed-selected')), findsOneWidget);
        expect(
          tester
              .widget<Text>(find.byKey(const ValueKey('speed-selected-value')))
              .data,
          '${first.max}',
        );
        await toTop(tester);
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('speed-scarf')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(const ValueKey('speed-scarf')));
        await tester.pump();
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('speed-selected')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          tester
              .widget<Text>(find.byKey(const ValueKey('speed-selected-value')))
              .data,
          '${ChampionsSpeed.modify(first.max, scarf: true)}',
        );
        await toTop(tester);
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('speed-trickroom')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(const ValueKey('speed-trickroom')));
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
