import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pkarktools/data/sprites/sprites.dart';
import 'package:pkarktools/data/tcg/tcg_image_cache.dart';
import 'package:pkarktools/data/tcg/tcg_live.dart';
import 'package:pkarktools/data/tcg/tcg_meta.dart';
import 'package:pkarktools/data/tcg/tcg_sprites.dart';
import 'package:pkarktools/data/update/app_update.dart' show MemoryUpdateStore;
import 'package:pkarktools/data/update/tcg_meta_update.dart';

/// `tcg_meta_sample.json`: recorte real (Limitless + TCGdex, 2026-12-28) de
/// `tool/gen_tcg_meta.py`; un mazo y un ganador sin lista a propósito.
String sampleText() => File('test/fixtures/tcg_meta_sample.json').readAsStringSync();

Map<String, Object?> sampleJson() => (jsonDecode(sampleText()) as Map).cast();

TcgMeta sample() => TcgMeta.parse(sampleText());

/// El JSON real que lleva la app (assets/tcg/meta.json): el que usa como copia integrada.
String builtinText() => File('assets/tcg/meta.json').readAsStringSync();

/// Los dos JSON reales: el de la app y el del repo (data/tcg/meta.json, el que sube cada día el workflow y
/// descarga la app). No tienen por qué coincidir: lo que valga para uno se comprueba en los dos por separado.
const liveJsonPaths = ['assets/tcg/meta.json', '../../data/tcg/meta.json'];

Uint8List png([int w = 21, int h = 29]) => Uint8List.fromList(img.encodePng(img.Image(width: w, height: h)));

void main() {
  group('datos', () {
    test('esquema: mazos, torneos, listas y cartas', () {
      final m = sample();
      expect(m.decks, hasLength(7));
      expect(m.tournaments, hasLength(4));
      expect(m.decks.first.id, 'basic-box-m');
      expect(m.decks.first.icons, ['kangaskhan-mega', 'clefairy']);
      expect(m.totalDecks, 79);
      expect(m.minPlayers, 50);
      expect(m.from, DateTime.parse('2026-12-27'));
      expect(m.to, DateTime.parse('2026-12-28'));
      final l = m.listOf(m.decks.first)!;
      expect(l.total, 60);
      expect(l.legal, isTrue);
      expect(l.placing, isNotNull);
      expect(m.listOf(m.decks.last), isNull); // sin lista reciente
      expect(m.winnerList(m.tournaments.last), isNull);
      expect(m.winnerList(m.tournaments.first), isNotNull);
      expect(m.deckById('nope'), isNull);
      expect(m.tournamentById(m.tournaments.first.id), same(m.tournaments.first));
    });

    test('% de uso y de victorias con la fórmula documentada', () {
      final m = sample();
      final d = m.decks.first;
      expect(m.usagePct(d), closeTo(100 * 16 / 79, 1e-9));
      expect(d.winRate, closeTo(100 * 52 / (52 + 29 + 3), 1e-9));
      expect(winRatePct(0, 0, 0), isNull);
      expect(winRatePct(1, 1, 2), 25);
      expect(winRatePct(3, 0, 0), 100);
    });

    test('numeración de cartas: ceros a la izquierda', () {
      expect(normalizeTcgNumber('054'), '54');
      expect(normalizeTcgNumber('54'), '54');
      expect(normalizeTcgNumber('TG05'), 'tg5');
      expect(normalizeTcgNumber('SV107'), 'sv107');
      final l = sample().lists.values.first;
      for (final c in l.cards) {
        expect(sample().cards, contains(c.key));
      }
    });

    test('idioma de la carta: español si lo hay, si no inglés (nunca otro)', () {
      final m = sample();
      final c = m.cards.values.firstWhere((c) => c.es != null && c.category == TcgSection.pokemon);
      expect(c.text(spanish: true), same(c.es));
      expect(c.text(spanish: false), same(c.en));
      final j = sampleJson();
      final key = (j['cards']! as Map).keys.first as String;
      ((j['cards']! as Map)[key] as Map).remove('es');
      final noEs = TcgMeta.parse(jsonEncode(j)).cards[key]!;
      expect(noEs.text(spanish: true), same(noEs.en));
      expect(noEs.imageBase(spanish: true), noEs.en.image);
      // La imagen española solo si existe; si no, la inglesa.
      final withEs = m.cards.values.firstWhere((c) => c.es?.image != null);
      expect(withEs.imageBase(spanish: true), withEs.es!.image);
      expect(withEs.imageBase(spanish: false), withEs.en.image);
      expect(withEs.imageBase(spanish: true), contains('/es/'));
      expect(withEs.imageBase(spanish: false), contains('/en/'));
    });

    test('energías básicas: imagen de otra impresión indicada', () {
      final mee = sample().cards.entries.where((e) => e.key.startsWith('MEE ')).toList();
      expect(mee, isNotEmpty);
      for (final e in mee) {
        expect(e.value.imageFrom, isNotNull);
        expect(e.value.en.image, isNotNull);
        expect(e.value.category, TcgSection.energy);
      }
    });

    test('errores: JSON roto, esquema futuro, otro formato, carta sin datos, vacío', () {
      expect(() => TcgMeta.parse('{"schemaVersion":1'), throwsA(isA<TcgMetaException>()));
      expect(() => TcgMeta.parse('{}'), throwsA(isA<TcgMetaException>()));
      expect(() => TcgMeta.parse('[]'), throwsA(isA<TcgMetaException>()));
      var j = sampleJson()..['schemaVersion'] = 3;
      expect(() => TcgMeta.parse(jsonEncode(j)), throwsA(isA<TcgMetaException>().having((e) => e.futureSchema, 'v', 3)));
      j = sampleJson()..['format'] = {'id': 'EXPANDED'};
      expect(() => TcgMeta.parse(jsonEncode(j)), throwsA(isA<TcgMetaException>()));
      j = sampleJson();
      (j['cards']! as Map).remove((j['cards']! as Map).keys.first);
      expect(() => TcgMeta.parse(jsonEncode(j)), throwsA(isA<TcgMetaException>()));
      j = sampleJson()
        ..['decks'] = []
        ..['tournaments'] = [];
      expect(TcgMeta.parse(jsonEncode(j)).isEmpty, isTrue);
    });
  });

  group('TCG Live', () {
    test('texto: secciones, totales, inglés, código y número de Limitless', () {
      final m = sample();
      final l = m.listOf(m.decks.first)!;
      final text = tcgLiveText(l, m);
      final lines = text.trimRight().split('\n');
      expect(lines.first, startsWith('Pokémon: '));
      expect(lines, contains('Trainer: ${l.totalOf(TcgSection.trainer)}'));
      expect(lines, contains('Energy: ${l.totalOf(TcgSection.energy)}'));
      expect(lines.last, 'Total Cards: 60');
      final first = l.section(TcgSection.pokemon).first;
      expect(lines[1], '${first.count} ${m.cards[first.key]!.en.name} ${first.code} ${first.number}');
      // Siempre en inglés, aunque la carta tenga nombre en español.
      for (final c in m.cards.values.where((c) => c.es != null && c.es!.name != c.en.name)) {
        expect(text, isNot(contains(c.es!.name)), reason: c.key);
      }
    });

    for (final path in liveJsonPaths) {
      test('se puede volver a leer y da el mismo mazo (todas las listas del JSON real, $path)', () {
        final m = TcgMeta.parse(File(path).readAsStringSync());
        expect(m.lists, isNotEmpty);
        for (final l in m.lists.values) {
          final back = parseTcgLive(tcgLiveText(l, m));
          expect(back.fold(0, (a, e) => a + e.count), 60, reason: l.id);
          expect(back, [
            for (final e in l.cards) TcgLiveLine(count: e.count, name: m.cards[e.key]!.en.name, code: e.code, number: e.number, section: e.section),
          ], reason: l.id);
        }
      });
    }

    test('parser: formato de TCG Live y de Limitless, líneas raras', () {
      final lines = parseTcgLive('''
Pokémon: 4
4 Dreepy TWM 128

Trainer: 1
1 Boss's Orders MEG 114
Energy: 2
2 Basic {P} Energy MEE 13
garbage line
Total Cards: 7
''');
      expect(lines, hasLength(3));
      expect(lines[0], const TcgLiveLine(count: 4, name: 'Dreepy', code: 'TWM', number: '128', section: TcgSection.pokemon));
      expect(lines[1].name, "Boss's Orders");
      expect(lines[1].section, TcgSection.trainer);
      expect(lines[2].name, 'Basic {P} Energy');
      expect(lines[2].section, TcgSection.energy);
      expect(parseTcgLive(''), isEmpty);
    });
  });

  group('descarga', () {
    var now = DateTime.utc(2026, 12, 28, 12);
    late MemoryUpdateStore store;
    TcgMetaUpdater updater(Future<String> Function() answer, {Future<String> Function()? builtin}) => TcgMetaUpdater(
      store: store,
      now: () => now,
      builtin: builtin ?? () async => builtinText(),
      fetch: (u) {
        expect(u, TcgMetaUpdater.url);
        expect(u.host, 'raw.githubusercontent.com'); // nunca Limitless ni TCGdex
        return answer();
      },
    );
    String newer() => (sampleJson()..['generatedAt'] = '2099-01-01T00:00:00Z').toString().isEmpty ? '' : jsonEncode(sampleJson()..['generatedAt'] = '2099-01-01T00:00:00Z');
    String older() => jsonEncode(sampleJson()..['generatedAt'] = '2020-01-01T00:00:00Z');

    setUp(() {
      store = MemoryUpdateStore();
      now = DateTime.utc(2026, 12, 28, 12);
    });

    test('la copia integrada vale sin conexión ni descarga', () async {
      final s = await updater(() async => throw const SocketException('offline')).load();
      expect(s.meta, isNotNull);
      expect(s.origin, TcgOrigin.builtin);
    });

    test('descarga válida y más nueva: se guarda y se usa; después, la copia guardada', () async {
      final u = updater(() async => newer());
      final s0 = await u.load();
      expect(u.due(s0), isTrue);
      final s1 = await u.check(s0);
      expect(s1.origin, TcgOrigin.downloaded);
      expect(s1.failed, isFalse);
      expect(store.values[TcgMetaUpdater.keyJson], isNotNull);
      final s2 = await u.load();
      expect(s2.origin, TcgOrigin.cache);
      expect(s2.meta!.generatedAt.year, 2099);
    });

    test('como mucho cada 24 h', () async {
      final u = updater(() async => newer());
      final s = await u.check(await u.load());
      expect(u.due(s), isFalse);
      now = now.add(const Duration(hours: 23));
      expect(u.due(s), isFalse);
      now = now.add(const Duration(hours: 2));
      expect(u.due(s), isTrue);
      now = DateTime.utc(2026, 1, 1); // el reloj fue hacia atrás
      expect(u.due(s), isTrue);
    });

    test('sin conexión, HTML, JSON roto, vacío o de esquema futuro: se conserva lo anterior', () async {
      final empty = jsonEncode(sampleJson()
        ..['decks'] = []
        ..['tournaments'] = []);
      final future = jsonEncode(sampleJson()..['schemaVersion'] = 7);
      for (final answer in <Future<String> Function()>[
        () async => throw const SocketException('offline'),
        () async => throw _FakeTimeout(),
        () async => '<html>404</html>',
        () async => '{"schemaVersion":1',
        () async => empty,
        () async => future,
      ]) {
        store = MemoryUpdateStore();
        final u = updater(answer);
        final before = await u.load();
        final s = await u.check(before);
        expect(s.failed, isTrue);
        expect(s.meta, same(before.meta));
        expect(store.values[TcgMetaUpdater.keyJson], isNull);
      }
    });

    test('una descarga más vieja que lo que ya hay no lo sustituye', () async {
      final u = updater(() async => older());
      final s = await u.check(await u.load());
      expect(s.origin, TcgOrigin.builtin);
      expect(store.values[TcgMetaUpdater.keyJson], isNull);
    });

    test('copia guardada corrupta: se ignora y se usa la integrada', () async {
      store.values[TcgMetaUpdater.keyJson] = '{"corrupt';
      final s = await updater(() async => '').load();
      expect(s.origin, TcgOrigin.builtin);
      expect(s.meta, isNotNull);
    });

    test('integrada rota y sin descarga: sin datos; con descarga buena, ya hay', () async {
      final u = updater(() async => newer(), builtin: () async => 'roto');
      final s0 = await u.load();
      expect(s0.meta, isNull);
      expect((await u.check(s0)).meta, isNotNull);
      store = MemoryUpdateStore();
      final u2 = updater(() async => throw const SocketException('x'), builtin: () async => throw StateError('no asset'));
      expect((await u2.load()).meta, isNull);
    });
  });

  group('sprites de los mazos', () {
    test('iconos de Limitless → especie y forma', () {
      expect(TcgSprites.resolve('dragapult'), (887, 0));
      expect(TcgSprites.resolve('raging-bolt')!.$1, 1021);
      expect(TcgSprites.resolve('iron-thorns')!.$1, 995);
      expect(TcgSprites.resolve('substitute'), isNull);
      expect(TcgSprites.resolve('nonexistent-mon'), isNull);
      final kang = TcgSprites.resolve('kangaskhan-mega')!;
      expect(kang.$1, 115);
      expect(kang.$2, isNot(0));
      final x = TcgSprites.resolve('charizard-mega-x')!;
      final y = TcgSprites.resolve('charizard-mega-y')!;
      expect(x.$1, 6);
      expect(x.$2, isNot(y.$2));
      expect(TcgSprites.resolve('zacian-crowned')!.$1, 888);
      expect(TcgSprites.resolve('palafin-hero')!.$1, 964);
    });

    for (final path in liveJsonPaths) {
      test('todos los iconos del JSON real tienen sprite (salvo los que no son Pokémon), $path', () {
        final m = TcgMeta.parse(File(path).readAsStringSync());
        final icons = {for (final d in m.decks) ...d.icons, for (final t in m.tournaments) ...t.winnerIcons};
        expect(icons, isNotEmpty);
        for (final i in icons) {
          if (i == 'substitute') continue;
          final ref = TcgSprites.ref(i);
          expect(ref, isNotNull, reason: i);
          expect(Sprites.exists(ref!.group, ref.name), isTrue, reason: i);
        }
      });
    }
  });

  group('caché de imágenes', () {
    late Directory tmp;
    setUp(() async => tmp = await Directory.systemTemp.createTemp('tcg_img'));
    tearDown(() async => tmp.delete(recursive: true));

    final u1 = tcgImageUrl('https://assets.tcgdex.net/en/me/me01/054', TcgImageQuality.low);

    test('URL: base + calidad .webp', () {
      expect(u1.toString(), 'https://assets.tcgdex.net/en/me/me01/054/low.webp');
      expect(tcgImageUrl('https://x/y', TcgImageQuality.high).toString(), 'https://x/y/high.webp');
    });

    test('red → disco → memoria; no vuelve a pedir lo que ya tiene', () async {
      var calls = 0;
      final c = TcgImageCache(directory: () async => tmp, fetcher: (_) async {
        calls++;
        return png();
      });
      expect((await c.load(u1)).bytes, isNotNull);
      expect(calls, 1);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect((await c.load(u1)).bytes, isNotNull); // memoria
      expect(calls, 1);
      expect(c.peek(u1), isNotNull);
      final c2 = TcgImageCache(directory: () async => tmp, fetcher: (_) async => throw const SocketException('offline'));
      expect((await c2.load(u1)).bytes, isNotNull); // disco, sin red
    });

    test('peticiones simultáneas de la misma imagen: una sola descarga', () async {
      var calls = 0;
      final c = TcgImageCache(directory: () async => null, fetcher: (_) async {
        calls++;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return png();
      });
      final rs = await Future.wait([c.load(u1), c.load(u1), c.load(u1)]);
      expect(rs.every((r) => r.bytes != null), isTrue);
      expect(calls, 1);
    });

    test('fallos: sin conexión, no existe, no es imagen, demasiado grande', () async {
      Future<TcgImageResult> run(Future<Uint8List> Function() f, {int max = 3 * 1024 * 1024}) =>
          TcgImageCache(directory: () async => null, fetcher: (_) => f(), maxFileBytes: max).load(u1);
      expect((await run(() async => throw const SocketException('x'))).failure, TcgImageFailure.offline);
      expect((await run(() async => throw const TcgImageHttpException(404))).failure, TcgImageFailure.missing);
      expect((await run(() async => throw const TcgImageHttpException(503))).failure, TcgImageFailure.offline);
      expect((await run(() async => throw const TcgImageHttpException(403))).failure, TcgImageFailure.invalid);
      expect((await run(() async => Uint8List.fromList(utf8.encode('<html>error page</html>')))).failure, TcgImageFailure.invalid);
      expect((await run(() async => png(), max: 10)).failure, TcgImageFailure.invalid);
      expect(TcgImageCache.disabled().load(u1).then((r) => r.failure), completion(TcgImageFailure.offline));
    });

    test('un fallo se recuerda un rato y «Reintentar» lo olvida', () async {
      var calls = 0;
      final now = DateTime(2026, 12, 28, 12);
      var online = false;
      final c = TcgImageCache(directory: () async => null, now: () => now, fetcher: (_) async {
        calls++;
        if (!online) throw const SocketException('offline');
        return png();
      });
      expect((await c.load(u1)).failure, TcgImageFailure.offline);
      expect((await c.load(u1)).failure, TcgImageFailure.offline);
      expect(calls, 1);
      online = true;
      c.clearFailures();
      expect((await c.load(u1)).bytes, isNotNull);
      expect(calls, 2);
    });

    test('límite de tamaño: se borran las menos usadas', () async {
      final big = Uint8List.fromList([...png(), ...Uint8List(40 * 1024)]);
      final c = TcgImageCache(directory: () async => tmp, fetcher: (_) async => big, maxCacheBytes: 100 * 1024);
      for (var i = 0; i < 5; i++) {
        await c.load(Uri.parse('https://assets.tcgdex.net/en/x/$i/low.webp'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(await c.diskBytes(), greaterThan(100 * 1024));
      await c.trim();
      expect(await c.diskBytes(), lessThanOrEqualTo(100 * 1024));
      expect(Directory(tmp.path).listSync().whereType<File>().every((f) => p.extension(f.path) == '.img'), isTrue);
    });
  });

  group('JSON real del repo', () {
    for (final path in liveJsonPaths) {
      test('$path es válido y coherente', () {
        final m = TcgMeta.parse(File(path).readAsStringSync());
        expect(m.decks, isNotEmpty);
        expect(m.tournaments.length, m.tournamentCount);
        expect(m.decks.map((d) => d.count).reduce((a, b) => a + b), lessThanOrEqualTo(m.totalDecks));
        for (final d in m.decks) {
          expect(m.usagePct(d), inInclusiveRange(0, 100));
          expect(d.winRate, isNotNull);
        }
        for (final l in m.lists.values) {
          expect(l.total, 60, reason: l.id);
          for (final c in l.cards) {
            final card = m.cards[c.key]!;
            expect(card.en.image, isNotNull, reason: c.key);
            expect(card.en.name, isNotEmpty);
          }
        }
      });
    }
  });
}

class _FakeTimeout implements Exception {}
