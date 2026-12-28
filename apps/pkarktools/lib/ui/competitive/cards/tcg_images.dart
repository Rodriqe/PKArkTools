import 'dart:async';

import 'package:flutter/material.dart';

import '../../../data/sprites/sprites.dart';
import '../../../data/tcg/tcg_image_cache.dart';
import '../../../data/tcg/tcg_meta.dart';
import '../../../data/tcg/tcg_sprites.dart';
import '../../../theme/app_theme.dart';
import '../../common/format.dart';
import '../../common/sprite_image.dart';

/// Proporción de una carta del JCC Pokémon (63 × 88 mm).
const tcgCardAspect = 63 / 88;

/// Imagen real de una carta, descargada al verla (TCGdex) y guardada en la
/// caché con límite de tamaño. Mientras carga muestra un hueco con «Cargando»;
/// sin conexión o si no existe, un estado claro («Sin conexión», «Sin
/// imagen»): nunca una carta inventada, iniciales ni marcadores.
class TcgCardImage extends StatefulWidget {
  const TcgCardImage({super.key, required this.card, this.quality = TcgImageQuality.low, this.showLabels = false, this.cache});

  final TcgCard card;
  final TcgImageQuality quality;

  /// Textos del estado («Sin conexión», «Reintentar») además del icono; solo
  /// cuando hay sitio (carta en grande).
  final bool showLabels;

  /// Caché de imágenes; por defecto la global.
  final TcgImageCache? cache;

  @override
  State<TcgCardImage> createState() => _TcgCardImageState();
}

class _TcgCardImageState extends State<TcgCardImage> {
  TcgImageResult? _result;
  String? _loadedFor;

  TcgImageCache get _cache => widget.cache ?? TcgImageCache.instance;

  String? _base(BuildContext context) => widget.card.imageBase(spanish: context.isSpanish);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ensure();
  }

  @override
  void didUpdateWidget(TcgCardImage old) {
    super.didUpdateWidget(old);
    _ensure();
  }

  void _ensure() {
    final base = _base(context);
    final key = base == null ? null : '$base/${widget.quality.name}';
    if (key == _loadedFor) return;
    _loadedFor = key;
    _result = null;
    if (base == null) {
      _result = const TcgImageResult.fail(TcgImageFailure.missing);
      return;
    }
    final url = tcgImageUrl(base, widget.quality);
    final cached = _cache.peek(url);
    if (cached != null) {
      _result = TcgImageResult.ok(cached);
      return;
    }
    unawaited(
      _cache.load(url).then((r) {
        if (mounted && _loadedFor == key) setState(() => _result = r);
      }),
    );
  }

  void _retry() {
    _cache.clearFailures();
    _loadedFor = null;
    setState(_ensure);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = _result;
    final name = widget.card.text(spanish: context.isSpanish).name;
    return AspectRatio(
      aspectRatio: tcgCardAspect,
      child: LayoutBuilder(
        builder: (context, c) {
          final radius = BorderRadius.circular(c.maxWidth * 0.045);
          final bytes = r?.bytes;
          if (bytes != null) {
            return ClipRRect(
              borderRadius: radius,
              child: Image.memory(
                bytes,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                semanticLabel: name,
                errorBuilder: (_, _, _) => _Placeholder(radius: radius, failure: TcgImageFailure.invalid, labels: widget.showLabels, onRetry: null),
              ),
            );
          }
          if (r == null) {
            return Semantics(
              label: l10n.tcgImageLoading,
              child: _Placeholder(radius: radius, failure: null, labels: widget.showLabels, onRetry: null),
            );
          }
          return _Placeholder(
            radius: radius,
            failure: r.failure,
            labels: widget.showLabels,
            onRetry: r.failure == TcgImageFailure.offline ? _retry : null,
          );
        },
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.radius, required this.failure, required this.labels, required this.onRetry});

  final BorderRadius radius;

  /// null = cargando.
  final TcgImageFailure? failure;
  final bool labels;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.tokens.muted;
    final offline = failure == TcgImageFailure.offline;
    final (icon, text) = switch (failure) {
      null => (null, l10n.tcgImageLoading),
      TcgImageFailure.offline => (Icons.cloud_off_rounded, l10n.tcgImageOffline),
      _ => (Icons.image_not_supported_outlined, l10n.tcgImageMissing),
    };
    return Container(
      key: ValueKey('tcg-image-${failure?.name ?? 'loading'}'),
      decoration: BoxDecoration(
        color: context.tokens.sunken,
        borderRadius: radius,
        border: Border.all(color: context.tokens.hairline),
      ),
      padding: const EdgeInsets.all(4),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon == null)
                SizedBox(
                  width: labels ? 28 : 16,
                  height: labels ? 28 : 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: muted),
                )
              else
                Icon(icon, size: labels ? 32 : 18, color: muted),
              if (labels) ...[
                const SizedBox(height: 8),
                Text(text, textAlign: TextAlign.center, style: context.text.bodyMedium!.copyWith(color: muted)),
              ],
              if (labels && offline) ...[
                const SizedBox(height: 4),
                Text(l10n.tcgImageOfflineHint, textAlign: TextAlign.center, style: context.text.bodySmall!.copyWith(color: muted)),
                if (onRetry != null) TextButton(key: const ValueKey('tcg-image-retry'), onPressed: onRetry, child: Text(l10n.tcgImageRetry)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Sprites reales de los Pokémon de un mazo (los iconos de Limitless, ya
/// traducidos a los iconos de la app, que se descargan bajo demanda). Sin
/// icono reconocible no se pinta nada: nunca iniciales ni marcadores.
class TcgDeckSprites extends StatelessWidget {
  const TcgDeckSprites({super.key, required this.icons, this.size = 40});

  final List<String> icons;
  final double size;

  /// Ancho que ocupa siempre (para alinear las filas de una lista).
  static double widthFor(double size) => size * 1.75;

  @override
  Widget build(BuildContext context) {
    final refs = tcgDeckSpriteRefs(icons);
    return SizedBox(
      width: widthFor(size),
      height: size,
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final r in refs)
              SizedBox(
                width: refs.length == 1 ? size : size * 0.82,
                child: OverflowBox(
                  maxWidth: size,
                  maxHeight: size,
                  child: SpriteImage(sprite: r, size: size),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Para tests y la caché: las referencias de sprite de los iconos de un mazo.
List<SpriteRef> tcgDeckSpriteRefs(List<String> icons) => [for (final i in icons.take(2)) ?TcgSprites.ref(i)];
