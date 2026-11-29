import 'package:flutter/material.dart';
import 'package:pkcore/pkcore.dart';

import '../../theme/app_theme.dart';
import 'format.dart';

/// Marca de Pokémon de evento: solo cuando hay encuentro fatídico y una carta
/// real de distribución que cuadra ([EventMatch.marked]); nunca por suposición.
abstract final class EventMark {
  /// Dorado legible sobre fondo claro y su versión clara para el tema oscuro.
  static const _light = Color(0xFFB8860B);
  static const _dark = Color(0xFFF2C14E);

  static Color color(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? _dark : _light;

  /// Nombre de la carta de [pk], o null si no se marca.
  static String? nameOf(Pkm pk) {
    final g = EventMatch.marked(pk);
    return g == null ? null : EventMatch.cardName(g);
  }
}

/// Halo dorado suave detrás del avatar (no se dibuja si ya hay halo oscuro).
class EventAura extends StatelessWidget {
  const EventAura({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = EventMark.color(context);
    return IgnorePointer(
      child: Container(
        key: const ValueKey('event-aura'),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [c.withValues(alpha: 0.34), c.withValues(alpha: 0.14), c.withValues(alpha: 0)], stops: const [0, 0.55, 1]),
        ),
      ),
    );
  }
}

/// Insignia de regalo con «Evento: carta» al mantener pulsado o pasar el ratón.
class EventBadge extends StatelessWidget {
  const EventBadge({super.key, required this.name, this.size = 16});
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: context.l10n.eventMarkTooltip(name),
        child: Container(
          key: const ValueKey('event-mark'),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: EventMark.color(context),
            shape: BoxShape.circle,
            border: Border.all(color: context.tokens.base, width: 2),
          ),
          child: Icon(Icons.card_giftcard_rounded, size: size * 0.6,
              color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF3A2A00) : Colors.white),
        ),
      );
}

/// Chip «Evento: carta» de la cabecera del editor.
class EventStateChip extends StatelessWidget {
  const EventStateChip({super.key, required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final color = EventMark.color(context);
    final text = context.l10n.eventMarkTooltip(name);
    return Tooltip(
      message: text,
      child: Container(
        key: const ValueKey('event-chip'),
        constraints: const BoxConstraints(maxWidth: 260),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.6)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.card_giftcard_rounded, size: 13, color: color),
          const SizedBox(width: 5),
          Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.labelMedium)),
        ]),
      ),
    );
  }
}
