import 'dart:convert';
import 'dart:io' as io;
import 'dart:math';
import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';
import 'package:test/test.dart';

import 'living_dex_test.dart' show syntheticSaves;

/// Con `V25_ORACLE_OUT=<carpeta>` escribe, como archivos sueltos para el oráculo
/// PKHeX (`tool/check_v25_pkhex.sh`):
///
/// * `ev_*`: cada evolución por intercambio posible en cada juego principal de
///   Gen 1–9 (Pokémon legales de la Living Dex), hecha dentro de un save, con el
///   Pokémon propio del dueño del save y con uno de otro entrenador, y `evsrc_*`
///   con el Pokémon de partida (con su objeto) para distinguir un origen ilegal.
/// * `bt_*`: transferencias en lote entre saves de ejemplo (todas las rutas
///   reales de Gen 1 a Gen 9), moviendo y copiando, releídas del save de destino.
///
/// y `summary.json` con lo que pkcore rechazó por ilegal.
const _a = SynthTrainer(name: 'Prueba', tid: 4242, sid: 31337, gender: 1);
const _b = SynthTrainer(name: 'Tester', tid: 60123, sid: 999, gender: 0);

Map<String, (GameVersion, Uint8List)> _saves(SynthTrainer t) => {
      for (final (code, game, raw) in syntheticSaves(t)) code: (game, raw),
    };

void _write(String out, String name, Pkm pk) =>
    io.File('$out/$name.${pk.format.extension}').writeAsBytesSync(pk.toFile());

/// Rutas reales entre juegos (código origen, código destino).
const _routes = <(String, String)>[
  ('rb', 'c'), ('c', 'rb'), ('rb', 'usum'), ('c', 'usum'),
  ('e', 'pt'), ('frlg', 'hgss'),
  ('pt', 'b2w2'), ('hgss', 'b2w2'),
  ('b2w2', 'xy'), ('b2w2', 'oras'),
  ('xy', 'usum'), ('oras', 'usum'),
  ('usum', 'swsh'), ('usum', 'sv'), ('usum', 'bdsp'),
  ('lgpe', 'swsh'), ('lgpe', 'sv'),
  ('swsh', 'sv'), ('sv', 'swsh'), ('bdsp', 'sv'), ('bdsp', 'swsh'),
];

void main() {
  final out = io.Platform.environment['V25_ORACLE_OUT'];
  final skip = out == null ? 'sin V25_ORACLE_OUT' : null;

  test('evoluciones por intercambio para el oráculo PKHeX', skip: skip, timeout: const Timeout(Duration(minutes: 15)), () {
    io.Directory(out!).createSync(recursive: true);
    final own = _saves(_a), other = _saves(_b);
    var written = 0;
    for (final code in own.keys) {
      final (game, raw) = own[code]!;
      if (game.isColosseumOrXd || game == GameVersion.letsGo || game == GameVersion.legendsArceus || game == GameVersion.legendsZA) continue;
      final ed = SaveEditor.open(raw);
      final plan = LivingDex.plan(ed);
      final lang = ed.format.isGameBoy ? 2 : 2;
      final mons = LivingDex.generate(ed, plan, language: lang, random: Random(7), today: DateTime(2026, 11, 29)).pokemon;
      // Reabrir el save con los Pokémon colocados: es lo que lee un jugador.
      for (final mon in mons) {
        for (final step in Evolutions.from(mon.species, mon.form)) {
          if (step.kind != EvolutionKind.trade && step.kind != EvolutionKind.tradeItem) continue;
          final needItem = step.kind == EvolutionKind.tradeItem;
          final item = needItem ? TradeEvolution.gameItemId(step.argument, game) : 0;
          if (needItem && (item == null || game.generation == 1)) continue;
          for (final (caseName, fresh) in [('own', own[code]!.$2), ('other', other[code]!.$2)]) {
            final e = SaveEditor.open(fresh);
            final pk = mon.clone()..dataGame = game;
            if (needItem) pk.heldItem = item!;
            pk.refreshChecksum();
            try {
              e.set(const SlotRef.party(0), pk);
            } on SaveEditException {
              continue;
            }
            final opts = TradeEvolution.options(e.get(const SlotRef.party(0))!, game);
            final o = opts.where((x) => x.toSpecies == step.to).firstOrNull;
            if (o == null) continue; // no se ofrece en este juego (especie ausente…)
            final tag = '${code}_${caseName}_${mon.species}-${mon.form}_${step.to}';
            _write(out, 'evsrc_$tag', e.get(const SlotRef.party(0))!);
            EvolveSlotsEdit([const SlotRef.party(0)], targets: {const SlotRef.party(0): step.to}).applyTo(e);
            final back = SaveEditor.open(e.build()).get(const SlotRef.party(0))!;
            expect(back.species, step.to);
            _write(out, 'ev_$tag', back);
            written++;
          }
        }
      }
    }
    io.File('$out/ev_count.txt').writeAsStringSync('$written');
    expect(written, greaterThan(100));
  });

  test('transferencias en lote para el oráculo PKHeX', skip: skip, timeout: const Timeout(Duration(minutes: 30)), () {
    io.Directory(out!).createSync(recursive: true);
    final src = _saves(_a), dst = _saves(_b);
    final summary = <Map<String, Object?>>[];
    for (final (s, d) in _routes) {
      final (sg, sraw) = src[s]!;
      final (dg, draw) = dst[d]!;
      for (final move in [true, false]) {
        final se = SaveEditor.open(sraw);
        final plan0 = LivingDex.plan(se);
        LivingDex.apply(se, plan0, language: 2, random: Random(3), today: DateTime(2026, 11, 29));
        final srcBytes = se.build();
        final srcEd = SaveEditor.open(srcBytes);
        // Cada séptimo Pokémon de las cajas (hasta 60) + equipo vacío.
        final refs = <SlotRef>[];
        var n = 0;
        for (var b = 0; b < srcEd.boxCount && refs.length < 60; b++) {
          for (var sl = 0; sl < srcEd.boxSlotCount && refs.length < 60; sl++) {
            if (srcEd.get(SlotRef.box(b, sl)) != null && n++ % 7 == 0) refs.add(SlotRef.box(b, sl));
          }
        }
        final dstEd = SaveEditor.open(draw);
        final plan = BatchTransfer.plan(
            src: srcEd, fromGame: sg, refs: refs, dst: dstEd, toGame: dg, move: move, language: 2, today: DateTime(2026, 11, 30), random: Random(5));
        final skips = <String, int>{};
        for (final e in plan.skips.entries) {
          skips[e.value.name] = (skips[e.value.name] ?? 0) + 1;
        }
        final blocked = plan.items.where((i) => !i.result.ok).length;
        summary.add({
          'route': '$s→$d',
          'move': move,
          'selected': refs.length,
          'blocked': blocked,
          'ready': plan.ready.length,
          'skips': skips,
          'returnedItems': plan.returnedItems.length,
        });
        if (plan.ready.isEmpty) continue;
        final res = BatchTransfer.apply(plan, srcBytes, draw);
        final re = SaveEditor.open(res.destination);
        var k = 0;
        for (final i in plan.ready) {
          final pk = re.get(i.target!)!;
          _write(out, 'bt_${s}_${d}_${move ? 'mv' : 'cp'}_${k++}_${pk.species}', pk);
        }
        if (move) {
          int total(SaveEditor e) => [
                for (var b = 0; b < e.boxCount; b++)
                  for (var x = 0; x < e.boxSlotCount; x++) e.get(SlotRef.box(b, x)),
              ].whereType<Pkm>().length;
          // (Las cajas de Gen 1/2 son listas compactadas: los huecos se corren al quitar.)
          expect(total(SaveEditor.open(res.source!)), total(srcEd) - plan.ready.length, reason: '$s→$d: se quitan del origen');
        }
      }
    }
    io.File('$out/summary.json').writeAsStringSync(const JsonEncoder.withIndent('  ').convert(summary));
    expect(summary.any((e) => (e['ready'] as int) > 0), isTrue);
  });
}
