import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:qr/qr.dart';
import 'package:zxing2/qrcode.dart';

/// Códigos QR (2.8): dibujo con el paquete `qr` y lectura de una imagen con `zxing2` (en escritorio no hay cámara).
abstract final class QrCodec {
  /// La matriz de módulos del QR de [text] (corrección de errores baja: cabe más texto).
  static QrImage image(String text) => QrImage(QrCode(payload: QrPayload.fromTypedData(Uint8List.fromList(utf8.encode(text))), errorCorrectLevel: QrErrorCorrectLevel.low));

  /// Los bytes de un PNG del QR de [text] (para las pruebas y para exportarlo).
  static Uint8List png(String text, {int scale = 6, int quiet = 4}) {
    final qr = image(text);
    final n = qr.moduleCount;
    final size = (n + quiet * 2) * scale;
    final out = img.Image(width: size, height: size);
    img.fill(out, color: img.ColorRgb8(255, 255, 255));
    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        if (!qr.isDark(r, c)) continue;
        img.fillRect(out,
            x1: (c + quiet) * scale, y1: (r + quiet) * scale, x2: (c + quiet + 1) * scale - 1, y2: (r + quiet + 1) * scale - 1, color: img.ColorRgb8(0, 0, 0));
      }
    }
    return Uint8List.fromList(img.encodePng(out));
  }

  /// Lee el primer QR de una imagen (PNG, JPG…); null si no hay ninguno legible.
  static String? decodeImage(Uint8List bytes) {
    final im = img.decodeImage(bytes);
    if (im == null) return null;
    final rgba = im.convert(numChannels: 4);
    final source = RGBLuminanceSource(rgba.width, rgba.height, rgba.getBytes(order: img.ChannelOrder.abgr).buffer.asInt32List());
    for (final binarizer in [HybridBinarizer(source), GlobalHistogramBinarizer(source)]) {
      try {
        return _text(QRCodeReader().decode(BinaryBitmap(binarizer), hints: DecodeHints()..put(DecodeHintType.tryHarder)));
      } catch (_) {
        // se prueba con el otro binarizador
      }
    }
    return null;
  }

  /// El texto del resultado: si el QR trae bytes (modo byte), se decodifican como UTF-8 (zxing los lee como ASCII/Latin-1).
  static String _text(Result r) {
    final seg = r.resultMetadata[ResultMetadataType.byteSegments];
    if (seg is List && seg.isNotEmpty && seg.every((e) => e is Int8List)) {
      try {
        return utf8.decode([for (final e in seg) ...(e as Int8List).map((b) => b & 0xFF)]);
      } catch (_) {
        // no era UTF-8: se queda el texto de zxing
      }
    }
    return r.text;
  }

  /// [decodeImage] fuera del hilo de la interfaz.
  static Future<String?> decodeImageAsync(Uint8List bytes) => compute(decodeImage, bytes);
}
