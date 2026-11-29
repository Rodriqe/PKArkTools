import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

/// Búsqueda global sobre la Dex del Arca y resumen «Todas mis partidas».
void main() {
  GlobalDex dex() {
    final a = SaveDexScan(
      game: GameVersion.swordShield,
      hasPokedex: true,
      caught: {6, 25},
      specimens: const [
        DexSpecimen(species: 25, level: 12, box: -1, slot: 0),
        DexSpecimen(species: 6, level: 50, shiny: true, box: 0, slot: 3, ribbons: ['RibbonChampionGalar']),
        DexSpecimen(species: 25, level: 30, box: 1, slot: 1, event: 'Pikachu Cap'),
      ],
    );
    final b = SaveDexScan(
      game: GameVersion.xd,
      specimens: const [
        DexSpecimen(species: 37, level: 20, shadow: true, box: -1, slot: 1),
        DexSpecimen(species: 25, level: 5, box: 0, slot: 0),
      ],
    );
    return GlobalDex.build([
      DexSource(id: 1, game: GameVersion.swordShield, trainer: 'Leon', scan: a),
      DexSource(id: 2, game: GameVersion.xd, trainer: 'Michael', scan: b),
    ]);
  }

  test('filtros: especie, shiny, nivel, cinta, evento, oscuro, juego y generación', () {
    final d = dex();
    expect(d.search(const SpecimenQuery(species: 25)).length, 3);
    expect(d.search(const SpecimenQuery(shiny: true)).single.specimen.species, 6);
    expect(d.search(const SpecimenQuery(levelMin: 10, levelMax: 40)).length, 3);
    expect(d.search(const SpecimenQuery(ribbon: 'RibbonChampionGalar')).single.specimen.species, 6);
    expect(d.search(const SpecimenQuery(event: true)).single.specimen.event, 'Pikachu Cap');
    expect(d.search(const SpecimenQuery(shadow: true)).single.specimen.species, 37);
    expect(d.search(const SpecimenQuery(game: GameVersion.xd)).length, 2);
    expect(d.search(SpecimenQuery(generation: GameVersion.swordShield.generation)).length, 3);
    expect(d.search(const SpecimenQuery(species: 25, event: true, shiny: true)), isEmpty);
    expect(d.ribbonsInUse, {'RibbonChampionGalar'});
  });

  test('resumen combinado: suma de todas las partidas', () {
    final d = dex();
    final c = d.combined(living: true);
    expect(c.saves, 2);
    expect(c.species, 3); // 6, 25 y 37
    expect(c.shiny, 1);
    expect(c.species + c.missing, GlobalDex.maxSpecies);
    expect(d.savesOwning(25), 2);
  });
}
