import 'dart:io' as io;
import 'dart:math';

import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

import 'v27_common.dart';
import 'v28_common.dart';

/// Huevos y guardería (2.8): reglas de herencia y que cada huevo y cada eclosionado sean legales.
///
/// Con `V28_ORACLE_OUT=<carpeta>` escribe cada huevo (`egg_*`) y su eclosionado (`hat_*`) para `tool/check_v28_pkhex.sh`.
void main() {
  final out = io.Platform.environment['V28_ORACLE_OUT'];
  final saves = v28Saves(trainerA);
  const games = ['rs', 'e', 'frlg', 'dp', 'pt', 'hgss', 'bw', 'b2w2', 'xy', 'oras', 'sm', 'usum', 'swsh', 'bdsp', 'sv'];

  for (final code in games) {
    test('huevos en $code: padres con Ditto y macho + hembra', () {
      final (game, raw) = saves[code]!;
      final ed = SaveEditor.open(filled(raw));
      final trainer = ed.readTrainer();
      final mons = allBoxMons(ed);
      expect(EggMaker.supports(game), isTrue);
      var made = 0;
      final rnd = Random(5);
      // Con Ditto: una cría por cada especie criable de la caja (muestra de 25).
      final pairs = <(Pkm, Pkm)>[];
      final ditto = mons.where((m) => m.species == 132).firstOrNull;
      for (final p in mons) {
        if (ditto != null && EggMaker.check(p, ditto, game).ok) pairs.add((p, ditto));
      }
      pairs.shuffle(rnd);
      final sx = sexPair(mons, game);
      if (sx != null) pairs.insert(0, sx);
      expect(pairs, isNotEmpty, reason: code);
      var blocked = 0;
      for (final (a, b) in pairs.take(25)) {
        final r = EggMaker.make(a, b, game, trainer, random: Random(made * 7 + 1), today: DateTime(2026, 12, 7), language: 2);
        if (!r.ok) {
          blocked++;
          continue;
        }
        made++;
        final o = r.outcome!;
        expect(o.egg.isEgg, isTrue, reason: '$code ${a.species}×${b.species}');
        expect(o.hatched.isEgg, isFalse);
        expect(Legality.check(o.hatched, game).where((i) => i.severity == LegalitySeverity.warning), isEmpty,
            reason: '$code ${o.hatched.species} eclosionado');
        if (out != null) {
          io.File('$out/hat_${code}_${made}_${o.hatched.species}.${o.hatched.format.extension}').writeAsBytesSync(o.hatched.toFile());
          io.File('$out/egg_${code}_${made}_${o.egg.species}.${o.egg.format.extension}').writeAsBytesSync(o.egg.toFile());
        }
      }
      expect(made, greaterThan(code == 'rs' ? 0 : 10), reason: '$code: $made huevos, $blocked sin sacar');
    });
  }

  int itemId(GameVersion game, String name) => GameStrings.itemList(game.generation, DataLanguage.en).indexOf(name);

  test('reglas: Piedra Eterna, Lazo Destino, Ball y motivos de bloqueo', () {
    for (final code in ['pt', 'b2w2', 'oras', 'usum', 'swsh']) {
      final (game, raw) = saves[code]!;
      final ed = SaveEditor.open(filled(raw));
      final trainer = ed.readTrainer();
      final mons = allBoxMons(ed);
      final ditto = mons.firstWhere((m) => m.species == 132);
      final ever = itemId(game, 'Everstone');
      final knot = itemId(game, 'Destiny Knot');
      expect(ever, greaterThan(0), reason: code);
      var natureOk = 0, tried = 0, knotOk = 0;
      for (final p in mons.where((m) => m.species != 132 && EggMaker.check(m, ditto, game).ok).take(12)) {
        final a = p.clone()..heldItem = ever;
        final r = EggMaker.make(a, ditto, game, trainer, random: Random(tried + 1), today: DateTime(2026, 12, 7));
        tried++;
        if (!r.ok) continue;
        if (r.outcome!.egg.nature == a.nature) natureOk++;
        final k = ditto.clone()..heldItem = knot;
        final r2 = EggMaker.make(p, k, game, trainer, random: Random(tried + 9), today: DateTime(2026, 12, 7));
        if (r2.ok && game.generation >= 4 && r2.outcome!.inheritance.ivCount >= 3) knotOk++;
      }
      expect(natureOk, greaterThan(tried ~/ 2), reason: '$code: la naturaleza de la Piedra Eterna se conserva ($natureOk/$tried)');
      if (game.generation >= 4) expect(knotOk, greaterThan(0), reason: code);
    }
  });

  test('motivos de bloqueo', () {
    final (game, raw) = saves['pt']!;
    final ed = SaveEditor.open(filled(raw));
    final trainer = ed.readTrainer();
    final mons = allBoxMons(ed);
    final ditto = mons.firstWhere((m) => m.species == 132);
    final legend = mons.firstWhere((m) => const {144, 145, 146, 243, 244, 245, 249, 250, 377, 378, 379, 380, 381, 480, 481, 482, 483, 484, 485, 486, 487, 488}.contains(m.species)); // grupo Desconocido
    expect(EggMaker.check(legend, ditto, game).block, EggBlock.undiscovered);
    expect(EggMaker.check(ditto, ditto.clone(), game).block, EggBlock.twoDitto);
    final males = mons.where((m) => m.gender == 0 && m.species != 132 && m.species != 150).toList();
    final a = males.first;
    final b = males.firstWhere((m) => m != a && EggMaker.check(a, m, game).block == EggBlock.sameGender, orElse: () => a);
    expect(EggMaker.check(a, b, game).block, EggBlock.sameGender);
    final genderless = mons.firstWhere((m) => m.gender == 2 && !{144, 145, 146, 243, 244, 245, 249, 250}.contains(m.species) && m.species != 132 && !{144, 145, 146, 243, 244, 245, 249, 250, 251}.contains(m.species));
    expect(EggMaker.check(genderless, males.first, game).ok, isFalse);
    // Un huevo no es un padre válido.
    final egg = males.first.clone()..isEgg = true;
    expect(EggMaker.check(egg, ditto, game).block, EggBlock.invalidParent);
    // Sin guardería en Let's Go / Leyendas Arceus.
    expect(EggMaker.supports(GameVersion.legendsArceus), isFalse);
    expect(EggMaker.supports(GameVersion.letsGo), isFalse);
    expect(EggMaker.make(a, b, game, trainer).block, EggBlock.sameGender);
    // Bebé de incienso: sin incienso, se pide.
    final marill = mons.firstWhere((m) => m.species == 183);
    expect(EggMaker.check(marill, ditto, game).block, EggBlock.needsIncense);
    final inc = itemId(game, 'Sea Incense');
    final withInc = marill.clone()..heldItem = inc;
    final r = EggMaker.check(withInc, ditto, game);
    expect(r.ok, isTrue);
    expect(r.species, 298, reason: 'Azurill');
  });

  test('movimiento huevo: lo pasa el macho (Gen 3–5) o cualquiera (Gen 6+) y es legal', () {
    for (final code in ['pt', 'b2w2', 'xy', 'usum']) {
      final (game, raw) = saves[code]!;
      final ed = SaveEditor.open(filled(raw));
      final trainer = ed.readTrainer();
      final mons = allBoxMons(ed);
      final ditto = mons.firstWhere((m) => m.species == 132);
      final table = GameDataTable.forGame(game);
      var inherited = 0;
      for (final p in mons) {
        if (p.species == 132 || p.form != 0 || (game.generation <= 5 && p.gender != 0) || !EggMaker.check(p, ditto, game).ok) continue;
        final baby = EggMaker.check(p, ditto, game);
        final eggMoves = table.eggMoves(baby.species, baby.form);
        if (eggMoves.isEmpty) continue;
        final parent = p.clone()
          ..dataGame = game
          ..setMove(0, eggMoves.first, context: table.context);
        final r = EggMaker.make(parent, ditto, game, trainer, random: Random(3), today: DateTime(2026, 12, 7));
        if (!r.ok) continue;
        final o = r.outcome!;
        if (o.inheritance.eggMove == eggMoves.first) {
          inherited++;
          expect(o.hatched.moves, contains(eggMoves.first), reason: '$code ${baby.species}');
          expect(Legality.check(o.hatched, game).where((i) => i.severity == LegalitySeverity.warning), isEmpty);
        }
        if (inherited >= 4) break;
      }
      expect(inherited, greaterThan(0), reason: '$code: ningún huevo heredó un movimiento huevo');
    }
  });
}
