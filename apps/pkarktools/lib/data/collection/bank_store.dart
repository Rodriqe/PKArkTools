import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';

import '../folder/arca_folder.dart';
import '../folder/arca_layout.dart';

/// El Banco leído de la carpeta del Arca: las cajas y los archivos que no se pudieron leer.
class BankState {
  BankState(this.bank, this.paths, this.unreadable, this.newer);
  final Bank bank;

  /// Archivo de cada caja (id → ruta relativa).
  final Map<String, String> paths;

  /// Archivos que no se pudieron leer (no se tocan).
  final List<String> unreadable;

  /// Archivos de una versión más nueva de la app (se muestran como no disponibles y nunca se sobrescriben).
  final List<String> newer;
}

/// Banco de Pokémon (2.7) en `Bank/` de la carpeta del Arca: una caja por archivo JSON legible (ver [BankCodec]).
///
/// Las escrituras son atómicas (`writeReplace`: temporal + renombrar) y se comprueban releyendo. Nunca se borra nada: una
/// caja eliminada se aparta a `_cuarentena/eliminados/`. Un Arca de red es de solo lectura ([ArcaReadOnlyException]).
/// Nada se escribe fuera de la carpeta del Arca.
class BankStore {
  BankStore(this.folder, {Random? random}) : _rnd = random ?? Random.secure();
  final ArcaFolder folder;
  final Random _rnd;

  static const dir = ArcaLayout.bankDir;

  bool get readOnly => folder.networkReadOnly;

  /// Lee todas las cajas.
  Future<BankState> load() async {
    final boxes = <BankBox>[];
    final paths = <String, String>{};
    final bad = <String>[], newer = <String>[];
    for (final rel in await folder.listFiles(dir)) {
      final name = rel.split('/').last;
      final reason = ArcaLayout.ignoreReason('x/$name');
      if (!name.toLowerCase().endsWith('.json') || (reason != null && reason != IgnoreReason.conflictCopy)) continue;
      try {
        final box = BankCodec.decode(utf8.decode(await folder.read(rel)));
        // Una copia de conflicto de la nube con el mismo id: se queda la más nueva y la otra se avisa.
        final other = boxes.where((b) => b.id == box.id).firstOrNull;
        if (other != null) {
          bad.add(rel);
          continue;
        }
        boxes.add(box);
        paths[box.id] = rel;
      } on BankFormatException catch (e) {
        (e.newer ? newer : bad).add(rel);
      } catch (_) {
        bad.add(rel);
      }
    }
    final bank = Bank(boxes)..sort();
    return BankState(bank, paths, bad, newer);
  }

  /// Identificador de caja nuevo (8 hex).
  String newId() => List.generate(8, (_) => _rnd.nextInt(16).toRadixString(16)).join();

  static String pathFor(String id) => '$dir/$id.json';

  /// Guarda (crea o reemplaza) una caja y comprueba el resultado releyéndola.
  Future<void> save(BankBox box, {DateTime? now}) async {
    if (folder.networkReadOnly) throw ArcaReadOnlyException(folder.label);
    box.updatedAt = (now ?? DateTime.now()).toUtc();
    final rel = pathFor(box.id);
    final bytes = Uint8List.fromList(utf8.encode(BankCodec.encode(box)));
    await folder.writeReplace(rel, bytes);
    final back = await folder.read(rel);
    if (!_same(back, bytes)) throw StateError('La caja del Banco no se guardó bien ($rel)');
  }

  /// Caja nueva con [name] al final de la lista.
  Future<BankBox> create(String name, {int position = 0}) async {
    final box = BankBox(id: newId(), name: name.trim().isEmpty ? 'Box' : name.trim(), position: position);
    await save(box);
    return box;
  }

  /// Aparta una caja vacía a `_cuarentena/eliminados/` (nunca se borra).
  Future<void> retire(BankBox box) async {
    if (box.count > 0) throw StateError('La caja no está vacía');
    await folder.retire(pathFor(box.id), 'Caja del Banco eliminada por el usuario / Bank box deleted by the user', subdir: ArcaLayout.deletedDir);
  }

  static bool _same(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
