import 'dart:convert';
import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';

import 'folder/arca_folder.dart';
import 'folder/arca_layout.dart';

/// Seguimiento de cintas en `RibbonHunter/Tracking/tracking.json` del Arca: un
/// único JSON legible con `schemaVersion`. Escritura atómica (`writeReplace`)
/// comprobada releyendo; nunca se manda a ningún sitio.
class TrackingStore {
  TrackingStore(this.folder);
  final ArcaFolder folder;

  static const dir = ArcaLayout.trackingDir;
  static const path = '$dir/tracking.json';

  /// Lee el archivo. Si no existe, vacío; si no se puede leer, lanza (y no se pisa).
  Future<TrackingFile> load() async {
    if (!await folder.exists(path)) return TrackingFile();
    return TrackingFile.decode(utf8.decode(await folder.read(path)));
  }

  Future<void> save(TrackingFile file) async {
    final bytes = Uint8List.fromList(utf8.encode(file.encode()));
    await folder.writeReplace(path, bytes);
    final back = await folder.read(path);
    if (back.length != bytes.length || !_same(back, bytes)) throw StateError('El seguimiento no se guardó bien ($path)');
  }

  static bool _same(Uint8List a, Uint8List b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
