import '../pkm/pkm.dart';

/// Lo que el usuario eligió de un Pokémon y el legalizador intenta conservar.
enum LzTrait { species, shiny, nature, gender, ability, moves, item, evs, ivs, nickname, level }

/// De dónde sale el Pokémon que construye el legalizador.
enum LzSource { egg, wild, staticEncounter, gift, trade, event }

/// Campo que cambia entre el Pokémon original y el legalizado (para la pantalla «Cambia»).
enum LzField {
  location,
  metLevel,
  level,
  ball,
  origin,
  pid,
  ivs,
  evs,
  date,
  eggLocation,
  relearn,
  ability,
  friendship,
  ribbons,
  moves,
  item,
  nature,
  gender,
  shiny,
  nickname,
  other,
}

/// Un cambio concreto: valor antes y después ya como texto (nombres en el idioma pedido).
class LzChange {
  const LzChange(this.field, this.before, this.after, {this.detail});
  final LzField field;
  final String before;
  final String after;

  /// Texto extra (p. ej. «nuevo, mismo variocolor y naturaleza» en el PID).
  final String? detail;

  @override
  String toString() => '$field: $before → $after';
}

/// Qué clase de alternativa es (cuando no se puede conservar todo).
enum LzAlternativeKind {
  /// Otro encuentro (p. ej. que venga de un huevo) que permite mantener lo elegido.
  otherEncounter,

  /// Cambiar uno o más movimientos por otros legales.
  replaceMoves,

  /// Quitar el variocolor.
  dropShiny,

  /// Cambiar la naturaleza.
  changeNature,

  /// Cambiar la habilidad.
  changeAbility,

  /// Cambiar el género.
  changeGender,

  /// Quitar el objeto.
  dropItem,
}

/// Por qué no hay forma legal con todo lo elegido.
enum LzBlock { moves, shiny, nature, gender, ability, item, level, species, notInGame, noEncounter }

/// Una alternativa ya construida y comprobada (legal), con lo que sacrifica.
class LzAlternative {
  const LzAlternative({
    required this.kind,
    required this.pokemon,
    required this.source,
    required this.changes,
    this.movesOut = const [],
    this.movesIn = const [],
    this.sacrificed = const {},
    this.location = 0,
    this.encounterLevel = 0,
  });

  final LzAlternativeKind kind;
  final Pkm pokemon;
  final LzSource source;
  final List<LzChange> changes;

  /// Movimientos que se quitan y los que entran en su lugar (alternativa [LzAlternativeKind.replaceMoves]).
  final List<int> movesOut;
  final List<int> movesIn;
  final Set<LzTrait> sacrificed;
  final int location;
  final int encounterLevel;
}

/// Encuentro con el que se construyó un Pokémon (para mostrar su origen).
class LzEncounter {
  const LzEncounter({required this.source, required this.species, required this.location, required this.level, required this.version, this.eventTitle});
  final LzSource source;
  final int species;
  final int location;
  final int level;
  final int version;
  final String? eventTitle;
}

/// Resultado de legalizar un Pokémon (o de crearlo desde un set).
class LegalizeResult {
  LegalizeResult({
    required this.original,
    this.pokemon,
    this.encounter,
    this.kept = const {},
    this.changes = const [],
    this.alternatives = const [],
    this.blocks = const {},
    this.blockedMoves = const [],
    this.notes = const [],
    this.alreadyLegal = false,
  });

  /// El Pokémon que entró (sin tocar).
  final Pkm original;

  /// El Pokémon legalizado; null si hay que sacrificar algo que eligió el usuario.
  final Pkm? pokemon;
  final LzEncounter? encounter;

  /// Lo que se mantuvo.
  final Set<LzTrait> kept;

  /// Lo que cambió respecto al original.
  final List<LzChange> changes;

  /// Si [pokemon] es null: opciones ya legales (cada una dice qué sacrifica).
  final List<LzAlternative> alternatives;

  /// Por qué no se pudo conservar todo.
  final Set<LzBlock> blocks;

  /// Movimientos que bloquean la legalidad (con [LzBlock.moves]).
  final List<int> blockedMoves;

  /// Avisos informativos.
  final List<String> notes;

  /// El Pokémon ya era legal para el validador: no se hizo nada.
  final bool alreadyLegal;

  bool get ok => pokemon != null;
}
