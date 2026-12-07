import 'package:pkcore/pkcore.dart';
import 'package:pkcore/src/transfer/transfer_fields.dart';
import 'package:pkcore/testing.dart';
import 'package:test/test.dart';

import 'v25_fixtures.dart';

String _sp(int s) => Species.name(s, SpeciesLanguage.en);

/// Todas las evoluciones por intercambio de la tabla de PKHeX, escritas a mano
/// (id modernos de objeto: Revestimiento Metálico 233, Roca del Rey 221…).
const _all = <(int, int, int)>[
  // (de, a, objeto moderno)
  (64, 65, 0), (67, 68, 0), (75, 76, 0), (93, 94, 0), (61, 186, 221), (79, 199, 221), (95, 208, 233), (112, 464, 321),
  (117, 230, 235), (123, 212, 233), (125, 466, 322), (126, 467, 323), (137, 233, 252), (233, 474, 324), (349, 350, 537),
  (356, 477, 325), (366, 367, 226), (366, 368, 227), (525, 526, 0), (533, 534, 0), (682, 683, 647), (684, 685, 646),
  (708, 709, 0), (710, 711, 0),
];

void main() {
  group('Evolución por intercambio (2.5)', () {
    for (final fx in v25Fixtures) {
      final g = fx.game;
      test(fx.name, () {
        final table = GameDataTable.forGame(g);
        var offered = 0;
        for (final (from, to, modern) in _all) {
          final itemId = TradeEvolution.gameItemId(modern, g);
          final expected = switch (g) {
            GameVersion.letsGo || GameVersion.legendsArceus || GameVersion.legendsZA => false,
            _ => table.hasSpecies(from) &&
                table.hasSpecies(to) &&
                itemId != null &&
                !(g.generation == 1 && modern != 0) &&
                (g.generation < 3 || SpeciesForms.isPresent(to, 0, g)),
          };
          if (!table.hasSpecies(from)) continue;
          final mon = SynthMon(from, level: 31, item: modern == 0 ? 0 : (itemId ?? 0));
          final e = SaveEditor.open(fx.build([mon], const {}));
          final pk = e.get(const SlotRef.party(0))!;
          final opts = TradeEvolution.options(pk, g);
          expect(opts.any((o) => o.toSpecies == to), expected, reason: '${_sp(from)} → ${_sp(to)} en ${fx.name}');
          if (!expected) continue;
          offered++;
          // Sin el objeto no se ofrece.
          if (modern != 0) {
            final bare = SaveEditor.open(fx.build([SynthMon(from, level: 31)], const {})).get(const SlotRef.party(0))!;
            expect(TradeEvolution.options(bare, g).any((o) => o.toSpecies == to), isFalse);
            expect(TradeEvolution.needingItem(bare, g).any((o) => o.toSpecies == to), isTrue);
          }
          final before = pk.clone();
          final trainer = e.readTrainer();
          EvolveSlotsEdit([const SlotRef.party(0)], targets: {const SlotRef.party(0): to}).applyTo(e);
          final out = e.build();
          expect(SaveDetector.read(out).checksum, isNot(ChecksumStatus.invalid));
          final re = SaveEditor.open(out);
          final after = re.get(const SlotRef.party(0))!;
          expect(after.species, to, reason: '${_sp(from)} evoluciona');
          expect(after.level, before.level, reason: 'el nivel no cambia');
          expect(after.heldItem, 0, reason: 'el objeto se consume / sin objeto');
          expect(after.moves, before.moves, reason: 'los ataques no cambian');
          expect(after.otName, before.otName);
          expect(after.tid, before.tid);
          if (!after.format.isGameBoy) {
            expect(after.pid, before.pid);
            expect(after.ivs, before.ivs);
            expect(after.evs, before.evs);
            expect(after.isShiny, before.isShiny);
          }
          if (after.format.generation >= 6) {
            expect(after.htName, isNotEmpty, reason: 'último entrenador (HT) tras el intercambio');
            expect(after.currentHandler, after.otName == trainer.name ? 0 : 1);
          }
          final dex = re.pokedex;
          if (dex != null && dex.contains(to)) {
            expect(dex.isSeen(to) && dex.isCaught(to), isTrue, reason: 'la Pokédex registra la especie nueva');
          }
          // El original sigue siendo el original.
          expect(SaveEditor.open(fx.build([mon], const {})).get(const SlotRef.party(0))!.species, from);
        }
        if (g == GameVersion.letsGo || g == GameVersion.legendsArceus || g == GameVersion.legendsZA) {
          expect(offered, 0);
        } else {
          expect(offered, greaterThan(0), reason: 'cada juego principal ofrece alguna');
        }
      });
    }

    test('Karrablast y Shelmet no se ofrecen nunca (evolucionan por pareja)', () {
      for (final fx in v25Fixtures) {
        for (final s in [588, 616]) {
          if (!GameDataTable.forGame(fx.game).hasSpecies(s)) continue;
          final pk = SaveEditor.open(fx.build([SynthMon(s, level: 30)], const {})).get(const SlotRef.party(0))!;
          expect(TradeEvolution.options(pk, fx.game), isEmpty, reason: fx.name);
        }
      }
    });

    test('Platino: sin objeto, un huevo o un Pokémon sin intercambio no ofrece nada', () {
      final fx = v25Fixtures.firstWhere((f) => f.game == GameVersion.platinum);
      final e = SaveEditor.open(fx.build(const [SynthMon(64, level: 20), SynthMon(25, level: 5), SynthMon(64, level: 5, egg: true)], const {}));
      final pk = e.get(const SlotRef.party(0))!;
      expect(TradeEvolution.options(pk, GameVersion.platinum).map((o) => o.toSpecies), [65]);
      expect(TradeEvolution.options(e.get(const SlotRef.party(1))!, GameVersion.platinum), isEmpty);
      expect(TradeEvolution.options(e.get(const SlotRef.party(2))!, GameVersion.platinum), isEmpty, reason: 'un huevo no evoluciona');
      // Evolucionar a la fuerza un Pokémon que no puede es un error.
      expect(() => EvolveSlotsEdit([const SlotRef.party(1)]).applyTo(e), throwsA(isA<SaveEditException>()));
    });

    test('Onix con Revestimiento Metálico en Oro/Plata: se consume el objeto y se registra en la Pokédex', () {
      const g = GameVersion.goldSilver;
      final id = TradeEvolution.gameItemId(233, g)!;
      final e = SaveEditor.open(v25Fixtures.firstWhere((f) => f.game == g).build([SynthMon(95, level: 34, item: id)], const {}));
      final before = e.get(const SlotRef.party(0))!;
      expect(before.heldItem, id);
      EvolveSlotsEdit([const SlotRef.party(0)]).applyTo(e);
      final re = SaveEditor.open(e.build());
      final after = re.party.single;
      expect(after.species, 208);
      expect(after.heldItem, 0);
      expect(after.level, 34);
      expect(re.pokedex!.isCaught(208), isTrue);
    });

    test('varios a la vez: evoluciona los que pueden y salta el resto', () {
      const g = GameVersion.platinum;
      final fx = v25Fixtures.firstWhere((f) => f.game == g);
      final e = SaveEditor.open(fx.build([const SynthMon(64, level: 20), const SynthMon(25, level: 5)], {
        0: [const SynthMon(75, level: 30), null, const SynthMon(93, level: 30)],
      }));
      EvolveSlotsEdit([const SlotRef.party(0), const SlotRef.party(1), const SlotRef.box(0, 0), const SlotRef.box(0, 2)]).applyTo(e);
      final re = SaveEditor.open(e.build());
      expect(re.party.map((p) => p.species), [65, 25]);
      expect(re.get(const SlotRef.box(0, 0))!.species, 76);
      expect(re.get(const SlotRef.box(0, 2))!.species, 94);
    });
  });

  group('Selección múltiple: acciones en lote (2.5)', () {
    final fx = v25Fixtures.firstWhere((f) => f.game == GameVersion.platinum);
    SaveEditor build() => SaveEditor.open(fx.build([const SynthMon(1, level: 5), const SynthMon(4, level: 6), const SynthMon(7, level: 7)], {
          0: [const SynthMon(25, level: 10), const SynthMon(133, level: 11), null, const SynthMon(150, level: 70)],
          1: [const SynthMon(10, level: 3)],
        }));

    test('liberar: una sola edición, el equipo no se vacía', () {
      final e = build();
      ReleaseSlotsEdit([const SlotRef.box(0, 0), const SlotRef.box(0, 3), const SlotRef.party(0), const SlotRef.party(2)]).applyTo(e);
      final re = SaveEditor.open(e.build());
      expect(re.party.map((p) => p.species), [4]);
      expect(re.get(const SlotRef.box(0, 0)), isNull);
      expect(re.get(const SlotRef.box(0, 1))!.species, 133);
      expect(() => ReleaseSlotsEdit([for (var i = 0; i < 3; i++) SlotRef.party(i)]).applyTo(build()), throwsA(isA<SaveEditException>()));
    });

    test('mover a caja', () {
      final e = build();
      MoveSlotsToBoxEdit([const SlotRef.box(0, 0), const SlotRef.party(1), const SlotRef.box(1, 0)], 2).applyTo(e);
      final re = SaveEditor.open(e.build());
      expect([for (var s = 0; s < 3; s++) re.get(SlotRef.box(2, s))?.species], [25, 4, 10]);
      expect(re.get(const SlotRef.box(0, 0)), isNull);
      expect(re.party.map((p) => p.species), [1, 7]);
    });

    test('duplicar', () {
      final e = build();
      DuplicateSlotsEdit([const SlotRef.box(0, 3), const SlotRef.party(0)]).applyTo(e);
      final re = SaveEditor.open(e.build());
      expect(re.get(const SlotRef.box(0, 2))!.species, 150);
      expect(re.get(const SlotRef.box(0, 4))!.species, 1);
      expect(re.get(const SlotRef.box(0, 3))!.species, 150);
    });

    test('ordenar entre sus huecos', () {
      final e = build();
      SortSlotsEdit([const SlotRef.box(0, 0), const SlotRef.box(0, 1), const SlotRef.box(0, 3)], BoxSorter.comparator(BoxSortMode.level)).applyTo(e);
      final re = SaveEditor.open(e.build());
      expect([for (final s in [0, 1, 3]) re.get(SlotRef.box(0, s))!.species], [150, 133, 25]);
    });
  });
}
