import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Calidad de la imagen de una carta en TCGdex.
enum TcgImageQuality { low, high }

/// Por qué no hay imagen.
enum TcgImageFailure {
  /// Sin conexión (o la red no responde): se puede reintentar.
  offline,

  /// El servidor dice que no existe.
  missing,

  /// Respuesta que no es una imagen, demasiado grande o error del servidor.
  invalid,
}

class TcgImageResult {
  const TcgImageResult.ok(Uint8List this.bytes) : failure = null;
  const TcgImageResult.fail(TcgImageFailure this.failure) : bytes = null;

  final Uint8List? bytes;
  final TcgImageFailure? failure;
}

/// Error HTTP con el código (404 = no existe).
class TcgImageHttpException implements Exception {
  const TcgImageHttpException(this.statusCode);
  final int statusCode;
  @override
  String toString() => 'HTTP $statusCode';
}

typedef TcgImageFetcher = Future<Uint8List> Function(Uri url);

/// URL de la imagen de una carta: base de TCGdex + calidad.
Uri tcgImageUrl(String base, TcgImageQuality q) => Uri.parse('$base/${q.name}.webp');

/// Caché de imágenes de cartas: memoria → disco (directorio de caché de la
/// app) → red (assets.tcgdex.net). Las imágenes no van dentro de la app: se
/// descargan al verlas y se guardan con un límite de tamaño (al pasarlo se
/// borran las menos usadas). Sin conexión devuelve un fallo claro
/// ([TcgImageFailure.offline]); nunca inventa una imagen.
class TcgImageCache {
  TcgImageCache({
    Future<Directory?> Function()? directory,
    TcgImageFetcher? fetcher,
    this.maxCacheBytes = 200 * 1024 * 1024,
    this.maxFileBytes = 3 * 1024 * 1024,
    this.enabled = true,
    this.failureMemory = const Duration(seconds: 20),
    DateTime Function()? now,
  }) : _directory = directory ?? _defaultDirectory,
       _customFetcher = fetcher,
       _now = now ?? DateTime.now;

  /// Sin red ni disco (tests de widgets): siempre sin conexión.
  TcgImageCache.disabled() : this(enabled: false);

  /// Instancia global (la usan los widgets de cartas).
  static TcgImageCache instance = TcgImageCache();

  final Future<Directory?> Function() _directory;
  final TcgImageFetcher? _customFetcher;
  final DateTime Function() _now;
  final int maxCacheBytes, maxFileBytes;
  final bool enabled;

  /// Un fallo (sin conexión…) se recuerda este tiempo para no reintentar en bucle.
  final Duration failureMemory;

  static const _memoryEntries = 160;
  final _memory = <String, Uint8List>{};
  final _inflight = <String, Future<TcgImageResult>>{};
  final _failed = <String, (TcgImageFailure, DateTime)>{};
  Directory? _dir;
  bool _dirResolved = false;
  int _writesSinceTrim = 0;
  HttpClient? _client;

  static Future<Directory?> _defaultDirectory() async {
    final base = await getApplicationCacheDirectory();
    return Directory(p.join(base.path, 'tcg_cards'));
  }

  static String fileName(Uri url) => '${sha1.convert(utf8.encode(url.toString()))}.img';

  Future<Directory?> _cacheDir() async {
    if (_dirResolved) return _dir;
    try {
      final d = await _directory();
      if (d != null) await d.create(recursive: true);
      _dir = d;
    } catch (_) {
      _dir = null; // sin path_provider (tests) o sin permisos: solo memoria
    }
    _dirResolved = true;
    return _dir;
  }

  /// Los bytes ya en memoria (sin esperar), o null.
  Uint8List? peek(Uri url) => _memory[url.toString()];

  /// Olvida los fallos recordados (botón «Reintentar»).
  void clearFailures() => _failed.clear();

  Future<TcgImageResult> load(Uri url) {
    final key = url.toString();
    final hit = _memory.remove(key);
    if (hit != null) {
      _memory[key] = hit; // más reciente
      return Future.value(TcgImageResult.ok(hit));
    }
    if (!enabled) return Future.value(const TcgImageResult.fail(TcgImageFailure.offline));
    final f = _failed[key];
    if (f != null && _now().difference(f.$2) < failureMemory) return Future.value(TcgImageResult.fail(f.$1));
    return _inflight[key] ??= _load(url).whenComplete(() {
      _inflight.remove(key);
    });
  }

  Future<TcgImageResult> _load(Uri url) async {
    final key = url.toString();
    final dir = await _cacheDir();
    File? file;
    if (dir != null) {
      file = File(p.join(dir.path, fileName(url)));
      try {
        if (await file.exists()) {
          final b = await file.readAsBytes();
          if (_isImage(b)) {
            unawaited(file.setLastModified(_now()).catchError((_) {}));
            return TcgImageResult.ok(_remember(key, b));
          }
          await file.delete();
        }
      } catch (_) {}
    }
    try {
      final b = await _fetch(url);
      if (b.length > maxFileBytes || !_isImage(b)) return _fail(key, TcgImageFailure.invalid);
      if (file != null) unawaited(_store(dir!, file, b));
      return TcgImageResult.ok(_remember(key, b));
    } on TcgImageHttpException catch (e) {
      return _fail(key, e.statusCode == 404 ? TcgImageFailure.missing : (e.statusCode >= 500 || e.statusCode == 429 ? TcgImageFailure.offline : TcgImageFailure.invalid));
    } catch (_) {
      return _fail(key, TcgImageFailure.offline);
    }
  }

  TcgImageResult _fail(String key, TcgImageFailure f) {
    _failed[key] = (f, _now());
    return TcgImageResult.fail(f);
  }

  Uint8List _remember(String key, Uint8List b) {
    _memory.remove(key);
    _memory[key] = b;
    while (_memory.length > _memoryEntries) {
      _memory.remove(_memory.keys.first);
    }
    return b;
  }

  /// WebP («RIFF….WEBP»), PNG o JPEG: nunca una página de error.
  static bool _isImage(Uint8List b) {
    if (b.length < 12) return false;
    final webp = b[0] == 0x52 && b[1] == 0x49 && b[2] == 0x46 && b[3] == 0x46 && b[8] == 0x57 && b[9] == 0x45 && b[10] == 0x42 && b[11] == 0x50;
    final png = b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4e && b[3] == 0x47;
    final jpg = b[0] == 0xff && b[1] == 0xd8;
    return webp || png || jpg;
  }

  Future<void> _store(Directory dir, File file, Uint8List b) async {
    try {
      await file.writeAsBytes(b, flush: false);
      if (++_writesSinceTrim >= 25) {
        _writesSinceTrim = 0;
        await trim(dir);
      }
    } catch (_) {}
  }

  /// Borra las imágenes menos usadas hasta quedar por debajo del 90 % del límite.
  Future<void> trim([Directory? dir]) async {
    final d = dir ?? await _cacheDir();
    if (d == null) return;
    try {
      final files = <(File, int, DateTime)>[];
      var total = 0;
      await for (final e in d.list()) {
        if (e is! File) continue;
        final s = await e.stat();
        total += s.size;
        files.add((e, s.size, s.modified));
      }
      if (total <= maxCacheBytes) return;
      files.sort((a, b) => a.$3.compareTo(b.$3));
      final target = (maxCacheBytes * 0.9).floor();
      for (final f in files) {
        if (total <= target) break;
        await f.$1.delete();
        total -= f.$2;
      }
    } catch (_) {}
  }

  /// Bytes que ocupa la caché en disco.
  Future<int> diskBytes() async {
    final d = await _cacheDir();
    if (d == null) return 0;
    var total = 0;
    try {
      await for (final e in d.list()) {
        if (e is File) total += await e.length();
      }
    } catch (_) {}
    return total;
  }

  HttpClient get _http => _client ??= HttpClient()
    ..connectionTimeout = const Duration(seconds: 8)
    ..idleTimeout = const Duration(seconds: 20)
    ..maxConnectionsPerHost = 6
    ..userAgent = 'PKArkTools-cards';

  Future<Uint8List> _fetch(Uri url) async {
    final custom = _customFetcher;
    if (custom != null) return custom(url);
    final req = await _http.getUrl(url);
    final res = await req.close().timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      await res.drain<void>().catchError((_) {});
      throw TcgImageHttpException(res.statusCode);
    }
    if (res.contentLength > maxFileBytes) {
      await res.drain<void>().catchError((_) {});
      throw const TcgImageHttpException(413);
    }
    final b = BytesBuilder(copy: false);
    await for (final chunk in res.timeout(const Duration(seconds: 15))) {
      b.add(chunk);
      if (b.length > maxFileBytes) throw const TcgImageHttpException(413);
    }
    return b.takeBytes();
  }

  void closeConnections() {
    _client?.close(force: true);
    _client = null;
  }
}
