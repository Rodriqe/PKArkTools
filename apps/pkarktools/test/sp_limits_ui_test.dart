import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/competitive/build_editor.dart';
import 'package:pkcore/pkcore.dart';

/// Editor de miembros (equipos y calculadora de daño): 32 por estadística y
/// 66 en total, con el restante a la vista y un aviso al recortar.
void main() {
  for (final lang in ['en', 'es']) {
    testWidgets('límites de puntos en el editor ($lang)', (t) async {
      t.view.physicalSize = const Size(900, 1400);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final b = ChampionsBuild(speciesId: 'garchomp', ability: 'roughskin');
      await t.pumpWidget(ProviderScope(
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(child: ChampionsBuildEditor(build: b, onChanged: () {}, keyPrefix: 'm')),
          ),
        ),
      ));
      await t.pumpAndSettle();
      final l10n = await AppLocalizations.delegate.load(Locale(lang));
      Future<void> type(int i, String v) async {
        await t.ensureVisible(find.byKey(ValueKey('m-sp-$i')));
        await t.enterText(find.byKey(ValueKey('m-sp-$i')), v);
        await t.pumpAndSettle();
      }

      Finder capped() => find.byKey(const ValueKey('m-sp-capped'));
      await type(0, '32');
      expect(b.sp[0], 32);
      expect(capped(), findsNothing);
      await type(1, '40'); // más de 32
      expect(b.sp[1], 32);
      expect(capped(), findsOneWidget);
      expect(find.text(l10n.compSpCapped), findsOneWidget);
      await type(2, '9'); // solo quedan 2 de los 66
      expect(b.sp, [32, 32, 2, 0, 0, 0]);
      expect(find.textContaining(l10n.compSpLeft(0)), findsOneWidget);
      await type(3, '1');
      expect(b.sp[3], 0);
      await type(0, '31'); // libera uno
      expect(b.sp[0], 31);
      expect(capped(), findsNothing);
      await type(3, '1');
      expect(b.sp, [31, 32, 2, 1, 0, 0]);
      expect(b.sp.fold(0, (a, v) => a + v), 66);
      // El deslizador tampoco pasa del límite.
      await t.ensureVisible(find.byKey(const ValueKey('m-sp-slider-4')));
      await t.drag(find.byKey(const ValueKey('m-sp-slider-4')), const Offset(2000, 0));
      await t.pumpAndSettle();
      expect(b.sp[4], 0);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('un miembro cargado con puntos de más muestra el aviso', (t) async {
    final b = ChampionsBuild.fromJson({'species': 'garchomp', 'sp': [32, 32, 32, 32, 32, 32]});
    await t.pumpWidget(ProviderScope(
      child: MaterialApp(
        theme: AppTheme.dark(),
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(child: ChampionsBuildEditor(build: b, onChanged: () {}, keyPrefix: 'm')),
        ),
      ),
    ));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('m-sp-capped')), findsOneWidget);
  });
}
