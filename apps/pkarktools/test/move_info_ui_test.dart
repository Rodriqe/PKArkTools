import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/competitive/build_editor.dart';
import 'package:pkcore/pkcore.dart';

/// Información completa de los movimientos: Bullet Punch muestra «+1 prioridad».
void main() {
  Widget app(Widget body, String lang) => ProviderScope(
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: SingleChildScrollView(child: Padding(padding: const EdgeInsets.all(16), child: body))),
        ),
      );

  for (final size in [const Size(320, 640), const Size(1280, 800)]) {
    for (final (lang, prio) in [('en', '+1 priority'), ('es', '+1 prioridad')]) {
      testWidgets('MoveInfoLine ${size.width.toInt()} $lang', (t) async {
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(app(Column(children: [
          MoveInfoLine(ChampionsDex.move('bulletpunch')!),
          MoveInfoLine(ChampionsDex.move('earthquake')!),
        ]), lang));
        final descs = t.widgetList<Text>(find.byKey(const ValueKey('move-info-desc'))).toList();
        expect(descs.first.textSpan!.toPlainText(), contains(prio));
        expect(descs.last.textSpan!.toPlainText(), isNot(contains('priority')));
        expect(descs.last.textSpan!.toPlainText(), isNot(contains('prioridad')));
        expect(t.takeException(), isNull);
      });
    }
  }

  test('resumen del selector con prioridad y detalle completo', () {
    final m = ChampionsDex.move('bulletpunch')!;
    expect(moveSummary(m, false), contains('+1 priority'));
    expect(moveSummary(ChampionsDex.move('earthquake')!, false), isNot(contains('priority')));
    final d = moveDetail(m, false, DataLanguage.en);
    expect(d, allOf(contains('Accuracy 100%'), contains('PP '), contains('makes contact'), contains('single target')));
    expect(moveDetail(ChampionsDex.move('earthquake')!, true, DataLanguage.es), contains('varios objetivos'));
  });
}
