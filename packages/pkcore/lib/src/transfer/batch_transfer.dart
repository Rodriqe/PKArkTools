import 'dart:math';
import 'dart:typed_data';

import '../data/game_data.dart';
import '../edit/save_editor.dart';
import '../edit/trade_evolution.dart';
import '../legal/legality.dart';
import '../model/game.dart';
import '../pkm/pkm.dart';
import 'pk_transfer.dart';
import '../legal/origin.dart';
import 'transfer_diff.dart';

/// Un Pokémon de la transferencia: origen, conversión y hueco de destino.
class TransferItem {
  TransferItem({required this.from, required this.source, required this.result, this.target, this.issues = const []});

  final SlotRef from;
  final Pkm source;
  final TransferResult result;

  /// Hueco del save de destino (null si no hay sitio o está bloqueado).
  final SlotRef? target;

  /// Avisos de legalidad del Pokémon convertido en el juego de destino.
  final List<LegalityIssue> issues;

  /// El resultado pasa el validador de legalidad (sin avisos de gravedad «warning»).
  bool get legal => issues.every((i) => i.severity != LegalitySeverity.warning);

  bool get ok => result.ok && target != null;
  TransferDiff? get diff => result.pk == null ? null : TransferDiff.of(source, result.pk!);

  /// Objeto que el Pokémon llevaba y la conversión le quita (vuelve a la
  /// mochila de origen al mover), o 0.
  int get droppedItem {
    final r = result.pk;
    return r != null && source.heldItem != 0 && r.heldItem == 0 && source.format != r.format ? source.heldItem : 0;
  }
}

/// Motivo por el que un Pokémon no se puede mover (además de [TransferBlock]).
enum TransferSkip {
  noSpace,
  lockedSlot,
  lastInParty,

  /// El resultado no pasa el validador de legalidad: se rechaza.
  illegal,

  /// Al mover, el objeto que lleva debe volver a la mochila de origen y no cabe.
  bagFull,
}

/// Plan de una transferencia de [items] de un save a otro.
class TransferPlan {
  TransferPlan(this.items, {required this.fromGame, required this.toGame, this.skips = const {}, this.move = true});

  final List<TransferItem> items;
  final GameVersion fromGame, toGame;

  /// Pokémon que no se pueden mover por motivos del save o de legalidad.
  final Map<SlotRef, TransferSkip> skips;

  /// Mover (se quitan del origen) o copiar.
  final bool move;

  List<TransferItem> get ready => [for (final i in items) if (i.ok && !skips.containsKey(i.from)) i];
  bool get viaHome => items.any((i) => i.result.viaHome);
  bool get canStopAtAlola => items.any((i) => i.result.canStopAtAlola);

  /// Algún Pokémon ya tiene rastreador de HOME: copiarlo crearía un clon.
  bool get hasTrackers => ready.any((i) => i.source.homeTracker != 0 || i.result.pk!.homeTracker != 0);

  /// Objetos que vuelven a la mochila de origen al mover (id de origen → cantidad).
  Map<int, int> get returnedItems {
    if (!move) return const {};
    final out = <int, int>{};
    for (final i in ready) {
      final d = i.droppedItem;
      if (d != 0) out[d] = (out[d] ?? 0) + 1;
    }
    return out;
  }
}

/// Resultado de aplicar un plan: los dos saves nuevos (el de origen solo al mover).
class TransferOutput {
  const TransferOutput({required this.destination, this.source, required this.count, this.returnedItems = const {}});
  final Uint8List destination;
  final Uint8List? source;
  final int count;

  /// Objetos devueltos a la mochila de origen (id → cantidad).
  final Map<int, int> returnedItems;
}

/// Transferencia de varios Pokémon entre dos saves («HOME local», 2.5).
///
/// Usa el motor de transferencia de la 2.0 ([PkTransfer]) con varios
/// Pokémon a la vez y añade:
///
/// * **Legalidad**: cada resultado pasa por [Legality.check]; el que no la
///   supera se rechaza ([TransferSkip.illegal]) y no se escribe.
/// * **Objetos**: al *mover*, el objeto que la conversión quita al Pokémon
///   (p. ej. en HOME) se queda en la mochila de origen; si no cabe, ese
///   Pokémon no se mueve ([TransferSkip.bagFull]). Al *copiar* el original
///   conserva el suyo y nada cambia en la mochila.
/// * Se escriben dos saves nuevos, ambos verificados al reabrirlos.
abstract final class BatchTransfer {
  /// Prepara la conversión de [refs] de [src] a [dst].
  ///
  /// Los huecos de destino se toman en orden desde [startBox] (o desde la
  /// primera caja); [startSlot] fija el primero si está libre. Con
  /// [requireLegal] (por defecto) se rechaza lo que no pase el validador.
  static TransferPlan plan({
    required SaveEditor src,
    required GameVersion fromGame,
    required List<SlotRef> refs,
    required SaveEditor dst,
    required GameVersion toGame,
    int startBox = 0,
    SlotRef? startSlot,
    bool move = true,
    int language = 2,
    DataLanguage dataLang = DataLanguage.es,
    DateTime? today,
    Random? random,
    bool requireLegal = true,
  }) {
    final t = dst.readTrainer();
    final trainer = TransferTrainer(name: t.name, tid: t.tid, sid: t.sid, gender: t.gender ?? 0, language: language);
    final destJapanese = dst.format.isGameBoy && dst.party.isNotEmpty && dst.party.first.japanese;
    final taken = <SlotRef>{};
    final items = <TransferItem>[];
    final skips = <SlotRef, TransferSkip>{};
    var partyLeft = src.partyCount;
    final bag = move ? _BagSim(src.readInventory(), fromGame) : null;
    // Las cajas primero y el equipo después, conservando el orden elegido (List.sort no es estable).
    final sorted = [...refs.where((r) => !r.isParty), ...refs.where((r) => r.isParty)];
    for (final ref in sorted) {
      final pk = src.get(ref);
      if (pk == null) continue;
      var r = PkTransfer.convert(pk, fromGame, toGame,
          trainer: trainer, today: today, random: random, destJapanese: destJapanese);
      // Gen 1/2: el intercambio (Cápsula del Tiempo o cable) evoluciona lo que evoluciona por
      // intercambio, y PKHeX exige que un Pokémon llegado así ya esté evolucionado.
      if (r.ok && r.pk!.format.isGameBoy) {
        final evolved = TradeEvolution.evolveOnTrade(r.pk!, toGame, t);
        if (evolved != null) r = r.withPk(evolved);
      }
      final issues = r.pk == null ? const <LegalityIssue>[] : Legality.check(r.pk!, toGame, lang: dataLang);
      final item = TransferItem(from: ref, source: pk, result: r, issues: issues);
      SlotRef? target;
      if (r.ok) {
        if (requireLegal && !item.legal) {
          skips[ref] = TransferSkip.illegal;
        } else if (move && src.isSlotLocked(ref)) {
          skips[ref] = TransferSkip.lockedSlot;
        } else if (move && ref.isParty && partyLeft <= 1) {
          skips[ref] = TransferSkip.lastInParty;
        } else if (move && item.droppedItem != 0 && !(bag?.add(item.droppedItem) ?? true)) {
          skips[ref] = TransferSkip.bagFull;
        } else {
          target = nextFree(dst, taken, startBox, startSlot);
          if (target == null) {
            skips[ref] = TransferSkip.noSpace;
          } else {
            taken.add(target);
            if (move && ref.isParty) partyLeft--;
          }
        }
      }
      items.add(TransferItem(from: ref, source: pk, result: r, target: target, issues: issues));
    }
    items.sort((a, b) => refs.indexOf(a.from).compareTo(refs.indexOf(b.from)));
    return TransferPlan(items, fromGame: fromGame, toGame: toGame, skips: skips, move: move);
  }

  /// Primer hueco libre del save de destino (a partir de [startBox]), o null si no hay.
  static SlotRef? nextFree(SaveEditor dst, Set<SlotRef> taken, int startBox, SlotRef? startSlot) {
    if (startSlot != null && !taken.contains(startSlot) && dst.get(startSlot) == null && !dst.isSlotLocked(startSlot)) {
      return startSlot;
    }
    for (var i = 0; i < dst.boxCount; i++) {
      final b = (startBox + i) % dst.boxCount;
      for (var s = 0; s < dst.boxSlotCount; s++) {
        final ref = SlotRef.box(b, s);
        if (taken.contains(ref) || dst.isSlotLocked(ref)) continue;
        if (dst.get(ref) == null) return ref;
      }
    }
    return null;
  }

  /// Aplica el plan sobre copias de los saves y devuelve los archivos
  /// verificados. Al mover, el Pokémon se quita del save de origen y su
  /// objeto (si la conversión se lo quitó) vuelve a la mochila de origen.
  static TransferOutput apply(TransferPlan plan, Uint8List srcBytes, Uint8List dstBytes, {bool? move}) {
    final doMove = move ?? plan.move;
    final ready = plan.ready;
    if (ready.isEmpty) throw const SaveEditException('No hay Pokémon que transferir.');
    final dst = SaveEditor.open(dstBytes);
    for (final i in ready) {
      dst.set(i.target!, i.result.pk!);
    }
    // Validación final sobre lo que quedó escrito en el destino.
    for (final i in ready) {
      final written = dst.get(i.target!);
      if (written == null) throw SaveEditException('No se pudo escribir el Pokémon en ${i.target}.');
      final bad = Legality.check(written, plan.toGame).where((x) => x.severity == LegalitySeverity.warning);
      if (bad.isNotEmpty && i.legal) {
        throw SaveEditException('El resultado de ${i.target} no pasa el validador de legalidad.');
      }
    }
    final dstOut = dst.buildVerified();
    Uint8List? srcOut;
    final returned = <int, int>{};
    if (doMove) {
      final src = SaveEditor.open(srcBytes);
      // Primero las cajas; el equipo de atrás adelante (al quitar se compacta).
      final order = [...ready]..sort((a, b) {
          if (a.from.isParty != b.from.isParty) return a.from.isParty ? 1 : -1;
          return b.from.slot.compareTo(a.from.slot);
        });
      for (final i in order) {
        src.set(i.from, null);
        final d = i.droppedItem;
        if (d != 0) returned[d] = (returned[d] ?? 0) + 1;
      }
      if (returned.isNotEmpty) returnToBag(src, plan.fromGame, returned);
      srcOut = src.buildVerified();
    }
    return TransferOutput(destination: dstOut, source: srcOut, count: ready.length, returnedItems: returned);
  }

  /// Devuelve a la mochila de [src] los objetos (id → cantidad); lanza si no caben.
  static void returnToBag(SaveEditor src, GameVersion game, Map<int, int> items) {
    final pouches = src.readInventory();
    if (pouches == null) throw const SaveEditException('La mochila de origen no se puede editar.');
    final sim = _BagSim(pouches, game);
    for (final e in items.entries) {
      for (var n = 0; n < e.value; n++) {
        if (!sim.add(e.key)) throw const SaveEditException('La mochila de origen está llena.');
      }
    }
    src.writeInventory(sim.pouches);
  }
}

/// Mochila de origen simulada: dónde cabría cada objeto devuelto.
class _BagSim {
  _BagSim(List<InventoryPouch>? pouches, this.game) : pouches = [...?pouches], available = pouches != null;
  final GameVersion game;
  final List<InventoryPouch> pouches;
  final bool available;

  /// Pone una unidad de [item]; `false` si no cabe.
  bool add(int item) {
    if (!available) return false;
    InventoryPouch? best;
    var bi = -1;
    for (var i = 0; i < pouches.length; i++) {
      final p = pouches[i];
      if (p.type == 'KeyItems' || p.type == 'PCItems') continue;
      if (p.legalItems.isNotEmpty && !p.legalItems.contains(item)) continue;
      best = p;
      bi = i;
      break;
    }
    if (best == null) return false;
    final items = [...best.items];
    final at = items.indexWhere((e) => e.item == item);
    if (at >= 0) {
      if (items[at].count >= best.maxCount) return false;
      items[at] = items[at].withCount(items[at].count + 1);
    } else {
      if (items.length >= best.capacity) return false;
      items.add(InventoryItem(item, 1));
    }
    pouches[bi] = best.withItems(items);
    return true;
  }
}
