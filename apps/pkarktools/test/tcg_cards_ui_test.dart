import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pkarktools/app.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/arca_session.dart';
import 'package:pkarktools/data/db/arca_database.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/folder_fs.dart';
import 'package:pkarktools/data/tcg/tcg_image_cache.dart';
import 'package:pkarktools/data/tcg/tcg_meta.dart';
import 'package:pkarktools/data/update/app_update.dart' show MemoryUpdateStore;
import 'package:pkarktools/data/update/tcg_meta_update.dart';
import 'package:pkarktools/ui/competitive/cards/combat_mode.dart';
import 'package:pkarktools/ui/competitive/cards/tcg_card_viewer.dart';
import 'package:pkarktools/ui/competitive/cards/tcg_cards_view.dart';
import 'package:pkarktools/ui/competitive/cards/tcg_deck_screen.dart';
import 'package:pkarktools/ui/competitive/cards/tcg_images.dart';
import 'package:pkarktools/ui/competitive/cards/tcg_symbols.dart';
import 'package:pkarktools/ui/competitive/competitive_screen.dart';

import 'arca_folder_test.dart' show memoryDb;
import 'arca_screen_test.dart' show settle;
import 'phone_layout_test.dart' show loadAppFonts;

String sampleText() => File('test/fixtures/tcg_meta_sample.json').readAsStringSync();
Uint8List png() => Uint8List.fromList(img.encodePng(img.Image(width: 21, height: 29)));

void main() {
  late ArcaDatabase db;
  late Directory tmp;
  late ArcaRepository repo;
  late MemoryUpdateStore store;

  setUpAll(loadAppFonts);

  setUp(() async {
    db = memoryDb();
    tmp = await Directory.systemTemp.createTemp('tcg_ui');
    repo = ArcaRepository(db, ArcaFolder(IoFolderFs(tmp)));
    store = MemoryUpdateStore();
  });

  tearDown(() async {
    TcgImageCache.instance = TcgImageCache.disabled();
    await db.close();
    await tmp.delete(recursive: true);
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    Size size = const Size(360, 3200),
    String lang = 'es',
    String initial = '/competitivo',
    String? builtin,
    bool dark = true,
    double textScale = 1.0,
    Future<String> Function()? fetch,
    TcgImageCache? images,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.localesTestValue = [Locale(lang)];
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    tester.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    if (images != null) TcgImageCache.instance = images;
    store.values[TcgMetaUpdater.keyCheckedAt] = DateTime.now().toUtc().toIso8601String();
    // El tema sale del ajuste de la app (por defecto oscuro), no del brillo del sistema.
    await repo.setSetting('themeMode', dark ? 'dark' : 'light');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          arcaRepositoryProvider.overrideWithValue(repo),
          tcgMetaUpdaterProvider.overrideWithValue(
            TcgMetaUpdater(
              store: store,
              builtin: () async => builtin ?? sampleText(),
              fetch: (_) => fetch != null ? fetch() : Future<String>.error(const SocketException('offline')),
            ),
          ),
        ],
        child: PKArkToolsApp(initialLocation: initial),
      ),
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
    await settle(tester);
  }

  Future<void> openCards(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('combat-mode-cards')));
    await settle(tester);
  }

  Finder text(String s) => find.textContaining(s);

  /// Lleva [f] a la vista (la lista es perezosa) y deja la pantalla en reposo.
  Future<void> reveal(WidgetTester tester, Finder f) async {
    // Ventana alta: la lista perezosa ya ha construido todo.
    expect(f, findsWidgets);
    await tester.pump(const Duration(milliseconds: 100));
  }

  group('selector Champions / TCG', () {
    testWidgets('Champions sigue igual: secciones de siempre y sin pestañas de cartas', (tester) async {
      await pumpApp(tester);
      expect(find.byType(CompetitiveScreen), findsOneWidget);
      for (final k in ['comp-format', 'comp-stats', 'comp-damage', 'comp-speed', 'comp-teams', 'comp-showdown', 'comp-top']) {
        expect(find.byKey(ValueKey(k)), findsOneWidget, reason: k);
      }
      expect(find.byKey(const ValueKey('comp-format-name')), findsOneWidget);
      expect(find.byKey(const ValueKey('comp-regulation')), findsOneWidget);
      expect(find.byKey(const ValueKey('tcg-tabs')), findsNothing);
      expect(find.byKey(const ValueKey('combat-mode')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('TCG: pestañas Top y Ganadores (sin «Mis mazos»), y se recuerda la elección', (tester) async {
      await pumpApp(tester);
      await openCards(tester);
      expect(find.byKey(const ValueKey('tcg-tabs')), findsOneWidget);
      expect(find.byKey(const ValueKey('tcg-tab-top')), findsOneWidget);
      expect(find.byKey(const ValueKey('tcg-tab-winners')), findsOneWidget);
      expect(text('Mis mazos'), findsNothing);
      expect(text('A Mis mazos'), findsNothing);
      expect(find.byKey(const ValueKey('comp-format')), findsNothing);
      expect(await repo.getSetting(CombatModeNotifier.key), 'cards');
      // Otra «sesión»: sigue en TCG.
      await tester.pumpWidget(const SizedBox());
      await pumpApp(tester);
      expect(find.byKey(const ValueKey('tcg-tabs')), findsOneWidget);
      // Y volver a Champions también se recuerda.
      await tester.tap(find.byKey(const ValueKey('combat-mode-game')));
      await settle(tester);
      expect(find.byKey(const ValueKey('comp-format')), findsOneWidget);
      expect(await repo.getSetting(CombatModeNotifier.key), 'game');
    });

    testWidgets('textos del selector: «Champions» / «TCG» en es y en, con el nombre completo para el lector de pantalla', (tester) async {
      for (final lang in ['es', 'en']) {
        await pumpApp(tester, lang: lang);
        final handle = tester.ensureSemantics();
        expect(find.descendant(of: find.byKey(const ValueKey('combat-mode')), matching: find.text('Champions')), findsOneWidget, reason: lang);
        expect(find.descendant(of: find.byKey(const ValueKey('combat-mode')), matching: find.text('TCG')), findsOneWidget, reason: lang);
        expect(find.text('Videojuego'), findsNothing);
        expect(find.text('Video game'), findsNothing);
        expect(find.text('Cartas'), findsNothing);
        expect(find.text('Cards'), findsNothing);
        // El lector de pantalla dice el nombre completo, no «Champions» / «TCG» sueltos.
        for (final full in ['Pokémon Champions', 'Pokémon TCG']) {
          expect(find.bySemanticsLabel(full), findsOneWidget, reason: '$lang $full');
          final data = tester.getSemantics(find.bySemanticsLabel(full)).getSemanticsData();
          expect(data.label, full, reason: '$lang $full');
          expect(data.hasAction(SemanticsAction.tap), isTrue, reason: '$lang $full es un botón');
        }
        expect(find.bySemanticsLabel('Champions'), findsNothing, reason: lang);
        expect(find.bySemanticsLabel('TCG'), findsNothing, reason: lang);
        expect(find.bySemanticsLabel(lang == 'es' ? 'Tipo de combate' : 'Battle type'), findsOneWidget, reason: lang);
        handle.dispose();
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('la elección ya guardada («cards» / «game») sigue valiendo', (tester) async {
      await repo.setSetting(CombatModeNotifier.key, 'cards');
      await pumpApp(tester);
      expect(find.byKey(const ValueKey('tcg-tabs')), findsOneWidget);
      expect(await repo.getSetting(CombatModeNotifier.key), 'cards');
      await tester.pumpWidget(const SizedBox());
      await repo.setSetting(CombatModeNotifier.key, 'game');
      await pumpApp(tester);
      expect(find.byKey(const ValueKey('comp-format')), findsOneWidget);
      expect(find.byKey(const ValueKey('tcg-tabs')), findsNothing);
      // El valor guardado no cambia de nombre.
      expect(CombatMode.game.name, 'game');
      expect(CombatMode.cards.name, 'cards');
    });

    for (final lang in ['es', 'en']) {
      for (final dark in [true, false]) {
        testWidgets('selector a 360 dp, texto ×2 ($lang, ${dark ? 'oscuro' : 'claro'}): cabe sin desbordes y los dos segmentos se pulsan', (tester) async {
          await pumpApp(tester, lang: lang, dark: dark, textScale: 2.0);
          final bar = tester.getRect(find.byKey(const ValueKey('combat-mode')));
          expect(bar.left, greaterThanOrEqualTo(0));
          expect(bar.right, lessThanOrEqualTo(360));
          // Cada etiqueta en una sola línea (no se parte «Champions»).
          for (final k in ['combat-mode-game', 'combat-mode-cards']) {
            final t = tester.widget<Text>(find.descendant(of: find.byKey(ValueKey(k)), matching: find.byType(Text)));
            expect(t.maxLines, 1, reason: k);
            expect(t.softWrap, isFalse, reason: k);
            final r = tester.getRect(find.byKey(ValueKey(k)));
            expect(r.height, lessThan(40), reason: '$k en una línea');
            expect(r.left, greaterThanOrEqualTo(bar.left), reason: k);
            expect(r.right, lessThanOrEqualTo(bar.right), reason: k);
          }
          expect(tester.takeException(), isNull);
          await tester.tap(find.byKey(const ValueKey('combat-mode-cards')));
          await settle(tester);
          expect(find.byKey(const ValueKey('tcg-tabs')), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tester.tap(find.byKey(const ValueKey('combat-mode-game')));
          await settle(tester);
          expect(find.byKey(const ValueKey('comp-format')), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('Top', () {
    testWidgets('cabecera, filas, usos y victorias (es)', (tester) async {
      await pumpApp(tester);
      await openCards(tester);
      final header = tester.widget<Text>(find.byKey(const ValueKey('tcg-header-line'))).data!;
      expect(header, 'Estándar · 4\u00a0torneos, 27–28\u00a0dic · 79\u00a0mazos');
      expect(text('Fuente: Limitless · Cartas: TCGdex'), findsOneWidget);
      expect(find.byKey(const ValueKey('tcg-updated')), findsOneWidget);
      final tile = find.byKey(const ValueKey('tcg-deck-basic-box-m'));
      expect(tile, findsOneWidget);
      expect(find.descendant(of: tile, matching: find.text('Basic Box')), findsOneWidget);
      // 16 de 79 mazos = 20,3 %; gana 52 de 84 = 61,9 %.
      expect(find.descendant(of: tile, matching: find.text('20,3\u00a0%')), findsOneWidget);
      expect(find.descendant(of: tile, matching: find.textContaining('16\u00a0mazos · gana\u00a061,9\u00a0%')), findsOneWidget);
      expect(find.descendant(of: tile, matching: find.byType(LinearProgressIndicator)), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('en inglés: formato y plurales', (tester) async {
      await pumpApp(tester, lang: 'en');
      await openCards(tester);
      expect(tester.widget<Text>(find.byKey(const ValueKey('tcg-header-line'))).data, 'Standard · 4\u00a0tournaments, Dec\u00a027–28 · 79\u00a0decks');
      expect(find.descendant(of: find.byKey(const ValueKey('tcg-deck-basic-box-m')), matching: find.textContaining('16\u00a0decks · wins\u00a061.9%')), findsOneWidget);
      expect(text('Source: Limitless · Cards: TCGdex'), findsOneWidget);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('la barra de uso mide lo mismo en todas las filas, sea cual sea el texto del porcentaje (×$scale)', (tester) async {
        await pumpApp(tester, textScale: scale);
        await openCards(tester);
        final bars = find.descendant(of: find.byKey(const ValueKey('tcg-top-list')).evaluate().isEmpty ? find.byType(ListView) : find.byKey(const ValueKey('tcg-top-list')), matching: find.byType(LinearProgressIndicator));
        expect(bars, findsAtLeastNWidgets(5));
        final widths = {for (final e in bars.evaluate()) tester.getSize(find.byWidget(e.widget)).width.toStringAsFixed(2)};
        expect(widths, hasLength(1), reason: 'anchos distintos: $widths');
        // Y los porcentajes son de distinta longitud («20,3 %» y «6,3 %»…): la prueba vale algo.
        final pct = {for (final t in tester.widgetList<Text>(find.textContaining(RegExp(r'^\d+,\d\u00a0%$')))) t.data!.length};
        expect(pct.length, greaterThanOrEqualTo(2));
      });
    }

    // Con los dos JSON reales (el de la app y el del repo, que cambia cada día), todos los mazos de «Ver todos».
    const livePaths = ['assets/tcg/meta.json', '../../data/tcg/meta.json'];
    for (final path in livePaths) {
     for (final lang in ['es', 'en']) {
      testWidgets('datos reales ($path) a 360 dp, texto ×1 ($lang): ninguna fila del Top completo parte «N mazos · gana X %» y el ancho del porcentaje es el mismo y el justo', (tester) async {
        final real = File(path).readAsStringSync();
        final meta = TcgMeta.parse(real);
        await pumpApp(tester, size: const Size(360, 30000), lang: lang, builtin: real);
        await openCards(tester);
        if (meta.decks.length > tcgTopShown) {
          await tester.tap(find.byKey(const ValueKey('tcg-view-all')));
          await settle(tester);
        }
        final listRoot = find.byType(Scrollable).first;
        expect(listRoot, findsOneWidget);
        var checked = 0;
        final pctWidths = <String>{};
        final barWidths = <String>{};
        double? widestText;
        for (final d in meta.decks) {
          final tile = find.byKey(ValueKey('tcg-deck-${d.id}'));
          expect(tile, findsOneWidget, reason: d.id);
          final texts = find.descendant(of: tile, matching: find.byType(Text));
          // Orden en la fila: posición, nombre, «N mazos · gana X %» (y «sin lista»), porcentaje de uso.
          final all = texts.evaluate().toList();
          expect(all.length, 4, reason: '${d.id}: posición, nombre, datos y porcentaje');
          final stats = all[2];
          final statsPara = tester.renderObject<RenderParagraph>(find.byWidget(stats.widget));
          // Una sola línea: la altura es la del texto sin límite de ancho.
          expect(statsPara.size.height, closeTo(statsPara.getMaxIntrinsicHeight(double.infinity), 0.5), reason: '${d.id}: «${(stats.widget as Text).data}» se parte en dos líneas');
          final pctFinder = find.descendant(of: tile, matching: find.textContaining(RegExp(r'^\d+[,.]\d\u00a0?%$')));
          expect(pctFinder, findsOneWidget, reason: d.id);
          final box = find.ancestor(of: pctFinder, matching: find.byType(SizedBox)).first;
          pctWidths.add(tester.getSize(box).width.toStringAsFixed(2));
          barWidths.add(tester.getSize(find.descendant(of: tile, matching: find.byType(LinearProgressIndicator))).width.toStringAsFixed(2));
          final p = tester.renderObject<RenderParagraph>(pctFinder);
          final w = p.getMaxIntrinsicWidth(double.infinity);
          if (widestText == null || w > widestText) widestText = w;
          checked++;
        }
        expect(checked, meta.decks.length);
        expect(pctWidths, hasLength(1), reason: 'anchos del porcentaje distintos: $pctWidths');
        expect(barWidths, hasLength(1), reason: 'barras de distinto ancho: $barWidths');
        // El ancho reservado es el del porcentaje más ancho de la lista (más 1 px), no el de «100 %».
        expect(double.parse(pctWidths.single), closeTo(widestText!.ceilToDouble() + 1, 0.01));
        expect(tester.takeException(), isNull);
      });
     }
    }

    for (final path in livePaths) {
      testWidgets('con texto grande (×2) la línea puede partirse pero no desborda (datos reales $path, 360 dp)', (tester) async {
        final real = File(path).readAsStringSync();
        await pumpApp(tester, size: const Size(360, 30000), builtin: real, textScale: 2.0);
        await openCards(tester);
        final all = find.byKey(const ValueKey('tcg-view-all'));
        if (all.evaluate().isNotEmpty) {
          await tester.tap(all);
          await settle(tester);
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('«Ver todos» muestra el resto y «Ver menos» lo oculta', (tester) async {
      // Con 12 mazos: 10 y el resto.
      final j = (jsonDecode(sampleText()) as Map).cast<String, Object?>();
      final decks = (j['decks']! as List).cast<Map<String, Object?>>();
      for (var i = 0; decks.length < 12; i++) {
        decks.add({...decks[i % 6], 'id': 'extra-$i', 'name': 'Extra $i'});
      }
      await pumpApp(tester, builtin: jsonEncode(j));
      await openCards(tester);
      expect(find.byKey(const ValueKey('tcg-deck-extra-4')), findsNothing);
      await reveal(tester, find.byKey(const ValueKey('tcg-view-all')));
      await tester.tap(find.byKey(const ValueKey('tcg-view-all')));
      await settle(tester);
      await reveal(tester, find.byKey(const ValueKey('tcg-deck-extra-4')));
      expect(find.byKey(const ValueKey('tcg-deck-extra-4')), findsOneWidget);
      expect(text('Ver menos'), findsOneWidget);
    });

    testWidgets('un mazo sin lista no se abre y lo dice', (tester) async {
      await pumpApp(tester);
      await openCards(tester);
      final tile = find.byKey(const ValueKey('tcg-deck-ogerpon-meganium-hydrapple'));
      await reveal(tester, tile);
      expect(find.descendant(of: tile, matching: find.textContaining('Sin lista reciente')), findsOneWidget);
      await tester.tap(tile);
      await settle(tester);
      expect(find.byType(TcgDeckScreen), findsNothing);
    });

    testWidgets('sin datos (copia rota y sin red): mensaje claro', (tester) async {
      await pumpApp(tester, builtin: 'roto');
      await openCards(tester);
      expect(find.byKey(const ValueKey('tcg-nodata')), findsOneWidget);
      expect(text('Aún no hay datos de mazos'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('datos vacíos: mensaje claro', (tester) async {
      final j = (jsonDecode(sampleText()) as Map).cast<String, Object?>()
        ..['decks'] = []
        ..['tournaments'] = [];
      await pumpApp(tester, builtin: jsonEncode(j));
      await openCards(tester);
      expect(find.byKey(const ValueKey('tcg-nodata')), findsOneWidget);
    });

    testWidgets('copia guardada corrupta: se usa la integrada', (tester) async {
      store.values[TcgMetaUpdater.keyJson] = '{"schemaVersion":1,"x"';
      await pumpApp(tester);
      await openCards(tester);
      expect(find.byKey(const ValueKey('tcg-deck-basic-box-m')), findsOneWidget);
    });

    testWidgets('descarga fallida: se avisa y se siguen viendo los datos', (tester) async {
      store.values.remove(TcgMetaUpdater.keyCheckedAt);
      await pumpApp(tester, fetch: () async => throw const SocketException('offline'));
      // pumpApp pone la hora de la última comprobación: forzamos otra.
      final c = ProviderScope.containerOf(tester.element(find.byType(CompetitiveScreen)));
      await tester.runAsync(() => c.read(tcgMetaProvider.notifier).refresh());
      await openCards(tester);
      expect(text('No se pudo actualizar'), findsOneWidget);
      expect(find.byKey(const ValueKey('tcg-deck-basic-box-m')), findsOneWidget);
    });
  });

  group('Ganadores', () {
    testWidgets('torneos recientes con mazo, jugadores, fecha y récord', (tester) async {
      await pumpApp(tester);
      await openCards(tester);
      await tester.tap(find.byKey(const ValueKey('tcg-tab-winners')));
      await settle(tester);
      final t = find.byKey(const ValueKey('tcg-winner-6b2968eeef9304f9b97aaa0c'));
      expect(t, findsOneWidget);
      expect(find.descendant(of: t, matching: find.text('Talonflame Dusknoir')), findsOneWidget);
      expect(find.descendant(of: t, matching: find.text('Top Deck Trainer Trials #9')), findsOneWidget);
      expect(find.descendant(of: t, matching: find.textContaining('118\u00a0jugadores · 27\u00a0dic · récord\u00a09-0-1')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('abrir el ganador muestra su lista; sin lista no se abre', (tester) async {
      await pumpApp(tester, lang: 'en');
      await openCards(tester);
      await tester.tap(find.byKey(const ValueKey('tcg-tab-winners')));
      await settle(tester);
      expect(text('118\u00a0players · Dec\u00a027 · record\u00a09-0-1'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('tcg-winner-6b2968eeef9304f9b97aaa0c')));
      await settle(tester);
      expect(find.byType(TcgDeckScreen), findsOneWidget);
      expect(text('1st\u00a0of\u00a0118'), findsOneWidget);
      expect(find.byKey(const ValueKey('tcg-list-tournament')), findsOneWidget);
    });
  });

  group('detalle de la lista', () {
    Future<void> openFirstDeck(WidgetTester tester, {String lang = 'es', Size size = const Size(360, 3200), bool dark = true, double scale = 1}) async {
      await pumpApp(tester, lang: lang, size: size, dark: dark, textScale: scale);
      await openCards(tester);
      await tester.tap(find.byKey(const ValueKey('tcg-deck-basic-box-m')));
      await settle(tester);
    }

    testWidgets('secciones con totales, legalidad, copias y sin botón «A Mis mazos»', (tester) async {
      await openFirstDeck(tester);
      expect(find.byType(TcgDeckScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('tcg-list-result')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const ValueKey('tcg-list-legal')).evaluate().isEmpty ? find.byType(Text).first : find.descendant(of: find.byKey(const ValueKey('tcg-list-legal')), matching: find.byType(Text))).data, 'Legal en Estándar · 60\u00a0cartas');
      final m = TcgMeta.parse(sampleText());
      final l = m.listOf(m.decks.first)!;
      for (final s in TcgSection.values) {
        final label = tester.widget<Text>(find.byKey(ValueKey('tcg-section-${s.name}'))).textSpan!.toPlainText();
        expect(label, contains('${l.totalOf(s)}'));
      }
      expect(find.byKey(ValueKey('tcg-card-${l.cards.first.key}')), findsOneWidget);
      final badge = find.byKey(ValueKey('tcg-copies-${l.cards.first.key}'));
      expect(find.descendant(of: badge, matching: find.text('${l.cards.first.count}')), findsOneWidget);
      expect(text('A Mis mazos'), findsNothing);
      expect(text('Mis mazos'), findsNothing);
      expect(find.byKey(const ValueKey('tcg-copy')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('sin conexión: cada carta muestra «sin conexión», no una carta falsa', (tester) async {
      await openFirstDeck(tester);
      expect(find.byKey(const ValueKey('tcg-image-offline')), findsWidgets);
      expect(find.byType(Image), findsNothing);
      expect(find.byKey(const ValueKey('tcg-image-loading')), findsNothing);
    });

    testWidgets('con imágenes: se pintan, y al cargar despacio se ve «cargando»', (tester) async {
      final gate = Completer<void>();
      var asked = 0;
      await pumpApp(
        tester,
        images: TcgImageCache(directory: () async => null, fetcher: (_) async {
          asked++;
          await gate.future;
          return png();
        }),
      );
      await openCards(tester);
      await tester.tap(find.byKey(const ValueKey('tcg-deck-basic-box-m')));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byKey(const ValueKey('tcg-image-loading')), findsWidgets);
      expect(find.byType(Image), findsNothing);
      gate.complete();
      await settle(tester);
      expect(asked, greaterThan(0));
      expect(find.byType(Image), findsWidgets);
      expect(find.byKey(const ValueKey('tcg-image-loading')), findsNothing);
      expect(find.byKey(const ValueKey('tcg-image-offline')), findsNothing);
    });

    testWidgets('«Copiar lista» deja el texto de TCG Live en el portapapeles', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await openFirstDeck(tester);
      await reveal(tester, find.byKey(const ValueKey('tcg-copy')));
      await tester.tap(find.byKey(const ValueKey('tcg-copy')));
      await settle(tester);
      expect(copied, isNotNull);
      expect(copied, startsWith('Pokémon: '));
      expect(copied, contains('Total Cards: 60'));
      expect(text('Lista copiada'), findsOneWidget);
    });

    testWidgets('una carta se abre en grande con sus datos; en español usa el español', (tester) async {
      await openFirstDeck(tester);
      final m = TcgMeta.parse(sampleText());
      final l = m.listOf(m.decks.first)!;
      final entry = l.section(TcgSection.pokemon).firstWhere((e) => m.cards[e.key]!.en.attacks.isNotEmpty && m.cards[e.key]!.es != null);
      final card = m.cards[entry.key]!;
      final cell = find.byKey(ValueKey('tcg-card-${card.key}'));
      await reveal(tester, cell);
      await tester.tap(cell);
      await settle(tester);
      expect(find.byKey(const ValueKey('tcg-viewer')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const ValueKey('tcg-viewer-name'))).data, card.es!.name);
      expect(find.text(card.es!.attacks.first.name), findsOneWidget);
      expect(find.byKey(const ValueKey('tcg-viewer-copies')), findsOneWidget);
      expect(find.byKey(const ValueKey('tcg-viewer-image')), findsOneWidget);
      expect(find.byKey(const ValueKey('tcg-image-offline')), findsWidgets); // sin red: estado claro con reintento
      expect(find.byKey(const ValueKey('tcg-image-retry')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('tcg-viewer-close')));
      await settle(tester);
      expect(find.byKey(const ValueKey('tcg-viewer')), findsNothing);
    });

    testWidgets('en inglés la carta sale en inglés; energía básica avisa de la otra impresión', (tester) async {
      await openFirstDeck(tester, lang: 'en');
      final m = TcgMeta.parse(sampleText());
      final basic = m.cards.values.firstWhere((c) => c.imageFrom != null && m.lists.values.first.cards.any((e) => e.key == c.key));
      final cell = find.byKey(ValueKey('tcg-card-${basic.key}'));
      await reveal(tester, cell);
      await tester.tap(cell);
      await settle(tester);
      expect(tester.widget<Text>(find.byKey(const ValueKey('tcg-viewer-name'))).data, basic.en.name);
      expect(find.byKey(const ValueKey('tcg-viewer-otherprint')), findsOneWidget);
      expect(text('Image from another printing'), findsOneWidget);
    });

    Future<void> openCard(WidgetTester tester, String key) async {
      final cell = find.byKey(ValueKey('tcg-card-$key'));
      await reveal(tester, cell);
      await tester.tap(cell);
      await settle(tester);
      expect(find.byKey(const ValueKey('tcg-viewer')), findsOneWidget, reason: key);
    }

    Future<void> closeCard(WidgetTester tester) async {
      await tester.tap(find.byKey(const ValueKey('tcg-viewer-close')));
      await settle(tester);
    }

    String viewerText(WidgetTester tester) => tester
        .widgetList<RichText>(find.descendant(of: find.byKey(const ValueKey('tcg-viewer')), matching: find.byType(RichText)))
        .map((r) => r.text.toPlainText())
        .join('\n');

    testWidgets('carta grande: los códigos {X} salen como símbolos de energía, nunca en crudo (es)', (tester) async {
      final sem = tester.ensureSemantics();
      await openFirstDeck(tester);
      // Kyurem: coste con 5 símbolos y habilidad con «por {C}».
      await openCard(tester, 'SFA 47');
      final plain = viewerText(tester);
      expect(plain, isNot(contains('{')));
      expect(plain, isNot(contains('Colorless')));
      expect(find.descendant(of: find.byKey(const ValueKey('tcg-attack-cost')), matching: find.byType(TcgSymbol)), findsNWidgets(5));
      expect(find.byKey(const ValueKey('tcg-symbol-C-inline')), findsOneWidget); // «por {C}.»
      expect(plain, contains('por '));
      expect(find.bySemanticsLabel('Coste: Agua, Agua, Metálico, Metálico, Incoloro'), findsOneWidget);
      expect(find.bySemanticsLabel('Dragón'), findsWidgets); // tipo de la carta
      expect(find.byKey(const ValueKey('tcg-retreat-cost')), findsOneWidget); // retirada 2: dos símbolos incoloros
      expect(find.descendant(of: find.byKey(const ValueKey('tcg-retreat-cost')), matching: find.byType(TcgSymbol)), findsNWidgets(2));
      expect(find.text('Básico'), findsOneWidget);
      await closeCard(tester);
      // Talonflame ex: Fase 2 · Evoluciona de Fletchinder; debilidad Rayo ×2, resistencia Lucha -30, retirada 0.
      await openCard(tester, 'DLR 88');
      expect(find.text('Fase 2 · Evoluciona de Fletchinder'), findsOneWidget);
      expect(viewerText(tester), isNot(contains('{')));
      expect(viewerText(tester), contains('Megaevolución '));
      expect(find.bySemanticsLabel('Debilidad: Rayo ×2'), findsOneWidget);
      expect(find.bySemanticsLabel('Resistencia: Lucha -30'), findsOneWidget);
      expect(find.bySemanticsLabel('Coste de retirada: Sin coste'), findsOneWidget);
      expect(find.byKey(const ValueKey('tcg-symbol-L')), findsWidgets);
      expect(find.byKey(const ValueKey('tcg-symbol-F')), findsWidgets);
      await closeCard(tester);
      // Kommo-o: Fase 2, Evoluciona de Hakamo-o (faltaba en TCGdex) y «Pokémon {N}» en el texto.
      await openCard(tester, 'DLR 75');
      expect(find.text('Fase 2 · Evoluciona de Hakamo-o'), findsOneWidget);
      expect(find.byKey(const ValueKey('tcg-symbol-N-inline')), findsOneWidget);
      expect(viewerText(tester), isNot(contains('Dragon ')));
      expect(tester.takeException(), isNull);
      sem.dispose();
    });

    testWidgets('carta grande: Energía Especial y Básica con su nombre y tipo, en español y en inglés', (tester) async {
      await openFirstDeck(tester);
      await openCard(tester, 'POR 86');
      expect(tester.widget<Text>(find.byKey(const ValueKey('tcg-viewer-name'))).data, 'Energía Planta Creciente');
      expect(find.text('Energía Especial'), findsOneWidget);
      expect(find.textContaining('Normal'), findsNothing);
      // el total lleva los mismos dígitos que la carta impresa («086/088», no «086/88»)
      final printed = tester.widget<Text>(find.byKey(const ValueKey('tcg-viewer-printed'))).data!;
      expect(printed, endsWith('086/088'));
      expect(printed, isNot(contains('086/88')));
      expect(find.byKey(const ValueKey('tcg-symbol-G-inline')), findsWidgets); // «proporciona 1 Energía {G}»
      expect(viewerText(tester), isNot(contains('{')));
      await closeCard(tester);
      await openCard(tester, 'CRI 85');
      expect(tester.widget<Text>(find.byKey(const ValueKey('tcg-viewer-name'))).data, 'Energía Metálica Magnética');
      expect(find.text('Energía Especial'), findsOneWidget);
      await closeCard(tester);
      await openCard(tester, 'MEE 13');
      expect(find.text('Energía Básica'), findsOneWidget);
      expect(find.text('Energía Especial'), findsNothing);
    });

    testWidgets('carta grande en inglés: Stage 2, Special Energy, Basic Energy, símbolos', (tester) async {
      final sem = tester.ensureSemantics();
      await openFirstDeck(tester, lang: 'en');
      await openCard(tester, 'DLR 88');
      expect(find.text('Stage 2 · Evolves from Fletchinder'), findsOneWidget);
      expect(find.textContaining('Stage2'), findsNothing);
      expect(viewerText(tester), isNot(contains('{')));
      await closeCard(tester);
      await openCard(tester, 'POR 86');
      expect(tester.widget<Text>(find.byKey(const ValueKey('tcg-viewer-name'))).data, 'Growing Grass Energy');
      expect(find.text('Special Energy'), findsOneWidget);
      await closeCard(tester);
      await openCard(tester, 'MEE 13');
      expect(find.text('Basic Energy'), findsOneWidget);
      await closeCard(tester);
      await openCard(tester, 'SFA 47');
      expect(find.text('Basic'), findsOneWidget);
      expect(find.bySemanticsLabel('Cost: Water, Water, Metal, Metal, Colorless'), findsOneWidget);
      expect(find.descendant(of: find.byKey(const ValueKey('tcg-attack-cost')), matching: find.byType(TcgSymbol)), findsNWidgets(5));
      sem.dispose();
    });

    for (final dark in [true, false]) {
      testWidgets('cartas con símbolos a texto ×2.0 en 360 dp (${dark ? 'oscuro' : 'claro'}, es y en): sin desbordes', (tester) async {
        for (final lang in ['es', 'en']) {
          await openFirstDeck(tester, lang: lang, dark: dark, scale: 2.0);
          for (final k in ['SFA 47', 'DLR 88', 'DLR 75', 'POR 86', 'CRI 85', 'MEE 13']) {
            await openCard(tester, k);
            expect(tester.takeException(), isNull, reason: '$lang $k');
            await closeCard(tester);
          }
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
        }
      });
    }

    testWidgets('mazo desconocido en la ruta: mensaje claro', (tester) async {
      await pumpApp(tester, initial: '/competitivo/cartas/mazo/no-existe');
      expect(find.byKey(const ValueKey('tcg-deck-notfound')), findsOneWidget);
    });
  });

  group('tamaños, temas y textos grandes', () {
    for (final (name, size) in [('móvil 360', const Size(360, 3200)), ('tableta', const Size(820, 3200)), ('escritorio', const Size(1280, 3200))]) {
      for (final lang in ['es', 'en']) {
        for (final dark in [true, false]) {
          for (final scale in [1.0, 1.3, 2.0]) {
            testWidgets('$name · $lang · ${dark ? 'oscuro' : 'claro'} · ×$scale: Top, Ganadores, detalle y carta sin desbordes', (tester) async {
              await pumpApp(tester, size: size, lang: lang, dark: dark, textScale: scale);
              await openCards(tester);
              expect(tester.takeException(), isNull, reason: 'Top');
              await tester.tap(find.byKey(const ValueKey('tcg-tab-winners')));
              await settle(tester);
              expect(tester.takeException(), isNull, reason: 'Ganadores');
              await tester.tap(find.byKey(const ValueKey('tcg-tab-top')));
              await settle(tester);
              await tester.tap(find.byKey(const ValueKey('tcg-deck-basic-box-m')));
              await settle(tester);
              expect(find.byType(TcgDeckScreen), findsOneWidget);
              expect(tester.takeException(), isNull, reason: 'detalle');
              final m = TcgMeta.parse(sampleText());
              final key = m.listOf(m.decks.first)!.cards.first.key;
              final cell = find.byKey(ValueKey('tcg-card-$key'));
              await reveal(tester, cell);
              await tester.tap(cell);
              await settle(tester);
              expect(find.byKey(const ValueKey('tcg-viewer')), findsOneWidget);
              expect(tester.takeException(), isNull, reason: 'carta en grande');
            });
          }
        }
      }
    }
  });

  testWidgets('Ajustes acredita Limitless y TCGdex', (tester) async {
    await pumpApp(tester, initial: '/ajustes');
    final c = find.byKey(const ValueKey('about-tcg-credits'));
    await reveal(tester, c);
    final t = tester.widget<Text>(c).data!;
    expect(t, contains('Limitless'));
    expect(t, contains('TCGdex'));
  });

  test('textos nuevos: ayudas del selector', () {
    expect(CombatMode.values, [CombatMode.game, CombatMode.cards]);
    expect(tcgDeckRoute('n-zoroark'), '/competitivo/cartas/mazo/n-zoroark');
    expect(tcgTournamentRoute('abc'), '/competitivo/cartas/torneo/abc');
    expect(showTcgCardViewer, isNotNull);
    expect(const TcgCardImage(card: TcgCard(key: 'x', category: TcgSection.pokemon, en: TcgCardText(name: 'x'))), isA<Widget>());
  });
}
