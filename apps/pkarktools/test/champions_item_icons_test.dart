import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/data/sprites/sprites.dart';
import 'package:pkcore/pkcore.dart';

/// Todo objeto y toda Mega de Champions tiene icono propio en el índice
/// (los objetos que PKHeX no dibuja usan el de Showdown, grupo `item_sd`).
void main() {
  test('every Champions item resolves to an existing icon', () {
    final broken = <String>[];
    for (final it in ChampionsDex.allItems) {
      final id = Showdown.itemId(it.name, 9);
      if (id == null || Sprites.item(id) == null) broken.add('${it.name} (id=$id)');
    }
    expect(ChampionsDex.allItems.length, 178);
    expect(broken, isEmpty, reason: '${broken.length} without icon: $broken');
    expect(Sprites.item(Showdown.itemId('Greninjite', 9)!)!.key, 'item_sd/igreninjite');
  });

  test('every Mega stone item has a distinct icon', () {
    final keys = <String>{};
    for (final s in ChampionsDex.allSpecies) {
      final stone = s.megaStone;
      if (stone.isEmpty) continue;
      final it = ChampionsDex.item(stone);
      expect(it, isNotNull, reason: stone);
      keys.add(Sprites.item(Showdown.itemId(it!.name, 9)!)!.key);
    }
    expect(keys.length, greaterThan(80));
  });

  test('every Mega form resolves to its own Pokémon icon', () {
    final broken = <String>[];
    for (final s in ChampionsDex.allSpecies) {
      if (!s.isMega) continue;
      final k = s.iconKey;
      final ref = k == null ? null : Sprites.pokemon(k.$1, form: k.$2);
      final base = k == null ? null : Sprites.pokemon(k.$1);
      if (ref == null || ref == base) broken.add(s.name);
    }
    expect(broken, isEmpty, reason: 'Mega forms without own icon: $broken');
  });
}
