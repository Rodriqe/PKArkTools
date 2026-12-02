// Prueba real de SOLO LECTURA contra un NAS montado (no se ejecuta en CI).
//
//   PKARK_NAS_TEST_DIR=/Volumes/<recurso>/<carpeta> \
//     flutter test test/nas_integration_test.dart
//
// La carpeta indicada debe existir (por ejemplo, un Arca antigua en el NAS).
// La prueba no escribe, cambia, mueve ni borra nada: comprueba que la app
// reconoce el NAS, rechaza usarlo como Arca, lo abre en solo lectura y que
// la carpeta queda exactamente igual (nombres, tamaños y fechas).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/data/arca_problems.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/arca_session.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/folder_access.dart';
import 'package:pkarktools/data/folder/folder_fs.dart';

import 'arca_folder_test.dart' show memoryDb, emerald;

final _dir = Platform.environment['PKARK_NAS_TEST_DIR'];

/// Estado de la carpeta: ruta → (tamaño, fecha). Solo lectura.
Map<String, (int, DateTime)> stateOf(Directory d) => {
      for (final e in d.listSync(recursive: true, followLinks: false))
        if (e is File) e.path: (e.statSync().size, e.statSync().modified),
    };

void main() {
  test('NAS real: se reconoce, no puede ser el Arca y se abre sin escribir nada', () async {
    final base = Directory(_dir!);
    expect(base.existsSync(), isTrue, reason: 'la carpeta debe existir: la prueba no crea nada');
    final before = stateOf(base);
    final db = memoryDb();
    try {
      final loc = ArcaLocation(LocationKind.path, value: base.path, label: base.path);
      final opened = await PlatformFolderAccess.openIoFolder(loc, base.path);
      expect(opened.fs.isNetwork, isTrue, reason: 'la carpeta debería estar en un volumen de red');
      expect(isNetworkFolder(opened), isTrue, reason: 'un NAS nunca puede elegirse como Arca');

      final folder = await ArcaFolder.open(opened.fs);
      expect(folder.networkReadOnly, isTrue);
      final repo = ArcaRepository(db, folder, deviceName: 'Prueba NAS (solo lectura)');
      final r = await repo.reindex();
      // ignore: avoid_print
      print('NAS: ${r.added} copias, ${arcaProblemsOf(r).length} problemas, listado completo: ${!r.listingIncomplete}');
      // Nada se puede escribir ni retirar.
      expect(await repo.importBytes(emerald(name: 'NAS'), fileName: 'n.sav', origin: ImportOrigin.file), isA<ImportFailed>());
      final fix = await ArcaRepair(repo).fixAll(arcaProblemsOf(r));
      expect(fix.fixed + fix.quarantined, 0);
      expect(await opened.fs.checkAccess(), isTrue);
    } finally {
      await db.close();
    }
    expect(stateOf(base), before, reason: 'la carpeta del NAS debe quedar exactamente igual');
  }, skip: _dir == null ? 'PKARK_NAS_TEST_DIR no definido' : false, timeout: const Timeout(Duration(minutes: 10)));
}
