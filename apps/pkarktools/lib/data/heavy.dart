import 'dart:isolate';

import 'package:flutter/foundation.dart' show kIsWeb;

/// Los tests ponen esto a `false` para ejecutar el trabajo pesado en el mismo hilo (flutter test no sale bien con isolates).
bool heavyInIsolate = true;

/// Ejecuta [work] fuera del hilo de la interfaz (en un isolate) cuando se puede.
///
/// [work] no debe capturar objetos que no se puedan enviar a otro isolate (nada de widgets ni de `ref`).
Future<T> heavy<T>(T Function() work) async {
  if (!heavyInIsolate || kIsWeb) return work();
  return Isolate.run(work);
}
