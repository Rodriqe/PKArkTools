import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

/// Habilidades, objetos, movimientos y naturalezas de Champions tienen nombre en español e inglés (nunca el id de
/// Showdown), también las que el motor de daño modela aunque el dex aún no las traiga (Paleosíntesis, Carga Cuark).
void main() {
  bool named(String name, String id) => name.isNotEmpty && name != id && name[0] == name[0].toUpperCase();

  test('habilidades del dex y las del motor de daño', () {
    final ids = {
      for (final a in ChampionsDex.allAbilities) a.id,
      ...ChampionsDamage.supportedAbilities,
      ...ChampionsDamage.unsupportedAbilities,
      'protosynthesis',
      'quarkdrive',
      'slowstart',
    };
    for (final lang in DataLanguage.values) {
      for (final id in ids) {
        expect(named(ChampionsDex.abilityName(id, lang), id), isTrue, reason: '$id ($lang)');
      }
    }
    expect(ChampionsDex.abilityName('protosynthesis', DataLanguage.es), 'Paleosíntesis');
    expect(ChampionsDex.abilityName('protosynthesis', DataLanguage.en), 'Protosynthesis');
    expect(ChampionsDex.abilityName('quarkdrive', DataLanguage.es), 'Carga Cuark');
    expect(ChampionsDex.abilityName('quarkdrive', DataLanguage.en), 'Quark Drive');
    expect(ChampionsDex.abilityName('slowstart', DataLanguage.es), 'Inicio Lento');
  });

  test('objetos, movimientos y especies del dex', () {
    for (final lang in DataLanguage.values) {
      for (final i in ChampionsDex.allItems) {
        expect(named(ChampionsDex.itemName(i.id, lang), i.id), isTrue, reason: '${i.id} ($lang)');
      }
      for (final m in ChampionsDex.allMoves) {
        expect(named(ChampionsDex.moveName(m, lang), m.id), isTrue, reason: '${m.id} ($lang)');
      }
    }
  });

  test('las 25 naturalezas', () {
    for (final lang in DataLanguage.values) {
      for (var n = 0; n < 25; n++) {
        expect(GameStrings.nature(n, lang), isNotEmpty);
      }
    }
    expect(GameStrings.nature(3, DataLanguage.es), 'Firme');
    expect(GameStrings.nature(3, DataLanguage.en), 'Adamant');
  });
}
