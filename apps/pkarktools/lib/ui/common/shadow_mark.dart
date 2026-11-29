import 'package:flutter/material.dart';
import 'package:pkcore/pkcore.dart';

import '../../theme/app_theme.dart';
import 'event_mark.dart';
import 'format.dart';

/// Marca de Pokémon oscuro (Colosseum / XD): solo lectura para la interfaz.
///
/// Usa el estado que ya lee pkcore (`GcExtra.isShadow` / `isPurified`, que en
/// XD sale de la tabla de oscuros del save). Fuera de Colosseum/XD no se marca
/// nada, aunque el Pokémon venga de allí.
abstract final class ShadowMark {
  /// Morado oscuro legible sobre fondo claro y su versión clara para el tema oscuro.
  static const _light = Color(0xFF6B3FA0);
  static const _dark = Color(0xFFB794E6);

  /// Verde de «purificado» (el mismo de la sección del editor).
  static const purifiedColor = Color(0xFF3E9E6F);

  static Color color(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? _dark : _light;

  /// El Pokémon se marca como oscuro en [game]: solo en Colosseum/XD, y solo
  /// si sigue oscuro (un purificado no lleva marca).
  static bool applies(Pkm pk, GameVersion game) =>
      game.isColosseumOrXd && !pk.isEgg && (pk.gc?.isShadow ?? false);

  /// Fue oscuro y está purificado, en un save de Colosseum/XD.
  static bool purified(Pkm pk, GameVersion game) =>
      game.isColosseumOrXd && !pk.isEgg && (pk.gc?.isPurified ?? false);

  /// Máximo del medidor de corazón del id oscuro según las tablas del juego
  /// (null si el id no está en ellas).
  static int? maxGauge(GcExtra gc) {
    final enc = GcEncounter.byShadowId(gc.shadowId, xd: gc.kind == GcKind.xk3);
    return enc.isEmpty ? null : enc.first.gauge;
  }
}

/// Halo morado suave detrás del avatar de un Pokémon oscuro.
class ShadowAura extends StatelessWidget {
  const ShadowAura({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = ShadowMark.color(context);
    return IgnorePointer(
      child: Container(
        key: const ValueKey('shadow-aura'),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [c.withValues(alpha: 0.42), c.withValues(alpha: 0.18), c.withValues(alpha: 0)], stops: const [0, 0.55, 1]),
        ),
      ),
    );
  }
}

/// Llama negra centrada del Pokémon oscuro, con un fino contorno claro para
/// que se vea sobre el morado en los dos temas. Se pinta en un cuadrado de
/// [size] con el icono centrado (sin el relleno propio del icono).
class ShadowFlame extends StatelessWidget {
  const ShadowFlame({super.key, required this.size, this.onPurple = false});

  /// Lado del cuadrado que ocupa (la llama ocupa ~70 %).
  final double size;

  /// Dibuja su propio círculo morado (para el chip, que no lo tiene).
  final bool onPurple;

  static const flame = Color(0xFF111111);

  @override
  Widget build(BuildContext context) {
    final glyph = size * 0.72;
    final inner = SizedBox.square(
      key: const ValueKey('shadow-flame'),
      dimension: size,
      child: Stack(alignment: Alignment.center, children: [
        Icon(Icons.local_fire_department_rounded, size: glyph * 1.14, color: const Color(0xFFE9DDF7)),
        Icon(Icons.local_fire_department_rounded, size: glyph, color: flame),
      ]),
    );
    if (!onPurple) return Center(child: inner);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: ShadowMark.color(context), shape: BoxShape.circle),
      alignment: Alignment.center,
      child: inner,
    );
  }
}

/// Insignia redonda de Pokémon oscuro (huecos de caja y tarjetas del equipo).
/// Mantener pulsado o pasar el ratón muestra la explicación.
class ShadowBadge extends StatelessWidget {
  const ShadowBadge({super.key, this.size = 20});
  final double size;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: context.l10n.shadowMarkTooltip,
        child: Container(
          key: const ValueKey('shadow-mark'),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: ShadowMark.color(context),
            shape: BoxShape.circle,
            border: Border.all(color: context.tokens.base, width: 2),
          ),
          child: ShadowFlame(size: size - 4),
        ),
      );
}

/// Chip «Pokémon oscuro» / «Purificado» de la cabecera del editor, con la
/// explicación al mantener pulsado o pasar el ratón.
class ShadowStateChip extends StatelessWidget {
  const ShadowStateChip({super.key, required this.purified});
  final bool purified;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = purified ? ShadowMark.purifiedColor : ShadowMark.color(context);
    return Tooltip(
      message: purified ? l10n.shadowPurifiedTooltip : l10n.shadowMarkTooltip,
      child: Container(
        key: ValueKey(purified ? 'shadow-purified-chip' : 'shadow-chip'),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.6)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (purified) Icon(Icons.favorite_rounded, size: 13, color: color) else const ShadowFlame(size: 16, onPurple: true),
          const SizedBox(width: 5),
          Text(purified ? l10n.shadowStatePurified : l10n.shadowMarkChip, style: context.text.labelMedium),
        ]),
      ),
    );
  }
}

/// Progreso de purificación (medidor de corazón) en la cabecera del editor.
/// El save guarda lo que queda del medidor; el máximo sale de las tablas.
class ShadowHeartProgress extends StatelessWidget {
  const ShadowHeartProgress({super.key, required this.gc});
  final GcExtra gc;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final max = ShadowMark.maxGauge(gc);
    final left = gc.purification;
    final muted = context.text.bodySmall!.copyWith(color: context.tokens.muted);
    if (max == null || max <= 0) {
      return Text(l10n.shadowHeartUnknown('$left'), key: const ValueKey('shadow-heart'), style: muted);
    }
    final done = 1 - left.clamp(0, max) / max;
    return SizedBox(
      key: const ValueKey('shadow-heart'),
      width: 260,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: done,
            minHeight: 6,
            color: ShadowMark.color(context),
            backgroundColor: ShadowMark.color(context).withValues(alpha: 0.18),
          ),
        ),
        const SizedBox(height: 4),
        Text(l10n.shadowHeartProgress('$max', '${(done * 100).round()}', '$left'), style: muted),
      ]),
    );
  }
}

/// Color de borde/halo de un hueco marcado: oscuro gana al evento; null si no hay marca.
Color? slotMarkColor(BuildContext context, {required bool shadow, required bool event}) =>
    shadow ? ShadowMark.color(context) : (event ? EventMark.color(context) : null);

/// Resplandor suave (blur 10, opacidad 0,55) de un hueco de Pokémon oscuro / de evento.
/// Solo se pinta FUERA del borde: el interior del hueco no cambia de tono ni de tamaño
/// (el borde sólido de 2 dp lo pone el propio hueco, sobre su arista).
class MarkGlow extends StatelessWidget {
  const MarkGlow({super.key, required this.color, required this.radius, required this.child});
  final Color? color;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = color;
    if (c == null) return child;
    return CustomPaint(
      key: const ValueKey('mark-glow'),
      painter: _GlowPainter(c.withValues(alpha: 0.55), radius),
      child: child,
    );
  }
}

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.color, this.radius);
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    canvas.save();
    canvas.clipPath(
      Path.combine(PathOperation.difference, Path()..addRect((Offset.zero & size).inflate(60)), Path()..addRRect(rr)),
    );
    canvas.drawRRect(rr, Paint()..color = color..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlowPainter o) => o.color != color || o.radius != radius;
}

/// Insignias de evento (arriba a la derecha) y oscuro (abajo a la derecha) en
/// las esquinas de un avatar de [avatar] dp, del mismo tamaño que la de
/// variocolor (arriba a la izquierda, 36 %) y siempre dentro de sus límites.
/// Va dentro de un Stack.
class SlotMarkBadges extends StatelessWidget {
  const SlotMarkBadges({super.key, required this.avatar, this.shadow = false, this.event});
  final double avatar;
  final bool shadow;
  final String? event;

  @override
  Widget build(BuildContext context) {
    if (!shadow && event == null) return const SizedBox.shrink();
    final b = avatar * 0.36;
    return SizedBox.square(
      dimension: avatar,
      child: Stack(clipBehavior: Clip.none, children: [
        if (event != null) Positioned(right: 0, top: 0, child: EventBadge(name: event!, size: b)),
        if (shadow) Positioned(right: 0, bottom: 0, child: ShadowBadge(size: b)),
      ]),
    );
  }
}
