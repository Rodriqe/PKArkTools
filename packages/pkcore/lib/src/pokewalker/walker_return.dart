import 'dart:typed_data';

import '../edit/save_editor.dart';
import '../model/game.dart';
import '../pkm/pkm.dart';
import '../util/bytes.dart';
import 'walker_data.dart';
import 'walker_rules.dart';
import 'walker_session.dart';

/// Motivos por los que un paseo no se puede entregar a una copia.
enum WalkProblem {
  /// La copia no es de HeartGold/SoulSilver.
  notHgss,

  /// La copia está dañada y se abre en solo lectura.
  readOnly,

  /// La copia es de otro entrenador (otro nombre, TID o SID).
  otherTrainer,

  /// El Pokémon que salió a pasear ya no está en la copia.
  walkerMissing,

  /// No hay huecos libres en las cajas para las capturas.
  noBoxSpace,

  /// Un objeto no tiene bolsillo en este juego.
  noPouch,

  /// El bolsillo del objeto está lleno (sin hueco libre o con 999).
  pouchFull,

  /// El paseo ya se entregó.
  alreadyReturned,
}

class WalkProblemInfo {
  const WalkProblemInfo(this.problem, {this.item, this.pouch});
  final WalkProblem problem;

  /// Objeto afectado ([WalkProblem.noPouch], [WalkProblem.pouchFull]).
  final int? item;
  final String? pouch;

  @override
  String toString() => 'WalkProblem.${problem.name}${item == null ? '' : ' (objeto $item)'}';
}

/// Pokémon capturado y el hueco de caja donde irá.
class CaptureDestination {
  const CaptureDestination(this.pk, this.ref);
  final Pkm pk;
  final SlotRef ref;

  /// Caja (1–18) para mostrarla.
  int get boxNumber => ref.box + 1;
}

/// Objeto y el bolsillo del juego donde irá.
class ItemDestination {
  const ItemDestination(this.item, this.pouch);
  final int item;
  final String pouch;
}

/// Qué pasará (o pasó) al entregar un paseo a una copia de HGSS.
class WalkReturnPlan {
  WalkReturnPlan();

  final List<WalkProblemInfo> problems = [];
  bool get ok => problems.isEmpty;

  /// Hueco del Pokémon que paseó (donde se queda).
  SlotRef? walkerAt;
  Pkm? walkerBefore;
  Pkm? walkerAfter;
  int expGained = 0;
  int levelBefore = 0, levelAfter = 0;
  int friendshipBefore = 0, friendshipAfter = 0;

  final List<CaptureDestination> captures = [];
  final List<ItemDestination> items = [];

  int wattsBefore = 0, wattsAfter = 0;
  int stepsBefore = 0, stepsAfter = 0;

  /// Rutas cuyo bit se enciende en el save con los vatios acumulados nuevos.
  final List<int> newCourses = [];

  /// De ellas, las que antes del paseo no estaban disponibles (las que se anuncian al usuario).
  final List<int> announcedCourses = [];

  bool get leveledUp => levelAfter > levelBefore;
  Set<int> get boxesUsed => {for (final c in captures) c.boxNumber};
}

/// Entrega de un paseo a una copia de HeartGold/SoulSilver.
///
/// El Pokémon que paseó sigue en su hueco con la EXP, el nivel y la amistad actualizados (no aprende
/// movimientos al subir de nivel ni evoluciona: así vuelve del Pokéwalker real); las capturas van a los
/// primeros huecos libres de las cajas; los objetos, a su bolsillo; los vatios y los pasos, a los campos del
/// juego, y las rutas nuevas se desbloquean. Si algo no cabe, no se escribe nada ([WalkReturnPlan.problems]).
abstract final class WalkReturn {
  static WalkReturnPlan plan(Uint8List save, WalkSession s) => _run(save, s, null, DateTime.now()).$1;

  /// Escribe el paseo en una copia nueva de [save] (los bytes originales no cambian). Lanza
  /// [SaveEditException] con los problemas si no se puede entregar.
  static ({Uint8List bytes, WalkReturnPlan plan}) apply(Uint8List save, WalkSession s, {DateTime? now}) {
    final out = _run(save, s, true, now ?? DateTime.now());
    if (!out.$1.ok) throw SaveEditException('No se puede entregar el paseo: ${out.$1.problems.join(', ')}');
    return (bytes: out.$2!, plan: out.$1);
  }

  static (WalkReturnPlan, Uint8List?) _run(Uint8List save, WalkSession s, bool? write, DateTime now) {
    final plan = WalkReturnPlan();
    if (s.status == WalkStatus.returned) plan.problems.add(const WalkProblemInfo(WalkProblem.alreadyReturned));
    final SaveEditor ed;
    try {
      ed = SaveEditor.open(save);
    } on Object {
      plan.problems.add(const WalkProblemInfo(WalkProblem.notHgss));
      return (plan, null);
    }
    final block = ed.pokewalker;
    if (ed.game != GameVersion.heartGoldSoulSilver || block == null) {
      plan.problems.add(const WalkProblemInfo(WalkProblem.notHgss));
      return (plan, null);
    }
    if (ed.readOnly) plan.problems.add(const WalkProblemInfo(WalkProblem.readOnly));
    final tr = ed.readTrainer();
    final t = s.trainer;
    if (tr.name != t.name || tr.tid != t.tid || tr.sid != t.sid) plan.problems.add(const WalkProblemInfo(WalkProblem.otherTrainer));

    // 1) El Pokémon que paseó: el mismo (PID, TID, SID, especie), en su hueco o donde esté ahora.
    final target = s.walker;
    bool same(Pkm? p) => p != null && p.pid == target.pid && p.species == target.species && p.tid == target.tid && p.sid == target.sid;
    SlotRef? at;
    final origin = s.originBox < 0 ? SlotRef.party(s.originSlot) : SlotRef.box(s.originBox, s.originSlot);
    if (same(ed.get(origin))) {
      at = origin;
    } else {
      for (var i = 0; i < ed.partyCount && at == null; i++) {
        if (same(ed.get(SlotRef.party(i)))) at = SlotRef.party(i);
      }
      for (var b = 0; b < ed.boxCount && at == null; b++) {
        for (var i = 0; i < ed.boxSlotCount && at == null; i++) {
          if (same(ed.readBoxSlot(b, i))) at = SlotRef.box(b, i);
        }
      }
    }
    if (at == null) {
      plan.problems.add(const WalkProblemInfo(WalkProblem.walkerMissing));
    } else {
      final before = ed.get(at)!;
      final after = before.clone();
      final exp = WalkerRules.walkExp(before.species, before.exp, s.steps);
      after.exp = exp.newExp;
      final leveled = exp.newLevel > exp.oldLevel;
      after.friendship = WalkerRules.friendshipAfter(before.friendship, s.steps, leveledUp: leveled);
      if (at.isParty) _refreshParty(after, before);
      plan.walkerAt = at;
      plan.walkerBefore = before;
      plan.walkerAfter = after;
      plan.expGained = exp.gained;
      plan.levelBefore = exp.oldLevel;
      plan.levelAfter = exp.newLevel;
      plan.friendshipBefore = before.friendship;
      plan.friendshipAfter = after.friendship;
    }

    // 2) Capturas: primeros huecos libres de las cajas.
    final free = <SlotRef>[];
    for (var b = 0; b < ed.boxCount && free.length < s.captures.length; b++) {
      for (var i = 0; i < ed.boxSlotCount && free.length < s.captures.length; i++) {
        final ref = SlotRef.box(b, i);
        if (!ed.isSlotLocked(ref) && ed.readBoxSlot(b, i) == null) free.add(ref);
      }
    }
    if (free.length < s.captures.length) {
      plan.problems.add(const WalkProblemInfo(WalkProblem.noBoxSpace));
    } else {
      for (var i = 0; i < s.captures.length; i++) {
        plan.captures.add(CaptureDestination(s.captures[i].pk, free[i]));
      }
    }

    // 3) Objetos: su bolsillo, con hueco o con cantidad libre.
    final pouches = ed.readInventory();
    final updated = <String, List<InventoryItem>>{};
    if (pouches == null) {
      if (s.items.isNotEmpty) plan.problems.add(WalkProblemInfo(WalkProblem.noPouch, item: s.items.first));
    } else {
      for (final item in s.items) {
        final pouch = pouches.where((p) => p.legalItems.contains(item)).firstOrNull;
        if (pouch == null) {
          plan.problems.add(WalkProblemInfo(WalkProblem.noPouch, item: item));
          continue;
        }
        final list = updated.putIfAbsent(pouch.type, () => List.of(pouch.items));
        final i = list.indexWhere((e) => e.item == item);
        if (i >= 0) {
          if (list[i].count + 1 > pouch.maxCount) {
            plan.problems.add(WalkProblemInfo(WalkProblem.pouchFull, item: item, pouch: pouch.type));
            continue;
          }
          list[i] = list[i].withCount(list[i].count + 1);
        } else if (list.length >= pouch.capacity) {
          plan.problems.add(WalkProblemInfo(WalkProblem.pouchFull, item: item, pouch: pouch.type));
          continue;
        } else {
          list.add(InventoryItem(item, 1));
        }
        plan.items.add(ItemDestination(item, pouch.type));
      }
    }

    // 4) Vatios, pasos y rutas.
    plan.wattsBefore = block.watts;
    plan.wattsAfter = WalkerRules.wattsAfter(block.watts, s.wattsEarned, s.wattsSpent);
    plan.stepsBefore = block.steps;
    plan.stepsAfter = (block.steps + s.steps).clamp(0, 0xFFFFFFFF);
    final lifetime = effectiveWatts(plan.wattsAfter, plan.stepsAfter);
    final lifetimeBefore = effectiveWatts(block.watts, block.steps);
    for (final c in WalkerCourses.all) {
      if (block.courseUnlocked(c.id) || !courseUnlockedBy(c, lifetime, block.nationalDex)) continue;
      plan.newCourses.add(c.id);
      if (!courseUnlockedBy(c, lifetimeBefore, block.nationalDex)) plan.announcedCourses.add(c.id);
    }

    if (write == null || !plan.ok) return (plan, null);

    // 5) Escritura sobre el editor (copia de trabajo) y verificación.
    ed.set(plan.walkerAt!, plan.walkerAfter);
    for (final c in plan.captures) {
      ed.set(c.ref, c.pk);
    }
    if (pouches != null && updated.isNotEmpty) {
      ed.writeInventory([for (final p in pouches) if (updated.containsKey(p.type)) p.withItems(updated[p.type]!)]);
    }
    final dex = ed.pokedex;
    if (dex != null) {
      for (final c in plan.captures) {
        final sp = c.pk.species;
        dex.setSeen(sp, true);
        dex.setCaught(sp, true);
        dex.setGenderSeen(sp, c.pk.gender == 1 ? 1 : 0, true);
      }
    }
    block.watts = plan.wattsAfter;
    block.steps = plan.stepsAfter;
    var mask = block.coursesMask;
    for (final id in plan.newCourses) {
      mask |= 1 << id;
    }
    block.coursesMask = mask;
    return (plan, ed.buildVerified());
  }

  /// Vatios con los que se comparan los umbrales de las rutas: el mayor entre los del save y los que suman los
  /// pasos totales (1 W cada 20 pasos). Hay rutas de 100 000 W y el save no pasa de 99 999, así que el juego
  /// cuenta los vatios acumulados, no el saldo.
  static int effectiveWatts(int watts, int totalSteps) {
    final fromSteps = WalkerRules.wattsForSteps(totalSteps);
    return watts > fromSteps ? watts : fromSteps;
  }

  /// ¿Cumple [c] el desbloqueo por vatios con [watts] (y la Pokédex Nacional si la pide)? Las rutas de evento
  /// solo valen si el save ya las tiene desbloqueadas.
  static bool courseUnlockedBy(WalkerCourse c, int watts, bool nationalDex) =>
      c.unlock == WalkerUnlock.watts && watts >= c.watts && (!c.needsNationalDex || nationalDex);

  /// Rutas que puede elegir quien tiene [watts] y [mask] (bits del save) en un save con o sin Pokédex Nacional.
  static List<WalkerCourse> availableCourses(int watts, int mask, bool nationalDex) => [
        for (final c in WalkerCourses.all)
          if ((mask >> c.id) & 1 == 1 || courseUnlockedBy(c, watts, nationalDex)) c,
      ];

  static void _refreshParty(Pkm after, Pkm before) {
    final oldCur = before.data.u16le(0x8E);
    final oldMax = before.partyStats[0];
    after.refreshPartyStats();
    final newMax = after.partyStats[0];
    after.data.setU16le(0x8E, oldCur >= oldMax ? newMax : (oldCur > newMax ? newMax : oldCur));
  }
}
