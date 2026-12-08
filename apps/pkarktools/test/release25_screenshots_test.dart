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
import 'package:pkarktools/data/sprites/sprite_cache.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/providers.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/common/game_icons.dart';
import 'package:pkarktools/ui/detail/pokemon_views.dart';
import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'arca_folder_test.dart' show memoryDb;
import 'shots_i18n.dart';

/// Capturas de la 2.5 (selección múltiple, envío a otra partida, mochila, medallas y
/// Pokédex, evolución por intercambio) con los sprites, iconos de objetos y medallas
/// reales (la caché se llena con `SpriteCache.downloadAll`, como en las demás capturas):
///
///   flutter test test/release25_screenshots_test.dart --dart-define=SHOTS_V25=true \
///       --dart-define=SHOTS_LANG=es --dart-define=SHOTS_OUT=../../.scratch/check
///
/// Sin la define se omite (el CI no reescribe capturas).
const _enabled = bool.fromEnvironment('SHOTS_V25');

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
  testWidgets('capturas de la 2.5', skip: !_enabled, timeout: const Timeout(Duration(minutes: 30)), (tester) async {
    await _loadFonts();
    HttpOverrides.global = null;
    final cacheDir = Directory('../../.scratch/sprite-cache')..createSync(recursive: true);
    SpriteCache.instance = SpriteCache(directory: () async => cacheDir);
    await tester.runAsync(() => SpriteCache.instance.downloadAll());
    addTearDown(tester.view.reset);

    // ---- partidas de ejemplo (entrenadores ficticios)
    final hgss = SaveEditor.open(SyntheticSaves.gen4(
      layout: Gen4Layout.hgss,
      trainer: const SynthTrainer(name: 'Ethan', tid: 4242, sid: 31337),
      party: const [SynthMon(157, level: 38), SynthMon(25, level: 22), SynthMon(183, level: 19)],
    ));
    // Pokémon legales (de la Living Dex) para la caja 1: Typhlosion, Pikachu…
    final legal = LivingDex.generate(hgss, LivingDex.plan(hgss), language: 2, random: Random(4), today: DateTime(2026, 11, 29)).pokemon;
    Pkm mon(int species, {int level = 0, int item = 0}) {
      final pk = legal.firstWhere((p) => p.species == species && p.form == 0).clone()..dataGame = GameVersion.heartGoldSoulSilver;
      if (level > 0) pk.level = level;
      if (item != 0) pk.heldItem = item;
      pk.refreshPartyStats();
      pk.refreshChecksum();
      return pk;
    }

    // Caja 1 (6 por fila): como la maqueta, con los elegidos mezclados con otros.
    const order = [157, 25, 54, 39, 152, 183, 1, 122, 63, 130, 4, 7, 64, 95, 75, 93, 133, 143];
    final levels = {157: 38, 25: 22, 39: 15, 183: 19, 64: 20, 95: 34, 75: 28};
    for (var i = 0; i < order.length; i++) {
      final sp = order[i];
      hgss.set(SlotRef.box(0, i), mon(sp, level: levels[sp] ?? 0, item: sp == 95 ? 233 : (sp == 183 ? 261 : 0)));
    }
    // ignore: avoid_print
    print('STEP boxes');
    // Mochila, medallas de Johto (6/8) y algo de Pokédex.
    final pouches = hgss.readInventory()!;
    int idOf(InventoryPouch p, String n) => p.legalItems.firstWhere((id) => GameStrings.itemFor(id, GameVersion.heartGoldSoulSilver, DataLanguage.en) == n);
    InventoryPouch pouchOf(String t) => pouches.firstWhere((p) => p.type == t);
    hgss.writeInventory([
      for (final p in pouches)
        switch (p.type) {
          'Medicine' => p.withItems([
              InventoryItem(idOf(pouchOf('Medicine'), 'Potion'), 20),
              InventoryItem(idOf(pouchOf('Medicine'), 'Super Potion'), 35),
              InventoryItem(idOf(pouchOf('Medicine'), 'Revive'), 12),
            ]),
          'Items' => p.withItems([InventoryItem(idOf(pouchOf('Items'), 'Repel'), 5)]),
          _ => p,
        },
    ]);
    // ignore: avoid_print
    print('STEP inv');
    SetBadgesEdit({for (final d in BadgeTables.johto.take(6)) d.key: true}).applyTo(hgss);
    final dex = hgss.pokedex!;
    for (var s = 1; s <= 493; s++) {
      if (s % 7 != 0 && s % 5 != 0) dex.apply(DexEntry(s, seen: true, caught: s % 3 == 0));
    }
    final b2w2 = SyntheticSaves.gen5(
      layout: Gen5Layout.b2w2,
      trainer: const SynthTrainer(name: 'Hilda', tid: 51023, sid: 777, versionId: 22),
      party: const [SynthMon(25, level: 12)],
    );

    final repo = ArcaRepository(memoryDb(), ArcaFolder(MemoryFolderFs()));
    final hg = (await tester.runAsync(() => repo.importBytes(englishBoxNames(hgss).build(), fileName: 'HeartGold.sav', origin: ImportOrigin.demo)))! as ImportAdded;
    await tester.runAsync(() => repo.importBytes(englishBoxNames(SaveEditor.open(b2w2)).build(), fileName: 'Black2.sav', origin: ImportOrigin.demo));

    // ignore: avoid_print
    print('STEP imported');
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

    Future<void> scrollTo(Finder f, {double alignment = 0.1}) async {
      await tester.ensureVisible(f);
      await tester.pump();
      await Scrollable.ensureVisible(tester.element(f), alignment: alignment, duration: Duration.zero);
      await settle(6);
    }

    Finder slot(int i) => find.byType(BoxSlot).at(i);
    final saveRoute = '/arca/save/${hg.slotId}';
    const phone = Size(360, 800);

    // ignore: avoid_print
    print('STEP shot1');
    await open(saveRoute, phone);
    await scrollTo(slot(0), alignment: 0.25);
    await tester.longPress(slot(0));
    await tester.pump();
    for (final i in [1, 3, 5]) {
      await tester.tap(slot(i));
      await tester.pump();
    }
    await scrollTo(slot(0), alignment: 0.25);
    await write('v25-1-seleccion');

    // ---- 2: enviar a otra partida (teléfono)
    await tester.tap(find.byKey(const ValueKey('sel-send')));
    await settle();
    await scrollTo(find.textContaining('Hilda').first, alignment: 0.3);
    await tester.tap(find.textContaining('Hilda').first);
    await settle(40);
    // La lista es perezosa: se desliza (fuera del selector de Pokémon) hasta que sale la vista previa.
    for (var i = 0; i < 12 && find.text(tr('Vista previa')).evaluate().isEmpty; i++) {
      await tester.dragFrom(const Offset(180, 420), const Offset(0, -420));
      await settle(4);
    }
    await scrollTo(find.text(tr('Vista previa')), alignment: 0.02);
    await tester.dragFrom(const Offset(180, 600), const Offset(0, -640));
    await settle(6);
    await write('v25-2-enviar');

    // ---- 3: mochila (teléfono)
    await open(saveRoute, phone);
    await scrollTo(find.text(tr('Inventario')), alignment: 0.3);
    await tester.tap(find.text(tr('Inventario')));
    await settle(12);
    await tester.ensureVisible(find.textContaining(tr('Botiquín')).first);
    await tester.pump();
    await tester.tap(find.textContaining(tr('Botiquín')).first);
    await settle(6);
    await tester.tap(find.byKey(const ValueKey('bag-preset-healingKit')));
    await settle(8);
    await scrollTo(find.byKey(const ValueKey('bag-fill')), alignment: 0.05);
    await write('v25-3-mochila');

    // ---- 4: medallas y Pokédex (teléfono)
    await open(saveRoute, phone);
    await scrollTo(find.text(tr('Entrenador')), alignment: 0.3);
    await tester.tap(find.text(tr('Entrenador')));
    await settle(12);
    await scrollTo(find.byKey(const ValueKey('badges-johto-title')), alignment: 0.03);
    await write('v25-4-medallas');

    // ---- 5: evolución por intercambio (teléfono): Onix con Revestimiento Metálico
    await open(saveRoute, phone);
    await scrollTo(slot(0), alignment: 0.25);
    await tester.tap(slot(13));
    await settle(30);
    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await settle(8);
    await tester.tap(find.byKey(const ValueKey('editor-evolve')));
    await settle(30);
    await write('v25-5-evolucion');

    // ---- escritorio: selección múltiple en las cajas
    await open(saveRoute, const Size(1280, 800), phone: false);
    await scrollTo(slot(0), alignment: 0.2);
    await tester.longPress(slot(0));
    await tester.pump();
    for (final i in [1, 3, 5, 12, 13]) {
      await tester.tap(slot(i));
      await tester.pump();
    }
    await scrollTo(slot(0), alignment: 0.2);
    await write('v25-desktop-seleccion');

    // ---- todas las medallas con su nombre (comprobación a la vista de cada región)
    sizeTo(const Size(720, 760), phone: false);
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: ProviderScope(
          key: UniqueKey(),
          child: MaterialApp(
            theme: AppTheme.dark(),
            locale: shotsLocale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(spacing: 6, runSpacing: 8, children: [
                  for (final d in BadgeTables.all)
                    SizedBox(
                      width: 84,
                      child: Column(children: [
                        BadgeIcon(badge: d, size: 56),
                        Text(d.nameEs, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                        Text(d.key.split('-').first, style: const TextStyle(fontSize: 9, color: Colors.grey)),
                      ]),
                    ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
    await settle();
    await write('v25-badges-todas');

    tester.platformDispatcher.clearLocalesTestValue();
    tester.platformDispatcher.clearPlatformBrightnessTestValue();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
