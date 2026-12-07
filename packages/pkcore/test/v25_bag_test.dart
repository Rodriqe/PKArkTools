import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

import 'v25_fixtures.dart';

String _en(int id, GameVersion g) => GameStrings.itemFor(id, g, DataLanguage.en);

int? _idByName(InventoryPouch p, GameVersion g, String name) {
  for (final id in p.legalItems) {
    if (_en(id, g) == name) return id;
  }
  return null;
}

const _gen1Key = {
  'Town Map', 'Bicycle', 'Old Amber', 'Dome Fossil', 'Helix Fossil', 'Secret Key', 'Bike Voucher', 'Card Key', //
  'S.S. Ticket', 'Gold Teeth', 'Coin Case', "Oak's Parcel", 'Itemfinder', 'Silph Scope', 'Poké Flute', //
  'Lift Key', 'Exp. All', 'Old Rod', 'Good Rod', 'Super Rod',
};

/// Objetos que ni «rellenar» ni los kits pueden tocar (criterio independiente del código).
bool _isProtected(GameVersion g, List<InventoryPouch> pouches, int id) {
  final n = _en(id, g);
  if (RegExp(r'^HM\d+').hasMatch(n)) return true;
  if (g.generation == 1 && _gen1Key.contains(n)) return true;
  for (final p in pouches) {
    if (const {'KeyItems', 'ZCrystals', 'MegaStones'}.contains(p.type) && p.legalItems.contains(id)) return true;
  }
  return false;
}

void main() {
  group('Mochila: rellenar bolsillo y kits (2.5)', () {
    for (final fx in v25Fixtures) {
      final g = fx.game;
      test(fx.name, () {
        final original = fx.build(const [], const {});
        final e = SaveEditor.open(original);
        final pouches = e.readInventory();
        if (pouches == null) return;
        // Siembra: una Poción con 1 unidad en el bolsillo de objetos o medicinas.
        final seeded = [...pouches];
        for (var i = 0; i < seeded.length; i++) {
          final p = seeded[i];
          if (p.type == 'Items' || p.type == 'Medicine') {
            final id = _idByName(p, g, 'Potion');
            if (id != null && p.items.every((x) => x.item != id)) {
              seeded[i] = p.withItems([...p.items, InventoryItem(id, 1)]);
            }
          }
        }
        final keyBefore = <int, List<InventoryItem>>{
          for (var i = 0; i < seeded.length; i++)
            if (seeded[i].type == 'KeyItems') i: seeded[i].items,
        };

        void checkInvariants(List<InventoryPouch> out, String what) {
          expect(out.length, seeded.length);
          for (var i = 0; i < out.length; i++) {
            final p = out[i];
            expect(p.items.length, lessThanOrEqualTo(p.capacity), reason: '$what: huecos de ${p.type}');
            for (final it in p.items) {
              expect(it.count, inInclusiveRange(1, p.maxCount), reason: '$what: ${p.type} ${_en(it.item, g)}');
              if (p.legalItems.isNotEmpty) {
                expect(p.legalItems, contains(it.item), reason: '$what: solo objetos del juego en ${p.type}');
              }
            }
            expect(p.items.map((x) => x.item).toSet().length, p.items.length, reason: 'sin duplicados');
          }
          keyBefore.forEach((i, items) => expect(out[i].items, items, reason: '$what: no toca los objetos clave'));
        }

        // «Rellenar este bolsillo» en cada bolsillo.
        for (var i = 0; i < seeded.length; i++) {
          final r = BagTools.fillPouch(seeded, i, g);
          checkInvariants(r.pouches, 'fill ${seeded[i].type}');
          if (!BagTools.canFill(seeded[i])) {
            expect(r.changed, isFalse);
            expect(r.pouches[i].items, seeded[i].items);
          }
          for (final it in r.pouches[i].items) {
            final before = seeded[i].items.where((x) => x.item == it.item).toList();
            expect(before, isNotEmpty, reason: 'rellenar no añade objetos');
            if (BagTools.canFill(seeded[i]) && !_isProtected(g, seeded, it.item)) {
              expect(it.count, seeded[i].maxCount, reason: '${_en(it.item, g)} sube al máximo');
            } else {
              expect(it.count, before.first.count, reason: '${_en(it.item, g)} no cambia');
            }
          }
        }

        // Kits.
        for (final preset in BagPreset.values) {
          final avail = BagTools.presetAvailable(preset, seeded, g);
          final r = BagTools.applyPreset(preset, seeded, g);
          checkInvariants(r.pouches, preset.name);
          if (!avail) {
            expect(r.changed, isFalse);
            continue;
          }
          for (final p in r.pouches) {
            for (final it in p.items) {
              final was = seeded.firstWhere((x) => x.type == p.type).items.where((x) => x.item == it.item);
              if (was.isEmpty || was.first.count != it.count) {
                expect(_isProtected(g, seeded, it.item), isFalse, reason: '${preset.name} no toca ${_en(it.item, g)}');
              }
            }
          }
          if (preset == BagPreset.allTms && g.generation >= 2) {
            final tm = r.pouches.firstWhere((p) => p.type == 'TMHMs');
            final names = tm.items.map((x) => _en(x.item, g)).toList();
            expect(names.where((n) => RegExp(r'^TM\d+').hasMatch(n)), isNotEmpty);
            expect(names.where((n) => RegExp(r'^HM\d+').hasMatch(n)), isEmpty, reason: 'no añade MO');
          }
        }

        // Round-trip: escribir y releer conserva el resultado.
        final kit = BagTools.applyPreset(BagPreset.healingKit, seeded, g);
        final filled = BagTools.fillPouch(kit.pouches, kit.pouches.indexWhere((p) => p.type == 'Items' || p.type == 'Medicine'), g);
        final ed = SaveEditor.open(original);
        SetInventoryEdit(filled.pouches).applyTo(ed);
        final out = ed.build();
        expect(SaveDetector.read(out).checksum, isNot(ChecksumStatus.invalid));
        final re = SaveEditor.open(out).readInventory()!;
        for (var i = 0; i < re.length; i++) {
          expect({for (final x in re[i].items) x.item: x.count}, {for (final x in filled.pouches[i].items) x.item: x.count},
              reason: 'round-trip ${re[i].type}');
        }
      });
    }

    test('Gen 1: el kit y las Poké Balls caben en el bolsillo y los objetos clave no se tocan', () {
      const g = GameVersion.redBlue;
      final e = SaveEditor.open(v25Fixtures.first.build(const [], const {}));
      var p = e.readInventory()!;
      final items = p.first;
      int id(String n) => _idByName(items, g, n)!;
      p = [
        items.withItems([
          InventoryItem(id('Bicycle'), 1),
          InventoryItem(id('Poké Ball'), 3),
          InventoryItem(id('HM01'), 1),
          InventoryItem(id('TM01'), 2),
        ]),
        p[1],
      ];
      final filled = BagTools.fillPouch(p, 0, g);
      final m = {for (final x in filled.pouches[0].items) _en(x.item, g): x.count};
      expect(m['Bicycle'], 1);
      expect(m['HM01'], 1);
      expect(m['Poké Ball'], 99);
      expect(m['TM01'], 99);
      expect(BagTools.presetAvailable(BagPreset.allTms, p, g), isFalse, reason: 'las MT comparten el bolsillo de 20 huecos');
      final kit = BagTools.applyPreset(BagPreset.healingKit, p, g);
      expect(kit.pouches[0].items.length, lessThanOrEqualTo(20));
      final balls = BagTools.applyPreset(BagPreset.pokeBalls, kit.pouches, g);
      expect(balls.pouches[0].items.length, lessThanOrEqualTo(20));
      expect(kit.noRoom.length + balls.noRoom.length, greaterThan(0), reason: '20 huecos no dan para el kit y las Balls: avisa de lo que no cabe');
    });

    test('Gen 2: la Master Ball va de una en una y el bolsillo de objetos clave no cambia', () {
      const g = GameVersion.crystal;
      final e = SaveEditor.open(v25Fixtures.firstWhere((f) => f.game == g).build(const [], const {}));
      final p = e.readInventory()!;
      final r = BagTools.applyPreset(BagPreset.pokeBalls, p, g);
      final balls = r.pouches.firstWhere((x) => x.type == 'Balls');
      final m = {for (final x in balls.items) _en(x.item, g): x.count};
      expect(m['Master Ball'], 1);
      expect(m['Poké Ball'], 99);
      expect(r.pouches.firstWhere((x) => x.type == 'KeyItems').items, isEmpty);
      final tms = BagTools.applyPreset(BagPreset.allTms, p, g).pouches.firstWhere((x) => x.type == 'TMHMs');
      expect(tms.items.length, 50, reason: '50 MT, sin las 7 MO');
    });

    test('Gen 5: solo hay una unidad de cada MT', () {
      const g = GameVersion.blackWhite;
      final e = SaveEditor.open(v25Fixtures.firstWhere((f) => f.game == g).build(const [], const {}));
      final r = BagTools.applyPreset(BagPreset.allTms, e.readInventory()!, g);
      final tms = r.pouches.firstWhere((x) => x.type == 'TMHMs');
      expect(tms.items.every((x) => x.count == 1), isTrue);
      expect(tms.items.length, 95);
    });
  });
}
