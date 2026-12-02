import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

/// Los solucionadores de la calculadora de estadísticas contra casos
/// calculados directamente con la calculadora de daño (validada con
/// Showdown): fuerza bruta sobre todos los repartos.
void main() {
  ChampionsBuild me({int nature = 0}) => ChampionsBuild(speciesId: 'garchomp', ability: 'roughskin', nature: nature);
  final mods = ChampionsMods();
  const hh = ChampionsField(spread: false, helpingHand: true);

  bool valid(List<int> sp) =>
      sp.every((v) => v >= 0 && v <= ChampionsStats.maxPerStat) &&
      sp.fold(0, (a, b) => a + b) <= ChampionsStats.maxTotal;

  test('Velocidad: mínimo de puntos para superar a un rival', () {
    final rival = RivalSpec(speciesId: 'garchomp');
    // Rival: 102 + 32 + 20 = 154 (neutro, 32).
    final t = OutspeedTarget(rival: rival, ref: SpeedRef.neutral32);
    expect(t.rivalSpeed(), 154);
    // Con naturaleza neutra, ni 32 puntos bastan (154 no supera a 154).
    final neutral = t.check(me(), mods);
    expect(neutral.possible, isFalse);
    expect((neutral.info['fixes']! as List).any((f) => (f as Map)['nature'] == true), isTrue);
    // Con + Vel: (122 + p) × 1,1 > 154 → p = 19 (141 → 155).
    final plus = t.check(me(nature: ChampionsSpeed.plusNature), mods);
    expect(plus.options.single[5], 19);
    for (var p = 0; p < 19; p++) {
      expect(ChampionsStats.stat(5, base: 102, sp: p, nature: ChampionsSpeed.plusNature), lessThanOrEqualTo(154));
    }
    // Tailwind propio: 2 × (122 + p) > 154 → p = 0.
    expect(OutspeedTarget(rival: rival, selfTailwind: true).check(me(), mods).options.single[5], 0);
    // Pañuelo del rival (231) con Viento Afín propio (×2): 244 > 231 con 0 puntos.
    final scarfRival = OutspeedTarget(rival: rival, rivalScarf: true, selfTailwind: true);
    expect(scarfRival.rivalSpeed(), 231);
    expect(scarfRival.check(me(), mods).options.single[5], 0); // 2 × 122 = 244 > 231
  });

  test('Velocidad: exacta, mínima y Espacio Raro', () {
    final exact = OutspeedTarget(ref: SpeedRef.exact, exact: 130);
    expect(exact.check(me(), mods).options.single[5], 9); // 122 + 9 = 131
    final min = OutspeedTarget(
      rival: RivalSpec(speciesId: 'garchomp'),
      ref: SpeedRef.min,
    );
    expect(min.check(me(), mods).options.single[5], 0); // 122 > 109
    final tr = OutspeedTarget(
      rival: RivalSpec(speciesId: 'garchomp'),
      ref: SpeedRef.neutral0,
      trickRoom: true,
    );
    // Más lento que 122: con − Vel (0 puntos) 109 sí; con naturaleza neutra no.
    expect(tr.check(me(nature: ChampionsSpeed.minusNature), mods).possible, isTrue);
    expect(tr.check(me(), mods).possible, isFalse);
  });

  test('Velocidad: etapas, Pañuelo y modificadores de objeto', () {
    final scarf = ChampionsMods(scarf: true);
    final t = OutspeedTarget(ref: SpeedRef.exact, exact: 170);
    // 1,5 × (122 + p) > 170 → p = 0 (183).
    expect(t.check(me(), scarf).options.single[5], 0);
    final plus1 = ChampionsMods(stages: [0, 0, 0, 0, 0, 1]);
    expect(plus1.effective(me().stats)[5], 183);
    expect(ChampionsMods(vest: true).withItems(me().stats)[4], (me().stats[4] * 6144 + 2047) ~/ 4096);
  });

  group('Sobrevivir', () {
    for (final fifteen in [false, true]) {
      for (final (atk, mv, kind) in [
        ('gholdengo', 'makeitrain', SpreadKind.max),
        ('kommoo', 'closecombat', SpreadKind.max),
        ('gholdengo', 'makeitrain', SpreadKind.neutral),
      ]) {
        test('$atk $mv $kind ${fifteen ? '15/16' : '16/16'} = fuerza bruta', () {
          final t = SurviveTarget(
            attacker: RivalSpec(speciesId: atk, kind: kind),
            moveId: mv,
            field: hh,
            fifteenOf16: fifteen,
          );
          final res = ChampionsSolver.solve(me(), mods, [t]);
          expect(res.ok, isTrue);
          expect(valid(res.sp!), isTrue);
          final m = ChampionsDex.move(mv)!;
          final defIdx = m.isPhysical ? 2 : 4;
          // Fuerza bruta con la calculadora de daño, sin pasar por el solucionador.
          var best = 999;
          for (var hp = 0; hp <= 32; hp++) {
            for (var d = 0; d <= 32; d++) {
              final b = me()..setSpUnchecked(0, hp);
              b.setSpUnchecked(defIdx, d);
              final r = ChampionsDamage.calculate(
                attacker: ChampionsSide(t.attacker.resolve([m.isPhysical ? 1 : 3])),
                defender: ChampionsSide(b),
                move: m,
                field: hh,
              );
              final ok = fifteen ? r.koChance(1) <= 1 / 16 + 1e-9 : r.max < r.defenderHp;
              if (ok && hp + d < best) best = hp + d;
            }
          }
          expect(res.total, best);
          // Y el reparto elegido de verdad aguanta.
          final b = me()
            ..setSpUnchecked(0, res.sp![0])
            ..setSpUnchecked(defIdx, res.sp![defIdx]);
          final r = ChampionsDamage.calculate(
            attacker: ChampionsSide(t.attacker.resolve([m.isPhysical ? 1 : 3])),
            defender: ChampionsSide(b),
            move: m,
            field: hh,
          );
          expect(fifteen ? r.koChance(1) <= 1 / 16 + 1e-9 : r.max < r.defenderHp, isTrue);
        });
      }
    }

    test('Intimidación, Chaleco Asalto y Mineral Evolutivo bajan los puntos', () {
      SurviveTarget make({bool intimidate = false}) => SurviveTarget(
        attacker: RivalSpec(speciesId: 'gholdengo'),
        moveId: 'makeitrain',
        field: hh,
        intimidate: intimidate,
      );
      final base = ChampionsSolver.solve(me(), mods, [make()]).total;
      final vest = ChampionsSolver.solve(me(), ChampionsMods(vest: true), [make()]).total;
      expect(vest, lessThan(base));
      // Intimidación solo afecta a los físicos.
      final cc = SurviveTarget(
        attacker: RivalSpec(speciesId: 'kommoo'),
        moveId: 'closecombat',
        field: hh,
      );
      final cci = SurviveTarget(
        attacker: RivalSpec(speciesId: 'kommoo'),
        moveId: 'closecombat',
        field: hh,
        intimidate: true,
      );
      expect(ChampionsSolver.solve(me(), mods, [cci]).total, lessThan(ChampionsSolver.solve(me(), mods, [cc]).total));
      // El Chaleco no ayuda contra un físico.
      expect(
        ChampionsSolver.solve(me(), ChampionsMods(vest: true), [cc]).total,
        ChampionsSolver.solve(me(), mods, [cc]).total,
      );
    });
  });

  group('Debilitar', () {
    for (final uses in [1, 2]) {
      test('Dragonite Garra Dragón (${uses}HKO) = fuerza bruta', () {
        final t = KoTarget(
          rival: RivalSpec(speciesId: 'dragonite', kind: SpreadKind.neutral),
          moveId: 'dragonclaw',
          uses: uses,
        );
        final res = ChampionsSolver.solve(me(), mods, [t]);
        final m = ChampionsDex.move('dragonclaw')!;
        final def = t.rival.resolve([0, 2]);
        int? best;
        for (var a = 0; a <= 32 && best == null; a++) {
          final b = me()..setSpUnchecked(1, a);
          final r = ChampionsDamage.calculate(attacker: ChampionsSide(b), defender: ChampionsSide(def), move: m);
          if (r.max > 0 && r.koChance(uses) >= 1 - 1e-9) best = a;
        }
        if (best == null) {
          expect(res.ok, isFalse);
          expect(res.impossible, [0]);
        } else {
          expect(res.sp![1], best);
          expect(valid(res.sp!), isTrue);
        }
      });
    }
    test('Un OHKO imposible se avisa con el daño máximo', () {
      final t = KoTarget(
        rival: RivalSpec(speciesId: 'tyranitar'),
        moveId: 'earthquake',
      );
      final c = t.check(me(), mods);
      expect(c.possible, isFalse);
      expect(c.info['max'], lessThan(100));
    });
  });

  group('Varios objetivos', () {
    test('Se combinan en un solo reparto de ≤ 66', () {
      final targets = <SolverTarget>[
        OutspeedTarget(
          rival: RivalSpec(speciesId: 'garchomp'),
          ref: SpeedRef.min,
        ),
        KoTarget(
          rival: RivalSpec(speciesId: 'dragonite', kind: SpreadKind.neutral),
          moveId: 'dragonclaw',
          uses: 2,
        ),
        SurviveTarget(
          attacker: RivalSpec(speciesId: 'kommoo'),
          moveId: 'closecombat',
          field: hh,
        ),
      ];
      final res = ChampionsSolver.solve(me(), mods, targets);
      expect(res.ok, isTrue);
      expect(valid(res.sp!), isTrue);
      // Cada uno por separado cabe en lo mismo o menos.
      for (final c in res.checks) {
        expect(c.options.any((o) => List.generate(6, (i) => o[i] <= res.sp![i]).every((x) => x)), isTrue);
      }
    });

    test('Si no caben, dice cuál (o cuáles) impide el conjunto', () {
      final targets = <SolverTarget>[
        SurviveTarget(
          attacker: RivalSpec(speciesId: 'gholdengo'),
          moveId: 'makeitrain',
          field: hh,
        ),
        KoTarget(
          rival: RivalSpec(speciesId: 'gholdengo', kind: SpreadKind.neutral),
          moveId: 'earthquake',
          uses: 2,
        ),
        OutspeedTarget(ref: SpeedRef.exact, exact: 160),
      ];
      final nat = RivalSpec.natureUp(5, {1, 2, 4});
      final res = ChampionsSolver.solve(me(nature: nat), mods, targets);
      expect(res.ok, isFalse);
      expect(res.impossible, isEmpty);
      expect(res.conflicts, isNotEmpty);
      // Sin uno de ellos, sí cabe.
      for (final i in res.conflicts) {
        final rest = [
          for (var k = 0; k < targets.length; k++)
            if (k != i) targets[k],
        ];
        final r = ChampionsSolver.solve(me(nature: nat), mods, rest);
        expect(r.ok, isTrue);
        expect(valid(r.sp!), isTrue);
      }
    });

    test('Un objetivo imposible se señala y no rompe los demás', () {
      final res = ChampionsSolver.solve(me(), mods, [
        KoTarget(
          rival: RivalSpec(speciesId: 'tyranitar'),
          moveId: 'earthquake',
        ),
        OutspeedTarget(
          rival: RivalSpec(speciesId: 'garchomp'),
          ref: SpeedRef.min,
        ),
      ]);
      expect(res.ok, isFalse);
      expect(res.impossible, [0]);
    });
  });

  test('Los objetivos se guardan y se leen con el miembro', () {
    final targets = <SolverTarget>[
      OutspeedTarget(
        rival: RivalSpec(speciesId: 'garchomp'),
        ref: SpeedRef.exact,
        exact: 120,
        trickRoom: true,
      ),
      SurviveTarget(
        attacker: RivalSpec(speciesId: 'gholdengo'),
        moveId: 'makeitrain',
        field: hh,
        fifteenOf16: true,
      ),
      KoTarget(
        rival: RivalSpec(speciesId: 'dragonite'),
        moveId: 'dragonclaw',
        uses: 2,
      ),
    ];
    final b = me()..targets = [for (final t in targets) t.toJson()];
    final back = ChampionsBuild.fromJson(b.copy().toJson());
    final again = [for (final j in back.targets) SolverTarget.fromJson(j)!];
    expect([for (final t in again) t.toJson()], [for (final t in targets) t.toJson()]);
    expect(me().toJson().containsKey('targets'), isFalse);
  });

  test('Percentil de Velocidad, evolución y presets', () {
    final g = ChampionsDex.species('garchomp')!;
    expect(ChampionsSolver.speedPercentile(g), inInclusiveRange(0.5, 1));
    expect(ChampionsDex.allowedSpecies().any(ChampionsSolver.canEvolve), isTrue);
    expect(ChampionsSolver.canEvolve(g), isFalse);
    for (final p in ['fast', 'fastSpecial', 'tank', 'balanced']) {
      expect(valid(ChampionsSolver.preset(p)), isTrue);
    }
  });
}
