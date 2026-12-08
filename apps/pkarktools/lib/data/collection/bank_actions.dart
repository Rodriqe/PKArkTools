import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';

import '../arca_repository.dart';
import 'bank_store.dart';
import 'collection_scan.dart';

/// Guarda lo que cambia al mover Pokémon entre una partida y el Banco.
///
/// Siempre se escribe primero lo que **añade** y después lo que **quita**: si algo falla a medias, un Pokémon queda
/// repetido (en la partida y en el Banco), nunca perdido. La partida solo cambia como una copia nueva en el Arca.
abstract final class BankActions {
  /// De una partida al Banco: primero las cajas, luego (si se mueve) la copia nueva de la partida.
  static Future<void> commitIn(
    ArcaRepository repo,
    BankStore store,
    BankInOutput out, {
    required int slotId,
    required String fileName,
    required String note,
  }) async {
    for (final b in out.boxes) {
      await store.save(b);
    }
    final src = out.source;
    if (src != null) {
      final r = await repo.saveEdited(src, slotId: slotId, fileName: fileName, note: note);
      if (r is ImportFailed) throw StateError(r.reason);
    }
  }

  /// Del Banco a una partida: primero la copia nueva de la partida, luego (si se mueve) las cajas.
  static Future<void> commitOut(
    ArcaRepository repo,
    BankStore store,
    BankOutOutput out, {
    required int slotId,
    required String fileName,
    required String note,
  }) async {
    final r = await repo.saveEdited(out.destination, slotId: slotId, fileName: fileName, note: note);
    if (r is ImportFailed) throw StateError(r.reason);
    for (final b in out.boxes) {
      await store.save(b);
    }
  }

  /// Escribe una versión de un Pokémon en una partida (copia nueva).
  static Future<void> commitSave(ArcaRepository repo, Uint8List bytes, {required int slotId, required String fileName, required String note}) async {
    final r = await repo.saveEdited(bytes, slotId: slotId, fileName: fileName, note: note);
    if (r is ImportFailed) throw StateError(r.reason);
  }

  /// Escribe el resultado de «Living Dex con lo que tienes»: primero el destino (añade), luego los orígenes y el Banco (quitan).
  static Future<void> commitOwnedDex(
    ArcaRepository repo,
    BankStore? store,
    OwnedDexResult r, {
    required ArcaEntry target,
    required List<ArcaEntry> entries,
    required String note,
  }) async {
    await commitSave(repo, r.target!, slotId: target.slot.id, fileName: target.latest.fileName, note: note);
    for (final s in r.sources.entries) {
      final src = entries.firstWhere((x) => x.slot.id == s.key);
      await commitSave(repo, s.value, slotId: s.key, fileName: src.latest.fileName, note: note);
    }
    if (store != null) {
      for (final b in r.bankBoxes) {
        await store.save(b);
      }
    }
  }
}
