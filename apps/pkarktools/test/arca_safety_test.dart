// El Arca nunca borra datos del usuario:
//
// * con un listado vacío (un proveedor que devuelve 0 entradas sin error,
//   como SMB en iOS), incompleto (subcarpetas ilegibles, archivos de iCloud
//   sin descargar) o que cambia entre dos lecturas no se retira nada;
// * lo que se retira va a `_cuarentena/` (copia verificada por SHA-256 y por
//   un listado nuevo) y, si algo falla, el original se queda donde estaba;
// * nunca se borra una carpeta;
// * cambiar de carpeta solo copia: el origen nunca se toca (ni siquiera si
//   el destino resulta ser la misma carpeta);
// * una carpeta de red (NAS) no puede ser el Arca, y un Arca antigua en un
//   NAS se abre en solo lectura: nada se escribe, cambia, mueve ni borra;
// * las sondas de acceso no se dejan atrás (y en un NAS ni se crean).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pkcore/pkcore.dart' show ChampionsTeam;
import 'package:pkcore/testing.dart';
import 'package:pkarktools/data/arca_problems.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/arca_session.dart';
import 'package:pkarktools/data/db/arca_database.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/arca_layout.dart';
import 'package:pkarktools/data/folder/arca_migration.dart';
import 'package:pkarktools/data/folder/folder_access.dart';
import 'package:pkarktools/data/folder/folder_fs.dart';
import 'package:pkarktools/data/folder/memory_folder_fs.dart';
import 'package:pkarktools/data/folder/volume_info.dart';
import 'package:pkarktools/data/team_store.dart';

import 'arca_problems_test.dart' show memoryDb, emerald, sha;

const root = 'PKArkTools';
const inboxRel = 'Pokémon Esmeralda/bandeja.sav';
const nasVolume = VolumeInfo(fsType: 'smbfs', mountPoint: '/Volumes/NAS', source: '//ana@NAS._smb._tcp.local/Juegos');

/// Contenido de la carpeta: ruta → SHA-256.
Map<String, String> stateOf(MemoryFolderFs fs) => {for (final e in fs.files.entries) e.key: sha(e.value.$1)};

void main() {
  final dbs = <ArcaDatabase>[];

  ArcaRepository device(MemoryFolderFs fs, [String name = 'A']) {
    final db = memoryDb();
    dbs.add(db);
    return ArcaRepository(db, ArcaFolder(fs), deviceName: name, inboxSettle: Duration.zero);
  }

  tearDown(() async {
    for (final db in dbs) {
      await db.close();
    }
    dbs.clear();
  });

  /// Arca con dos partidas, un duplicado en el historial (como el de las
  /// 18:33), una copia de conflicto del principal y un save en la bandeja.
  Future<(MemoryFolderFs, ArcaRepository, List<ArcaProblem>)> busyArca() async {
    final fs = MemoryFolderFs();
    final repo = device(fs);
    await repo.importBytes(emerald(), fileName: 'e.sav', origin: ImportOrigin.file, now: DateTime(2026, 11, 29, 20));
    await repo.importBytes(SyntheticSaves.gen4(trainer: const SynthTrainer(name: 'LYRA')),
        fileName: 'p.sav', origin: ImportOrigin.file, now: DateTime(2026, 11, 30));
    final rel = (await repo.allSlots()).firstWhere((s) => s.$1.trainerName == 'MAY').$2.single.relPath!;
    final dir = rel.substring(0, rel.lastIndexOf('/'));
    final dupAt = DateTime(2026, 12, 1, 15, 28, 29);
    final dup = '$dir/${ArcaLayout.stamp(dupAt)}_${sha(emerald()).substring(0, 8)}.sav';
    final sidecar = jsonDecode(utf8.decode(fs.files['$root/$rel.json']!.$1)) as Map<String, Object?>;
    fs.files['$root/$dup'] = (emerald(), DateTime(2026, 12));
    fs.files['$root/$dup.json'] = (
      Uint8List.fromList(utf8.encode(jsonEncode({...sidecar, 'importedAt': dupAt.toUtc().toIso8601String()}))),
      DateTime(2026, 12),
    );
    final problems = arcaProblemsOf(await repo.reindex());
    expect(problems.map((p) => p.kind), contains(ArcaProblemKind.duplicateCopy));
    // Copia de conflicto y bandeja llegan después (si no, el reindexado de
    // arriba ya las retiraría).
    final owner = ArcaLayout.ownerDirOf(rel);
    fs.files['$root/$owner/Pokémon Esmeralda (1).sav'] = (emerald(), DateTime(2026, 12));
    fs.files['$root/$inboxRel'] = (emerald(hours: 70), DateTime(2026, 12));
    return (fs, repo, problems);
  }

  group('listado vacío o incompleto: nada se retira', () {
    test('un proveedor que devuelve 0 entradas sin error (SMB en iOS): nada se toca y el índice se conserva', () async {
      final (fs, repo, problems) = await busyArca();
      final before = stateOf(fs);
      final slots = (await repo.allSlots()).length;
      fs.listView = (_) => const [];
      final r = await repo.reindex();
      expect(r.listingIncomplete, isTrue);
      expect(r.removed, 0);
      expect(r.inboxAdopted, isEmpty);
      expect(r.conflictsCleaned, 0);
      expect((await repo.allSlots()).length, slots, reason: '«no lo veo» no es «no existe»');
      final fix = await ArcaRepair(repo).fixAll(problems);
      expect(fix.failed, problems.length);
      expect(fix.errors.first, contains('could not be read completely'));
      expect(stateOf(fs), before);
    });

    test('una subcarpeta ilegible (listado parcial): nada se toca', () async {
      final (fs, repo, problems) = await busyArca();
      final before = stateOf(fs);
      fs
        ..unreadable = 1
        ..listView = (all) => [for (final e in all) if (!e.path.contains('LYRA')) e];
      final r = await repo.reindex();
      expect(r.listingIncomplete, isTrue);
      expect(r.removed, 0, reason: 'LYRA no se ve, pero sigue en el índice');
      expect(r.inboxAdopted, isEmpty);
      expect(r.conflictsCleaned, 0);
      expect((await ArcaRepair(repo).fixAll(problems)).failed, problems.length);
      expect(stateOf(fs), before);
    });

    test('archivos de iCloud aún sin descargar: nada se retira', () async {
      final (fs, repo, problems) = await busyArca();
      fs.files['$root/Pokémon Platino/.algo.sav.icloud'] = (Uint8List(10), DateTime(2026));
      final before = stateOf(fs);
      final r = await repo.reindex();
      expect(r.inboxAdopted, isEmpty);
      expect(r.conflictsCleaned, 0);
      expect((await ArcaRepair(repo).fixAll(problems)).failed, problems.length);
      expect(stateOf(fs), before);
    });

    test('un listado que cambia entre dos lecturas no se confirma: nada se retira', () async {
      final (fs, repo, problems) = await busyArca();
      final before = stateOf(fs);
      var n = 0;
      fs.listView = (all) => (n++).isEven ? all : all.skip(1).toList();
      final r = await repo.reindex();
      expect(r.inboxAdopted, isEmpty);
      expect(r.conflictsCleaned, 0);
      expect((await ArcaRepair(repo).fixAll(problems)).failed, problems.length);
      for (final MapEntry(:key, :value) in before.entries) {
        expect(stateOf(fs)[key], value, reason: key);
      }
    });

    test('con el listado confirmado, lo retirado va a _cuarentena/ y ningún contenido desaparece', () async {
      final (fs, repo, problems) = await busyArca();
      final before = stateOf(fs);
      final r = await repo.reindex();
      expect(r.inboxAdopted, hasLength(1));
      // (La bandeja provoca otra pasada: el recuento de conflictos es de la última.)
      final conflict = before.keys.singleWhere((k) => k.endsWith('Pokémon Esmeralda (1).sav'));
      expect(fs.files.containsKey(conflict), isFalse);
      expect(fs.files.keys,
          contains(conflict.replaceFirst('$root/', '$root/${ArcaLayout.quarantineDir}/${ArcaLayout.retiredDir}/')));
      final fix = await ArcaRepair(repo).fixAll(arcaProblemsOf(r));
      expect(fix.failed, 0, reason: fix.errors.join('\n'));
      final after = stateOf(fs);
      // Todo el contenido de antes sigue en la carpeta (salvo ultima.json, derivado).
      final shas = after.values.toSet();
      for (final MapEntry(:key, :value) in before.entries) {
        if (key.endsWith('/${ArcaLayout.latestName}')) continue;
        expect(shas, contains(value), reason: key);
      }
      expect(after.keys, contains('$root/${ArcaLayout.quarantineDir}/${ArcaLayout.retiredDir}/$inboxRel'));
      expect(after.keys.where((k) => k.contains('/${ArcaRepair.duplicatesDir}/') && k.endsWith('.sav')), hasLength(1));
    });

    test('la migración al diseño con historial/ no se hace con un listado incompleto', () async {
      final fs = MemoryFolderFs();
      final repo = device(fs);
      await repo.importBytes(emerald(), fileName: 'e.sav', origin: ImportOrigin.file, now: DateTime(2026, 1, 1));
      // Diseño anterior: la copia fuera de historial/.
      for (final k in fs.files.keys.where((k) => k.contains('/historial/')).toList()) {
        fs.files[k.replaceFirst('/historial/', '/')] = fs.files.remove(k)!;
      }
      fs.unreadable = 1;
      final before = stateOf(fs);
      final r = await device(fs, 'B').reindex();
      expect(r.historyMigration, isNull);
      // Nada se mueve ni desaparece (los derivados pueden escribirse).
      for (final MapEntry(:key, :value) in before.entries) {
        if (key.endsWith('/${ArcaLayout.latestName}')) continue;
        expect(stateOf(fs)[key], value, reason: key);
      }
    });
  });

  group('apartar a la cuarentena: si algo falla, el original se queda', () {
    late MemoryFolderFs fs;
    late ArcaFolder folder;
    const rel = 'Pokémon Esmeralda/suelto.sav';
    setUp(() {
      fs = MemoryFolderFs();
      folder = ArcaFolder(fs);
      fs.files['$root/$rel'] = (emerald(), DateTime(2026));
    });

    test('no se puede escribir la copia', () async {
      fs.failWrite = (k) => k.contains(ArcaLayout.quarantineDir) ? const FileSystemException('disco lleno') : null;
      await expectLater(folder.retire(rel, 'prueba'), throwsA(isA<FileSystemException>()));
      expect(fs.files['$root/$rel']!.$1, emerald());
      expect(fs.files.keys.where((k) => k.contains(ArcaLayout.quarantineDir)), isEmpty);
    });

    test('la copia no aparece en un listado nuevo (caché de un proveedor)', () async {
      fs.listView = (all) => [for (final e in all) if (!e.path.contains(ArcaLayout.quarantineDir)) e];
      await expectLater(folder.retire(rel, 'prueba'), throwsA(isA<StateError>()));
      expect(fs.files['$root/$rel']!.$1, emerald());
    });

    test('la copia queda dañada', () async {
      fs.failWrite = (k) {
        if (k.contains(ArcaLayout.quarantineDir) && k.endsWith('.sav')) {
          fs.files[k] = (Uint8List(10), DateTime(2026));
          return const FileSystemException('escritura a medias');
        }
        return null;
      };
      await expectLater(folder.retire(rel, 'prueba'), throwsA(anything));
      expect(fs.files['$root/$rel']!.$1, emerald());
    });

    test('no se puede retirar el original: quedan los dos', () async {
      fs.failDelete = (k) => const FileSystemException('bloqueado');
      await expectLater(folder.retire(rel, 'prueba'), throwsA(isA<FileSystemException>()));
      expect(fs.files['$root/$rel']!.$1, emerald());
      expect(fs.files['$root/${ArcaLayout.quarantineDir}/$rel']!.$1, emerald());
    });

    test('todo bien: copia verificada, nota y original retirado', () async {
      final dest = await folder.retire(rel, 'prueba', subdir: ArcaLayout.retiredDir);
      expect(dest, '${ArcaLayout.quarantineDir}/${ArcaLayout.retiredDir}/$rel');
      expect(fs.files['$root/$dest']!.$1, emerald());
      expect(utf8.decode(fs.files['$root/$dest.nota.txt']!.$1), contains('Nothing was deleted'));
      expect(fs.files.containsKey('$root/$rel'), isFalse);
    });
  });

  group('nunca se borra una carpeta', () {
    late Directory tmp;
    setUp(() async => tmp = await Directory.systemTemp.createTemp('arca_safety'));
    tearDown(() async => tmp.delete(recursive: true));

    test('IoFolderFs.delete rechaza carpetas y la raíz', () async {
      final f = File(p.join(tmp.path, 'Juego', 'MAY (12345)', 'historial', 'x.sav'))..createSync(recursive: true);
      final fs = IoFolderFs(tmp, mounts: StaticMountTable(const [MountEntry(mountPoint: '/', fsType: 'apfs', source: 'disk')]));
      await expectLater(fs.delete('Juego/MAY (12345)'), throwsA(isA<FileSystemException>()));
      await expectLater(fs.delete('Juego'), throwsA(isA<FileSystemException>()));
      await expectLater(fs.delete(''), throwsA(isA<FileSystemException>()));
      expect(f.existsSync(), isTrue);
    });

    test('MemoryFolderFs (pruebas) también', () async {
      final fs = MemoryFolderFs()..files['$root/a/b.sav'] = (emerald(), DateTime(2026));
      await expectLater(fs.delete('$root/a'), throwsA(anything));
      expect(fs.files, hasLength(1));
    });

    test('eliminar una partida la aparta entera a _cuarentena/eliminados/', () async {
      final (fs, repo, _) = await busyArca();
      final slot = (await repo.allSlots()).firstWhere((s) => s.$1.trainerName == 'LYRA');
      final mine = {
        for (final e in stateOf(fs).entries)
          if (e.key.contains('LYRA')) e.key: e.value,
      };
      await repo.deleteSlot(slot.$1.id);
      for (final MapEntry(:key, :value) in mine.entries) {
        final moved = key.replaceFirst('$root/', '$root/${ArcaLayout.quarantineDir}/${ArcaLayout.deletedDir}/');
        expect(stateOf(fs)[moved], value, reason: key);
        expect(fs.files.containsKey(key), isFalse);
      }
      expect((await repo.allSlots()).where((s) => s.$1.trainerName == 'LYRA'), isEmpty);
    });
  });

  group('cambiar de carpeta solo copia', () {
    test('el destino es la misma carpeta (elegir otra vez el mismo Arca): nada se borra', () async {
      final (fs, repo, _) = await busyArca();
      final before = stateOf(fs);
      final r = await ArcaMigration.copyFolder(from: repo.folder, to: await ArcaFolder.open(fs));
      expect(r.copied, 0);
      expect(r.skipped, greaterThan(0));
      expect(stateOf(fs), before, reason: 'ni se borra ni se duplica nada');
    });

    test('un origen con 0 entradas se informa como fallo', () async {
      final (fs, repo, _) = await busyArca();
      fs
        ..listView = ((_) => const [])
        ..unreadable = 1;
      final r = await ArcaMigration.copyFolder(from: repo.folder, to: ArcaFolder(MemoryFolderFs()));
      expect(r.ok, isFalse);
    });
  });

  group('carpeta de red (NAS)', () {
    test('no puede elegirse como Arca (primer arranque ni cambio de carpeta)', () {
      final nas = MemoryFolderFs()..volume = nasVolume;
      expect(isNetworkFolder(OpenedFolder(const ArcaLocation(LocationKind.path, value: '/Volumes/NAS/Juegos'), nas)), isTrue);
      final local = MemoryFolderFs();
      expect(isNetworkFolder(OpenedFolder(const ArcaLocation(LocationKind.path, value: '/home/x/Arca'), local)), isFalse);
      expect(
          isNetworkFolder(OpenedFolder(const ArcaLocation(LocationKind.saf, value: 'content://x', network: true), local)), isTrue);
    });

    test('un servidor de la app Archivos de iOS (LiveFiles/smbclientd) cuenta como red', () {
      final fs = IoFolderFs(Directory('/private/var/mobile/Library/LiveFiles/com.apple.filesystems.smbclientd/AbCd/Juegos'),
          mounts: StaticMountTable(const [MountEntry(mountPoint: '/', fsType: 'apfs', source: 'disk')]));
      expect(fs.isNetwork, isTrue);
      expect(ArcaFolder(fs).networkReadOnly, isTrue);
    });

    test('un Arca antigua en un NAS se abre en solo lectura: nada se escribe, cambia, mueve ni borra', () async {
      // Arca creada por una versión anterior, ahora en un NAS.
      final (fs, local, problems) = await busyArca();
      final slots = await local.allSlots();
      fs.volume = nasVolume;
      final before = stateOf(fs);
      final writes = fs.replaceCount;
      final repo = device(fs, 'iPad');
      final folder = repo.folder;
      expect(folder.networkReadOnly, isTrue);

      // Reindexar lee (y conserva todo).
      final r = await repo.reindex();
      expect(r.added, greaterThan(0));
      expect(r.inboxAdopted, isEmpty);
      expect(r.conflictsCleaned, 0);
      // Importar, arreglar, eliminar, versión, equipos: todo rechazado.
      expect(await repo.importBytes(emerald(hours: 99), fileName: 'n.sav', origin: ImportOrigin.file), isA<ImportFailed>());
      final fix = await ArcaRepair(repo).fixAll(problems);
      expect(fix.failed, problems.length);
      expect(fix.errors.first, contains('read-only'));
      await expectLater(repo.deleteSlot(slots.first.$1.id), throwsA(isA<ArcaReadOnlyException>()));
      await repo.setSlotVersion(slots.first.$1.id, 1);
      await expectLater(folder.retire(inboxRel, 'x'), throwsA(isA<ArcaReadOnlyException>()));
      await expectLater(folder.writeNew('nuevo.txt', Uint8List(1)), throwsA(isA<ArcaReadOnlyException>()));
      await expectLater(folder.writeReplace('README.txt', Uint8List(1)), throwsA(isA<ArcaReadOnlyException>()));
      final teams = TeamStore(folder);
      await expectLater(teams.save(ChampionsTeam(name: 'Lluvia', members: [])), throwsA(isA<ArcaReadOnlyException>()));
      // Copiarla a una carpeta nueva (lo que ofrece el aviso) no toca el NAS.
      final dest = MemoryFolderFs();
      final copy = await ArcaMigration.copyFolder(from: folder, to: ArcaFolder(dest));
      expect(copy.copied, greaterThan(0));

      expect(stateOf(fs), before, reason: 'el NAS queda exactamente igual');
      expect(fs.replaceCount, writes);
      expect(fs.listCount, greaterThan(0));
    });

    test('comprobar el acceso: sin sondas en un NAS; en local no deja ninguna atrás', () async {
      final tmp = await Directory.systemTemp.createTemp('arca_probe');
      try {
        final real = tmp.resolveSymbolicLinksSync();
        final leftover = File(p.join(real, '${accessProbePrefix}dead.tmp'))..writeAsStringSync('ok');
        List<String> probes() => [
              for (final e in Directory(real).listSync())
                if (isAccessProbe(p.basename(e.path))) p.basename(e.path),
            ];

        final nas = IoFolderFs(Directory(real),
            mounts: StaticMountTable([MountEntry(mountPoint: real, fsType: 'smbfs', source: '//nas/Juegos')]));
        expect(nas.isNetwork, isTrue);
        expect(await nas.checkAccess(), isTrue);
        expect(probes(), [p.basename(leftover.path)], reason: 'en un NAS ni se crean sondas ni se borra nada');

        final local = IoFolderFs(Directory(real),
            mounts: StaticMountTable(const [MountEntry(mountPoint: '/', fsType: 'apfs', source: 'disk')]));
        expect(await local.checkAccess(), isTrue);
        expect(probes(), isEmpty, reason: 'las sondas de versiones anteriores se retiran');
      } finally {
        await tmp.delete(recursive: true);
      }
    });
  });
}
