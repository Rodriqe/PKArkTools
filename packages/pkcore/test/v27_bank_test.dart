import 'dart:convert';
import 'dart:io' as io;
import 'dart:math';

import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

import 'v27_common.dart';

/// Banco (2.7): formato del archivo y mover/copiar entre partidas y el Banco.
///
/// Con `V27_ORACLE_OUT=<carpeta>` escribe además (para `tool/check_v27_pkhex.sh`) cada Pokémon que sale del
/// Banco a una partida, releído del save de destino (`bk_*`).
const _routes = <(String, String)>[
  ('rb', 'rb'), ('c', 'c'), ('e', 'e'), ('frlg', 'frlg'), ('pt', 'pt'), ('hgss', 'hgss'), ('b2w2', 'b2w2'),
  ('xy', 'xy'), ('oras', 'oras'), ('usum', 'usum'), ('swsh', 'swsh'), ('bdsp', 'bdsp'), ('sv', 'sv'), ('za', 'za'),
  ('rb', 'c'), ('rb', 'usum'), ('e', 'pt'), ('frlg', 'hgss'), ('pt', 'b2w2'), ('hgss', 'b2w2'), ('b2w2', 'xy'),
  ('xy', 'usum'), ('oras', 'usum'), ('usum', 'swsh'), ('usum', 'sv'), ('usum', 'bdsp'), ('swsh', 'sv'), ('sv', 'swsh'),
  ('bdsp', 'sv'), ('lgpe', 'swsh'),
];

void main() {
  var routesWithOutput = 0;
  final out = io.Platform.environment['V27_ORACLE_OUT'];

  test('formato de caja: ida y vuelta, ranuras sueltas y errores', () {
    final src = v27Saves(trainerA)['hgss']!;
    final ed = SaveEditor.open(filled(src.$2));
    final bank = Bank();
    final plan = BankTransfer.planIn(src: ed, fromGame: src.$1, refs: boxRefs(ed, 9), bank: bank, move: false);
    final res = BankTransfer.applyIn(plan, bank, ed.build(), newBoxId: testBoxId, newBoxName: (n) => 'Caja $n', source: 'HeartGold · Prueba');
    expect(res.boxes.length, 1);
    final box = res.boxes.single;
    expect(box.name, 'Caja 1');
    expect(box.count, 9);
    final text = BankCodec.encode(box);
    final json = jsonDecode(text) as Map<String, Object?>;
    expect(json['schema'], 'pkarktools-bank-box');
    expect(json['version'], 1);
    expect((json['slots']! as List).length, 9, reason: 'solo ranuras ocupadas');
    expect(text.length, lessThan(40 * 1024), reason: 'una caja = un archivo pequeño');
    final back = BankCodec.decode(text);
    expect(back.id, box.id);
    expect(back.name, box.name);
    for (var i = 0; i < BankBox.slotCount; i++) {
      expect(back.slots[i]?.bytes, box.slots[i]?.bytes);
      expect(back.slots[i]?.game, box.slots[i]?.game);
      expect(back.slots[i]?.format, box.slots[i]?.format);
    }
    expect(back.slots[0]!.source, 'HeartGold · Prueba');
    // Versión más nueva: se lee como error «newer» (nunca se sobrescribe).
    final newer = text.replaceFirst('"version": 1', '"version": 2');
    expect(() => BankCodec.decode(newer), throwsA(isA<BankFormatException>().having((e) => e.newer, 'newer', isTrue)));
    expect(() => BankCodec.decode('{no es json'), throwsA(isA<BankFormatException>()));
    expect(() => BankCodec.decode('{"schema":"otra-cosa","version":1}'), throwsA(isA<BankFormatException>()));
  });

  test('cajas sin límite: al llenarse se crean cajas nuevas con nombre', () {
    final src = v27Saves(trainerA)['pt']!;
    final ed = SaveEditor.open(filled(src.$2));
    final refs = boxRefs(ed, 75);
    expect(refs.length, greaterThan(60));
    final bank = Bank([BankBox(id: 'aaaa0001', name: 'Favoritos')]);
    final plan = BankTransfer.planIn(src: ed, fromGame: src.$1, refs: refs, bank: bank, preferredBox: 'aaaa0001', move: false);
    expect(plan.newBoxes, 2);
    final res = BankTransfer.applyIn(plan, bank, ed.build(), newBoxId: testBoxId, newBoxName: (n) => 'Caja $n');
    expect(res.boxes.length, 3);
    expect(res.boxes.first.id, 'aaaa0001');
    expect(res.boxes.fold(0, (n, b) => n + b.count), refs.length);
    expect(res.source, isNull, reason: 'al copiar no se toca el save');
  });

  test('mover al Banco quita del save; copiar no; el equipo conserva el último', () {
    final src = v27Saves(trainerA)['e']!;
    final raw = filled(src.$2);
    final ed = SaveEditor.open(raw);
    ed.set(const SlotRef.party(0), ed.get(boxRefs(ed, 1).first));
    final bank = Bank();
    final refs = [...boxRefs(ed, 4), const SlotRef.party(0)];
    final plan = BankTransfer.planIn(src: ed, fromGame: src.$1, refs: refs, bank: bank);
    expect(plan.ready.length, 4, reason: 'el único del equipo no se mueve');
    expect(plan.items.where((i) => i.skip == BankSkip.lastInParty).length, 1);
    final res = BankTransfer.applyIn(plan, bank, ed.build(), newBoxId: testBoxId, newBoxName: (n) => 'Caja $n');
    final re = SaveEditor.open(res.source!);
    for (final r in refs.take(4)) {
      expect(re.get(r), isNull);
    }
    expect(re.get(const SlotRef.party(0)), isNotNull);
  });

  for (final (s, d, same) in [for (final (s, d) in _routes) ...[(s, d, false), (s, d, true)]]) {
    test('Banco $s → $d (${same ? 'mismo entrenador' : 'otro entrenador'}): sale legal, igual y sin tocar el origen', () {
      final all = v27Saves(trainerA);
      final dstAll = v27Saves(same ? trainerA : trainerB);
      final (sg, sraw) = all[s]!;
      final (dg, draw) = dstAll[d]!;
      final srcBytes = filled(sraw);
      final se = SaveEditor.open(srcBytes);
      final refs = boxRefs(se, 40, step: 5);
      expect(refs, isNotEmpty);
      final bank = Bank();
      final plan = BankTransfer.planIn(src: se, fromGame: sg, refs: refs, bank: bank, move: false);
      final inn = BankTransfer.applyIn(plan, bank, srcBytes, newBoxId: testBoxId, newBoxName: (n) => 'Caja $n');
      bank.boxes
        ..clear()
        ..addAll([for (final b in inn.boxes) BankCodec.decode(BankCodec.encode(b))]);
      expect(bank.total, plan.ready.length);
      final dst = SaveEditor.open(draw);
      final outPlan = BankTransfer.planOut(
          bank: bank, refs: [for (final (r, _) in bank.all) r], dst: dst, toGame: dg, move: true, language: 2, today: DateTime(2026, 11, 30), random: Random(5));
      for (final i in outPlan.ready) {
        expect(i.legal, isTrue, reason: '${i.from}');
      }
      if (outPlan.ready.isEmpty) return; // ruta sin Pokémon transferibles en este ejemplo
      routesWithOutput++;
      final res = BankTransfer.applyOut(outPlan, bank, draw);
      final re = SaveEditor.open(res.destination);
      var k = 0;
      for (final i in outPlan.ready) {
        final pk = re.get(i.target!)!;
        expect(pk.species, i.result.pk!.species);
        expect(pk.pid, i.result.pk!.pid);
        if (out != null) io.File('$out/bk_${s}_$d${same ? 's' : 'o'}_${k++}_${pk.species}.${pk.format.extension}').writeAsBytesSync(pk.toFile());
      }
      expect(res.boxes.fold(0, (n, b) => n + b.count), bank.total - 0, reason: 'al mover salen del Banco');
      // El save de origen no cambió.
      expect(SaveEditor.open(srcBytes).get(refs.first)!.species, se.get(refs.first)!.species);
    });
  }

  tearDownAll(() {
    expect(routesWithOutput, greaterThanOrEqualTo(50), reason: 'casi todas las rutas sacan Pokémon');
  });
}
