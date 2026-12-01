import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

/// Una entrada del árbol (ruta relativa a la raíz, siempre con `/`).
class TreeEntry {
  const TreeEntry(this.path, {required this.isDir, required this.size, this.modified});
  final String path;
  final bool isDir;
  final int size;
  final DateTime? modified;
}

/// Resultado de listar un árbol: entradas, líneas de diagnóstico y número de
/// carpetas que no se pudieron leer (el recorrido sigue con el resto).
class TreeListing {
  TreeListing({List<TreeEntry>? entries, List<String>? log, this.unreadable = 0})
      : entries = entries ?? [],
        log = log ?? [];
  final List<TreeEntry> entries;
  final List<String> log;
  int unreadable;
}

/// Recorre y lee carpetas con las API del sistema. En iOS el listado y la
/// lectura son nativos y coordinados (`NSFileCoordinator`): un File Provider
/// (iCloud Drive, Dropbox, Drive, carpetas de otras apps) no muestra bien sus
/// hijos a un `Directory.list` normal en un dispositivo real.
abstract class TreeReader {
  const TreeReader();

  /// Lector de la plataforma: nativo en iOS, `dart:io` en el resto.
  static TreeReader get platform => !kIsWeb && Platform.isIOS ? const NativeTreeReader() : const DartTreeReader();

  Future<TreeListing> list(String root, {int maxDepth = 14});
  Future<Uint8List> read(String path);
}

/// Carpeta de un servidor de red (SMB) montado por la app Archivos de iOS:
/// iOS no deja a las apps leer su contenido (FB8902970).
bool isIosNetworkShare(String path) {
  final l = path.toLowerCase();
  return l.contains('/livefiles/com.apple.filesystems.smbclientd/') || l.contains('com.apple.filesystems.smbclientd');
}

/// `PKARK-SCAN` en la consola del dispositivo (Xcode / Consola.app).
void scanLog(String line) => debugPrint('PKARK-SCAN $line');

class DartTreeReader extends TreeReader {
  const DartTreeReader();

  @override
  Future<TreeListing> list(String root, {int maxDepth = 14}) async {
    final out = TreeListing();
    final pending = <(Directory, String, int)>[(Directory(root), '', 0)];
    while (pending.isNotEmpty) {
      final (dir, rel, depth) = pending.removeLast();
      final List<FileSystemEntity> children;
      try {
        children = await dir.list(followLinks: false).toList();
      } on FileSystemException catch (e) {
        out.unreadable++;
        out.log.add('ERROR dir=${rel.isEmpty ? '.' : rel} ${e.osError?.message ?? e.message}');
        continue;
      }
      out.log.add('dir=${rel.isEmpty ? '.' : rel} entries=${children.length}');
      for (final c in children) {
        final name = p.basename(c.path);
        final childRel = rel.isEmpty ? name : '$rel/$name';
        try {
          if (c is Directory) {
            if (depth < maxDepth) pending.add((c, childRel, depth + 1));
            out.entries.add(TreeEntry(childRel, isDir: true, size: 0));
          } else if (c is File) {
            final st = await c.stat();
            out.entries.add(TreeEntry(childRel, isDir: false, size: st.size, modified: st.modified));
          }
        } on FileSystemException catch (e) {
          out.log.add('ERROR file=$childRel ${e.osError?.message ?? e.message}');
        }
      }
    }
    return out;
  }

  @override
  Future<Uint8List> read(String path) => File(path).readAsBytes();
}

class NativeTreeReader extends TreeReader {
  const NativeTreeReader();

  static const _ch = MethodChannel('dev.pkarktools/folder');

  @override
  Future<TreeListing> list(String root, {int maxDepth = 14}) async {
    final r = await _ch.invokeMapMethod<String, Object?>('list', {'root': root, 'maxDepth': maxDepth});
    final out = TreeListing(unreadable: (r?['unreadable'] as num?)?.toInt() ?? 0);
    out.log.addAll([for (final l in (r?['log'] as List?) ?? const []) '$l']);
    for (final e in (r?['entries'] as List?) ?? const []) {
      final m = (e as Map).cast<String, Object?>();
      final ms = (m['modified'] as num?)?.toInt() ?? 0;
      out.entries.add(TreeEntry(m['path']! as String,
          isDir: m['dir'] == true,
          size: (m['size'] as num?)?.toInt() ?? 0,
          modified: ms > 0 ? DateTime.fromMillisecondsSinceEpoch(ms) : null));
    }
    return out;
  }

  @override
  Future<Uint8List> read(String path) async {
    try {
      final b = await _ch.invokeMethod<Uint8List>('read', {'path': path});
      if (b != null) return b;
    } on PlatformException catch (e) {
      scanLog('native read failed, falling back to dart:io: $path ${e.message}');
    }
    return File(path).readAsBytes();
  }
}
