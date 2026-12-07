import 'dart:math';

import '../data/game_data.dart';
import '../edit/save_editor.dart' show TrainerData;
import '../legal/balls.dart';
import '../model/game.dart';
import '../pkm/pkm.dart';
import '../tools/showdown.dart';
import 'legalizer.dart';
import 'legalizer_model.dart';

/// Resultado de construir un set de Showdown como Pokémon legal de un juego.
class SetBuildResult {
  SetBuildResult(this.set, this.warnings, {this.draft, this.result});

  /// El set tal como se leyó.
  final ShowdownSet set;

  /// Avisos de la lectura (objeto desconocido, movimiento inexistente, habilidad que no es de la especie…).
  final List<ShowdownWarning> warnings;

  /// Borrador de [Showdown.toPkm] (null si la especie no se reconoció).
  final Pkm? draft;

  /// Resultado del legalizador (null si la especie no se reconoció).
  final LegalizeResult? result;

  /// Pokémon legal con todo lo que pedía el set.
  Pkm? get pokemon => result?.pokemon;

  bool get ok => pokemon != null;

  /// Por qué no sale tal cual (vacío si sale).
  Set<LzBlock> get blocks =>
      result?.blocks ??
      (warnings.any((w) => w.code == ShowdownWarningCode.speciesNotInGame) ? {LzBlock.notInGame} : const <LzBlock>{});

  /// Opciones legales cuando el set, tal cual, no se puede (la primera es la más cercana).
  List<LzAlternative> get alternatives => result?.alternatives ?? const [];

  /// El set es imposible en este juego (la especie no existe, no hay encuentro…).
  bool get impossible => !ok && alternatives.isEmpty;
}

/// Construye Pokémon legales a partir de sets de Showdown para el juego de un save.
///
/// Usa el texto de Showdown ya existente ([Showdown]) para leer el set y el legalizador ([Legalizer])
/// para encontrar un encuentro real donde el Pokémon sea legal con todo lo que pide. Nada se cambia
/// en silencio: si el set no es posible tal cual, se devuelven alternativas ya comprobadas.
abstract final class SetBuilder {
  /// Lee [text] (uno o varios sets, o un equipo) y construye cada uno.
  static List<SetBuildResult> buildAll(String text, GameVersion game, TrainerData trainer,
      {int? versionId, int language = 2, DataLanguage lang = DataLanguage.es, Random? random, DateTime? today}) {
    final rnd = random ?? Random();
    return [
      for (final s in Showdown.parse(text))
        build(s, game, trainer, versionId: versionId, language: language, lang: lang, random: rnd, today: today),
    ];
  }

  /// Construye [set] para [game] con el entrenador [trainer].
  static SetBuildResult build(ShowdownSet set, GameVersion game, TrainerData trainer,
      {int? versionId, int language = 2, DataLanguage lang = DataLanguage.es, Random? random, DateTime? today}) {
    final rnd = random ?? Random();
    final imp = Showdown.toPkm(set, game, trainer, versionId: versionId, random: rnd, lang: lang);
    final warnings = [
      for (final w in imp.warnings)
        // El legalizador decide qué es legal; estos dos avisos del borrador sobran.
        if (w.code != ShowdownWarningCode.legality && w.code != ShowdownWarningCode.moveNotLearnable) w,
    ];
    final draft = imp.pkm;
    if (draft == null || !Legalizer.supports(game)) {
      return SetBuildResult(set, warnings,
          draft: draft, result: draft == null ? null : LegalizeResult(original: draft, blocks: {LzBlock.notInGame}));
    }
    final resolved = Showdown.resolveSpecies(set.speciesText, game);
    final gender = (set.gender == 'F' || (resolved?.female ?? false)) ? 1 : (set.gender == 'M' ? 0 : null);
    final f = draft.format;
    final w = LzWanted(
      species: draft.species,
      form: draft.form,
      level: draft.level,
      nature: f.generation >= 3 ? draft.nature : 0,
      shiny: set.shiny,
      gender: gender,
      abilitySlot: set.ability != null && f.generation >= 3 ? draft.abilitySlot : null,
      moves: [for (final m in draft.moves) if (m != 0) m],
      item: f.generation >= 2 ? draft.heldItem : 0,
      evs: draft.evs,
      ivs: draft.ivs,
      nickname: draft.isNicknamed ? draft.nickname : null,
      ball: _ball(set.ball, game),
      teraType: f.hasTeraType ? draft.teraType : null,
    );
    final res = Legalizer.create(w, game, trainer, versionId: versionId, language: language, lang: lang, random: rnd, today: today);
    // Lo que el borrador sabe y el legalizador no: teratipo, Gigamax.
    final tera = set.teraType != null ? Showdown.typeId(set.teraType!) : null;
    void extras(Pkm? pk) {
      if (pk == null) return;
      if (tera != null && pk.format.hasTeraType) {
        pk.teraType = tera;
        pk.refreshChecksum();
      }
      if (set.gigantamax && game == GameVersion.swordShield) {
        pk.canGigantamax = true;
        pk.refreshChecksum();
      }
    }

    extras(res.pokemon);
    for (final a in res.alternatives) {
      extras(a.pokemon);
    }
    return SetBuildResult(set, warnings, draft: draft, result: res);
  }

  /// Poké Ball con ese nombre en inglés (null si no se pidió o no existe en el juego).
  static int? _ball(String? name, GameVersion game) {
    if (name == null || name.isEmpty) return null;
    final n = Showdown.norm(name);
    for (final b in BallTables.forGame(game)) {
      if (Showdown.norm(BallTables.name(b, DataLanguage.en)) == n) return b;
    }
    return null;
  }
}
