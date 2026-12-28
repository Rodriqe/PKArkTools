import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/ui/competitive/cards/tcg_symbols.dart';

/// Hoja con los diez símbolos dibujados (insignia y glifo de texto) para
/// compararlos con las cartas: `.scratch/out/shots/tcg-symbols-render.png`.
///
///   flutter test test/tcg_symbols_sheet_test.dart --dart-define=SHOTS_TCG=true
const _enabled = bool.fromEnvironment('SHOTS_TCG');

void main() {
  testWidgets('hoja de símbolos', skip: !_enabled, (tester) async {
    const cell = 220.0;
    final types = TcgType.values;
    await tester.runAsync(() async {
      final rec = ui.PictureRecorder();
      final canvas = Canvas(rec);
      final w = cell * types.length, h = cell * 2;
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0xFFF4F1E4));
      for (var i = 0; i < types.length; i++) {
        canvas.save();
        canvas.translate(i * cell + 10, 10);
        TcgSymbolPainter(types[i], inline: false, ink: Colors.black).paint(canvas, const Size(cell - 20, cell - 20));
        canvas.restore();
        canvas.save();
        canvas.translate(i * cell + 10, cell + 10);
        TcgSymbolPainter(types[i], inline: true, ink: const Color(0xFF222222)).paint(canvas, const Size(cell - 20, cell - 20));
        canvas.restore();
      }
      final image = await rec.endRecording().toImage(w.toInt(), h.toInt());
      final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      File('../../.scratch/out/shots/tcg-symbols-render.png')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(data.buffer.asUint8List());
    });
  });
}
