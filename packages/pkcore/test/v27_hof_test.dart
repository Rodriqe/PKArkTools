import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

import 'v27_common.dart';

/// Salón de la Fama (2.7): solo lectura, Gen 3 y Gen 6.
void main() {
  test('Gen 3 (Esmeralda y Rojo Fuego): equipos del Salón de la Fama', () {
    for (final code in ['e', 'frlg']) {
      final (game, raw) = v27Saves(trainerA)[code]!;
      expect(HallOfFame.supports(game), isTrue);
      final bytes = Uint8List.fromList(raw);
      expect(HallOfFame.read(SaveEditor.open(bytes)), isEmpty, reason: 'un save sin campeonatos');
      // Dos equipos: Blaziken Nv. 50 y compañía; el segundo con un variocolor y un Unown.
      void put(int entry, int member, int national, int level, int tid, int sid, int pid, String nick) {
        final o = 0x1C000 + entry * 0x78 + member * 0x14;
        final internal = SpeciesConvert.gen3FromNational(national);
        bytes.buffer.asByteData()
          ..setUint16(o, tid, Endian.little)
          ..setUint16(o + 2, sid, Endian.little)
          ..setUint32(o + 4, pid, Endian.little)
          ..setUint16(o + 8, (level << 9) | internal, Endian.little);
        final nameBytes = StringCodec.encodeG3(nick, 10);
        bytes.setRange(o + 10, o + 20, nameBytes);
      }

      put(0, 0, 257, 50, 4242, 31337, 0x12345678, 'BLAZIKEN');
      put(0, 1, 260, 49, 4242, 31337, 0x00001111, 'SWAMPERT');
      put(1, 0, 201, 30, 4242, 31337, 0x01020304, 'UNOWN');
      final shinyPid = ((4242 ^ 31337) << 16) | 0x0001; // xor 0: variocolor
      put(1, 1, 6, 70, 4242, 31337, shinyPid, 'CHARIZARD');
      final hof = HallOfFame.read(SaveEditor.open(bytes));
      expect(hof.length, 2, reason: code);
      expect(hof[0].number, 1);
      expect(hof[0].date, isNull, reason: 'Gen 3 no guarda la fecha');
      expect(hof[0].team.map((m) => m.species), [257, 260]);
      expect(hof[0].team.first.level, 50);
      expect(hof[0].team.first.nickname, 'BLAZIKEN');
      expect(hof[0].team.first.tid, 4242);
      expect(hof[1].team.last.shiny, isTrue);
      expect(hof[1].team.first.form, isNot(0), reason: 'la forma de Unown sale del PID');
    }
  });

  test('Gen 6 (X/Y y ROZA): equipos con fecha y entrenador', () {
    for (final (code, ofs) in [('xy', 0x19400), ('oras', 0x19E00)]) {
      final (game, raw) = v27Saves(trainerA)[code]!;
      final bytes = Uint8List.fromList(raw);
      expect(HallOfFame.read(SaveEditor.open(bytes)), isEmpty);
      final bd = bytes.buffer.asByteData();
      void put(int entry, int member, int species, int level, int day, int month, int year, int clear, bool shiny, String ot) {
        final base = ofs + entry * (6 * 0x48 + 4);
        final o = base + member * 0x48;
        bd
          ..setUint16(o, species, Endian.little)
          ..setUint16(o + 0x10, 4242, Endian.little)
          ..setUint16(o + 0x12, 31337, Endian.little)
          ..setUint32(o + 0x14, (level << 7) | (shiny ? 1 << 14 : 0) | (1 << 5), Endian.little)
          ..setUint16(o + 4, 89, Endian.little);
        for (var i = 0; i < ot.length; i++) {
          bd.setUint16(o + 0x30 + i * 2, ot.codeUnitAt(i), Endian.little);
          bd.setUint16(o + 0x18 + i * 2, ot.codeUnitAt(i), Endian.little);
        }
        bd.setUint32(base + 6 * 0x48, (1 << 31) | (day << 26) | (month << 22) | (year << 14) | clear, Endian.little);
      }

      put(0, 0, 6, 50, 14, 3, 14, 0, true, 'Prueba');
      put(0, 1, 9, 48, 14, 3, 14, 0, false, 'Prueba');
      put(1, 0, 25, 60, 2, 9, 15, 1, false, 'Prueba');
      final hof = HallOfFame.read(SaveEditor.open(bytes));
      expect(HallOfFame.supports(game), isTrue);
      expect(hof.length, 2, reason: code);
      expect(hof[0].date, DateTime(2014, 3, 14));
      expect(hof[0].team.first.otName, 'Prueba');
      expect(hof[0].team.first.shiny, isTrue);
      expect(hof[0].team.first.moves.first, 89);
      expect(hof[1].date, DateTime(2015, 9, 2));
      expect(hof[1].clears, 1);
    }
  });

  test('juegos sin formato conocido: lista vacía y no se ofrece', () {
    for (final code in ['pt', 'hgss', 'b2w2', 'usum', 'swsh', 'sv']) {
      final (game, raw) = v27Saves(trainerA)[code]!;
      expect(HallOfFame.supports(game), isFalse, reason: code);
      expect(HallOfFame.read(SaveEditor.open(raw)), isEmpty);
    }
  });
}
