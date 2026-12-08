import 'dart:math';
import 'dart:typed_data';

import '../data/game_data.dart';
import '../dex/evolutions.dart';
import '../edit/save_editor.dart';
import '../edit/trade_evolution.dart';
import '../legal/legality.dart';
import '../livingdex/living_dex.dart';
import '../model/game.dart';
import '../pkm/pkm.dart';
import '../transfer/batch_transfer.dart';
import '../transfer/pk_transfer.dart';
import 'bank.dart';

/// De dónde salen los Pokémon que ya tienes: una partida del Arca o el Banco.
class OwnedSource {
  /// Una partida (con su [key] para reconocerla al guardar y los [bytes] de su última copia).
  OwnedSource.save({required this.key, required this.label, required this.game, required Uint8List this.bytes})
      : editor = SaveEditor.open(bytes),
        bank = null;

  /// El Banco entero.
  OwnedSource.bank(Bank this.bank, {this.label = 'Banco'})
      : key = 'bank',
        game = null,
        bytes = null,
        editor = null;

  final Object key;
  final String label;
  final GameVersion? game;
  final Uint8List? bytes;
  final SaveEditor? editor;
  final Bank? bank;

  bool get isBank => bank != null;
}

/// Un Pokémon del conjunto con su lugar.
class OwnedMon {
  OwnedMon(this.source, this.pk, {this.slot, this.bankRef});
  final OwnedSource source;
  final Pkm pk;
  final SlotRef? slot;
  final BankRef? bankRef;

  GameVersion get game => source.isBank ? bankSlotGame! : source.game!;
  GameVersion? bankSlotGame;
}

/// Por qué una especie no se pudo colocar.
enum OwnedDexMissing {
  /// No tienes ningún Pokémon de esa especie (ni uno que evolucione a ella por intercambio) que se pueda llevar.
  notOwned,

  /// Lo tienes pero no se puede llevar a este juego (generación anterior, ilegal tras convertirlo…).
  cannotMove,

  /// No hay sitio para colocarla en las cajas elegidas.
  noRoom,
}

class OwnedDexMiss {
  const OwnedDexMiss(this.species, this.form, this.reason);
  final int species, form;
  final OwnedDexMissing reason;
}

/// Un paso del plan: colocar una especie en su hueco (o dejarla donde ya está).
class OwnedDexStep {
  OwnedDexStep({
    required this.species,
    required this.form,
    required this.target,
    this.from,
    this.result,
    this.evolution,
    this.alreadyThere = false,
    this.losesItem = 0,
  });
  final int species, form;

  /// Hueco del save de destino.
  final SlotRef target;

  /// El Pokémon que se mueve (null si ya estaba en su hueco).
  final OwnedMon? from;

  /// Cómo queda en el destino (convertido y, si hace falta, evolucionado).
  final Pkm? result;
  final TradeEvolutionOption? evolution;
  final bool alreadyThere;

  /// Objeto que la conversión le quita y que no vuelve a ninguna mochila (solo si sale del Banco); 0 si ninguno.
  final int losesItem;

  bool get fromTarget => from != null && from!.source.key == 'target';
}

/// Plan de armar la Living Dex de [targetGame] con los Pokémon que ya tienes.
class OwnedDexPlan {
  OwnedDexPlan({
    required this.targetGame,
    required this.startBox,
    required this.total,
    required this.steps,
    required this.missing,
    required this.relocations,
    required this.compact,
    this.excludedSpecies = 0,
  });
  final GameVersion targetGame;
  final int startBox;

  /// Especies del Pokédex nacional que el plan deja fuera porque no se pueden conseguir en el juego (singulares de evento,
  /// versión contraria…): [total] ya no las cuenta.
  final int excludedSpecies;

  /// Especies del Pokédex del juego (los huecos del plan).
  final int total;
  final List<OwnedDexStep> steps;
  final List<OwnedDexMiss> missing;

  /// Pokémon del propio save de destino que estorban en un hueco de la Living Dex y se apartan: (de, a).
  final List<(SlotRef, SlotRef)> relocations;

  /// Gen 1/2: las cajas son listas sin huecos; los Pokémon se añaden en orden de Pokédex tras lo que ya hay.
  final bool compact;

  List<OwnedDexStep> get kept => [for (final s in steps) if (s.alreadyThere) s];
  List<OwnedDexStep> get moves => [for (final s in steps) if (!s.alreadyThere) s];
  List<OwnedDexStep> get evolutions => [for (final s in moves) if (s.evolution != null) s];

  /// Pokémon que se traen de otras partidas o del Banco.
  List<OwnedDexStep> get fetched => [for (final s in moves) if (!s.fromTarget) s];
  int get have => steps.length;
  bool get isEmpty => moves.isEmpty && relocations.isEmpty;
}

/// Archivos resultantes de aplicar el plan.
class OwnedDexOutput {
  const OwnedDexOutput({required this.target, required this.sources, required this.bankBoxes, required this.moved, required this.evolved});
  final Uint8List target;

  /// Saves de origen que cambian (clave de [OwnedSource.key] → bytes nuevos).
  final Map<Object, Uint8List> sources;
  final List<BankBox> bankBoxes;
  final int moved;
  final int evolved;
}

/// Living Dex con lo que ya tienes (2.7): ordena una caja por número de Pokédex con Pokémon reales tuyos del Banco y de
/// otras partidas. No genera ninguno; usa la evolución por intercambio de la 2.5 cuando falta una evolución y se tiene
/// la anterior; lista lo que falta. Nada se escribe hasta aplicar; entonces cada save cambia como una copia nueva.
abstract final class OwnedLivingDex {
  static OwnedDexPlan plan({
    required SaveEditor target,
    required GameVersion targetGame,
    required List<OwnedSource> sources,
    int startBox = 0,
    int language = 2,
    DataLanguage dataLang = DataLanguage.es,
    DateTime? today,
    Random? random,
    bool includeForms = false,
  }) {
    final dexPlan = LivingDex.plan(target);
    final dex = [
      for (final s in dexPlan.slots)
        if (includeForms || s.form == 0) (s.species, s.form),
    ];
    final inDex = {for (final d in dex) d.$1};
    final excludedSpecies = {for (final e in dexPlan.excluded) if (!inDex.contains(e.species)) e.species}.length;
    final per = target.boxSlotCount;
    final gb = target.format.isGameBoy;
    final trainer = target.readTrainer();
    final tt = TransferTrainer(name: trainer.name, tid: trainer.tid, sid: trainer.sid, gender: trainer.gender ?? 0, language: language);
    final destJapanese = gb && target.party.isNotEmpty && target.party.first.japanese;
    final rnd = random ?? Random();

    // Pool: lo del Banco y de otras partidas (solo cajas) y lo que ya hay en las cajas del destino.
    final targetSource = OwnedSource.save(key: 'target', label: 'target', game: targetGame, bytes: target.build());
    final pool = <OwnedMon>[];
    void addSave(OwnedSource s, SaveEditor ed) {
      for (var b = 0; b < ed.boxCount; b++) {
        for (var i = 0; i < ed.boxSlotCount; i++) {
          final r = SlotRef.box(b, i);
          if (ed.isSlotLocked(r)) continue;
          final pk = ed.get(r);
          if (pk != null && !pk.isEgg) pool.add(OwnedMon(s, pk, slot: r));
        }
      }
    }

    addSave(targetSource, target);
    for (final s in sources) {
      if (s.isBank) {
        for (final (ref, slot) in s.bank!.all) {
          final pk = slot.toPkm();
          if (!pk.isEgg) pool.add(OwnedMon(s, pk, bankRef: ref)..bankSlotGame = slot.game);
        }
      } else {
        addSave(s, s.editor!);
      }
    }

    SlotRef refAt(int i) => SlotRef.box(startBox + i ~/ per, i % per);
    final capacityPositions = (target.boxCount - startBox) * per;
    final used = <OwnedMon>{};
    final steps = <int, OwnedDexStep>{};
    final missing = <OwnedDexMiss>[];
    final noRoom = <int>{};

    // 1) Lo que ya está en su sitio.
    if (!gb) {
      for (var i = 0; i < dex.length; i++) {
        if (i >= capacityPositions) {
          noRoom.add(i);
          continue;
        }
        final at = pool.where((m) => m.source.key == 'target' && m.slot == refAt(i)).firstOrNull;
        if (at != null && at.pk.species == dex[i].$1 && at.pk.form == dex[i].$2) {
          steps[i] = OwnedDexStep(species: dex[i].$1, form: dex[i].$2, target: refAt(i), alreadyThere: true);
          used.add(at);
        }
      }
    }

    // Convierte y valida un candidato para el juego de destino; null si no se puede.
    ({Pkm pk, TradeEvolutionOption? evo, int loses})? prepare(OwnedMon m, int species, int form) {
      final pk = m.pk;
      if (m.source.key == 'target') {
        // Ya está en el save de destino: sin conversión (si es una evolución por intercambio, se hace aquí).
        if (pk.species == species && pk.form == form) return (pk: pk, evo: null, loses: 0);
        final opts = TradeEvolution.options(pk..dataGame = targetGame, targetGame).where((o) => o.toSpecies == species && o.toForm == form);
        if (opts.isEmpty) return null;
        final ev = TradeEvolution.evolve(pk, opts.first, targetGame, trainer: trainer);
        if (!_ok(ev, targetGame, dataLang)) return null;
        return (pk: ev, evo: opts.first, loses: 0);
      }
      final r = PkTransfer.convert(pk, m.game, targetGame, trainer: tt, today: today, random: rnd, destJapanese: destJapanese);
      if (!r.ok) return null;
      var out = r.pk!;
      if (out.format.isGameBoy) {
        final evolved = TradeEvolution.evolveOnTrade(out, targetGame, trainer);
        if (evolved != null) out = evolved;
      }
      TradeEvolutionOption? evo;
      if (out.species != species || out.form != form) {
        final opts = TradeEvolution.options(out..dataGame = targetGame, targetGame).where((o) => o.toSpecies == species && o.toForm == form);
        if (opts.isEmpty) return null;
        evo = opts.first;
        out = TradeEvolution.evolve(out, evo, targetGame, trainer: trainer);
      }
      if (out.species != species || out.form != form) return null;
      if (!_ok(out, targetGame, dataLang)) return null;
      final dropped = pk.heldItem != 0 && out.heldItem == 0 && pk.format != out.format ? pk.heldItem : 0;
      return (pk: out, evo: evo, loses: m.source.isBank ? dropped : 0);
    }

    int score(OwnedMon m, int species) {
      var s = 0;
      if (m.source.key == 'target') s += 1000;
      if (!m.source.isBank && m.pk.format == target.format) s += 100; // sin conversión
      if (m.pk.isShiny) s += 10;
      s += m.pk.level ~/ 20;
      return -s;
    }

    final cannotMove = <int>{};
    // 2) Exactos y 3) evoluciones por intercambio (primero los exactos de todas las especies).
    for (final pass in [0, 1]) {
      for (var i = 0; i < dex.length; i++) {
        if (steps.containsKey(i) || noRoom.contains(i)) continue;
        final (sp, form) = dex[i];
        final cands = pool.where((m) {
          if (used.contains(m)) return false;
          if (pass == 0) return m.pk.species == sp && m.pk.form == form;
          return m.pk.species != sp && _evolvesToByTrade(m.pk, sp, form);
        }).toList()
          ..sort((a, b) => score(a, sp).compareTo(score(b, sp)));
        var any = false;
        for (final m in cands) {
          any = true;
          final p = prepare(m, sp, form);
          if (p == null) continue;
          used.add(m);
          steps[i] = OwnedDexStep(
            species: sp,
            form: form,
            target: gb ? const SlotRef.box(0, 0) : refAt(i),
            from: m,
            result: p.pk,
            evolution: p.evo,
            losesItem: p.loses,
          );
          break;
        }
        if (pass == 0 && any && !steps.containsKey(i)) cannotMove.add(i);
      }
    }

    // 4) Los estorbos del destino (Pokémon en un hueco de la Living Dex que no es suyo) se apartan fuera del rango.
    final relocations = <(SlotRef, SlotRef)>[];
    if (!gb) {
      final dexRange = {for (var i = 0; i < dex.length && i < capacityPositions; i++) refAt(i)};
      final leaving = <SlotRef>{for (final s in steps.values) if (s.fromTarget) s.from!.slot!};
      final taken = <SlotRef>{...dexRange};
      SlotRef? freeOutside() {
        for (var b = 0; b < target.boxCount; b++) {
          for (var i = 0; i < per; i++) {
            final r = SlotRef.box(b, i);
            if (taken.contains(r) || target.isSlotLocked(r)) continue;
            if (target.get(r) == null || leaving.contains(r)) {
              taken.add(r);
              return r;
            }
          }
        }
        return null;
      }

      final ordered = steps.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
      for (final e in ordered) {
        final s = e.value;
        if (s.alreadyThere) continue;
        final occ = target.get(s.target);
        final occupied = occ != null && !leaving.contains(s.target) && !(s.fromTarget && s.from!.slot == s.target);
        if (!occupied) continue;
        final room = freeOutside();
        if (room == null) {
          steps.remove(e.key);
          noRoom.add(e.key);
          used.remove(s.from);
          continue;
        }
        relocations.add((s.target, room));
        leaving.add(s.target);
      }
    }

    for (var i = 0; i < dex.length; i++) {
      if (steps.containsKey(i)) continue;
      final reason = noRoom.contains(i)
          ? OwnedDexMissing.noRoom
          : (cannotMove.contains(i) ? OwnedDexMissing.cannotMove : OwnedDexMissing.notOwned);
      missing.add(OwnedDexMiss(dex[i].$1, dex[i].$2, reason));
    }
    // En Gen 1/2 (cajas sin huecos) los pasos se numeran en orden de Pokédex a continuación de lo que ya hay.
    final ordered = steps.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    final outSteps = <OwnedDexStep>[];
    if (gb) {
      var n = 0;
      for (final e in ordered) {
        final s = e.value;
        // cuenta lo que ya hay en el destino
        outSteps.add(OwnedDexStep(
          species: s.species,
          form: s.form,
          target: SlotRef.box(startBox + n ~/ per, n % per),
          from: s.from,
          result: s.result,
          evolution: s.evolution,
          alreadyThere: s.alreadyThere,
          losesItem: s.losesItem,
        ));
        n++;
      }
    } else {
      outSteps.addAll(ordered.map((e) => e.value));
    }
    return OwnedDexPlan(
      targetGame: targetGame,
      startBox: startBox,
      total: dex.length,
      steps: outSteps,
      missing: missing,
      relocations: relocations,
      compact: gb,
      excludedSpecies: excludedSpecies,
    );
  }

  static bool _ok(Pkm pk, GameVersion game, DataLanguage lang) =>
      Legality.check(pk, game, lang: lang).every((i) => i.severity != LegalitySeverity.warning);

  static bool _evolvesToByTrade(Pkm pk, int species, int form) {
    // Solo la evolución directa por intercambio (una cadena de dos pasos no se completa de golpe).
    return Evolutions.from(pk.species, pk.form).any((st) =>
        (st.kind == EvolutionKind.trade || st.kind == EvolutionKind.tradeItem) && st.method != 7 && st.to == species && st.toForm == form);
  }

  /// Aplica el plan y devuelve los archivos nuevos (el destino, los saves de origen que cambian y las cajas del Banco).
  static OwnedDexOutput apply(OwnedDexPlan plan, Uint8List targetBytes, List<OwnedSource> sources, {DateTime? now}) {
    final ed = SaveEditor.open(targetBytes);
    final at = (now ?? DateTime.now()).toUtc();
    final changedSaves = <Object, SaveEditor>{};
    final changedBank = <String, BankBox>{};
    final returned = <Object, Map<int, int>>{};
    var evolved = 0;
    final moves = plan.moves;
    // 1) Se vacían los huecos de origen dentro del propio destino y los estorbos.
    final byKey = {for (final s in sources) s.key: s};
    final targetLeaving = [for (final s in moves) if (s.fromTarget) s.from!.slot!];
    final pending = <SlotRef, Pkm?>{};
    for (final (from, to) in plan.relocations) {
      final pk = ed.get(from);
      if (pk != null) {
        pending[to] = pk;
        pending[from] = null;
      }
    }
    for (final r in targetLeaving) {
      pending.putIfAbsent(r, () => null);
    }
    if (plan.compact) {
      // Cajas sin huecos: se añaden al final de la primera caja con sitio, en orden.
      for (final s in moves) {
        final ref = ed.firstEmptyBoxSlot(plan.startBox);
        if (ref == null) throw const SaveEditException('No hay sitio en las cajas.');
        ed.set(ref, s.result!);
      }
    } else {
      for (final e in pending.entries) {
        if (e.value == null) ed.set(e.key, null);
      }
      for (final e in pending.entries) {
        if (e.value != null) ed.set(e.key, e.value);
      }
      for (final s in moves) {
        ed.set(s.target, s.result!);
      }
    }
    // 2) Se quitan de su origen (de atrás adelante) y los objetos devueltos vuelven a la mochila.
    final bySource = <Object, List<OwnedDexStep>>{};
    for (final s in moves) {
      if (s.evolution != null) evolved++;
      if (s.fromTarget) continue;
      bySource.putIfAbsent(s.from!.source.key, () => []).add(s);
    }
    for (final e in bySource.entries) {
      final src = byKey[e.key]!;
      if (src.isBank) {
        for (final s in e.value) {
          final r = s.from!.bankRef!;
          final box = changedBank.putIfAbsent(r.boxId, () => src.bank!.box(r.boxId)!);
          box.slots[r.slot] = null;
          box.updatedAt = at;
        }
      } else {
        final se = changedSaves.putIfAbsent(e.key, () => SaveEditor.open(src.bytes!));
        final order = [...e.value]..sort((a, b) => b.from!.slot!.slot.compareTo(a.from!.slot!.slot));
        final back = <int, int>{};
        for (final s in order) {
          final pk = s.from!.pk;
          final dropped = pk.heldItem != 0 && s.result!.heldItem == 0 && pk.format != s.result!.format ? pk.heldItem : 0;
          se.set(s.from!.slot!, null);
          if (dropped != 0) back[dropped] = (back[dropped] ?? 0) + 1;
        }
        if (back.isNotEmpty) returned[e.key] = back;
      }
    }
    for (final e in returned.entries) {
      BatchTransfer.returnToBag(changedSaves[e.key]!, byKey[e.key]!.game!, e.value);
    }
    final out = ed.buildVerified();
    // Validación final de lo escrito en el destino.
    final check = SaveEditor.open(out);
    for (final s in plan.fetched) {
      final wr = plan.compact ? _findCompact(check, s.result!) : s.target;
      final w = wr == null ? null : check.get(wr);
      if (w == null || w.species != s.species) throw SaveEditException('No se pudo escribir ${s.species} en ${s.target}.');
      final bad = Legality.check(w, plan.targetGame).where((x) => x.severity == LegalitySeverity.warning);
      if (bad.isNotEmpty) throw SaveEditException('El resultado de ${s.target} no pasa el validador de legalidad.');
    }
    return OwnedDexOutput(
      target: out,
      sources: {for (final e in changedSaves.entries) e.key: e.value.buildVerified()},
      bankBoxes: changedBank.values.toList(),
      moved: moves.length,
      evolved: evolved,
    );
  }

  static SlotRef? _findCompact(SaveEditor ed, Pkm pk) {
    for (var b = 0; b < ed.boxCount; b++) {
      for (var s = 0; s < ed.boxSlotCount; s++) {
        final p = ed.get(SlotRef.box(b, s));
        if (p != null && p.pid == pk.pid && p.species == pk.species && p.exp == pk.exp) return SlotRef.box(b, s);
      }
    }
    return null;
  }
}
