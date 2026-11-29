import '../data/game_data.dart';
import '../model/game.dart';
import 'dex_scan.dart';
import 'global_dex.dart';

/// Filtros de la búsqueda global del Arca (sobre la copia más reciente de cada partida).
class SpecimenQuery {
  const SpecimenQuery({
    this.species,
    this.form,
    this.shiny = false,
    this.levelMin,
    this.levelMax,
    this.heldItem,
    this.lang = DataLanguage.es,
    this.ribbon,
    this.game,
    this.generation,
    this.event = false,
    this.shadow = false,
  });

  final int? species;

  /// Forma (solo con [species]).
  final int? form;
  final bool shiny;
  final int? levelMin;
  final int? levelMax;

  /// Nombre del objeto equipado (en [lang]): los ids cambian de una generación a otra.
  final String? heldItem;
  final DataLanguage lang;

  /// Clave de cinta de PKHeX (p. ej. `RibbonChampionKalos`).
  final String? ribbon;
  final GameVersion? game;

  /// Generación del juego de la partida.
  final int? generation;

  /// Solo Pokémon de evento reconocido.
  final bool event;

  /// Solo Pokémon oscuros.
  final bool shadow;

  bool get isEmpty => activeCount == 0;

  int get activeCount =>
      (species != null ? 1 : 0) +
      (shiny ? 1 : 0) +
      (levelMin != null || levelMax != null ? 1 : 0) +
      (heldItem != null ? 1 : 0) +
      (ribbon != null ? 1 : 0) +
      (game != null ? 1 : 0) +
      (generation != null ? 1 : 0) +
      (event ? 1 : 0) +
      (shadow ? 1 : 0);

  SpecimenQuery copyWith({
    int? Function()? species,
    int? Function()? form,
    bool? shiny,
    int? Function()? levelMin,
    int? Function()? levelMax,
    String? Function()? heldItem,
    DataLanguage? lang,
    String? Function()? ribbon,
    GameVersion? Function()? game,
    int? Function()? generation,
    bool? event,
    bool? shadow,
  }) =>
      SpecimenQuery(
        species: species != null ? species() : this.species,
        form: form != null ? form() : this.form,
        shiny: shiny ?? this.shiny,
        levelMin: levelMin != null ? levelMin() : this.levelMin,
        levelMax: levelMax != null ? levelMax() : this.levelMax,
        heldItem: heldItem != null ? heldItem() : this.heldItem,
        lang: lang ?? this.lang,
        ribbon: ribbon != null ? ribbon() : this.ribbon,
        game: game != null ? game() : this.game,
        generation: generation != null ? generation() : this.generation,
        event: event ?? this.event,
        shadow: shadow ?? this.shadow,
      );

  bool matches(DexSpecimen p, GameVersion g) {
    if (species != null && p.species != species) return false;
    if (species != null && form != null && p.form != form) return false;
    if (shiny && !p.shiny) return false;
    if (levelMin != null && (p.egg || p.level < levelMin!)) return false;
    if (levelMax != null && (p.egg || p.level > levelMax!)) return false;
    if (heldItem != null && (p.heldItem <= 0 || GameStrings.itemFor(p.heldItem, g, lang) != heldItem)) return false;
    if (ribbon != null && !p.ribbons.contains(ribbon)) return false;
    if (game != null && g != game) return false;
    if (generation != null && g.generation != generation) return false;
    if (event && !p.isEvent) return false;
    if (shadow && !p.shadow) return false;
    return true;
  }
}

extension GlobalDexSearch on GlobalDex {
  /// Ejemplares de todas las partidas que cumplen [q] (por especie, partida, caja y hueco).
  List<DexSpecimenRef> search(SpecimenQuery q) {
    final out = <DexSpecimenRef>[];
    if (q.species != null) {
      final s = q.species!;
      if (s >= 1 && s <= GlobalDex.maxSpecies) {
        for (final r in this[s].specimens) {
          if (q.matches(r.specimen, sources[r.source].game)) out.add(r);
        }
      }
    } else {
      for (final e in entries) {
        for (final r in e.specimens) {
          if (q.matches(r.specimen, sources[r.source].game)) out.add(r);
        }
      }
    }
    out.sort((a, b) {
      final c = a.specimen.species.compareTo(b.specimen.species);
      if (c != 0) return c;
      final s = a.source.compareTo(b.source);
      if (s != 0) return s;
      final bx = a.specimen.box.compareTo(b.specimen.box);
      return bx != 0 ? bx : a.specimen.slot.compareTo(b.specimen.slot);
    });
    return out;
  }

  /// Claves de cinta presentes en algún ejemplar (para el filtro).
  Set<String> get ribbonsInUse => {for (final e in entries) for (final r in e.specimens) ...r.specimen.ribbons};

  /// Nombres de los objetos equipados presentes en algún ejemplar (para el filtro).
  Set<String> heldItemsInUse(DataLanguage lang) => {
        for (final e in entries)
          for (final r in e.specimens)
            if (r.specimen.heldItem > 0) GameStrings.itemFor(r.specimen.heldItem, sources[r.source].game, lang),
      }..remove('');

  /// Cuántas partidas tienen un ejemplar (no huevo) de [species].
  int savesOwning(int species) => {for (final r in this[species].specimens) if (!r.specimen.egg) r.source}.length;

  /// Resumen de «Todas mis partidas»: suma de lo que hay en cada copia más reciente
  /// (por registro, o solo por ejemplares con [living]).
  CombinedSummary combined({bool living = false}) {
    var species = 0, shiny = 0, formsOwned = 0, formsTotal = 0, missing = 0;
    for (final e in entries) {
      if (living ? e.owned : e.status == DexStatus.caught) {
        species++;
      } else {
        missing++;
      }
      if (e.shinyOwned) shiny++;
      formsOwned += e.altFormsOwned;
      formsTotal += e.collectableForms.length - 1;
    }
    return CombinedSummary(
        species: species, missing: missing, shiny: shiny, formsOwned: formsOwned, formsTotal: formsTotal, saves: sources.length);
  }
}

/// Totales de la Dex sumando todas las partidas del Arca.
class CombinedSummary {
  const CombinedSummary({
    required this.species,
    required this.missing,
    required this.shiny,
    required this.formsOwned,
    required this.formsTotal,
    required this.saves,
  });
  final int species, missing, shiny, formsOwned, formsTotal, saves;
}
