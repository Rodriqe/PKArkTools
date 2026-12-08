import 'dart:async';

import 'package:flutter/material.dart';

/// Movimiento de PKArkTools (2.8): duraciones y curvas de Material 3 en un solo sitio, para que toda la app se mueva igual.
///
/// Con «reducir movimiento» del sistema (`MediaQuery.disableAnimations`) nada se anima: las transiciones son instantáneas.
abstract final class Motion {
  // Duraciones (tokens `md.sys.motion.duration`).
  static const Duration short2 = Duration(milliseconds: 100);
  static const Duration short4 = Duration(milliseconds: 200);
  static const Duration medium1 = Duration(milliseconds: 250);
  static const Duration medium2 = Duration(milliseconds: 300);
  static const Duration medium4 = Duration(milliseconds: 400);
  static const Duration long2 = Duration(milliseconds: 500);

  // Curvas (tokens `md.sys.motion.easing`).
  static const Curve standard = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve standardDecelerate = Cubic(0.0, 0.0, 0.0, 1.0);
  static const Curve standardAccelerate = Cubic(0.3, 0.0, 1.0, 1.0);
  static const Curve emphasized = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1.0);
  static const Curve emphasizedAccelerate = Cubic(0.3, 0.0, 0.8, 0.15);

  /// Retraso entre elementos que entran escalonados, y cuántos escalones como máximo.
  static const Duration stagger = Duration(milliseconds: 45);
  static const int staggerSteps = 8;

  /// `true` si el sistema pide no animar.
  static bool reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

/// Transición de las pantallas que se abren encima de otra (eje compartido en X: entra deslizándose desde la derecha con un
/// fundido; la de debajo se desplaza un poco y se apaga). Las pantallas completas (editor) suben desde abajo.
class MotionPageTransitionsBuilder extends PageTransitionsBuilder {
  const MotionPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    if (Motion.reduced(context)) return child;
    final enter = CurvedAnimation(parent: animation, curve: Motion.emphasizedDecelerate, reverseCurve: Motion.emphasizedAccelerate);
    final fade = CurvedAnimation(parent: animation, curve: const Interval(0.0, 0.6, curve: Curves.linear));
    final under = CurvedAnimation(parent: secondaryAnimation, curve: Motion.emphasizedDecelerate, reverseCurve: Motion.emphasizedAccelerate);
    final Offset from = route.fullscreenDialog ? const Offset(0, 0.06) : const Offset(0.08, 0);
    return SlideTransition(
      position: Tween<Offset>(begin: Offset.zero, end: route.fullscreenDialog ? Offset.zero : const Offset(-0.04, 0)).animate(under),
      child: FadeTransition(
        opacity: Tween<double>(begin: 1, end: route.fullscreenDialog ? 1 : 0.0).animate(CurvedAnimation(parent: secondaryAnimation, curve: const Interval(0.0, 0.5))),
        child: SlideTransition(
          position: Tween<Offset>(begin: from, end: Offset.zero).animate(enter),
          child: FadeTransition(opacity: fade, child: child),
        ),
      ),
    );
  }
}

/// Cambio de sección con fundido encadenado (fade-through): la que sale se apaga rápido y la que entra aparece con un
/// ligero aumento. Mantiene vivas todas las secciones (como un `IndexedStack`) y solo las que se mueven pagan el fundido.
class BranchSwitcher extends StatefulWidget {
  const BranchSwitcher({super.key, required this.index, required this.children});
  final int index;
  final List<Widget> children;

  @override
  State<BranchSwitcher> createState() => _BranchSwitcherState();
}

class _BranchSwitcherState extends State<BranchSwitcher> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Motion.medium2, value: 1);
  int? _from;

  @override
  void didUpdateWidget(BranchSwitcher old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    if (Motion.reduced(context)) {
      _from = null;
      _c.value = 1;
      return;
    }
    _from = old.index;
    _c.forward(from: 0).whenComplete(() {
      if (mounted) setState(() => _from = null);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: [
      for (var i = 0; i < widget.children.length; i++) _slot(i),
    ]);
  }

  /// Cada sección lleva siempre la misma cadena de widgets (solo cambian sus propiedades): así su estado no se reconstruye
  /// al pasar de oculta a visible.
  Widget _slot(int i) {
    final current = i == widget.index;
    final leaving = i == _from;
    final visible = current || leaving;
    final Animation<double> opacity;
    final Animation<double> scale;
    if (_from == null || !visible) {
      opacity = kAlwaysCompleteAnimation;
      scale = kAlwaysCompleteAnimation;
    } else if (current) {
      final k = CurvedAnimation(parent: _c, curve: const Interval(0.3, 1.0, curve: Motion.emphasizedDecelerate));
      opacity = k;
      scale = Tween<double>(begin: 0.97, end: 1).animate(k);
    } else {
      opacity = Tween<double>(begin: 1, end: 0).animate(CurvedAnimation(parent: _c, curve: const Interval(0.0, 0.3, curve: Curves.easeIn)));
      scale = kAlwaysCompleteAnimation;
    }
    return Offstage(
      offstage: !visible,
      child: TickerMode(
        enabled: visible,
        child: IgnorePointer(
          ignoring: !current,
          child: FadeTransition(opacity: opacity, child: ScaleTransition(scale: scale, child: widget.children[i])),
        ),
      ),
    );
  }
}

/// Marca el momento en que se creó una lista: los elementos que se construyen justo después entran escalonados; los que
/// aparecen más tarde al desplazarse aparecen ya, sin retraso.
class StaggerScope extends StatefulWidget {
  const StaggerScope({super.key, required this.child});
  final Widget child;

  static DateTime? createdOf(BuildContext c) => c.dependOnInheritedWidgetOfExactType<_StaggerCreated>()?.created;

  @override
  State<StaggerScope> createState() => _StaggerScopeState();
}

class _StaggerScopeState extends State<StaggerScope> {
  final DateTime _created = DateTime.now();

  @override
  Widget build(BuildContext context) => _StaggerCreated(created: _created, child: widget.child);
}

class _StaggerCreated extends InheritedWidget {
  const _StaggerCreated({required this.created, required super.child});
  final DateTime created;

  @override
  bool updateShouldNotify(_StaggerCreated old) => false;
}

/// Un elemento de una lista que entra con un fundido y un pequeño deslizamiento hacia arriba, escalonado por [index].
class StaggerIn extends StatefulWidget {
  const StaggerIn({super.key, required this.index, required this.child, this.delay = Duration.zero, this.window = const Duration(milliseconds: 700)});
  final int index;
  final Widget child;

  /// Espera extra antes de la primera (p. ej., a que termine la animación de inicio).
  final Duration delay;

  /// Tiempo tras crearse la lista durante el que los elementos nuevos todavía se animan.
  final Duration window;

  @override
  State<StaggerIn> createState() => _StaggerInState();
}

class _StaggerInState extends State<StaggerIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Motion.medium2);
  Timer? _t;
  bool _animate = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_t != null || _c.value > 0) return;
    final created = StaggerScope.createdOf(context);
    final fresh = created == null || DateTime.now().difference(created) < widget.window;
    _animate = fresh && !Motion.reduced(context);
    if (!_animate) {
      _c.value = 1;
      return;
    }
    final wait = widget.delay + Motion.stagger * widget.index.clamp(0, Motion.staggerSteps);
    if (wait == Duration.zero) {
      _c.forward();
    } else {
      _t = Timer(wait, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_c.value == 1 && !_c.isAnimating) return widget.child;
    final a = CurvedAnimation(parent: _c, curve: Motion.emphasizedDecelerate);
    return FadeTransition(
      opacity: a,
      child: SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero).animate(a), child: widget.child),
    );
  }
}
