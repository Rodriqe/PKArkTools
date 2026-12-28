import 'dart:async';

import 'package:pkarktools/data/sprites/sprite_cache.dart';
import 'package:pkarktools/data/tcg/tcg_image_cache.dart';
import 'package:pkarktools/ui/common/launch_animation.dart';

/// Configuración global de los tests: sin red ni disco para los iconos
/// (los avatares quedan en su tesela de color, sin icono ni letras). Los tests de iconos instalan
/// su propia caché falsa.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  SpriteCache.instance = SpriteCache.disabled();
  TcgImageCache.instance = TcgImageCache.disabled();
  // La animación de inicio cubre la pantalla 1,2 s: solo la prueban sus propios tests.
  LaunchAnimation.enabled = false;
  await testMain();
}
