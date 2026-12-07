import 'package:flutter/widgets.dart';
import 'package:pkcore/pkcore.dart';

import '../../l10n/app_localizations.dart';
import '../common/format.dart';
import '../editor/pickers.dart' show GameTextX;

/// Etiqueta de un campo de «Cambia».
String lzFieldLabel(AppLocalizations l10n, LzField f) => switch (f) {
  LzField.location => l10n.lzFLocation,
  LzField.metLevel => l10n.lzFMetLevel,
  LzField.level => l10n.lzFLevel,
  LzField.ball => l10n.lzFBall,
  LzField.origin => l10n.lzFOrigin,
  LzField.pid => l10n.lzFPid,
  LzField.ivs => l10n.lzFIvs,
  LzField.evs => l10n.lzFEvs,
  LzField.date => l10n.lzFDate,
  LzField.relearn => l10n.lzFRelearn,
  LzField.ability => l10n.lzFAbility,
  LzField.nature => l10n.lzFNature,
  LzField.gender => l10n.lzFGender,
  LzField.shiny => l10n.lzFShiny,
  LzField.item => l10n.lzFItem,
  LzField.moves => l10n.lzFMoves,
  LzField.eggLocation ||
  LzField.friendship ||
  LzField.ribbons ||
  LzField.nickname ||
  LzField.other => l10n.lzFOther,
};

/// Etiqueta de «Se mantiene».
String lzTraitLabel(AppLocalizations l10n, LzTrait t) => switch (t) {
  LzTrait.species => l10n.lzSpecies,
  LzTrait.shiny => l10n.lzShiny,
  LzTrait.nature => l10n.lzNature,
  LzTrait.moves => l10n.lzMoves,
  LzTrait.item => l10n.lzItem,
  LzTrait.evs => l10n.lzEvs,
  LzTrait.ivs => l10n.lzIvs,
  LzTrait.nickname => l10n.lzNickname,
  LzTrait.ability => l10n.lzAbility,
  LzTrait.gender => l10n.lzGender,
  LzTrait.level => l10n.lzFLevel,
};

/// `true` si la etiqueta tiene sentido para ese Pokémon (sin objeto no hay «Objeto» que mantener).
bool lzTraitShown(LzTrait t, Pkm pk) => switch (t) {
  LzTrait.item => pk.format != PkFormat.pk1 && pk.heldItem != 0,
  LzTrait.evs => pk.evs.any((v) => v != 0),
  LzTrait.nickname => pk.isNicknamed,
  LzTrait.nature || LzTrait.ability => pk.format.generation >= 3,
  LzTrait.gender || LzTrait.level => false,
  LzTrait.ivs => false,
  _ => true,
};

/// Texto de la fila del PID: nuevo, y qué se conserva de él.
String lzPidText(AppLocalizations l10n, Set<LzTrait> kept) {
  final s = kept.contains(LzTrait.shiny), n = kept.contains(LzTrait.nature);
  if (s && n) return l10n.lzPidNewSame;
  if (s) return l10n.lzPidNewShiny;
  if (n) return l10n.lzPidNewNature;
  return l10n.lzPidNew;
}

String _moveNames(BuildContext context, Iterable<int> moves) =>
    [for (final m in moves) GameStrings.move(m, context.dataLang)].join(', ');

/// Por qué no hay forma legal de conservar todo lo que se eligió, en palabras llanas.
String lzWhy(
  BuildContext context,
  Set<LzBlock> blocks,
  List<int> blockedMoves,
  String species,
  GameVersion game,
  int? versionId,
) {
  final l10n = context.l10n;
  final game0 = gameTitle(context, game, versionId);
  final parts = <String>[];
  for (final b in blocks) {
    parts.add(switch (b) {
      LzBlock.notInGame => l10n.lzWhyNotInGame(game0, species),
      LzBlock.noEncounter => l10n.lzWhyNoEncounter(game0, species),
      LzBlock.moves => l10n.lzWhyMoves(
        game0,
        _moveNames(context, blockedMoves),
      ),
      LzBlock.shiny => l10n.lzWhyShiny(game0, species),
      LzBlock.nature => l10n.lzWhyNature(game0, species),
      LzBlock.ability => l10n.lzWhyAbility(game0, species),
      LzBlock.gender => l10n.lzWhyGender(game0, species),
      LzBlock.item => l10n.lzWhyItem(game0),
      LzBlock.level || LzBlock.species => l10n.lzWhyOther,
    });
  }
  return parts.isEmpty ? l10n.lzWhyOther : parts.join(' ');
}

/// Título de una alternativa: lo que se cambia, en una frase.
String lzAltTitle(
  BuildContext context,
  LzAlternative a,
  Pkm original,
  GameVersion game,
) {
  final l10n = context.l10n;
  final lang = context.dataLang;
  final parts = <String>[];
  for (final t in const [
    LzTrait.moves,
    LzTrait.shiny,
    LzTrait.ability,
    LzTrait.nature,
    LzTrait.gender,
    LzTrait.item,
  ]) {
    if (!a.sacrificed.contains(t)) continue;
    switch (t) {
      case LzTrait.moves:
        final out = _moveNames(context, a.movesOut);
        // Los que entran son los que sustituyen a cada uno (si no hay sustituto, solo se quita).
        final inn = _moveNames(context, a.movesIn);
        parts.add(
          a.movesIn.isEmpty
              ? l10n.lzAltMovesDrop(out)
              : l10n.lzAltMoves(inn, out),
        );
      case LzTrait.shiny:
        parts.add(l10n.lzAltShiny);
      case LzTrait.ability:
        parts.add(
          l10n.lzAltAbility(GameStrings.ability(a.pokemon.ability, lang)),
        );
      case LzTrait.nature:
        parts.add(l10n.lzAltNature(GameStrings.nature(a.pokemon.nature, lang)));
      case LzTrait.gender:
        parts.add(l10n.lzAltGender);
      case LzTrait.item:
        parts.add(l10n.lzAltItem);
      default:
    }
  }
  if (parts.isEmpty) {
    return a.source == LzSource.egg ? l10n.lzAltEgg : l10n.lzAltOther;
  }
  final text = parts.length == 1
      ? parts.first
      : (parts.length == 2
            ? l10n.lzAltCombo(parts[0], parts[1])
            : parts.join(', '));
  return text;
}

/// Origen de un Pokémon creado: «Gastly en Torre Perdida», «Huevo · Guardería»…
String lzOriginText(
  BuildContext context,
  Pkm pk,
  LzEncounter? enc,
  GameVersion game,
) {
  final l10n = context.l10n;
  if (pk.format.isGameBoy || enc == null) return '';
  final place = EncounterTables.locationName(
    pk.version,
    enc.location,
    context.dataLang,
  );
  switch (enc.source) {
    case LzSource.egg:
      final egg = pk.eggLocation > 0 ? LzDiff.eggPlace(pk, context.dataLang) : place;
      return l10n.lzOriginEgg(egg);
    case LzSource.event:
      return l10n.lzOriginEvent(enc.eventTitle ?? place);
    default:
      final sp = pokemonName(context, enc.species, 0, game);
      return l10n.lzOriginWild(place, sp);
  }
}
