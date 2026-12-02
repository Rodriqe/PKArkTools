import 'dart:convert';
import 'dart:io' as io;
import 'dart:typed_data';

import 'package:flutter/services.dart' show FontLoader;
import 'package:pkarktools/data/update/app_update.dart' show MemoryUpdateStore;
import 'package:pkarktools/data/update/champions_meta.dart';
import 'package:pkcore/pkcore.dart';

/// Documento `meta.json` mínimo (solo `sets`) de la regulación vigente, con
/// Pokémon y sets de ejemplo. [tournaments] = sets de torneo (sin reparto de
/// puntos); si no, de Smogon (con reparto).
String setsMetaJson({bool tournaments = false, String? code}) {
  final reg = code ?? ChampionsFormat.regulation.code;
  Map<String, Object?> set(
    String item,
    String ability,
    String nature,
    List<String> moves, {
    List<int>? sp,
    int? teams,
    double? pct,
    bool composite = false,
  }) => {
    'item': item,
    'ability': ability,
    'nature': nature,
    'moves': moves,
    'sp': ?sp,
    'teams': ?teams,
    'pct': ?pct,
    if (composite) 'composite': true,
  };
  Map<String, Object?> mon(String name, double usage, int teams, List<Map<String, Object?>> sets) => {
    'species': name,
    'usage': usage,
    if (tournaments) 'teams': teams,
    'sets': sets,
  };
  final src = tournaments
      ? {
          'kind': 'tournaments',
          'name': 'Limitless VGC',
          'url': 'https://play.limitlesstcg.com/',
          'format': reg,
          'from': '2026-12-03',
          'to': '2026-12-20',
          'tournaments': 7,
          'teams': 412,
          'minTeams': 10,
        }
      : {
          'kind': 'smogon',
          'name': 'Smogon usage stats',
          'url': 'https://www.smogon.com/stats/2026-12/',
          'month': '2026-12',
          'format': 'gen9championsvgc2026${reg.toLowerCase().replaceAll('-', '')}',
          'rating': 1630,
          'battles': 1649648,
        };
  List<int>? sp(List<int> v) => tournaments ? null : v;
  return jsonEncode({
    'schemaVersion': tournaments ? 2 : 1,
    'generatedAt': '2026-12-20T12:00:00Z',
    'regulation': {'code': reg, 'name': 'VGC 2026 Reg $reg'},
    'usage': null,
    'teams': null,
    'events': null,
    'sets': {
      'source': src,
      'list': [
        mon('Incineroar', 34.2, 141, [
          set(
            'Sitrus Berry',
            'Intimidate',
            'Careful',
            ['Fake Out', 'Flare Blitz', 'Parting Shot', 'Knock Off'],
            sp: sp([32, 8, 12, 0, 12, 2]),
            teams: 31,
            pct: 22.0,
          ),
          set(
            'Safety Goggles',
            'Intimidate',
            'Adamant',
            ['Fake Out', 'Flare Blitz', 'Parting Shot', 'Darkest Lariat'],
            sp: sp([32, 20, 10, 0, 4, 0]),
            teams: 19,
            pct: 13.5,
          ),
        ]),
        mon('Sneasler', 28.6, 118, [
          set(
            'White Herb',
            'Unburden',
            'Adamant',
            ['Close Combat', 'Dire Claw', 'Fake Out', 'Protect'],
            sp: sp([2, 32, 0, 0, 0, 32]),
            teams: 27,
            pct: 22.9,
          ),
          set(
            'Focus Sash',
            'Poison Touch',
            'Jolly',
            ['Close Combat', 'Dire Claw', 'Fake Out', 'Protect'],
            sp: sp([0, 32, 2, 0, 0, 32]),
            teams: 12,
            pct: 10.2,
          ),
        ]),
        mon('Greninja', 9.8, 40, [
          set('Focus Sash', 'Protean', 'Timid', ['Hydro Pump', 'Dark Pulse', 'Ice Beam', 'Protect'], composite: true),
        ]),
        mon('Latios', 14.1, 58, [
          set(
            'Life Orb',
            'Levitate',
            'Timid',
            ['Draco Meteor', 'Psychic', 'Aura Sphere', 'Protect'],
            sp: sp([2, 0, 0, 32, 0, 32]),
            teams: 15,
            pct: 25.9,
          ),
        ]),
        mon('Garchomp', 12.4, 51, [
          set(
            'Life Orb',
            'Rough Skin',
            'Jolly',
            ['Earthquake', 'Dragon Claw', 'Rock Slide', 'Protect'],
            sp: sp([2, 32, 0, 0, 0, 32]),
            teams: 14,
            pct: 27.5,
          ),
        ]),
        mon('Ceruledge', 8.3, 34, [
          set(
            'Sitrus Berry',
            'Flash Fire',
            'Adamant',
            ['Bitter Blade', 'Shadow Sneak', 'Poltergeist', 'Protect'],
            sp: sp([20, 32, 0, 0, 0, 14]),
            teams: 7,
            pct: 20.6,
          ),
        ]),
      ],
    },
  });
}

/// Updater con [json] ya en caché y sin red: lo que ve la app en los tests.
ChampionsMetaUpdater metaUpdaterWith(String? json) {
  final store = MemoryUpdateStore();
  if (json != null) store.values[ChampionsMetaUpdater.keyJson] = json;
  store.values[ChampionsMetaUpdater.keyCheckedAt] = DateTime.now().toUtc().toIso8601String();
  return ChampionsMetaUpdater(store: store, fetch: (_) async => throw const io.SocketException('offline'));
}

ChampionsBuild buildOf(String showdown) => ChampionsBuild.fromShowdown(Showdown.parse(showdown).single)!.build;

/// Fuentes reales de la app para las capturas offscreen.
Future<void> loadShotFonts() async {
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
    final f = io.File(file);
    if (f.existsSync()) {
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
    }
  }
}
