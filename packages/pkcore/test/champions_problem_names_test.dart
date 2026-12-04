import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

/// Los avisos de legalidad usan los nombres localizados (movimiento, objeto…),
/// nunca los ids de Showdown.
void main() {
  test('movimiento: «Retribución» / «Return», no «return»', () {
    final b = ChampionsBuild(
      speciesId: 'salamence',
      ability: 'intimidate',
      moves: ['return'],
    );
        expect(ChampionsDex.canLearn(b.species!, 'return'), isFalse);
    final es = b.problems(es: true).join('\n');
    final en = b.problems(es: false).join('\n');
    expect(es, contains(ChampionsDex.moveLabel('return', DataLanguage.es)));
    expect(es, contains('Retribución'));
    expect(es, isNot(contains(' return ')));
    expect(
      en,
      contains(
        'cannot learn ${ChampionsDex.moveLabel('return', DataLanguage.en)} in',
      ),
    );
  });

  test('objeto: la megapiedra y la cláusula de objeto salen localizadas', () {
    final b = ChampionsBuild(
      speciesId: 'salamence',
      megaId: 'salamencemega',
      item: 'choicescarf',
    );
    final stoneEs = ChampionsDex.itemName('salamencite', DataLanguage.es);
    expect(b.problems(es: true).join('\n'), contains(stoneEs));
    expect(
      b.problems(es: false).join('\n'),
      contains(ChampionsDex.itemName('salamencite', DataLanguage.en)),
    );
    final t = ChampionsTeam(name: 't')
      ..members.addAll([
        ChampionsBuild(speciesId: 'salamence', item: 'choicescarf'),
        ChampionsBuild(speciesId: 'garchomp', item: 'choicescarf'),
      ]);
    final scarf = ChampionsDex.itemName('choicescarf', DataLanguage.es);
    expect(t.teamIssues(es: true).join('\n'), contains(scarf));
    expect(
      t.teamIssues(es: true).join('\n'),
      isNot(contains('Choice Scarf')),
      skip: scarf == 'Choice Scarf',
    );
  });

  test('habilidad y especie: nombres localizados en los avisos', () {
    expect(
      ChampionsDex.localizedName('Intimidate', DataLanguage.es),
      ChampionsDex.abilityName('intimidate', DataLanguage.es),
    );
    expect(
      ChampionsDex.localizedName('Hyper Voice', DataLanguage.es),
      ChampionsDex.moveName(ChampionsDex.move('hypervoice')!, DataLanguage.es),
    );
    final t = ChampionsTeam(name: 't')
      ..members.addAll([
        ChampionsBuild(speciesId: 'garchomp'),
        ChampionsBuild(speciesId: 'garchomp'),
      ]);
    expect(
      t.teamIssues(es: true).join('\n'),
      contains(Species.name(445, SpeciesLanguage.es)),
    );
  });
}
