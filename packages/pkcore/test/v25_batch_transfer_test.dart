import 'dart:math';
import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';
import 'package:test/test.dart';

import 'living_dex_test.dart' show syntheticSaves;

const _a = SynthTrainer(name: 'Prueba', tid: 4242, sid: 31337, gender: 1);
const _b = SynthTrainer(name: 'Tester', tid: 60123, sid: 999, gender: 0);

Map<String, (GameVersion, Uint8List)> _saves(SynthTrainer t) => {for (final (c, g, r) in syntheticSaves(t)) c: (g, r)};

/// Save de [code] con la Living Dex (Pokémon legales) y los primeros [n] de las cajas.
(Uint8List, List<SlotRef>) _withDex(String code, int n) {
  final (_, raw) = _saves(_a)[code]!;
  final e = SaveEditor.open(raw);
  LivingDex.apply(e, LivingDex.plan(e), language: 2, random: Random(3), today: DateTime(2026, 11, 29));
  final bytes = e.build();
  final re = SaveEditor.open(bytes);
  final refs = <SlotRef>[];
  for (var b = 0; b < re.boxCount && refs.length < n; b++) {
    for (var s = 0; s < re.boxSlotCount && refs.length < n; s++) {
      if (re.get(SlotRef.box(b, s)) != null) refs.add(SlotRef.box(b, s));
    }
  }
  return (bytes, refs);
}

void main() {
  group('Transferencia en lote (2.5)', () {
    test('Esmeralda → Platino: varios legales, mover y comprobar los dos saves', () {
      final (srcBytes, refs) = _withDex('e', 12);
      final (dg, draw) = _saves(_b)['pt']!;
      final src = SaveEditor.open(srcBytes), dst = SaveEditor.open(draw);
      final plan = BatchTransfer.plan(src: src, fromGame: GameVersion.emerald, refs: refs, dst: dst, toGame: dg, language: 2);
      expect(plan.ready.length, 12, reason: 'todos legales: ${plan.skips}');
      expect(plan.items.every((i) => i.legal), isTrue);
      expect(plan.viaHome, isFalse);
      final out = BatchTransfer.apply(plan, srcBytes, draw);
      expect(out.count, 12);
      final d = SaveEditor.open(out.destination);
      for (final i in plan.ready) {
        final pk = d.get(i.target!)!;
        expect(pk.species, i.source.species);
        expect(Legality.check(pk, dg).where((x) => x.severity == LegalitySeverity.warning), isEmpty);
      }
      final s = SaveEditor.open(out.source!);
      for (final i in plan.ready) {
        expect(s.get(i.from), isNull);
      }
    });

    test('copiar deja el origen intacto y no toca su mochila', () {
      final (srcBytes, refs) = _withDex('usum', 8);
      final (dg, draw) = _saves(_b)['swsh']!;
      final plan = BatchTransfer.plan(
          src: SaveEditor.open(srcBytes), fromGame: GameVersion.ultraSunUltraMoon, refs: refs, dst: SaveEditor.open(draw), toGame: dg, move: false);
      expect(plan.ready, isNotEmpty);
      final out = BatchTransfer.apply(plan, srcBytes, draw);
      expect(out.source, isNull, reason: 'al copiar no se escribe el origen');
      expect(out.returnedItems, isEmpty);
    });

    test('un resultado ilegal se rechaza y no se escribe (y con requireLegal: false pasa)', () {
      // Pikachu de nivel 100 con ataques imposibles: ilegal en el destino.
      final srcBytes = SyntheticSaves.gen3(party: const [SynthMon(25, level: 5)], boxes: {
        0: const [SynthMon(25, level: 100), SynthMon(1, level: 5)],
      });
      final src = SaveEditor.open(srcBytes);
      final pk = src.get(const SlotRef.box(0, 0))!;
      pk.setEvs([255, 255, 255, 255, 255, 255]); // 1530 EV: imposible
      src.set(const SlotRef.box(0, 0), pk);
      final bytes = src.build();
      final (dg, draw) = _saves(_b)['pt']!;
      final refs = const [SlotRef.box(0, 0), SlotRef.box(0, 1)];
      final strict = BatchTransfer.plan(
          src: SaveEditor.open(bytes), fromGame: GameVersion.emerald, refs: refs, dst: SaveEditor.open(draw), toGame: dg);
      final illegal = strict.items.where((i) => !i.legal).toList();
      expect(illegal, isNotEmpty, reason: 'el validador marca el Pokémon con 1530 EV');
      for (final i in illegal) {
        expect(strict.skips[i.from], TransferSkip.illegal);
        expect(strict.ready.contains(i), isFalse);
      }
      final lax = BatchTransfer.plan(
          src: SaveEditor.open(bytes), fromGame: GameVersion.emerald, refs: refs, dst: SaveEditor.open(draw), toGame: dg, requireLegal: false);
      expect(lax.ready.length, refs.length);
      // Si todo es ilegal no hay nada que aplicar.
      final onlyBad = BatchTransfer.plan(
          src: SaveEditor.open(bytes), fromGame: GameVersion.emerald, refs: [for (final i in illegal) i.from], dst: SaveEditor.open(draw), toGame: dg);
      expect(() => BatchTransfer.apply(onlyBad, bytes, draw), throwsA(isA<SaveEditException>()));
    });

    test('el objeto que HOME quita vuelve a la mochila de origen al mover; si no cabe, no se mueve', () {
      // Sol/Luna → Espada/Escudo: sin objeto en HOME.
      final (_, raw) = _saves(_a)['usum']!;
      final e = SaveEditor.open(raw);
      LivingDex.apply(e, LivingDex.plan(e), language: 2, random: Random(3), today: DateTime(2026, 11, 29));
      final ref = const SlotRef.box(0, 0);
      final pk = e.get(ref)!..heldItem = 0;
      // Baya Zreza (Sitrus, 158 en la lista moderna): se la ponemos.
      pk.heldItem = 158;
      pk.refreshChecksum();
      e.set(ref, pk);
      final bytes = e.build();
      final (dg, draw) = _saves(_b)['swsh']!;
      final src = SaveEditor.open(bytes);
      final plan = BatchTransfer.plan(
          src: src, fromGame: GameVersion.ultraSunUltraMoon, refs: [ref], dst: SaveEditor.open(draw), toGame: dg);
      expect(plan.items.single.droppedItem, 158);
      expect(plan.returnedItems, {158: 1});
      final out = BatchTransfer.apply(plan, bytes, draw);
      expect(out.returnedItems, {158: 1});
      final bag = SaveEditor.open(out.source!).readInventory()!;
      final berries = bag.firstWhere((p) => p.legalItems.contains(158) && p.type != 'PCItems' && p.type != 'KeyItems');
      expect(berries.items.where((x) => x.item == 158).single.count, 1);
      // Mochila llena de ese objeto → no se mueve.
      final full = SaveEditor.open(bytes);
      final pouches = full.readInventory()!;
      final target = pouches.indexWhere((p) => p.legalItems.contains(158) && p.type != 'PCItems' && p.type != 'KeyItems');
      final p0 = pouches[target];
      // Ya hay 999 de ese objeto: no cabe ni uno más.
      pouches[target] = p0.withItems([...p0.items.where((x) => x.item != 158), InventoryItem(158, p0.maxCount)]);
      full.writeInventory(pouches);
      final fullBytes = full.build();
      final plan2 = BatchTransfer.plan(
          src: SaveEditor.open(fullBytes), fromGame: GameVersion.ultraSunUltraMoon, refs: [ref], dst: SaveEditor.open(draw), toGame: dg);
      expect(plan2.skips[ref], TransferSkip.bagFull);
      expect(plan2.ready, isEmpty);
      // Copiando no hace falta sitio: el original conserva su objeto.
      final plan3 = BatchTransfer.plan(
          src: SaveEditor.open(fullBytes), fromGame: GameVersion.ultraSunUltraMoon, refs: [ref], dst: SaveEditor.open(draw), toGame: dg, move: false);
      expect(plan3.ready, hasLength(1));
      expect(plan3.returnedItems, isEmpty);
    });

    test('Gen 1/2: el intercambio evoluciona a Kadabra (PKHeX lo exige) y el orden elegido se respeta', () {
      final (srcBytes, _) = _withDex('c', 1);
      final e = SaveEditor.open(srcBytes);
      // Kadabra (64) y Pidgey (16) en el orden de elección 2º, 1º.
      final kad = [for (var b = 0; b < e.boxCount; b++) for (var s = 0; s < e.boxSlotCount; s++) if (e.get(SlotRef.box(b, s))?.species == 64) SlotRef.box(b, s)].first;
      final pid = [for (var b = 0; b < e.boxCount; b++) for (var s = 0; s < e.boxSlotCount; s++) if (e.get(SlotRef.box(b, s))?.species == 16) SlotRef.box(b, s)].first;
      final (dg, draw) = _saves(_b)['rb']!;
      final plan = BatchTransfer.plan(src: e, fromGame: GameVersion.crystal, refs: [kad, pid], dst: SaveEditor.open(draw), toGame: dg);
      expect(plan.items[0].result.pk!.species, 65, reason: 'Kadabra llega como Alakazam');
      expect(plan.items[1].result.pk!.species, 16);
      expect(plan.items[0].target, const SlotRef.box(0, 0), reason: 'los destinos siguen el orden de la selección');
      expect(plan.items[1].target, const SlotRef.box(0, 1));
    });
  });
}
