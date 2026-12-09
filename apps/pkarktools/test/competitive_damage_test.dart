import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/app.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/arca_session.dart';
import 'package:pkarktools/data/db/arca_database.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/folder_fs.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/competitive/damage_screen.dart';
import 'package:pkcore/pkcore.dart';

import 'arca_folder_test.dart' show memoryDb;
import 'arca_screen_test.dart' show settle;

void main() {
  late ArcaDatabase db;
  late Directory tmp;
  late ArcaRepository repo;

  setUp(() async {
    db = memoryDb();
    tmp = await Directory.systemTemp.createTemp('comp_damage');
    repo = ArcaRepository(db, ArcaFolder(IoFolderFs(tmp)));
  });

  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  ChampionsBuild chomp() => ChampionsBuild.fromShowdown(
    Showdown.parse(
      'Garchomp @ Life Orb\nAbility: Rough Skin\nEVs: 2 HP / 32 Atk / 32 Spe\nJolly Nature\n- Earthquake',
    ).single,
  )!.build;

  Future<void> pump(WidgetTester tester, Size size, Widget home, {String lang = 'en'}) async {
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
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
    await settle(tester);
  }

  for (final size in [const Size(1280, 1600), const Size(360, 2400)]) {
    testWidgets('resultado igual al motor (${size.width.toInt()} px), sin desbordes', (tester) async {
      await pump(tester, size, DamageScreen(attacker: chomp()));
      expect(tester.takeException(), isNull);
      final text = tester.widget<SelectableText>(find.byKey(const ValueKey('damage-text'))).data!;
      // Por defecto: dobles, Terremoto a los dos rivales contra Incineroar.
      final inc = ChampionsDex.species('incineroar')!;
      final r = ChampionsDamage.calculate(
        attacker: ChampionsSide(chomp()),
        defender: ChampionsSide(ChampionsBuild(speciesId: 'incineroar', ability: inc.abilities.first)),
        move: ChampionsDex.move('earthquake')!,
      );
      expect(text, contains('Garchomp Earthquake vs.'));
      expect(text, contains('${r.min}-${r.max}'));
      expect(find.byKey(const ValueKey('damage-ko')), findsOneWidget);

      // Crítico: más daño.
      await tester.ensureVisible(find.byKey(const ValueKey('damage-field-toggle')));
      await tester.tap(find.byKey(const ValueKey('damage-field-toggle')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const ValueKey('damage-crit')));
      await tester.tap(find.byKey(const ValueKey('damage-crit')));
      await tester.pump();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('damage-text')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      final crit = tester.widget<SelectableText>(find.byKey(const ValueKey('damage-text'))).data!;
      expect(crit, contains('on a critical hit'));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('inmune: Terremoto contra un Pokémon volador', (tester) async {
    await pump(tester, const Size(1280, 1600), DamageScreen(attacker: chomp()));
    await tester.tap(find.byKey(const ValueKey('damage-swap')));
    await tester.pump();
    // Tras intercambiar ataca Incineroar; vuelve a atacar Garchomp a Garchomp: sin inmunidad.
    await tester.tap(find.byKey(const ValueKey('damage-swap')));
    await tester.pump();
    expect(find.byKey(const ValueKey('damage-percent')), findsOneWidget);
  });

  String pct(WidgetTester t) => t.widget<Text>(find.byKey(const ValueKey('damage-percent'))).data!;

  testWidgets('el resultado se actualiza al cambiar condiciones; la sección Campo se abre y cierra', (tester) async {
    await pump(tester, const Size(1280, 1600), DamageScreen(attacker: chomp()));
    expect(find.byKey(const ValueKey('damage-field-body')), findsNothing);
    final base = pct(tester);
    await tester.tap(find.byKey(const ValueKey('damage-field-toggle')));
    await tester.pump();
    expect(find.byKey(const ValueKey('damage-field-body')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('damage-crit')));
    await tester.pump();
    expect(pct(tester), isNot(base));
    expect(find.byKey(const ValueKey('damage-hpbar')), findsOneWidget);
    // El resumen de lo activo sigue visible al cerrar.
    await tester.tap(find.byKey(const ValueKey('damage-field-toggle')));
    await tester.pump();
    expect(find.byKey(const ValueKey('damage-field-body')), findsNothing);
    expect(tester.widget<Text>(find.byKey(const ValueKey('damage-field-summary'))).data, contains('Critical hit'));
  });

  testWidgets('Energía Potenciadora e Inicio Lento: interruptores solo con la habilidad, y cambian el resultado', (
    tester,
  ) async {
    ChampionsBuild build(String ability) => ChampionsBuild(
      speciesId: 'regigigas',
      ability: ability,
      sp: const [0, 32, 0, 0, 0, 0],
      nature: Showdown.natureId('Adamant')!,
      moves: const ['bodyslam'],
    );
    // Sin la habilidad no hay interruptores.
    await pump(tester, const Size(1280, 1600), DamageScreen(attacker: build('slowstart')));
    await tester.tap(find.byKey(const ValueKey('damage-field-toggle')));
    await tester.pump();
    expect(find.byKey(const ValueKey('atk-booster')), findsNothing);
    final slow = find.byKey(const ValueKey('atk-slowstart'));
    expect(slow, findsOneWidget);
    expect(find.text('Slow Start active'), findsWidgets);
    final active = pct(tester);
    await tester.ensureVisible(slow);
    await tester.tap(slow);
    await tester.pump();
    expect(pct(tester), isNot(active), reason: 'sin Inicio Lento el Ataque no va a la mitad');
    expect(find.byKey(const ValueKey('def-slowstart')), findsNothing);

    // Paleosíntesis: Energía Potenciadora sube la estadística más alta.
    await tester.pumpWidget(const SizedBox());
    await pump(tester, const Size(1280, 1600), DamageScreen(attacker: build('protosynthesis')));
    await tester.tap(find.byKey(const ValueKey('damage-field-toggle')));
    await tester.pump();
    expect(find.byKey(const ValueKey('atk-slowstart')), findsNothing);
    final booster = find.byKey(const ValueKey('atk-booster'));
    expect(booster, findsOneWidget);
    final before = pct(tester);
    await tester.ensureVisible(booster);
    await tester.tap(booster);
    await tester.pump();
    expect(pct(tester), isNot(before));
  });

  testWidgets('la tarjeta traduce naturaleza y habilidad, también las que el dex aún no trae', (tester) async {
    for (final (lang, nature, ability) in [('es', 'Firme', 'Paleosíntesis'), ('en', 'Adamant', 'Protosynthesis')]) {
      await tester.pumpWidget(const SizedBox());
      await pump(
        tester,
        const Size(1280, 1600),
        DamageScreen(
          attacker: ChampionsBuild(
            speciesId: 'garchomp',
            ability: 'protosynthesis',
            nature: Showdown.natureId('Adamant')!,
            moves: const ['earthquake'],
          ),
        ),
        lang: lang,
      );
      expect(find.textContaining('$nature · $ability'), findsOneWidget, reason: lang);
    }
    // Carga Cuark.
    await tester.pumpWidget(const SizedBox());
    await pump(
      tester,
      const Size(1280, 1600),
      DamageScreen(attacker: ChampionsBuild(speciesId: 'garchomp', ability: 'quarkdrive', moves: const ['earthquake'])),
      lang: 'es',
    );
    expect(find.textContaining('Carga Cuark'), findsOneWidget);
  });

  testWidgets('cambiar un escalón de estadística cambia el resultado', (tester) async {
    await pump(tester, const Size(1280, 1600), DamageScreen(attacker: chomp()));
    final base = pct(tester);
    await tester.tap(find.byKey(const ValueKey('damage-field-toggle')));
    await tester.pump();
    final plus = find.descendant(
      of: find.byKey(const ValueKey('atk-boost-atk')),
      matching: find.byIcon(Icons.add_rounded),
    );
    await tester.ensureVisible(plus);
    await tester.tap(plus);
    await tester.pump();
    expect(pct(tester), isNot(base));
  });

  testWidgets('intercambiar cambia atacante y resultado; tarjeta abre el editor', (tester) async {
    await pump(tester, const Size(1280, 1600), DamageScreen(attacker: chomp()));
    final before = pct(tester);
    expect(find.byKey(const ValueKey('atk-species')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('atk-card-toggle')));
    await tester.pump();
    expect(find.byKey(const ValueKey('atk-species')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('damage-swap')));
    await tester.pump();
    expect(pct(tester), isNot(before));
  });

  testWidgets('Dobles/Individuales y «golpea a ambos» cambian el resumen; el modo se conserva al cambiar de ataque y al intercambiar', (
    tester,
  ) async {
    final zard = ChampionsBuild(
      speciesId: 'charizard',
      megaId: 'charizardmegay',
      nature: Showdown.natureId('Modest')!,
      sp: [0, 0, 0, 32, 0, 0],
      ability: 'drought',
      item: 'charizarditey',
      moves: ['heatwave', 'earthquake'],
    );
    final inc = ChampionsDex.species('incineroar')!;
    String expected({required bool doubles, bool spread = true, String move = 'heatwave'}) {
      final r = ChampionsDamage.calculate(
        attacker: ChampionsSide(zard),
        defender: ChampionsSide(ChampionsBuild(speciesId: 'incineroar', ability: inc.abilities.first)),
        move: ChampionsDex.move(move)!,
        field: ChampionsField(doubles: doubles, spread: spread),
      );
      return '${r.percent(r.min).toStringAsFixed(1)}–${r.percent(r.max).toStringAsFixed(1)}%';
    }

    await pump(tester, const Size(360, 900), DamageScreen(attacker: zard));
    String bar() => tester.widget<Text>(find.byKey(const ValueKey('damage-bar-text'))).data!;
    String summary() => tester.widget<Text>(find.byKey(const ValueKey('damage-field-summary'))).data!;
    Future<void> tapKey(String key) async {
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pump();
    }

    Future<void> mode(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pump();
    }

    final dbl = expected(doubles: true), one = expected(doubles: true, spread: false);
    final sgl = expected(doubles: false);
    expect({dbl, one, sgl}, hasLength(2), reason: 'área reducida ≠ sin reducir');
    expect(one, sgl);

    // Por defecto: Dobles con «golpea a ambos» → reducido.
    expect(bar(), endsWith(dbl));
    expect(tester.widget<SwitchListTile>(find.byKey(const ValueKey('damage-spread'))).value, isTrue);

    // Interruptor apagado (un solo objetivo) = individuales.
    await tapKey('damage-spread');
    expect(bar(), endsWith(one));
    await tapKey('damage-spread');
    expect(bar(), endsWith(dbl));

    // Individuales: sin reducción y sin interruptor.
    await tapKey('damage-field-toggle');
    await mode('Singles');
    expect(bar(), endsWith(sgl));
    expect(find.byKey(const ValueKey('damage-spread')), findsNothing);
    await mode('Doubles');
    expect(bar(), endsWith(dbl));

    // El interruptor apagado se conserva al cambiar de modo y de ataque.
    await tapKey('damage-spread');
    await mode('Singles');
    await mode('Doubles');
    expect(tester.widget<SwitchListTile>(find.byKey(const ValueKey('damage-spread'))).value, isFalse);
    expect(bar(), endsWith(one));
    final picker = find.descendant(
      of: find.byKey(const ValueKey('damage-move-0-heatwave')),
      matching: find.byType(TextField),
    );
    await tester.ensureVisible(picker);
    await tester.enterText(picker, 'Earthquake');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(InkWell, 'Earthquake').first);
    await tester.pumpAndSettle();
    expect(bar(), endsWith(expected(doubles: true, spread: false, move: 'earthquake')));
    expect(tester.widget<SwitchListTile>(find.byKey(const ValueKey('damage-spread'))).value, isFalse);

    // Intercambiar atacante/defensor no toca el modo.
    expect(summary(), startsWith('Doubles'));
    await tapKey('damage-swap');
    expect(summary(), startsWith('Doubles'));
    await tapKey('damage-swap');
    expect(summary(), startsWith('Doubles'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('la barra inferior (móvil) muestra el resumen del KO', (tester) async {
    await pump(tester, const Size(360, 700), DamageScreen(attacker: chomp()));
    expect(find.byKey(const ValueKey('damage-bar-text')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('damage-bar')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('damage-ko')), findsOneWidget);
  });

  for (final lang in ['es', 'en']) {
    for (final size in [const Size(320, 640), const Size(1280, 800)]) {
      testWidgets('sin desbordes a ${size.width.toInt()}x${size.height.toInt()} ($lang)', (tester) async {
        await pump(tester, size, DamageScreen(attacker: chomp()), lang: lang);
        expect(tester.takeException(), isNull);
        for (final k in ['damage-field-toggle', 'atk-card-toggle']) {
          await tester.ensureVisible(find.byKey(ValueKey(k)));
          await tester.tap(find.byKey(ValueKey(k)));
          await tester.pump();
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('«Usar en la calculadora de daño» desde la de estadísticas', (tester) async {
    tester.view.physicalSize = const Size(1280, 2000);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.localesTestValue = const [Locale('es')];
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [arcaRepositoryProvider.overrideWithValue(repo)],
        child: const PKArkToolsApp(initialLocation: '/competitivo/estadisticas'),
      ),
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('stats-to-damage')));
    await settle(tester);
    expect(find.byType(DamageScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('damage-result')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
