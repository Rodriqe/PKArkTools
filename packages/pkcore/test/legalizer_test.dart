import 'dart:typed_data';
import 'dart:math';

import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';
import 'package:test/test.dart';

import 'v26_saves.dart';
import 'v26_corpus.dart';

/// Legalizador (2.6): cada Pokémon roto del corpus sale legal para el comprobador de pkcore, conserva
/// lo que eligió el usuario y, cuando no se puede, nada cambia en silencio: hay alternativas ya
/// comprobadas. La comprobación contra PKHeX está en `tool/check_v26_pkhex.sh`.
const _t = SynthTrainer(name: 'Prueba', tid: 4242, sid: 31337, gender: 1);

bool _legal(Pkm pk, GameVersion g) => !Legality.check(pk, g).any((i) => i.severity == LegalitySeverity.warning);

void main() {
  final saves = v26Saves(_t);
  for (final (code, game, raw) in saves) {
    if (!Legalizer.supports(game)) continue;
    group('${game.nameEs} ($code)', () {
      final trainer = SaveEditor.open(raw).readTrainer();
      final today = DateTime(2026, 12, 7);
      final lang = game.generation <= 2 ? 2 : 7;

      test('Pokémon rotos: legal, conserva lo elegido y no toca el original', () {
        final rnd = Random(code.hashCode);
        var fixed = 0, blocked = 0;
        for (final (s, f) in corpusSpecies(game, 8, rnd)) {
          for (final c in brokenVariants(game, trainer, s, f, rnd, language: lang)) {
            final before = Uint8List.fromList(c.pk.data);
            final w = LzWanted.fromPkm(c.pk);
            final r = Legalizer.legalize(c.pk, game, random: rnd, today: today, force: true);
            expect(c.pk.data, before, reason: 'el original no se toca ($code ${c.name} $s)');
            if (r.ok) {
              fixed++;
              final p = r.pokemon!;
              expect(_legal(p, game), isTrue, reason: '$code ${c.name} #$s-$f: ${Legality.check(p, game).map((i) => i.code.name)}');
              // La letra de Unown en Gen 2–3 sale de los DV / del PID, no del campo de forma.
              expect(p.species, s);
              if (s != 201 || game.generation > 3) expect(p.form, f);
              // Si salió sin sacrificar nada, lo que eligió el usuario sigue ahí.
              if (!r.alreadyLegal) {
                if (w.shiny) expect(p.isShiny, isTrue, reason: '$code ${c.name} $s variocolor');
                if (game.generation >= 3) expect(p.nature, w.nature, reason: '$code ${c.name} $s naturaleza');
                expect(w.moves.every(p.moves.contains), isTrue, reason: '$code ${c.name} $s movimientos');
                if (w.item != 0 && game.generation >= 2) expect(p.heldItem, w.item, reason: '$code ${c.name} $s objeto');
              }
            } else {
              blocked++;
              // Nunca cambia en silencio: sin Pokémon final, pero con la causa y, si se puede, alternativas legales.
              expect(r.pokemon, isNull);
              expect(r.blocks, isNotEmpty);
              for (final a in r.alternatives) {
                expect(_legal(a.pokemon, game), isTrue, reason: '$code ${c.name} #$s alternativa ${a.kind}');
                expect(a.sacrificed, isNotEmpty);
                expect(a.pokemon.species, s);
                if (s != 201 || game.generation > 3) expect(a.pokemon.form, f);
              }
            }
          }
        }
        expect(fixed, greaterThan(0), reason: '$code: algo se arregla');
        expect(fixed + blocked, greaterThan(20));
      });

      test('un Pokémon ya legal no se toca', () {
        final slot = LivingDexDb.forVersion(LivingDexDb.versionsOf(game).first).firstWhere((e) => e.creatable && (e.species == 25 || e.species == 1 || e.species == 16));
        final pk = LivingDexFactory.create(slot, game, trainer, version: LivingDexDb.versionsOf(game).first, language: lang, today: today, random: Random(1));
        pk.dataGame = game;
        if (!_legal(pk, game)) return; // plantillas con aviso del comprobador propio: nada que probar
        final r = Legalizer.legalize(pk, game, random: Random(1), today: today);
        expect(r.alreadyLegal, isTrue);
        expect(r.pokemon!.data, pk.data);
      });
    });
  }

  /// Movimientos que Garchomp solo puede tener si viene de un huevo de Gible en Platino.
  List<int> eggOnlyMoves(GameVersion game) {
    final l = LegalMoves.build(game: game, species: 445, form: 0, level: 50, fromEgg: true);
    return [for (final m in l.all) if (l.eggOnly(m)) m];
  }

  test('un movimiento huevo cabe viniendo de un huevo: conserva variocolor, objeto y movimiento', () {
    // Platino: Garchomp variocolor de nivel 50 con un movimiento huevo de Gible y Restos.
    final (_, game, raw) = saves.firstWhere((e) => e.$1 == 'pt');
    final trainer = SaveEditor.open(raw).readTrainer();
    final egg = eggOnlyMoves(game);
    expect(egg, isNotEmpty);
    final pk = PkmFactory.create(game, trainer, species: 445, level: 50, random: Random(5))..dataGame = game;
    pk.setShiny(true, random: Random(5));
    pk.setMove(0, egg.first, context: GameDataTable.forGame(game).context);
    pk.heldItem = 234; // Restos
    final r = Legalizer.legalize(pk, game, random: Random(5), today: DateTime(2026, 12, 7), force: true);
    expect(r.ok, isTrue, reason: '${r.blocks} ${r.blockedMoves}');
    expect(r.pokemon!.isShiny, isTrue);
    expect(r.pokemon!.moves, contains(egg.first));
    expect(r.pokemon!.heldItem, 234);
    expect(r.encounter!.source, LzSource.egg);
    expect(r.changes.any((c) => c.field == LzField.location), isTrue);
  });

  test('un movimiento imposible no se cambia en silencio: ofrece sustituirlo y todo lo demás se conserva', () {
    final (_, game, raw) = saves.firstWhere((e) => e.$1 == 'pt');
    final trainer = SaveEditor.open(raw).readTrainer();
    final pk = PkmFactory.create(game, trainer, species: 445, level: 50, random: Random(9))..dataGame = game;
    pk.setShiny(true, random: Random(9));
    pk.setMove(0, 5, context: GameDataTable.forGame(game).context); // Megapuño: Garchomp no lo aprende en Platino
    final r = Legalizer.legalize(pk, game, random: Random(9), today: DateTime(2026, 12, 7), force: true);
    expect(r.ok, isFalse);
    expect(r.pokemon, isNull);
    expect(r.blocks, contains(LzBlock.moves));
    expect(r.blockedMoves, contains(5));
    expect(r.alternatives, isNotEmpty);
    final a = r.alternatives.first;
    expect(a.kind, LzAlternativeKind.replaceMoves);
    expect(a.movesOut, contains(5));
    expect(a.pokemon.moves, isNot(contains(5)));
    expect(a.pokemon.isShiny, isTrue);
    expect(a.sacrificed, {LzTrait.moves});
  });

  test('no existe en el juego: sin Pokémon ni alternativas', () {
    final (_, game, raw) = saves.firstWhere((e) => e.$1 == 'e');
    final trainer = SaveEditor.open(raw).readTrainer();
    final pk = PkmFactory.create(GameVersion.scarletViolet, trainer, species: 1000, level: 50, random: Random(1));
    final r = Legalizer.create(LzWanted.fromPkm(pk), game, trainer, language: 2);
    expect(r.ok, isFalse);
    expect(r.blocks, contains(LzBlock.notInGame));
    expect(r.alternatives, isEmpty);
  });
}
