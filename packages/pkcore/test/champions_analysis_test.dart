import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

ChampionsBuild b(
  String sp, {
  String ab = '',
  List<String> moves = const [],
  String item = '',
}) => ChampionsBuild(speciesId: sp, ability: ab, moves: [...moves], item: item);

void main() {
  test('18 tipos sin Astral', () {
    expect(ChampionsAnalysis.types.length, 18);
    expect(ChampionsAnalysis.types, isNot(contains('Stellar')));
  });

  test('defensa: x4, x2, x1/2, x1/4, x0', () {
    // Garchomp (Dragón/Tierra): Hielo x4, Eléctrico inmune, Veneno x1/2.
    final g = b('garchomp', ab: 'roughskin');
    expect(ChampionsAnalysis.defense(g, 'Ice').mult, 4);
    expect(ChampionsAnalysis.defense(g, 'Dragon').mult, 2);
    expect(ChampionsAnalysis.defense(g, 'Poison').mult, 0.5);
    expect(ChampionsAnalysis.defense(g, 'Electric').mult, 0);
    expect(ChampionsAnalysis.defense(g, 'Fire').mult, 0.5);
    // Cuádruple resistencia: Ferrothorn-like → usar Skarmory (Acero/Volador): Planta x1/4.
    final s = b('skarmory');
    expect(ChampionsAnalysis.defense(s, 'Grass').mult, 0.25);
    expect(ChampionsAnalysis.defense(s, 'Ground').mult, 0);
  });

  test('habilidades que cambian la defensa', () {
    final lev = ChampionsAnalysis.defense(
      b('gengar', ab: 'levitate'),
      'Ground',
    );
    expect(lev.mult, 0);
    final fire = ChampionsAnalysis.defense(
      b('rotomwash', ab: 'levitate'),
      'Ground',
    );
    expect(fire.mult, 0);
    expect(fire.changedBy, 'levitate');
    final wa = ChampionsAnalysis.defense(
      b('vaporeon', ab: 'waterabsorb'),
      'Water',
    );
    expect(wa.mult, 0);
    expect(wa.changedBy, 'waterabsorb');
  });

  test('cobertura ofensiva', () {
    final team = [
      b('garchomp', moves: ['earthquake', 'swordsdance']),
    ];
    final o = ChampionsAnalysis.offense(team);
    expect(o['Fire']!.single.move.id, 'earthquake');
    expect(o['Water'], isEmpty);
    expect(ChampionsAnalysis.uncovered(team), contains('Water'));
  });

  test('velocidad: orden y modificadores', () {
    final all = ChampionsSpeed.entries();
    expect(all, isNotEmpty);
    for (final e in all) {
      expect(e.min, lessThan(e.neutral));
      expect(e.neutral, lessThan(e.max));
    }
    final sorted = ChampionsSpeed.sorted(all);
    for (var i = 1; i < sorted.length; i++) {
      expect(sorted[i - 1].max, greaterThanOrEqualTo(sorted[i].max));
    }
    expect(
      ChampionsSpeed.sorted(all, trickRoom: true).first.max,
      sorted.last.max,
    );
    // Garchomp base 102: 102 + 32 + 20 = 154 neutra; x1,1 = 169.
    final g = ChampionsSpeed.entry(ChampionsDex.species('garchomp')!);
    expect(g.neutral, 154);
    expect(g.max, 169);
    expect(g.min, (102 + 20) * 90 ~/ 100);
    expect(ChampionsSpeed.modify(154, scarf: true), 231);
    expect(ChampionsSpeed.modify(154, tailwind: true), 308);
    expect(ChampionsSpeed.modify(154, paralysis: true), 77);
    expect(ChampionsSpeed.modify(154), 154);
  });

  test('descripciones de habilidad en español con respaldo en inglés', () {
    expect(
      ChampionsDex.abilityDesc('levitate', DataLanguage.es),
      isNot(ChampionsDex.ability('levitate')!.shortDesc),
    );
    expect(
      ChampionsDex.abilityDesc('levitate', DataLanguage.en),
      ChampionsDex.ability('levitate')!.shortDesc,
    );
    // Sin traducción oficial → inglés.
    expect(
      ChampionsDex.abilityDesc('megasol', DataLanguage.es),
      ChampionsDex.ability('megasol')!.shortDesc,
    );
  });
}
