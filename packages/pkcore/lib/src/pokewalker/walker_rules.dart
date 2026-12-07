import 'dart:math';

import '../data/species.dart';
import 'walker_data.dart';

/// Reglas del Pokéwalker de HGSS (cifras del original).
///
/// Fuentes: tablas de PKHeX y de Altissimo1 (ver `tool/gen_pokewalker_data.py`),
/// «Pokéwalker Battle Mechanics» de The Cave of Dragonflies (combate y captura
/// del Pokéradar) y Bulbapedia (vatios, EXP, amistad, límites).
abstract final class WalkerRules {
  /// 1 vatio cada 20 pasos.
  static const stepsPerWatt = 20;

  /// Máximo de vatios del Pokéwalker y del save.
  static const maxWatts = 99999;

  /// Pokéradar (buscar un Pokémon) y radar de objetos (Dowsing Machine).
  static const radarCost = 10;
  static const dowsingCost = 3;

  /// Capturas y objetos que el Pokéwalker puede traer de un paseo.
  static const maxCaptures = 3;
  static const maxItems = 3;

  /// Radar: 4 matas, una se mueve. Objetos: 6 matas y 2 intentos.
  static const radarPatches = 4;
  static const dowsingPatches = 6;
  static const dowsingGuesses = 2;

  /// PS de cada bando en el combate del Pokéradar.
  static const battleHp = 4;

  /// Con 5 000 pasos o más el Pokémon que paseó gana 1 de amistad al volver.
  static const friendshipSteps = 5000;

  // ------------------------------------------------------------ vatios y EXP

  static int wattsForSteps(int steps) => steps ~/ stepsPerWatt;

  /// Vatios del save tras el paseo: lo que ya tenía más los ganados menos los gastados (0–99 999).
  static int wattsAfter(int saved, int earned, int spent) => (saved + earned - spent).clamp(0, maxWatts);

  /// EXP que le falta a [species] con [exp] para el siguiente nivel (0 en el nivel 100).
  static int expToNextLevel(int species, int exp) {
    final level = Species.levelFromExp(species, exp);
    if (level >= 100) return 0;
    return Species.expForLevel(species, level + 1) - exp;
  }

  /// Resultado de pasear [steps] pasos: 1 EXP por paso hasta el siguiente nivel; el exceso se pierde
  /// (como mucho sube un nivel por paseo).
  static ({int gained, int newExp, int oldLevel, int newLevel}) walkExp(int species, int exp, int steps) {
    final oldLevel = Species.levelFromExp(species, exp);
    final gained = min(steps, expToNextLevel(species, exp));
    final newExp = exp + gained;
    return (gained: gained, newExp: newExp, oldLevel: oldLevel, newLevel: Species.levelFromExp(species, newExp));
  }

  /// Amistad al subir de nivel en Gen 4 (+5 por debajo de 100, +3 por debajo de 200, +2 si no).
  static int levelUpFriendship(int friendship) => friendship < 100 ? 5 : (friendship < 200 ? 3 : 2);

  /// Amistad tras un paseo de [steps] pasos: +1 con 5 000 pasos o más y, si subió de nivel, la subida de nivel.
  static int friendshipAfter(int friendship, int steps, {required bool leveledUp}) {
    var f = friendship;
    if (steps >= friendshipSteps) f += 1;
    if (leveledUp) f += levelUpFriendship(f);
    return f.clamp(0, 255);
  }

  // ------------------------------------------------------------ Pokémon de la ruta

  /// Al empezar el paseo el juego elige un Pokémon de cada grupo (A, B, C): 0 o 1.
  static List<int> pickGroups(Random random) => [random.nextInt(2), random.nextInt(2), random.nextInt(2)];

  /// Ranuras elegidas (índices 0–5 de [WalkerCourse.slots]) a partir de [picks].
  static List<int> chosenSlots(List<int> picks) => [for (var g = 0; g < 3; g++) g * 2 + (picks[g] & 1)];

  /// Pasos que exige [slot] si el Pokémon que pasea tiene un tipo ventajoso (−25 %).
  static int requiredSteps(int steps, {required bool advantage}) => advantage ? steps * 75 ~/ 100 : steps;

  /// ¿Tiene el Pokémon [type1]/[type2] algún tipo ventajoso de [course]?
  static bool hasAdvantage(WalkerCourse course, int type1, int type2) =>
      course.types.contains(type1) || course.types.contains(type2);

  /// Pokémon del Pokéradar: se genera un `rand` 0–99; vale el grupo A si hay pasos y `rand < peso`; si no, el B
  /// con las mismas condiciones; si no, el C (siempre). Devuelve el índice 0–5 de la ranura.
  static int pickEncounter(WalkerCourse course, List<int> picks, int steps, {required bool advantage, required int rand}) {
    final slots = chosenSlots(picks);
    for (var g = 0; g < 2; g++) {
      final s = course.slots[slots[g]];
      if (steps >= requiredSteps(s.steps, advantage: advantage) && rand < s.weight) return slots[g];
    }
    return slots[2];
  }

  /// Probabilidad exacta [A, B, C] de [pickEncounter] para un reparto de `rand` uniforme 0–99.
  static List<double> encounterOdds(WalkerCourse course, List<int> picks, int steps, {required bool advantage}) {
    final counts = [0, 0, 0];
    for (var r = 0; r < 100; r++) {
      final i = pickEncounter(course, picks, steps, advantage: advantage, rand: r);
      counts[chosenSlots(picks).indexOf(i)]++;
    }
    return [for (final c in counts) c / 100];
  }

  // ------------------------------------------------------------ objetos

  /// Objeto del radar de objetos: por cada objeto, en el orden de la lista, si hay pasos se genera un `rand`
  /// nuevo (0–99) y gana si es menor que su peso; el último (0 pasos, peso 100) siempre sale.
  /// [rolls] devuelve cada `rand`.
  static WalkerItem pickItem(WalkerCourse course, int steps, int Function() rolls) {
    for (final it in course.items) {
      if (steps < it.steps) continue;
      if (rolls() < it.weight) return it;
    }
    return course.items.last;
  }

  /// Probabilidad exacta de cada uno de los 10 objetos con [steps] pasos.
  static List<double> itemOdds(WalkerCourse course, int steps) {
    final out = List<double>.filled(course.items.length, 0);
    var left = 1.0;
    for (var i = 0; i < course.items.length; i++) {
      final it = course.items[i];
      if (steps < it.steps) continue;
      final w = i == course.items.length - 1 ? 1.0 : it.weight / 100;
      out[i] = left * w;
      left *= 1 - w;
    }
    return out;
  }
}

// ---------------------------------------------------------------- Pokéradar

/// Estado de ánimo del Pokémon salvaje (determina qué hace en su turno).
enum WildState { start, hit, criticalHit, counterattack, staredown }

enum WalkerAction { attack, evade, catchIt }

enum WildAction { attack, evade, flee }

enum BattleEnd {
  /// Sigue el combate.
  none,

  /// Capturado.
  caught,

  /// El ball se abrió (el combate termina sin captura).
  brokeFree,

  /// El Pokémon salvaje escapó.
  fled,

  /// El Pokémon salvaje cayó a 0 PS.
  wildFainted,

  /// El Pokémon que pasea cayó a 0 PS.
  walkerFainted,
}

/// Combate simplificado del Pokéradar (4 PS cada uno; Atacar, Esquivar o Capturar).
class RadarBattle {
  RadarBattle({this.wildHp = WalkerRules.battleHp, this.walkerHp = WalkerRules.battleHp, this.state = WildState.start});

  int wildHp;
  int walkerHp;
  WildState state;
  BattleEnd end = BattleEnd.none;

  /// Probabilidad de cada acción del salvaje [ataca, esquiva, huye] según su estado (%).
  static const wildOdds = <WildState, List<int>>{
    WildState.start: [45, 35, 20],
    WildState.hit: [40, 30, 30],
    WildState.criticalHit: [50, 40, 10],
    WildState.counterattack: [60, 30, 10],
    WildState.staredown: [20, 30, 50],
  };

  /// Probabilidad (%) de que cada uno de los tres controles del ball salga bien según los PS del salvaje.
  static const shakeChance = <int, int>{4: 56, 3: 66, 2: 79, 1: 97};

  /// Probabilidad total de captura con [hp] PS (los tres controles seguidos).
  static double catchChance(int hp) {
    final p = (shakeChance[hp] ?? 0) / 100;
    return p * p * p;
  }

  /// Acción del salvaje con un `rand` 0–99.
  WildAction wildAction(int rand) {
    final o = wildOdds[state]!;
    if (rand < o[0]) return WildAction.attack;
    if (rand < o[0] + o[1]) return WildAction.evade;
    return WildAction.flee;
  }

  /// Resuelve un turno. [rand] decide la acción del salvaje y [shakes] cada control del ball
  /// (valores 0–99 cada vez que se pidan).
  BattleEnd turn(WalkerAction action, {required int rand, required int Function() shakes}) {
    if (end != BattleEnd.none) return end;
    final wild = wildAction(rand);
    if (action == WalkerAction.catchIt) {
      final p = shakeChance[wildHp] ?? 0;
      var ok = true;
      for (var i = 0; i < 3; i++) {
        if (shakes() >= p) {
          ok = false;
          break;
        }
      }
      return end = ok ? BattleEnd.caught : BattleEnd.brokeFree;
    }
    if (action == WalkerAction.attack) {
      switch (wild) {
        case WildAction.attack:
          wildHp -= 1;
          if (wildHp <= 0) return end = BattleEnd.wildFainted;
          walkerHp -= 1;
          state = WildState.hit;
        case WildAction.evade:
          walkerHp -= 1; // falla y recibe el contraataque
          state = WildState.counterattack;
        case WildAction.flee:
          wildHp -= 2; // golpe crítico por la espalda
          if (wildHp <= 0) return end = BattleEnd.wildFainted;
          walkerHp -= 1;
          state = WildState.criticalHit;
      }
    } else {
      switch (wild) {
        case WildAction.attack:
          wildHp -= 1; // esquiva y contraataca
          if (wildHp <= 0) return end = BattleEnd.wildFainted;
          state = WildState.hit;
        case WildAction.evade:
          state = WildState.staredown;
        case WildAction.flee:
          return end = BattleEnd.fled;
      }
    }
    if (walkerHp <= 0) return end = BattleEnd.walkerFainted;
    return BattleEnd.none;
  }
}

// ---------------------------------------------------------------- radar de objetos

/// Radar de objetos (Dowsing Machine): 6 matas en 3×2, un objeto escondido y 2 intentos.
class Dowsing {
  Dowsing(this.hidden);

  /// Mata con el objeto (0–5).
  final int hidden;
  int guesses = 0;
  bool found = false;

  static int randomPatch(Random random) => random.nextInt(WalkerRules.dowsingPatches);

  /// Cuadrícula 3 columnas × 2 filas; «cerca» = contigua (incluida la diagonal).
  static bool isNear(int a, int b) {
    final dx = (a % 3 - b % 3).abs(), dy = (a ~/ 3 - b ~/ 3).abs();
    return dx <= 1 && dy <= 1 && a != b;
  }

  /// Prueba la mata [patch]. Devuelve `found`, `near`, `far`; tras el segundo fallo termina.
  DowsingResult guess(int patch) {
    if (found || guesses >= WalkerRules.dowsingGuesses) return DowsingResult.over;
    guesses++;
    if (patch == hidden) {
      found = true;
      return DowsingResult.found;
    }
    if (guesses >= WalkerRules.dowsingGuesses) return DowsingResult.over;
    return isNear(patch, hidden) ? DowsingResult.near : DowsingResult.far;
  }

  bool get finished => found || guesses >= WalkerRules.dowsingGuesses;
}

enum DowsingResult { found, near, far, over }
