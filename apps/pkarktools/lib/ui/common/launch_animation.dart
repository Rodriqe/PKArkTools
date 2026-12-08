import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'brand_mark.dart';
import 'motion.dart';

/// Animación de inicio (2.8), solo al abrir la app en frío: el logo aparece creciendo un poco, un brillo recorre el metal, los
/// cristales destellan en celeste, aparece el nombre y el logo viaja a su sitio en la cabecera del Arca mientras el contenido
/// aparece y sus elementos entran escalonados. Tocar la pantalla la salta; con «reducir movimiento» no hay animación.
///
/// No retrasa nada: la app carga en paralelo debajo del fondo del splash (el mismo color que el splash nativo, sin parpadeo)
/// y la animación entera dura 1,2 s hasta que el contenido está a la vista.
class LaunchAnimation extends StatefulWidget {
  const LaunchAnimation({super.key, required this.child});
  final Widget child;

  /// Los tests lo apagan (salvo los de la propia animación). También se apaga tras reproducirse una vez.
  static bool enabled = true;
  static bool _played = false;

  /// Reinicia el «ya se reprodujo» (solo para pruebas).
  static void resetForTests() => _played = false;

  /// El logo de destino (el de la cabecera del Arca o el del carril): si hay uno en pantalla, el logo vuela hasta él.
  static GlobalKey? _target;

  /// ¿Sigue reproduciéndose? Las listas esperan a que termine para entrar escalonadas.
  static final ValueNotifier<bool> playing = ValueNotifier(false);

  /// Espera antes de que entren los elementos de las listas mientras suena la animación.
  static Duration listDelay = Duration.zero;

  /// Total en segundos de las fases (ver [_Timeline]).
  static const Duration total = Duration(milliseconds: 1250);

  @override
  State<LaunchAnimation> createState() => _LaunchAnimationState();
}

/// El logo pequeño de destino (cabecera del Arca / carril de escritorio): se registra para que el logo del splash vuele hasta él.
class LaunchTarget extends StatefulWidget {
  const LaunchTarget({super.key, required this.size});
  final double size;

  @override
  State<LaunchTarget> createState() => _LaunchTargetState();
}

class _LaunchTargetState extends State<LaunchTarget> {
  final GlobalKey _key = GlobalKey();

  @override
  void initState() {
    super.initState();
    LaunchAnimation._target = _key;
  }

  @override
  void dispose() {
    if (LaunchAnimation._target == _key) LaunchAnimation._target = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KeyedSubtree(key: _key, child: BrandMark(size: widget.size));
}

/// Fases de la animación (en segundos, de la maqueta aprobada).
abstract final class _Timeline {
  static const logoIn = (0.0, 0.55);
  static const sheen = (0.3, 1.0);
  static const glow = (0.35, 0.95);
  static const name = (0.4, 0.8);
  static const nameOut = (0.95, 1.25);
  static const fly = (0.95, 1.4);
  static const app = (1.15, 1.45);
  static const total = 1.45;
  static const logoHeight = 160.0;

  static double t(double seconds, (double, double) p, [Curve curve = Curves.linear]) =>
      curve.transform(((seconds - p.$1) / (p.$2 - p.$1)).clamp(0.0, 1.0));
}

class _LaunchAnimationState extends State<LaunchAnimation> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Duration(milliseconds: (_Timeline.total * 1000).round()));
  bool _active = false;
  Rect? _target;
  final _stack = GlobalKey();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_active || LaunchAnimation._played || !LaunchAnimation.enabled) return;
    LaunchAnimation._played = true;
    if (Motion.reduced(context)) return;
    _active = true;
    LaunchAnimation.playing.value = true;
    LaunchAnimation.listDelay = const Duration(milliseconds: 1200);
    _c.addListener(_onTick);
    _c.forward().whenComplete(_finish);
  }

  void _onTick() {
    // Al acercarse el vuelo se mide dónde está el logo de destino (ya construido bajo el telón).
    if (_target == null && _c.value * _Timeline.total >= _Timeline.fly.$1 - 0.05) _target = _measure();
  }

  Rect? _measure() {
    final box = LaunchAnimation._target?.currentContext?.findRenderObject();
    final root = _stack.currentContext?.findRenderObject();
    if (box is! RenderBox || root is! RenderBox || !box.hasSize || !box.attached || !root.attached) return null;
    return root.globalToLocal(box.localToGlobal(Offset.zero)) & box.size;
  }

  void _finish() {
    LaunchAnimation.playing.value = false;
    LaunchAnimation.listDelay = Duration.zero;
    if (mounted) setState(() => _active = false);
  }

  void _skip() {
    if (!_active) return;
    _c.stop();
    _finish();
  }

  @override
  void dispose() {
    _c.dispose();
    LaunchAnimation.playing.value = false;
    LaunchAnimation.listDelay = Duration.zero;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_active) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final s = _c.value * _Timeline.total;
        final app = _Timeline.t(s, _Timeline.app, Curves.easeOut);
        return Stack(key: _stack, fit: StackFit.expand, children: [
          Opacity(opacity: app, child: IgnorePointer(ignoring: app < 1, child: widget.child)),
          if (_c.isAnimating || _c.value < 1)
            Positioned.fill(
              child: GestureDetector(
                key: const ValueKey('launch-overlay'),
                behavior: HitTestBehavior.opaque,
                onTap: _skip,
                child: _Splash(s: s, target: _target),
              ),
            ),
        ]);
      },
    );
  }
}

/// El telón: fondo del color del splash nativo y, encima, el logo con su brillo, el destello celeste y el nombre.
class _Splash extends StatelessWidget {
  const _Splash({required this.s, required this.target});
  final double s;
  final Rect? target;

  static const _bg = Color(0xFF151927);
  static const _cyan = Color(0xFF4FD1C5);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final logoH = math.min(size.shortestSide * 0.5, 190.0);
    final logoW = logoH * BrandMark.aspect;
    final center = Offset(size.width / 2, size.height * 0.42);
    final base = Rect.fromCenter(center: center, width: logoW, height: logoH);
    final app = _Timeline.t(s, _Timeline.app, Curves.easeOut);
    final inT = _Timeline.t(s, _Timeline.logoIn, Motion.emphasizedDecelerate);
    final flyT = _Timeline.t(s, _Timeline.fly, Curves.easeInOutCubic);
    // Posición y escala del logo: del centro al logo de destino (si no hay ninguno, se queda y se apaga).
    final to = target;
    final rect = to == null ? base : Rect.lerp(base, to, flyT)!;
    final scale = 0.82 + 0.18 * inT;
    final logoOpacity = (inT * (1 - (to == null ? flyT : _Timeline.t(s, (_Timeline.fly.$1 + 0.2, _Timeline.fly.$2 + 0.05))))).clamp(0.0, 1.0);
    final sheenP = _Timeline.t(s, _Timeline.sheen, Curves.easeOut);
    final glowP = _Timeline.t(s, _Timeline.glow);
    final glow = math.sin(glowP * math.pi);
    final nameIn = _Timeline.t(s, _Timeline.name);
    final nameOut = _Timeline.t(s, _Timeline.nameOut);
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: Opacity(opacity: 1 - app, child: const ColoredBox(color: _bg))),
      Positioned.fromRect(
        rect: rect,
        child: Opacity(
          opacity: logoOpacity,
          child: Transform.scale(
            scale: flyT > 0 ? 1.0 : scale,
            child: Stack(fit: StackFit.expand, children: [
              ShaderMask(
                blendMode: BlendMode.srcATop,
                shaderCallback: (b) {
                  final w = b.width * 2.5;
                  final dx = b.width * (1.5 - 2.1 * sheenP);
                  return LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: const [Color(0x00FFFFFF), Color(0xD9FFFFFF), Color(0x00FFFFFF)],
                    stops: const [0.35, 0.5, 0.65],
                  ).createShader(Rect.fromLTWH(b.left + dx - b.width, b.top, w, b.height));
                },
                child: BrandMark(size: rect.height, semanticLabel: null),
              ),
              // El destello celeste de los cristales (parte alta del escudo).
              Positioned(
                left: rect.width * 0.15,
                width: rect.width * 0.7,
                top: rect.height * 0.18,
                height: rect.height * 0.22,
                child: Opacity(
                  opacity: glow.clamp(0.0, 1.0),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(colors: [_cyan.withValues(alpha: 0.7), _cyan.withValues(alpha: 0)]),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        top: base.bottom + 22,
        child: Opacity(
          opacity: (nameIn * (1 - nameOut)).clamp(0.0, 1.0),
          child: Text(
            'PKARKTOOLS',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFECEEF6), fontFamily: 'Bricolage', fontSize: 15, letterSpacing: 2.7, fontWeight: FontWeight.w700, decoration: TextDecoration.none),
          ),
        ),
      ),
    ]);
  }
}
