import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/data/suggested_sets.dart';
import 'package:pkarktools/data/team_store.dart';
import 'package:pkarktools/data/update/champions_meta.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/l10n/app_localizations_en.dart';
import 'package:pkarktools/ui/competitive/suggested_sets.dart' show setLabels;
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/competitive/stats_screen.dart';
import 'package:pkarktools/ui/competitive/teams_screen.dart';
import 'package:pkcore/pkcore.dart';

import 'suggested_sets_support.dart';

void main() {
  group('datos', () {
    test('se leen los sets y se encuentran por especie', () {
      final m = ChampionsMeta.parse(setsMetaJson(tournaments: true));
      expect(m.isEmpty, isFalse);
      expect(m.setsFromTournaments, isTrue);
      expect(m.sets.length, 6);
      final sn = m.suggestionsFor(ChampionsBuild(speciesId: 'sneasler'))!;
      expect(sn.sets.first.item, 'White Herb');
      expect(sn.sets.first.sp, isNull);
      expect(sn.sets.first.teams, 27);
      expect(m.sets.firstWhere((s) => s.species == 'Greninja').sets.single.composite, isTrue);
      expect(m.suggestionsFor(ChampionsBuild(speciesId: 'pikachu')), isNull);
      // Con Mega activa también se encuentra.
      expect(m.suggestionsFor(ChampionsBuild(speciesId: 'garchomp', megaId: 'garchompmega')), isNotNull);
    });

    test('Smogon trae reparto de puntos; otra regulación se ignora', () {
      final m = ChampionsMeta.parse(setsMetaJson());
      expect(m.setsFromTournaments, isFalse);
      expect(m.sets.first.sets.first.sp, [32, 8, 12, 0, 12, 2]);
      expect(ChampionsMeta.parse(setsMetaJson(code: 'M-Z')).sets, isNotEmpty); // regulationCode lo filtra el updater
      expect(metaUpdaterWith(setsMetaJson(code: 'M-Z')), isNotNull);
    });
  });

  group('aplicar un set', () {
    test('rellena objeto, habilidad, naturaleza, movimientos y puntos', () {
      final b = ChampionsBuild(speciesId: 'sneasler', ability: 'poisontouch');
      final r = applySuggestedSet(
        b,
        const SuggestedSet(
          item: 'White Herb',
          ability: 'Unburden',
          nature: 'Adamant',
          moves: ['Close Combat', 'Dire Claw', 'Fake Out', 'Protect'],
          sp: [2, 32, 0, 0, 0, 32],
        ),
      );
      expect(r.complete, isTrue);
      expect((b.item, b.ability, b.nature), ('whiteherb', 'unburden', Showdown.natureId('Adamant')));
      expect(b.moves, ['closecombat', 'direclaw', 'fakeout', 'protect']);
      expect(b.sp, [2, 32, 0, 0, 0, 32]);
    });

    test('respeta los topes de 32 por estadística y 66 en total', () {
      final b = ChampionsBuild(speciesId: 'sneasler');
      final r = applySuggestedSet(b, const SuggestedSet(sp: [40, 32, 32, 0, 0, 5]));
      expect(r.applied, isTrue);
      expect(r.spClamped, isTrue);
      expect(b.sp.every((v) => v <= 32), isTrue);
      expect(b.sp.fold<int>(0, (a, v) => a + v), lessThanOrEqualTo(66));
    });

    test('sin reparto en el set conserva los puntos actuales', () {
      final b = ChampionsBuild(speciesId: 'sneasler', sp: [0, 32, 0, 0, 0, 32]);
      applySuggestedSet(b, const SuggestedSet(item: 'Focus Sash', moves: ['Fake Out']));
      expect(b.sp, [0, 32, 0, 0, 0, 32]);
      expect(b.item, 'focussash');
    });

    test('omite lo que el Pokémon no puede usar en Champions', () {
      final b = ChampionsBuild(speciesId: 'sneasler', ability: 'poisontouch', item: 'sitrusberry');
      final r = applySuggestedSet(
        b,
        const SuggestedSet(item: 'Not An Item', ability: 'Levitate', moves: ['Fake Out', 'Draco Meteor', 'Surf']),
      );
      expect(r.complete, isFalse);
      expect(r.itemSkipped, isTrue);
      expect(r.abilitySkipped, isTrue);
      expect(r.skippedMoves, greaterThanOrEqualTo(1));
      expect(b.item, 'sitrusberry');
      expect(b.ability, 'poisontouch');
      expect(b.moves, ['fakeout']);
      for (final m in b.moves) {
        expect(ChampionsDex.canLearn(b.species!, m), isTrue);
      }
    });

    test('un Pokémon no permitido no se toca', () {
      final banned = ChampionsDex.allSpecies.firstWhere(
        (s) => !s.isMega && s.key != null && !ChampionsFormat.isAllowed(s.key!.$1, s.key!.$2),
      );
      final b = ChampionsBuild(speciesId: banned.id, item: 'leftovers');
      final r = applySuggestedSet(b, const SuggestedSet(item: 'Focus Sash', sp: [32, 0, 0, 0, 0, 0]));
      expect(r.applied, isFalse);
      expect(b.item, 'leftovers');
      expect(b.sp, List.filled(6, 0));
    });

    test('la piedra Mega activa su Mega y otro objeto la quita', () {
      final b = ChampionsBuild(speciesId: 'garchomp');
      applySuggestedSet(b, const SuggestedSet(item: 'Garchompite'));
      expect(b.megaId, 'garchompmega');
      applySuggestedSet(b, const SuggestedSet(item: 'Life Orb'));
      expect(b.megaId, '');
    });
  });

  group('papel del set', () {
    SetRole role(String item, List<String> moves, {String nature = 'Hardy', List<int>? sp}) =>
        classifySet(SuggestedSet(item: item, nature: nature, moves: moves, sp: sp));

    test('cada etiqueta', () {
      expect(role('Choice Scarf', ['Close Combat']), SetRole.scarfSweeper);
      expect(role('Sitrus Berry', ['Trick Room', 'Fake Out'], sp: [32, 0, 0, 32, 0, 0]), SetRole.trickRoomSetter);
      expect(
        role('Sitrus Berry', ['Fake Out', 'Parting Shot', 'Flare Blitz', 'Knock Off'], nature: 'Careful'),
        SetRole.fakeOutSupport,
      );
      expect(
        role('Safety Goggles', ['Fake Out', 'Protect', 'Flare Blitz'], sp: [32, 10, 12, 0, 12, 0]),
        SetRole.fakeOutSupport,
      );
      expect(role('White Herb', ['Swords Dance', 'Close Combat'], sp: [2, 32, 0, 0, 0, 32]), SetRole.setupSweeper);
      expect(
        role('Life Orb', ['Draco Meteor', 'Psychic'], nature: 'Timid', sp: [2, 0, 0, 32, 0, 32]),
        SetRole.glassCannon,
      );
      expect(
        role('Leftovers', ['Will-O-Wisp', 'Recover', 'Knock Off'], nature: 'Bold', sp: [32, 0, 32, 0, 2, 0]),
        SetRole.bulkySupport,
      );
      expect(
        role('Assault Vest', ['Flare Blitz', 'Knock Off'], nature: 'Careful', sp: [32, 20, 10, 0, 4, 0]),
        SetRole.tank,
      );
      expect(role('', ['Tackle'], sp: [5, 10, 5, 10, 5, 10]), SetRole.balanced);
    });

    test('Sneasler con Sorpresa y Protección y máximo ataque no es de apoyo', () {
      expect(
        role('White Herb', ['Close Combat', 'Fake Out', 'Protect'], nature: 'Adamant', sp: [2, 32, 0, 0, 0, 32]),
        SetRole.glassCannon,
      );
    });

    test('sin reparto (torneos): por objeto, naturaleza y movimientos', () {
      expect(role('Focus Sash', ['Hydro Pump', 'Ice Beam', 'Protect'], nature: 'Timid'), SetRole.glassCannon);
      expect(
        role('Sitrus Berry', ['Flare Blitz', 'Will-O-Wisp', 'Parting Shot'], nature: 'Careful'),
        SetRole.bulkySupport,
      );
      expect(role('Rocky Helmet', ['Earthquake'], nature: 'Impish'), SetRole.tank);
    });

    test('dos sets con el mismo papel se distinguen en la etiqueta', () {
      final l10n = AppLocalizationsEn();
      const lang = DataLanguage.en;
      const a = SuggestedSet(item: 'Sitrus Berry', nature: 'Careful', moves: ['Fake Out', 'Flare Blitz']);
      const b = SuggestedSet(item: 'Assault Vest', nature: 'Careful', moves: ['Fake Out', 'Flare Blitz']);
      var l = setLabels(l10n, lang, [a, b]);
      expect(l[0], 'Fake Out support · Sitrus Berry');
      expect(l[1], 'Fake Out support · Assault Vest');
      // Mismo objeto: los distingue un movimiento.
      const c = SuggestedSet(item: 'Sitrus Berry', nature: 'Careful', moves: ['Fake Out', 'Parting Shot']);
      l = setLabels(l10n, lang, [a, c]);
      expect(l[0], 'Fake Out support · Flare Blitz');
      expect(l[1], 'Fake Out support · Parting Shot');
      // Mismo objeto y movimientos: la naturaleza.
      const d = SuggestedSet(item: 'Sitrus Berry', nature: 'Calm', moves: ['Fake Out', 'Flare Blitz']);
      l = setLabels(l10n, lang, [a, d]);
      expect(l[0], 'Fake Out support · Careful');
      expect(l[1], 'Fake Out support · Calm');
      // Idénticos: un número. Sets con papeles distintos no cambian.
      l = setLabels(l10n, lang, [a, a]);
      expect(l.toSet().length, 2);
      const e = SuggestedSet(item: 'Choice Scarf', moves: ['Close Combat']);
      l = setLabels(l10n, lang, [a, e]);
      expect(l, ['Fake Out support', 'Choice Scarf sweeper']);
      expect(
        setLabels(l10n, lang, [
          for (final s in [a, b, c, d, e]) s,
        ]).toSet().length,
        5,
      );
    });

    test('es determinista', () {
      const s = SuggestedSet(item: 'Life Orb', nature: 'Timid', moves: ['Psychic'], sp: [2, 0, 0, 32, 0, 32]);
      expect(classifySet(s), classifySet(s));
    });

    test('deshacer restaura el miembro', () {
      final b = ChampionsBuild(
        speciesId: 'sneasler',
        ability: 'poisontouch',
        item: 'sitrusberry',
        moves: ['fakeout'],
        sp: [1, 2, 3, 0, 0, 0],
      );
      final before = snapshotBuild(b);
      applySuggestedSet(
        b,
        const SuggestedSet(item: 'White Herb', nature: 'Adamant', moves: ['Close Combat'], sp: [2, 32, 0, 0, 0, 32]),
      );
      restoreBuild(b, before);
      expect(b.item, 'sitrusberry');
      expect(b.moves, ['fakeout']);
      expect(b.sp, [1, 2, 3, 0, 0, 0]);
    });
  });

  for (final lang in ['es', 'en']) {
    for (final w in [320.0, 1280.0]) {
      testWidgets('sets sugeridos en el editor de equipo ($lang, ${w.toInt()} px)', (t) async {
        t.view.physicalSize = Size(w, 900);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final l10n = await AppLocalizations.delegate.load(Locale(lang));
        final team = ChampionsTeam(name: 'T')
          ..members.addAll([
            buildOf('Sneasler\nAbility: Poison Touch\n- Close Combat'),
            buildOf('Pikachu\nAbility: Static\n- Surf'),
          ]);

        Future<void> pump(String? json) async {
          await t.pumpWidget(
            ProviderScope(
              key: UniqueKey(),
              overrides: [championsMetaUpdaterProvider.overrideWithValue(metaUpdaterWith(json))],
              child: MaterialApp(
                theme: AppTheme.dark(),
                locale: Locale(lang),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: TeamEditorScreen(stored: StoredTeam(team, 'Competitive/Teams/t.json')),
              ),
            ),
          );
          await t.pumpAndSettle();
        }

        Future<void> openMember(int i) async {
          await t.scrollUntilVisible(
            find.byKey(ValueKey('member-$i-0')),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await t.pumpAndSettle();
          await t.tap(find.byKey(ValueKey('member-$i-0')));
          await t.pumpAndSettle();
        }

        await pump(setsMetaJson());
        await openMember(0);
        await t.ensureVisible(find.byKey(const ValueKey('member0-sets-tile')));
        await t.pumpAndSettle();
        expect(find.text(l10n.setsTitle), findsOneWidget);
        await t.tap(find.byKey(const ValueKey('member0-sets-tile')));
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('member0-sets-card-0')), findsOneWidget);
        expect(find.byKey(const ValueKey('member0-sets-card-1')), findsOneWidget);
        expect(find.textContaining('Smogon 2026-12'), findsWidgets);
        await t.ensureVisible(find.byKey(const ValueKey('member0-sets-apply-1')));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const ValueKey('member0-sets-apply-1')));
        await t.pumpAndSettle();
        expect(team.members[0].item, 'focussash');
        expect(team.members[0].ability, 'poisontouch');
        expect(team.members[0].sp, [0, 32, 2, 0, 0, 32]);
        expect(find.text(l10n.setsApplied), findsOneWidget);
        // Los botones llevan la etiqueta de papel y el uso; Deshacer lo revierte.
        expect(find.textContaining(l10n.setsRoleGlass), findsNWidgets(2));
        final labels = [for (final w in t.widgetList<Text>(find.byKey(const ValueKey('set-role')))) w.data];
        expect(labels.toSet().length, 2); // no se leen igual
        expect(find.text(l10n.setsUsagePct('23')), findsOneWidget);
        await t.tap(find.text(l10n.setsUndo));
        await t.pumpAndSettle();
        expect(team.members[0].item, '');
        expect(team.members[0].sp, List.filled(6, 0));
        await t.ensureVisible(find.byKey(const ValueKey('member0-sets-apply-1')));
        await t.tap(find.byKey(const ValueKey('member0-sets-apply-1')));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);

        // Pokémon sin datos: la nota en vez de los sets.
        await openMember(1);
        await t.ensureVisible(find.byKey(const ValueKey('member1-sets-tile')));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const ValueKey('member1-sets-tile')));
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('member1-sets-empty')), findsOneWidget);
        expect(find.text(l10n.setsNoneForMon(ChampionsFormat.regulation.code)), findsOneWidget);
        expect(t.takeException(), isNull);

        // Sin datos de la regulación todavía.
        await pump(null);
        await openMember(0);
        await t.ensureVisible(find.byKey(const ValueKey('member0-sets-tile')));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const ValueKey('member0-sets-tile')));
        await t.pumpAndSettle();
        expect(find.text(l10n.setsNoData(ChampionsFormat.regulation.code)), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('fila del equipo con objeto, habilidad, naturaleza y movimientos ($lang, ${w.toInt()} px)', (
        t,
      ) async {
        t.view.physicalSize = Size(w, 900);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final team = ChampionsTeam(name: 'T')
          ..members.addAll([
            buildOf(
              'Garchomp @ Garchompite\nAbility: Rough Skin\nJolly Nature\n- Earthquake\n- Dragon Claw\n- Rock Slide\n- Protect',
            ),
            buildOf(
              'Latios @ Life Orb\nAbility: Levitate\nTimid Nature\n- Draco Meteor\n- Psychic\n- Aura Sphere\n- Protect',
            ),
          ]);
        await t.pumpWidget(
          ProviderScope(
            overrides: [championsMetaUpdaterProvider.overrideWithValue(metaUpdaterWith(null))],
            child: MaterialApp(
              theme: AppTheme.dark(),
              locale: Locale(lang),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: TeamEditorScreen(stored: StoredTeam(team, 'Competitive/Teams/t.json')),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('member-item')), findsNWidgets(2));
        expect(find.byKey(const ValueKey('member-ability')), findsNWidgets(2));
        expect(find.byKey(const ValueKey('member-nature')), findsNWidgets(2));
        expect(find.text(lang == 'es' ? 'Terremoto' : 'Earthquake'), findsOneWidget);
        expect(find.text(lang == 'es' ? 'Protección' : 'Protect'), findsNWidgets(2));
        expect(find.byKey(const ValueKey('member-move')), findsNWidgets(8));
        expect(t.takeException(), isNull);
      });
    }
  }

  testWidgets('calculadora de estadísticas: «Cargar set sugerido»', (t) async {
    t.view.physicalSize = const Size(1280, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final container = ProviderContainer(
      overrides: [championsMetaUpdaterProvider.overrideWithValue(metaUpdaterWith(setsMetaJson()))],
    );
    addTearDown(container.dispose);
    container.read(statsSeedProvider.notifier).set(buildOf('Sneasler\nAbility: Poison Touch\n- Close Combat'));
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const StatsScreen(),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('stats-suggested-set')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('sheet-card-0')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('sheet-apply-0')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('sheet-card-0')), findsNothing); // la hoja se cierra
    expect(find.textContaining('Set aplicado'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
