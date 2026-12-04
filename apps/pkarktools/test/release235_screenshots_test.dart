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
import 'package:pkarktools/data/update/app_update.dart' show MemoryUpdateStore;
import 'package:pkarktools/data/update/champions_meta.dart';
import 'package:pkarktools/providers.dart';
import 'package:pkcore/pkcore.dart';

import 'arca_folder_test.dart' show memoryDb;
import 'shots_i18n.dart';

/// Capturas de la 2.3.5 (`<SHOTS_OUT>/v2.3.5/*.png`, escritorio y móvil), offscreen:
///
///   flutter test test/release235_screenshots_test.dart --dart-define=SHOTS_V235=true
///
/// Sin la define se omite (el CI no reescribe capturas).
const _enabled = bool.fromEnvironment('SHOTS_V235');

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

GlobalDex _bondDex() => GlobalDex.build([
  DexSource(
    id: 1,
    game: GameVersion.ultraSunUltraMoon,
    trainer: 'ASH',
    scan: SaveDexScan(
      game: GameVersion.ultraSunUltraMoon,
      hasPokedex: true,
      caught: {658},
      specimens: const [
        DexSpecimen(species: 658, form: 1, level: 36, box: -1, slot: 0),
        DexSpecimen(species: 658, form: 0, level: 40, box: 0, slot: 1),
      ],
    ),
  ),
]);

void main() {
  testWidgets('capturas de la 2.3.5', skip: !_enabled, timeout: const Timeout(Duration(minutes: 20)), (tester) async {
    await _loadFonts();
    HttpOverrides.global = null;
    final cacheDir = Directory('../../.scratch/sprite-cache')..createSync(recursive: true);
    SpriteCache.instance = SpriteCache(directory: () async => cacheDir);
    addTearDown(tester.view.reset);
    final tmp = Directory('../../.scratch/tmp/release235-shots')..createSync(recursive: true);
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
    tmp.createSync(recursive: true);
    final repo = ArcaRepository(memoryDb(), ArcaFolder(IoFolderFs(tmp)));
    final store = TeamStore(repo.folder);
    await tester.runAsync(
      () => store.save(
        ChampionsTeam(
          name: 'Rain',
          members: [
            _set('Typhlosion-Hisui @ Choice Specs\nAbility: Blaze\nEVs: 32 SpA / 32 Spe / 2 HP\nModest Nature\n- Eruption\n- Shadow Ball\n- Heat Wave\n- Protect'),
            _set('Ninetales-Alola @ Light Clay\nAbility: Snow Warning\nEVs: 32 HP / 32 SpD / 2 Spe\nTimid Nature\n- Blizzard\n- Aurora Veil\n- Moonblast\n- Protect'),
            _set('Garchomp @ Garchompite\nAbility: Rough Skin\nEVs: 2 HP / 32 Atk / 32 Spe\nJolly Nature\n- Earthquake\n- Dragon Claw\n- Rock Slide\n- Protect'),
            _set('Pelipper @ Damp Rock\nAbility: Drizzle\nEVs: 32 HP / 32 SpA / 2 SpD\nModest Nature\n- Hurricane\n- Weather Ball\n- Wide Guard\n- Protect'),
            _set('Incineroar @ Sitrus Berry\nAbility: Intimidate\nEVs: 32 HP / 32 SpD / 2 Spe\nCareful Nature\n- Fake Out\n- Flare Blitz\n- Parting Shot\n- Taunt'),
          ],
        ),
      ),
    );
    final metaStore = MemoryUpdateStore()
      ..values[ChampionsMetaUpdater.keyJson] = File('../../data/champions/meta.json').readAsStringSync()
      ..values[ChampionsMetaUpdater.keyCheckedAt] = DateTime.now().toUtc().toIso8601String();
    final emptyStore = MemoryUpdateStore()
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
      shotFile('v2.3.5/$name').writeAsBytesSync(png!.buffer.asUint8List());
    }

    Future<void> open(String at, Size size, {bool empty = false}) async {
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
              globalDexProvider.overrideWith((ref) async => at.startsWith('/dex') ? _bondDex() : GlobalDex.build(const [])),
              championsMetaUpdaterProvider.overrideWithValue(
                ChampionsMetaUpdater(store: empty ? emptyStore : metaStore, fetch: (_) async => throw const SocketException('x')),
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

    Future<void> teamList(Size size, String name) async {
      await open('/competitivo/equipos', size);
      await settle(80);
      await tapKey('team-Rain');
      await write(name);
    }

    await teamList(const Size(1440, 640), '01_team_list');
    await teamList(const Size(360, 1300), 'phone_01_team_list');
    // Editor de miembro.
    Future<void> member(Size size, String name) async {
      await open('/competitivo/equipos', size);
      await settle(80);
      await tapKey('team-Rain');
      await tapKey('member-2-0');
      await tapKey('member2-sets-tile');
      await write(name);
    }

    await member(const Size(1440, 1450), '02_member_editor');
    await member(const Size(360, 2450), 'phone_02_member_editor');
    // Selector de objeto (móvil).
    await open('/competitivo/equipos', const Size(360, 2900));
    await settle(80);
    await tapKey('team-Rain');
    await tapKey('member-2-0');
    final itemField = find.descendant(of: find.byKey(const ValueKey('member2-item')), matching: find.byType(TextField)).first;
        await tester.tap(itemField);
    await tester.enterText(itemField, 'greninj');
    await settle(10);
    await write('phone_03_item_picker');
    await open('/competitivo/danio', const Size(1440, 1000));
    await settle(30);
    await tapKey('atk-from-teams');
    await settle(30);
    await tapKey('team-pick-2');
    await tapKey('def-from-teams');
    await settle(30);
    await tapKey('team-pick-3');
    await write('04_damage_calculator');
    await open('/competitivo/top', const Size(1440, 700));
    await write('05_top_tournaments');
    await open('/competitivo/top', const Size(360, 800));
    await write('phone_05_top_tournaments');
    await open('/dex/especie/658', const Size(1440, 1250));
    await write('06_dex_greninja_bond');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 2));
  });
}
