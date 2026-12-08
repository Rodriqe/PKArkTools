import 'dart:convert';
import 'dart:typed_data';

import '../model/game.dart';
import '../pkm/pk_format.dart';
import '../pkm/pkm.dart';

/// El archivo de una caja del Banco no se puede leer (o es de una versión más nueva de la app).
class BankFormatException implements Exception {
  const BankFormatException(this.message, {this.newer = false});
  final String message;

  /// El archivo lo escribió una versión más nueva: se muestra pero nunca se sobrescribe.
  final bool newer;
  @override
  String toString() => message;
}

/// Un Pokémon guardado en una caja del Banco: sus bytes tal como estaban en su formato (`.pk4`, `.pk7`, `.pk9`…).
///
/// El Banco no convierte nada al entrar: la conversión (y el validador de legalidad) se aplica al sacarlo a
/// una partida, con las mismas reglas que la transferencia en lote de la 2.5.
class BankSlot {
  BankSlot({required this.format, required this.game, required this.bytes, DateTime? addedAt, this.source = ''})
      : addedAt = addedAt ?? DateTime.now().toUtc();

  /// Guarda [pk] (de una partida de [game]) como una ranura del Banco.
  factory BankSlot.of(Pkm pk, GameVersion game, {String source = '', DateTime? addedAt}) =>
      BankSlot(format: pk.format, game: game, bytes: pk.toFile(), addedAt: addedAt, source: source);

  final PkFormat format;

  /// Juego del que viene (el último en el que estuvo).
  final GameVersion game;
  final Uint8List bytes;
  final DateTime addedAt;

  /// Texto libre («HeartGold · ETHAN») para mostrar de dónde llegó.
  final String source;

  /// El Pokémon (una copia nueva cada vez), con su juego de origen anotado.
  Pkm toPkm() {
    final pk = Pkm.fromFile(format, Uint8List.fromList(bytes));
    if (pk == null) throw BankFormatException('No se puede leer un Pokémon del Banco (${format.extension}).');
    pk.dataGame = game;
    return pk;
  }

  /// Los formatos que el Banco admite (no los de los juegos de almacenamiento ni los oscuros de GameCube).
  static bool accepts(Pkm pk) => pk.gc == null && pk.nativeRaw == null;
}

/// Una caja del Banco (un archivo `Bank/<id>.json` en el Arca).
class BankBox {
  BankBox({required this.id, required this.name, this.position = 0, List<BankSlot?>? slots, DateTime? createdAt, DateTime? updatedAt})
      : slots = slots ?? List<BankSlot?>.filled(slotCount, null),
        createdAt = createdAt ?? DateTime.now().toUtc(),
        updatedAt = updatedAt ?? DateTime.now().toUtc();

  /// Huecos de cada caja (las cajas son ilimitadas; cada una guarda 30 Pokémon como en los juegos).
  static const slotCount = 30;

  /// Identificador estable (el nombre del archivo no cambia al renombrar la caja).
  final String id;
  String name;

  /// Orden de la caja en la lista.
  int position;
  final DateTime createdAt;
  DateTime updatedAt;
  final List<BankSlot?> slots;

  int get count => slots.where((s) => s != null).length;
  int? get firstFree {
    final i = slots.indexWhere((s) => s == null);
    return i < 0 ? null : i;
  }
}

/// Dónde está un Pokémon del Banco.
class BankRef {
  const BankRef(this.boxId, this.slot);
  final String boxId;
  final int slot;

  @override
  bool operator ==(Object other) => other is BankRef && other.boxId == boxId && other.slot == slot;
  @override
  int get hashCode => Object.hash(boxId, slot);
  @override
  String toString() => 'BankRef($boxId, $slot)';
}

/// Formato del archivo de una caja del Banco: JSON legible y versionado.
///
/// ```json
/// {
///   "schema": "pkarktools-bank-box", "version": 1,
///   "id": "3fa91c02", "name": "Favoritos", "position": 0,
///   "createdAt": "2026-12-07T10:00:00Z", "updatedAt": "2026-12-07T10:05:00Z",
///   "slots": [ { "slot": 0, "format": "pk4", "game": "hgss", "data": "<base64>",
///               "addedAt": "2026-12-07T10:05:00Z", "source": "HeartGold · ETHAN" } ]
/// }
/// ```
/// Solo se listan las ranuras ocupadas. Una caja por archivo (≈10 KB): al sincronizar con la nube, dos
/// dispositivos que tocan cajas distintas no chocan, y las copias de conflicto de una caja se pueden fusionar.
abstract final class BankCodec {
  static const schema = 'pkarktools-bank-box';
  static const version = 1;

  static String encode(BankBox box) {
    final slots = <Map<String, Object?>>[];
    for (var i = 0; i < box.slots.length; i++) {
      final s = box.slots[i];
      if (s == null) continue;
      slots.add({
        'slot': i,
        'format': s.format.extension,
        'game': s.game.code,
        'data': base64.encode(s.bytes),
        'addedAt': s.addedAt.toUtc().toIso8601String(),
        if (s.source.isNotEmpty) 'source': s.source,
      });
    }
    return const JsonEncoder.withIndent('  ').convert({
      'schema': schema,
      'version': version,
      'id': box.id,
      'name': box.name,
      'position': box.position,
      'createdAt': box.createdAt.toUtc().toIso8601String(),
      'updatedAt': box.updatedAt.toUtc().toIso8601String(),
      'slots': slots,
    });
  }

  static BankBox decode(String text) {
    final Object? j;
    try {
      j = jsonDecode(text);
    } on FormatException {
      throw const BankFormatException('La caja del Banco no es un JSON válido.');
    }
    if (j is! Map || j['schema'] != schema) throw const BankFormatException('No es una caja del Banco de PKArkTools.');
    final v = j['version'];
    if (v is! int) throw const BankFormatException('La caja del Banco no indica su versión.');
    if (v > version) throw BankFormatException('La caja del Banco es de una versión más nueva ($v).', newer: true);
    final id = j['id'], name = j['name'];
    if (id is! String || id.isEmpty || name is! String) throw const BankFormatException('Faltan datos de la caja del Banco.');
    final box = BankBox(
      id: id,
      name: name,
      position: (j['position'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse('${j['createdAt']}')?.toUtc(),
      updatedAt: DateTime.tryParse('${j['updatedAt']}')?.toUtc(),
    );
    final slots = j['slots'];
    if (slots is! List) throw const BankFormatException('Faltan las ranuras de la caja del Banco.');
    for (final s in slots) {
      if (s is! Map) continue;
      final i = (s['slot'] as num?)?.toInt();
      final format = PkFormat.values.where((f) => f.extension == s['format']).firstOrNull;
      final game = GameVersion.values.where((g) => g.code == s['game']).firstOrNull;
      final data = s['data'];
      if (i == null || i < 0 || i >= BankBox.slotCount || format == null || game == null || data is! String) {
        throw const BankFormatException('Una ranura de la caja del Banco no es válida.');
      }
      final Uint8List bytes;
      try {
        bytes = base64.decode(data);
      } on FormatException {
        throw const BankFormatException('Los datos de una ranura del Banco no son válidos.');
      }
      box.slots[i] = BankSlot(
        format: format,
        game: game,
        bytes: bytes,
        addedAt: DateTime.tryParse('${s['addedAt']}')?.toUtc(),
        source: '${s['source'] ?? ''}',
      );
    }
    return box;
  }
}

/// El Banco entero en memoria (todas las cajas leídas de `Bank/`).
class Bank {
  Bank([List<BankBox>? boxes]) : boxes = boxes ?? [];
  final List<BankBox> boxes;

  void sort() => boxes.sort((a, b) {
        final d = a.position.compareTo(b.position);
        return d != 0 ? d : a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

  BankBox? box(String id) => boxes.where((b) => b.id == id).firstOrNull;
  BankSlot? at(BankRef r) => box(r.boxId)?.slots[r.slot];
  int get total => boxes.fold(0, (n, b) => n + b.count);

  /// Todos los Pokémon con su lugar.
  Iterable<(BankRef, BankSlot)> get all sync* {
    for (final b in boxes) {
      for (var i = 0; i < b.slots.length; i++) {
        final s = b.slots[i];
        if (s != null) yield (BankRef(b.id, i), s);
      }
    }
  }

  /// Hueco libre (primero en la caja [preferred] y luego en las demás); null si todas están llenas.
  BankRef? firstFree({String? preferred, Set<BankRef> taken = const {}}) {
    final order = [if (preferred != null) ?box(preferred), ...boxes.where((b) => b.id != preferred)];
    for (final b in order) {
      for (var i = 0; i < b.slots.length; i++) {
        final r = BankRef(b.id, i);
        if (b.slots[i] == null && !taken.contains(r)) return r;
      }
    }
    return null;
  }
}
