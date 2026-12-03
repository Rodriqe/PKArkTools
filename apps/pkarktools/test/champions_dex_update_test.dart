import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/data/update/app_update.dart' show MemoryUpdateStore;
import 'package:pkarktools/data/update/champions_update.dart';
import 'package:pkcore/pkcore.dart';

/// Un dex de combate posterior al integrado, con una especie más.
String newer({String date = '2030-01-01T00:00:00Z', int schema = 1, bool extra = true}) {
  final j = jsonDecode(File('../../data/champions/champions_dex.json').readAsStringSync()) as Map<String, Object?>;
  j['schemaVersion'] = schema;
  j['source'] = {...(j['source']! as Map<String, Object?>), 'date': date, 'commit': 'new'};
  if (extra) {
    (j['species']! as List).add(['testmon', 'Testmon', 9999, [1, 2, 3, 4, 5, 6], ['Fire'], ['blaze'], 1, '', '']);
  }
  return jsonEncode(j);
}

void main() {
  final now = DateTime.utc(2026, 12, 3, 12);
  late MemoryUpdateStore store;
  late List<Uri> calls;
  ChampionsDexUpdater updater(Future<String> Function() answer, {DateTime Function()? clock}) => ChampionsDexUpdater(
    store: store,
    now: clock ?? () => now,
    fetch: (u) {
      calls.add(u);
      return answer();
    },
  );

  setUp(() {
    store = MemoryUpdateStore();
    calls = [];
    ChampionsDex.use(null);
  });
  tearDown(() => ChampionsDex.use(null));

  test('el JSON del repositorio es válido (el integrado puede ir por detrás)', () {
    final text = File('../../data/champions/champions_dex.json').readAsStringSync();
    ChampionsDex.validate(text);
    expect((jsonDecode(text) as Map)['source'], isNotNull);
    // El commit del integrado puede ir por detrás: el Action diario actualiza el JSON antes que el Dart generado.
    expect(ChampionsDex.sourceCommit, isNotEmpty);
    expect(ChampionsDex.builtinDate, isNotNull);
  });

  test('descarga más nueva: se aplica, se guarda y al volver sale de la caché', () async {
    final u = updater(() async => newer());
    expect(u.due(null), isTrue);
    expect(ChampionsDex.species('testmon'), isNull);
    expect(await u.check(), isTrue);
    expect(calls.single, ChampionsDexUpdater.url);
    expect(ChampionsDex.species('testmon'), isNotNull);
    expect(ChampionsDex.allSpecies.length, greaterThan(400));

    ChampionsDex.use(null);
    final (origin, checked) = await u.load();
    expect(origin, ChampionsOrigin.cache);
    expect(ChampionsDex.species('testmon'), isNotNull);
    // Como mucho una consulta cada 24 h.
    expect(u.due(checked), isFalse);
    expect(updater(() async => '', clock: () => now.add(const Duration(hours: 25))).due(checked), isTrue);
  });

  test('sin conexión, basura, esquema futuro, truncado o más antiguo: se queda con lo que tenía', () async {
    for (final answer in <Future<String> Function()>[
      () async => throw const SocketException('offline'),
      () async => 'no es json',
      () async => newer(schema: 99),
      () async => newer(date: '2000-01-01T00:00:00Z'),
      () async => jsonEncode({'schemaVersion': 1, 'source': {'date': '2031-01-01T00:00:00Z'}, 'species': [], 'moves': [], 'items': [], 'abilities': [], 'learnsets': {}}),
    ]) {
      final u = updater(answer);
      expect(await u.check(), isFalse);
      expect(ChampionsDex.species('testmon'), isNull);
      expect(ChampionsDex.species('garchomp'), isNotNull);
      expect(store.values[ChampionsDexUpdater.keyJson], isNull);
    }
    expect(store.values[ChampionsDexUpdater.keyCheckedAt], isNotNull);
  });

  test('una copia guardada estropeada se ignora', () async {
    store.values[ChampionsDexUpdater.keyJson] = '{"species": 3';
    final (origin, _) = await updater(() async => '').load();
    expect(origin, ChampionsOrigin.builtin);
    expect(ChampionsDex.species('garchomp'), isNotNull);
  });
}
