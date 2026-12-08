import 'dart:io' as io;
import 'dart:math';
import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';
import 'package:test/test.dart';

import 'v27_common.dart';

/// Living Dex con lo que tienes (2.7): ordena una caja con Pokémon reales del Banco y de otras partidas.
///
/// Con `V27_ORACLE_OUT=<carpeta>` escribe (para `tool/check_v27_pkhex.sh`) cada Pokémon que el plan lleva al destino,
/// releído del save nuevo (`ldx_*`).
void main() {
  final out = io.Platform.environment['V27_ORACLE_OUT'];
  var movedTotal = 0, evolvedTotal = 0;

  /// Save de [code] relleno, sin las especies de [drop] (para forzar evoluciones por intercambio).
  Uint8List fill(String code, SynthTrainer t, {Set<int> drop = const {}}) {
    final (_, raw) = v27Saves(t)[code]!;
    final ed = SaveEditor.open(filled(raw));
    for (var b = 0; b < ed.boxCount; b++) {
      for (var s = 0; s < ed.boxSlotCount; s++) {
        final pk = ed.get(SlotRef.box(b, s));
        if (pk != null && drop.contains(pk.species)) ed.set(SlotRef.box(b, s), null);
      }
    }
    return ed.build();
  }

  void check(String tag, OwnedDexPlan plan, OwnedDexOutput res, GameVersion game) {
    final re = SaveEditor.open(res.target);
    var k = 0;
    for (final s in plan.fetched) {
      SlotRef? at = s.target;
      if (plan.compact) {
        at = null;
        for (var b = 0; b < re.boxCount && at == null; b++) {
          for (var i = 0; i < re.boxSlotCount; i++) {
            final p = re.get(SlotRef.box(b, i));
            if (p != null && p.species == s.species && p.pid == s.result!.pid) {
              at = SlotRef.box(b, i);
              break;
            }
          }
        }
      }
      final pk = re.get(at!)!;
      expect(pk.species, s.species, reason: '$tag ${s.species}');
      expect(Legality.check(pk, game).where((x) => x.severity == LegalitySeverity.warning), isEmpty, reason: '$tag ${s.species}');
      if (out != null) io.File('$out/ldx_${tag}_${k++}_${pk.species}.${pk.format.extension}').writeAsBytesSync(pk.toFile());
    }
    movedTotal += plan.moves.length;
    evolvedTotal += plan.evolutions.length;
  }

  for (final same in [true, false]) {
    final tag = same ? 'mismo' : 'otro';
    test('HeartGold con Banco, Platino, Esmeralda y Rojo Fuego ($tag entrenador): coloca por Pokédex, evoluciona por intercambio', () {
      final drop = {65, 68, 76, 94, 82}; // Alakazam, Machamp, Golem, Gengar, Magneton (este último no evoluciona por intercambio)
      final (tg, traw) = v27Saves(same ? trainerA : trainerB)['hgss']!;
      final early = {for (var i = 1; i <= 40; i++) i}; // las primeras 40 especies solo están en el Banco
      final ptBytes = fill('pt', trainerA, drop: {...drop, ...early});
      final pte = SaveEditor.open(ptBytes);
      final srcPt = OwnedSource.save(key: 'pt', label: 'Platino', game: GameVersion.platinum, bytes: ptBytes);
      final srcE = OwnedSource.save(key: 'e', label: 'Esmeralda', game: GameVersion.emerald, bytes: fill('e', trainerA, drop: {...drop, ...early}));
      // Banco con 40 Pokémon de Rojo Fuego.
      final frBytes = fill('frlg', trainerA, drop: drop);
      final fre = SaveEditor.open(frBytes);
      final bank = Bank();
      final bin = BankTransfer.planIn(src: fre, fromGame: GameVersion.fireRedLeafGreen, refs: boxRefs(fre, 40), bank: bank, move: false);
      bank.boxes.addAll(BankTransfer.applyIn(bin, bank, frBytes, newBoxId: testBoxId, newBoxName: (n) => 'Caja $n').boxes);
      final tgt = SaveEditor.open(traw);
      // Un Pokémon equivocado en un hueco de la Living Dex (un huevo en el sexto): sale del camino.
      final egg = pte.get(boxRefs(pte, 7).last)!.clone()
        ..dataGame = GameVersion.platinum
        ..isEgg = true; // los huevos no se tocan: se apartan
      tgt.set(const SlotRef.box(0, 5), egg);
      final rawTarget = tgt.build();
      final srcs = [srcPt, srcE, OwnedSource.bank(bank)];
      final plan = OwnedLivingDex.plan(
          target: SaveEditor.open(rawTarget), targetGame: tg, sources: srcs, language: 2, today: DateTime(2026, 11, 30), random: Random(7));
      expect(plan.total, greaterThan(400));
      expect(plan.fetched.length, greaterThan(300), reason: 'trae casi toda la Pokédex de Platino');
      expect(plan.evolutions.map((s) => s.species).toSet(), containsAll([65, 68, 76, 94]), reason: 'las evoluciones por intercambio que faltan');
      expect(plan.missing.where((m) => m.species == 82).length, 1);
      expect(plan.missing.every((m) => m.reason != OwnedDexMissing.noRoom), isTrue);
      // El plan no escribe nada: el destino sigue igual.
      expect(SaveEditor.open(rawTarget).get(const SlotRef.box(0, 0)), tgt.get(const SlotRef.box(0, 0)));
      final res = OwnedLivingDex.apply(plan, rawTarget, srcs, now: DateTime(2026, 12, 1));
      check(tag, plan, res, tg);
      // Cada especie quedó en su hueco: Nº − 1 desde la primera caja.
      final re = SaveEditor.open(res.target);
      // El Pokémon equivocado que estorbaba se apartó (no se perdió).
      final reloc = plan.relocations.where((r) => r.$1 == const SlotRef.box(0, 5));
      expect(reloc, hasLength(1));
      expect(re.get(reloc.single.$2)?.pid, SaveEditor.open(rawTarget).get(const SlotRef.box(0, 5))!.pid);
      for (final s in plan.steps) {
        expect(re.get(s.target)?.species, s.species);
      }
      // El save de Platino perdió los Pokémon movidos; el original (bytes) no cambió.
      expect(res.sources.containsKey('pt'), isTrue);
      expect(SaveEditor.open(ptBytes).get(boxRefs(pte, 1).first), isNotNull);
      expect(res.bankBoxes, isNotEmpty);
      // Lo que se mueve desaparece de su origen (nada se duplica).
      var inPlatinum = 0;
      final rp = SaveEditor.open(res.sources['pt']!);
      for (var b = 0; b < rp.boxCount; b++) {
        for (var i = 0; i < rp.boxSlotCount; i++) {
          if (rp.get(SlotRef.box(b, i)) != null) inPlatinum++;
        }
      }
      var before = 0;
      for (var b = 0; b < pte.boxCount; b++) {
        for (var i = 0; i < pte.boxSlotCount; i++) {
          if (pte.get(SlotRef.box(b, i)) != null) before++;
        }
      }
      expect(inPlatinum, before - plan.moves.where((s) => s.from?.source.key == 'pt').length);
    });
  }

  test('Rojo/Azul con Cristal (cajas sin huecos): se añaden en orden de Pokédex', () {
    final (tg, traw) = v27Saves(trainerA)['rb']!;
    final cBytes = fill('c', trainerA);
    final src = OwnedSource.save(key: 'c', label: 'Cristal', game: GameVersion.crystal, bytes: cBytes);
    final plan = OwnedLivingDex.plan(target: SaveEditor.open(traw), targetGame: tg, sources: [src], language: 2, today: DateTime(2026, 11, 30), random: Random(7));
    expect(plan.compact, isTrue);
    expect(plan.fetched, isNotEmpty);
    final res = OwnedLivingDex.apply(plan, traw, [src]);
    check('rbc', plan, res, tg);
    final re = SaveEditor.open(res.target);
    final species = <int>[];
    for (var b = 0; b < re.boxCount; b++) {
      for (var i = 0; i < re.boxSlotCount; i++) {
        final p = re.get(SlotRef.box(b, i));
        if (p != null) species.add(p.species);
      }
    }
    expect(species.length, plan.moves.length);
    expect([...species]..sort(), species, reason: 'en orden de Pokédex');
  });

  test('sin sitio: lo que no cabe se lista y nada se pierde', () {
    final (tg, traw) = v27Saves(trainerA)['pt']!;
    final bytes = fill('e', trainerA);
    final src = OwnedSource.save(key: 'e', label: 'Esmeralda', game: GameVersion.emerald, bytes: bytes);
    // La Living Dex de Platino ocupa 17 cajas; con solo 2 cajas desde la última no caben.
    final ed = SaveEditor.open(traw);
    final plan = OwnedLivingDex.plan(target: ed, targetGame: tg, sources: [src], startBox: ed.boxCount - 2, language: 2, today: DateTime(2026, 11, 30), random: Random(7));
    expect(plan.missing.where((m) => m.reason == OwnedDexMissing.noRoom), isNotEmpty);
    expect(plan.moves.length, lessThanOrEqualTo(2 * ed.boxSlotCount));
  });

  tearDownAll(() {
    expect(movedTotal, greaterThan(500));
    expect(evolvedTotal, greaterThanOrEqualTo(8));
  });
}
