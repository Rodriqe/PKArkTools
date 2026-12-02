import 'dart:typed_data';

import 'folder_fs.dart';
import 'volume_info.dart';

/// [FolderFs] en memoria: para capturas y pruebas sin tocar el disco.
class MemoryFolderFs implements FolderFs {
  MemoryFolderFs({this.label = 'memoria'});

  @override
  final String label;

  @override
  String? get nativePath => null;

  /// Volumen simulado (p. ej. un NAS en pruebas y capturas).
  @override
  VolumeInfo? volume;

  final Map<String, (Uint8List, DateTime)> files = {};
  bool accessible = true;

  static String _norm(String p) => p.split('/').where((s) => s.isNotEmpty).join('/');

  void _check() {
    if (!accessible) throw const FolderAccessLostException('Carpeta no disponible');
  }

  /// Subcarpetas «ilegibles» que declara cada listado (pruebas de listados
  /// incompletos).
  int unreadable = 0;

  /// Filtro del listado (pruebas: un proveedor que devuelve 0 entradas o un
  /// listado parcial sin error, como SMB en iOS).
  List<FsEntry> Function(List<FsEntry> all)? listView;

  /// Listados hechos (para pruebas).
  int listCount = 0;

  @override
  int get lastListUnreadable => unreadable;

  @override
  Future<List<FsEntry>> list(String dir) async {
    _check();
    listCount++;
    final prefix = _norm(dir);
    final all = [
      for (final MapEntry(key: path, value: (bytes, at)) in files.entries)
        if (prefix.isEmpty || path.startsWith('$prefix/')) FsEntry(path, bytes.length, at),
    ];
    return listView?.call(all) ?? all;
  }

  @override
  Future<Uint8List> read(String path) async {
    _check();
    final f = files[_norm(path)];
    if (f == null) throw StateError('No existe $path');
    return f.$1;
  }

  @override
  Future<bool> exists(String path) async => files.containsKey(_norm(path));

  @override
  Future<void> writeNew(String path, Uint8List bytes) async {
    _check();
    final key = _norm(path);
    if (files.containsKey(key)) throw FsExistsException(path);
    final e = failWrite?.call(key);
    if (e != null) throw e;
    files[key] = (Uint8List.fromList(bytes), DateTime.now());
  }

  /// Escrituras de reemplazo hechas (para pruebas).
  int replaceCount = 0;

  @override
  Future<void> writeReplace(String path, Uint8List bytes) async {
    _check();
    replaceCount++;
    files[_norm(path)] = (Uint8List.fromList(bytes), DateTime.now());
  }

  /// Lo que falla al borrar (pruebas): ruta → error.
  Object? Function(String path)? failDelete;

  /// Lo que falla al escribir un archivo nuevo (pruebas): ruta → error.
  Object? Function(String path)? failWrite;

  @override
  Future<void> delete(String path) async {
    final key = _norm(path);
    if (key.isEmpty || (!files.containsKey(key) && files.keys.any((k) => k.startsWith('$key/')))) {
      throw StateError('Solo se borran archivos, nunca carpetas: $path');
    }
    final e = failDelete?.call(key);
    if (e != null) throw e;
    files.remove(key);
  }

  @override
  Future<bool> checkAccess() async => accessible;
}
