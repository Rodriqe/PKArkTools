import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pkcore/pkcore.dart';

import '../../theme/app_theme.dart';
import 'format.dart';

/// Marca de Pokémon de evento: solo cuando hay encuentro fatídico y una carta
/// real de distribución que cuadra ([EventMatch.marked]); nunca por suposición.
abstract final class EventMark {
  /// Verde esmeralda (más oscuro en el tema claro para tener contraste).
  static const _light = Color(0xFF1E9E5A);
  static const _dark = Color(0xFF3DDC84);

  /// Regalo oscuro sobre el esmeralda (los dos temas).
  static const ink = Color(0xFF07301A);

  static Color color(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? _dark : _light;

  /// Nombre de la carta de [pk], o null si no se marca.
  static String? nameOf(Pkm pk) {
    final g = EventMatch.marked(pk);
    return g == null ? null : EventMatch.cardName(g);
  }
}

/// Halo verde suave detrás del avatar (no se dibuja si ya hay halo oscuro).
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

/// Insignia redonda de regalo con «Evento: carta» al mantener pulsado o pasar el ratón.
class EventBadge extends StatelessWidget {
  const EventBadge({super.key, required this.name, this.size = 20});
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
          alignment: Alignment.center,
          child: Icon(Icons.card_giftcard_rounded, size: size * 0.6, color: EventMark.ink),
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
          color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF0F3322) : const Color(0xFFDDF4E7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.8)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: const Icon(Icons.card_giftcard_rounded, size: 12, color: EventMark.ink),
          ),
          const SizedBox(width: 6),
          Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.labelMedium!.copyWith(color: color))),
        ]),
      ),
    );
  }
}

/// Nota bajo «Encuentro fatídico»: qué carta oficial coincide y enlace al
/// explorador de eventos.
class EventCardNote extends StatelessWidget {
  const EventCardNote({super.key, required this.pk});
  final Pkm pk;

  @override
  Widget build(BuildContext context) {
    final g = EventMatch.marked(pk);
    if (g == null) return const SizedBox.shrink();
    final color = EventMark.color(context);
    final router = GoRouter.maybeOf(context);
    return Padding(
      key: const ValueKey('event-card-note'),
      padding: const EdgeInsets.only(bottom: 10),
      child: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Icon(Icons.card_giftcard_rounded, size: 18, color: color),
        Text(context.l10n.eventMatchesCard(EventMatch.cardName(g)), style: context.text.bodyMedium),
        TextButton(
          key: const ValueKey('event-open-explorer'),
          style: TextButton.styleFrom(visualDensity: VisualDensity.compact, foregroundColor: color),
          onPressed: router == null ? null : () => router.go('/dex/eventos?especie=${g.species}'),
          child: Text(context.l10n.eventOpenExplorer),
        ),
      ]),
    );
  }
}
