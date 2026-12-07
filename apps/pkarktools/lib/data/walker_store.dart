import 'dart:convert';
import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';

import 'folder/arca_folder.dart';
import 'folder/arca_layout.dart';

/// Un paseo leído del Arca con el archivo en el que está.
class StoredWalk {
  StoredWalk(this.session, this.path);
  final WalkSession session;

  /// Ruta relativa a la raíz del Arca (`Pokewalker/2026-12-01_100000_Rigo_ab12.json`).
  final String path;
}

/// Paseos del Pokéwalker guardados en `Pokewalker/` de la carpeta del Arca (se copian con todo lo demás,
/// así un paseo se puede seguir desde otro dispositivo). Un JSON legible por paseo.
///
/// Las escrituras son atómicas (`writeReplace`: temporal + renombrar) y se comprueban releyendo. Nunca se
/// borra nada: un paseo entregado se queda como historial. Un Arca de red es de solo lectura
/// ([ArcaReadOnlyException]).
class WalkerStore {
  WalkerStore(this.folder);
  final ArcaFolder folder;

  static const dir = ArcaLayout.pokewalkerDir;

  bool get readOnly => folder.networkReadOnly;

  /// Los paseos de la carpeta (en curso primero, el más reciente antes). Los archivos que no se pueden leer se
  /// devuelven aparte y no se tocan.
  Future<({List<StoredWalk> walks, List<String> unreadable})> list() async {
    final walks = <StoredWalk>[];
    final bad = <String>[];
    for (final rel in await folder.listFiles(dir)) {
      final name = rel.split('/').last;
      final reason = ArcaLayout.ignoreReason('x/$name');
      if (!name.toLowerCase().endsWith('.json') || (reason != null && reason != IgnoreReason.conflictCopy)) continue;
      try {
        walks.add(StoredWalk(WalkSession.decode(utf8.decode(await folder.read(rel))), rel));
      } catch (_) {
        bad.add(rel);
      }
    }
    walks.sort((a, b) {
      final ra = a.session.status == WalkStatus.walking ? 0 : 1, rb = b.session.status == WalkStatus.walking ? 0 : 1;
      if (ra != rb) return ra.compareTo(rb);
      return b.session.updatedAt.compareTo(a.session.updatedAt);
    });
    return (walks: walks, unreadable: bad);
  }

  /// Nombre de archivo de un paseo: fecha de inicio, entrenador y su id (no cambia durante el paseo).
  static String pathFor(WalkSession s) {
    final t = s.startedAt.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    final stamp = '${t.year}-${two(t.month)}-${two(t.day)}_${two(t.hour)}${two(t.minute)}${two(t.second)}';
    final name = ArcaLayout.safeSegment(s.trainer.name.trim().isEmpty ? 'Trainer' : s.trainer.name.trim());
    final id = ArcaLayout.safeSegment(s.id);
    return '$dir/${stamp}_${name}_$id.json';
  }

  /// Guarda (crea o reemplaza) el paseo y comprueba el resultado releyéndolo.
  Future<StoredWalk> save(WalkSession s, {String? path}) async {
    if (folder.networkReadOnly) throw ArcaReadOnlyException(folder.label);
    final rel = path ?? pathFor(s);
    final bytes = Uint8List.fromList(utf8.encode(s.encode()));
    await folder.writeReplace(rel, bytes);
    final back = await folder.read(rel);
    if (!_same(back, bytes)) throw StateError('El paseo no se guardó bien ($rel)');
    return StoredWalk(s, rel);
  }

  static bool _same(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
