import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/competitive/build_editor.dart';
import 'package:pkcore/pkcore.dart';

/// Las etiquetas flotantes de los campos del editor de miembros (dentro del
/// ExpansionTile de «Mis equipos», que recorta a su contenido) no se cortan.
void main() {
  for (final size in [const Size(320, 640), const Size(1280, 800)]) {
    for (final lang in ['en', 'es']) {
      testWidgets('etiquetas completas ${size.width.toInt()} $lang', (t) async {
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final b = ChampionsBuild(speciesId: 'lucario', ability: 'justified', item: '', moves: ['bulletpunch']);
        await t.pumpWidget(ProviderScope(
          child: MaterialApp(
            theme: AppTheme.dark(),
            locale: Locale(lang),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: Card(
                  child: ExpansionTile(
                    initiallyExpanded: true,
                    title: const Text('Lucario'),
                    childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    children: [ChampionsBuildEditor(build: b, onChanged: () {}, keyPrefix: 'm')],
                  ),
                ),
              ),
            ),
          ),
        ));
        await t.pumpAndSettle();
        final l10n = await AppLocalizations.delegate.load(Locale(lang));
        final editor = t.getRect(find.byType(ChampionsBuildEditor));
        for (final label in [l10n.compSpecies, l10n.toolsNature, l10n.toolsAbility]) {
          final r = t.getRect(find.text(label).first);
          expect(r.top, greaterThanOrEqualTo(editor.top), reason: '$label cortada por arriba');
        }
        expect(t.takeException(), isNull);
      });
    }
  }
}
