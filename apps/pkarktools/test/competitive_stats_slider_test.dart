import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/arca_session.dart';
import 'package:pkarktools/data/db/arca_database.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/folder_fs.dart';
import 'package:pkarktools/data/team_store.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/competitive/stats_screen.dart';

import 'arca_folder_test.dart' show memoryDb;
import 'arca_screen_test.dart' show settle;

void main() {
  late ArcaDatabase db;
  late Directory tmp;
  late ArcaRepository repo;

  setUp(() async {
    db = memoryDb();
    tmp = await Directory.systemTemp.createTemp('comp_stats');
    repo = ArcaRepository(db, ArcaFolder(IoFolderFs(tmp)));
  });

  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  Future<void> pump(WidgetTester tester, {Size size = const Size(900, 1800), String lang = 'es'}) async {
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
          home: const StatsScreen(),
        ),
      ),
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
    await settle(tester);
  }

  Future<Finder> reveal(WidgetTester tester, String key) async {
    final f = find.byKey(ValueKey(key));
    for (final d in [-300.0, 300.0]) {
      if (f.evaluate().isNotEmpty) break;
      try {
        await tester.scrollUntilVisible(f, d, scrollable: find.byType(Scrollable).first);
      } catch (_) {}
    }
    for (var i = 0; i < 12; i++) {
      await tester.ensureVisible(f);
      await tester.pump();
      final y = tester.getCenter(f).dy;
      if (y > 60 && y < tester.view.physicalSize.height - 8) break;
      await tester.drag(find.byType(ListView).first, Offset(0, y > 60 ? -300 : 300));
      await tester.pump();
    }
    return f;
  }

  String sp(WidgetTester tester, int i) => tester.widget<Text>(find.byKey(ValueKey('stats-sp-$i'))).data!;
  String total(WidgetTester tester) => tester.widget<Text>(find.byKey(const ValueKey('stats-sp-total'), skipOffstage: false)).data!;

  testWidgets('Deslizador: arrastrar reparte puntos y respeta 32 por estadística y 66 en total', (tester) async {
    await pump(tester);
    final s1 = await reveal(tester, 'stats-slider-1');
    await tester.drag(s1, const Offset(2000, 0));
    await tester.pump();
    expect(sp(tester, 1), '32');
    final s0 = await reveal(tester, 'stats-slider-0');
    await tester.drag(s0, const Offset(2000, 0));
    await tester.pump();
    expect(sp(tester, 0), '32');
    final s2 = await reveal(tester, 'stats-slider-2');
    await tester.drag(s2, const Offset(2000, 0));
    await tester.pump();
    // Solo quedaban 2 puntos: el deslizador se detiene ahí.
    expect(sp(tester, 2), '2');
    expect(total(tester), startsWith('66 / 66'));
    final s3 = await reveal(tester, 'stats-slider-3');
    await tester.drag(s3, const Offset(2000, 0));
    await tester.pump();
    expect(sp(tester, 3), '0');
    // Arrastrar al principio lo deja a 0 y libera puntos.
    await tester.drag(await reveal(tester, 'stats-slider-1'), const Offset(-2000, 0));
    await tester.pump();
    expect(sp(tester, 1), '0');
    expect(total(tester), startsWith('34 / 66'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Número editable: toque, validación y valor aplicado', (tester) async {
    await pump(tester);
    await tester.tap(await reveal(tester, 'stats-sp-tap-1'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('stats-sp-field')), '20');
    await tester.tap(find.byKey(const ValueKey('stats-sp-ok')));
    await tester.pumpAndSettle();
    expect(sp(tester, 1), '20');
    // 33 no vale: error y el diálogo sigue abierto.
    await tester.tap(await reveal(tester, 'stats-sp-tap-1'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('stats-sp-field')), '33');
    await tester.tap(find.byKey(const ValueKey('stats-sp-ok')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('stats-sp-field')), findsOneWidget);
    expect(find.text('Entre 0 y 32'), findsWidgets);
    await tester.enterText(find.byKey(const ValueKey('stats-sp-field')), '32');
    await tester.tap(find.byKey(const ValueKey('stats-sp-ok')));
    await tester.pumpAndSettle();
    expect(sp(tester, 1), '32');
    // Con 34 puntos usados, otra estadística admite como mucho 32 (quedan 34).
    await tester.tap(await reveal(tester, 'stats-sp-tap-0'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('stats-sp-field')), '32');
    await tester.tap(find.byKey(const ValueKey('stats-sp-ok')));
    await tester.pumpAndSettle();
    await tester.tap(await reveal(tester, 'stats-sp-tap-2'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('stats-sp-field')), '5');
    await tester.tap(find.byKey(const ValueKey('stats-sp-ok')));
    await tester.pumpAndSettle();
    expect(sp(tester, 2), '0'); // solo quedan 2
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Los botones +/− siguen y se ven con el deslizador', (tester) async {
    await pump(tester);
    await tester.tap(await reveal(tester, 'stats-plus-4'));
    await tester.pump();
    expect(sp(tester, 4), '1');
    expect(tester.widget<Slider>(find.byKey(const ValueKey('stats-slider-4'))).value, 1);
  });

  for (final size in [const Size(320, 640), const Size(1280, 800)]) {
    for (final lang in ['es', 'en']) {
      testWidgets('Sin desbordes con deslizadores ${size.width.toInt()}×${size.height.toInt()} $lang', (tester) async {
        await pump(tester, size: size, lang: lang);
        for (var i = 0; i < 6; i++) {
          await reveal(tester, 'stats-slider-$i');
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
