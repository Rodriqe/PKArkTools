import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../folder/arca_folder.dart';
import '../folder/arca_layout.dart';

/// La caja de «caídos» del reto Nuzlocke de cada partida (2.8), en `Nuzlocke/<hash>.json` del Arca.
///
/// El nombre del archivo es un hash de la identidad de la partida (nada personal en el nombre) y el archivo guarda solo los
/// números de caja. En una carpeta de red no se escribe (solo se lee).
class NuzlockeStore {
  NuzlockeStore(this.folder);
  final ArcaFolder folder;

  static const schema = 'pkarktools-nuzlocke';
  static const version = 1;

  static String pathFor(String identityKey) =>
      '${ArcaLayout.nuzlockeDir}/${sha256.convert(utf8.encode(identityKey)).toString().substring(0, 16)}.json';

  /// Cajas marcadas como caídas (vacío si no hay archivo o no se entiende).
  Future<Set<int>> load(String identityKey) async {
    final rel = pathFor(identityKey);
    try {
      if (!await folder.exists(rel)) return {};
      final j = jsonDecode(utf8.decode(await folder.read(rel)));
      if (j is! Map || j['schema'] != schema || (j['version'] as int? ?? 1) > version) return {};
      return {for (final b in (j['faintedBoxes'] as List? ?? const [])) b as int};
    } catch (_) {
      return {};
    }
  }

  Future<void> save(String identityKey, Set<int> boxes) async {
    if (folder.networkReadOnly) return;
    final text = const JsonEncoder.withIndent('  ').convert({'schema': schema, 'version': version, 'faintedBoxes': (boxes.toList()..sort())});
    await folder.writeReplace(pathFor(identityKey), Uint8List.fromList(utf8.encode(text)));
  }
}
