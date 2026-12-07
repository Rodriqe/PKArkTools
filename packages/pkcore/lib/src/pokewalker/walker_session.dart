import 'dart:convert';
import 'dart:typed_data';

import '../pkm/pk_format.dart';
import '../pkm/pkm.dart';
import 'walker_capture.dart';
import 'walker_data.dart';
import 'walker_rules.dart';

/// Origen de los pasos de un paseo.
enum WalkStepSource {
  /// iOS: HealthKit (lectura de `stepCount`).
  healthKit,

  /// Android: contador de pasos del teléfono (`TYPE_STEP_COUNTER`, permiso ACTIVITY_RECOGNITION).
  sensor,

  /// Sin podómetro (escritorio, o sin permiso): los pasos no suben, se puede ver y volver.
  none,
}

/// Un Pokémon capturado durante el paseo (aún sin entregar al save).
class WalkCapture {
  WalkCapture(this.pk, this.at, this.slot);

  /// PK4 completo (descifrado, tamaño de equipo).
  final Pkm pk;
  final DateTime at;

  /// Índice 0–5 de la ranura de la ruta.
  final int slot;

  Map<String, Object?> toJson() => {'pk4': base64Encode(pk.toFile()), 'at': at.toUtc().toIso8601String(), 'slot': slot};

  factory WalkCapture.fromJson(Map<String, Object?> j) => WalkCapture(
        Pkm.fromDecrypted(PkFormat.pk4, base64Decode(j['pk4'] as String)),
        DateTime.parse(j['at'] as String),
        j['slot'] as int,
      );
}

enum WalkStatus { walking, returned }

/// Un paseo del Pokéwalker. Se guarda como JSON en `Pokewalker/` del Arca.
///
/// Contiene el Pokémon que sale a pasear (los 236 bytes de su PK4), la ruta, los pasos, los vatios gastados,
/// lo capturado y los objetos encontrados. La partida original y sus copias no se modifican nunca: al volver
/// se escribe una copia nueva con [WalkReturn].
class WalkSession {
  WalkSession({
    required this.id,
    required this.trainer,
    required this.snapshotSha256,
    required this.saveKey,
    required this.walker,
    required this.originBox,
    required this.originSlot,
    required this.courseId,
    required this.picks,
    required this.startedAt,
    required this.savedWatts,
    this.source = WalkStepSource.none,
  }) : updatedAt = startedAt;

  static const schema = 'pkarktools-pokewalker';
  static const schemaVersion = 1;

  final String id;
  final WalkerTrainer trainer;

  /// SHA-256 de la copia del Arca de la que salió el Pokémon.
  final String snapshotSha256;

  /// Clave de «la misma partida» del Arca (`SaveFile.identityKey`).
  final String saveKey;

  /// El Pokémon que pasea, tal como estaba en la copia.
  final Pkm walker;

  /// Hueco de origen: -1 = equipo, o índice de caja.
  final int originBox;
  final int originSlot;

  final int courseId;

  /// Un Pokémon de cada grupo (0 o 1), sorteado al empezar.
  final List<int> picks;
  final DateTime startedAt;

  /// Vatios del save al empezar (para las rutas disponibles).
  final int savedWatts;

  WalkStepSource source;
  DateTime updatedAt;
  WalkStatus status = WalkStatus.walking;

  /// Pasos contados desde que empezó el paseo.
  int steps = 0;

  /// Última lectura bruta del contador (Android), para sumar solo el aumento.
  int? lastRaw;

  /// Vatios gastados en el Pokéradar y en el radar de objetos.
  int radarUses = 0;
  int dowsingUses = 0;
  final List<WalkCapture> captures = [];

  /// Ids de objeto encontrados (Gen 4).
  final List<int> items = [];

  /// SHA-256 de la copia nueva que se guardó al volver.
  String? returnedSha256;
  DateTime? returnedAt;

  WalkerCourse get course => WalkerCourses.byId(courseId);

  int get wattsEarned => WalkerRules.wattsForSteps(steps);
  int get wattsSpent => radarUses * WalkerRules.radarCost + dowsingUses * WalkerRules.dowsingCost;

  /// Vatios que quedan para gastar en el Pokéwalker.
  int get wattsLeft => (wattsEarned - wattsSpent).clamp(0, WalkerRules.maxWatts);

  /// Pasos que faltan para el siguiente vatio.
  int get stepsToNextWatt => WalkerRules.stepsPerWatt - steps % WalkerRules.stepsPerWatt;

  bool get canCapture => captures.length < WalkerRules.maxCaptures;
  bool get canFindItem => items.length < WalkerRules.maxItems;

  /// Suma de un contador monotónico (Android). El primer valor solo fija la referencia; si baja (reinicio del
  /// teléfono) se cuenta desde cero. Devuelve los pasos añadidos.
  int applyCounter(int raw, DateTime now) {
    final last = lastRaw;
    var add = 0;
    if (last != null) add = raw >= last ? raw - last : raw;
    lastRaw = raw;
    steps += add;
    if (add > 0) updatedAt = now;
    return add;
  }

  /// Pasos totales desde el inicio (iOS: HealthKit los da ya sumados). Nunca bajan.
  void applyTotal(int total, DateTime now) {
    if (total > steps) {
      steps = total;
      updatedAt = now;
    }
  }

  Map<String, Object?> toJson() => {
        'schema': schema,
        'schemaVersion': schemaVersion,
        'id': id,
        'status': status.name,
        'save': {'key': saveKey, 'snapshotSha256': snapshotSha256, 'trainer': trainer.toJson(), 'watts': savedWatts},
        'walker': {'pk4': base64Encode(walker.toFile()), 'box': originBox, 'slot': originSlot},
        'course': courseId,
        'picks': picks,
        'startedAt': startedAt.toUtc().toIso8601String(),
        'updatedAt': updatedAt.toUtc().toIso8601String(),
        'steps': {'counted': steps, 'lastRaw': lastRaw, 'source': source.name},
        'watts': {'radar': radarUses, 'dowsing': dowsingUses},
        'captures': [for (final c in captures) c.toJson()],
        'items': items,
        if (returnedSha256 != null) 'returned': {'snapshotSha256': returnedSha256, 'at': returnedAt?.toUtc().toIso8601String()},
      };

  String encode() => const JsonEncoder.withIndent('  ').convert(toJson());

  static WalkSession decode(String text) {
    final j = jsonDecode(text);
    if (j is! Map<String, Object?> || j['schema'] != schema) throw const FormatException('No es un paseo de PKArkTools');
    final v = j['schemaVersion'];
    if (v is! int || v > schemaVersion) throw FormatException('Versión de paseo no admitida: $v');
    final save = j['save'] as Map<String, Object?>;
    final w = j['walker'] as Map<String, Object?>;
    final steps = j['steps'] as Map<String, Object?>;
    final watts = j['watts'] as Map<String, Object?>;
    final s = WalkSession(
      id: j['id'] as String,
      trainer: WalkerTrainer.fromJson(save['trainer'] as Map<String, Object?>),
      snapshotSha256: save['snapshotSha256'] as String,
      saveKey: save['key'] as String,
      walker: Pkm.fromDecrypted(PkFormat.pk4, base64Decode(w['pk4'] as String)),
      originBox: w['box'] as int,
      originSlot: w['slot'] as int,
      courseId: j['course'] as int,
      picks: [for (final p in j['picks'] as List) p as int],
      startedAt: DateTime.parse(j['startedAt'] as String),
      savedWatts: save['watts'] as int,
      source: WalkStepSource.values.firstWhere((e) => e.name == steps['source'], orElse: () => WalkStepSource.none),
    );
    s.updatedAt = DateTime.parse(j['updatedAt'] as String);
    s.status = WalkStatus.values.firstWhere((e) => e.name == j['status'], orElse: () => WalkStatus.walking);
    s.steps = steps['counted'] as int;
    s.lastRaw = steps['lastRaw'] as int?;
    s.radarUses = watts['radar'] as int;
    s.dowsingUses = watts['dowsing'] as int;
    s.captures.addAll([for (final c in j['captures'] as List) WalkCapture.fromJson(c as Map<String, Object?>)]);
    s.items.addAll([for (final i in j['items'] as List) i as int]);
    final r = j['returned'];
    if (r is Map<String, Object?>) {
      s.returnedSha256 = r['snapshotSha256'] as String?;
      s.returnedAt = r['at'] == null ? null : DateTime.parse(r['at'] as String);
    }
    return s;
  }

  /// Copia sin referencias compartidas (para tests).
  WalkSession copy() => decode(encode());

  Uint8List get walkerBytes => walker.toFile();
}
