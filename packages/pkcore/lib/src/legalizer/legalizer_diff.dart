import '../data/game_data.dart';
import '../legal/balls.dart';
import '../legal/encounters.dart';
import '../legal/legality.dart' show OriginGames;
import '../legal/origin.dart';
import '../model/game.dart';
import '../pkm/pk_format.dart';
import '../pkm/pkm.dart';
import 'legalizer_model.dart';

/// Diferencias entre dos Pokémon, ya como texto (pantalla «Cambia» del legalizador).
abstract final class LzDiff {
  /// Dónde se recogió el huevo, en el idioma pedido (el nombre real del lugar de la generación).
  static String eggPlace(Pkm p, DataLanguage lang) => EncounterTables.locationName(p.version, p.eggLocation, lang);

  /// Frase natural del origen de un huevo: «Huevo de la Guardería», «Huevo de un intercambio», «Huevo de un picnic»…
  static String eggOrigin(Pkm p, DataLanguage lang) {
    final es = lang == DataLanguage.es;
    final loc = p.eggLocation;
    if (loc <= 0) return es ? 'Huevo' : 'Egg';
    final gen = p.format.generation;
    if (loc == 2000 || (gen >= 5 && (loc == 60002 || loc == 60010))) return es ? 'Huevo de la Guardería' : 'Day Care egg';
    if (gen == 9 && loc == 30023) return es ? 'Huevo de un picnic' : 'Picnic egg';
    if (loc == 2001 || loc == 2002 || loc == 30001 || loc == 30002 || loc == 30003) {
      return es ? 'Huevo de un intercambio' : 'Egg from a link trade';
    }
    final place = eggPlace(p, lang);
    return es ? 'Huevo de $place' : 'Egg from $place';
  }

  static List<LzChange> between(Pkm a, Pkm b, GameVersion game, DataLanguage lang) {
    final es = lang == DataLanguage.es;
    final out = <LzChange>[];
    final f = a.format;
    final gen = f.generation;
    final table = GameDataTable.forGame(game);
    if (gen >= 3 && !f.isGameBoy) {
      String place(Pkm p) {
        if (p.isEgg) return es ? 'Huevo' : 'Egg';
        // Eclosionado: lo que cuenta es dónde se recogió el huevo (la guardería), no dónde nació.
        if (p.hatchedFromEgg && p.eggLocation > 0) {
          return eggOrigin(p, lang);
        }
        return EncounterTables.locationName(p.version, p.metLocation, lang);
      }

      if (a.metLocation != b.metLocation || a.version != b.version || a.isEgg != b.isEgg || a.eggLocation != b.eggLocation) {
        out.add(LzChange(LzField.location, place(a), place(b)));
      }
      if (a.metLevel != b.metLevel) out.add(LzChange(LzField.metLevel, '${a.metLevel}', b.metLevel == 0 ? '—' : '${b.metLevel}'));
      if (a.version != b.version) {
        out.add(LzChange(LzField.origin, OriginGames.name(a.version, lang), OriginGames.name(b.version, lang)));
      }
      if (a.ball != b.ball) out.add(LzChange(LzField.ball, BallTables.name(a.ball, lang), BallTables.name(b.ball, lang)));
    }
    if (a.level != b.level) out.add(LzChange(LzField.level, '${a.level}', '${b.level}'));
    if (!f.isGameBoy && a.pid != b.pid) {
      out.add(LzChange(LzField.pid, '', '', detail: es ? 'nuevo' : 'new'));
    }
    if (!_same(a.ivs, b.ivs)) out.add(LzChange(LzField.ivs, a.ivs.join('/'), b.ivs.join('/')));
    if (!_same(a.evs, b.evs)) out.add(LzChange(LzField.evs, a.evs.join('/'), b.evs.join('/')));
    if (gen >= 3 && a.nature != b.nature) {
      out.add(LzChange(LzField.nature, GameStrings.nature(a.nature, lang), GameStrings.nature(b.nature, lang)));
    }
    if (gen >= 3 && a.ability != b.ability) {
      out.add(LzChange(LzField.ability, GameStrings.ability(a.ability, lang), GameStrings.ability(b.ability, lang)));
    }
    if (a.isShiny != b.isShiny) out.add(LzChange(LzField.shiny, a.isShiny ? '★' : '—', b.isShiny ? '★' : '—'));
    if (f != PkFormat.pk1 && a.heldItem != b.heldItem) {
      out.add(LzChange(LzField.item, a.heldItem == 0 ? '—' : GameStrings.itemFor(a.heldItem, game, lang),
          b.heldItem == 0 ? '—' : GameStrings.itemFor(b.heldItem, game, lang)));
    }
    if (a.hasDates && b.hasDates && a.metDate != b.metDate) out.add(LzChange(LzField.date, _d(a.metDate), _d(b.metDate)));
    if (!_same(a.moves, b.moves)) {
      String names(Pkm p) => [for (final m in p.moves) if (m != 0) GameStrings.move(m, lang)].join(', ');
      out.add(LzChange(LzField.moves, names(a), names(b)));
    }
    if (f.hasRelearnMoves(table) && !_same(a.relearnMoves, b.relearnMoves)) {
      out.add(LzChange(LzField.relearn, '', '', detail: es ? 'recordables ajustados' : 'relearn moves adjusted'));
    }
    if (f.hasAwakeningValues && !_same(a.avs, b.avs)) out.add(LzChange(LzField.other, a.avs.join('/'), b.avs.join('/'), detail: 'AV'));
    return out;
  }

  static String _d(DateTime? d) => d == null ? '—' : '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static bool _same(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

extension on PkFormat {
  bool hasRelearnMoves(GameDataTable t) => generation >= 6;
}
