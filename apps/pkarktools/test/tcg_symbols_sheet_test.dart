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

Future<void> _png(ui.Image image, String path) async {
  final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(data.buffer.asUint8List());
}

void main() {
  // Siluetas de los diez glifos en el marco del disco (1000×1000, 10 px por unidad),
  // para medir el solape (IoU) con las cartas impresas: `.scratch/sym/out/dart/<código>.png`.
  testWidgets('siluetas de los glifos para medir el solape', skip: !_enabled, (tester) async {
    await tester.runAsync(() async {
      for (final t in TcgType.values) {
        final rec = ui.PictureRecorder();
        final canvas = Canvas(rec);
        canvas.drawRect(const Rect.fromLTWH(0, 0, 1000, 1000), Paint()..color = Colors.white);
        canvas.scale(10);
        canvas.drawPath(TcgGlyphs.of(t).path, Paint()..color = Colors.black);
        await _png(await rec.endRecording().toImage(1000, 1000), '../../.scratch/sym/out/dart/${t.code}.png');
        // insignia completa a 300 px (para la hoja de comparación)
        final r2 = ui.PictureRecorder();
        final c2 = Canvas(r2);
        c2.drawRect(const Rect.fromLTWH(0, 0, 300, 300), Paint()..color = Colors.white);
        TcgSymbolPainter(t, inline: false, ink: Colors.black).paint(c2, const Size(300, 300));
        await _png(await r2.endRecording().toImage(300, 300), '../../.scratch/sym/out/dart/badge-${t.code}.png');
      }
    });
  });

  // Los diez símbolos a tamaño real de uso (16 y 20 px, insignia y glifo de texto)
  // sobre fondo claro y oscuro, a 1×: `.scratch/sym/out/dart/real-size.png`.
  testWidgets('símbolos a tamaño real', skip: !_enabled, (tester) async {
    await tester.runAsync(() async {
      const sizes = [16.0, 20.0];
      const pad = 6.0;
      final types = TcgType.values;
      final colW = 20.0 + pad, rowH = 20.0 + pad;
      // por fondo: 2 filas (insignia 16, 20) + 2 (texto 16, 20)
      final w = (colW * types.length + pad).ceil(), blockH = (rowH * 4 + pad);
      final h = (blockH * 2).ceil();
      final rec = ui.PictureRecorder();
      final canvas = Canvas(rec);
      for (var b = 0; b < 2; b++) {
        final bg = b == 0 ? const Color(0xFFF4F1E4) : const Color(0xFF1B2030);
        final ink = b == 0 ? const Color(0xFF222222) : const Color(0xFFEDEDED);
        canvas.drawRect(Rect.fromLTWH(0, b * blockH, w.toDouble(), blockH), Paint()..color = bg);
        for (var r = 0; r < 4; r++) {
          final size = sizes[r % 2];
          final inline = r >= 2;
          for (var i = 0; i < types.length; i++) {
            canvas.save();
            canvas.translate(pad + i * colW, b * blockH + pad + r * rowH);
            TcgSymbolPainter(types[i], inline: inline, ink: ink).paint(canvas, Size(size, size));
            canvas.restore();
          }
        }
      }
      await _png(await rec.endRecording().toImage(w, h), '../../.scratch/sym/out/dart/real-size.png');
    });
  });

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
      await _png(image, '../../.scratch/out/shots/tcg-symbols-render.png');
    });
  });
}
