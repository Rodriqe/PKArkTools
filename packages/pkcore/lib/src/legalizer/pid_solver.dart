import 'dart:math';

import '../data/game_data.dart';
import '../livingdex/living_dex.dart';
import '../model/game.dart';
import '../pkm/pk_format.dart';
import '../pkm/pkm.dart';

/// Lo que se quiere conservar de un Pokémon cuando se le busca un PID nuevo.
class PidGoal {
  const PidGoal({this.nature, this.shiny = false, this.gender, this.abilitySlot});

  /// Naturaleza (0–24); null = da igual.
  final int? nature;
  final bool shiny;

  /// 0 macho, 1 hembra; null = da igual.
  final int? gender;

  /// Ranura de habilidad 0, 1 o 2 (oculta); null = da igual.
  final int? abilitySlot;
}

/// Qué parte del objetivo se consiguió (lo que no, el legalizador lo cuenta como «no se pudo mantener»).
class PidOutcome {
  PidOutcome({this.shiny = true, this.nature = true, this.gender = true, this.ability = true, this.ivsKept = true});

  bool shiny, nature, gender, ability;

  /// Los IV del Pokémon no se tocaron (siguen siendo los que pidió el usuario).
  bool ivsKept;

  bool get all => shiny && nature && gender && ability;
}

/// PID, IV y habilidad de una plantilla de la Living Dex según el método del encuentro.
///
/// Es la misma regla que aceptó el oráculo PKHeX al probar cada plantilla ([LivingDexMode]),
/// pero con un objetivo (naturaleza, género, habilidad, variocolor) en vez de conservar los de la
/// plantilla. Reutiliza los métodos del RNG de la Gen 3–4 de [LivingDexFactory].
abstract final class PidSolver {
  /// `true` si la especie tiene dos habilidades distintas en Gen 3 (Granbull, Vibrava y Flygon las repiten
  /// pero PKHeX las trata como duales: la ranura sigue al PID).
  static bool twoAbilities(List<int> abil, int species) =>
      abil.length > 1 && abil[1] != 0 && (abil[0] != abil[1] || species == 210 || species == 329 || species == 330);

  static bool _isShinyPid(int tid, int sid, int pid, int threshold) =>
      ((tid ^ sid ^ (pid >> 16) ^ (pid & 0xFFFF)) & 0xFFFF) < threshold;

  static bool _bit15Line(int s) => (s >= 29 && s <= 34) || s == 313 || s == 314;
  static bool _wurmpleLine(int s) => s >= 265 && s <= 269;
  static int _wurmpleEvo(int ec) => ((ec >> 16) & 0xFFFF) % 10 ~/ 5;

  static int _unown3(int pid) {
    final v = ((pid >> 24) & 3) << 6 | ((pid >> 16) & 3) << 4 | ((pid >> 8) & 3) << 2 | (pid & 3);
    return v % 28;
  }

  static int _g5Xor(int pid, int tid, int sid) => ((tid ^ sid) & 1) ^ (pid & 1) ^ ((pid >> 31) & 1);
  static const _tid0 = 12345, _sid0 = 54321;

  static int _lcrng(int s) => (s * 0x41C64E6D + 0x6073) & 0xFFFFFFFF;

  static int genderOfPid(int pid, int ratio) {
    if (ratio == 255) return 2;
    if (ratio == 254) return 1;
    if (ratio == 0) return 0;
    return (pid & 0xFF) < ratio ? 1 : 0;
  }

  /// Aplica [goal] al Pokémon [pk] (la plantilla ya con el entrenador del usuario).
  ///
  /// [wantIvs] son los IV que pidió el usuario (orden API); en Gen 3–4 con Method 1 los IV salen del
  /// RNG y se elige, entre los PID válidos, el que más se les parece.
  static PidOutcome solve(Pkm pk, LivingDexEntry e, GameVersion game, PidGoal goal, List<int> wantIvs, Random rnd,
      {int templatePid = -1}) {
    final out = PidOutcome();
    final gen = pk.format.generation;
    final wantShiny = goal.shiny;
    final canShiny = e.shinyMode != null;
    final shinyNow = wantShiny && canShiny;
    if (wantShiny && !canShiny) out.shiny = false;
    var mode = shinyNow ? e.shinyMode! : (e.mode ?? LivingDexMode.keep);
    // Gen 3–4 salvajes: PKHeX exige que el PID salga de un fotograma real del RNG (método H/J/K) y lo que
    // pkcore genera no siempre lo es; se queda la tirada de la plantilla (que PKHeX ya aceptó).
    if (pk.format.generation <= 4 && mode == LivingDexMode.method1) mode = LivingDexMode.keep;
    final pid0 = templatePid >= 0 ? templatePid : pk.pid;
    final table = GameDataTable.forGame(game);
    final finalEntry = table.entry(pk.species, pk.form);
    final encEntry = table.entry(e.encounterSpecies == 0 ? pk.species : e.encounterSpecies, 0) ?? finalEntry;
    final ratio = finalEntry?.genderRatio ?? 255;
    final encRatio = encEntry?.genderRatio ?? ratio;
    final abil = finalEntry?.abilities ?? const <int>[];
    final twoAbilities = PidSolver.twoAbilities(abil, pk.species);

    final wantGender = goal.gender;
    final fixedGender = ratio == 255 || ratio == 254 || ratio == 0;

    if (gen >= 6) {
      // PID libre de lo que decide la especie; naturaleza, género y habilidad son campos propios.
      if (mode == LivingDexMode.free) {
        final thr = 16;
        final tid = pk.tid, sid = pk.sid;
        if (shinyNow) {
          final lo = pk.pid & 0xFFFF;
          final x = gen >= 8 ? 1 + rnd.nextInt(15) : rnd.nextInt(16);
          pk.pid = (((tid ^ sid ^ lo ^ x) & 0xFFFF) << 16) | lo;
        } else if (_isShinyPid(tid, sid, pk.pid, thr)) {
          pk.pid = pk.pid ^ 0x10000000;
        }
      } else if (pk.isShiny && !shinyNow) {
        // keep: la plantilla sería variocolor con el ID del usuario; se usa la alternativa.
        final alt = e.alternateBytes;
        if (alt != null) {
          pk.data.setRange(0, min(pk.data.length, alt.length), alt);
        }
        if (pk.isShiny) out.ivsKept = false;
      }
      if (wantShiny && !pk.isShiny) out.shiny = false;
      return out;
    }

    // Gen 3–5: el PID decide género y (Gen 3–4) naturaleza y habilidad.
    final natureFromPid = gen <= 4;
    final abilityBit = goal.abilitySlot == null || goal.abilitySlot == 2
        ? null
        : (twoAbilities || gen >= 4 ? goal.abilitySlot : null);

    bool genderOk(int pid) {
      final g = genderOfPid(pid, ratio);
      if (wantGender != null && !fixedGender && g != wantGender) return false;
      // Misma clase de género que la plantilla con la proporción de la especie del encuentro (Gallade, Froslass…).
      if (encRatio != ratio && encRatio != 255 && encRatio != 254 && encRatio != 0) {
        if (genderOfPid(pid, encRatio) != genderOfPid(pid0, encRatio)) return false;
      }
      return true;
    }

    bool natureOk(int pid) => !natureFromPid || goal.nature == null || pid % 25 == goal.nature;

    bool abilityOk(int pid) {
      if (abilityBit == null) return true;
      final bit = gen == 5 ? (pid >> 16) & 1 : pid & 1;
      return bit == abilityBit;
    }

    bool special(int pid) {
      final s = pk.species;
      if (gen == 3 && s == 201 && _unown3(pid) != _unown3(pid0)) return false;
      if (_bit15Line(s) && (pid & 0x8000) != (pid0 & 0x8000) && gen <= 5) return false;
      if (_wurmpleLine(s) && _wurmpleEvo(pid) != _wurmpleEvo(pid0)) return false;
      return true;
    }

    bool g5ok(int pid) {
      if (gen != 5) return true;
      if (_g5Xor(pid0, _tid0, _sid0) == 0 && _g5Xor(pid, pk.tid, pk.sid) != 0) return false;
      // Habilidad oculta: el bit de la ranura no cuenta; se conserva el de la plantilla.
      if (goal.abilitySlot == 2 && ((pid >> 16) & 1) != ((pid0 >> 16) & 1)) return false;
      return true;
    }

    if (mode == LivingDexMode.free) {
      final tid = pk.tid, sid = pk.sid;
      final tsv = (tid ^ sid) & 0xFFFF;
      // Primero con todo el objetivo; si es imposible, se relaja lo que dependa del PID.
      for (var relax = 0; relax < 4; relax++) {
        final needNature = relax < 1, needGender = relax < 2, needAbility = relax < 3;
        for (var k = 0; k < 3000000; k++) {
          final hi = rnd.nextInt(0x10000);
          final lo = shinyNow ? (hi ^ tsv ^ rnd.nextInt(8)) & 0xFFFF : rnd.nextInt(0x10000);
          final pid = (hi << 16) | lo;
          if (_isShinyPid(tid, sid, pid, 8) != shinyNow) continue;
          if (shinyNow && lo < 0x100) continue;
          if (needNature && !natureOk(pid)) continue;
          if (needGender && !genderOk(pid)) continue;
          if (needAbility && !abilityOk(pid)) continue;
          if (!special(pid) || !g5ok(pid)) continue;
          pk.pid = pid;
          out.nature = natureOk(pid);
          out.gender = genderOk(pid);
          out.ability = abilityOk(pid);
          return _afterPid(pk, gen, pid, ratio, out);
        }
      }
      return out..shiny = !wantShiny;
    }

    if (mode == LivingDexMode.method1) {
      return _method1(pk, e, goal, wantIvs, rnd, out, shinyNow, natureOk, genderOk, abilityOk, special, ratio, twoAbilities, gen);
    }

    // keep: el PID y los IV son los de la plantilla (o los de la alternativa si con este ID fuera variocolor).
    if (_isShinyPid(pk.tid, pk.sid, pk.pid, 8)) {
      final alt = e.alternateBytes;
      if (alt != null) pk.data.setRange(0, min(pk.data.length, alt.length), alt);
    }
    out.ivsKept = false;
    out.shiny = !wantShiny || pk.isShiny;
    if (wantShiny && !pk.isShiny) out.shiny = false;
    if (!wantShiny && pk.isShiny) out.shiny = false;
    out.nature = natureOk(pk.pid);
    out.gender = genderOk(pk.pid);
    out.ability = abilityOk(pk.pid);
    return _afterPid(pk, gen, pk.pid, ratio, out);
  }

  /// Género y habilidad guardados que dependen del PID (Gen 4–5 guardan el género aparte).
  static PidOutcome _afterPid(Pkm pk, int gen, int pid, int ratio, PidOutcome out) {
    _storeGender(pk, gen, pid, ratio);
    return out;
  }

  /// Gen 4–5 guardan el género aparte (bits 1–2 del byte 0x40); sale del PID como en el juego.
  static void _storeGender(Pkm pk, int gen, int pid, int ratio) {
    if (pk.format != PkFormat.pk4 && pk.format != PkFormat.pk5) return;
    final g = ratio == 255 ? 2 : genderOfPid(pid, ratio);
    pk.data[0x40] = (pk.data[0x40] & ~0x06) | ((g & 3) << 1);
  }

  static PidOutcome _method1(
    Pkm pk,
    LivingDexEntry e,
    PidGoal goal,
    List<int> wantIvs,
    Random rnd,
    PidOutcome out,
    bool shinyNow,
    bool Function(int) natureOk,
    bool Function(int) genderOk,
    bool Function(int) abilityOk,
    bool Function(int) special,
    int ratio,
    bool twoAbilities,
    int gen,
  ) {
    final tid = pk.tid, sid = pk.sid;
    int bestPid = -1, bestScore = 1 << 30;
    List<int>? bestIvs;
    var found = 0;
    // Con variocolor casi nada pasa el filtro: más intentos y se acepta el primer grupo de candidatos.
    final budget = shinyNow ? 60000000 : 6000000;
    final wantFound = shinyNow ? 6 : 400;
    for (var relax = 0; relax < 4 && bestPid < 0; relax++) {
      final needNature = relax < 1, needGender = relax < 2, needAbility = relax < 3;
      var seed = (rnd.nextInt(0x10000) << 16) | rnd.nextInt(0x10000);
      for (var k = 0; k < budget; k++) {
        seed = (seed + 1) & 0xFFFFFFFF;
        final a = _lcrng(seed);
        final lo = a >> 16;
        // Variocolor: la parte alta del PID sale de la baja (8 valores): descarta casi todo sin más tiradas.
        final b = _lcrng(a);
        final pid = (b & 0xFFFF0000) | lo;
        if (_isShinyPid(tid, sid, pid, 8) != shinyNow) continue;
        if (needNature && !natureOk(pid)) continue;
        if (needGender && !genderOk(pid)) continue;
        if (needAbility && !abilityOk(pid)) continue;
        if (!special(pid)) continue;
        final c = _lcrng(b), d = _lcrng(c);
        final iv1 = c >> 16, iv2 = d >> 16;
        final ivs = [iv1 & 31, (iv1 >> 5) & 31, (iv1 >> 10) & 31, (iv2 >> 5) & 31, (iv2 >> 10) & 31, iv2 & 31];
        var score = 0;
        for (var i = 0; i < 6; i++) {
          score += (ivs[i] - wantIvs[i]).abs();
        }
        if (score < bestScore) {
          bestScore = score;
          bestPid = pid;
          bestIvs = ivs;
          out.nature = natureOk(pid);
          out.gender = genderOk(pid);
          out.ability = abilityOk(pid);
        }
        if (++found >= wantFound) break;
      }
    }
    if (bestPid < 0) {
      out.shiny = !shinyNow ? out.shiny : false;
      return out;
    }
    pk.pid = bestPid;
    pk.setIvs(bestIvs!);
    out.ivsKept = bestScore == 0;
    final bit = bestPid & 1;
    pk.setAbilitySlot(pk.format == PkFormat.pk3 ? (bit == 1 && twoAbilities ? 1 : 0) : bit);
    _storeGender(pk, gen, bestPid, ratio);
    return out;
  }
}
