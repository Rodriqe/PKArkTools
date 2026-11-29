import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pkcore/pkcore.dart';

import '../../theme/app_theme.dart';
import 'format.dart';

/// Chips de origen de la cabecera del editor: símbolo regional («Símbolo de
/// Galar · Pokémon Espada») y «Listo para combatir». Los iconos son propios,
/// inspirados en cada símbolo (no copian los logotipos).
abstract final class OriginChips {
  static const _light = Color(0xFF2F5FBF);
  static const _dark = Color(0xFF8FB4FF);
  static Color color(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? _dark : _light;

  static String symbolName(BuildContext context, OriginSymbol s) {
    final l = context.l10n;
    return switch (s) {
      OriginSymbol.pentagon => l.originSymbolPentagon,
      OriginSymbol.alola => l.originSymbolAlola,
      OriginSymbol.gameBoy => l.originSymbolGameBoy,
      OriginSymbol.goSymbol => l.originSymbolGo,
      OriginSymbol.letsGo => l.originSymbolLetsGo,
      OriginSymbol.galar => l.originSymbolGalar,
      OriginSymbol.sinnoh => l.originSymbolSinnoh,
      OriginSymbol.hisui => l.originSymbolHisui,
      OriginSymbol.paldea => l.originSymbolPaldea,
      OriginSymbol.luminalia => l.originSymbolLuminalia,
    };
  }

  static String tip(BuildContext context, OriginSymbol s) {
    final l = context.l10n;
    return switch (s) {
      OriginSymbol.pentagon => l.originTipPentagon,
      OriginSymbol.alola => l.originTipAlola,
      OriginSymbol.gameBoy => l.originTipGameBoy,
      OriginSymbol.goSymbol => l.originTipGo,
      OriginSymbol.letsGo => l.originTipLetsGo,
      OriginSymbol.galar => l.originTipGalar,
      OriginSymbol.sinnoh => l.originTipSinnoh,
      OriginSymbol.hisui => l.originTipHisui,
      OriginSymbol.paldea => l.originTipPaldea,
      OriginSymbol.luminalia => l.originTipLuminalia,
    };
  }

  /// Texto del chip: «símbolo · juego de origen».
  static String text(BuildContext context, OriginSymbol s, int version) {
    final l = context.l10n;
    final es = Localizations.localeOf(context).languageCode == 'es';
    var game = OriginSymbols.gameName(version, es: es) ?? '';
    if (s == OriginSymbol.gameBoy) game = l.originGameVc(game);
    return game.isEmpty ? symbolName(context, s) : l.originChipText(symbolName(context, s), game);
  }
}

/// Chip del símbolo de origen de [pk] en [game]; no dibuja nada si no lo tiene.
class OriginSymbolChip extends StatelessWidget {
  const OriginSymbolChip({super.key, required this.symbol, required this.version});
  final OriginSymbol symbol;
  final int version;

  @override
  Widget build(BuildContext context) => _OriginPill(
        key: const ValueKey('origin-chip'),
        text: OriginChips.text(context, symbol, version),
        tip: OriginChips.tip(context, symbol),
        icon: OriginGlyph(symbol: symbol, color: OriginChips.color(context)),
      );
}

/// Chip «Listo para combatir» (Espada/Escudo).
class BattleReadyChip extends StatelessWidget {
  const BattleReadyChip({super.key});

  @override
  Widget build(BuildContext context) => _OriginPill(
        key: const ValueKey('battle-ready-chip'),
        text: context.l10n.battleReadyChip,
        tip: context.l10n.battleReadyTip,
        icon: OriginGlyph(symbol: null, color: OriginChips.color(context)),
      );
}

class _OriginPill extends StatelessWidget {
  const _OriginPill({super.key, required this.text, required this.tip, required this.icon});
  final String text;
  final String tip;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final color = OriginChips.color(context);
    return Tooltip(
      message: tip,
      triggerMode: TooltipTriggerMode.longPress,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.55)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          icon,
          const SizedBox(width: 5),
          Flexible(child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.labelMedium)),
        ]),
      ),
    );
  }
}

/// Icono de 16 dp de un símbolo (null = estrella de ocho puntas, «Listo para combatir»).
class OriginGlyph extends StatelessWidget {
  const OriginGlyph({super.key, required this.symbol, required this.color, this.size = 16});
  final OriginSymbol? symbol;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _GlyphPainter(symbol, color));
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.symbol, this.color);
  final OriginSymbol? symbol;
  final Color color;

  Path _poly(Offset c, double r, int n, {double rot = -math.pi / 2, double inner = 1}) {
    final p = Path();
    final pts = inner == 1 ? n : n * 2;
    for (var i = 0; i < pts; i++) {
      final rr = inner == 1 || i.isEven ? r : r * inner;
      final a = rot + 2 * math.pi * i / pts;
      final o = c + Offset(math.cos(a), math.sin(a)) * rr;
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    return p..close();
  }

  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final r = s.width / 2 - 1;
    final fill = Paint()..color = color;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    switch (symbol) {
      case null:
        canvas.drawPath(_poly(c, r + 0.5, 8, inner: 0.5), fill);
      case OriginSymbol.pentagon:
        canvas.drawPath(_poly(c, r, 5), fill);
      case OriginSymbol.alola:
        canvas.drawCircle(c, r - 0.8, line);
        canvas.drawArc(Rect.fromCircle(center: c, radius: r * 0.45), 0, math.pi * 1.5, false, line);
      case OriginSymbol.gameBoy:
        final body = RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: r * 1.5, height: r * 2), const Radius.circular(2));
        canvas.drawRRect(body, line);
        canvas.drawRect(Rect.fromCenter(center: c.translate(0, -r * 0.3), width: r * 0.9, height: r * 0.7), fill);
        canvas.drawCircle(c.translate(0, r * 0.55), 1.2, fill);
      case OriginSymbol.goSymbol:
        canvas.drawCircle(c, r - 0.5, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 1.1);
        final tp = TextPainter(
          text: TextSpan(text: 'G', style: TextStyle(color: color, fontSize: s.width * 0.66, fontWeight: FontWeight.w900, height: 1)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
      case OriginSymbol.letsGo:
        canvas.drawCircle(c.translate(0, r * 0.25), r * 0.7, fill);
        for (final sx in [-1.0, 1.0]) {
          canvas.drawPath(
              Path()
                ..moveTo(c.dx + sx * r * 0.2, c.dy - r * 0.2)
                ..lineTo(c.dx + sx * r * 0.85, c.dy - r)
                ..lineTo(c.dx + sx * r * 0.75, c.dy + r * 0.05)
                ..close(),
              fill);
        }
      case OriginSymbol.galar:
        canvas.drawPath(
            Path()
              ..moveTo(c.dx - r * 0.8, c.dy - r * 0.8)
              ..lineTo(c.dx + r * 0.8, c.dy - r * 0.8)
              ..lineTo(c.dx + r * 0.8, c.dy + r * 0.1)
              ..quadraticBezierTo(c.dx + r * 0.7, c.dy + r * 0.7, c.dx, c.dy + r)
              ..quadraticBezierTo(c.dx - r * 0.7, c.dy + r * 0.7, c.dx - r * 0.8, c.dy + r * 0.1)
              ..close(),
            line);
      case OriginSymbol.sinnoh:
        canvas.drawPath(_poly(c, r, 4), line);
        canvas.drawCircle(c, 1.5, fill);
      case OriginSymbol.hisui:
        canvas.drawPath(
            Path()
              ..moveTo(c.dx - r, c.dy + r * 0.8)
              ..lineTo(c.dx - r * 0.2, c.dy - r * 0.7)
              ..lineTo(c.dx + r * 0.2, c.dy - r * 0.1)
              ..lineTo(c.dx + r * 0.5, c.dy - r * 0.5)
              ..lineTo(c.dx + r, c.dy + r * 0.8)
              ..close(),
            fill);
      case OriginSymbol.paldea:
        for (var i = 0; i < 4; i++) {
          final a = math.pi / 4 + i * math.pi / 2;
          canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * r * 0.5, r * 0.4, fill);
        }
      case OriginSymbol.luminalia:
        canvas.drawPath(_poly(c, r + 0.5, 4, inner: 0.3), fill);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter o) => o.symbol != symbol || o.color != color;
}
