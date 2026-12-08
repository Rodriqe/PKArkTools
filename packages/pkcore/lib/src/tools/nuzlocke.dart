import '../data/game_data.dart';
import '../edit/save_editor.dart';
import '../legal/encounters.dart';
import '../legal/origin.dart';
import '../livingdex/living_dex.dart';
import '../model/game.dart';
import '../pkm/pkm.dart';

/// El primer Pokémon capturado en un lugar.
class NuzlockeEntry {
  const NuzlockeEntry({required this.location, required this.name, required this.pk, required this.ref, required this.fainted, this.date});

  /// Lugar de encuentro (id del juego) y su nombre en el idioma pedido.
  final int location;
  final String name;
  final Pkm pk;
  final SlotRef ref;

  /// Está en una caja que el usuario marcó como «caídos».
  final bool fainted;

  /// Fecha de captura (Gen 4+); null en Gen 3.
  final DateTime? date;
}

/// Un lugar de las tablas de encuentros salvajes del juego donde todavía no se ha capturado nada.
class NuzlockeOpenRoute {
  const NuzlockeOpenRoute(this.location, this.name);
  final int location;
  final String name;
}

/// Lo que la partida cuenta de un reto Nuzlocke: primer encuentro por lugar, vivos y caídos.
class NuzlockeReport {
  const NuzlockeReport({required this.entries, required this.open, required this.version});
  final List<NuzlockeEntry> entries;
  final List<NuzlockeOpenRoute> open;

  /// Versión de origen (id de PKHeX) cuyas tablas se usaron para los nombres de lugar.
  final int version;
  int get alive => entries.where((e) => !e.fainted).length;
  int get fainted => entries.where((e) => e.fainted).length;
}

/// Seguimiento de un reto Nuzlocke leyendo la partida (2.8): el primer Pokémon capturado en cada lugar, según su lugar de
/// encuentro, y cuáles están «caídos» según las cajas que elija el usuario. Solo lee: nunca escribe en la partida.
abstract final class Nuzlocke {
  /// Gen 3–7 (el lugar de encuentro es fiable y legible; Gen 1–2 no lo guardan y Gen 8+ usa zonas sin rutas).
  static bool supports(GameVersion game) {
    final g = game.generation;
    return g >= 3 && g <= 7 && game != GameVersion.letsGo && !game.isColosseumOrXd && !game.isStorage && LivingDexDb.supports(game);
  }

  static NuzlockeReport read(SaveEditor ed, GameVersion game, {Set<int> faintedBoxes = const {}, DataLanguage lang = DataLanguage.es}) {
    final versions = LivingDexDb.versionsOf(game);
    final version = versions.isEmpty ? 0 : versions.first;
    final trainer = ed.readTrainer();
    final first = <int, NuzlockeEntry>{};
    int order(NuzlockeEntry e) => e.ref.isParty ? -1 : (e.ref.box * 1000 + e.ref.slot);

    void visit(SlotRef ref) {
      final pk = ed.get(ref);
      if (pk == null || pk.isEgg) return;
      // Solo lo que el entrenador capturó en esta partida: su OT, su versión, un lugar de encuentro normal y no un huevo o evento.
      if (pk.otName != trainer.name || pk.tid != trainer.tid) return;
      if (!versions.contains(pk.version) && !(game == GameVersion.rubySapphire && (pk.version == 1 || pk.version == 2))) return;
      if (pk.hatchedFromEgg || pk.fatefulEncounter) return;
      final loc = pk.metLocation;
      if (loc <= 0 || EncounterTables.isSpecialLocation(pk.format, pk.version, loc)) return;
      final fainted = !ref.isParty && faintedBoxes.contains(ref.box);
      final e = NuzlockeEntry(
        location: loc,
        name: EncounterTables.locationName(version, loc, lang),
        pk: pk,
        ref: ref,
        fainted: fainted,
        date: pk.hasDates ? pk.metDate : null,
      );
      final cur = first[loc];
      if (cur == null) {
        first[loc] = e;
        return;
      }
      // El primero: por fecha de captura (Gen 4+); sin fecha, el de la caja más baja.
      final a = e.date, b = cur.date;
      final earlier = a != null && b != null ? a.isBefore(b) : order(e) < order(cur);
      if (earlier) first[loc] = e;
    }

    for (var i = 0; i < ed.partyCount; i++) {
      visit(SlotRef.party(i));
    }
    for (var b = 0; b < ed.boxCount; b++) {
      for (var s = 0; s < ed.boxSlotCount; s++) {
        visit(SlotRef.box(b, s));
      }
    }
    final entries = first.values.toList()..sort((a, b) => a.location.compareTo(b.location));
    final wild = <int>{
      for (final v in versions)
        for (final s in EncounterTables.forVersion(v))
          if (s.kind == EncounterKind.wild && s.location != EncounterSlot.anyLocation) s.location,
    };
    final open = [
      for (final loc in (wild.toList()..sort()))
        if (!first.containsKey(loc) && EncounterTables.hasLocationName(version, loc)) NuzlockeOpenRoute(loc, EncounterTables.locationName(version, loc, lang)),
    ];
    return NuzlockeReport(entries: entries, open: open, version: version);
  }
}

/// Un lugar donde se puede encontrar una especie.
class CatchSpot {
  const CatchSpot({required this.species, required this.location, required this.name, required this.minLevel, required this.maxLevel, required this.kind, required this.versions});

  /// Especie que se captura (la propia o una preevolución).
  final int species;
  final int location;
  final String name;
  final int minLevel, maxLevel;
  final EncounterKind kind;

  /// Versiones del juego (ids de PKHeX) donde ocurre.
  final List<int> versions;
}

/// «Dónde atrapar» (2.8): rutas, métodos y niveles de una especie en un juego, de las tablas de encuentros del legalizador.
abstract final class WhereToCatch {
  static bool supports(GameVersion game) => LivingDexDb.supports(game) && !game.isStorage && !game.isColosseumOrXd;

  /// Los lugares donde [species] se encuentra en [game]; si no sale en ninguno, los de su preevolución (en `viaEvolution`).
  static ({List<CatchSpot> spots, List<int> viaEvolution}) find(GameVersion game, int species, {DataLanguage lang = DataLanguage.es}) {
    final versions = LivingDexDb.versionsOf(game);
    final chain = EncounterTables.evolutionChain(species);
    final out = <CatchSpot>[];
    final via = <int>[];
    for (final sp in chain) {
      final byKey = <(int, int, int, EncounterKind), List<int>>{};
      for (final v in versions) {
        for (final s in EncounterTables.forVersion(v)) {
          if (s.species != sp || s.kind == EncounterKind.raid && s.location == EncounterSlot.anyDen) continue;
          (byKey[(s.location, s.minLevel, s.maxLevel, s.kind)] ??= []).add(v);
        }
      }
      // Se funden niveles de un mismo lugar y tipo (mínimo y máximo) en un solo renglón.
      final merged = <(int, EncounterKind), (int, int, Set<int>)>{};
      byKey.forEach((k, vs) {
        final key = (k.$1, k.$4);
        final cur = merged[key];
        merged[key] = cur == null
            ? (k.$2, k.$3, {...vs})
            : (cur.$1 < k.$2 ? cur.$1 : k.$2, cur.$2 > k.$3 ? cur.$2 : k.$3, {...cur.$3, ...vs});
      });
      final spots = [
        for (final MapEntry(:key, :value) in merged.entries)
          CatchSpot(
            species: sp,
            location: key.$1,
            name: EncounterTables.locationName(versions.isEmpty ? 0 : versions.first, key.$1, lang),
            minLevel: value.$1,
            maxLevel: value.$2,
            kind: key.$2,
            versions: value.$3.toList()..sort(),
          ),
      ]..sort((a, b) => a.kind.index != b.kind.index ? a.kind.index - b.kind.index : a.name.compareTo(b.name));
      if (spots.isNotEmpty) {
        out.addAll(spots);
        if (sp != species) via.add(sp);
        // Se queda con la primera fase de la cadena que tiene encuentros (la propia, o su preevolución).
        break;
      }
    }
    return (spots: out, viaEvolution: via);
  }
}
