import 'dart:convert';
import 'dart:io' show ZLibCodec;

import '../model/game.dart';
import 'showdown.dart';

/// Equipos en un código QR (2.8): el QR lleva el texto de Showdown del equipo.
///
/// Un equipo corto va tal cual (otras apps de Showdown lo leen); uno largo va comprimido (zlib) y en base64url con el prefijo
/// `PKARK1:` para que quepa en un QR que se pueda escanear con la cámara.
abstract final class QrTeamCodec {
  static const prefix = 'PKARK1:';

  /// Por debajo de estos caracteres el texto va sin comprimir.
  static const plainLimit = 700;

  /// Tope de caracteres de un QR escaneable con comodidad (versión ~25, corrección L).
  static const maxChars = 1800;

  /// El texto del QR de [showdownText].
  static String encode(String showdownText) {
    final text = showdownText.trim().replaceAll('\r\n', '\n');
    if (text.length <= plainLimit) return text;
    final z = ZLibCodec(level: 9, raw: true).encode(utf8.encode(text));
    return prefix + base64Url.encode(z).replaceAll('=', '');
  }

  /// `true` si [text] cabe en un QR.
  static bool fits(String qrText) => qrText.length <= maxChars;

  /// El texto de Showdown que lleva el QR, o null si no es un equipo (ni plano ni de PKArkTools).
  static String? decode(String scanned) {
    var t = scanned.trim();
    if (t.startsWith(prefix)) {
      try {
        var b = t.substring(prefix.length);
        b += '=' * ((4 - b.length % 4) % 4);
        t = utf8.decode(ZLibCodec(raw: true).decode(base64Url.decode(b)));
      } catch (_) {
        return null;
      }
    }
    // Debe leerse como al menos un set de Showdown con una especie reconocible.
    try {
      final sets = Showdown.parse(t);
      if (sets.isEmpty) return null;
      // Al menos un set con una especie que alguna generación conozca (no una URL ni un texto cualquiera).
      final known = sets.any((x) => Showdown.resolveSpecies(x.speciesText, GameVersion.scarletViolet) != null || Showdown.resolveSpecies(x.speciesText, GameVersion.platinum) != null);
      if (!known) return null;
    } catch (_) {
      return null;
    }
    return t;
  }
}
