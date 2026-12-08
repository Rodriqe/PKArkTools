import 'dart:io' as io;
import 'dart:math';

import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

import 'v27_common.dart';
import 'v28_common.dart';

/// RNG (2.8): método del PID/IV de Gen 3 y 4 y cambio de naturaleza conservando el variocolor.
///
/// Con `V28_ORACLE_OUT=<carpeta>` escribe cada Pokémon cambiado (`rng_*`) para `tool/check_v28_pkhex.sh`.
void main() {
  final out = io.Platform.environment['V28_ORACLE_OUT'];
  final saves = v28Saves(trainerA);

  test('analiza: un PID de la semilla 0x1234ABCD sale como método 1, 2 y 4 con su semilla', () {
    // Se genera a mano con el LCRNG y se comprueba que el análisis la recupera.
    int next(int s) => (s * 0x41C64E6D + 0x6073) & 0xFFFFFFFF;
    final (game, raw) = saves['e']!;
    final ed = SaveEditor.open(filled(raw));
    final base = allBoxMons(ed).firstWhere((m) => !m.isEgg);
    for (final (method, ivFrames) in [(RngMethod.method1, [2, 3]), (RngMethod.method2, [3, 4]), (RngMethod.method4, [2, 4])]) {
      const seed = 0x1234ABCD;
      final fr = <int>[];
      var s = seed;
      for (var i = 0; i < 5; i++) {
        s = next(s);
        fr.add(s);
      }
      final pid = (fr[1] & 0xFFFF0000) | (fr[0] >> 16);
      final iv1 = (fr[ivFrames[0]] >> 16) & 0x7FFF, iv2 = (fr[ivFrames[1]] >> 16) & 0x7FFF;
      final pk = base.clone()
        ..pid = pid
        ..setIvs([iv1 & 31, (iv1 >> 5) & 31, (iv1 >> 10) & 31, (iv2 >> 5) & 31, (iv2 >> 10) & 31, iv2 & 31]);
      final info = RngTool.analyze(pk);
      expect(info.method, method, reason: '$method');
      expect(info.seed, seed);
      expect(info.nature, pid % 25);
      expect(game.generation, 3);
    }
  });

  for (final code in ['rs', 'e', 'frlg', 'dp', 'pt', 'hgss']) {
    test('naturaleza en $code: mismo variocolor, género y habilidad; legal', () {
      final (game, raw) = saves[code]!;
      final ed = SaveEditor.open(filled(raw));
      final mons = allBoxMons(ed).where((m) => !m.isEgg).toList();
      expect(RngTool.supports(game), isTrue);
      var tried = 0, changed = 0, blocked = 0, hatched = 0;
      final rnd = Random(2);
      mons.shuffle(rnd);
      for (final pk in mons.take(18)) {
        final plan = RngTool.plan(pk, game, random: Random(tried + 1), maxFrames: 30000000);
        tried++;
        if (!plan.any) {
          blocked++;
          continue;
        }
        if (plan.info.hatched) hatched++;
        final opts = plan.options.where((o) => o.possible).toList()..shuffle(rnd);
        for (final o in opts.take(2)) {
          final r = o.result!;
          expect(r.nature, o.nature, reason: '$code ${pk.species}');
          expect(r.isShiny, pk.isShiny, reason: 'variocolor $code ${pk.species}');
          expect(r.gender, pk.gender, reason: 'género $code ${pk.species}');
          expect(r.abilitySlot, pk.abilitySlot, reason: 'habilidad $code ${pk.species}');
          expect(r.species, pk.species);
          expect(r.otName, pk.otName);
          expect(r.tid, pk.tid);
          if (!plan.info.hatched) {
            // Mismo método y una semilla real.
            final after = RngTool.analyze(r);
            expect(after.method, plan.info.method, reason: '$code ${pk.species}: el método se conserva');
          } else {
            expect(r.ivs, pk.ivs, reason: 'huevo: los IV no cambian');
          }
          changed++;
          if (out != null) {
            io.File('$out/rng_${code}_${changed}_${pk.species}.${r.format.extension}').writeAsBytesSync(r.toFile());
          }
        }
      }
      expect(changed, greaterThan(0), reason: '$code: $tried probados, $blocked bloqueados, $hatched de huevo');
    });
  }

  // Pokémon salvajes y fijos (no de huevo): su PID sale del LCRNG (método 1, 2 o 4) y se cambia buscando otra semilla real.
  const wild = {
    'rs': [263, 261, 276, 273, 283, 300, 129, 118, 74, 41],
    'e': [263, 261, 276, 273, 283, 300, 129, 118, 74, 41],
    'frlg': [19, 16, 21, 41, 54, 60, 129, 118, 74, 96],
    'dp': [396, 399, 401, 403, 412, 415, 41, 129, 74, 63],
    'pt': [396, 399, 401, 403, 412, 415, 41, 129, 74, 63],
    'hgss': [396, 399, 161, 163, 165, 167, 41, 129, 74, 63],
  };
  for (final code in wild.keys) {
    test('naturaleza en $code con Pokémon salvajes y fijos (método del RNG)', () {
      final (game, raw) = saves[code]!;
      final ed = SaveEditor.open(raw);
      final trainer = ed.readTrainer();
      var viaMethod = 0, tried = 0;
      for (final sp in wild[code]!) {
        for (final shiny in [false, true]) {
          final r = Legalizer.create(LzWanted(species: sp, level: 20, shiny: shiny, nature: 3, ivs: [31, 20, 25, 12, 30, 28]), game, trainer, random: Random(sp), today: DateTime(2026, 12, 7));
          final pk = r.pokemon;
          if (pk == null) continue;
          tried++;
          final plan = RngTool.plan(pk, game, random: Random(sp), maxFrames: 150000000);
          if (plan.info.hatched || !plan.any) continue;
          final o = plan.options.where((o) => o.possible).toList()..shuffle(Random(sp));
          for (final opt in o.take(2)) {
            final res = opt.result!;
            expect(res.nature, opt.nature);
            expect(res.isShiny, pk.isShiny, reason: '$code $sp');
            expect(RngTool.analyze(res).method, plan.info.method, reason: '$code $sp');
            expect(res.gender, pk.gender);
            viaMethod++;
            if (out != null) io.File('$out/rng_w${code}_${viaMethod}_$sp.${res.format.extension}').writeAsBytesSync(res.toFile());
          }
        }
      }
      expect(tried, greaterThan(4), reason: code);
      if (!{'rs', 'hgss'}.contains(code)) expect(viaMethod, greaterThan(0), reason: '$code: $tried probados, ninguno por método del RNG');
    });
  }

  test('bloqueos: Gen 5+, eventos y naturaleza igual', () {
    final (game, raw) = saves['b2w2']!;
    final ed = SaveEditor.open(filled(raw));
    final pk = allBoxMons(ed).first;
    final plan = RngTool.plan(pk, game);
    expect(plan.block, RngBlock.generation);
    expect(plan.any, isFalse);
    final (g3, r3) = saves['e']!;
    final mon = allBoxMons(SaveEditor.open(filled(r3))).firstWhere((m) => !m.isEgg && !m.hatchedFromEgg);
    final p3 = RngTool.plan(mon, g3, maxFrames: 2000000);
    expect(p3.options[mon.nature].block, RngBlock.same);
  });
}
