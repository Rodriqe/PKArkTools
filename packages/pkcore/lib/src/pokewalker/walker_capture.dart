import 'dart:math';
import 'dart:typed_data';

import '../data/game_data.dart';
import '../data/species.dart';
import '../legal/origin.dart';
import '../model/game.dart';
import '../pkm/pk_format.dart';
import '../pkm/pkm.dart';
import '../util/bytes.dart';
import 'walker_data.dart';

/// Identidad del entrenador del save HGSS que recibe lo capturado.
class WalkerTrainer {
  const WalkerTrainer({
    required this.name,
    required this.tid,
    required this.sid,
    required this.gender,
    required this.language,
    required this.version,
  });

  final String name;
  final int tid, sid;

  /// 0 chico, 1 chica.
  final int gender;

  /// Id de idioma de PKHeX (1 JA, 2 EN, 3 FR, 4 IT, 5 DE, 7 ES, 8 KO).
  final int language;

  /// Versión de origen de PKHeX: 7 HeartGold, 8 SoulSilver.
  final int version;

  Map<String, Object?> toJson() =>
      {'name': name, 'tid': tid, 'sid': sid, 'gender': gender, 'language': language, 'version': version};

  factory WalkerTrainer.fromJson(Map<String, Object?> j) => WalkerTrainer(
        name: j['name'] as String,
        tid: j['tid'] as int,
        sid: j['sid'] as int,
        gender: j['gender'] as int,
        language: j['language'] as int,
        version: j['version'] as int,
      );
}

/// Generador de la RNG lineal de Gen 4 (`LCRNG` de PKHeX).
class Lcrng {
  Lcrng(this.seed);
  int seed;

  int next() => seed = (seed * 0x41C64E6D + 0x6073) & 0xFFFFFFFF;

  /// 15 bits altos del siguiente valor (`LCRNG.Next15`).
  int next15() => (next() >> 16) & 0x7FFF;
}

/// Crea los Pokémon que el Pokéwalker trae de vuelta, exactamente como los genera el juego al
/// recibirlos (PKHeX `EncounterStatic4Pokewalker.ConvertToPKM`): Poké Ball, lugar «Pokéwalker»
/// (233), nivel y movimientos de la ruta, amistad base, OT/TID/SID del save, PID que nunca es
/// variocolor (`PokewalkerRNG.GetPID`) y PS generados como el Pokéwalker (dos `rand()` desde una
/// semilla de la hora, sin «Stroll»).
abstract final class WalkerCapture {
  /// Lugar de encuentro «Pokéwalker» de HGSS.
  static const metLocation = 233;

  /// Poké Ball.
  static const ball = 4;

  /// PID del Pokéwalker (`PokewalkerRNG.GetPID`).
  static int pid(int tid, int sid, int nature, int gender, int genderRatio) {
    if (nature >= 24) nature = 0;
    var p = ((((tid ^ sid) & 0xFFFF) >> 8) ^ 0xFF) << 24;
    p = (p + nature - (p % 25)) & 0xFFFFFFFF;
    if (genderRatio == 0 || genderRatio >= 0xFE) return p; // un solo género o sin género
    final pidGender = (p & 0xFF) < genderRatio ? 1 : 0;
    if (gender == pidGender) return p;
    if (gender == 0) {
      p += (((genderRatio - (p & 0xFF)) ~/ 25) + 1) * 25;
      if ((nature & 1) != (p & 1)) p += 25;
    } else {
      p -= ((((p & 0xFF) - genderRatio) ~/ 25) + 1) * 25;
      if ((nature & 1) != (p & 1)) p -= 25;
    }
    return p & 0xFFFFFFFF;
  }

  /// ¿El PID [p] tiene esa naturaleza y ese género? (el ajuste de `PokewalkerRNG.GetPID` puede desbordar el byte bajo
  /// en las proporciones de género más extremas; el juego no genera esos PID).
  static bool pidFits(int p, int nature, int gender, int genderRatio) {
    if (p % 25 != nature) return false;
    if (genderRatio == 0 || genderRatio >= 0xFE) return true;
    return ((p & 0xFF) < genderRatio ? 1 : 0) == gender;
  }

  static int _pickPid(WalkerTrainer t, int gender, int ratio, Random random) {
    final start = random.nextInt(24); // PKHeX: la naturaleza 24 se trata como 0
    for (var i = 0; i < 24; i++) {
      final nature = (start + i) % 24;
      final p = pid(t.tid, t.sid, nature, gender, ratio);
      if (pidFits(p, nature, gender, ratio)) return p;
    }
    throw StateError('Sin PID válido para TID ${t.tid} SID ${t.sid}');
  }

  /// Semilla «sin Stroll» del Pokéwalker (`PokewalkerRNG.GetSeedNoStroll`).
  static int seedNoStroll(DateTime now) =>
      ((((now.month * now.day) + now.minute + now.second) & 0xFF) << 24) | (now.hour << 16) | (now.year % 100);

  /// PS de un Pokémon del Pokéwalker (u32 de PK4: PS, Atq, Def, Vel, AtE, DfE de 5 bits cada uno).
  static int iv32(int seed) {
    final r = Lcrng(seed);
    final lo = r.next15();
    final hi = r.next15();
    return (hi << 15) | lo;
  }

  /// Crea el Pokémon de [slot] para [trainer] (formato PK4, tamaño de equipo; en una caja solo se guardan 136 bytes).
  static Pkm create(WalkerSlot slot, WalkerTrainer trainer, {required DateTime now, required Random random}) {
    final pk = Pkm.fromDecrypted(PkFormat.pk4, Uint8List(PkFormat.pk4.partySize));
    final personal = GameDataTable.forGame(GameVersion.heartGoldSoulSilver).entry(slot.species, 0)!;
    pk.dataGame = GameVersion.heartGoldSoulSilver;
    pk.species = slot.species;
    pk.tid = trainer.tid;
    pk.sid = trainer.sid;
    pk.otName = trainer.name;
    pk.otGender = trainer.gender;
    pk.language = trainer.language;
    pk.version = trainer.version;
    pk.ball = ball;
    pk.data[0x86] = ball; // un Pokémon creado en HGSS guarda también la Ball en el campo de HGSS
    pk.metLocation = metLocation;
    pk.metLevel = slot.level;
    pk.metDate = DateTime(now.year, now.month, now.day);
    pk.friendship = slot.baseFriendship;

    // PID: naturaleza al azar, género fijo de la ruta.
    final p = _pickPid(trainer, slot.gender, personal.genderRatio, random);
    pk.data.setU32le(0, p);
    pk.data[0x40] = (pk.data[0x40] & ~0x06) | ((slot.gender & 3) << 1);
    pk.setAbilitySlot(p & 1);
    pk.data.setU32le(0x38, iv32(seedNoStroll(now)));

    pk.exp = Species.expForLevel(slot.species, slot.level);
    _setMoves(pk, slot);
    pk.setDefaultNickname();
    pk.refreshPartyStats();
    pk.refreshChecksum();
    return pk;
  }

  /// Movimientos de la ruta con sus PP. Con menos de 4 movimientos, los huecos quedan vacíos; en los
  /// dos casos con el cuarto hueco vacío que PKHeX da por «con PP de nivel» (Pikachu nv. 10 y Geodude
  /// nv. 8, ranuras con un movimiento menos que el juego da al subir de nivel) conserva 20 PP, como el original.
  static void _setMoves(Pkm pk, WalkerSlot slot) {
    for (var i = 0; i < 4; i++) {
      final m = slot.moves[i];
      pk.setMove(i, m);
      pk.setPpUps(i, 0);
      pk.setPp(i, m == 0 ? 0 : MoveData.basePp(m, '4'));
    }
    final glitched = (slot.species == 25 && slot.level == 10) || (slot.species == 74 && slot.level == 8);
    if (glitched && slot.moves[3] == 0) pk.setPp(3, 20);
  }
}
