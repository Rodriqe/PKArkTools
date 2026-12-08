import '../data/species_convert.dart';
import '../edit/save_editor.dart';
import '../model/game.dart';
import '../strings/string_codec.dart';
import '../util/bytes.dart';

/// Un Pokémon del equipo campeón.
class HofMember {
  const HofMember({
    required this.species,
    this.form = 0,
    required this.level,
    this.nickname = '',
    this.shiny = false,
    this.tid = 0,
    this.sid = 0,
    this.pid = 0,
    this.otName,
    this.gender,
    this.heldItem = 0,
    this.moves = const [],
  });
  final int species, form, level;
  final String nickname;
  final bool shiny;
  final int tid, sid, pid;

  /// Entrenador original, si el juego lo guarda en el Salón de la Fama (Gen 6).
  final String? otName;

  /// 0 macho, 1 hembra, 2 sin género; null si el juego no lo guarda.
  final int? gender;
  final int heldItem;
  final List<int> moves;
}

/// Un equipo que entró en el Salón de la Fama.
class HofEntry {
  const HofEntry({required this.number, this.date, this.clears, required this.team});

  /// Orden en el archivo (1 = el primero guardado).
  final int number;

  /// Fecha del campeonato; null si el juego no la guarda (Gen 3).
  final DateTime? date;

  /// Veces que se había completado la Liga (Gen 6).
  final int? clears;
  final List<HofMember> team;
}

/// Salón de la Fama de un save (solo lectura): los equipos campeones.
///
/// Se lee de los juegos donde el formato está documentado por PKHeX: Gen 3 (Rubí/Zafiro/Esmeralda y Rojo Fuego/Verde Hoja:
/// hasta 50 equipos, sin fecha ni nombre de entrenador) y Gen 6 (X/Y y Rubí Omega/Zafiro Alfa: el primer campeonato y
/// los 15 últimos, con fecha y entrenador). Gen 4, 5, 7, 8 y 9 no se leen: no hay una fuente fiable del formato.
abstract final class HallOfFame {
  /// `true` si el juego de [game] se lee.
  static bool supports(GameVersion game) => switch (game) {
        GameVersion.rubySapphire ||
        GameVersion.emerald ||
        GameVersion.fireRedLeafGreen ||
        GameVersion.xy ||
        GameVersion.omegaRubyAlphaSapphire =>
          true,
        _ => false,
      };

  /// Los equipos del save (el más antiguo primero). Vacío si no hay ninguno o el juego no se lee.
  static List<HofEntry> read(SaveEditor ed) {
    final block = ed.hallOfFameBlock;
    if (block == null) return const [];
    return switch (ed.game.generation) {
      3 => _read3(block),
      6 => _read6(block),
      _ => const [],
    };
  }

  static const _entry3 = 6 * 0x14;

  static List<HofEntry> _read3(HallOfFameBlock b) {
    final d = b.data;
    final out = <HofEntry>[];
    for (var e = 0; e < 50 && (e + 1) * _entry3 <= d.length; e++) {
      final team = <HofMember>[];
      for (var i = 0; i < 6; i++) {
        final o = e * _entry3 + i * 0x14;
        final specLevel = d.u16le(o + 8);
        final species = SpeciesConvert.nationalFromGen3(specLevel & 0x1FF);
        if (species == 0) continue;
        final tid = d.u16le(o), sid = d.u16le(o + 2), pid = d.u32le(o + 4);
        team.add(HofMember(
          species: species,
          form: species == 201 ? _unownForm(pid) : 0,
          level: specLevel >> 9,
          nickname: StringCodec.decodeG3(d, o + 10, 10, japanese: b.japanese),
          shiny: ((tid ^ sid ^ (pid >> 16) ^ (pid & 0xFFFF)) & 0xFFFF) < 8,
          tid: tid,
          sid: sid,
          pid: pid,
        ));
      }
      if (team.isEmpty) break; // los equipos se guardan seguidos: el primero vacío termina la lista
      out.add(HofEntry(number: e + 1, team: team));
    }
    return out;
  }

  static int _unownForm(int pid) =>
      ((((pid >> 24) & 3) << 6) | (((pid >> 16) & 3) << 4) | (((pid >> 8) & 3) << 2) | (pid & 3)) % 28;

  static const _poke6 = 0x48, _entry6 = 6 * _poke6 + 4;

  static List<HofEntry> _read6(HallOfFameBlock b) {
    final d = b.data;
    final out = <HofEntry>[];
    for (var e = 0; e < 16 && (e + 1) * _entry6 <= d.length; e++) {
      final base = e * _entry6;
      final index = d.u32le(base + 6 * _poke6);
      if ((index >> 31) != 1) continue; // sin datos
      final team = <HofMember>[];
      for (var i = 0; i < 6; i++) {
        final o = base + i * _poke6;
        final species = d.u16le(o);
        if (species == 0) continue;
        final pack = d.u32le(o + 0x14);
        team.add(HofMember(
          species: species,
          form: pack & 0x1F,
          level: (pack >> 7) & 0x7F,
          gender: (pack >> 5) & 3,
          shiny: ((pack >> 14) & 1) == 1,
          nickname: StringCodec.decodeUtf16(d, o + 0x18, 24),
          otName: StringCodec.decodeUtf16(d, o + 0x30, 24),
          tid: d.u16le(o + 0x10),
          sid: d.u16le(o + 0x12),
          pid: d.u32le(o + 0x0C),
          heldItem: d.u16le(o + 2),
          moves: [for (var m = 0; m < 4; m++) d.u16le(o + 4 + m * 2)],
        ));
      }
      if (team.isEmpty) continue;
      final year = (index >> 14) & 0xFF, month = (index >> 22) & 0xF, day = (index >> 26) & 0x1F;
      DateTime? date;
      if (month >= 1 && month <= 12 && day >= 1 && day <= 31) date = DateTime(2000 + year, month, day);
      out.add(HofEntry(number: out.length + 1, date: date, clears: index & 0x3FFF, team: team));
    }
    return out;
  }
}
