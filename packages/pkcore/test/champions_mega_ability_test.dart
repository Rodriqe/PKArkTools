import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

/// La habilidad cambia al megaevolucionar: cada Mega de Champions tiene la
/// suya (datos de Showdown), con nombre y descripción en español e inglés, y
/// la calculadora de daño usa la de la Mega, no la de la especie base.
void main() {
  final megas = [
    for (final s in ChampionsDex.allSpecies)
      if (s.isMega) s,
  ];

  test('todas las Megas (las del formato incluidas) tienen habilidad con nombre y descripción es/en', () {
    expect(ChampionsFormat.data.megaIds, isNotEmpty);
    for (final id in ChampionsFormat.data.megaIds) {
      expect(ChampionsDex.species(id)?.isMega, isTrue, reason: id);
    }
    expect(megas.length, greaterThanOrEqualTo(ChampionsFormat.data.megaIds.length));
    expect(megas.length, greaterThanOrEqualTo(88));
    for (final m in megas) {
      final id = ChampionsDex.megaAbilityId(m);
      expect(id, isNotEmpty, reason: '${m.name} sin habilidad');
      expect(ChampionsDex.ability(id), isNotNull, reason: '${m.name}: $id no existe');
      for (final lang in DataLanguage.values) {
        expect(ChampionsDex.abilityName(id, lang), isNot(id), reason: '${m.name}: nombre $lang');
        expect(ChampionsDex.abilityDesc(id, lang).trim(), isNotEmpty, reason: '${m.name}: descripción $lang');
      }
    }
  });

  test('la habilidad de la Mega sale de la megapiedra o de la Mega elegida', () {
    final sal = ChampionsDex.species('salamence')!;
    expect(ChampionsDex.megaForStone(sal, 'salamencite')?.id, 'salamencemega');
    expect(ChampionsDex.megaForStone(sal, 'choicescarf'), isNull);
    expect(ChampionsDex.megaAbilityId(ChampionsDex.species('salamencemega')), 'aerilate');
    expect(ChampionsDex.megaAbilityId(sal), '');
    final stone = ChampionsBuild(speciesId: 'salamence', ability: 'intimidate', item: 'salamencite');
    expect(stone.mega, isNull); // en combate solo cuenta la Mega elegida
    expect(stone.shownMega?.id, 'salamencemega');
    expect(stone.shownMegaAbility, 'aerilate');
    final x = ChampionsBuild(speciesId: 'charizard', megaId: 'charizardmegax');
    final y = ChampionsBuild(speciesId: 'charizard', megaId: 'charizardmegay');
    expect([x.shownMegaAbility, y.shownMegaAbility], ['toughclaws', 'drought']);
    expect(ChampionsBuild(speciesId: 'salamence').shownMega, isNull);
  });

  test('daño: con la Mega se usa Piel Celeste (Voz Cautivadora pasa a Volador con bonificación)', () {
    final def = ChampionsSide(ChampionsBuild(speciesId: 'garchomp', ability: 'roughskin'));
    final move = ChampionsDex.move('hypervoice')!;
    final base = ChampionsSide(ChampionsBuild(speciesId: 'salamence', ability: 'intimidate', item: 'choicescarf'));
    final mega = ChampionsSide(
      ChampionsBuild(speciesId: 'salamence', megaId: 'salamencemega', ability: 'intimidate', item: 'salamencite'),
    );
    expect(mega.build.battleAbility, 'aerilate');
    final rb = ChampionsDamage.calculate(attacker: base, defender: def, move: move);
    final rm = ChampionsDamage.calculate(attacker: mega, defender: def, move: move);
    expect(rb.moveType, 'Normal');
    expect(rm.moveType, 'Flying');
    // El bonus exacto (×1,2 de Piel Celeste + STAB) lo cubre la comparación con Showdown.
    expect(rm.rolls.last, greaterThan(rb.rolls.last));
  });
}
