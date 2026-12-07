import 'dart:convert';
import 'dart:io' as io;
import 'dart:math';

import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';
import 'package:test/test.dart';

import 'living_dex_test.dart' show syntheticSaves;
import 'v26_corpus.dart';

/// Con `V26_ORACLE_OUT=<carpeta>` escribe como archivos sueltos, para el oráculo PKHeX
/// (`tool/check_v26_pkhex.sh`), cada Pokémon roto del corpus que el legalizador arregló (`lz_*`),
/// leído de vuelta de un save de ejemplo, y `summary.json` con los recuentos por juego.
///
/// `V26_GAMES=pt,sv` limita los juegos; `V26_COUNT=40` fija las especies por juego.
const _t = SynthTrainer(name: 'Prueba', tid: 4242, sid: 31337, gender: 1);

void main() {
  final out = io.Platform.environment['V26_ORACLE_OUT'];
  final only = io.Platform.environment['V26_GAMES']?.split(',');
  final count = int.tryParse(io.Platform.environment['V26_COUNT'] ?? '') ?? 30;
  final skip = out == null ? 'sin V26_ORACLE_OUT' : null;

  test('legalizador: corpus roto para el oráculo PKHeX', skip: skip, timeout: const Timeout(Duration(minutes: 60)), () {
    io.Directory(out!).createSync(recursive: true);
    final summary = <String, Map<String, int>>{};
    for (final (code, game, raw) in syntheticSaves(_t)) {
      if (only != null && !only.contains(code)) continue;
      if (!Legalizer.supports(game)) continue;
      final rnd = Random(code.hashCode);
      final trainerSave = SaveEditor.open(raw).readTrainer();
      final stats = summary[code] = {'cases': 0, 'fixed': 0, 'blocked': 0, 'alreadyLegal': 0, 'written': 0};
      final mons = <(String, Pkm)>[];
      final altKinds = <String, int>{};
      final lang = game.generation <= 2 ? 2 : 7;
      for (final (s, f) in corpusSpecies(game, count, rnd)) {
        for (final c in brokenVariants(game, trainerSave, s, f, rnd, language: lang)) {
          stats['cases'] = stats['cases']! + 1;
          final res = Legalizer.legalize(c.pk, game, random: rnd, today: DateTime(2026, 12, 7), force: true);
          if (res.alreadyLegal) {
            stats['alreadyLegal'] = stats['alreadyLegal']! + 1;
          } else if (res.ok) {
            stats['fixed'] = stats['fixed']! + 1;
            mons.add(('${c.name}_$s-$f', res.pokemon!));
          } else {
            stats['blocked'] = stats['blocked']! + 1;
            if (res.alternatives.isNotEmpty) stats['withAlternatives'] = (stats['withAlternatives'] ?? 0) + 1;
            for (final b in res.blocks) {
              stats['block_${b.name}'] = (stats['block_${b.name}'] ?? 0) + 1;
            }
            for (final a in res.alternatives) {
              stats['alt_${a.kind.name}'] = (stats['alt_${a.kind.name}'] ?? 0) + 1;
              mons.add(('alt${altKinds[a.kind.name] = (altKinds[a.kind.name] ?? 0) + 1}${a.kind.name}_$s-$f', a.pokemon));
              stats['altWritten'] = (stats['altWritten'] ?? 0) + 1;
            }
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
          io.File('$out/${name.startsWith('alt') ? 'lza' : 'lz'}_${code}_${i}_${k++}_$name.${pk.format.extension}').writeAsBytesSync(pk.toFile());
          stats['written'] = stats['written']! + 1;
        }
      }
    }
    io.File('$out/summary.json').writeAsStringSync(const JsonEncoder.withIndent('  ').convert(summary));
  });
}
