import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/arca_session.dart';
import 'package:pkarktools/data/db/arca_database.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/folder_fs.dart';
import 'package:pkarktools/data/team_store.dart';
import 'package:pkarktools/data/update/app_update.dart' show MemoryUpdateStore;
import 'package:pkarktools/data/update/champions_meta.dart';
import 'package:pkarktools/data/update/champions_update.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/common/species_avatar.dart';
import 'package:pkarktools/ui/competitive/top_screen.dart';
import 'package:pkcore/pkcore.dart' show ChampionsData, ChampionsFormat;

import 'arca_folder_test.dart' show memoryDb;
import 'arca_screen_test.dart' show settle;

/// `meta_sample.json`: datos reales (recortados) de Smogon 2026-10 y de
/// Limitless VGC M-C generados con tool/gen_champions_meta.py.
String sample({String code = 'M-C', int schema = 1}) {
  final j =
      jsonDecode(File('test/fixtures/meta_sample.json').readAsStringSync())
          as Map<String, Object?>;
  j['schemaVersion'] = schema;
  j['regulation'] = {...j['regulation']! as Map<String, Object?>, 'code': code};
  return jsonEncode(j);
}

/// El mismo documento pero con el uso calculado desde torneos (esquema 2):
/// sin repartos, con naturalezas.
String tournamentSample({String format = 'M-C'}) {
  final j = jsonDecode(sample(schema: 2)) as Map<String, Object?>;
  final usage = j['usage']! as Map<String, Object?>;
  usage['source'] = {
    'kind': 'tournaments',
    'name': 'Limitless VGC',
    'url': 'https://play.limitlesstcg.com/',
    'format': format,
    'from': '2026-12-03',
    'to': '2026-12-20',
    'tournaments': 7,
    'teams': 412,
  };
  for (final p in usage['pokemon']! as List) {
    (p as Map<String, Object?>)
      ..['spreads'] = []
      ..['natures'] = [
        ['Jolly', 61.5],
        ['Adamant', 20.25],
      ];
  }
  return jsonEncode(j);
}

/// Los datos de ejemplo son de M-C: se fija esa regulación como vigente (la
/// integrada cambia con cada regulación nueva).
ChampionsData useMcRegulation() {
  final j = jsonDecode(ChampionsData.builtinJson) as Map<String, Object?>;
  final reg = j['regulation']! as Map<String, Object?>;
  j['regulation'] = {
    ...reg,
    'code': 'M-C',
    'name': 'VGC 2026 Reg M-C',
    'from': '2026-09-09',
    'until': '2026-12-02',
    'startsAt': '2026-09-09T02:00:00Z',
    'endsAt': '2026-12-02T01:59:00Z',
  };
  j['regulations'] = [
    {
      'code': 'M-C',
      'from': '2026-09-09',
      'until': '2026-12-02',
      'source': reg['datesSource'],
      'confirmed': true,
    },
  ];
  final d = ChampionsData.parse(jsonEncode(j));
  ChampionsFormat.use(d);
  return d;
}

/// El controlador de datos del formato aplicaría la regulación integrada (M-D).
class _McData extends ChampionsDataController {
  @override
  Future<ChampionsStatus> build() async =>
      ChampionsStatus(data: useMcRegulation(), origin: ChampionsOrigin.builtin);
}

void main() {
  setUp(() => useMcRegulation());
  tearDownAll(ChampionsFormat.reset);
  group('datos', () {
    test('esquema: Top de uso, equipos y torneos', () {
      final m = ChampionsMeta.parse(sample());
      expect(m.regulationCode, 'M-C');
      expect(m.usage.map((u) => u.name), [
        'Sneasler',
        'Rillaboom',
        'Incineroar',
      ]);
      expect(m.usageMonth, '2026-10');
      expect(m.usage.first.spreads.first.sp, [2, 32, 0, 0, 0, 32]);
      expect(m.teams.first.placing, 1);
      expect(m.teams.first.sets, hasLength(6));
      expect(m.events.first.results.map((r) => r.placing), [1, 2, 3, 4]);
      expect(m.events.first.results.first.event, m.events.first.name);
    });

    test('uso desde torneos: fuente, naturalezas y compatibilidad', () {
      final m = ChampionsMeta.parse(tournamentSample());
      expect(m.usageFromTournaments, isTrue);
      expect(m.usageSource!['tournaments'], 7);
      expect(m.usage.first.spreads, isEmpty);
      expect(m.usage.first.natures.first, ('Jolly', 61.5));
      expect(m.usage.first.commonSet.nature, 'Jolly');
      // Sin `kind` (esquema 1) es Smogon.
      expect(ChampionsMeta.parse(sample()).usageFromTournaments, isFalse);
    });

    test('una sección de otra regulación se ignora', () {
      final m = ChampionsMeta.parse(tournamentSample(format: 'M-D'));
      expect(m.usage, isEmpty);
      expect(m.teams, isNotEmpty);
    });

    test('esquema futuro, JSON roto y vacío', () {
      expect(
        () => ChampionsMeta.parse(sample(schema: 3)),
        throwsA(isA<MetaException>().having((e) => e.futureSchema, 'v', 3)),
      );
      expect(
        () => ChampionsMeta.parse('{"schemaVersion":1'),
        throwsA(isA<MetaException>()),
      );
      expect(() => ChampionsMeta.parse('{}'), throwsA(isA<MetaException>()));
    });

    test('un set a Showdown y a ChampionsBuild (con puntos y Mega)', () {
      final m = ChampionsMeta.parse(sample());
      final sneasler = m.usage.first.commonSet;
      expect(sneasler.toShowdown(), contains('EVs: 2 HP / 32 Atk / 32 Spe'));
      final b = sneasler.toBuild()!;
      expect(b.speciesId, 'sneasler');
      expect(b.sp, [2, 32, 0, 0, 0, 32]);
      expect(b.moves.first, 'closecombat');
      final mega = m.teams.first.sets.first
          .toBuild()!; // Charizard con Charizardite Y
      expect(mega.megaId, isNotEmpty);
    });

    test('importar un equipo: 6 miembros y nombre', () {
      final t = ChampionsMeta.parse(
        sample(),
      ).teams.first.toTeam('Torneo · 1.º');
      expect(t.name, 'Torneo · 1.º');
      expect(t.members, hasLength(6));
    });
  });

  group('descarga', () {
    var now = DateTime.utc(2026, 11, 29, 12);
    late MemoryUpdateStore store;
    ChampionsMetaUpdater updater(Future<String> Function() answer) =>
        ChampionsMetaUpdater(
          store: store,
          now: () => now,
          fetch: (u) {
            expect(u, ChampionsMetaUpdater.url);
            return answer();
          },
        );

    setUp(() {
      store = MemoryUpdateStore();
      now = DateTime.utc(2026, 11, 29, 12);
    });

    test(
      'sin datos: «aún no hay datos»; con descarga: se guardan y se usan',
      () async {
        final u = updater(() async => sample());
        final s0 = await u.load();
        expect(s0.meta, isNull);
        expect(u.due(s0), isTrue);
        final s1 = await u.check(s0);
        expect(s1.meta, isNotNull);
        expect(s1.failed, isFalse);
        expect((await u.load()).meta!.usage, isNotEmpty);
      },
    );

    test('como mucho cada 24 h', () async {
      final u = updater(() async => sample());
      final s = await u.check(await u.load());
      expect(u.due(s), isFalse);
      now = now.add(const Duration(hours: 23));
      expect(u.due(s), isFalse);
      now = now.add(const Duration(hours: 2));
      expect(u.due(s), isTrue);
    });

    test(
      'sin conexión o descarga mala: conserva la copia y marca el fallo',
      () async {
        await updater(
          () async => sample(),
        ).check(await updater(() async => '').load());
        final off = updater(() async => throw const SocketException('offline'));
        final s = await off.check(await off.load());
        expect(s.failed, isTrue);
        expect(s.meta, isNotNull);
        final bad = updater(() async => '<html>404</html>');
        expect((await bad.check(await bad.load())).meta, isNotNull);
      },
    );

    test(
      'datos de otra regulación o futuros: no se usan ni se guardan',
      () async {
        for (final text in [sample(code: 'M-D'), sample(schema: 3)]) {
          store = MemoryUpdateStore();
          final u = updater(() async => text);
          final s = await u.check(await u.load());
          expect(s.meta, isNull);
          expect(s.failed, isTrue);
          expect(store.values[ChampionsMetaUpdater.keyJson], isNull);
        }
        // Una copia guardada de otra regulación (cambió la vigente) se ignora.
        store.values[ChampionsMetaUpdater.keyJson] = sample(code: 'M-B');
        expect((await updater(() async => '').load()).meta, isNull);
      },
    );
  });

  test(
    'el meta.json real del repo es válido (humo: sin depender de sus datos)',
    () {
      final raw = File('../../data/champions/meta.json').readAsStringSync();
      final m = ChampionsMeta.parse(raw);
      expect(m.regulationCode, isNotEmpty);
    },
  );

  group('pantalla Top', () {
    late ArcaDatabase db;
    late Directory tmp;
    late ArcaRepository repo;

    setUp(() async {
      db = memoryDb();
      tmp = await Directory.systemTemp.createTemp('comp_top');
      repo = ArcaRepository(db, ArcaFolder(IoFolderFs(tmp)));
    });

    tearDown(() async {
      await db.close();
      await tmp.delete(recursive: true);
    });

    Future<ProviderContainer> pump(
      WidgetTester tester, {
      Size size = const Size(900, 1400),
      String lang = 'es',
      String? data,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = MemoryUpdateStore();
      if (data != null) store.values[ChampionsMetaUpdater.keyJson] = data;
      store.values[ChampionsMetaUpdater.keyCheckedAt] = DateTime.now()
          .toUtc()
          .toIso8601String();
      final container = ProviderContainer(
        overrides: [
          arcaRepositoryProvider.overrideWithValue(repo),
          championsDataProvider.overrideWith(_McData.new),
          championsMetaUpdaterProvider.overrideWithValue(
            ChampionsMetaUpdater(
              store: store,
              fetch: (_) async => throw const SocketException('x'),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.dark(),
            locale: Locale(lang),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const TopScreen(),
          ),
        ),
      );
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
      await settle(tester);
      return container;
    }

    testWidgets(
      'regulación distinta: estado vacío con el aviso de regulación nueva',
      (tester) async {
        await pump(tester, data: sample(code: 'M-B'));
        expect(find.byKey(const ValueKey('top-nodata')), findsOneWidget);
        expect(find.textContaining('M-C acaba de empezar'), findsOneWidget);
        await pump(
          tester,
          lang: 'en',
          data: sample(code: 'M-B'),
        );
        expect(find.textContaining('M-C just started'), findsOneWidget);
      },
    );

    testWidgets('sin datos: mensaje «aún no hay datos»', (tester) async {
      await pump(tester);
      expect(find.byKey(const ValueKey('top-nodata')), findsOneWidget);
      expect(find.textContaining('M-C'), findsOneWidget);
    });

    testWidgets('con datos: atribución, Pokémon, equipos y ganadores', (
      tester,
    ) async {
      await pump(tester, data: sample());
      expect(
        find.text(
          'Datos: Smogon usage stats, 2026-10 (VGC M-C, jugadores de 1630+)',
        ),
        findsOneWidget,
      );
      expect(find.text('#1 Sneasler'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('top-tab-teams')));
      await settle(tester);
      expect(find.textContaining('Limitless VGC'), findsOneWidget);
      expect(find.byKey(const ValueKey('top-team-0')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('top-tab-winners')));
      await settle(tester);
      expect(find.byKey(const ValueKey('top-event-0')), findsOneWidget);
      expect(find.textContaining('Torneo: '), findsWidgets);
    });

    testWidgets('copiar un Pokémon y importar un equipo a Mis equipos', (
      tester,
    ) async {
      final c = await pump(tester, data: sample());
      await tester.tap(find.byKey(const ValueKey('top-usage-1')));
      await settle(tester);
      await tester.ensureVisible(find.byKey(const ValueKey('top-copy-1')));
      await tester.tap(find.byKey(const ValueKey('top-copy-1')));
      await settle(tester, until: find.byType(SnackBar));
      var teams = (await tester.runAsync(TeamStore(repo.folder).list))!;
      expect(teams.teams.single.team.members.single.speciesId, 'sneasler');
      expect(teams.teams.single.team.members.single.sp, [2, 32, 0, 0, 0, 32]);

      await tester.tap(find.byKey(const ValueKey('top-tab-teams')));
      await settle(tester);
      await tester.ensureVisible(
        find.byKey(const ValueKey('top-import')).first,
      );
      await tester.tap(find.byKey(const ValueKey('top-import')).first);
      for (var i = 0; i < 6; i++) {
        await settle(tester);
      }
      teams = (await tester.runAsync(TeamStore(repo.folder).list))!;
      expect(teams.teams, hasLength(2));
      expect(teams.teams.any((t) => t.team.members.length == 6), isTrue);
      expect(c.read(championsMetaProvider).hasError, isFalse);
    });

    testWidgets(
      'iconos: uno por Pokémon del Top y los 6 de cada equipo, con nombre en el tooltip',
      (tester) async {
        final m = ChampionsMeta.parse(sample());
        await pump(tester, data: sample(), size: const Size(360, 780));
        expect(find.byType(SpeciesAvatar), findsWidgets);
        expect(
          find.byType(SpeciesAvatar, skipOffstage: false).evaluate().length,
          greaterThanOrEqualTo(m.usage.length.clamp(0, 8)),
        );
        await tester.tap(find.byKey(const ValueKey('top-tab-teams')));
        await settle(tester);
        final first = find.byKey(const ValueKey('top-team-0'));
        final sprites = find.descendant(
          of: first,
          matching: find.byType(MetaSprite),
        );
        expect(sprites, findsNWidgets(m.teams.first.sets.length));
        expect(m.teams.first.sets.length, 6);
        expect(
          find.descendant(of: first, matching: find.byType(SpeciesAvatar)),
          findsNWidgets(6),
        );
        expect(find.byKey(const ValueKey('top-import')), findsWidgets);
        // El nombre va en el tooltip.
        final tip = tester.widget<Tooltip>(
          find
              .descendant(of: sprites.first, matching: find.byType(Tooltip))
              .first,
        );
        expect(tip.message, m.teams.first.sets.first.species);
        // Los 6 iconos caben en el ancho del móvil.
        final box = tester.getRect(
          find.byKey(const ValueKey('top-team-sprites')).first,
        );
        expect(box.right, lessThanOrEqualTo(360));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'importar un equipo guarda los 6 con lo que trae la fuente y aparece en Mis equipos',
      (tester) async {
        final m = ChampionsMeta.parse(sample());
        await pump(tester, data: sample());
        await tester.tap(find.byKey(const ValueKey('top-tab-teams')));
        await settle(tester);
        await tester.ensureVisible(
          find.byKey(const ValueKey('top-import')).first,
        );
        await tester.tap(find.byKey(const ValueKey('top-import')).first);
        await settle(tester, until: find.byType(SnackBar));
        // El guardado es asíncrono: se espera a que el equipo esté en disco.
        var teams = (await tester.runAsync(TeamStore(repo.folder).list))!;
        for (var i = 0; i < 50 && teams.teams.isEmpty; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
          teams = (await tester.runAsync(TeamStore(repo.folder).list))!;
        }
        final t = teams.teams.single.team;
        expect(t.members, hasLength(6));
        final src = m.teams.first.sets;
        for (var i = 0; i < 6; i++) {
          expect(t.members[i].sp, src[i].toBuild()!.sp);
          expect(t.members[i].moves.length, src[i].toBuild()!.moves.length);
        }
      },
    );

    testWidgets(
      'el Top de Pokémon llega a 50 y se recorre entero a 320×640 sin desbordes',
      (tester) async {
        // Copia fija (Smogon 2026-11, M-C): el meta.json real cambia a diario.
        final raw = File('test/fixtures/meta_full_mc.json').readAsStringSync();
        final m = ChampionsMeta.parse(raw);
        expect(m.usage, hasLength(50));
        expect(
          m.usage.map((u) => u.rank).toList(),
          [for (final u in m.usage) u.rank]..sort(),
        );
        await pump(tester, size: const Size(320, 640), data: raw);
        final last = find.byKey(const ValueKey('top-usage-50'));
        expect(
          last,
          findsNothing,
          reason:
              'la lista es perezosa: el 50 no se construye hasta llegar a él',
        );
        await tester.scrollUntilVisible(
          last,
          400,
          scrollable: find
              .descendant(
                of: find.byType(ListView).first,
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(last, findsOneWidget);
        expect(find.textContaining('#50 '), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('uso desde torneos: atribución y nota, es y en', (
      tester,
    ) async {
      await pump(tester, data: tournamentSample());
      var attr = tester.widget<Text>(
        find.byKey(const ValueKey('top-attr-usage')),
      );
      expect(attr.data, contains('Uso en torneos de M-C (Limitless VGC)'));
      expect(attr.data, contains('7 torneos · 412 equipos'));
      expect(find.byKey(const ValueKey('top-early-note')), findsOneWidget);
      await pump(tester, lang: 'en', data: tournamentSample());
      attr = tester.widget<Text>(find.byKey(const ValueKey('top-attr-usage')));
      expect(
        attr.data,
        contains(
          'Usage in M-C tournaments (Limitless VGC), 7 tournaments · 412 teams · updated',
        ),
      );
      await tester.tap(find.byKey(const ValueKey('top-usage-1')));
      await settle(tester);
      expect(find.text('Natures'), findsOneWidget);
      expect(find.textContaining('Jolly · 61.5%'), findsOneWidget);
    });

    testWidgets('uso de Smogon: sin nota de inicio de regulación', (
      tester,
    ) async {
      await pump(tester, data: sample());
      expect(find.byKey(const ValueKey('top-early-note')), findsNothing);
      expect(
        find.textContaining('Smogon usage stats, 2026-10'),
        findsOneWidget,
      );
    });

    for (final size in [const Size(320, 640), const Size(1280, 800)]) {
      for (final lang in ['es', 'en']) {
        testWidgets(
          'torneos: sin desbordes ${size.width.toInt()}×${size.height.toInt()} $lang',
          (tester) async {
            await pump(
              tester,
              size: size,
              lang: lang,
              data: tournamentSample(),
            );
            await tester.tap(find.byKey(const ValueKey('top-usage-1')));
            await settle(tester);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    for (final size in [
      const Size(320, 640),
      const Size(360, 780),
      const Size(1280, 800),
    ]) {
      for (final lang in ['es', 'en']) {
        testWidgets(
          'sin desbordes ${size.width.toInt()}×${size.height.toInt()} $lang',
          (tester) async {
            await pump(tester, size: size, lang: lang, data: sample());
            await tester.tap(find.byKey(const ValueKey('top-usage-1')));
            await settle(tester);
            for (final tab in ['teams', 'winners']) {
              await tester.tap(find.byKey(ValueKey('top-tab-$tab')));
              await settle(tester);
            }
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });
}
