import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

import 'v27_common.dart';
import 'v28_common.dart';

/// Eventos del mundo (2.8): reloj interno, errantes de Gen 4, encuentros fijos y eventos oficiales con objeto.
void main() {
  final saves = v28Saves(trainerA);

  test('acciones por juego: solo las que PKHeX nombra en el save', () {
    final rs = saves['rs']!, e = saves['e']!, frlg = saves['frlg']!, c = saves['c']!;
    List<String> ids(GameVersion g, Uint8List raw) => [for (final a in WorldEvents.actions(SaveEditor.open(raw), g)) a.id];
    expect(ids(rs.$1, rs.$2), containsAll(['rs-clock', 'rs-eon']));
    expect(ids(e.$1, e.$2), containsAll(['e-clock', 'e-kyogre', 'e-groudon', 'e-rayquaza', 'e-eon', 'e-aurora', 'e-mystic']));
    expect(ids(frlg.$1, frlg.$2), containsAll(['frlg-mewtwo', 'frlg-moltres', 'frlg-aurora', 'frlg-mystic']));
    expect(ids(c.$1, c.$2), ['c-gsball']);
    // Juegos sin acciones: ninguna.
    final pt = saves['pt']!;
    expect(WorldEvents.actions(SaveEditor.open(pt.$2), pt.$1), isEmpty);
  });

  test('aplicar: flags, constante e objetos clave; el resultado se relee y el original no cambia', () {
    for (final code in ['rs', 'e', 'frlg', 'c']) {
      final (game, raw) = saves[code]!;
      final before = Uint8List.fromList(raw);
      for (final a in WorldEvents.actions(SaveEditor.open(raw), game)) {
        final ed = SaveEditor.open(Uint8List.fromList(raw));
        // Para volver a activar un encuentro fijo, primero se marca como ya visto.
        if (a.kind == WorldKind.staticEncounter) {
          for (final f in a.flags) {
            ed.events!.setFlag(f.index, !f.value);
          }
        }
        expect(WorldEvents.apply(ed, a, game), isTrue, reason: '$code ${a.id}');
        final out = ed.buildVerified();
        final back = SaveEditor.open(out);
        for (final f in a.flags) {
          expect(back.events!.getFlag(f.index), f.value, reason: '$code ${a.id} ${f.label}');
        }
        for (final w in a.work) {
          expect(back.events!.getWork(w.index), w.value, reason: '$code ${a.id} ${w.label}');
        }
        for (final name in a.items) {
          final pouches = back.readInventory()!;
          final has = pouches.any((p) => p.type == 'KeyItems' && p.items.any((i) => GameStrings.itemFor(i.item, game, DataLanguage.en).replaceAll('*', '').trim() == name));
          expect(has, isTrue, reason: '$code ${a.id}: $name en las Llaves');
        }
      }
      expect(raw, before, reason: 'el save original no se toca');
    }
  });

  test('errantes de Gen 4: se leen de los bloques de PKHeX', () {
    for (final (code, ofs, count, species) in [('dp', 0x73A0, 3, 481), ('pt', 0x7FF4, 6, 488), ('hgss', 0x68B4, 4, 243)]) {
      final (game, raw) = saves[code]!;
      final bytes = Uint8List.fromList(raw);
      final ed0 = SaveEditor.open(bytes);
      expect(WorldEvents.roamers(ed0), isEmpty);
      final block = ed0.roamerBlock!;
      expect(block.offset, ofs);
      expect(block.count, count);
      // Un errante activo escrito directamente en el bloque general.
      block.data.setRange(block.offset, block.offset + 0x14, [
        0x2A, 0, 0, 0, // mapa
        0x1F, 0x03, 0x20, 0x00, // IV
        0x78, 0x56, 0x34, 0x12, // PID
        species & 0xFF, species >> 8, 0x64, 0x00, // especie, PS
        50, 0, 1, 0, // nivel, estado, activo
      ]);
      final list = WorldEvents.roamers(ed0);
      expect(list.length, 1, reason: code);
      expect(list.first.species, species);
      expect(list.first.level, 50);
      expect(list.first.active, isTrue);
      expect(list.first.map, 0x2A);
      expect(list.first.pid, 0x12345678);
      expect(game.generation, 4);
    }
  });
}
