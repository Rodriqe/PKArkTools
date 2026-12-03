import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

/// Cada objeto de Champions (incluidas todas las megapiedras y los nuevos de
/// M-D) tiene descripción en español y en inglés.
void main() {
  test('todos los objetos tienen descripción es y en', () {
    expect(ChampionsDex.allItems, isNotEmpty);
    for (final i in ChampionsDex.allItems) {
      expect(ChampionsDex.itemDesc(i.id, DataLanguage.en), isNotEmpty, reason: '${i.id} en');
      expect(ChampionsDex.itemDesc(i.id, DataLanguage.es), isNotEmpty, reason: '${i.id} es');
    }
  });

  test('el español no es el inglés (salvo coincidencias)', () {
    final same = [
      for (final i in ChampionsDex.allItems)
        if (ChampionsDex.itemDesc(i.id, DataLanguage.es) == ChampionsDex.itemDesc(i.id, DataLanguage.en)) i.id,
    ];
    expect(same, isEmpty);
  });

  test('objeto vacío: sin descripción (no la de una especie sin megapiedra)', () {
    for (final l in DataLanguage.values) {
      expect(ChampionsDex.itemDesc('', l), isEmpty);
    }
  });

  test('megapiedras: plantilla si falta el texto y objeto desconocido vacío', () {
    final stones = {for (final s in ChampionsDex.allSpecies) if (s.megaStone.isNotEmpty) s.megaStone};
    expect(stones, isNotEmpty);
    for (final id in stones) {
      expect(ChampionsDex.item(id), isNotNull, reason: id);
    }
    expect(ChampionsDex.itemDesc('nonexistent', DataLanguage.es), isEmpty);
    expect(ChampionsDex.itemByName('leftovers')?.id, 'leftovers');
    expect(ChampionsDex.itemByName('LEFTOVERS')?.id, 'leftovers');
    expect(ChampionsDex.itemByName('nope'), isNull);
  });
}
