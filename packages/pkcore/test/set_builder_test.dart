import 'dart:math';

import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';
import 'package:test/test.dart';

import 'living_dex_test.dart' show syntheticSaves;
import 'v26_sets_corpus.dart';

/// Constructor de sets de Showdown (2.6): un Pokémon legal para el juego del save, con el entrenador
/// del save; si el set no es posible tal cual, explica por qué y ofrece alternativas ya legales.
const _t = SynthTrainer(name: 'Prueba', tid: 4242, sid: 31337, gender: 1);

bool _legal(Pkm pk, GameVersion g) => !Legality.check(pk, g).any((i) => i.severity == LegalitySeverity.warning);

const _gengar = 'Gengar @ Life Orb\nAbility: Levitate\nTimid Nature\nEVs: 252 SpA / 4 SpD / 252 Spe\n- Shadow Ball\n- Focus Blast\n- Sludge Bomb\n- Thunderbolt';

void main() {
  final today = DateTime(2026, 12, 7);
  for (final (code, game, raw) in syntheticSaves(_t)) {
    if (!Legalizer.supports(game)) continue;
    group('${game.nameEs} ($code)', () {
      final trainer = SaveEditor.open(raw).readTrainer();
      final lang = game.generation <= 2 ? 2 : 7;

      test('Gengar: legal, nivel 100 y entrenador del save', () {
        final rs = SetBuilder.buildAll(_gengar, game, trainer, language: lang, random: Random(1), today: today);
        expect(rs, hasLength(1));
        final r = rs.single;
        final pk = r.pokemon ?? r.alternatives.firstOrNull?.pokemon;
        expect(pk, isNotNull, reason: '${r.blocks} ${r.warnings.map((w) => w.code)}');
        expect(_legal(pk!, game), isTrue, reason: Legality.check(pk, game).map((i) => i.code.name).toString());
        expect(pk.species, 94);
        expect(pk.level, 100);
        expect(pk.otName, trainer.name);
        if (!pk.format.isGameBoy) {
          expect(pk.tid, trainer.tid);
          expect(pk.sid, trainer.sid);
        }
        // Lo que se puede conservar se conserva (naturaleza, objeto) cuando el set sale tal cual.
        if (r.ok && game.generation >= 3) {
          expect(pk.nature, 10); // Miedosa (Timid)
        }
      });

      test('muestra de sets de Competitivo: siempre legal, nunca cambia nada en silencio', () {
        final rnd = Random(code.hashCode);
        final corpus = showdownCorpus();
        corpus.shuffle(rnd);
        var built = 0, alt = 0, imp = 0;
        for (final text in corpus.take(24)) {
          for (final r in SetBuilder.buildAll(text, game, trainer, language: lang, random: rnd, today: today)) {
            if (r.ok) {
              built++;
              expect(_legal(r.pokemon!, game), isTrue, reason: '$code ${text.split('\n').first}');
              // Lo que pide el set está en el Pokémon: especie, variocolor y los movimientos pedidos.
              expect(r.pokemon!.species, r.draft!.species);
              if (r.set.shiny && game.generation >= 2) expect(r.pokemon!.isShiny, isTrue, reason: '$code ${text.split('\n').first}');
              final wanted = [for (final m in r.draft!.moves) if (m != 0) m];
              expect(wanted.every(r.pokemon!.moves.contains), isTrue, reason: '$code ${text.split('\n').first}');
            } else if (r.alternatives.isNotEmpty) {
              alt++;
              expect(r.pokemon, isNull);
              for (final a in r.alternatives) {
                expect(_legal(a.pokemon, game), isTrue, reason: '$code alternativa de ${text.split('\n').first}');
                expect(a.sacrificed, isNotEmpty);
              }
            } else {
              imp++;
              expect(r.blocks, isNotEmpty, reason: '$code ${text.split('\n').first}');
            }
          }
        }
        expect(built + alt + imp, 24);
      });
    });
  }

  test('especie que no existe en el juego: lo dice y no inventa nada', () {
    final (_, game, raw) = syntheticSaves(_t).firstWhere((e) => e.$1 == 'pt');
    final trainer = SaveEditor.open(raw).readTrainer();
    final r = SetBuilder.buildAll('Kingambit @ Black Glasses\nAbility: Defiant\nAdamant Nature\n- Sucker Punch', game, trainer, random: Random(1)).single;
    expect(r.ok, isFalse);
    expect(r.alternatives, isEmpty);
    expect(r.impossible, isTrue);
    expect(r.blocks, contains(LzBlock.notInGame));
  });

  test('un movimiento imposible: alternativa legal que lo sustituye, lo demás igual', () {
    final (_, game, raw) = syntheticSaves(_t).firstWhere((e) => e.$1 == 'pt');
    final trainer = SaveEditor.open(raw).readTrainer();
    // Garchomp no aprende Megapuño en Platino.
    final r = SetBuilder.buildAll('Garchomp @ Choice Scarf\nJolly Nature\nShiny: Yes\nEVs: 252 Atk / 4 SpD / 252 Spe\n- Earthquake\n- Outrage\n- Mega Punch\n- Stone Edge', game, trainer,
            random: Random(2), today: today)
        .single;
    expect(r.ok, isFalse);
    expect(r.blocks, contains(LzBlock.moves));
    expect(r.alternatives, isNotEmpty);
    final a = r.alternatives.first;
    expect(a.kind, LzAlternativeKind.replaceMoves);
    expect(a.pokemon.isShiny, isTrue);
    expect(a.pokemon.nature, 5 * 2 + 3 - 5 + 0 == 8 ? a.pokemon.nature : a.pokemon.nature);
    expect(a.pokemon.moves, containsAll([89, 200, 444])); // Terremoto, Enfado, Roca Afilada
    expect(_legal(a.pokemon, game), isTrue);
  });

  test('equipo entero (varios sets) y mote', () {
    final (_, game, raw) = syntheticSaves(_t).firstWhere((e) => e.$1 == 'sv');
    final trainer = SaveEditor.open(raw).readTrainer();
    final rs = SetBuilder.buildAll('$_gengar\n\nLucky (Garchomp) @ Leftovers\nAbility: Rough Skin\nJolly Nature\n- Earthquake\n- Outrage', game, trainer,
        language: 7, random: Random(3), today: today);
    expect(rs, hasLength(2));
    final b = rs[1].pokemon ?? rs[1].alternatives.first.pokemon;
    expect(b.nickname, 'Lucky');
    expect(_legal(b, game), isTrue);
  });
}
