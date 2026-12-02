import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/competitive/build_editor.dart';
import 'package:pkcore/pkcore.dart';

/// El editor de miembros muestra qué hace el objeto elegido, sin desbordes.
void main() {
  for (final size in [const Size(320, 640), const Size(1280, 800)]) {
    for (final lang in ['en', 'es']) {
      testWidgets('descripción del objeto ${size.width.toInt()} $lang', (t) async {
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final b = ChampionsBuild(speciesId: 'lucario', ability: 'justified', item: 'lucarionite', moves: ['bulletpunch']);
        await t.pumpWidget(ProviderScope(
          child: MaterialApp(
            theme: AppTheme.dark(),
            locale: Locale(lang),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: ChampionsBuildEditor(build: b, onChanged: () {}, keyPrefix: 'm'),
              ),
            ),
          ),
        ));
        await t.pumpAndSettle();
        final dl = lang == 'es' ? DataLanguage.es : DataLanguage.en;
        final shown = t.widget<Text>(find.byKey(const ValueKey('m-item-desc'))).data;
        expect(shown, ChampionsDex.itemDesc('lucarionite', dl));
        expect(shown, isNotEmpty);
        // El selector lista también la descripción de cada objeto.
        await t.enterText(find.byKey(const ValueKey('m-item')), ChampionsDex.itemName('leftovers', dl));
        await t.pumpAndSettle();
        expect(find.text(ChampionsDex.itemDesc('leftovers', dl), skipOffstage: false), findsWidgets);
        expect(t.takeException(), isNull);
      });
    }
  }
}
