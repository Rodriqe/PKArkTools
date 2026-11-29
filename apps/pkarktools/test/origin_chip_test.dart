import 'dart:io' as io;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/common/origin_chip.dart';
import 'package:pkarktools/ui/editor/pokemon_editor.dart';
import 'package:pkcore/pkcore.dart';

/// Chips de origen en la cabecera del editor: texto e icono según el origen,
/// ninguno en Gen 3, y sin desbordes a 320 y 1280 en es/en.
/// Captura offscreen: `flutter test test/origin_chip_test.dart --dart-define=ORIGIN_SHOTS=true`
/// escribe `.scratch/check/origin-chips.png`.
const _shots = bool.fromEnvironment('ORIGIN_SHOTS');

Pkm mon(PkFormat f, int version, GameVersion _) {
  final pk = Pkm.fromDecrypted(f, Uint8List(f.partySize));
  pk.species = 25;
  pk.exp = Species.expForLevel(25, 30);
  pk.version = version;
  pk.otName = 'ASH';
  pk.tid = 12345;
  pk.sid = 54321;
  pk.pid = 0x1234ABCD;
  pk.gender = 0;
  return pk;
}

Widget app(GameVersion game, Pkm pk, {Locale locale = const Locale('es'), ThemeData? theme}) => ProviderScope(
      child: MaterialApp(
        theme: theme ?? AppTheme.light(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PokemonEditorScreen(game: game, initial: pk, slotLabel: 'Equipo, hueco 1'),
      ),
    );

Future<void> size(WidgetTester t, Size s) async {
  t.view.physicalSize = s;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

void main() {
  final gb = (PkFormat.pk7, 41, GameVersion.ultraSunUltraMoon);
  final go = (PkFormat.pk8, 34, GameVersion.swordShield);
  final galar = (PkFormat.pk8, 44, GameVersion.swordShield);
  final gen3 = (PkFormat.pk3, 3, GameVersion.emerald);

  Future<void> pump(WidgetTester t, (PkFormat, int, GameVersion) c, {Locale l = const Locale('es')}) async {
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(app(c.$3, mon(c.$1, c.$2, c.$3), locale: l));
    await t.pump();
  }

  testWidgets('GB: «Símbolo de Game Boy · Pokémon Cristal (Consola Virtual)»', (t) async {
    await size(t, const Size(1280, 900));
    await pump(t, gb);
    expect(find.byKey(const ValueKey('origin-chip')), findsOneWidget);
    expect(find.text('Símbolo de Game Boy · Pokémon Cristal (Consola Virtual)'), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('origin-chip')), matching: find.byType(OriginGlyph)), findsOneWidget);
    expect(tester(t, find.byType(OriginGlyph)).symbol, OriginSymbol.gameBoy);
  });

  testWidgets('GO y Galar (en inglés)', (t) async {
    await size(t, const Size(1280, 900));
    await pump(t, go, l: const Locale('en'));
    expect(find.text('GO symbol · Pokémon GO'), findsOneWidget);
    expect(tester(t, find.byType(OriginGlyph)).symbol, OriginSymbol.goSymbol);
    await pump(t, galar, l: const Locale('en'));
    expect(find.text('Galar symbol · Pokémon Sword'), findsOneWidget);
    expect(tester(t, find.byType(OriginGlyph)).symbol, OriginSymbol.galar);
    expect(find.byKey(const ValueKey('battle-ready-chip')), findsNothing);
  });

  testWidgets('Listo para combatir: chip aparte en Espada/Escudo', (t) async {
    await size(t, const Size(1280, 900));
    final pk = mon(PkFormat.pk8, 44, GameVersion.swordShield)..data[0xDF] = 44;
    await t.pumpWidget(app(GameVersion.swordShield, pk, locale: const Locale('en')));
    await t.pump();
    expect(find.text('Battle-ready'), findsOneWidget);
    expect(find.text('Galar symbol · Pokémon Sword'), findsOneWidget);
  });

  testWidgets('Gen 3: sin chip', (t) async {
    await size(t, const Size(1280, 900));
    await pump(t, gen3);
    expect(find.byKey(const ValueKey('origin-chip')), findsNothing);
    expect(find.byKey(const ValueKey('battle-ready-chip')), findsNothing);
  });

  testWidgets('mantener pulsado el chip muestra la explicación', (t) async {
    await size(t, const Size(1280, 900));
    await pump(t, go, l: const Locale('en'));
    await t.longPress(find.byKey(const ValueKey('origin-chip')));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('caught in Pokémon GO'), findsWidgets);
    await t.pumpAndSettle(const Duration(seconds: 3));
  });

  for (final w in [320.0, 1280.0]) {
    for (final l in ['es', 'en']) {
      testWidgets('sin desbordes a ${w.toInt()} dp ($l)', (t) async {
        await size(t, Size(w, 900));
        // Otras partes del editor de Gen 3/7 desbordan 1 px a 320 dp en español (ya pasaba sin chips): el chip no debe
        // añadir nada, así que se compara con el mismo formato sin chip (versión 3 = sin símbolo).
        for (final c in [go, galar, gb]) {
          await pump(t, (c.$1, 3, c.$3), l: Locale(l));
          final base = t.takeException()?.toString();
          await pump(t, c, l: Locale(l));
          expect(t.takeException()?.toString(), base, reason: '$c');
          final chip = find.byKey(const ValueKey('origin-chip'));
          expect(chip, findsOneWidget);
          expect(t.getRect(chip).right, lessThanOrEqualTo(w), reason: '$c');
        }
        final pk = mon(PkFormat.pk8, 44, GameVersion.swordShield)..data[0xDF] = 44;
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(app(GameVersion.swordShield, pk, locale: Locale(l)));
        await t.pump();
        expect(t.takeException(), isNull);
        expect(t.getRect(find.byKey(const ValueKey('battle-ready-chip'))).right, lessThanOrEqualTo(w));
      });
    }
  }

  testWidgets('captura offscreen de 4 cabeceras', skip: !_shots, (t) async {
    final flutterRoot = io.Platform.environment['FLUTTER_ROOT'];
    for (final (family, file) in [
      ('Manrope', 'assets/fonts/Manrope.ttf'),
      ('Bricolage', 'assets/fonts/BricolageGrotesque.ttf'),
      ('NotoSansSymbols', 'assets/fonts/NotoSansSymbols-Subset.ttf'),
      if (flutterRoot != null) ('MaterialIcons', '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'),
    ]) {
      final f = io.File(file);
      if (f.existsSync()) await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
    }
    await size(t, const Size(760, 330));
    final images = <ui.Image>[];
    for (final c in [gen3, go, galar, gb]) {
      final key = GlobalKey();
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(RepaintBoundary(key: key, child: app(c.$3, mon(c.$1, c.$2, c.$3), locale: const Locale('en'))));
      await t.pump();
      final ro = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      images.add((await t.runAsync(() => ro.toImage(pixelRatio: 1.5)))!);
    }
    final w = images.first.width, h = (images.first.height * 0.45).round();
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    for (var i = 0; i < images.length; i++) {
      // Solo la franja de la cabecera: desde el título hasta debajo de los chips.
      canvas.drawImageRect(images[i], Rect.fromLTWH(0, images[i].height * 0.08, w.toDouble(), h.toDouble()),
          Rect.fromLTWH(0, i * h.toDouble(), w.toDouble(), h.toDouble()), Paint());
    }
    final out = await t.runAsync(() async => (await (await rec.endRecording().toImage(w, h * images.length)).toByteData(format: ui.ImageByteFormat.png))!);
    final file = io.File('../../.scratch/check/origin-chips.png')..createSync(recursive: true);
    file.writeAsBytesSync(out!.buffer.asUint8List());
  });
}

OriginGlyph tester(WidgetTester t, Finder f) => t.widget<OriginGlyph>(f.first);
