import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/competitive/build_editor.dart';
import 'package:pkarktools/ui/dex/dex_tile.dart' show TypeChip;
import 'package:pkcore/pkcore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  for (final size in [const Size(320, 640), const Size(1280, 800)]) {
    for (final lang in ['en', 'es']) {
      group('${size.width.toInt()}x${size.height.toInt()} $lang', () {
        Future<void> pump(WidgetTester tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final b = ChampionsBuild(
            speciesId: 'garchomp',
            ability: 'roughskin',
            item: 'yacheberry',
            moves: ['earthquake', 'swordsdance'],
          );
          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp(
                theme: AppTheme.dark(),
                locale: Locale(lang),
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
          );
          await tester.pumpAndSettle();
        }

        testWidgets('ability description and move category are visible, no overflow', (tester) async {
          await pump(tester);
          expect(tester.takeException(), isNull);
          final desc = tester.widget<Text>(find.byKey(const ValueKey('m-ability-desc')));
          expect(desc.data, isNotEmpty);
          expect(desc.data, ChampionsDex.abilityDesc('roughskin', lang == 'es' ? DataLanguage.es : DataLanguage.en));
          if (lang == 'es') expect(desc.data, isNot(ChampionsDex.ability('roughskin')!.shortDesc));
          final cat = lang == 'es' ? 'Físico · Pot. 100' : 'Physical · Power 100';
          expect(find.text(cat), findsOneWidget);
          expect(find.text(lang == 'es' ? 'Estado' : 'Status'), findsOneWidget);
          expect(
            find.descendant(of: find.byKey(const ValueKey('m-move-info-0')), matching: find.byType(TypeChip)),
            findsOneWidget,
          );
        });

        testWidgets('ability list shows descriptions', (tester) async {
          await pump(tester);
          await tester.tap(find.byKey(const ValueKey('m-ability-${'garchomp'}-roughskin')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byKey(const ValueKey('m-ability-opt-sandveil')), findsOneWidget);
          expect(find.byKey(const ValueKey('m-ability-opt-roughskin')), findsOneWidget);
        });

        testWidgets('move picker lists category/power and type; species picker shows types once', (tester) async {
          await pump(tester);
          await tester.tap(find.byKey(const ValueKey('m-move-2')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.textContaining(lang == 'es' ? 'Físico' : 'Physical'), findsWidgets);
          expect(find.byType(TypeChip), findsWidgets);
          await tester.tap(find.byKey(const ValueKey('m-species')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          // La especie aparece una sola vez en la lista (antes, nombre + nombre inglés).
          expect(find.byWidgetPredicate((w) => w is Text && w.data == 'Garchomp'), findsOneWidget);
          expect(find.byType(TypeChip), findsWidgets);
        });
      });
    }
  }
}
