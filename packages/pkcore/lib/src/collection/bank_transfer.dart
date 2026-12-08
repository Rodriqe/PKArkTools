import 'dart:math';
import 'dart:typed_data';

import '../data/game_data.dart';
import '../edit/save_editor.dart';
import '../edit/trade_evolution.dart';
import '../legal/legality.dart';
import '../legal/origin.dart' show PkmOrigin;
import '../model/game.dart';
import '../pkm/pkm.dart';
import '../transfer/batch_transfer.dart';
import '../transfer/pk_transfer.dart';
import 'bank.dart';

/// Motivo por el que un Pokémon no se mueve entre una partida y el Banco.
enum BankSkip {
  /// Hueco bloqueado del save (p. ej. Pokémon del Pokéwalker) o último del equipo.
  lockedSlot,
  lastInParty,

  /// El Banco no guarda este Pokémon (oscuros de GameCube, juegos de almacenamiento).
  unsupported,

  /// La conversión al juego de destino no existe (hacia una generación anterior, oscuros…).
  blocked,

  /// El resultado no pasa el validador de legalidad: se rechaza.
  illegal,

  /// En la partida de destino no hay hueco.
  noSpace,

  /// La conversión le quita el objeto que lleva y no hay mochila a la que devolverlo.
  itemLoss,
}

/// Un Pokémon que entra en el Banco.
class BankInItem {
  BankInItem({required this.from, required this.source, this.target, this.skip});
  final SlotRef from;
  final Pkm source;

  /// Hueco del Banco. `boxId` empieza por `new:` si hace falta una caja nueva (se crea al aplicar).
  final BankRef? target;
  final BankSkip? skip;
  bool get ok => skip == null && target != null;
}

/// Plan de llevar Pokémon de una partida al Banco.
class BankInPlan {
  BankInPlan(this.items, {required this.fromGame, required this.move});
  final List<BankInItem> items;
  final GameVersion fromGame;
  final bool move;
  List<BankInItem> get ready => [for (final i in items) if (i.ok) i];

  /// Cajas nuevas que hará falta crear cuando las existentes se llenan (el Banco no tiene límite de cajas).
  int get newBoxes => {for (final i in ready) if (i.target!.boxId.startsWith('new:')) i.target!.boxId}.length;
  /// Al copiar, un Pokémon con rastreador de HOME quedaría duplicado (un clon).
  bool get hasTrackers => !move && ready.any((i) => i.source.homeTracker != 0);
}

/// Un Pokémon que sale del Banco hacia una partida.
class BankOutItem {
  BankOutItem({required this.from, required this.slot, required this.source, required this.result, this.target, this.issues = const [], this.skip});
  final BankRef from;
  final BankSlot slot;
  final Pkm source;
  final TransferResult result;
  final SlotRef? target;
  final List<LegalityIssue> issues;
  final BankSkip? skip;

  bool get legal => issues.every((i) => i.severity != LegalitySeverity.warning);
  bool get ok => skip == null && result.ok && target != null;

  /// Objeto que la conversión le quita (0 si no pierde ninguno).
  int get droppedItem {
    final r = result.pk;
    return r != null && source.heldItem != 0 && r.heldItem == 0 && source.format != r.format ? source.heldItem : 0;
  }
}

/// Plan de sacar Pokémon del Banco a una partida.
class BankOutPlan {
  BankOutPlan(this.items, {required this.toGame, required this.move});
  final List<BankOutItem> items;
  final GameVersion toGame;
  final bool move;
  List<BankOutItem> get ready => [for (final i in items) if (i.ok) i];
  bool get viaHome => items.any((i) => i.result.viaHome);
  bool get hasTrackers => !move && ready.any((i) => i.source.homeTracker != 0 || i.result.pk!.homeTracker != 0);
}

/// Archivos resultantes de llevar Pokémon al Banco: las cajas que cambian y, al mover, el save nuevo.
class BankInOutput {
  const BankInOutput({required this.boxes, this.source, required this.count});
  final List<BankBox> boxes;
  final Uint8List? source;
  final int count;
}

/// Archivos resultantes de sacar Pokémon del Banco: el save nuevo y, al mover, las cajas que cambian.
class BankOutOutput {
  const BankOutOutput({required this.destination, required this.boxes, required this.count});
  final Uint8List destination;
  final List<BankBox> boxes;
  final int count;
}

/// Mover o copiar Pokémon entre una partida y el Banco («HOME propio» de la 2.7).
///
/// * **Entrar** no convierte nada: el Pokémon se guarda tal como está en su formato.
/// * **Salir** usa el mismo motor de transferencia de la 2.5 ([PkTransfer]) y el validador de legalidad: el
///   que no lo supera se rechaza y no se escribe.
/// * Los saves solo cambian como una copia nueva en el Arca (esto devuelve los bytes; la app los guarda).
abstract final class BankTransfer {
  static BankInPlan planIn({
    required SaveEditor src,
    required GameVersion fromGame,
    required List<SlotRef> refs,
    required Bank bank,
    String? preferredBox,
    bool move = true,
  }) {
    final taken = <BankRef>{};
    final items = <BankInItem>[];
    var partyLeft = src.partyCount;
    var newBox = 0;
    var newSlot = 0;
    final sorted = [...refs.where((r) => !r.isParty), ...refs.where((r) => r.isParty)];
    for (final ref in sorted) {
      final pk = src.get(ref);
      if (pk == null) continue;
      BankSkip? skip;
      BankRef? target;
      if (!BankSlot.accepts(pk)) {
        skip = BankSkip.unsupported;
      } else if (move && src.isSlotLocked(ref)) {
        skip = BankSkip.lockedSlot;
      } else if (move && ref.isParty && partyLeft <= 1) {
        skip = BankSkip.lastInParty;
      } else {
        target = bank.firstFree(preferred: preferredBox, taken: taken);
        if (target == null) {
          target = BankRef('new:$newBox', newSlot);
          if (++newSlot >= BankBox.slotCount) {
            newSlot = 0;
            newBox++;
          }
        }
        taken.add(target);
        if (move && ref.isParty) partyLeft--;
      }
      items.add(BankInItem(from: ref, source: pk, target: target, skip: skip));
    }
    items.sort((a, b) => refs.indexOf(a.from).compareTo(refs.indexOf(b.from)));
    return BankInPlan(items, fromGame: fromGame, move: move);
  }

  /// Aplica el plan: devuelve las cajas que cambian (con las nuevas, ya con su id) y, al mover, el save sin esos Pokémon.
  /// [newBoxId] y [newBoxName] crean las cajas nuevas (id único y nombre «Caja 3»).
  static BankInOutput applyIn(
    BankInPlan plan,
    Bank bank,
    Uint8List srcBytes, {
    required String Function() newBoxId,
    required String Function(int number) newBoxName,
    String source = '',
    DateTime? now,
  }) {
    final ready = plan.ready;
    if (ready.isEmpty) throw const SaveEditException('No hay Pokémon que llevar al Banco.');
    final at = (now ?? DateTime.now()).toUtc();
    final changed = <String, BankBox>{};
    final created = <String, BankBox>{};
    var number = bank.boxes.length;
    BankBox boxFor(String id) {
      if (id.startsWith('new:')) {
        return created.putIfAbsent(id, () {
          number++;
          final b = BankBox(id: newBoxId(), name: newBoxName(number), position: number - 1, createdAt: at, updatedAt: at);
          return b;
        });
      }
      return changed.putIfAbsent(id, () => bank.box(id)!);
    }

    for (final i in ready) {
      final box = boxFor(i.target!.boxId);
      if (box.slots[i.target!.slot] != null) throw const SaveEditException('El hueco del Banco ya no está libre.');
      box.slots[i.target!.slot] = BankSlot.of(i.source, plan.fromGame, source: source, addedAt: at);
      box.updatedAt = at;
    }
    Uint8List? srcOut;
    if (plan.move) {
      final ed = SaveEditor.open(srcBytes);
      final order = [...ready]..sort((a, b) {
          if (a.from.isParty != b.from.isParty) return a.from.isParty ? 1 : -1;
          return b.from.slot.compareTo(a.from.slot);
        });
      for (final i in order) {
        ed.set(i.from, null);
      }
      srcOut = ed.buildVerified();
    }
    return BankInOutput(boxes: [...changed.values, ...created.values], source: srcOut, count: ready.length);
  }

  /// Prepara sacar [refs] del Banco a [dst] (de [toGame]).
  static BankOutPlan planOut({
    required Bank bank,
    required List<BankRef> refs,
    required SaveEditor dst,
    required GameVersion toGame,
    int startBox = 0,
    bool move = true,
    int language = 2,
    DataLanguage dataLang = DataLanguage.es,
    DateTime? today,
    Random? random,
    bool requireLegal = true,
    bool allowItemLoss = false,
  }) {
    final t = dst.readTrainer();
    final trainer = TransferTrainer(name: t.name, tid: t.tid, sid: t.sid, gender: t.gender ?? 0, language: language);
    final destJapanese = dst.format.isGameBoy && dst.party.isNotEmpty && dst.party.first.japanese;
    final taken = <SlotRef>{};
    final items = <BankOutItem>[];
    for (final ref in refs) {
      final slot = bank.at(ref);
      if (slot == null) continue;
      final pk = slot.toPkm();
      var r = PkTransfer.convert(pk, slot.game, toGame, trainer: trainer, today: today, random: random, destJapanese: destJapanese);
      if (r.ok && r.pk!.format.isGameBoy) {
        final evolved = TradeEvolution.evolveOnTrade(r.pk!, toGame, t);
        if (evolved != null) r = r.withPk(evolved);
      }
      final issues = r.pk == null ? const <LegalityIssue>[] : Legality.check(r.pk!, toGame, lang: dataLang);
      final probe = BankOutItem(from: ref, slot: slot, source: pk, result: r, issues: issues);
      BankSkip? skip;
      SlotRef? target;
      if (!r.ok) {
        skip = BankSkip.blocked;
      } else if (requireLegal && !probe.legal) {
        skip = BankSkip.illegal;
      } else if (!allowItemLoss && probe.droppedItem != 0) {
        skip = BankSkip.itemLoss;
      } else {
        target = BatchTransfer.nextFree(dst, taken, startBox, null);
        if (target == null) {
          skip = BankSkip.noSpace;
        } else {
          taken.add(target);
        }
      }
      items.add(BankOutItem(from: ref, slot: slot, source: pk, result: r, target: target, issues: issues, skip: skip));
    }
    return BankOutPlan(items, toGame: toGame, move: move);
  }

  static BankOutOutput applyOut(BankOutPlan plan, Bank bank, Uint8List dstBytes, {DateTime? now}) {
    final ready = plan.ready;
    if (ready.isEmpty) throw const SaveEditException('No hay Pokémon que sacar del Banco.');
    final dst = SaveEditor.open(dstBytes);
    for (final i in ready) {
      dst.set(i.target!, i.result.pk!);
    }
    for (final i in ready) {
      final written = dst.get(i.target!);
      if (written == null) throw SaveEditException('No se pudo escribir el Pokémon en ${i.target}.');
      final bad = Legality.check(written, plan.toGame).where((x) => x.severity == LegalitySeverity.warning);
      if (bad.isNotEmpty && i.legal) throw SaveEditException('El resultado de ${i.target} no pasa el validador de legalidad.');
    }
    final out = dst.buildVerified();
    final changed = <String, BankBox>{};
    if (plan.move) {
      final at = (now ?? DateTime.now()).toUtc();
      for (final i in ready) {
        final box = changed.putIfAbsent(i.from.boxId, () => bank.box(i.from.boxId)!);
        box.slots[i.from.slot] = null;
        box.updatedAt = at;
      }
    }
    return BankOutOutput(destination: out, boxes: changed.values.toList(), count: ready.length);
  }
}
