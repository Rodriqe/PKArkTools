import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pkcore/pkcore.dart';

/// Estado del permiso para leer pasos.
enum StepAccess {
  /// Esta plataforma no cuenta pasos (escritorio) o el dispositivo no tiene podómetro / Salud.
  unsupported,

  /// Aún no se ha pedido: se pide al empezar el primer paseo, nunca antes.
  notAsked,

  /// Concedido (en iOS, «se pidió»: HealthKit no revela si el permiso de lectura se negó, solo devuelve 0).
  granted,

  /// Denegado: el resto de la app sigue igual y los pasos no suben.
  denied,
}

/// Una lectura de pasos.
///
/// iOS (HealthKit) da el [total] de pasos desde el inicio del paseo; Android (contador del teléfono) da el valor
/// bruto [raw] del contador, que cuenta desde el último reinicio (solo importa su aumento).
class StepReading {
  const StepReading({this.total, this.raw});
  final int? total;
  final int? raw;
}

/// De dónde salen los pasos del Paseo. Solo se LEEN pasos: nunca se escribe en Salud ni se envía nada a ningún
/// sitio.
///
///  * iOS: HealthKit, lectura de `stepCount` (permiso «Salud»).
///  * Android: contador de pasos del teléfono (`TYPE_STEP_COUNTER`) con el permiso `ACTIVITY_RECOGNITION`;
///    no necesita otra app (Health Connect) ni cuenta, y cuenta aunque PKArkTools esté cerrado.
///  * Escritorio: no cuenta pasos (se puede ver, seguir y entregar un paseo hecho en otro dispositivo).
abstract class StepSource {
  const StepSource();

  WalkStepSource get kind;

  bool get canCount => kind != WalkStepSource.none;

  /// Estado actual del permiso, sin preguntar.
  Future<StepAccess> access();

  /// Pide el permiso al sistema (solo al empezar el primer paseo).
  Future<StepAccess> request();

  /// Lee los pasos. [since] es el inicio del paseo. null si no se puede leer.
  Future<StepReading?> read(DateTime since);

  /// La fuente de esta plataforma.
  static StepSource forPlatform() {
    if (kIsWeb) return const NoStepSource();
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => const ChannelStepSource(WalkStepSource.healthKit),
      TargetPlatform.android => const ChannelStepSource(WalkStepSource.sensor),
      _ => const NoStepSource(),
    };
  }
}

/// Sin podómetro (escritorio).
class NoStepSource extends StepSource {
  const NoStepSource();

  @override
  WalkStepSource get kind => WalkStepSource.none;

  @override
  Future<StepAccess> access() async => StepAccess.unsupported;

  @override
  Future<StepAccess> request() async => StepAccess.unsupported;

  @override
  Future<StepReading?> read(DateTime since) async => null;
}

/// Pasos por el canal nativo `dev.pkarktools/steps` (`StepsPlugin` en iOS, `MainActivity` en Android).
class ChannelStepSource extends StepSource {
  const ChannelStepSource(this.kind);

  static const _channel = MethodChannel('dev.pkarktools/steps');

  @override
  final WalkStepSource kind;

  StepAccess _parse(Object? v) => switch (v) {
        'granted' => StepAccess.granted,
        'denied' => StepAccess.denied,
        'notAsked' => StepAccess.notAsked,
        _ => StepAccess.unsupported,
      };

  @override
  Future<StepAccess> access() async {
    try {
      return _parse(await _channel.invokeMethod<String>('access'));
    } on PlatformException {
      return StepAccess.unsupported;
    } on MissingPluginException {
      return StepAccess.unsupported;
    }
  }

  @override
  Future<StepAccess> request() async {
    try {
      return _parse(await _channel.invokeMethod<String>('request'));
    } on PlatformException {
      return StepAccess.denied;
    } on MissingPluginException {
      return StepAccess.unsupported;
    }
  }

  @override
  Future<StepReading?> read(DateTime since) async {
    try {
      final v = await _channel.invokeMethod<int>('read', {'since': since.toUtc().millisecondsSinceEpoch});
      if (v == null) return null;
      return kind == WalkStepSource.healthKit ? StepReading(total: v) : StepReading(raw: v);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
