import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pkarktools/data/file_sources.dart';
import 'package:pkarktools/data/folder/folder_fs.dart';
import 'package:pkarktools/data/folder/native_tree.dart';
import 'package:pkcore/testing.dart';

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('scan_'));
  tearDown(() {
    // Restaurar permisos antes de borrar.
    Process.runSync('chmod', ['-R', '755', tmp.path]);
    tmp.deleteSync(recursive: true);
  });

  void put(String rel, List<int> bytes) => File(p.join(tmp.path, rel))
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes);
  final emerald = SyntheticSaves.gen3(trainer: const SynthTrainer(name: 'MAY', hours: 5));
  final gen4 = SyntheticSaves.gen4(trainer: const SynthTrainer(name: 'LYRA'));

  test('finds saves in nested folders with mixed-case extensions', () async {
    put('Emulators/GBA/Saves/Deep/er/Emerald.SAV', emerald);
    put('Emulators/DS/Pearl.Sav', gen4);
    put('top.srm', SyntheticSaves.gen3(trainer: const SynthTrainer(name: 'RED', hours: 9)));
    final scan = await const FileSources().scanDirectory(tmp);
    expect(scan.found.length, 3);
    expect(scan.cloudPending, 0);
  });

  test('iCloud placeholders are requested, downloaded and scanned', () async {
    put('A/B/C/.Emerald.sav.icloud', List.filled(160, 1));
    List<String>? asked;
    final scan = await const FileSources().scanDirectory(tmp, requestDownloads: (root, phs) async {
      asked = phs;
      // Simula la descarga: aparece el archivo real.
      put('A/B/C/Emerald.sav', emerald);
    }, downloadWait: const Duration(seconds: 3));
    expect(asked, [p.join('A', 'B', 'C', '.Emerald.sav.icloud')]);
    expect(scan.found.single.relativePath, p.join('A', 'B', 'C', 'Emerald.sav'));
    expect(scan.cloudPending, 0);
  });

  test('placeholders that never download are reported', () async {
    put('A/.Pearl.sav.icloud', List.filled(160, 1));
    put('A/Emerald.sav', emerald);
    final scan = await const FileSources()
        .scanDirectory(tmp, requestDownloads: (_, _) async {}, downloadWait: const Duration(milliseconds: 600));
    expect(scan.found.length, 1);
    expect(scan.cloudPending, 1);
  });

  test('an unreadable subfolder does not stop the scan', () async {
    put('bad/x.sav', emerald);
    put('good/deep/y.sav', gen4);
    Process.runSync('chmod', ['000', p.join(tmp.path, 'bad')]);
    final scan = await const FileSources().scanDirectory(tmp);
    expect(scan.found.map((c) => p.basename(c.relativePath)), ['y.sav']);
    expect(scan.unreadableFolders, 1);
  }, skip: Platform.isWindows ? 'chmod' : false);

  test('scan details list folders visited and the result', () async {
    put('A/B/C/Emerald.sav', emerald);
    final scan = await const FileSources().scanDirectory(tmp);
    expect(scan.details, contains('dir=A/B/C entries=1'));
    expect(scan.details, contains('found A/B/C/Emerald.sav'));
    expect(scan.details, contains('done: found=1'));
  });

  test('a native-style reader (listing + coordinated read) drives the scan', () async {
    final reader = _FakeReader({'x/y/z/E.sav': emerald, 'x/y/.P.sav.icloud': List.filled(150, 0)}, unreadable: 2);
    final scan = await const FileSources()
        .scanDirectory(Directory('/virtual'), reader: reader, requestDownloads: (_, _) async {}, downloadWait: Duration.zero);
    expect(scan.found.single.relativePath, p.join('x', 'y', 'z', 'E.sav'));
    expect(scan.cloudPending, 1);
    expect(scan.unreadableFolders, 2);
  });

  test('a file whose read fails is reported and the scan goes on', () async {
    final reader = _FakeReader({'a.sav': emerald, 'b.sav': gen4}, failRead: 'a.sav');
    final scan = await const FileSources().scanDirectory(Directory('/virtual'), reader: reader);
    expect(scan.found.map((c) => c.relativePath), ['b.sav']);
    expect(scan.details, contains('ERROR read a.sav'));
  });

  test('IoFolderFs.list survives an unreadable subfolder', () async {
    put('PKArkTools/ok/a.sav', emerald);
    put('PKArkTools/bad/b.sav', gen4);
    Process.runSync('chmod', ['000', p.join(tmp.path, 'PKArkTools', 'bad')]);
    final list = await IoFolderFs(tmp, tree: const DartTreeReader()).list('PKArkTools');
    expect(list.map((e) => e.path), ['PKArkTools/ok/a.sav']);
    final plain = await IoFolderFs(tmp).list('PKArkTools');
    expect(plain.map((e) => e.path), ['PKArkTools/ok/a.sav']);
  });

  test('icloudRealName', () {
    expect(FileSources.icloudRealName('.a.sav.icloud'), 'a.sav');
    expect(FileSources.icloudRealName('a.icloud'), isNull);
    expect(FileSources.icloudRealName('.icloud'), isNull);
  });
}

class _FakeReader extends TreeReader {
  _FakeReader(this.files, {this.unreadable = 0, this.failRead});
  final Map<String, List<int>> files;
  final int unreadable;
  final String? failRead;

  @override
  Future<TreeListing> list(String root, {int maxDepth = 14}) async => TreeListing(
      entries: [for (final e in files.entries) TreeEntry(e.key, isDir: false, size: e.value.length)],
      unreadable: unreadable,
      log: ['fake listing']);

  @override
  Future<Uint8List> read(String path) async {
    final rel = p.relative(path, from: '/virtual');
    if (rel == failRead) throw const FileSystemException('denied');
    return Uint8List.fromList(files[rel.split(p.separator).join('/')]!);
  }
}
