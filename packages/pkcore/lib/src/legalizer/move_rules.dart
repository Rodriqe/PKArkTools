import '../data/forms.dart';
import '../data/game_data.dart';
import '../dex/evolutions.dart';
import '../model/game.dart';

/// De dónde puede venir un movimiento en un encuentro concreto.
enum MoveSource { levelUp, machine, tutor, egg, encounter, form }

/// Movimientos que un Pokémon puede conocer según el encuentro del que sale.
///
/// Reglas de PKHeX para un Pokémon que nunca salió de su juego (como los que crea el
/// legalizador): nivel (hasta el nivel máximo de cada fase de la cadena evolutiva), MT/MO,
/// tutores, movimientos huevo (solo si viene de un huevo) y los propios del encuentro. Es
/// conservador: si dudaba, el movimiento no se da por legal.
class LegalMoves {
  LegalMoves._(this.sources);

  /// Movimiento → fuentes posibles.
  final Map<int, Set<MoveSource>> sources;

  bool contains(int move) => sources.containsKey(move);
  Iterable<int> get all => sources.keys;

  /// `true` si el movimiento viene del propio encuentro o de subir de nivel (no de MT, tutor ni huevo).
  bool basic(int move) {
    final s = sources[move];
    return s != null && (s.contains(MoveSource.encounter) || s.contains(MoveSource.levelUp));
  }

  /// Solo se puede tener como movimiento huevo (en Gen 6+ debe constar como recordable).
  bool eggOnly(int move) {
    final s = sources[move];
    return s != null && s.length == 1 && s.contains(MoveSource.egg);
  }

  /// Construye los movimientos legales para [species]/[form] en [game] al nivel [level].
  ///
  /// [fromEgg]: el Pokémon sale de un huevo. [encounterMoves]: los del encuentro (plantilla).
  /// [formMoves]: formas con movimiento propio (Rotom).
  static LegalMoves build({
    required GameVersion game,
    required int species,
    required int form,
    required int level,
    required bool fromEgg,
    int metLevel = 1,
    int encounterSpecies = 0,
    Iterable<int> encounterMoves = const [],
  }) {
    final table = GameDataTable.forGame(game);
    final src = <int, Set<MoveSource>>{};
    void add(int m, MoveSource s) {
      if (m > 0 && MoveData.existsIn(m, table.context)) (src[m] ??= {}).add(s);
    }

    final chain = SpeciesForms.evolutionChain(species, form, game); // final → base
    // Shedinja (292) nace de Nincada: conserva lo que este aprende al evolucionar.
    final stages = [...chain];
    if (species == 292) stages.add((291, 0));
    // Fase en la que se encontró (los movimientos de nivel de fases anteriores no se pueden aprender).
    var last = stages.length - 1;
    if (encounterSpecies != 0) {
      final i = stages.indexWhere((s) => s.$1 == encounterSpecies);
      if (i >= 0) last = i;
    }
    // Nivel mínimo de cada fase: el del encuentro (o 1 en un huevo) en la primera y el de la evolución en las demás.
    final lower = List<int>.filled(stages.length, 1);
    final base = fromEgg ? 1 : metLevel.clamp(1, 100);
    for (var i = stages.length - 1; i >= 0; i--) {
      if (i == stages.length - 1 || i == last) {
        lower[i] = base;
      } else {
        final (ps, pf) = stages[i + 1];
        final (sp, fo) = stages[i];
        var lv = lower[i + 1];
        for (final st in Evolutions.from(ps, pf)) {
          if (st.to == sp && st.level > 0) lv = st.level > lv ? st.level : lv;
        }
        lower[i] = lv;
      }
    }
    var cap = level;
    for (var i = 0; i < stages.length; i++) {
      final (sp, fo) = stages[i];
      if (i <= last) {
        // Z-A: el comprobador espera los movimientos del encuentro y los de nivel posteriores; no admite más.
        final zaOnly = game == GameVersion.legendsZA;
        for (final lm in table.levelUpMoves(sp, fo)) {
          if (lm.level <= cap && lm.level >= lower[i] && (!zaOnly || lm.level > lower[i])) add(lm.move, MoveSource.levelUp);
        }
        if (zaOnly) continue;
        // Leyendas Arceus: los de la tienda de movimientos exigen haberlos comprado (no se reproduce).
        if (game != GameVersion.legendsArceus) {
          for (final m in table.machineMoves(sp, fo)) {
            add(m, MoveSource.machine);
          }
        }
        for (final m in table.tutorMoves(sp, fo)) {
          add(m, MoveSource.tutor);
        }
      }
      if (fromEgg && i <= last) {
        for (final m in table.eggMoves(sp, fo)) {
          add(m, MoveSource.egg);
        }
      }
      // La fase anterior pudo existir hasta un nivel menos si la evolución exige subir de nivel.
      if (i + 1 < stages.length) {
        final (ps, pf) = stages[i + 1];
        final needsLevelUp = _requiresLevelUp(ps, pf, sp, fo);
        if (needsLevelUp) cap = (cap - 1).clamp(1, 100);
        // Una evolución por nivel ocurre al llegar a él: la fase anterior no pasa de un nivel menos.
        for (final st in Evolutions.from(ps, pf)) {
          if (st.to == sp && st.level > 0 && st.level - 1 < cap) cap = (st.level - 1).clamp(1, 100);
        }
      }
    }
    // Formas con movimiento propio (Rotom): solo la forma actual.
    final fm = _formMoves[species * 100 + form];
    if (fm != null) {
      for (final m in fm) {
        add(m, MoveSource.form);
      }
    }
    for (final m in encounterMoves) {
      add(m, MoveSource.encounter);
    }
    return LegalMoves._(src);
  }

  static bool _requiresLevelUp(int from, int fromForm, int to, int toForm) {
    for (final s in Evolutions.from(from, fromForm)) {
      if (s.to == to) {
        return switch (s.kind) {
          EvolutionKind.trade || EvolutionKind.tradeItem || EvolutionKind.tradeWith || EvolutionKind.item ||
          EvolutionKind.itemMale || EvolutionKind.itemFemale => false,
          _ => true,
        };
      }
    }
    return true;
  }

  static const _formMoves = {
    47901: {315}, // Calor: Sofoco
    47902: {56}, // Lavado: Hidrobomba
    47903: {59}, // Frío: Ventisca
    47904: {403}, // Ventilador: Tajo Aéreo
    47905: {437}, // Corte: Lluevehojas
  };

  /// Movimientos que dejaría un huevo al nacer (los de nivel 1 de la fase base, los 4 últimos).
  ///
  /// El huevo es de la fase más baja que conoce todos los [eggMoves] (sin incienso, Chansey y no Happiny);
  /// si no hay movimientos huevo, de [eggSpecies] (la del encuentro).
  static List<int> eggBaseMoves(GameVersion game, int species, int form, [int eggSpecies = 0, List<int> eggMoves = const []]) {
    final table = GameDataTable.forGame(game);
    final chain = SpeciesForms.evolutionChain(species, form, game);
    var (bs, bf) = chain.last;
    if (eggSpecies != 0) {
      final i = chain.indexWhere((s) => s.$1 == eggSpecies);
      if (i >= 0) (bs, bf) = chain[i];
    }
    if (eggMoves.isNotEmpty) {
      for (var i = chain.length - 1; i >= 0; i--) {
        final (sp, fo) = chain[i];
        final have = table.eggMoves(sp, fo);
        if (eggMoves.every(have.contains)) {
          (bs, bf) = chain[i];
          break;
        }
      }
    }
    final base = [for (final lm in table.levelUpMoves(bs, bf)) if (lm.level <= 1) lm.move];
    return base.length <= 4 ? base : base.sublist(base.length - 4);
  }
}
