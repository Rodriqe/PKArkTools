import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/competitive/build_editor.dart';
import 'package:pkcore/pkcore.dart';

/// Descripción del objeto en el editor de miembros: vacía sin objeto, y sigue
/// al objeto elegido (también con la megapiedra al elegir la Mega).
void main() {
  testWidgets('sin objeto no hay descripción; la Mega pone su piedra y su texto', (t) async {
    t.view.physicalSize = const Size(1280, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final b = ChampionsBuild(speciesId: 'salamence', ability: 'intimidate', item: '', moves: ['dragondance']);
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: ChampionsBuildEditor(build: b, onChanged: () {}, keyPrefix: 'm'),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('m-item-desc')), findsNothing);
    await t.tap(find.byKey(const ValueKey('m-mega-salamencemega')));
    await t.pumpAndSettle();
    expect(b.item, 'salamencite');
    final text = (t.widget(find.byKey(const ValueKey('m-item-desc'))) as Text).data;
    expect(text, ChampionsDex.itemDesc('salamencite', DataLanguage.es));
    expect(text, contains('Salamence'));
    await t.tap(find.byKey(const ValueKey('m-mega-none')));
    await t.pumpAndSettle();
    expect(b.item, 'salamencite');
    expect(t.takeException(), isNull);
  });
}
