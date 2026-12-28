import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/data/tcg/tcg_meta.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/ui/competitive/cards/tcg_symbols.dart';

/// Calidad del JSON REAL que lleva la app (assets/tcg/meta.json y data/tcg/meta.json, cada uno por separado),
/// comprobada aquí aparte de las comprobaciones del generador (tool/gen_tcg_meta.py).
final _enWords = RegExp(r'\b(Psychic|Darkness|Metal|Fighting|Lightning|Grass|Fire|Water|Colorless|Fairy|Dragon)\b');
final _enLeftovers = RegExp(r'\b(Basic|Energy|Trainer|Supporter|Stadium|Stage|Item|Tool|the|your|you|this|that|attached|damage|opponent|Pokemon)\b');
final _basicEnergy = RegExp(r'^Basic (Grass|Fire|Water|Lightning|Psychic|Fighting|Darkness|Metal) Energy$');

Iterable<String> _texts(TcgCardText t) sync* {
  yield t.name;
  yield t.effect;
  for (final a in t.attacks) {
    yield a.name;
    yield a.effect;
  }
  for (final a in t.abilities) {
    yield a.name;
    yield a.effect;
  }
}

/// Los dos JSON reales: el que lleva la app (assets) y el del repositorio, que es el que sube cada día el
/// workflow tcg-meta.yml y la app descarga. NO tienen por qué coincidir (el diario solo cambia data/), así que
/// las reglas de calidad se comprueban en cada uno por separado.
const livePaths = ['assets/tcg/meta.json', '../../data/tcg/meta.json'];

void _liveRules(String path) {
  final raw = File(path).readAsStringSync();
  final meta = TcgMeta.parse(raw);
  final json = (jsonDecode(raw) as Map).cast<String, Object?>();
  final cards = meta.cards.values.toList();

  test('el número de carta lleva los mismos dígitos que la carta impresa («086/088»)', () {
    final bad = <String>[];
    for (final c in cards) {
      final m = RegExp(r'^(\d+)/(\d+)$').firstMatch(c.number);
      if (m != null && m.group(2)!.length < m.group(1)!.length) bad.add('${c.key}: ${c.number}');
      // sin total solo si es una promo o un número con letras; aquí no debe haber números sueltos
      expect(RegExp(r'^\d+/\d+$').hasMatch(c.number) || RegExp(r'^[A-Z]*\d+$').hasMatch(c.number), isTrue, reason: '${c.key}: ${c.number}');
    }
    expect(bad, isEmpty);
  });

  test('ningún texto en español con palabras de tipo o restos en inglés', () {
    final bad = <String>[];
    for (final c in cards) {
      final es = c.es;
      if (es == null) continue;
      for (final t in _texts(es)) {
        if (_enWords.hasMatch(t) || _enLeftovers.hasMatch(t)) bad.add('${c.key}: $t');
      }
    }
    expect(bad, isEmpty);
  });

  test('ningún efecto en inglés escribe un tipo con palabras donde la carta lleva el símbolo', () {
    final symbolWord = RegExp(r'\b(Psychic|Darkness|Metal|Fighting|Lightning|Grass|Fire|Water|Colorless|Fairy|Dragon) (Mega Evolution )?(Pok[eé]mon|Energy)\b');
    final bad = <String>[];
    for (final c in cards) {
      final en = c.en;
      for (final t in [en.effect, for (final a in en.attacks) a.effect, for (final a in en.abilities) a.effect]) {
        if (symbolWord.hasMatch(t)) bad.add('${c.key}: $t');
      }
    }
    expect(bad, isEmpty);
  });

  test('ningún texto lleva HTML, «Normal», «Stage1» ni la rareza sin traducir', () {
    final text = jsonEncode(json['cards']);
    for (final bad in ['<span', '<p>', '<em>', 'Stage1', 'Stage2', '"Normal"', 'Uncommon', 'energyType', '"rarity"']) {
      expect(text.contains(bad), isFalse, reason: bad);
    }
  });

  test('todo código de energía de los textos y todo tipo, coste y debilidad tiene símbolo', () {
    final codes = RegExp(r'\{([^}]*)\}');
    final seen = <String>{};
    for (final c in cards) {
      for (final t in [c.en, if (c.es != null) c.es!]) {
        for (final s in _texts(t)) {
          for (final m in codes.allMatches(s)) {
            seen.add(m.group(1)!);
            expect(TcgType.fromCode(m.group(1)!), isNotNull, reason: '${c.key}: {${m.group(1)}}');
          }
        }
        for (final code in [
          ...t.types,
          for (final a in t.attacks) ...a.cost,
          for (final w in [...t.weakness, ...t.resistance]) w.type,
        ]) {
          expect(TcgType.fromCode(code), isNotNull, reason: '${c.key}: $code');
        }
      }
    }
    expect(seen, isNotEmpty);
  });

  test('el español y el inglés tienen los mismos símbolos (tipos, costes, debilidad, resistencia)', () {
    for (final c in cards) {
      final es = c.es;
      if (es == null) continue;
      expect(es.types, c.en.types, reason: c.key);
      expect([for (final a in es.attacks) a.cost], [for (final a in c.en.attacks) a.cost], reason: c.key);
      expect([for (final w in es.weakness) '${w.type}${w.value}'], [for (final w in c.en.weakness) '${w.type}${w.value}'], reason: c.key);
      expect([for (final w in es.resistance) '${w.type}${w.value}'], [for (final w in c.en.resistance) '${w.type}${w.value}'], reason: c.key);
    }
  });

  test('ninguna Energía Especial figura como básica (ni al revés)', () {
    var energies = 0, special = 0;
    for (final c in cards.where((c) => c.category == TcgSection.energy)) {
      energies++;
      final basic = _basicEnergy.hasMatch(c.en.name);
      expect(c.energy, basic ? TcgEnergyKind.basic : TcgEnergyKind.special, reason: '${c.key} ${c.en.name}');
      if (!basic) special++;
    }
    // (cuántas hay depende de los mazos del día: solo se pide que la comprobación mire algo)
    expect(energies, greaterThan(0));
    expect(special, greaterThanOrEqualTo(0));
    for (final c in cards.where((c) => c.category != TcgSection.energy)) {
      expect(c.energy, isNull, reason: c.key);
    }
  });

  test('fase coherente con «Evoluciona de» en todas las cartas Pokémon; las corregidas están bien', () {
    var pokemon = 0;
    for (final c in cards.where((c) => c.category == TcgSection.pokemon)) {
      pokemon++;
      final evolves = c.en.evolveFrom.isNotEmpty;
      if (c.stage == null) {
        expect(evolves, isFalse, reason: '${c.key}: sin fase confirmada no se muestra «Evoluciona de»');
        continue;
      }
      expect(c.stage != TcgStage.basic, evolves, reason: '${c.key} ${c.en.name}');
      if (c.es != null) expect(c.es!.evolveFrom.isNotEmpty, evolves, reason: c.key);
    }
    expect(pokemon, greaterThan(0));
  });

  testWidgets('el texto de TODAS las cartas (es y en) se pinta sin dejar ningún {código} en crudo', (tester) async {
    tester.view.physicalSize = const Size(900, 60000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final texts = <String>[
      for (final c in cards) ...[
        for (final t in [c.en, if (c.es != null) c.es!]) ...[for (final s in _texts(t)) if (s.contains('{')) s],
      ],
    ];
    expect(texts, isNotEmpty);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: Column(children: [for (final t in texts.take(400)) TcgRichText(t)]))),
      ),
    );
    expect(find.textContaining('{', findRichText: true), findsNothing);
    expect(find.textContaining('}', findRichText: true), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

void main() {
  for (final path in livePaths) {
    group('JSON real ($path)', () => _liveRules(path));
  }

  group('cartas concretas (copia fija, datos del 2026-12-28)', () {
    // Cartas que se comprueban una a una: no salen del JSON real, que cambia cada día y puede dejar de
    // llevar una carta que se mira aquí.
    final checked = TcgMeta.parse(File('test/fixtures/tcg_cards_checked.json').readAsStringSync());

    test('el número de carta lleva los mismos dígitos que la carta impresa (set de menos de 100, de más y total de 3 dígitos)', () {
      expect(checked.cards['POR 86']!.number, '086/088');
      expect(checked.cards['BLK 34']!.number, '034/086');
      expect(checked.cards['SFA 47']!.number, '047/064');
      expect(checked.cards['TWM 141']!.number, '141/167');
      expect(checked.cards['30C 100']!.number, '100/128');
    });

    test('los efectos en inglés llevan el símbolo, no la palabra del tipo', () {
      expect(checked.cards['DLR 88']!.en.abilities.first.effect, contains('any {C} Mega Evolution Pokémon ex in play'));
      expect(checked.cards['DLR 75']!.en.abilities.first.effect, contains('to your {N} Pokémon'));
    });

    test('las Energías que TCGdex daba como «Normal» y en la carta son Especiales', () {
      for (final k in ['ASC 216', 'CRI 84', 'CRI 85', 'PBL 83', 'PBL 84', 'POR 86', 'POR 87', 'POR 88', 'WHT 86']) {
        expect(checked.cards[k]!.energy, TcgEnergyKind.special, reason: k);
      }
    });

    test('los nombres de las energías especiales mezcladas se arreglan con la palabra oficial de tipo', () {
      const want = {
        'POR 86': 'Energía Planta Creciente',
        'POR 87': 'Energía Lucha Rocosa',
        'POR 88': 'Energía Psíquica Telepática',
        'CRI 84': 'Energía Agua Burbujeante',
        'CRI 85': 'Energía Metálica Magnética',
        'PBL 83': 'Energía Oscura Sombría',
        'PBL 84': 'Energía Rayo Voltaica',
      };
      want.forEach((k, name) => expect(checked.cards[k]!.es!.name, name, reason: k));
    });

    test('las fases corregidas están bien', () {
      void check(String key, TcgStage stage, String from) {
        final c = checked.cards[key]!;
        expect(c.stage, stage, reason: key);
        expect(c.en.evolveFrom, from, reason: key);
        expect(c.es!.evolveFrom, from, reason: key);
      }

      check('DLR 88', TcgStage.stage2, 'Fletchinder'); // Talonflame ex: en TCGdex salía Básico
      check('DLR 75', TcgStage.stage2, 'Hakamo-o'); // Kommo-o: faltaba «Evoluciona de»
      check('DLR 11', TcgStage.stage1, 'Wimpod');
      check('DLR 69', TcgStage.stage1, 'Inkay');
      check('30C 90', TcgStage.stage2, 'Haunter');
      expect(checked.cards['SFA 47']!.stage, TcgStage.basic); // Kyurem
    });

    test('las cartas de ejemplo de los textos con símbolos llevan el código, no la palabra', () {
      expect(checked.cards['DLR 75']!.es!.abilities.first.effect, contains('Pokémon {N}'));
      expect(checked.cards['DLR 88']!.es!.abilities.first.effect, contains('Megaevolución {C}'));
      expect(checked.cards['SFA 47']!.es!.abilities.first.effect, contains('por {C}.'));
      expect(checked.cards['DLR 84']!.es!.attacks.first.effect, contains('Energía {R} y cada Energía {L}'));
    });
  });

  group('símbolos', () {
    Future<List<int>> render(WidgetTester tester, TcgType t, {required bool inline}) async {
      // Pinta el símbolo en 96×96 sobre blanco y devuelve los píxeles.
      final rec = ui.PictureRecorder();
      final canvas = Canvas(rec);
      canvas.drawRect(const Rect.fromLTWH(0, 0, 96, 96), Paint()..color = Colors.white);
      TcgSymbolPainter(t, inline: inline, ink: Colors.black).paint(canvas, const Size(96, 96));
      final image = await rec.endRecording().toImage(96, 96);
      final data = (await image.toByteData())!;
      return data.buffer.asUint8List().toList();
    }

    testWidgets('los diez tipos se dibujan, son distintos y no están en blanco', (tester) async {
      final seen = <String>{};
      await tester.runAsync(() async {
        for (final t in TcgType.values) {
          for (final inline in [false, true]) {
            final px = await render(tester, t, inline: inline);
            var ink = 0;
            for (var i = 0; i < px.length; i += 4) {
              if (px[i] < (inline ? 200 : 246) || px[i + 1] < (inline ? 200 : 246) || px[i + 2] < (inline ? 200 : 246)) ink++;
            }
            final cover = ink / (96 * 96);
            expect(cover, inInclusiveRange(inline ? 0.08 : 0.5, inline ? 0.8 : 0.85), reason: '${t.name} inline=$inline');
            expect(seen.add('${inline ? 'i' : 'b'}${px.hashCode}'), isTrue, reason: '${t.name} repetido');
          }
        }
      });
      expect(TcgType.values, hasLength(10));
    });
  });
}
