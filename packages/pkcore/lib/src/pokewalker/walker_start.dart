import 'dart:math';
import 'dart:typed_data';

import '../detect/save_detector.dart';
import '../edit/save_editor.dart';
import '../edit/version_inference.dart';
import '../events/event_factory.dart';
import '../model/game.dart';
import '../pkm/pkm.dart';
import 'walker_capture.dart';
import 'walker_data.dart';
import 'walker_return.dart';
import 'walker_rules.dart';
import 'walker_session.dart';

/// Un Pokémon de la copia que puede salir a pasear.
class WalkCandidate {
  const WalkCandidate(this.ref, this.pk);
  final SlotRef ref;
  final Pkm pk;
}

/// Lo que se necesita para elegir Pokémon y ruta en una copia de HGSS.
class WalkStartInfo {
  WalkStartInfo({
    required this.trainer,
    required this.watts,
    required this.coursesMask,
    required this.nationalDex,
    required this.courses,
    required this.candidates,
    required this.readOnly,
  });

  final WalkerTrainer trainer;
  final int watts;
  final int coursesMask;
  final bool nationalDex;

  /// Rutas que se pueden elegir (por vatios y Pokédex, o ya desbloqueadas en el save).
  final List<WalkerCourse> courses;
  final List<WalkCandidate> candidates;

  /// Copia dañada (no se puede escribir): no se debe empezar un paseo.
  final bool readOnly;
}

/// Inicio de un paseo a partir de una copia del Arca.
abstract final class WalkStart {
  /// `true` si [raw] es un save de HeartGold/SoulSilver que el Pokéwalker puede usar.
  static bool supports(GameVersion game) => game == GameVersion.heartGoldSoulSilver;

  static WalkerTrainer _trainer(SaveEditor ed, Uint8List raw, int? versionId) {
    final t = ed.readTrainer();
    var v = versionId;
    if (v != 7 && v != 8) {
      try {
        final save = SaveDetector.read(raw);
        v = GameVersions.infer(raw, save);
      } on Object {
        v = null;
      }
    }
    final saved = ed.pokewalker!.language;
    // Solo hay nombres de especie en japonés, inglés y español: otro idioma (FR/IT/DE/KO) se crea en inglés
    // (el Pokéwalker no ata lo capturado al idioma del save).
    final guessed = guessSaveLanguage(ed, fallback: (saved >= 1 && saved <= 8 && saved != 6) ? saved : 2);
    final lang = const {1, 2, 7}.contains(guessed) ? guessed : 2;
    return WalkerTrainer(
      name: t.name,
      tid: t.tid,
      sid: t.sid,
      gender: (t.gender ?? 0) & 1,
      language: lang,
      version: v == 8 ? 8 : 7,
    );
  }

  /// Datos de la copia para la pantalla de elegir Pokémon y ruta. Lanza [SaveEditException] si no es HGSS.
  static WalkStartInfo inspect(Uint8List raw, {int? versionId}) {
    final ed = SaveEditor.open(raw);
    final block = ed.pokewalker;
    if (ed.game != GameVersion.heartGoldSoulSilver || block == null) {
      throw const SaveEditException('El Paseo solo funciona con partidas de HeartGold y SoulSilver.');
    }
    final cands = <WalkCandidate>[];
    for (var i = 0; i < ed.partyCount; i++) {
      final pk = ed.get(SlotRef.party(i));
      if (pk != null && !pk.isEgg) cands.add(WalkCandidate(SlotRef.party(i), pk));
    }
    for (var b = 0; b < ed.boxCount; b++) {
      for (var s = 0; s < ed.boxSlotCount; s++) {
        final pk = ed.get(SlotRef.box(b, s));
        if (pk != null && !pk.isEgg) cands.add(WalkCandidate(SlotRef.box(b, s), pk));
      }
    }
    return WalkStartInfo(
      trainer: _trainer(ed, raw, versionId),
      watts: block.watts,
      coursesMask: block.coursesMask,
      nationalDex: block.nationalDex,
      courses: WalkReturn.availableCourses(WalkReturn.effectiveWatts(block.watts, block.steps), block.coursesMask, block.nationalDex),
      candidates: cands,
      readOnly: ed.readOnly,
    );
  }

  /// Empieza el paseo de [walkerAt] por la ruta [courseId]. No toca [raw].
  static WalkSession begin(
    Uint8List raw, {
    required SlotRef walkerAt,
    required int courseId,
    required String snapshotSha256,
    required String saveKey,
    int? versionId,
    String? id,
    DateTime? now,
    Random? random,
    WalkStepSource source = WalkStepSource.none,
  }) {
    final info = inspect(raw, versionId: versionId);
    if (info.readOnly) throw const SaveEditException('La copia tiene datos dañados: no se puede empezar un paseo con ella.');
    final ed = SaveEditor.open(raw);
    final pk = ed.get(walkerAt);
    if (pk == null || pk.isEgg) throw const SaveEditException('Ese hueco no tiene un Pokémon que pueda pasear.');
    if (!info.courses.any((c) => c.id == courseId)) throw const SaveEditException('Esa ruta aún no está desbloqueada.');
    final rnd = random ?? Random();
    final t = now ?? DateTime.now();
    return WalkSession(
      id: id ?? '${t.toUtc().millisecondsSinceEpoch.toRadixString(36)}${rnd.nextInt(1 << 20).toRadixString(36)}',
      trainer: info.trainer,
      snapshotSha256: snapshotSha256,
      saveKey: saveKey,
      walker: pk,
      originBox: walkerAt.isParty ? -1 : walkerAt.box,
      originSlot: walkerAt.slot,
      courseId: courseId,
      picks: WalkerRules.pickGroups(rnd),
      startedAt: t,
      savedWatts: info.watts,
      source: source,
    );
  }
}
