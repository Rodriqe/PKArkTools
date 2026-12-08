import 'dart:math';
import 'dart:typed_data';

import '../data/forms.dart';
import '../data/game_data.dart';
import '../edit/save_editor.dart' show TrainerData;
import '../legalizer/legalizer.dart';
import '../legalizer/legalizer_model.dart';
import '../legalizer/move_rules.dart';
import '../legal/origin.dart';
import '../data/species.dart';
import '../model/game.dart';
import '../pkm/pk_format.dart';
import '../pkm/pkm.dart';

/// Por qué dos Pokémon no pueden tener un huevo (o no se puede generar).
enum EggBlock {
  /// El juego no tiene guardería o el generador no es fiable para él (se admiten Gen 3–7).
  unsupportedGame,

  /// Uno de los dos es un huevo o no es un Pokémon de ese juego.
  invalidParent,

  /// Grupo huevo «Desconocido» (legendarios, bebés, Pokémon que no se crían).
  undiscovered,

  /// Ditto con Ditto.
  twoDitto,

  /// Dos del mismo sexo, o dos sin sexo.
  sameGender,

  /// Un Pokémon sin sexo solo puede criar con Ditto.
  genderless,

  /// No comparten grupo huevo.
  noCommonGroup,

  /// Especie con una cría especial que no se genera (Manaphy/Phione…).
  specialSpecies,

  /// Su cadena tiene un bebé que exige incienso (Azurill, Munchlax, Happiny…): sin el incienso en un padre la cría sale de
  /// otra especie con reglas de movimientos que PKHeX comprueba aparte; se pide el incienso y sale el bebé.
  needsIncense,

  /// No hay un encuentro de huevo de esa especie en este juego.
  noEncounter,

  /// Hay huevo, pero no se pudo conservar la naturaleza/habilidad que heredan los padres y seguir siendo legal.
  inheritance,
}

/// Quién decide la especie de la cría y qué especie sale.
class EggParents {
  const EggParents({required this.block, this.species = 0, this.form = 0, this.motherIndex = 0});
  final EggBlock? block;

  /// Especie y forma de la cría (la fase más baja de la madre; con incienso, la cría).
  final int species, form;

  /// Padre que decide la especie: 0 = el primero, 1 = el segundo.
  final int motherIndex;

  bool get ok => block == null;
}

/// De dónde sale cada rasgo de la cría (lo que se muestra como «heredó…»).
class EggInheritance {
  const EggInheritance({
    required this.natureFrom,
    required this.ivFrom,
    required this.ivCount,
    required this.eggMove,
    required this.ballFrom,
    required this.abilityFrom,
  });

  /// Padre que pasó la naturaleza (Piedra Eterna): 0/1; null = al azar.
  final int? natureFrom;

  /// Para cada stat (orden API): 0/1 si lo heredó de ese padre; null si es al azar.
  final List<int?> ivFrom;
  final int ivCount;

  /// Movimiento huevo heredado (0 = ninguno).
  final int eggMove;

  /// Padre del que viene la Ball (Gen 6+); null = Poké Ball normal.
  final int? ballFrom;

  /// Padre del que viene la habilidad (Gen 5+: la oculta la hereda la madre); null = al azar.
  final int? abilityFrom;
}

/// Un huevo ya construido.
class EggOutcome {
  EggOutcome({required this.egg, required this.hatched, required this.inheritance, required this.parents});

  /// El huevo tal como lo da la guardería (sin eclosionar).
  final Pkm egg;

  /// El mismo Pokémon recién eclosionado (nivel 1 o 5), legal: «Eclosionar ahora».
  final Pkm hatched;
  final EggInheritance inheritance;
  final EggParents parents;
}

/// Resultado de [EggMaker.make]: un huevo o la razón por la que no sale.
class EggMakeResult {
  const EggMakeResult({this.outcome, this.block, this.parents});
  final EggOutcome? outcome;
  final EggBlock? block;
  final EggParents? parents;
  bool get ok => outcome != null;
}

/// Genera huevos legales a partir de dos padres de la guardería (2.8) según las reglas de herencia de cada generación.
///
/// La cría sale del legalizador (`Legalizer.createFromEgg`): un encuentro de huevo real del juego, medido con PKHeX,
/// al que se le pide lo que heredan los padres (naturaleza con Piedra Eterna, IV, habilidad, Ball, un movimiento huevo).
/// Lo que el encuentro no admite se vuelve a tirar o se informa; nunca se entrega un huevo ilegal.
abstract final class EggMaker {
  /// Juegos con generador de huevos (Gen 3–9 salvo Let's Go, Leyendas Arceus y Z-A).
  static bool supports(GameVersion game) {
    if (!Legalizer.supports(game)) return false;
    final g = game.generation;
    return g >= 3 && g <= 9 && game != GameVersion.letsGo && game != GameVersion.legendsArceus && game != GameVersion.legendsZA && !game.isColosseumOrXd;
  }

  static const _undiscovered = 15;

  /// Objetos del cruce, por nombre en inglés (el id depende de la generación).
  static const _incense = {
    298: 'Sea Incense',
    360: 'Lax Incense',
    406: 'Rose Incense',
    433: 'Pure Incense',
    438: 'Rock Incense',
    439: 'Odd Incense',
    440: 'Pure Incense',
    446: 'Full Incense',
    458: 'Wave Incense',
  };
  static const _babies = {172, 173, 174, 175, 236, 238, 239, 240, 298, 360, 406, 433, 438, 439, 440, 446, 447, 458};
  static const _powerItems = ['Power Weight', 'Power Bracer', 'Power Belt', 'Power Lens', 'Power Band', 'Power Anklet'];

  static String _item(Pkm p, GameVersion game) =>
      p.heldItem == 0 ? '' : GameStrings.item(p.heldItem, game.generation, DataLanguage.en);

  static bool _isDitto(Pkm p) => p.species == 132;

  /// ¿Pueden [a] y [b] tener un huevo en [game]? Y, si pueden, qué especie sale.
  static EggParents check(Pkm a, Pkm b, GameVersion game) {
    if (!supports(game)) return const EggParents(block: EggBlock.unsupportedGame);
    final table = GameDataTable.forGame(game);
    for (final p in [a, b]) {
      if (p.isEgg || !table.hasSpecies(p.species)) return const EggParents(block: EggBlock.invalidParent);
    }
    final ga = table.eggGroups(a.species, a.form), gb = table.eggGroups(b.species, b.form);
    if (ga == null || gb == null) return const EggParents(block: EggBlock.unsupportedGame);
    if (ga.$1 == _undiscovered || gb.$1 == _undiscovered) return const EggParents(block: EggBlock.undiscovered);
    final da = _isDitto(a), db = _isDitto(b);
    if (da && db) return const EggParents(block: EggBlock.twoDitto);
    final sa = a.gender, sb = b.gender;
    int mother;
    if (da || db) {
      mother = da ? 1 : 0; // el que no es Ditto
    } else {
      if (sa == 2 || sb == 2) return const EggParents(block: EggBlock.genderless);
      if (sa == sb) return const EggParents(block: EggBlock.sameGender);
      final share = {ga.$1, ga.$2}.intersection({gb.$1, gb.$2}).any((g) => g != 0 && g != _undiscovered);
      if (!share) return const EggParents(block: EggBlock.noCommonGroup);
      mother = sa == 1 ? 0 : 1;
    }
    final m = mother == 0 ? a : b;
    // Phione/Manaphy y las crías que cambian de especie al azar entre dos (Nidoran, Volbeat/Illumise) se simplifican.
    if (m.species == 489 || m.species == 490) return const EggParents(block: EggBlock.specialSpecies);
    final chain = SpeciesForms.evolutionChain(m.species, m.form, game);
    final (sp, fo) = chain.last;
    // Bebés de incienso: solo si algún padre lleva el incienso de la cría; si no, sale la fase anterior.
    final inc = _incense[sp];
    // Desde Espada/Escudo los bebés salen sin incienso.
    if (inc != null && chain.length > 1 && game.generation <= 7) {
      final has = _item(a, game) == inc || _item(b, game) == inc;
      if (!has) return EggParents(block: EggBlock.needsIncense, species: sp, form: fo, motherIndex: mother);
    }
    // Machos de Nidoran: la madre decide, y Nidoran♀ puede salir ♂ (se queda ♀).
    if (!table.hasSpecies(sp)) return const EggParents(block: EggBlock.noEncounter);
    return EggParents(block: null, species: sp, form: fo, motherIndex: mother);
  }

  /// Genera un huevo de los padres [a] y [b] para [trainer] en [game].
  static EggMakeResult make(Pkm a, Pkm b, GameVersion game, TrainerData trainer,
      {int? versionId, int language = 2, DataLanguage lang = DataLanguage.es, Random? random, DateTime? today}) {
    final rnd = random ?? Random();
    final parents = check(a, b, game);
    if (!parents.ok) return EggMakeResult(block: parents.block, parents: parents);
    final table = GameDataTable.forGame(game);
    final gen = game.generation;
    final ps = [a, b];
    final nonDitto = [for (var i = 0; i < 2; i++) if (!_isDitto(ps[i])) i];
    final mother = ps[parents.motherIndex];

    // ---- Naturaleza: Piedra Eterna (si los dos la llevan, uno al azar).
    final everstone = [for (var i = 0; i < 2; i++) if (_item(ps[i], game) == 'Everstone') i];
    final natureFrom = everstone.isEmpty ? null : everstone[rnd.nextInt(everstone.length)];

    // ---- IV heredados: 3 stats (5 con Lazo Destino desde Gen 4); los Poder (Gen 4+) fijan uno.
    final knot = gen >= 4 && ps.any((p) => _item(p, game) == 'Destiny Knot');
    final total = knot ? 5 : 3;
    final ivFrom = List<int?>.filled(6, null);
    var count = 0;
    if (gen >= 4) {
      final power = <(int, int)>[]; // (padre, stat)
      for (var i = 0; i < 2; i++) {
        final s = _powerItems.indexOf(_item(ps[i], game));
        if (s >= 0) power.add((i, s));
      }
      if (power.isNotEmpty) {
        final (i, s) = power[rnd.nextInt(power.length)];
        ivFrom[s] = i;
        count++;
      }
    }
    final free = [for (var s = 0; s < 6; s++) if (ivFrom[s] == null) s]..shuffle(rnd);
    while (count < total && free.isNotEmpty) {
      ivFrom[free.removeLast()] = rnd.nextInt(2);
      count++;
    }
    final ivs = [for (var s = 0; s < 6; s++) ivFrom[s] == null ? rnd.nextInt(32) : ps[ivFrom[s]!].ivs[s]];

    // ---- Movimiento huevo: uno que sepa un padre (el padre en Gen 3–5; cualquiera desde Gen 6) y que la cría pueda tener como huevo.
    // En una cadena con bebé (Marill → Azurill, Mr. Mime → Mime Jr…) PKHeX exige comprobar el incienso de cada fase y los
    // movimientos heredados; no se hereda ninguno para no entregar un huevo que PKHeX no acepte.
    final chainOfBaby = SpeciesForms.evolutionChain(parents.species, parents.form, game);
    final babyLine = _babies.contains(chainOfBaby.last.$1) || _babies.contains(parents.species);
    final eggMovesOfBaby = babyLine ? const <int>{} : table.eggMoves(parents.species, parents.form).toSet();
    // El macho (no Ditto) en Gen 3–5; cualquiera de los dos desde Gen 6. Con un Ditto, el otro padre es el que pasa sus movimientos.
    final real = [for (final p in ps) if (!_isDitto(p)) p];
    final males = [for (final p in real) if (p.gender == 0) p];
    final sources = gen >= 6 ? [for (final p in real) ...p.moves] : [for (final p in males.take(1)) ...p.moves];
    final inheritable = [for (final m in sources) if (m != 0 && eggMovesOfBaby.contains(m)) m];
    final eggMove = inheritable.isEmpty ? 0 : inheritable[rnd.nextInt(inheritable.length)];

    // ---- Ball (Gen 6+: la de la madre; en Gen 7 puede ser la de cualquiera si son de la misma especie; nunca Master ni Honor).
    int? ball;
    int? ballFrom;
    if (gen >= 6) {
      final from = (gen >= 7 && !_isDitto(a) && !_isDitto(b) && a.species == b.species) ? rnd.nextInt(2) : parents.motherIndex;
      final p = ps[from];
      if (p.ball != 1 && p.ball != 16) {
        ball = p.ball;
        ballFrom = from;
      }
    }

    // ---- Habilidad (Gen 5+): la oculta la hereda la madre; la normal se hereda en el 80 %.
    int? abilityFrom;
    int? wantSlot;
    if (gen >= 5) {
      final mAbil = mother.abilitySlot;
      if (mAbil == 2) {
        wantSlot = 2;
        abilityFrom = parents.motherIndex;
      } else if (rnd.nextInt(100) < 80) {
        wantSlot = mAbil;
        abilityFrom = parents.motherIndex;
      }
    }

    // ---- Construcción con el legalizador (se vuelve a tirar lo que no es heredado si el encuentro no lo admite).
    final w0Moves = <int>[];
    if (eggMove != 0) {
      final base = LegalMoves.eggBaseMoves(game, parents.species, parents.form, parents.species, [eggMove]);
      w0Moves
        ..addAll(base.take(max(0, 4 - 1)))
        ..add(eggMove);
    }
    LegalizeResult? res;
    int? usedNature;
    for (var attempt = 0; attempt < 40 && (res == null || !res.ok); attempt++) {
      final nature = natureFrom != null ? ps[natureFrom].nature : rnd.nextInt(25);
      usedNature = nature;
      final relax = attempt >= 12; // el movimiento huevo y la habilidad heredados son los primeros en soltarse
      final w = LzWanted(
        species: parents.species,
        form: parents.form,
        level: 1,
        nature: nature,
        shiny: false,
        abilitySlot: relax ? null : wantSlot,
        moves: attempt >= 24 ? const [] : w0Moves,
        ivs: ivs,
        ball: ball,
        otName: trainer.name,
        tid: trainer.tid,
        sid: trainer.sid,
        otGender: trainer.gender ?? 0,
        language: language,
      );
      res = Legalizer.createFromEgg(w, game, trainer, versionId: versionId, language: language, lang: lang, random: rnd, today: today);
      if (!res.ok && natureFrom != null && attempt >= 12) break; // la naturaleza heredada no se puede conservar
      if (res.blocks.contains(LzBlock.notInGame) || res.blocks.contains(LzBlock.noEncounter)) break;
    }
    if (res == null || !res.ok) {
      final b = res?.blocks ?? const <LzBlock>{};
      return EggMakeResult(
        parents: parents,
        block: b.contains(LzBlock.notInGame) || b.contains(LzBlock.noEncounter)
            ? EggBlock.noEncounter
            : (natureFrom != null ? EggBlock.inheritance : EggBlock.noEncounter),
      );
    }
    final hatched = res.pokemon!;
    final egg = EggState.toEgg(hatched, game, trainer, today: today, language: language);
    // Lo que de verdad se heredó (comparando con el resultado, no con el plan).
    final finalIvs = hatched.ivs;
    final inh = EggInheritance(
      natureFrom: natureFrom != null && hatched.nature == ps[natureFrom].nature ? natureFrom : null,
      ivFrom: [for (var s = 0; s < 6; s++) ivFrom[s] != null && finalIvs[s] == ps[ivFrom[s]!].ivs[s] ? ivFrom[s] : null],
      ivCount: [for (var s = 0; s < 6; s++) if (ivFrom[s] != null && finalIvs[s] == ps[ivFrom[s]!].ivs[s]) 1].length,
      eggMove: eggMove != 0 && hatched.moves.contains(eggMove) ? eggMove : 0,
      ballFrom: ballFrom != null && hatched.ball == ball ? ballFrom : null,
      abilityFrom: abilityFrom != null && wantSlot != null && hatched.abilitySlot == wantSlot ? abilityFrom : null,
    );
    // ignore: unused_local_variable
    final _ = (usedNature, nonDitto);
    return EggMakeResult(outcome: EggOutcome(egg: egg, hatched: hatched, inheritance: inh, parents: parents), parents: parents);
  }
}

/// El estado de huevo sin eclosionar de un Pokémon recién eclosionado (campos de cada generación, como los comprueba PKHeX).
abstract final class EggState {
  /// Nombre que lleva un huevo (PKHeX `SpeciesName.GetEggName`): en Gen 3 siempre «タマゴ»; en Gen 4, con inicial mayúscula.
  static String eggName(int language, int generation) {
    if (generation == 3) return 'タマゴ';
    return switch (language) {
      1 => 'タマゴ',
      3 => generation == 4 ? 'Oeuf' : 'Œuf',
      4 => 'Uovo',
      5 => 'Ei',
      7 || 10 => 'Huevo',
      8 => '알',
      9 => '蛋',
      _ => 'Egg',
    };
  }

  /// Devuelve [hatched] como huevo sin eclosionar (una copia nueva).
  static Pkm toEgg(Pkm hatched, GameVersion game, TrainerData trainer, {DateTime? today, int language = 2}) {
    final pk = hatched.clone();
    pk.dataGame = game;
    final gen = pk.format.generation;
    final table = GameDataTable.forGame(game);
    if (gen == 3) {
      // Todos los huevos de Gen 3 llevan el idioma japonés (PKHeX); el nombre del entrenador se reescribe con esa tabla.
      final ot = pk.otName;
      pk.language = 1;
      pk.otName = ot;
    }
    pk.isEgg = true;
    final name = eggName(pk.language, gen);
    if ((pk.format == PkFormat.pk8 || pk.format == PkFormat.pk9)) {
      // Espada/Escudo y Escarlata/Púrpura sobrescriben el nombre de la especie con «Egg»: PKHeX espera lo que sobra detrás.
      final lang = pk.language == 7 ? SpeciesLanguage.es : (pk.language == 1 ? SpeciesLanguage.ja : SpeciesLanguage.en);
      final buf = Uint8List(26);
      void put(String t) {
        for (var i = 0; i < t.length && i < 12; i++) {
          buf[i * 2] = t.codeUnitAt(i) & 0xFF;
          buf[i * 2 + 1] = t.codeUnitAt(i) >> 8;
        }
      }

      put(Species.name(pk.species, lang));
      put(name);
      buf[name.length * 2] = 0;
      buf[name.length * 2 + 1] = 0;
      pk.data.setRange(pk.format == PkFormat.pk8 || pk.format == PkFormat.pk9 ? 0x58 : 0x58, 0x58 + 26, buf);
    } else {
      pk.nickname = name;
    }
    if (gen >= 4) {
      // Gen 4: el flag de apodado va apagado; desde Gen 5, encendido (PKHeX `IsNicknameFlagSet`).
      pk.setNicknameFlag(gen >= 5);
    }
    pk.friendship = table.hatchCycles(pk.species, pk.form);
    if (gen <= 4) pk.metLevel = 0;
    if (gen >= 4) {
      // Brillante/Reluciente: sin lugar es 65535; en el resto, 0. Sin fecha de encuentro.
      pk.metLocation = pk.format == PkFormat.pb8 ? 65535 : 0;
      if (pk.hasDates) pk.metDate = null;
    }
    if (gen >= 6 && pk.hasRelearnMoves) {
      // En un huevo de Gen 6+ los movimientos son exactamente los recordables.
      final rel = pk.relearnMoves;
      for (var i = 0; i < 4; i++) {
        pk.setMove(i, rel[i], context: table.context);
        pk.setPpUps(i, 0);
        if (rel[i] != 0) pk.setPp(i, MoveData.maxPp(rel[i], table.context, 0));
      }
    }
    // Recuerdos del entrenador original (Gen 6/7): un huevo sin eclosionar no los tiene.
    if (pk.format == PkFormat.pk6 || pk.format == PkFormat.pk7) {
      for (var i = 0xCC; i <= 0xD1; i++) {
        pk.data[i] = 0;
      }
    }
    pk.refreshPartyStats();
    pk.refreshChecksum();
    return pk;
  }
}
