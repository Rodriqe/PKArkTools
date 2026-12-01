import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pkarktools/data/file_sources.dart';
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

  test('icloudRealName', () {
    expect(FileSources.icloudRealName('.a.sav.icloud'), 'a.sav');
    expect(FileSources.icloudRealName('a.icloud'), isNull);
    expect(FileSources.icloudRealName('.icloud'), isNull);
  });
}
