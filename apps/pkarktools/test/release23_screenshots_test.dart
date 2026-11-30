import 'dart:io' hide Platform;
import 'dart:io' as io show Platform;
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
import 'package:pkarktools/data/folder/folder_fs.dart';
import 'package:pkarktools/data/sprites/sprite_cache.dart';
import 'package:pkarktools/data/team_store.dart';
import 'package:pkarktools/data/tracking_store.dart';
import 'package:pkarktools/data/update/app_update.dart' show MemoryUpdateStore;
import 'package:pkarktools/data/update/champions_meta.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/providers.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/editor/pokemon_editor.dart';
import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'arca_folder_test.dart' show memoryDb;
import 'global_search_ui_test.dart' show sampleDex;
import 'shots_i18n.dart';

/// Capturas de la 2.3 (`<SHOTS_OUT>/v2.3/*.png`, escritorio y móvil), offscreen:
///
///   flutter test test/release23_screenshots_test.dart --dart-define=SHOTS_V23=true
///
/// Sin la define se omite (el CI no reescribe capturas).
const _enabled = bool.fromEnvironment('SHOTS_V23');
const _key = 'c0ffee-3039-d431';

Future<void> _loadFonts() async {
  final flutterRoot = io.Platform.environment['FLUTTER_ROOT'];
  for (final (family, file) in [
    ('Manrope', 'assets/fonts/Manrope.ttf'),
    ('Bricolage', 'assets/fonts/BricolageGrotesque.ttf'),
    ('NotoSansSymbols', 'assets/fonts/NotoSansSymbols-Subset.ttf'),
    ('NotoSansSymbols2', 'assets/fonts/NotoSansSymbols2-Subset.ttf'),
    ('NotoEmoji', 'assets/fonts/NotoEmoji-Subset.ttf'),
    if (flutterRoot != null)
      ('MaterialIcons', '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'),
  ]) {
    final f = File(file);
    if (f.existsSync()) {
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
    }
  }
}

ChampionsBuild _set(String text) => ChampionsBuild.fromShowdown(Showdown.parse(text).single)!.build;

GlobalDex _trackedDex() {
  final route = RibbonMaster.route(25, 0)!;
  final first = route.steps.firstWhere((s) => s.ribbons.any((r) => r.counts)).ribbons.firstWhere((r) => r.counts).key;
  final sp = DexSpecimen(species: 25, level: 30, box: 1, slot: 4, nickname: 'Chispa', key: _key, ribbons: [first]);
  const game = GameVersion.emerald;
  return GlobalDex.build([
    DexSource(id: 1, game: game, trainer: 'MAY', scan: SaveDexScan(game: game, specimens: [sp])),
  ]);
}

void main() {
  testWidgets('capturas de la 2.3', skip: !_enabled, timeout: const Timeout(Duration(minutes: 20)), (tester) async {
    await _loadFonts();
    HttpOverrides.global = null;
    final cacheDir = Directory('../../.scratch/sprite-cache')..createSync(recursive: true);
    SpriteCache.instance = SpriteCache(directory: () async => cacheDir);
    addTearDown(tester.view.reset);
    final tmp = Directory('../../.scratch/tmp/release23-shots')..createSync(recursive: true);
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
    tmp.createSync(recursive: true);
    final repo = ArcaRepository(memoryDb(), ArcaFolder(IoFolderFs(tmp)));
    final xd = await tester.runAsync(
      () => repo.importBytes(
        SyntheticSaves.xd(
          party: const [
            SynthGcMon(133, level: 25, nickname: 'EON'),
            SynthGcMon(37, level: 20, shadow: 1),
            SynthGcMon(216, level: 15, shadow: 2),
            SynthGcMon(363, level: 18, shadow: 1, gauge: 300),
          ],
          boxes: const {
            0: [SynthGcMon(27, level: 23), SynthGcMon(179, level: 18, shadow: 1), SynthGcMon(296, level: 18, shadow: 2)],
          },
        ),
        fileName: 'xd.gci',
        origin: ImportOrigin.demo,
      ),
    );
    final xdSlot = (await tester.runAsync(() => repo.snapshot((xd! as ImportAdded).snapshotId)))!.slotId;
    final colo = await tester.runAsync(
      () => repo.importBytes(
        SyntheticSaves.colosseum(trainer: const SynthTrainer(name: 'WES', tid: 4321, sid: 8765)),
        fileName: 'colosseum.gci',
        origin: ImportOrigin.demo,
      ),
    );
    final coloSlot = (await tester.runAsync(() => repo.snapshot((colo! as ImportAdded).snapshotId)))!.slotId;
    final swsh = await tester.runAsync(
      () => repo.importBytes(
        SyntheticSaves.swordShield(
          party: const [SynthMon(25, level: 30, shiny: true), SynthMon(6, level: 50, shiny: true), SynthMon(133, level: 12)],
          boxNames: [for (var i = 1; i <= 32; i++) 'Box $i'],
          boxes: const {
            0: [SynthMon(448, level: 40, shiny: true), SynthMon(94, level: 35), SynthMon(445, level: 48, shiny: true)],
          },
        ),
        fileName: 'swsh.bin',
        origin: ImportOrigin.demo,
      ),
    );
    final swshSlot = (await tester.runAsync(() => repo.snapshot((swsh! as ImportAdded).snapshotId)))!.slotId;
    final store = TeamStore(repo.folder);
    await tester.runAsync(
      () => store.save(
        ChampionsTeam(
          name: 'Rain',
          members: [
            _set('Pelipper @ Damp Rock\nAbility: Drizzle\nEVs: 32 HP / 32 SpA / 2 SpD\nModest Nature\n- Hurricane\n- Weather Ball'),
            _set('Archaludon @ Life Orb\nAbility: Stamina\nEVs: 32 SpA / 32 Spe / 2 HP\nModest Nature\n- Electro Shot\n- Flash Cannon'),
            _set('Garchomp @ Choice Scarf\nAbility: Rough Skin\nEVs: 2 HP / 32 Atk / 32 Spe\nJolly Nature\n- Earthquake\n- Dragon Claw'),
            _set('Incineroar @ Sitrus Berry\nAbility: Intimidate\nEVs: 32 HP / 32 SpD / 2 Spe\nCareful Nature\n- Fake Out\n- Flare Blitz'),
          ],
        ),
      ),
    );
    await tester.runAsync(() => TrackingStore(repo.folder).save(TrackingFile([TrackedPokemon(key: _key, species: 25, nickname: 'Chispa')])));
    final metaStore = MemoryUpdateStore()
      ..values[ChampionsMetaUpdater.keyJson] = File('../../data/champions/meta.json').readAsStringSync()
      ..values[ChampionsMetaUpdater.keyCheckedAt] = DateTime.now().toUtc().toIso8601String();

    Future<void> settle([int frames = 25]) async {
      for (var i = 0; i < frames; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    final boundary = GlobalKey();
    Future<void> write(String name) async {
      await settle(6);
      final ro = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final png = await tester.runAsync(() async {
        final image = await ro.toImage(pixelRatio: 1.5);
        return image.toByteData(format: ui.ImageByteFormat.png);
      });
      shotFile('v2.3/$name').writeAsBytesSync(png!.buffer.asUint8List());
    }

    Future<void> open(String at, Size size) async {
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2;
      tester.platformDispatcher.localesTestValue = [shotsLocale];
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: ProviderScope(
            key: UniqueKey(),
            overrides: [
              arcaRepositoryProvider.overrideWithValue(repo),
              globalDexProvider.overrideWith((ref) async => at.startsWith('/cintas') ? _trackedDex() : sampleDex()),
              championsMetaUpdaterProvider.overrideWithValue(
                ChampionsMetaUpdater(store: metaStore, fetch: (_) async => throw const SocketException('x')),
              ),
            ],
            child: PKArkToolsApp(initialLocation: at),
          ),
        ),
      );
      await settle();
    }

    Future<void> tapKey(String k) async {
      final f = find.byKey(ValueKey(k));
      await tester.ensureVisible(f);
      await tester.pump();
      await tester.tap(f);
      await settle(8);
    }

    const desktop = Size(1440, 900);
    const phone = Size(360, 780);
    // Competitivo.
    Future<void> expandFirst() async {
      final f = find.byKey(const ValueKey('top-usage-1'));
      await tester.tap(f);
      await settle(8);
    }

    await open('/competitivo/top', const Size(1440, 4000));
    await expandFirst();
    await write('01_top');
    await open('/competitivo/top', const Size(1440, 2200));
    await tapKey('top-tab-teams');
    await write('01b_top_teams');
    await tapKey('top-tab-winners');
    await write('01c_top_winners');
    await open('/competitivo/top', const Size(360, 4200));
    await expandFirst();
    await write('phone_01_top');
    await open('/competitivo/estadisticas', const Size(1440, 2600));
    await tester.drag(find.byKey(const ValueKey('stats-slider-0')), const Offset(120, 0));
    await tester.drag(find.byKey(const ValueKey('stats-slider-5')), const Offset(400, 0));
    await settle(4);
    await tapKey('stats-add-target');
    await tapKey('stats-add-outspeed');
    await tapKey('stats-add-target');
    await tapKey('stats-add-survive');
    await write('02_stats_sliders_targets');
    await open('/competitivo/estadisticas', const Size(360, 1700));
    await tester.drag(find.byKey(const ValueKey('stats-slider-0')), const Offset(60, 0));
    await settle(4);
    await write('phone_02_stats_sliders');
    await open('/competitivo/danio', const Size(1440, 1300));
    await write('03_damage_calculator');
    await open('/competitivo/equipos', desktop);
    await tapKey('team-Rain');
    await tapKey('team-coverage');
    await write('04_team_coverage');
    await open('/competitivo/velocidad', const Size(1440, 1300));
    await tapKey('speed-scarf');
    await write('05_speed_order');
    // Cintas.
    await open('/cintas/seguimiento', desktop);
    await write('06_ribbon_tracking');
    await open('/cintas/seguimiento', phone);
    await write('phone_06_ribbon_tracking');
    await open('/cintas/seguimiento/$_key', const Size(1440, 1300));
    await tapKey('rt-tab-route');
    await write('07_ribbon_route');
    // Arca.
    await open('/arca/buscar', desktop);
    await write('08_global_search');
    await open('/arca/buscar', phone);
    await write('phone_08_global_search');
    await open('/dex', desktop);
    await write('09_dex_all_saves');
    await open('/arca/save/$swshSlot', const Size(1440, 1500));
    await write('10_box_marks_shiny');
    await open('/arca/save/$xdSlot', const Size(1440, 1500));
    await write('11_box_marks_shadow');
    // Editor con chips de origen.
    tester.view.physicalSize = const Size(2880, 1800);
    tester.view.devicePixelRatio = 2;
    final pk = Pkm.fromDecrypted(PkFormat.pk8, Uint8List(PkFormat.pk8.partySize))
      ..species = 25
      ..version = 34
      ..otName = 'ASH'
      ..tid = 12345
      ..sid = 54321
      ..pid = 0x1234ABCD
      ..gender = 0;
    pk.exp = Species.expForLevel(25, 30);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: ProviderScope(
          child: MaterialApp(
            theme: AppTheme.dark(),
            locale: shotsLocale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PokemonEditorScreen(game: GameVersion.swordShield, initial: pk, slotLabel: 'Party, slot 1'),
          ),
        ),
      ),
    );
    await settle();
    await write('12_editor_origin_chips');
    // Living Dex en Colosseum.
    await open('/arca/save/$coloSlot', const Size(1440, 1500));
    await tapKey('livingDexButton');
    await tapKey('livingDexNormal');
    final go = find.text(tr('Generar y guardar', 'Generate and save'));
    if (go.evaluate().isNotEmpty) await tester.tap(go);
    for (var i = 0; i < 60 && find.byKey(const Key('livingDexSummary')).evaluate().isEmpty; i++) {
      await settle(10);
    }
    await settle(20);
    await write('13_living_dex_colosseum');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
