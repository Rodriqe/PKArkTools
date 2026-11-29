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
import 'package:pkarktools/ui/common/species_avatar.dart';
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

  Future<void> pump(WidgetTester tester, {Size size = const Size(900, 1400), String lang = 'es'}) async {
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
    // La lista construye solo lo visible: sube o baja hasta encontrarlo.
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
      // Lista con extensión estimada: arrastra hasta dejarlo a la vista.
      await tester.drag(find.byType(ListView).first, Offset(0, y > 60 ? -300 : 300));
      await tester.pump();
    }
    return f;
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.tap(await reveal(tester, key));
    await tester.pump();
  }

  String stat(WidgetTester tester, int i) => tester.widget<Text>(find.byKey(ValueKey('stats-stat-$i'))).data!;
  String text(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data!;

  testWidgets('Puntos: contador, botones y topes de 32 y 66', (tester) async {
    await pump(tester);
    // Garchomp sin puntos: PS 108+75, Ataque 130+20.
    expect(stat(tester, 0), '183');
    expect(stat(tester, 1), '150');
    expect(text(tester, 'stats-sp-total'), '0 / 66 · quedan 66');
    await tap(tester, 'stats-plus-1');
    expect(text(tester, 'stats-sp-1'), '1');
    expect(stat(tester, 1), '151');
    await tap(tester, 'stats-max-1');
    expect(text(tester, 'stats-sp-1'), '32');
    expect(stat(tester, 1), '182');
    expect(text(tester, 'stats-sp-total'), '32 / 66 · quedan 34');
    await tap(tester, 'stats-max-0');
    expect(text(tester, 'stats-sp-0'), '32');
    // Quedan 2: el botón máximo de Defensa ofrece solo 2 y + no pasa de ahí.
    expect(find.descendant(of: find.byKey(const ValueKey('stats-max-2')), matching: find.text('2')), findsOneWidget);
    await tap(tester, 'stats-max-2');
    expect(text(tester, 'stats-sp-total'), '66 / 66 · quedan 0');
    await tap(tester, 'stats-plus-3');
    expect(text(tester, 'stats-sp-3'), '0');
    await tap(tester, 'stats-minus-1');
    expect(text(tester, 'stats-sp-total'), '65 / 66 · quedan 1');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Naturaleza desde la tabla: ↑ verde, ↓ rojo, PS no se elige', (tester) async {
    await pump(tester);
    await tap(tester, 'stats-nature-tap-0');
    expect(find.byKey(const ValueKey('stats-nature-arrow-0')), findsNothing);
    await tap(tester, 'stats-nature-tap-5');
    // Vel ↑ (Garchomp: Ataque ≥ At. Esp. → baja At. Esp.).
    expect(find.byIcon(Icons.arrow_upward_rounded), findsOneWidget);
    expect(find.byIcon(Icons.arrow_downward_rounded), findsOneWidget);
    expect(stat(tester, 5), '134'); // (102 + 20) × 1,1
    expect(stat(tester, 3), '90'); // (80 + 20) × 0,9
    await tap(tester, 'stats-nature-tap-1');
    // Otro toque: ahora ↓ en Ataque.
    expect(stat(tester, 1), '135'); // 150 × 0,9
    expect(stat(tester, 5), '134');
    // Quitar el ↑ deja la naturaleza neutra.
    await tap(tester, 'stats-nature-tap-5');
    expect(stat(tester, 5), '122');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Presets: rápido, tanque, equilibrado y reiniciar', (tester) async {
    await pump(tester);
    await tap(tester, 'stats-preset-fast');
    expect(text(tester, 'stats-sp-1'), '32');
    expect(text(tester, 'stats-sp-5'), '32');
    expect(text(tester, 'stats-sp-total'), '66 / 66 · quedan 0');
    await tap(tester, 'stats-preset-tank');
    expect(text(tester, 'stats-sp-0'), '32');
    await tap(tester, 'stats-preset-balanced');
    expect(text(tester, 'stats-sp-total'), '66 / 66 · quedan 0');
    await tap(tester, 'stats-preset-reset');
    expect(text(tester, 'stats-sp-total'), '0 / 66 · quedan 66');
    expect(stat(tester, 5), '122');
  });

  testWidgets('Cabecera y modificadores: Pañuelo, Chaleco, etapas y Mega', (tester) async {
    await pump(tester);
    expect(find.byKey(const ValueKey('stats-bst')), findsOneWidget);
    expect(text(tester, 'stats-bst'), contains('600'));
    expect(text(tester, 'stats-speed-pct'), contains('%'));
    // Chaleco Asalto y Mineral Evolutivo no existen en Champions: no se ofrecen.
    expect(find.byKey(const ValueKey('stats-mod-vest')), findsNothing);
    expect(find.byKey(const ValueKey('stats-mod-eviolite')), findsNothing);
    await tap(tester, 'stats-mod-scarf');
    expect(text(tester, 'stats-eff-5'), '→ 183');
    await tap(tester, 'stats-stages');
    await tester.pumpAndSettle();
    await tap(tester, 'stats-stage-plus-1');
    expect(text(tester, 'stats-stage-1'), '+1');
    expect(text(tester, 'stats-eff-1'), '→ 225');
    // Mega.
    await tap(tester, 'stats-mega-garchompmega');
    expect(stat(tester, 1), '190'); // 170 + 20
    expect(tester.takeException(), isNull);
  });

  testWidgets('El icono pasa al de la Mega al activarla', (tester) async {
    await pump(tester);
    SpeciesAvatar head() => tester.widget<SpeciesAvatar>(find.byType(SpeciesAvatar).first);
    expect((head().species, head().form), (445, 0));
    await tap(tester, 'stats-mega-garchompmega');
    expect(head().species, 445);
    expect(head().form, isNot(0));
    await tap(tester, 'stats-mega-none');
    expect(head().form, 0);
  });

  testWidgets('Objetivos: Velocidad con resultado y aplicar el reparto', (tester) async {
    await pump(tester);
    await tap(tester, 'stats-add-target');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('stats-add-outspeed')));
    await tester.pumpAndSettle();
    // Rival Garchomp neutro con 32 (154): sin naturaleza no basta.
    expect(text(tester, 'stats-t0-result'), contains('No alcanza'));
    expect(text(tester, 'stats-t0-result'), contains('naturaleza'));
    await tap(tester, 'stats-nature-tap-5');
    expect(text(tester, 'stats-t0-result'), '19 puntos de Velocidad (155 frente a 154)');
    expect(text(tester, 'stats-summary-text'), 'Todo se cumple con 19 puntos (quedan 47).');
    await tap(tester, 'stats-apply');
    expect(text(tester, 'stats-sp-5'), '19');
    expect(stat(tester, 5), '155');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Objetivos combinados: aguantar y debilitar con puntos mínimos', (tester) async {
    await pump(tester);
    for (final k in ['survive', 'ko']) {
      await tap(tester, 'stats-add-target');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('stats-add-$k')));
      await tester.pumpAndSettle();
    }
    // Aguantar: el primer movimiento de daño del Garchomp rival (sin tocar nada).
    expect(text(tester, 'stats-t0-result'), anyOf(contains('PS'), contains('No alcanza')));
    expect(text(tester, 'stats-t1-result'), anyOf(contains('puntos de'), contains('No alcanza')));
    expect(find.byKey(const ValueKey('stats-summary')), findsOneWidget);
    await tap(tester, 'stats-t1-remove');
    expect(find.byKey(const ValueKey('stats-t1-result')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Comparar A/B y copiar en formato Showdown', (tester) async {
    await pump(tester);
    await tap(tester, 'stats-max-1');
    await tap(tester, 'stats-compare');
    expect(text(tester, 'stats-cmp-a-1'), '182');
    await tap(tester, 'stats-minus-1');
    expect(text(tester, 'stats-cmp-a-1'), '182');
    expect(text(tester, 'stats-cmp-b-1'), '181');
    await tap(tester, 'stats-compare-close');
    expect(find.byKey(const ValueKey('stats-compare-card')), findsNothing);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tap(tester, 'stats-copy');
    expect(copied, contains('Garchomp'));
    expect(copied, contains('31 Atk'));
  });

  testWidgets('Guardar en Mis equipos con sus objetivos', (tester) async {
    await pump(tester);
    await tap(tester, 'stats-add-target');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('stats-add-outspeed')));
    await tester.pumpAndSettle();
    await tap(tester, 'stats-save-team');
    await settle(tester, until: find.byKey(const ValueKey('stats-save-new')));
    await tester.tap(find.byKey(const ValueKey('stats-save-new')));
    await settle(tester, until: find.byType(SnackBar));
    final store = TeamStore(repo.folder);
    final teams = (await tester.runAsync(store.list))!;
    expect(teams.teams, hasLength(1));
    final m = teams.teams.single.team.members.single;
    expect(m.speciesId, 'garchomp');
    expect(m.targets.single['kind'], 'outspeed');
  });

  for (final (size, lang) in [
    (const Size(320, 640), 'es'),
    (const Size(320, 640), 'en'),
    (const Size(1280, 800), 'es'),
    (const Size(1280, 800), 'en'),
  ]) {
    testWidgets('Sin desbordes con los tres objetivos a ${size.width.toInt()}×${size.height.toInt()} ($lang)', (
      tester,
    ) async {
      await pump(tester, size: size, lang: lang);
      for (final k in ['outspeed', 'survive', 'ko']) {
        await tap(tester, 'stats-add-target');
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey('stats-add-$k')));
        await tester.pumpAndSettle();
      }
      await tap(tester, 'stats-compare');
      // Recorre toda la lista poco a poco para construir cada tarjeta.
      for (var i = 0; i < 80; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -240));
        await tester.pump();
      }
      await reveal(tester, 'stats-compare-card');
      await reveal(tester, 'stats-species');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Pegar de Showdown carga el set (con su Mega)', (tester) async {
    await pump(tester);
    await tap(tester, 'stats-from-showdown');
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('paste-showdown-text')),
      'Garchomp @ Garchompite\nAbility: Rough Skin\nEVs: 2 HP / 32 Atk / 32 Spe\nJolly Nature\n- Earthquake',
    );
    await tester.tap(find.byKey(const ValueKey('paste-showdown-ok')));
    await settle(tester);
    // Mega Garchomp: 108/170/115/120/95/92 → PS 185, Ataque 222, Vel 158.
    expect(stat(tester, 0), '185');
    expect(stat(tester, 1), '222');
    expect(stat(tester, 5), '158');
  });
}
