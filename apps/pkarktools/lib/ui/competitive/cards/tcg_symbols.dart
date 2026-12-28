import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';

/// Tipos de energía del JCC Pokémon (los símbolos que salen en las cartas).
/// El código es el del texto de la carta: «{R}» es Fuego.
enum TcgType {
  grass('G'),
  fire('R'),
  water('W'),
  lightning('L'),
  psychic('P'),
  fighting('F'),
  darkness('D'),
  metal('M'),
  dragon('N'),
  colorless('C');

  const TcgType(this.code);
  final String code;

  static TcgType? fromCode(String code) {
    for (final t in values) {
      if (t.code == code) return t;
    }
    return null;
  }

  /// Nombre oficial del tipo, en el idioma de la app (para lectores de pantalla).
  String label(AppLocalizations l) => switch (this) {
    grass => l.tcgTypeGrass,
    fire => l.tcgTypeFire,
    water => l.tcgTypeWater,
    lightning => l.tcgTypeLightning,
    psychic => l.tcgTypePsychic,
    fighting => l.tcgTypeFighting,
    darkness => l.tcgTypeDarkness,
    metal => l.tcgTypeMetal,
    dragon => l.tcgTypeDragon,
    colorless => l.tcgTypeColorless,
  };

  /// Color de la insignia (el de la carta).
  Color get color => switch (this) {
    grass => const Color(0xFF45B232),
    fire => const Color(0xFFE5481C),
    water => const Color(0xFF2BA7E3),
    lightning => const Color(0xFFF8BE18),
    psychic => const Color(0xFFB45CC8),
    fighting => const Color(0xFFD7632A),
    darkness => const Color(0xFF2B7F91),
    metal => const Color(0xFFB4B9BD),
    dragon => const Color(0xFFC9A431),
    colorless => const Color(0xFFF1F1EF),
  };
}

/// Símbolo de energía dibujado en vectores (no es una imagen ni una letra):
///  * insignia (`inline: false`): disco de color con el glifo en negro, como en
///    los costes de los ataques, la debilidad y el tipo de la carta;
///  * en el texto (`inline: true`): solo el glifo, con el color del texto, como
///    en las reglas impresas («proporciona 1 Energía ⬤»).
/// Lleva etiqueta de accesibilidad con el nombre del tipo.
class TcgSymbol extends StatelessWidget {
  const TcgSymbol(this.type, {super.key, this.size = 20, this.inline = false, this.color, this.semantics = true});

  final TcgType type;
  final double size;
  final bool inline;

  /// Color del glifo en modo texto (por defecto, el del texto).
  final Color? color;

  /// `false` si un padre ya describe el conjunto (p. ej. «coste: 2 × Agua»).
  final bool semantics;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? DefaultTextStyle.of(context).style.color ?? Theme.of(context).colorScheme.onSurface;
    final paint = SizedBox.square(
      dimension: size,
      child: CustomPaint(
        key: ValueKey('tcg-symbol-${type.code}${inline ? '-inline' : ''}'),
        painter: TcgSymbolPainter(type, inline: inline, ink: ink),
      ),
    );
    if (!semantics) return ExcludeSemantics(child: paint);
    return Semantics(label: type.label(AppLocalizations.of(context)), image: true, child: ExcludeSemantics(child: paint));
  }
}

/// Texto de carta con los símbolos `{R}` dibujados dentro de la línea. Crece
/// con el tamaño de texto del sistema.
class TcgRichText extends StatelessWidget {
  const TcgRichText(this.text, {super.key, this.style, this.textAlign});

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  static final _code = RegExp(r'\{([A-Z])\}');

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.merge(style);
    final scaler = MediaQuery.textScalerOf(context);
    final fontSize = base.fontSize ?? 14;
    final symbolSize = scaler.scale(fontSize) * 1.08;
    final spans = <InlineSpan>[];
    var at = 0;
    for (final m in _code.allMatches(text)) {
      if (m.start > at) spans.add(TextSpan(text: text.substring(at, m.start)));
      final type = TcgType.fromCode(m.group(1)!);
      if (type != null) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: TcgSymbol(type, size: symbolSize, inline: true, color: base.color),
          ),
        );
      }
      at = m.end;
    }
    if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
    return Text.rich(TextSpan(style: style, children: spans), textAlign: textAlign);
  }
}

/// Fila de insignias (coste de un ataque, tipos de una carta).
class TcgSymbolRow extends StatelessWidget {
  const TcgSymbolRow(this.codes, {super.key, this.size = 22, this.label});

  final List<String> codes;
  final double size;

  /// Texto leído por los lectores de pantalla en lugar de cada símbolo.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final scaled = MediaQuery.textScalerOf(context).scale(size);
    final l10n = AppLocalizations.of(context);
    final types = [for (final c in codes) ?TcgType.fromCode(c)];
    final row = Wrap(
      spacing: 3,
      runSpacing: 3,
      children: [for (final t in types) TcgSymbol(t, size: scaled, semantics: label == null)],
    );
    return Semantics(
      container: label != null,
      label: label ?? (types.isEmpty ? null : types.map((t) => t.label(l10n)).join(', ')),
      explicitChildNodes: label == null,
      child: label == null ? row : ExcludeSemantics(child: row),
    );
  }
}

/// Dibuja un símbolo en una caja cuadrada de lado `size`.
class TcgSymbolPainter extends CustomPainter {
  TcgSymbolPainter(this.type, {required this.inline, required this.ink});

  final TcgType type;
  final bool inline;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas.save();
    canvas.scale(s / 100);
    final glyph = _Glyphs.of(type);
    final black = const Color(0xFF14110F);
    if (inline) {
      // Solo el glifo, con los huecos de los detalles de color.
      var path = glyph.ink;
      if (glyph.accent != null) path = Path.combine(PathOperation.difference, path, glyph.accent!);
      canvas.drawPath(path, Paint()..color = ink);
    } else {
      final c = type.color;
      final disc = Rect.fromCircle(center: const Offset(50, 50), radius: 47);
      final light = Color.lerp(c, Colors.white, 0.55)!;
      canvas.drawCircle(
        const Offset(50, 50),
        47,
        Paint()
          ..shader = RadialGradient(center: const Alignment(-0.3, -0.45), radius: 1.0, colors: [light, c, Color.lerp(c, black, 0.22)!], stops: const [0, 0.55, 1]).createShader(disc),
      );
      // Borde negro fino y aro claro por dentro, como en las cartas.
      canvas.drawCircle(
        const Offset(50, 50),
        46.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = black,
      );
      canvas.drawCircle(
        const Offset(50, 50),
        43,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = Colors.white.withValues(alpha: 0.5),
      );
      // El glifo ocupa unos tres cuartos del disco.
      canvas.translate(50, 50);
      canvas.scale(0.74);
      canvas.translate(-50, -50);
      canvas.drawPath(glyph.ink, Paint()..color = black);
      if (glyph.accent != null) {
        canvas.drawPath(glyph.accent!, Paint()..color = (glyph.accentColor?.call(c) ?? c));
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(TcgSymbolPainter old) => old.type != type || old.inline != inline || old.ink != ink;
}

/// Un glifo: la tinta (negra) y, si lo tiene, los detalles que dejan ver el
/// color del tipo (nervios de la hoja, interior del ojo…).
class _Glyph {
  const _Glyph(this.ink, [this.accent, this.accentColor]);
  final Path ink;
  final Path? accent;
  final Color Function(Color base)? accentColor;
}

class _Glyphs {
  static final _cache = <TcgType, _Glyph>{};

  static _Glyph of(TcgType t) => _cache[t] ??= switch (t) {
    TcgType.grass => _grass(),
    TcgType.fire => _fire(),
    TcgType.water => _water(),
    TcgType.lightning => _lightning(),
    TcgType.psychic => _psychic(),
    TcgType.fighting => _fighting(),
    TcgType.darkness => _darkness(),
    TcgType.metal => _metal(),
    TcgType.dragon => _dragon(),
    TcgType.colorless => _colorless(),
  };

  static Path _circle(double x, double y, double r) => Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r));

  static Path _poly(List<double> xy) {
    final p = Path()..moveTo(xy[0], xy[1]);
    for (var i = 2; i < xy.length; i += 2) {
      p.lineTo(xy[i], xy[i + 1]);
    }
    return p..close();
  }

  static Path _stroke(double x1, double y1, double x2, double y2, double w) {
    final dx = x2 - x1, dy = y2 - y1;
    final len = math.sqrt(dx * dx + dy * dy);
    final nx = -dy / len * w / 2, ny = dx / len * w / 2;
    return _poly([x1 + nx, y1 + ny, x2 + nx, y2 + ny, x2 - nx, y2 - ny, x1 - nx, y1 - ny]);
  }

  /// Planta: hoja con su ramita (los nervios dejan ver el verde).
  static _Glyph _grass() {
    final leaf = Path()
      ..moveTo(50, 9)
      ..cubicTo(72, 22, 87, 46, 78, 68)
      ..cubicTo(73, 80, 62, 88, 51, 92)
      ..cubicTo(40, 88, 27, 80, 22, 68)
      ..cubicTo(13, 46, 28, 22, 50, 9)
      ..close();
    final veins = Path()
      ..addPath(_stroke(50, 92, 50, 26, 5.5), Offset.zero)
      ..addPath(_stroke(50, 74, 70, 56, 4.5), Offset.zero)
      ..addPath(_stroke(50, 74, 30, 56, 4.5), Offset.zero)
      ..addPath(_stroke(50, 58, 66, 42, 4.2), Offset.zero)
      ..addPath(_stroke(50, 58, 34, 42, 4.2), Offset.zero);
    return _Glyph(leaf, veins);
  }

  /// Fuego: llama con el hueco rojo en la base.
  static _Glyph _fire() {
    final flame = Path()
      ..moveTo(52, 5)
      ..cubicTo(56, 20, 66, 28, 72, 24)
      ..cubicTo(70, 34, 80, 40, 82, 56)
      ..cubicTo(84, 78, 68, 94, 50, 94)
      ..cubicTo(30, 94, 17, 80, 19, 62)
      ..cubicTo(20, 52, 24, 46, 30, 40)
      ..cubicTo(32, 46, 36, 50, 40, 50)
      ..cubicTo(38, 34, 42, 18, 52, 5)
      ..close();
    final core = Path()
      ..moveTo(50, 56)
      ..cubicTo(56, 64, 66, 70, 64, 80)
      ..cubicTo(62, 87, 56, 89, 50, 89)
      ..cubicTo(43, 89, 37, 85, 36, 78)
      ..cubicTo(35, 70, 44, 64, 50, 56)
      ..close();
    return _Glyph(flame, core);
  }

  /// Agua: gota curvada con su brillo.
  static _Glyph _water() {
    final drop = Path()
      ..moveTo(66, 9)
      ..cubicTo(64, 26, 80, 38, 82, 58)
      ..cubicTo(84, 78, 68, 92, 49, 92)
      ..cubicTo(30, 92, 16, 79, 17, 62)
      ..cubicTo(18, 46, 32, 44, 43, 38)
      ..cubicTo(55, 31, 64, 24, 66, 9)
      ..close();
    final shine = Path()..addOval(Rect.fromCenter(center: const Offset(38, 72), width: 22, height: 14));
    return _Glyph(drop, shine, (c) => Color.lerp(c, Colors.white, 0.35)!);
  }

  /// Rayo.
  static _Glyph _lightning() => _Glyph(_poly([62, 5, 20, 55, 44, 55, 33, 95, 80, 38, 56, 38, 74, 5]));

  /// Psíquico: ojo con la pupila en media luna.
  static _Glyph _psychic() {
    final eye = Path()
      ..moveTo(5, 50)
      ..cubicTo(22, 20, 78, 20, 95, 50)
      ..cubicTo(78, 80, 22, 80, 5, 50)
      ..close();
    final inner = Path()
      ..moveTo(14, 50)
      ..cubicTo(28, 29, 72, 29, 86, 50)
      ..cubicTo(72, 71, 28, 71, 14, 50)
      ..close();
    final iris = _circle(50, 50, 17);
    final ink = Path.combine(PathOperation.union, Path.combine(PathOperation.difference, eye, inner), iris);
    final crescent = Path.combine(PathOperation.difference, _circle(50, 50, 11), _circle(55, 46, 9.5));
    final accent = Path.combine(PathOperation.union, Path.combine(PathOperation.difference, inner, iris), crescent);
    return _Glyph(ink, accent);
  }

  /// Lucha: puño (cuatro dedos arriba y el pulgar escalonado).
  static _Glyph _fighting() {
    Path finger(double x, double top, double w, double bottom) =>
        Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(x, top, x + w, bottom), const Radius.circular(4)));
    final palm = Path()
      ..moveTo(12, 36)
      ..lineTo(88, 36)
      ..lineTo(88, 56)
      ..lineTo(74, 56)
      ..lineTo(74, 70)
      ..lineTo(60, 70)
      ..lineTo(60, 86)
      ..lineTo(12, 86)
      ..close();
    final fist = Path()
      ..addPath(palm, Offset.zero)
      ..addPath(finger(12, 12, 16, 44), Offset.zero)
      ..addPath(finger(31, 8, 16, 44), Offset.zero)
      ..addPath(finger(50, 8, 16, 44), Offset.zero)
      ..addPath(finger(69, 14, 16, 44), Offset.zero);
    final grooves = Path()
      ..addPath(_stroke(29.5, 30, 29.5, 46, 2.6), Offset.zero)
      ..addPath(_stroke(48.5, 30, 48.5, 46, 2.6), Offset.zero)
      ..addPath(_stroke(67.5, 30, 67.5, 46, 2.6), Offset.zero)
      ..addPath(_stroke(12, 56, 60, 56, 2.6), Offset.zero);
    return _Glyph(fist, grooves);
  }

  /// Oscuro: disco negro con una muesca redonda arriba (luna).
  static _Glyph _darkness() => _Glyph(Path.combine(PathOperation.difference, _circle(50, 54, 40), _circle(58, 31, 19)));

  /// Metálico: triángulo invertido entre tres abrazaderas.
  static _Glyph _metal() {
    final tri = _poly([29, 40, 71, 40, 50, 76]);
    final triHole = _poly([37, 45, 63, 45, 50, 66]);
    final brackets = Path()
      ..addPath(_poly([8, 28, 28, 14, 36, 22, 22, 32, 22, 46, 12, 46]), Offset.zero)
      ..addPath(_poly([92, 28, 72, 14, 64, 22, 78, 32, 78, 46, 88, 46]), Offset.zero)
      ..addPath(_poly([30, 90, 50, 80, 70, 90, 62, 97, 50, 90, 38, 97]), Offset.zero);
    final ink = Path.combine(PathOperation.union, Path.combine(PathOperation.difference, tri, triHole), brackets);
    return _Glyph(ink);
  }

  /// Dragón: garra en media luna con la punta hacia arriba a la derecha.
  static _Glyph _dragon() {
    final moon = Path.combine(PathOperation.difference, _circle(48, 54, 38), _circle(62, 42, 27));
    final tip = _poly([68, 8, 90, 36, 70, 34, 60, 22]);
    return _Glyph(Path.combine(PathOperation.union, moon, tip));
  }

  /// Incoloro: estrella de seis puntas.
  static _Glyph _colorless() {
    final p = Path();
    const cx = 50.0, cy = 50.0;
    for (var i = 0; i < 12; i++) {
      final r = i.isEven ? 42.0 : 24.0;
      final a = -math.pi / 2 + i * math.pi / 6;
      final x = cx + r * math.cos(a), y = cy + r * math.sin(a);
      i == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
    }
    return _Glyph(p..close());
  }
}
