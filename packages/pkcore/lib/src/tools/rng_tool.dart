import 'dart:math';

import '../data/game_data.dart';
import '../legal/encounters.dart';
import '../legal/legality.dart';
import '../model/game.dart';
import '../pkm/pk_format.dart';
import '../pkm/pkm.dart';

/// Método del generador de números aleatorios del que salieron el PID y los IV (Gen 3 y 4, LCRNG).
enum RngMethod {
  /// PID (A, B) e IV (C, D): tiradas seguidas. Es el de los encuentros fijos, regalos y salvajes sin vblank.
  method1,

  /// PID (A, B), una tirada de salto, IV (D, E).
  method2,

  /// PID (A, C), IV (D, E).
  method3,

  /// PID (A, B), IV (C, E).
  method4,

  /// Ninguno de los anteriores (huevo, evento, Pokémon modificado o de otra generación).
  unknown,
}

/// Lo que se ve de un Pokémon desde el punto de vista del RNG.
class RngInfo {
  const RngInfo({
    required this.pid,
    required this.method,
    required this.seed,
    required this.nature,
    required this.shiny,
    required this.gender,
    required this.abilitySlot,
    required this.ivs,
    required this.generation,
    required this.hatched,
    required this.tsv,
    required this.psv,
  });

  final int pid;
  final RngMethod method;

  /// Semilla (estado antes de la primera tirada del PID) si el método se reconoció.
  final int? seed;
  final int nature, gender, abilitySlot, generation;
  final bool shiny;

  /// Salió de un huevo (el PID de un huevo no sigue ningún método).
  final bool hatched;
  final List<int> ivs;
  final int tsv, psv;
}

/// Por qué una naturaleza no se puede (o `null` si sí).
enum RngBlock {
  /// Solo se trabaja con el RNG de Gen 3 y 4.
  generation,

  /// Evento, regalo con PID fijo o Pokémon oscuro de GameCube: su PID lo fija el evento.
  fixedPid,

  /// El PID no sigue el método 1, 2 o 4 (hay que conservar el método para que siga siendo legal).
  method,

  /// Salvaje de Gen 4: PKHeX comprueba que el fotograma encaje con la ranura, el nivel y la sincronía del encuentro (métodos J/K),
  /// algo que aquí no se puede reproducir. Los fijos y regalos de Gen 4 y los salvajes de Gen 3 sí se pueden.
  wildGen4,

  /// Ese juego/especie fija la naturaleza o el PID no puede cambiar sin cambiar otra cosa (forma, género).
  speciesRule,

  /// Ya la tiene.
  same,

  /// No hay un PID real de ese método con esa naturaleza, el mismo variocolor, género y habilidad.
  noFrame,

  /// El resultado tendría avisos de legalidad que el original no tenía.
  illegal,
}

/// Una naturaleza y el Pokémon resultante.
class RngNatureOption {
  const RngNatureOption(this.nature, this.block, [this.result, this.ivDistance = 0, this.seed]);
  final int nature;
  final RngBlock? block;
  final Pkm? result;

  /// Suma de diferencias de IV con el Pokémon original (0 = los mismos IV).
  final int ivDistance;
  final int? seed;
  bool get possible => block == null && result != null;
}

/// Resultado de [RngTool.plan].
class RngPlan {
  const RngPlan({required this.info, required this.options, this.block});
  final RngInfo info;
  final List<RngNatureOption> options;

  /// Si no se puede cambiar nada, por qué.
  final RngBlock? block;
  bool get any => options.any((o) => o.possible);
}

/// Herramienta de RNG (2.8): ver cómo se generó un Pokémon de Gen 3/4 y cambiarle la naturaleza conservando el variocolor.
///
/// El PID de esos juegos sale de tiradas seguidas del LCRNG; la naturaleza es `PID % 25`. Para cambiarla hay que buscar otro PID
/// **real del mismo método** (otra semilla) con el mismo variocolor, género y habilidad: sus IV salen de las tiradas que le siguen,
/// así que cambian (se elige la semilla cuyos IV más se parecen a los actuales). Un Pokémon que salió de un huevo no sigue ningún
/// método: ahí el PID es libre y los IV no se tocan. Si no existe una opción, sale desactivada con el motivo.
abstract final class RngTool {
  static bool supports(GameVersion game) => (game.generation == 3 || game.generation == 4) && !game.isColosseumOrXd && !game.isStorage;

  static const _mult = 0x41C64E6D, _add = 0x6073, _mask = 0xFFFFFFFF;
  static int _next(int s) => (s * _mult + _add) & _mask;
  static int _prev(int s) => ((s - _add) * 0xEEB9EB65) & _mask;

  static int _packIv1(List<int> iv) => iv[0] | (iv[1] << 5) | (iv[2] << 10);
  static int _packIv2(List<int> iv) => iv[5] | (iv[3] << 5) | (iv[4] << 10);

  /// Los IV de unas tiradas (orden API: PS, Atq, Def, AtqEsp, DefEsp, Vel).
  static List<int> _ivsOf(int r1, int r2) =>
      [r1 & 31, (r1 >> 5) & 31, (r1 >> 10) & 31, (r2 >> 5) & 31, (r2 >> 10) & 31, r2 & 31];

  /// Analiza el PID y los IV de [pk] (Gen 3 y 4).
  static RngInfo analyze(Pkm pk) {
    final pid = pk.pid;
    final ivs = pk.ivs;
    final gen = pk.format.generation;
    var method = RngMethod.unknown;
    int? seed;
    final lo = pid & 0xFFFF, hi = pid >> 16;
    final iv1 = _packIv1(ivs), iv2 = _packIv2(ivs);
    if (gen == 3 || gen == 4) {
      for (var x = 0; x < 0x10000 && method == RngMethod.unknown; x++) {
        final a = (lo << 16) | x;
        final b = _next(a);
        if ((b >> 16) != hi) continue;
        final c = _next(b), d = _next(c), e = _next(d);
        int f(int s) => (s >> 16) & 0x7FFF;
        if (f(c) == iv1 && f(d) == iv2) {
          method = RngMethod.method1;
        } else if (f(c) == iv1 && f(e) == iv2) {
          method = RngMethod.method4;
        } else if (f(d) == iv1 && f(e) == iv2) {
          method = RngMethod.method2;
        }
        if (method != RngMethod.unknown) seed = _prev(a);
      }
    }
    final tsv = (pk.tid ^ pk.sid) & 0xFFFF;
    return RngInfo(
      pid: pid,
      method: method,
      seed: seed,
      nature: pk.nature,
      shiny: pk.isShiny,
      gender: pk.gender,
      abilitySlot: pk.abilitySlot,
      ivs: ivs,
      generation: gen,
      hatched: gen >= 3 && pk.hatchedFromEgg,
      tsv: tsv,
      psv: ((pid >> 16) ^ (pid & 0xFFFF)) & 0xFFFF,
    );
  }

  static int _genderOf(int pid, int ratio) {
    if (ratio == 255) return 2;
    if (ratio == 254) return 1;
    if (ratio == 0) return 0;
    return (pid & 0xFF) < ratio ? 1 : 0;
  }

  static bool _shinyPid(int tid, int sid, int pid) => ((tid ^ sid ^ (pid >> 16) ^ (pid & 0xFFFF)) & 0xFFFF) < 8;

  /// Calcula, para cada una de las 25 naturalezas, el Pokémon que quedaría (o por qué no se puede).
  static RngPlan plan(Pkm pk, GameVersion game, {Random? random, int maxFrames = 120000000}) {
    final info = analyze(pk);
    final rnd = random ?? Random(1);
    List<RngNatureOption> allBlocked(RngBlock b) => [for (var n = 0; n < 25; n++) RngNatureOption(n, n == info.nature ? RngBlock.same : b)];
    if (!supports(game) || (pk.format != PkFormat.pk3 && pk.format != PkFormat.pk4)) {
      return RngPlan(info: info, options: allBlocked(RngBlock.generation), block: RngBlock.generation);
    }
    if (pk.isEgg || pk.fatefulEncounter || pk.gc != null) {
      return RngPlan(info: info, options: allBlocked(RngBlock.fixedPid), block: RngBlock.fixedPid);
    }
    if (!info.hatched && info.method == RngMethod.unknown || info.method == RngMethod.method3) {
      return RngPlan(info: info, options: allBlocked(RngBlock.method), block: RngBlock.method);
    }
    // Gen 4 salvaje: no hay forma de reproducir el fotograma del encuentro.
    if (!info.hatched && pk.format == PkFormat.pk4) {
      final enc = EncounterCheck.of(pk);
      if (!enc.checked || enc.matching.isEmpty || enc.matching.any((e) => e.kind == EncounterKind.wild)) {
        return RngPlan(info: info, options: allBlocked(RngBlock.wildGen4), block: RngBlock.wildGen4);
      }
    }
    final table = GameDataTable.forGame(game);
    final entry = table.entry(pk.species, pk.form);
    final ratio = entry?.genderRatio ?? 255;
    final species = pk.species;
    // Reglas que el PID fija en Gen 3 y 4 además de la naturaleza.
    final bit15 = (species >= 29 && species <= 34) || species == 313 || species == 314;
    final wurmple = species >= 265 && species <= 269;
    final unown3 = pk.format == PkFormat.pk3 && species == 201;
    int unownForm(int p) => ((((p >> 24) & 3) << 6) | (((p >> 16) & 3) << 4) | (((p >> 8) & 3) << 2) | (p & 3)) % 28;
    int wurmpleEvo(int p) => (((p >> 16) & 0xFFFF) % 10) ~/ 5;
    final pid0 = pk.pid;
    final tid = pk.tid, sid = pk.sid;
    final shiny = info.shiny;
    final gender = _genderOf(pid0, ratio);
    final fixedGender = ratio == 255 || ratio == 254 || ratio == 0;
    final bitAbility = pid0 & 1;
    bool ok(int pid) {
      if (_shinyPid(tid, sid, pid) != shiny) return false;
      if (!fixedGender && _genderOf(pid, ratio) != gender) return false;
      if ((pid & 1) != bitAbility) return false;
      if (bit15 && (pid & 0x8000) != (pid0 & 0x8000)) return false;
      if (wurmple && wurmpleEvo(pid) != wurmpleEvo(pid0)) return false;
      if (unown3 && unownForm(pid) != unownForm(pid0)) return false;
      return true;
    }

    final results = List<RngNatureOption?>.filled(25, null);
    final base = pk.ivs;
    if (info.hatched) {
      // Huevo: el PID no sigue ningún método (PKHeX `PIDType.None`); basta con uno que cumpla lo demás. Los IV no cambian.
      for (var n = 0; n < 25; n++) {
        if (n == info.nature) continue;
        int? found;
        for (var k = 0; k < 4000000 && found == null; k++) {
          final lo = rnd.nextInt(0x10000);
          final hi = shiny ? (lo ^ ((tid ^ sid) & 0xFFFF) ^ rnd.nextInt(8)) & 0xFFFF : rnd.nextInt(0x10000);
          final pid = (hi << 16) | lo;
          if (pid == 0 || pid % 25 != n || !ok(pid)) continue;
          found = pid;
        }
        if (found != null) results[n] = _apply(pk, found, null, ratio, entry);
      }
    } else {
      // Método 1, 2 o 4: se recorren semillas y se guarda, por naturaleza, la que más se parece a los IV actuales.
      final method = info.method;
      final best = List<int>.filled(25, 1 << 30);
      final bestPid = List<int>.filled(25, -1);
      final bestIv = List<List<int>?>.filled(25, null);
      final bestSeed = List<int>.filled(25, 0);
      final counts = List<int>.filled(25, 0);
      final want = shiny ? 6 : 80;
      var seed = (rnd.nextInt(0x10000) << 16) | rnd.nextInt(0x10000);
      var done = 0;
      for (var k = 0; k < maxFrames && done < 24; k++) {
        seed = (seed + 1) & _mask;
        final a = _next(seed);
        final b = _next(a);
        final pid = (b & 0xFFFF0000) | (a >> 16);
        final n = pid % 25;
        if (n == info.nature || counts[n] >= want) continue;
        if (!ok(pid)) continue;
        final c = _next(b), d = _next(c);
        final int r1, r2;
        switch (method) {
          case RngMethod.method1:
            r1 = c >> 16;
            r2 = d >> 16;
          case RngMethod.method2:
            r1 = d >> 16;
            r2 = _next(d) >> 16;
          default:
            r1 = c >> 16;
            r2 = _next(d) >> 16;
        }
        final iv = _ivsOf(r1, r2);
        var score = 0;
        for (var i = 0; i < 6; i++) {
          score += (iv[i] - base[i]).abs();
        }
        if (score < best[n]) {
          best[n] = score;
          bestPid[n] = pid;
          bestIv[n] = iv;
          bestSeed[n] = seed;
        }
        if (++counts[n] == want) done++;
      }
      for (var n = 0; n < 25; n++) {
        if (bestPid[n] >= 0) results[n] = _apply(pk, bestPid[n], bestIv[n], ratio, entry, seed: bestSeed[n]);
      }
    }
    // Se comprueba la legalidad de cada resultado con el validador de pkcore: nada nuevo respecto al original.
    final before = {for (final i in Legality.check(pk, game)) if (i.severity == LegalitySeverity.warning) i.code};
    final options = <RngNatureOption>[];
    for (var n = 0; n < 25; n++) {
      if (n == info.nature) {
        options.add(RngNatureOption(n, RngBlock.same));
        continue;
      }
      final r = results[n];
      if (r == null) {
        options.add(RngNatureOption(n, RngBlock.noFrame));
        continue;
      }
      final after = {for (final i in Legality.check(r.result!, game)) if (i.severity == LegalitySeverity.warning) i.code};
      options.add(after.difference(before).isEmpty ? r : RngNatureOption(n, RngBlock.illegal));
    }
    return RngPlan(info: info, options: options);
  }

  static RngNatureOption _apply(Pkm pk, int pid, List<int>? ivs, int ratio, PersonalEntry? entry, {int? seed}) {
    final out = pk.clone();
    out.dataGame = pk.dataGame;
    out.pid = pid;
    var dist = 0;
    if (ivs != null) {
      for (var i = 0; i < 6; i++) {
        dist += (ivs[i] - pk.ivs[i]).abs();
      }
      final slot = pk.abilitySlot;
      out.setIvs(ivs);
      if (out.format == PkFormat.pk3) out.setAbilitySlot(slot);
    }
    // El género (Gen 4 lo guarda aparte) y la habilidad salen del PID como en el juego.
    if (out.format == PkFormat.pk4) {
      final g = ratio == 255 ? 2 : _genderOf(pid, ratio);
      out.data[0x40] = (out.data[0x40] & ~0x06) | ((g & 3) << 1);
    }
    // La habilidad no cambia: el bit 0 del nuevo PID es el mismo que el del original.
    out.refreshPartyStats();
    out.refreshChecksum();
    return RngNatureOption(pid % 25, null, out, dist, seed);
  }
}
