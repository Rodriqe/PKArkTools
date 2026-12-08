import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';

import '../arca_repository.dart';
import '../heavy.dart';

/// Dónde está una versión de un Pokémon: una partida del Arca (con su hueco) o una caja del Banco.
class ColLoc {
  const ColLoc.save({required int this.slotId, required SlotRef this.slot, required this.game, required this.label})
      : boxId = null,
        bankSlot = -1;
  const ColLoc.bank({required String this.boxId, required this.bankSlot, required this.game, required this.label})
      : slotId = null,
        slot = null;

  final int? slotId;
  final SlotRef? slot;
  final String? boxId;
  final int bankSlot;
  final GameVersion game;

  /// Texto para mostrar: «HeartGold · ETHAN» o «Banco · Favoritos» (el idioma lo pone la interfaz con [game]).
  final String label;

  bool get isBank => boxId != null;
}

/// Una partida con los bytes de su última copia (para escanear fuera del hilo de la interfaz).
class ColSave {
  const ColSave(this.slotId, this.game, this.label, this.bytes);
  final int slotId;
  final GameVersion game;
  final String label;
  final Uint8List bytes;
}

/// Lee la última copia de cada partida del Arca.
Future<List<ColSave>> loadLatestSaves(ArcaRepository repo, List<ArcaEntry> entries, {bool Function(GameVersion)? where}) async {
  final out = <ColSave>[];
  for (final e in entries) {
    if (where != null && !where(e.game)) continue;
    if (e.damaged) continue;
    try {
      out.add(ColSave(e.slot.id, e.game, e.slot.trainerName, await repo.snapshotBytes(e.latest)));
    } catch (_) {
      // una copia ilegible no impide escanear las demás
    }
  }
  return out;
}

/// Todos los Pokémon de las partidas y del Banco que comparten señas con otro (ver [Variants.group]).
Future<List<VariantGroup>> scanVariants(List<ColSave> saves, Bank? bank) => heavy(() {
      final all = <VariantMember>[];
      for (final s in saves) {
        final SaveEditor ed;
        try {
          ed = SaveEditor.open(s.bytes);
        } catch (_) {
          continue;
        }
        void visit(SlotRef r) {
          final pk = ed.get(r);
          if (pk == null) return;
          all.add(VariantMember(ref: ColLoc.save(slotId: s.slotId, slot: r, game: s.game, label: s.label), pk: pk, game: s.game, label: s.label));
        }

        for (var i = 0; i < ed.partyCount; i++) {
          visit(SlotRef.party(i));
        }
        for (var b = 0; b < ed.boxCount; b++) {
          for (var i = 0; i < ed.boxSlotCount; i++) {
            visit(SlotRef.box(b, i));
          }
        }
      }
      if (bank != null) {
        for (final box in bank.boxes) {
          for (var i = 0; i < box.slots.length; i++) {
            final slot = box.slots[i];
            if (slot == null) continue;
            all.add(VariantMember(
                ref: ColLoc.bank(boxId: box.id, bankSlot: i, game: slot.game, label: box.name), pk: slot.toPkm(), game: slot.game, label: box.name));
          }
        }
      }
      return Variants.group(all);
    });

/// Equipos del Salón de la Fama de una partida.
class HofSave {
  const HofSave(this.slotId, this.game, this.trainer, this.entries);
  final int slotId;
  final GameVersion game;
  final String trainer;
  final List<HofEntry> entries;
}

/// Lee el Salón de la Fama de cada partida que lo guarda en un formato conocido.
Future<List<HofSave>> scanHallOfFame(List<ColSave> saves) => heavy(() {
      final out = <HofSave>[];
      for (final s in saves) {
        if (!HallOfFame.supports(s.game)) continue;
        try {
          final hof = HallOfFame.read(SaveEditor.open(s.bytes));
          if (hof.isNotEmpty) out.add(HofSave(s.slotId, s.game, s.label, hof));
        } catch (_) {}
      }
      return out;
    });

// ---------------------------------------------------------------- Living Dex con lo que tienes

/// Un Pokémon que el plan trae al destino (resumen para mostrar).
class OwnedDexMove {
  const OwnedDexMove({required this.species, required this.form, required this.shiny, required this.evolved, required this.srcGame, required this.srcLabel, required this.fromBank, required this.fromTarget, required this.losesItem});
  final int species, form;
  final bool shiny, evolved, fromBank, fromTarget;
  final GameVersion? srcGame;
  final String srcLabel;
  final int losesItem;
}

/// Lo que el plan hace, ya listo para escribir (calculado fuera del hilo de la interfaz; no se ha escrito nada).
class OwnedDexResult {
  const OwnedDexResult({
    required this.total,
    required this.kept,
    required this.moves,
    required this.missing,
    required this.relocations,
    required this.compact,
    required this.target,
    required this.sources,
    required this.bankBoxes,
    required this.sourceSlots,
    this.excludedSpecies = 0,
  });
  final int total;

  /// Especies que el Pokédex del juego no incluye porque no se pueden conseguir en él.
  final int excludedSpecies;
  final int kept;
  final List<OwnedDexMove> moves;
  final List<OwnedDexMiss> missing;
  final int relocations;
  final bool compact;

  /// Bytes nuevos del destino y de cada partida de origen que cambia (slotId → bytes) y cajas del Banco que cambian.
  final Uint8List? target;
  final Map<int, Uint8List> sources;
  final List<BankBox> bankBoxes;
  final Map<int, int> sourceSlots;

  int get evolutions => moves.where((m) => m.evolved).length;
  int get fetched => moves.where((m) => !m.fromTarget).length;
  int get fromBank => moves.where((m) => m.fromBank).length;
  int get fromSaves => {for (final m in moves) if (!m.fromBank && !m.fromTarget) m.srcLabel + m.srcGame.toString()}.length;
  int get losingItem => moves.where((m) => m.losesItem != 0).length;
}

/// Calcula el plan de la Living Dex con lo que tienes (y su resultado) fuera del hilo de la interfaz.
Future<OwnedDexResult> runOwnedDex({
  required ColSave target,
  required List<ColSave> others,
  required Bank? bank,
  required int startBox,
  required int language,
  required DataLanguage dataLang,
}) =>
    heavy(() {
      final ed = SaveEditor.open(target.bytes);
      final sources = <OwnedSource>[
        for (final s in others) OwnedSource.save(key: s.slotId, label: s.label, game: s.game, bytes: s.bytes),
        if (bank != null && bank.total > 0) OwnedSource.bank(bank),
      ];
      final plan = OwnedLivingDex.plan(
          target: ed, targetGame: target.game, sources: sources, startBox: startBox, language: language, dataLang: dataLang);
      final moves = [
        for (final s in plan.moves)
          OwnedDexMove(
            species: s.species,
            form: s.form,
            shiny: s.result?.isShiny ?? false,
            evolved: s.evolution != null,
            srcGame: s.from == null || s.from!.source.isBank ? null : s.from!.source.game,
            srcLabel: s.from == null ? '' : s.from!.source.label,
            fromBank: s.from?.source.isBank ?? false,
            fromTarget: s.fromTarget,
            losesItem: s.losesItem,
          ),
      ];
      OwnedDexOutput? out;
      if (plan.moves.isNotEmpty || plan.relocations.isNotEmpty) out = OwnedLivingDex.apply(plan, target.bytes, sources);
      return OwnedDexResult(
        total: plan.total,
        excludedSpecies: plan.excludedSpecies,
        kept: plan.kept.length,
        moves: moves,
        missing: plan.missing,
        relocations: plan.relocations.length,
        compact: plan.compact,
        target: out?.target,
        sources: {for (final e in (out?.sources ?? const <Object, Uint8List>{}).entries) e.key as int: e.value},
        bankBoxes: out?.bankBoxes ?? const [],
        sourceSlots: {
          for (final s in plan.fetched)
            if (!s.from!.source.isBank) s.from!.source.key as int: 0,
        },
      );
    });
