import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';

import 'arca_repository.dart';

/// Transferencia de Pokémon entre dos saves del Arca («HOME local»).
///
/// El motor (conversión, legalidad, objetos devueltos a la mochila de origen)
/// está en `pkcore` ([BatchTransfer]); aquí solo se guardan los resultados
/// como copias nuevas en el Arca.
abstract final class TransferService {
  /// Prepara la conversión de [refs] de [src] a [dst] (ver [BatchTransfer.plan]).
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
    bool requireLegal = true,
  }) =>
      BatchTransfer.plan(
        src: src,
        fromGame: fromGame,
        refs: refs,
        dst: dst,
        toGame: toGame,
        startBox: startBox,
        startSlot: startSlot,
        move: move,
        language: language,
        dataLang: dataLang,
        today: today,
        requireLegal: requireLegal,
      );

  /// Aplica el plan sobre copias de los saves y devuelve los archivos verificados.
  static TransferOutput apply(TransferPlan plan, Uint8List srcBytes, Uint8List dstBytes, {bool move = true}) =>
      BatchTransfer.apply(plan, srcBytes, dstBytes, move: move);

  /// Guarda los saves resultantes como copias nuevas en el Arca (los
  /// originales siguen en el historial).
  static Future<void> commit(
    ArcaRepository repo,
    TransferOutput out, {
    required int fromSlotId,
    required String fromFileName,
    required int toSlotId,
    required String toFileName,
    required String toNote,
    String? fromNote,
  }) async {
    final d = await repo.saveEdited(out.destination, slotId: toSlotId, fileName: toFileName, note: toNote);
    if (d is ImportFailed) throw StateError(d.reason);
    if (out.source != null) {
      final s = await repo.saveEdited(out.source!, slotId: fromSlotId, fileName: fromFileName, note: fromNote ?? toNote);
      if (s is ImportFailed) throw StateError(s.reason);
    }
  }
}
