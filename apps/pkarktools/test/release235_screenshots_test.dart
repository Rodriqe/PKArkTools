import 'dart:convert';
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
import 'suggested_sets_support.dart' show setsMetaJson;

/// Capturas de la 2.3.5 (`<SHOTS_OUT>/v2.3.5/*.png`, escritorio y móvil), offscreen:
///
///   flutter test test/release235_screenshots_test.dart --dart-define=SHOTS_V235=true
///
/// Sin la define se omite (el CI no reescribe capturas).
const _enabled = bool.fromEnvironment('SHOTS_V235');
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


String _meta() {
  final j = jsonDecode(setsMetaJson(tournaments: true)) as Map<String, Object?>;
  final reg = ChampionsFormat.regulation.code;
  j['generatedAt'] = '2026-12-02T12:00:00Z';
  ((j['sets']! as Map)['source'] as Map)['to'] = '2026-12-02';
  List<List<Object>> p(List<(String, double)> v) => [for (final e in v) [e.$1, e.$2]];
  Map<String, Object?> mon(int rank, String name, double u, List<(String, double)> ab, List<(String, double)> it, List<(String, double)> mv) =>
      {'rank': rank, 'name': name, 'usage': u, 'abilities': p(ab), 'items': p(it), 'moves': p(mv)};
  j['usage'] = {
    'source': {'kind': 'tournaments', 'name': 'Limitless VGC', 'url': 'https://play.limitlesstcg.com/', 'format': reg, 'tournaments': 3, 'teams': 118},
    'pokemon': [
      mon(1, 'Incineroar', 34.2, [('Intimidate', 100)], [('Sitrus Berry', 41), ('Safety Goggles', 22)], [('Fake Out', 96), ('Flare Blitz', 78), ('Parting Shot', 51)]),
      mon(2, 'Sneasler', 28.6, [('Unburden', 58), ('Poison Touch', 42)], [('White Herb', 46), ('Focus Sash', 30)], [('Close Combat', 97), ('Dire Claw', 74), ('Fake Out', 63)]),
      mon(3, 'Latios', 14.1, [('Levitate', 100)], [('Life Orb', 52), ('Choice Specs', 21)], [('Draco Meteor', 91), ('Psychic', 70), ('Protect', 64)]),
      mon(4, 'Greninja', 9.8, [('Protean', 100)], [('Focus Sash', 61)], [('Hydro Pump', 88), ('Dark Pulse', 79), ('Ice Beam', 55)]),
      mon(5, 'Garchomp', 8.6, [('Rough Skin', 100)], [('Choice Scarf', 38), ('Garchompite', 24)], [('Earthquake', 95), ('Dragon Claw', 70), ('Protect', 60)]),
      mon(6, 'Pelipper', 8.1, [('Drizzle', 100)], [('Damp Rock', 44)], [('Hurricane', 92), ('Weather Ball', 80), ('Wide Guard', 55)]),
      mon(7, 'Archaludon', 7.4, [('Stamina', 100)], [('Life Orb', 35), ('Assault Vest', 28)], [('Electro Shot', 94), ('Flash Cannon', 82), ('Draco Meteor', 60)]),
      mon(8, 'Kingambit', 6.9, [('Defiant', 70), ('Supreme Overlord', 30)], [('Black Glasses', 40), ('Focus Sash', 25)], [('Sucker Punch', 96), ('Kowtow Cleave', 90), ('Protect', 62)]),
      mon(9, 'Sinistcha', 6.2, [('Hospitality', 100)], [('Sitrus Berry', 45)], [('Matcha Gotcha', 90), ('Rage Powder', 85), ('Life Dew', 40)]),
      mon(10, 'Dragonite', 5.8, [('Inner Focus', 55), ('Multiscale', 45)], [('Lum Berry', 30), ('Choice Band', 20)], [('Extreme Speed', 88), ('Dragon Claw', 70), ('Fake Out', 36)]),
      mon(11, 'Gengar', 5.1, [('Cursed Body', 100)], [('Focus Sash', 50)], [('Shadow Ball', 90), ('Sludge Bomb', 75), ('Protect', 60)]),
      mon(12, 'Corviknight', 4.6, [('Pressure', 60), ('Mirror Armor', 40)], [('Leftovers', 35)], [('Brave Bird', 92), ('Iron Head', 70), ('Tailwind', 60)]),
    ],
  };
  return jsonEncode(j);
}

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
            _set('Pelipper @ Damp Rock\nAbility: Drizzle\nEVs: 32 HP / 32 SpA / 2 SpD\nModest Nature\n- Hurricane\n- Weather Ball\n- Wide Guard\n- Protect'),
            _set('Archaludon @ Life Orb\nAbility: Stamina\nEVs: 32 SpA / 32 Spe / 2 HP\nModest Nature\n- Electro Shot\n- Flash Cannon\n- Draco Meteor\n- Protect'),
            _set('Garchomp @ Choice Scarf\nAbility: Rough Skin\nEVs: 2 HP / 32 Atk / 32 Spe\nJolly Nature\n- Earthquake\n- Dragon Claw\n- Rock Slide\n- Protect'),
            _set('Incineroar @ Sitrus Berry\nAbility: Intimidate\nEVs: 32 HP / 32 SpD / 2 Spe\nCareful Nature\n- Fake Out\n- Flare Blitz\n- Parting Shot\n- Taunt'),
          ],
        ),
      ),
    );
    final metaStore = MemoryUpdateStore()
      ..values[ChampionsMetaUpdater.keyJson] = _meta()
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

    const desktop = Size(1440, 900);
    const phone = Size(360, 780);
    Future<void> teamList(Size size, String name) async {
      await open('/competitivo/equipos', size);
      await settle(40);
      await tapKey('team-Rain');
      await write(name);
    }

    await teamList(const Size(1440, 640), '01_team_list');
    await teamList(const Size(360, 1300), 'phone_01_team_list');
    // Editor de miembro.
    Future<void> member(Size size, String name) async {
      await open('/competitivo/equipos', size);
      await settle(40);
      await tapKey('team-Rain');
      await tapKey('member-3-0');
      await tapKey('member3-sets-tile');
      await write(name);
    }

    await member(const Size(1440, 1450), '02_member_editor');
    await member(const Size(360, 2450), 'phone_02_member_editor');
    // Selector de objeto (móvil).
    await open('/competitivo/equipos', const Size(360, 2900));
    await settle(40);
    await tapKey('team-Rain');
    await tapKey('member-3-0');
    final itemField = find.descendant(of: find.byKey(const ValueKey('member3-item')), matching: find.byType(TextField)).first;
        await tester.tap(itemField);
    await tester.enterText(itemField, 'be');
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
    await open('/competitivo/top', const Size(1440, 700), empty: true);
    await write('05b_top_just_started');
    await open('/dex/especie/658', const Size(1440, 1250));
    await write('06_dex_greninja_bond');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 2));
  });
}
