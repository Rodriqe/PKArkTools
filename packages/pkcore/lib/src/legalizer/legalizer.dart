import 'dart:math';
import 'dart:typed_data';

import '../data/forms.dart';
import '../data/game_data.dart';
import '../data/species.dart';
import '../edit/save_editor.dart' show TrainerData;
import '../events/event_db.dart' show EventDb, EventGift;
import '../events/event_factory.dart';
import '../legal/balls.dart';
import '../legal/encounters.dart' show PkmEggOrigin;
import '../legal/legality.dart';
import '../legal/origin.dart';
import '../livingdex/living_dex.dart';
import '../model/game.dart';
import '../pkm/pk_format.dart';
import '../pkm/pkm.dart';
import 'effort_rules.dart';
import 'legalizer_diff.dart';
import 'legalizer_model.dart';
import 'move_rules.dart';
import 'pid_solver.dart';

/// Lo que se quiere de un Pokémon (de uno existente o de un set de Showdown).
class LzWanted {
  LzWanted({
    required this.species,
    this.form = 0,
    this.level = 1,
    this.exp,
    this.nature = 0,
    this.shiny = false,
    this.gender,
    this.abilitySlot,
    this.moves = const [],
    this.item = 0,
    List<int>? evs,
    List<int>? ivs,
    this.nickname,
    this.ball,
    this.otName = '',
    this.tid = 0,
    this.sid = 0,
    this.otGender = 0,
    this.language = 2,
    this.version = 0,
    this.ppUps = const {},
    this.teraType,
    this.friendship,
    this.avs,
  })  : evs = evs ?? List.filled(6, 0),
        ivs = ivs ?? List.filled(6, 31);

  final int species, form, level;
  final int? exp;
  final int nature;
  final bool shiny;

  /// 0 macho, 1 hembra, null = da igual.
  final int? gender;

  /// 0, 1 o 2 (oculta); null = da igual.
  final int? abilitySlot;
  final List<int> moves;
  final int item;
  final List<int> evs, ivs;

  /// Valores de despertar (Let's Go), orden API; null = los de la plantilla.
  final List<int>? avs;

  /// Mote; null = el nombre de la especie.
  final String? nickname;
  final int? ball;
  final String otName;
  final int tid, sid, otGender, language, version;
  final Map<int, int> ppUps;
  final int? teraType;
  final int? friendship;

  /// Lo que quiere el usuario de un Pokémon existente.
  factory LzWanted.fromPkm(Pkm pk) {
    final f = pk.format;
    final personal = pk.dataGame == null ? null : GameDataTable.forGame(pk.dataGame!).entry(pk.species, pk.form);
    final g = pk.gender;
    return LzWanted(
      species: pk.species,
      form: pk.form,
      level: pk.level,
      exp: pk.exp,
      nature: f.generation >= 3 ? pk.nature : 0,
      shiny: pk.isShiny,
      gender: (g == 0 || g == 1) && !(personal?.genderless ?? false) ? g : null,
      abilitySlot: f.generation >= 3 ? pk.abilitySlot : null,
      moves: [for (final m in pk.moves) if (m != 0) m],
      item: f == PkFormat.pk1 ? 0 : pk.heldItem,
      evs: pk.evs,
      ivs: pk.ivs,
      avs: f.hasAwakeningValues ? pk.avs : null,
      nickname: pk.isNicknamed ? pk.nickname : null,
      ball: f.generation >= 3 ? pk.ball : null,
      otName: pk.otName,
      tid: pk.tid,
      sid: pk.sid,
      otGender: f.generation >= 3 ? pk.otGender : 0,
      language: f.isGameBoy ? 2 : pk.language,
      version: f.isGameBoy ? 0 : pk.version,
      ppUps: {for (var i = 0; i < 4; i++) if (pk.move(i) != 0) pk.move(i): pk.ppUps(i)},
      teraType: f.hasTeraType ? pk.teraType : null,
      friendship: f.generation >= 3 ? pk.friendship : null,
    );
  }
}

/// Un encuentro posible: una fila de la Living Dex en una versión concreta, o un evento real.
class _Cand {
  _Cand(LivingDexEntry this.entry, this.version, this.source) : gift = null;
  _Cand.event(EventGift this.gift, this.version)
      : entry = null,
        source = LzSource.event;
  final LivingDexEntry? entry;
  final int version;
  final LzSource source;
  final EventGift? gift;
}

/// Un intento de construir el Pokémon con un encuentro y un plan.
class _Attempt {
  _Attempt(this.pk, this.cand, this.lost, this.lostMoves, this.plan, this.legal, this.legalMoves);
  final Pkm pk;
  final _Cand cand;
  final Set<LzTrait> lost;
  final List<int> lostMoves;
  final _Plan plan;
  final bool legal;

  /// Movimientos que ese encuentro permite.
  final LegalMoves legalMoves;
  bool get perfect => lost.isEmpty && legal;
}

/// Lo que se pide en cada intento (las alternativas de «no se puede» sacrifican parte).
class _Plan {
  _Plan(this.w)
      : moves = [...w.moves],
        shiny = w.shiny,
        nature = w.nature,
        abilitySlot = w.abilitySlot,
        gender = w.gender,
        item = w.item;
  _Plan.copy(_Plan o)
      : w = o.w,
        moves = [...o.moves],
        shiny = o.shiny,
        nature = o.nature,
        abilitySlot = o.abilitySlot,
        gender = o.gender,
        item = o.item,
        sacrificed = {...o.sacrificed},
        strictMoves = o.strictMoves,
        replaced = {...o.replaced};
  final LzWanted w;
  List<int> moves;
  bool shiny;
  int nature;
  int? abilitySlot;
  int? gender;
  int item;
  Set<LzTrait> sacrificed = {};

  /// Alternativas: solo se conservan los movimientos de nivel o del encuentro (los de MT/tutor/huevo dependen de
  /// la cadena de crianza y de la fase en que se aprendieron, y PKHeX los rechaza en algunas cadenas raras).
  bool strictMoves = false;

  /// Movimiento pedido → el que lo sustituye.
  Map<int, int> replaced = {};
}

/// Legaliza un Pokémon o lo crea desde cero partiendo de encuentros reales del juego.
///
/// La lógica sigue la idea de Auto Legality Mod (PKHeX-Plugins, MIT; ver docs/licencias.md): buscar
/// un encuentro real del juego, ajustar solo lo necesario y generar PID/IV según el método de ese
/// encuentro. Las plantillas de encuentro salen de PKHeX (Living Dex); lo que el usuario eligió
/// (especie, variocolor, naturaleza, movimientos, objeto, EVs, mote, habilidad) se conserva siempre
/// que el encuentro lo permita; si no, no se cambia nada en silencio: se ofrecen alternativas.
abstract final class Legalizer {
  /// Depuración: recibe una línea por intento de construcción (solo para pruebas).
  static void Function(String)? trace;

  /// Juegos para los que el legalizador es fiable (el resto: ver docs/usuario/legalizar.md).
  static bool supports(GameVersion game) {
    if (game.isStorage || game.isColosseumOrXd) return false;
    return LivingDexDb.supports(game);
  }

  /// `true` si el Pokémon tiene avisos graves y el botón «Legalizar» debe aparecer.
  static bool needsLegalizing(Pkm pk, GameVersion game) =>
      supports(game) && Legality.check(pk, game).any((i) => i.severity == LegalitySeverity.warning);

  // ------------------------------------------------------------ API

  /// Legaliza [pk] (guardado en un save de [game]).
  static LegalizeResult legalize(Pkm pk, GameVersion game,
      {int? versionId, DataLanguage lang = DataLanguage.es, Random? random, DateTime? today, bool force = false}) {
    final rnd = random ?? Random();
    pk.dataGame ??= game;
    if (!force && !needsLegalizing(pk, game)) {
      return LegalizeResult(original: pk, pokemon: pk.clone(), alreadyLegal: true, kept: {LzTrait.species});
    }
    final w = LzWanted.fromPkm(pk);
    return _run(pk, w, game, versionId: versionId, lang: lang, rnd: rnd, today: today, original: pk);
  }

  /// Crea el Pokémon de [w] para el entrenador de [trainer] (set de Showdown).
  static LegalizeResult create(LzWanted w, GameVersion game, TrainerData trainer,
          {int? versionId, int language = 2, DataLanguage lang = DataLanguage.es, Random? random, DateTime? today}) =>
      _create(w, game, trainer, versionId: versionId, language: language, lang: lang, random: random, today: today, onlyEgg: false);

  /// Crea [w] (la especie de la cría) como un Pokémon recién salido de un huevo de [game]: solo encuentros de huevo (2.8,
  /// «Huevos y guardería»). El resultado es el Pokémon ya eclosionado; `EggMaker` lo devuelve a su estado de huevo.
  static LegalizeResult createFromEgg(LzWanted w, GameVersion game, TrainerData trainer,
          {int? versionId, int language = 2, DataLanguage lang = DataLanguage.es, Random? random, DateTime? today}) =>
      _create(w, game, trainer, versionId: versionId, language: language, lang: lang, random: random, today: today, onlyEgg: true);

  static LegalizeResult _create(LzWanted w, GameVersion game, TrainerData trainer,
      {int? versionId, int language = 2, DataLanguage lang = DataLanguage.es, Random? random, DateTime? today, required bool onlyEgg}) {
    final rnd = random ?? Random();
    final wt = LzWanted(
      species: w.species,
      form: w.form,
      level: w.level,
      exp: null,
      nature: w.nature,
      shiny: w.shiny,
      gender: w.gender,
      abilitySlot: w.abilitySlot,
      moves: w.moves,
      item: w.item,
      evs: w.evs,
      ivs: w.ivs,
      avs: w.avs,
      nickname: w.nickname,
      ball: w.ball,
      otName: trainer.name,
      tid: trainer.tid,
      sid: trainer.sid,
      otGender: trainer.gender ?? 0,
      language: language,
      version: 0,
      teraType: w.teraType,
      friendship: w.friendship,
    );
    final blank = PkFormat.forGame(game);
    final dummy = blank.isGameBoy
        ? Pkm.fromGb(blank, Uint8List(blank.partySize), nickname: '', otName: trainer.name)
        : Pkm.fromDecrypted(blank, Uint8List(blank.partySize));
    dummy.dataGame = game;
    return _run(dummy, wt, game, versionId: versionId, lang: lang, rnd: rnd, today: today, original: null, onlyEgg: onlyEgg);
  }

  // ------------------------------------------------------------ motor

  static LegalizeResult _run(Pkm pk, LzWanted w, GameVersion game,
      {int? versionId, required DataLanguage lang, required Random rnd, DateTime? today, Pkm? original, bool onlyEgg = false}) {
    if (!supports(game)) return LegalizeResult(original: pk, blocks: {LzBlock.notInGame});
    final table = GameDataTable.forGame(game);
    if (!table.hasSpecies(w.species) || !SpeciesForms.isPresent(w.species, w.form, game)) {
      return LegalizeResult(original: pk, blocks: {LzBlock.notInGame});
    }
    final day0 = today ?? DateTime.now();
    final day = DateTime(day0.year, day0.month, day0.day);
    final cands = [for (final c in _candidates(w, game, versionId, pk)) if (!onlyEgg || c.source == LzSource.egg) c];
    final plan = _Plan(w);
    final attempts = <_Attempt>[];
    for (final c in cands) {
      final a = _build(c, plan, game, rnd, day);
      if (a != null) attempts.add(a);
    }
    // Eventos reales: el último recurso, cuando los encuentros normales no bastan.
    if (!onlyEgg && !attempts.any((a) => a.perfect)) {
      for (final c in _eventCandidates(w, game, versionId)) {
        final a = _build(c, plan, game, rnd, day);
        if (a != null) attempts.add(a);
      }
    }
    if (attempts.isEmpty) return LegalizeResult(original: pk, blocks: {LzBlock.noEncounter});
    final perfect = [for (final a in attempts) if (a.perfect) a];
    if (perfect.isNotEmpty) {
      perfect.sort((a, b) => _cost(a, original).compareTo(_cost(b, original)));
      return _success(perfect.first, original, w, game, lang);
    }
    return _blocked(attempts, original, w, game, lang, rnd, day);
  }

  static int _cost(_Attempt a, Pkm? original) {
    var c = 0;
    final gen = a.pk.format.generation;
    // Gen 3–4 salvajes: PKHeX comprueba que el PID salga de un fotograma real del RNG (método H/J/K); se prefiere
    // igualmente el salvaje al huevo (más cercano a lo que tenía el usuario), así que es solo un desempate.
    if ((gen == 3 || gen == 4) && a.cand.source == LzSource.wild && a.cand.entry?.mode == LivingDexMode.method1) c += 1;
    if (a.cand.gift != null) c += 30; // los eventos, el último recurso
    if (gen >= 3) {
      // Si lo que se conserva es igual, se prefiere un encuentro salvaje o estático antes que un huevo (más cerca de lo
      // que tenía el usuario), salvo que el Pokémon original ya fuera un huevo eclosionado.
      final wasEgg = original != null && original.format.generation >= 3 && (original.isEgg || original.hatchedFromEgg);
      if ((a.cand.source == LzSource.egg) != wasEgg) c += 5;
      if (original != null && original.format.generation >= 3) {
        if (original.version != a.pk.version) c += 2;
        if (original.metLocation != a.pk.metLocation) c += 1;
        if (original.ball != a.pk.ball) c += 1;
      }
    } else if (a.cand.source != LzSource.egg) {
      c += 1; // Gen 1/2: el huevo es el encuentro que PKHeX valida con más movimientos
    }
    return c;
  }

  // ------------------------------------------------------------ candidatos

  static List<_Cand> _candidates(LzWanted w, GameVersion game, int? versionId, Pkm pk) {
    final versions = LivingDexDb.versionsOf(game);
    if (versions.isEmpty) return const [];
    final order = <int>[];
    void add(int? v) {
      if (v != null && versions.contains(v) && !order.contains(v)) order.add(v);
    }

    add(versionId);
    if (!pk.format.isGameBoy) add(w.version != 0 ? w.version : null);
    versions.forEach(add);
    // Munchlax y Snorlax de Diamante/Perla, Platino y su remake (Árbol de miel): PKHeX los rechaza en cuanto se
    // toca algo de la plantilla y pkcore no sabe comprobar el motivo; sin encuentro fiable no se arregla.
    if ((game == GameVersion.brilliantDiamondShiningPearl || game == GameVersion.diamondPearl || game == GameVersion.platinum) &&
        (w.species == 143 || w.species == 446)) {
      return const [];
    }
    final out = <_Cand>[];
    final seen = <LivingDexEntry>{};
    void addEntry(LivingDexEntry? e, int v) {
      // Guarida Dinamax: sus datos (restos de texto incluidos) los fija el juego; no se reproducen.
      if (e == null || !e.creatable || e.maxLair || !seen.add(e)) return;
      out.add(_Cand(e, e.versions.contains(v) ? v : e.versions.first, _sourceOf(e)));
    }

    for (final v in order) {
      addEntry(LivingDexDb.entryFor(v, w.species, w.form), v);
      addEntry(LivingDexDb.noEggFor(v, w.species, w.form), v);
    }
    return out;
  }

  static LzSource _sourceOf(LivingDexEntry e) => switch (e.source) {
        LivingDexSource.egg => LzSource.egg,
        LivingDexSource.wild => LzSource.wild,
        LivingDexSource.staticEncounter => LzSource.staticEncounter,
        _ => LzSource.wild,
      };

  /// Eventos reales (Regalo Misterioso) de la especie que se pueden crear en [game].
  static List<_Cand> _eventCandidates(LzWanted w, GameVersion game, int? versionId) {
    final versions = LivingDexDb.versionsOf(game);
    final out = <_Cand>[];
    for (final g in EventDb.forSpecies(w.species)) {
      // Gen 3 (PID ligado al ID del evento), Gen 6 (recuerdos del entrenador) y Let's Go (regalos con fecha local) no se reproducen de forma fiable.
      if (g.form != w.form || g.isEgg || !EventFactory.canCreateIn(g, game) || g.format == PkFormat.pk3 || g.format == PkFormat.pk6 || g.format == PkFormat.pb7) continue;
      final v = versionId != null && g.versions.contains(versionId)
          ? versionId
          : (g.versions.firstWhere(versions.contains, orElse: () => g.versions.isEmpty ? (versions.isEmpty ? 0 : versions.first) : g.versions.first));
      out.add(_Cand.event(g, v));
      if (out.length >= 12) break;
    }
    return out;
  }

  /// Construye el Pokémon con un evento real: lo fijo del evento (entrenador, mote, Ball…) se queda como está.
  static _Attempt? _buildEvent(_Cand c, _Plan plan, GameVersion game, Random rnd, DateTime today) {
    final g = c.gift!;
    final w = plan.w;
    final trainer = TrainerData(name: w.otName, tid: w.tid, sid: w.sid, gender: w.otGender);
    final Pkm pk;
    try {
      pk = EventFactory.create(g, game, trainer,
          language: w.language, versionId: c.version, shiny: EventFactory.canBeShiny(g) ? plan.shiny : null, today: today, random: rnd);
    } on ArgumentError {
      return null;
    }
    final f = pk.format;
    final gen = f.generation;
    final table = GameDataTable.forGame(game);
    final lost = <LzTrait>{};
    // El evento no admite cambiar variocolor, naturaleza, habilidad ni género.
    if (plan.shiny && !pk.isShiny) lost.add(LzTrait.shiny);
    if (!plan.shiny && pk.isShiny) return null;
    if (gen >= 3 && !f.isGameBoy) {
      if (pk.nature != plan.nature) lost.add(LzTrait.nature);
      final personal = table.entry(pk.species, pk.form);
      final abil = personal?.abilities ?? const <int>[];
      final wantAb = plan.abilitySlot == null || abil.isEmpty ? 0 : abil[plan.abilitySlot!.clamp(0, abil.length - 1)];
      if (plan.abilitySlot != null && wantAb != pk.ability) lost.add(LzTrait.ability);
      final gd = plan.gender;
      if (gd != null && personal != null && !personal.genderless && !personal.onlyMale && !personal.onlyFemale && pk.gender != gd) {
        lost.add(LzTrait.gender);
      }
    }
    // Nivel y experiencia.
    final level = max(w.level, pk.level).clamp(1, 100);
    if (level != pk.level) pk.level = level;
    // EVs.
    if (f.hasAwakeningValues) {
      _awakening(pk, w, level);
    } else if (f.isGameBoy) {
      pk.setEvs(w.evs);
    } else if (!f.hasGanbaruValues) {
      pk.setEvs(_normalizeEvs(w.evs, gen >= 6 ? 252 : 255));
    }
    _effortExp(pk, pk.species, gen);
    // Movimientos: los que pidió si valen; si no, se queda con los del evento.
    final evMoves = [for (final m in pk.moves) if (m != 0) m];
    final relearn = pk.hasRelearnMoves ? [for (final m in pk.relearnMoves) if (m != 0) m] : <int>[];
    final legal = LegalMoves.build(
        game: game, species: pk.species, form: pk.form, level: level, fromEgg: false,
        metLevel: f.isGameBoy ? 1 : max(1, pk.metLevel), encounterSpecies: pk.species, encounterMoves: [...evMoves, ...relearn]);
    final chosen = <int>[];
    final lostMoves = <int>[];
    for (final m in plan.moves) {
      final mm = plan.replaced[m] ?? m;
      if (chosen.contains(mm)) continue;
      if (legal.contains(mm)) {
        chosen.add(mm);
      } else {
        lostMoves.add(m);
      }
    }
    if (lostMoves.isNotEmpty) lost.add(LzTrait.moves);
    if (chosen.isEmpty) chosen.addAll(evMoves);
    for (final m in evMoves) {
      if (chosen.length >= 4) break;
      if (!chosen.contains(m) && chosen.length < 4 && plan.moves.isEmpty) chosen.add(m);
    }
    for (var i = 0; i < 4; i++) {
      final m = i < chosen.length ? chosen[i] : 0;
      pk.setMove(i, m, context: table.context);
      pk.setPpUps(i, 0);
      if (m != 0) pk.setPp(i, MoveData.maxPp(m, table.context, 0));
      if (m == 0 && game == GameVersion.legendsZA) pk.setPp(i, 35);
    }
    if (gen >= 8) {
      pk.clearMoveRecordFlags();
      for (final m in chosen) {
        final src = legal.sources[m];
        if (src != null && src.contains(MoveSource.machine) && !src.contains(MoveSource.levelUp) && !src.contains(MoveSource.encounter)) {
          pk.setMoveRecordFlag(table.recordFlagIndex(m));
        }
      }
    }
    // Objeto.
    if (f != PkFormat.pk1 && _formItemLocked(pk.species, pk.form) && pk.heldItem != 0) {
      if (plan.item != 0 && plan.item != pk.heldItem) lost.add(LzTrait.item);
    } else if (f != PkFormat.pk1 && plan.item != pk.heldItem) {
      if (plan.item == 0) {
        pk.heldItem = 0;
      } else if (ItemTables.releasedHeld(game).contains(plan.item) && !(f == PkFormat.pk3 && plan.item == 175)) {
        pk.heldItem = plan.item;
      } else {
        lost.add(LzTrait.item);
      }
    }
    if (game == GameVersion.legendsZA) _zaPlus(pk, game);
    if (!f.isGameBoy) pk.refreshPartyStats();
    if (f == PkFormat.pb7) EventFactory.resetCp(pk);
    pk.dataGame = game;
    pk.refreshChecksum();
    final warnings = Legality.check(pk, game).where((i) => i.severity == LegalitySeverity.warning).toList();
    trace?.call('evento ${g.title} lost=$lost warnings=${warnings.map((i) => i.code.name).toList()}');
    return _Attempt(pk, c, lost, lostMoves, plan, warnings.isEmpty, legal);
  }

  // ------------------------------------------------------------ construcción

  /// Construye el Pokémon con el encuentro [c] y el plan [plan]; null si la plantilla no existe.
  static _Attempt? _build(_Cand c, _Plan plan, GameVersion game, Random rnd, DateTime today) {
    if (c.gift != null) return _buildEvent(c, plan, game, rnd, today);
    final f = PkFormat.forGame(game);
    final bytes = c.entry!.templateBytes;
    if (bytes == null) return null;
    final w = plan.w;
    final e = c.entry!;
    final trainer = TrainerData(name: w.otName, tid: w.tid, sid: w.sid, gender: w.otGender);
    final lang = f.isGameBoy ? 2 : w.language;
    final pk = LivingDexFactory.decodeTemplate(bytes, f, game, trainer, lang);
    final tplPid = f.isGameBoy ? 0 : pk.pid;
    final tplLevel = pk.level;
    final tplIvs = pk.ivs;
    final tplMoves = [for (final m in pk.moves) if (m != 0) m];
    final tplRelearn = pk.hasRelearnMoves ? [for (final m in pk.relearnMoves) if (m != 0) m] : <int>[];
    final tplSlot = f.generation >= 3 ? pk.abilitySlot : 0;
    LivingDexFactory.applyTrainer(pk, trainer, lang, c.version);
    final table = GameDataTable.forGame(game);
    final gen = f.generation;
    final lost = <LzTrait>{};
    final personal = table.entry(pk.species, pk.form);
    final abil = personal?.abilities ?? const <int>[];
    int abilityOf(int slot) => abil.isEmpty ? 0 : abil[slot.clamp(0, abil.length - 1)];
    bool sameAbility(int a, int b) => abilityOf(a) == abilityOf(b);

    // ---- Habilidad (Gen 5+: la ranura sale del encuentro; Gen 3–4: la decide el PID).
    final wantSlot = plan.abilitySlot;
    var slot = tplSlot;
    bool slotOk(int s) => e.allowsAbilitySlot(s) && (s < 2 || abil.length > 2);
    if (gen >= 3 && wantSlot != null) {
      if (gen >= 5) {
        if (slotOk(wantSlot)) {
          slot = wantSlot;
        } else if (!sameAbility(wantSlot, tplSlot)) {
          // La ranura pedida no vale en este encuentro: se busca otra con la misma habilidad.
          var found = false;
          for (var s = 0; s < 3 && !found; s++) {
            if (slotOk(s) && abil.length > s && sameAbility(s, wantSlot)) {
              slot = s;
              found = true;
            }
          }
          if (!found) lost.add(LzTrait.ability);
        }
      } else {
        slot = wantSlot;
      }
    }

    // ---- PID / IV según el método del encuentro.
    final ivsWanted = [...w.ivs];
    var natureOk = true;
    if (f.isGameBoy) {
      _gbDvs(pk, e, plan, ivsWanted, rnd, lost);
    } else {
      final goal = PidGoal(nature: plan.nature, shiny: plan.shiny, gender: plan.gender, abilitySlot: gen <= 5 ? slot : null);
      final out = PidSolver.solve(pk, e, game, goal, ivsWanted, rnd, templatePid: tplPid);
      if (!out.shiny && plan.shiny) lost.add(LzTrait.shiny);
      final mode = plan.shiny && e.shinyMode != null ? e.shinyMode! : e.mode;
      if (gen <= 4) {
        if (!out.nature) {
          lost.add(LzTrait.nature);
          natureOk = false;
        }
        if (!out.gender && plan.gender != null) lost.add(LzTrait.gender);
        if (wantSlot != null && !out.ability && !sameAbility(wantSlot, pk.pid & 1)) lost.add(LzTrait.ability);
      }
      if (mode == LivingDexMode.free) pk.setIvs(_freeIvs(c, ivsWanted, tplIvs, f));
      if (gen <= 4) {
        // La ranura de habilidad sale del bit 0 del PID.
        final bit = pk.pid & 1;
        pk.setAbilitySlot(f == PkFormat.pk3 ? (bit == 1 && PidSolver.twoAbilities(abil, pk.species) ? 1 : 0) : bit);
      }
      if (gen >= 5) {
        // Habilidad y naturaleza guardadas aparte del PID: solo lo que el encuentro admite.
        if (gen == 5 && mode != LivingDexMode.keep || gen >= 6) {
          pk.setAbilitySlot(slot);
        }
        if (gen >= 5) {
          if (mode != LivingDexMode.keep && e.allowsNature(plan.nature)) {
            pk.nature = plan.nature;
          } else if (pk.nature != plan.nature) {
            lost.add(LzTrait.nature);
            natureOk = false;
          }
        }
        if (gen >= 6) {
          final g = plan.gender;
          final pi = personal;
          if (g != null && pi != null && !pi.genderless && !pi.onlyMale && !pi.onlyFemale) {
            if (mode != LivingDexMode.keep && e.allowsGender(g)) {
              pk.gender = g;
            } else if (pk.gender != g) {
              lost.add(LzTrait.gender);
            }
          }
        }
        if (gen >= 5 && wantSlot != null && !sameAbility(pk.abilitySlot, wantSlot) && !lost.contains(LzTrait.ability)) {
          lost.add(LzTrait.ability);
        }
      }
    }
    if (natureOk && gen >= 3 && !f.isGameBoy) {
      // nada: la naturaleza ya coincide
    }

    // ---- Nivel y experiencia.
    final level = max(w.level, tplLevel).clamp(1, 100);
    pk.level = level;
    final wantExp = w.exp;
    if (wantExp != null && level == w.level && wantExp >= Species.expForLevel(pk.species, level) &&
        (level == 100 || wantExp < Species.expForLevel(pk.species, level + 1))) {
      pk.exp = wantExp;
    }

    // ---- EVs (en Let's Go, valores de despertar).
    if (f.hasAwakeningValues) {
      _awakening(pk, w, level);
    } else if (f.isGameBoy) {
      pk.setEvs(w.evs);
    } else if (!f.hasGanbaruValues) {
      pk.setEvs(_normalizeEvs(w.evs, f.generation >= 6 ? 252 : 255));
    }

    _effortExp(pk, e.encounterSpecies == 0 ? pk.species : e.encounterSpecies, gen);

    // ---- Movimientos.
    final legal = LegalMoves.build(
        game: game, species: pk.species, form: pk.form, level: level, fromEgg: c.source == LzSource.egg,
        metLevel: f.isGameBoy ? tplLevel : pk.metLevel, encounterSpecies: e.encounterSpecies,
        encounterMoves: [...tplMoves, ...tplRelearn]);
    final chosen = <int>[];
    final lostMoves = <int>[];
    var strictBad = false;
    var eggOnlyCount = 0;
    for (final m in plan.moves) {
      final mm = plan.replaced[m] ?? m;
      if (chosen.contains(mm)) continue;
      if (legal.contains(mm)) {
        // Alternativas de una cadena con bebé (Azurill, Cleffa, Tyrogue…): un movimiento de MT/tutor/huevo no se da por
        // bueno, porque PKHeX acepta el huevo con o sin bebé según el incienso.
        if (plan.strictMoves && c.source != LzSource.wild && _babyChain(pk.species, pk.form, game) && !legal.basic(mm) && !plan.replaced.containsValue(mm)) strictBad = true;
        // Un huevo solo hereda un movimiento huevo de forma segura: con dos o más, PKHeX exige una cadena
        // de crianza compatible (`ChainBreedLegality`) que no se puede comprobar aquí.
        if (legal.eggOnly(mm) && ++eggOnlyCount > 1) {
          lostMoves.add(m);
          continue;
        }
        chosen.add(mm);
      } else {
        lostMoves.add(m);
      }
    }
    if (lostMoves.isNotEmpty) lost.add(LzTrait.moves);
    if (chosen.isEmpty) chosen.addAll(tplMoves.take(4));
    // Gen 1–2, Leyendas Arceus y Z-A: no se pueden borrar movimientos; un salvaje de ese nivel llevaría cuatro si hay.
    if ((f.isGameBoy || game == GameVersion.legendsArceus || game == GameVersion.legendsZA) && chosen.length < 4) {
      final fill = <int>[...tplMoves, ..._latestLevelMoves(table, pk.species, pk.form, level, game)];
      if (game == GameVersion.legendsZA) {
        // Z-A: primero los del encuentro y después los de nivel que llegaron tras él, de menor a mayor.
        fill.clear();
        fill.addAll(tplMoves);
        final ups = <int>[];
        for (final (sp, fo) in SpeciesForms.evolutionChain(pk.species, pk.form, game).reversed) {
          for (final lm in table.levelUpMoves(sp, fo)) {
            if (lm.level > pk.metLevel && lm.level <= level && !ups.contains(lm.move)) ups.add(lm.move);
          }
        }
        fill.addAll(ups);
      }
      for (final m in fill) {
        if (chosen.length >= 4) break;
        if (!chosen.contains(m) && legal.contains(m) && (legal.basic(m) || !plan.strictMoves)) chosen.add(m);
      }
    }
    for (var i = 0; i < 4; i++) {
      final m = i < chosen.length ? chosen[i] : 0;
      pk.setMove(i, m, context: table.context);
      pk.setPpUps(i, m == 0 ? 0 : (w.ppUps[m] ?? 0));
      if (m != 0) pk.setPp(i, MoveData.maxPp(m, table.context, pk.ppUps(i)));
      // PKHeX da por «curado» un hueco vacío de Z-A con 35 PP (la base del movimiento 0 en su tabla).
      if (m == 0 && game == GameVersion.legendsZA) pk.setPp(i, 35);
    }
    if (pk.hasRelearnMoves && c.source == LzSource.egg) _setEggRelearn(pk, game, legal, chosen, e.encounterSpecies);
    // Gen 8+: las MT/TR aprendidas llevan su marca de uso.
    if (gen >= 8) {
      pk.clearMoveRecordFlags();
      for (final m in chosen) {
        final src = legal.sources[m];
        if (src != null && src.contains(MoveSource.machine) && !src.contains(MoveSource.levelUp) && !src.contains(MoveSource.encounter)) {
          pk.setMoveRecordFlag(table.recordFlagIndex(m));
        }
      }
    }

    // Z-A: las marcas de movimiento «plus» que toca por nivel (la corrección segura del comprobador).
    if (game == GameVersion.legendsZA) _zaPlus(pk, game);

    // ---- Objeto (solo los que PKHeX deja llevar en ese juego).
    if (f != PkFormat.pk1 && _formItemLocked(pk.species, pk.form) && pk.heldItem != 0) {
      // La forma depende del objeto de la plantilla: se queda; solo cuenta como pérdida si pedía otro.
      if (plan.item != 0 && plan.item != pk.heldItem) lost.add(LzTrait.item);
    } else if (f != PkFormat.pk1) {
      final want = plan.item;
      if (want == 0) {
        pk.heldItem = 0;
      } else if (ItemTables.releasedHeld(game).contains(want) && !(f == PkFormat.pk3 && want == 175)) {
        pk.heldItem = want;
      } else {
        lost.add(LzTrait.item);
        if (plan.item != 0) pk.heldItem = 0;
      }
    }

    // ---- Mote.
    if (w.nickname != null && w.nickname!.isNotEmpty) pk.setNickname(w.nickname);

    // ---- Poké Ball: la elegida si el encuentro la admite; si no, la de la plantilla.
    if (!f.isGameBoy && w.ball != null && w.ball != pk.ball && e.allowsBall(w.ball!) && BallTables.isValidIn(game, w.ball!)) {
      final hgss = f == PkFormat.pk4 && pk.data[0x86] != 0;
      pk.ball = w.ball!;
      if (hgss) pk.data[0x86] = w.ball!; // los de HGSS llevan la Ball también en su campo propio
    }

    // ---- Fecha de encuentro: hoy.
    if (pk.hasDates && !pk.isEgg) {
      final met = pk.metDate;
      if (met == null || !today.isBefore(met)) pk.metDate = today;
    }
    if (f == PkFormat.pb7 && pk.metDate != null) {
      final m = pk.metDate!;
      pk.data[0xCB] = m.year - 2000;
      pk.data[0xCC] = m.month;
      pk.data[0xCD] = m.day;
    }
    if (!f.isGameBoy) pk.refreshPartyStats();
    if (f == PkFormat.pb7) EventFactory.resetCp(pk);
    pk.dataGame = game;
    pk.refreshChecksum();
    final warnings = Legality.check(pk, game).where((i) => i.severity == LegalitySeverity.warning).toList();
    trace?.call('${c.entry} ${c.source.name} lost=$lost warnings=${warnings.map((i) => i.code.name).toList()}');
    return _Attempt(pk, c, lost, lostMoves, plan, warnings.isEmpty && !strictBad, legal);
  }


  /// Gen 3–4: los EVs que no son de vitaminas exigen experiencia ganada desde el nivel de encuentro
  /// (PKHeX `EffortExpLegality`). Si esa experiencia no cabe en el nivel (nivel 100…), los EVs se
  /// quedan en lo que dan las vitaminas.
  static void _effortExp(Pkm pk, int encSpecies, int gen) {
    if ((gen != 3 && gen != 4) || pk.isEgg || EffortRules.vitaminsOnly(pk.evs)) return;
    final base = Species.expForLevel(encSpecies, max(1, pk.metLevel));
    final need = EffortRules.requiredExp(pk.evs, OriginGames.generation(pk.version) ?? gen, gen);
    if (pk.exp - base >= need) return;
    final level = pk.level;
    final maxExp = level >= 100 ? Species.expForLevel(pk.species, 100) : Species.expForLevel(pk.species, level + 1) - 1;
    if (base + need <= maxExp) {
      pk.exp = base + need;
    } else {
      pk.setEvs([for (final v in pk.evs) min(100, (v ~/ 10) * 10)]);
    }
  }

  static bool _babyChain(int species, int form, GameVersion game) {
    final chain = SpeciesForms.evolutionChain(species, form, game);
    return chain.length > 1 && _babies.contains(chain.last.$1);
  }

  static const _babies = {172, 173, 174, 175, 236, 238, 239, 240, 298, 360, 406, 433, 438, 439, 440, 446, 447, 458};

  static void _zaPlus(Pkm pk, GameVersion game) {
    for (var round = 0; round < 2; round++) {
      for (final i in Legality.check(pk, game)) {
        if (i.fix != null && (i.code == LegalityCode.plusMoveMissing || i.code == LegalityCode.plusMoveInvalid)) {
          final fixed = Legality.applyFix(pk, i, game);
          if (fixed != null) pk.data.setAll(0, fixed.data);
        }
      }
    }
  }

  /// Especies cuya forma la fija el objeto equipado (Placas de Arceus, Módulos de Genesect, Memorias de
  /// Silvally, Orbe Platino…): PKHeX exige ese objeto, no se puede cambiar.
  static bool _formItemLocked(int species, int form) =>
      species == 493 || species == 649 || species == 773 || ((species == 487 || species == 483 || species == 484) && form == 1) ||
      ((species == 888 || species == 889) && form == 1) || species == 1017;

  /// Los movimientos de nivel más recientes que un salvaje de [level] habría aprendido (los últimos primero).
  static List<int> _latestLevelMoves(GameDataTable table, int species, int form, int level, GameVersion game) {
    final out = <int>[];
    for (final (sp, fo) in SpeciesForms.evolutionChain(species, form, game)) {
      final lm = [for (final m in table.levelUpMoves(sp, fo)) if (m.level <= level) m]..sort((a, b) => b.level.compareTo(a.level));
      for (final m in lm) {
        if (!out.contains(m.move)) out.add(m.move);
      }
    }
    return out;
  }

  /// IV del modo libre: los del usuario, con los 31 que exige el encuentro (IV perfectos mínimos medidos con PKHeX).
  static List<int> _freeIvs(_Cand c, List<int> want, List<int> tplIvs, PkFormat f) {
    final ivs = [for (final v in want) v.clamp(0, f.maxIv)];
    // Sin medida de PKHeX para un estático de Gen 6+ (sus IV los fija el juego): los de la plantilla.
    if (c.entry!.minPerfectIvs == null && c.source != LzSource.egg && f.generation >= 6) return [...tplIvs];
    // Con variocolor la medida (hecha sin él) se queda corta en algunos encuentros: se pide al menos lo que lleva la plantilla.
    final tplPerfect = c.source != LzSource.egg && f.generation >= 6 ? tplIvs.where((v) => v == f.maxIv).length.clamp(0, 3) : 0;
    final need = max(c.entry!.minPerfectIvs ?? 0, tplPerfect).clamp(0, 6);
    final have = ivs.where((v) => v == f.maxIv).length;
    if (have < need) {
      final idx = [for (var i = 0; i < 6; i++) i]..sort((a, b) => ivs[b].compareTo(ivs[a]));
      var missing = need - have;
      for (final i in idx) {
        if (missing == 0) break;
        if (ivs[i] != f.maxIv) {
          ivs[i] = f.maxIv;
          missing--;
        }
      }
    }
    return ivs;
  }

  static List<int> _normalizeEvs(List<int> evs, int maxEv) {
    final out = [for (final v in evs) v.clamp(0, maxEv)];
    var total = out.fold(0, (a, b) => a + b);
    while (total > 510) {
      var big = 0;
      for (var i = 1; i < 6; i++) {
        if (out[i] > out[big]) big = i;
      }
      final cut = min(out[big], total - 510);
      out[big] -= cut;
      total -= cut;
    }
    return out;
  }

  /// Let's Go: cada subida de nivel da un valor de despertar a una estadística «al azar» (PKHeX
  /// `SetExpectedMinimumAVs`). Sin reproducir ese reparto, cada estadística lleva al menos tantos
  /// como niveles subidos desde el encuentro (el máximo posible de cualquiera): siempre es válido.
  static void _awakening(Pkm pk, LzWanted w, int level) {
    final gained = max(0, level - pk.metLevel);
    final want = w.avs ?? pk.avs;
    for (var i = 0; i < 6; i++) {
      pk.setAv(i, max(gained, i < want.length ? want[i] : 0).clamp(0, 200));
    }
  }

  /// Gen 1–2: DV (el variocolor y el género de Gen 2 salen de ellos).
  static void _gbDvs(Pkm pk, LivingDexEntry e, _Plan plan, List<int> ivsWanted, Random rnd, Set<LzTrait> lost) {
    final wantShiny = plan.shiny && e.shinyMode != null;
    if (plan.shiny && !wantShiny) lost.add(LzTrait.shiny);
    pk.setIvs([for (final v in ivsWanted) v.clamp(0, 15)]);
    if (wantShiny && !pk.isShiny) {
      final ivs = pk.ivs;
      final gender = pk.gender;
      const atks = [2, 3, 6, 7, 10, 11, 14, 15];
      var ok = false;
      for (final a in [...atks]..shuffle(rnd)) {
        pk.setIvs([0, a, 10, 10, 10, 10]);
        if (pk.format == PkFormat.pk2 && pk.gender != gender) continue;
        ok = true;
        break;
      }
      if (!ok) {
        pk.setIvs(ivs);
        lost.add(LzTrait.shiny);
      }
    } else if (!plan.shiny && pk.isShiny) {
      final ivs = pk.ivs;
      ivs[2] = (ivs[2] + 1) & 15;
      pk.setIvs(ivs);
    }
    final g = plan.gender;
    if (g != null && pk.format == PkFormat.pk2 && pk.gender != g) {
      final before = pk.isShiny;
      pk.gender = g;
      if (pk.gender != g) lost.add(LzTrait.gender);
      if (before && !pk.isShiny) lost.add(LzTrait.shiny);
    }
  }

  /// Gen 6+: movimientos recordables de un huevo (PKHeX `MoveBreed`): primero los del nivel 1 que deja
  /// al nacer (los últimos que quepan), después los heredados; si sobra sitio, entran todos los del nivel 1.
  static void _setEggRelearn(Pkm pk, GameVersion game, LegalMoves legal, List<int> chosen, int eggSpecies) {
    final eggMoves = [for (final m in chosen) if (legal.eggOnly(m)) m];
    final base = LegalMoves.eggBaseMoves(game, pk.species, pk.form, eggSpecies, eggMoves);
    final keep = min(base.length, 4 - eggMoves.length);
    final rel = [...base.sublist(base.length - keep), ...eggMoves];
    for (var i = 0; i < 4; i++) {
      pk.setRelearnMove(i, i < rel.length ? rel[i] : 0);
    }
  }

  // ------------------------------------------------------------ resultados

  static LegalizeResult _success(_Attempt a, Pkm? original, LzWanted w, GameVersion game, DataLanguage lang,
      {Set<LzTrait> sacrificed = const {}}) {
    final pk = a.pk;
    final kept = _keptTraits(w, pk, game)..removeAll(sacrificed);
    final changes = original == null ? const <LzChange>[] : LzDiff.between(original, pk, game, lang);
    return LegalizeResult(
      original: original ?? pk,
      pokemon: pk,
      encounter: _encounterOf(a, pk),
      kept: kept,
      changes: changes,
    );
  }

  static LzEncounter _encounterOf(_Attempt a, Pkm pk) => LzEncounter(
        source: a.cand.source,
        species: (a.cand.entry?.encounterSpecies ?? 0) == 0 ? pk.species : a.cand.entry!.encounterSpecies,
        location: pk.format.isGameBoy ? 0 : (pk.isEgg ? pk.metLocation : pk.metLocation),
        level: pk.format.isGameBoy ? 0 : pk.metLevel,
        version: pk.format.isGameBoy ? 0 : pk.version,
        eventTitle: a.cand.gift?.title,
      );

  /// Lo que de [original] se conserva en [result] (para el «Se mantiene» de una alternativa).
  static Set<LzTrait> keptTraits(Pkm original, Pkm result, GameVersion game, {Set<LzTrait> sacrificed = const {}}) =>
      _keptTraits(LzWanted.fromPkm(original), result, game)..removeAll(sacrificed);

  static Set<LzTrait> _keptTraits(LzWanted w, Pkm pk, GameVersion game) {
    final kept = <LzTrait>{LzTrait.species};
    if (w.shiny && pk.isShiny) kept.add(LzTrait.shiny);
    if (pk.format.generation >= 3 && pk.nature == w.nature) kept.add(LzTrait.nature);
    if (w.moves.isNotEmpty && w.moves.toSet().difference({...pk.moves}).isEmpty) kept.add(LzTrait.moves);
    if (w.item != 0 && pk.heldItem == w.item) kept.add(LzTrait.item);
    if (w.evs.any((v) => v != 0) && _listEq(pk.evs, w.evs)) kept.add(LzTrait.evs);
    if (w.nickname != null && pk.isNicknamed && pk.nickname == w.nickname) kept.add(LzTrait.nickname);
    if (pk.format.generation >= 3 && w.abilitySlot != null) {
      final abil = pk.dataGame == null ? const <int>[] : (GameDataTable.forGame(pk.dataGame!).entry(pk.species, pk.form)?.abilities ?? const <int>[]);
      final a = abil.isEmpty ? 0 : abil[w.abilitySlot!.clamp(0, abil.length - 1)];
      if (pk.abilitySlot == w.abilitySlot || (a != 0 && a == pk.ability)) kept.add(LzTrait.ability);
    }
    if (w.gender != null && pk.gender == w.gender) kept.add(LzTrait.gender);
    if (_listEq(pk.ivs, w.ivs)) kept.add(LzTrait.ivs);
    return kept;
  }

  static bool _listEq(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  // ------------------------------------------------------------ alternativas

  static const _traitOrder = [LzTrait.moves, LzTrait.shiny, LzTrait.ability, LzTrait.nature, LzTrait.gender, LzTrait.item];

  static LzBlock _blockOf(LzTrait t) => switch (t) {
        LzTrait.moves => LzBlock.moves,
        LzTrait.shiny => LzBlock.shiny,
        LzTrait.nature => LzBlock.nature,
        LzTrait.gender => LzBlock.gender,
        LzTrait.ability => LzBlock.ability,
        LzTrait.item => LzBlock.item,
        _ => LzBlock.noEncounter,
      };

  static LzAlternativeKind _kindOf(Set<LzTrait> s, bool otherEncounter) {
    if (s.isEmpty) return LzAlternativeKind.otherEncounter;
    for (final t in _traitOrder) {
      if (s.contains(t)) {
        return switch (t) {
          LzTrait.moves => LzAlternativeKind.replaceMoves,
          LzTrait.shiny => LzAlternativeKind.dropShiny,
          LzTrait.ability => LzAlternativeKind.changeAbility,
          LzTrait.nature => LzAlternativeKind.changeNature,
          LzTrait.gender => LzAlternativeKind.changeGender,
          _ => LzAlternativeKind.dropItem,
        };
      }
    }
    return LzAlternativeKind.otherEncounter;
  }

  static LegalizeResult _blocked(List<_Attempt> attempts, Pkm? original, LzWanted w, GameVersion game,
      DataLanguage lang, Random rnd, DateTime today) {
    final empty = original ?? attempts.first.pk;
    final table = GameDataTable.forGame(game);
    // Causas: las del intento con menos pérdidas.
    final byLoss = [...attempts]..sort((a, b) {
        final d = a.lost.length.compareTo(b.lost.length);
        return d != 0 ? d : _cost(a, original).compareTo(_cost(b, original));
      });
    final best = byLoss.first;
    final blocks = {for (final t in best.lost) _blockOf(t)};
    final blockedMoves = {...best.lostMoves};

    final alts = <LzAlternative>[];
    final seen = <String>{};
    for (final a in byLoss) {
      if (a.lost.isEmpty && !a.legal) continue; // sin pérdidas pero ilegal por otra causa: no sirve
      // Alternativas con eventos reales, la línea de Wurmple (la forma la fija el EC) y los Pokémon bebé (crianza e incienso) no se
      // ofrecen: PKHeX las rechaza en combinaciones que pkcore no sabe comprobar.
      if (a.cand.gift != null || (a.pk.species >= 265 && a.pk.species <= 269) || _babies.contains(a.pk.species)) continue;
      // Se sacrifica exactamente lo que ese encuentro no puede conservar, y se vuelve a construir.
      final plan = _Plan.copy(a.plan)..strictMoves = true;
      for (final t in a.lost) {
        switch (t) {
          case LzTrait.moves:
            final legal = a.legalMoves;
            final used = {...plan.moves, ...a.pk.moves}..remove(0);
            for (final m in a.lostMoves) {
              final r = _replacement(m, legal, used, table.context, a.pk, game);
              if (r != null) {
                plan.replaced[m] = r;
                used.add(r);
              } else {
                plan.moves.remove(m);
              }
            }
          case LzTrait.shiny:
            plan.shiny = false;
          case LzTrait.nature:
            plan.nature = a.pk.format.generation >= 3 ? _natureOfTpl(a) : plan.nature;
          case LzTrait.ability:
            plan.abilitySlot = null;
          case LzTrait.gender:
            plan.gender = null;
          case LzTrait.item:
            plan.item = 0;
          default:
        }
        plan.sacrificed.add(t);
      }
      final b = _build(a.cand, plan, game, rnd, today);
      if (b == null || !b.legal) continue;
      // Lo que aún se pierde (no previsto) descalifica la alternativa.
      final extra = b.lost.difference({...plan.sacrificed});
      if (extra.isNotEmpty) continue;
      if (b.lost.any((t) => !plan.sacrificed.contains(t))) continue;
      final kind = _kindOf(plan.sacrificed, false);
      final changes = original == null ? const <LzChange>[] : LzDiff.between(original, b.pk, game, lang);
      final key = '${kind.name}|${plan.sacrificed.map((e) => e.name).toList()..sort()}|${b.cand.source.name}|${plan.replaced}';
      if (!seen.add(key)) continue;
      alts.add(LzAlternative(
        kind: kind,
        pokemon: b.pk,
        source: b.cand.source,
        changes: changes,
        movesOut: plan.replaced.keys.toList(),
        movesIn: plan.replaced.values.toList(),
        sacrificed: {...plan.sacrificed},
        location: b.pk.format.isGameBoy ? 0 : b.pk.metLocation,
        encounterLevel: b.pk.format.isGameBoy ? 0 : b.pk.metLevel,
      ));
    }
    // Menos sacrificios primero; a igualdad, el de mejor coste.
    alts.sort((x, y) => x.sacrificed.length.compareTo(y.sacrificed.length));
    // Una por tipo de sacrificio, máximo tres.
    final byKind = <String>{};
    final picked = <LzAlternative>[];
    for (final a in alts) {
      final k = a.sacrificed.map((e) => e.name).toList()..sort();
      if (byKind.add(k.join(','))) picked.add(a);
      if (picked.length == 3) break;
    }
    return LegalizeResult(
      original: empty,
      blocks: blocks.isEmpty ? {LzBlock.noEncounter} : blocks,
      blockedMoves: blockedMoves.toList(),
      alternatives: picked,
    );
  }

  static int _natureOfTpl(_Attempt a) => a.pk.nature;

  /// Movimiento legal que sustituye a [m] (el mismo tipo si se puede) y que el Pokémon no tiene ya.
  static int? _replacement(int m, LegalMoves legal, Set<int> used, String ctx, Pkm pk, GameVersion game) {
    final type = MoveData.type(m, ctx);
    int? best;
    var bestScore = -1;
    for (final cand in legal.all) {
      if (used.contains(cand) || legal.eggOnly(cand)) continue;
      // Leyendas Arceus y Z-A esperan los movimientos del encuentro: solo esos valen como sustitutos.
      final srcs = legal.sources[cand]!;
      if (!legal.basic(cand)) continue; // solo de nivel o del encuentro
      if ((game == GameVersion.legendsArceus || game == GameVersion.legendsZA) && !srcs.contains(MoveSource.encounter)) continue;
      var score = 1;
      if (MoveData.type(cand, ctx) == type) score += 4;
      if (srcs.contains(MoveSource.encounter)) score += 2;
      if (srcs.contains(MoveSource.machine)) score += 1;
      if (score > bestScore || (score == bestScore && best != null && cand < best)) {
        bestScore = score;
        best = cand;
      }
    }
    return best;
  }
}
