import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import 'tcg_symbol_paths.dart';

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

/// Símbolo de energía dibujado en vectores (no es una imagen ni una letra; los
/// trazados salen de las cartas impresas, ver `tcg_symbol_paths.dart`):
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

  static const _black = Color(0xFF14110F);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas.save();
    canvas.scale(s / 100);
    final glyph = TcgGlyphs.of(type);
    if (inline) {
      // Solo el glifo, llenando la caja y con el color del texto; los huecos
      // (nervios, brillo, pupila…) quedan transparentes.
      final b = glyph.bounds;
      final k = 96 / math.max(b.width, b.height);
      canvas.translate(50, 50);
      canvas.scale(k);
      canvas.translate(-b.center.dx, -b.center.dy);
      canvas.drawPath(glyph.path, Paint()..color = ink);
    } else {
      final c = type.color;
      final disc = Rect.fromCircle(center: const Offset(50, 50), radius: 47);
      final light = Color.lerp(c, Colors.white, 0.55)!;
      canvas.drawCircle(
        const Offset(50, 50),
        47,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.3, -0.45),
            radius: 1.0,
            colors: [light, c, Color.lerp(c, _black, 0.22)!],
            stops: const [0, 0.55, 1],
          ).createShader(disc),
      );
      // Borde negro fino y aro claro por dentro, como en las cartas.
      canvas.drawCircle(
        const Offset(50, 50),
        46.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = _black,
      );
      canvas.drawCircle(
        const Offset(50, 50),
        43,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = Colors.white.withValues(alpha: 0.5),
      );
      // El glifo ya está en el marco del disco (como en la carta): 1:1.
      canvas.drawPath(glyph.path, Paint()..color = _black);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(TcgSymbolPainter old) => old.type != type || old.inline != inline || old.ink != ink;
}

/// Trazado de un glifo (en el marco del disco, 100×100) y su caja.
class TcgGlyph {
  TcgGlyph._(this.path) : bounds = path.getBounds();
  final Path path;
  final Rect bounds;
}

class TcgGlyphs {
  static final _cache = <TcgType, TcgGlyph>{};

  static TcgGlyph of(TcgType t) => _cache[t] ??= TcgGlyph._(parseGlyphPath(tcgGlyphPaths[t.code]!));

  /// Interpreta un path SVG absoluto (M, L, C, Z); se rellena par-impar.
  static Path parseGlyphPath(String d) {
    final path = Path()..fillType = PathFillType.evenOdd;
    for (final m in RegExp(r'([MLCZ])([^MLCZ]*)').allMatches(d)) {
      final body = m.group(2)!.trim();
      final n = body.isEmpty ? const <double>[] : [for (final v in body.split(RegExp(r'[ ,]+'))) double.parse(v)];
      switch (m.group(1)) {
        case 'M':
          path.moveTo(n[0], n[1]);
        case 'L':
          for (var i = 0; i + 1 < n.length; i += 2) {
            path.lineTo(n[i], n[i + 1]);
          }
        case 'C':
          for (var i = 0; i + 5 < n.length; i += 6) {
            path.cubicTo(n[i], n[i + 1], n[i + 2], n[i + 3], n[i + 4], n[i + 5]);
          }
        case 'Z':
          path.close();
      }
    }
    return path;
  }
}
