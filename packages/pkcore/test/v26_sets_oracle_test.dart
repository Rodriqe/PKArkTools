import 'dart:convert';
import 'dart:io' as io;
import 'dart:math';

import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';
import 'package:test/test.dart';

import 'living_dex_test.dart' show syntheticSaves;
import 'v26_sets_corpus.dart';

/// Con `V26_ORACLE_OUT=<carpeta>` escribe como archivos sueltos, para el oráculo PKHeX
/// (`tool/check_v26_pkhex.sh`), cada Pokémon que el constructor de sets crea (`set_*`) y la primera
/// alternativa de los sets imposibles tal cual (`seta_*`), releídos de un save de ejemplo, y
/// `summary_sets.json` con los recuentos por juego.
///
/// `V26_GAMES=pt,sv` limita los juegos.
const _t = SynthTrainer(name: 'Prueba', tid: 4242, sid: 31337, gender: 1);

void main() {
  final out = io.Platform.environment['V26_ORACLE_OUT'];
  final only = io.Platform.environment['V26_GAMES']?.split(',');
  final skip = out == null ? 'sin V26_ORACLE_OUT' : null;

  test('constructor de sets: corpus de Showdown para el oráculo PKHeX', skip: skip, timeout: const Timeout(Duration(minutes: 60)), () {
    io.Directory(out!).createSync(recursive: true);
    final corpus = showdownCorpus();
    final summary = <String, Map<String, int>>{};
    for (final (code, game, raw) in syntheticSaves(_t)) {
      if (only != null && !only.contains(code)) continue;
      if (!Legalizer.supports(game)) continue;
      final rnd = Random(code.hashCode);
      final trainer = SaveEditor.open(raw).readTrainer();
      final stats = summary[code] = {'sets': 0, 'built': 0, 'alternative': 0, 'impossible': 0, 'written': 0};
      final mons = <(String, Pkm)>[];
      var idx = 0;
      for (final text in corpus) {
        for (final r in SetBuilder.buildAll(text, game, trainer, language: game.generation <= 2 ? 2 : 7, random: rnd, today: DateTime(2026, 12, 7))) {
          stats['sets'] = stats['sets']! + 1;
          idx++;
          if (r.ok) {
            stats['built'] = stats['built']! + 1;
            mons.add(('set${idx}_${r.pokemon!.species}-${r.pokemon!.form}', r.pokemon!));
          } else if (r.alternatives.isNotEmpty) {
            stats['alternative'] = stats['alternative']! + 1;
            mons.add(('seta${idx}_${r.alternatives.first.pokemon.species}-${r.alternatives.first.pokemon.form}', r.alternatives.first.pokemon));
          } else {
            stats['impossible'] = stats['impossible']! + 1;
            final why = r.blocks.contains(LzBlock.notInGame) ? 'notInGame' : (r.blocks.contains(LzBlock.noEncounter) ? 'noEncounter' : 'other');
            stats[why] = (stats[why] ?? 0) + 1;
          }
        }
      }
      // Se colocan en un save y se releen: es lo que lee un jugador.
      var i = 0;
      while (i < mons.length) {
        final ed = SaveEditor.open(raw);
        final chunk = <(String, SlotRef)>[];
        for (var b = 0; b < ed.boxCount && i < mons.length; b++) {
          for (var sl = 0; sl < ed.boxSlotCount && i < mons.length; sl++) {
            final ref = SlotRef.box(b, sl);
            try {
              ed.set(ref, mons[i].$2.clone());
              chunk.add((mons[i].$1, ref));
            } on SaveEditException {
              // no cabe en este formato
            }
            i++;
          }
        }
        final re = SaveEditor.open(ed.build());
        var k = 0;
        for (final (name, ref) in chunk) {
          final pk = re.get(ref);
          if (pk == null) continue;
          io.File('$out/${name.startsWith('seta') ? 'seta' : 'set'}_${code}_${i}_${k++}_$name.${pk.format.extension}').writeAsBytesSync(pk.toFile());
          stats['written'] = stats['written']! + 1;
        }
      }
    }
    io.File('$out/summary_sets.json').writeAsStringSync(const JsonEncoder.withIndent('  ').convert(summary));
  });
}
