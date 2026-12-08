import 'dart:convert';
import 'dart:io' hide Platform;
import 'dart:io' as io show Platform;
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/app.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/memory_folder_fs.dart';
import 'package:pkarktools/data/heavy.dart';
import 'package:pkarktools/data/sprites/sprite_cache.dart';
import 'package:pkarktools/providers.dart';
import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'arca_folder_test.dart' show memoryDb;
import 'shots_i18n.dart';

/// Capturas de la 2.7 (Tu colección: Banco, variantes vinculadas, Living Dex con lo que tienes y Salón de la Fama) con los
/// sprites reales (la caché se llena con `SpriteCache.downloadAll`, como en las demás capturas):
///
///   flutter test test/release27_screenshots_test.dart --dart-define=SHOTS_V27=true \
///       --dart-define=SHOTS_LANG=es --dart-define=SHOTS_OUT=../../.scratch/check
///
/// Sin la define se omite (el CI no reescribe capturas).
const _enabled = bool.fromEnvironment('SHOTS_V27');

Future<void> _loadFonts() async {
  final flutterRoot = io.Platform.environment['FLUTTER_ROOT'];
  for (final (family, file) in [
    ('Manrope', 'assets/fonts/Manrope.ttf'),
    ('Bricolage', 'assets/fonts/BricolageGrotesque.ttf'),
    ('NotoSansSymbols', 'assets/fonts/NotoSansSymbols-Subset.ttf'),
    ('NotoSansSymbols2', 'assets/fonts/NotoSansSymbols2-Subset.ttf'),
    if (flutterRoot != null) ('MaterialIcons', '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'),
  ]) {
    final f = File(file);
    if (f.existsSync()) await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
  }
}

void main() {
  testWidgets('capturas de la 2.7', skip: !_enabled, timeout: const Timeout(Duration(minutes: 30)), (tester) async {
    await _loadFonts();
    HttpOverrides.global = null;
    heavyInIsolate = false;
    addTearDown(() => heavyInIsolate = true);
    final cacheDir = Directory('../../.scratch/sprite-cache')..createSync(recursive: true);
    SpriteCache.instance = SpriteCache(directory: () async => cacheDir);
    await tester.runAsync(() => SpriteCache.instance.downloadAll());
    addTearDown(tester.view.reset);

    final today = DateTime(2026, 11, 29);
    // ---- Platino de la entrenadora ficticia DAWN, con la Living Dex jugada
    final dawn = SaveEditor.open(SyntheticSaves.gen4(layout: Gen4Layout.pt, trainer: const SynthTrainer(name: 'DAWN', tid: 4242, sid: 31337)));
    LivingDex.apply(dawn, LivingDex.plan(dawn), language: 2, random: Random(3), today: today);
    final dawnBytes = englishBoxNames(dawn).build();

    // ---- Banco: «Favoritos» (variocolores incluidos) y «Gen 4»
    Pkm pick(SaveEditor ed, int species) {
      for (var b = 0; b < ed.boxCount; b++) {
        for (var s = 0; s < ed.boxSlotCount; s++) {
          final pk = ed.get(SlotRef.box(b, s));
          if (pk != null && pk.species == species && pk.form == 0) return pk;
        }
      }
      throw StateError('sin $species');
    }

    final repo = ArcaRepository(memoryDb(), ArcaFolder(MemoryFolderFs()));
    BankBox boxOf(String id, String name, int position, List<int> species) {
      final box = BankBox(id: id, name: name, position: position);
      for (var i = 0; i < species.length; i++) {
        box.slots[i] = BankSlot.of(pick(dawn, species[i]), GameVersion.platinum, source: '${tr('Platino', 'Platinum')} · DAWN', addedAt: DateTime.utc(2026, 11, 29));
      }
      return box;
    }

    final favoritos = boxOf('fav00001', tr('Favoritos', 'Favorites'), 0, [157, 160, 154, 445, 448, 94, 6, 25, 131, 143, 197, 196]);
    final gen4 = boxOf('gen00002', 'Gen 4', 1, [387, 390, 393, 483, 484, 487]);
    // Un Pokémon del Banco que también está (con menos nivel) en la partida: variantes.
    final fav = favoritos.slots[3]!.toPkm();
    Future<void> writeBox(BankBox b) => repo.folder.writeReplace('Bank/${b.id}.json', Uint8List.fromList(utf8.encode(BankCodec.encode(b))));

    final imp = (await tester.runAsync(() async {
      await writeBox(favoritos);
      await writeBox(gen4);
      return repo.importBytes(dawnBytes, fileName: 'Platinum.sav', origin: ImportOrigin.demo);
    }))! as ImportAdded;
    // La copia del Banco gana niveles respecto a la partida (la partida subió después): se suben en la partida.
    final dawn2 = SaveEditor.open(dawnBytes);
    SlotRef? where;
    for (var b = 0; b < dawn2.boxCount && where == null; b++) {
      for (var s = 0; s < dawn2.boxSlotCount; s++) {
        final pk = dawn2.get(SlotRef.box(b, s));
        if (pk != null && pk.pid == fav.pid && pk.species == fav.species) {
          where = SlotRef.box(b, s);
          break;
        }
      }
    }
    final lower = dawn2.get(where!)!.clone()..exp = Species.expForLevel(fav.species, 41);
    lower.refreshPartyStats();
    dawn2.set(where, lower);
    // En la partida queda con nivel 41 y el Banco guarda la copia de nivel 50 (la más avanzada).
    final higher = fav.clone()..exp = Species.expForLevel(fav.species, 50);
    higher.refreshPartyStats();
    favoritos.slots[3] = BankSlot.of(higher, GameVersion.platinum, source: '${tr('Platino', 'Platinum')} · DAWN', addedAt: DateTime.utc(2026, 11, 29));
    await tester.runAsync(() async {
      await writeBox(favoritos);
      await repo.saveEdited(dawn2.buildVerified(), slotId: imp.slotId, fileName: 'Platinum.sav', note: 'prueba');
    });

    // ---- HeartGold de ETHAN, vacío (destino de la Living Dex con lo que tienes)
    final ethan = SaveEditor.open(SyntheticSaves.gen4(layout: Gen4Layout.hgss, trainer: const SynthTrainer(name: 'ETHAN', tid: 4242, sid: 31337)));
    await tester.runAsync(() => repo.importBytes(englishBoxNames(ethan).build(), fileName: 'HeartGold.sav', origin: ImportOrigin.demo));

    // ---- Salón de la Fama: Esmeralda y Rojo Fuego (Gen 3, sin fecha) y X/Y (Gen 6, con fecha)
    Uint8List gba(GameVersion g, String name, List<List<(int, int, String)>> teams) {
      final raw = Uint8List.fromList(SyntheticSaves.gen3(game: g, trainer: SynthTrainer(name: name, tid: 4242, sid: 31337)));
      for (var e = 0; e < teams.length; e++) {
        for (var m = 0; m < teams[e].length; m++) {
          final (national, level, nick) = teams[e][m];
          final o = 0x1C000 + e * 0x78 + m * 0x14;
          raw.buffer.asByteData()
            ..setUint16(o, 4242, Endian.little)
            ..setUint16(o + 2, 31337, Endian.little)
            ..setUint32(o + 4, 0x12345678 + m, Endian.little)
            ..setUint16(o + 8, (level << 9) | SpeciesConvert.gen3FromNational(national), Endian.little);
          raw.setRange(o + 10, o + 20, StringCodec.encodeG3(nick, 10));
        }
      }
      return raw;
    }

    final emerald = gba(GameVersion.emerald, 'MAY', [
      [(254, 52, 'SCEPTILE'), (260, 50, 'SWAMPERT'), (257, 51, 'BLAZIKEN'), (282, 49, 'GARDEVOIR'), (306, 50, 'AGGRON'), (359, 48, 'ABSOL')],
      [(258, 62, 'MUDKIP'), (305, 60, 'LAIRON'), (330, 61, 'FLYGON'), (373, 63, 'SALAMENCE'), (350, 62, 'MILOTIC'), (376, 64, 'METAGROSS')],
    ]);
    final firered = gba(GameVersion.fireRedLeafGreen, 'RED', [
      [(6, 60, 'CHARIZARD'), (9, 58, 'BLASTOISE'), (3, 57, 'VENUSAUR'), (25, 55, 'PIKACHU'), (143, 56, 'SNORLAX'), (130, 54, 'GYARADOS')],
    ]);
    final xy = SyntheticSaves.ctr(layout: CtrLayout.xy, trainer: const SynthTrainer(name: 'SERENA', tid: 4242, sid: 31337));
    {
      final bd = xy.buffer.asByteData();
      void put(int entry, int member, int species, int level, int day, int month, int year) {
        final base = 0x19400 + entry * (6 * 0x48 + 4);
        final o = base + member * 0x48;
        bd
          ..setUint16(o, species, Endian.little)
          ..setUint16(o + 0x10, 4242, Endian.little)
          ..setUint16(o + 0x12, 31337, Endian.little)
          ..setUint32(o + 0x14, (level << 7) | (1 << 5), Endian.little);
        for (var i = 0; i < 'SERENA'.length; i++) {
          bd.setUint16(o + 0x30 + i * 2, 'SERENA'.codeUnitAt(i), Endian.little);
        }
        bd.setUint32(base + 6 * 0x48, (1 << 31) | (day << 26) | (month << 22) | (year << 14), Endian.little);
      }

      var m = 0;
      for (final sp in [658, 681, 475, 445, 6, 700]) {
        put(0, m++, sp, 52 + m, 12, 10, 13);
      }
    }
    await tester.runAsync(() async {
      await repo.importBytes(emerald, fileName: 'Emerald.sav', origin: ImportOrigin.demo);
      await repo.importBytes(firered, fileName: 'FireRed.sav', origin: ImportOrigin.demo);
      await repo.importBytes(xy, fileName: 'X.sav', origin: ImportOrigin.demo);
    });
    // ignore: avoid_print
    print('STEP saves');

    final boundary = GlobalKey();
    Future<void> settle([int frames = 30]) async {
      for (var i = 0; i < frames; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> write(String name) async {
      final ro = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final png = await tester.runAsync(() async {
        final image = await ro.toImage(pixelRatio: 2);
        return image.toByteData(format: ui.ImageByteFormat.png);
      });
      shotFile(name).writeAsBytesSync(png!.buffer.asUint8List());
    }

    void sizeTo(Size size, {bool phone = true}) {
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2;
      tester.view.padding = phone ? const FakeViewPadding(top: 47 * 2, bottom: 20 * 2) : FakeViewPadding.zero;
      tester.view.viewPadding = tester.view.padding;
    }

    Future<void> open(String at, Size size, {bool phone = true}) async {
      sizeTo(size, phone: phone);
      tester.platformDispatcher.localesTestValue = [shotsLocale];
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: ProviderScope(
            key: UniqueKey(),
            overrides: [arcaRepositoryProvider.overrideWithValue(repo)],
            child: PKArkToolsApp(initialLocation: at),
          ),
        ),
      );
      await settle();
    }

    const phone = Size(360, 800);

    // ---- 1: Banco
    await open('/arca/coleccion/banco', phone);
    await write('v27-1-banco');
    await open('/arca/coleccion/banco', const Size(1280, 800), phone: false);
    await write('v27-desktop-banco');

    // ---- 2: variantes vinculadas
    await open('/arca/coleccion/variantes', phone);
    final tile = find.textContaining('Garchomp');
    await tester.scrollUntilVisible(tile, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(tile.first);
    await settle(40);
    await write('v27-2-variantes');

    // ---- 3: Living Dex con lo que tienes (HeartGold de destino; trae del Banco y de Platino)
    // Más alto que el teléfono normal para que se vean el título, la partida elegida y el plan sin desplazar.
    await open('/arca/coleccion/livingdex', const Size(360, 1320));
    await tester.tap(find.textContaining('ETHAN').first);
    await settle(120);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('old-fetch')), 200, scrollable: find.byType(Scrollable).first);
    await settle(10);
    tester.state<ScrollableState>(find.byType(Scrollable).first).position.jumpTo(0); // desde el título
    await settle(10);
    await write('v27-3-livingdex');

    // ---- 4: Salón de la Fama
    await open('/arca/coleccion/salon', phone);
    await settle(40);
    await write('v27-4-salon');

    tester.platformDispatcher.clearLocalesTestValue();
    tester.platformDispatcher.clearPlatformBrightnessTestValue();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
