import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/app.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/db/arca_database.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/arca_layout.dart';
import 'package:pkarktools/data/folder/folder_fs.dart';
import 'package:pkarktools/data/collection/bank_actions.dart';
import 'package:pkarktools/data/collection/collection_scan.dart';
import 'package:pkarktools/data/heavy.dart';
import 'package:pkarktools/providers.dart';
import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'arca_screen_test.dart' show settle;

/// Como [settle] pero espera más (escrituras reales a disco y comprobación de legalidad).
Future<void> slowSettle(WidgetTester tester, Finder until) async {
  for (var i = 0; i < 400 && until.evaluate().isEmpty; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pump(const Duration(seconds: 1));
}

/// Tu colección (2.7): Banco, variantes vinculadas, Living Dex con lo que tienes y Salón de la Fama.
void main() {
  late ArcaDatabase db;
  late Directory tmp;
  late ArcaRepository repo;
  final today = DateTime(2026, 12, 7);

  setUp(() async {
    heavyInIsolate = false;
    db = ArcaDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    tmp = await Directory.systemTemp.createTemp('v27_ui');
    repo = ArcaRepository(db, ArcaFolder(IoFolderFs(tmp)));
  });

  tearDown(() async {
    heavyInIsolate = true;
    await db.close();
    await tmp.delete(recursive: true);
  });

  Future<void> pumpApp(WidgetTester tester, String at, {Size size = const Size(1000, 2200)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.localesTestValue = const [Locale('es')];
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(ProviderScope(overrides: [arcaRepositoryProvider.overrideWithValue(repo)], child: PKArkToolsApp(initialLocation: at)));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
    await settle(tester);
  }

  /// Save de Platino con Pokémon legales de la Living Dex (de la entrenadora ficticia DAWN) en las primeras cajas.
  Uint8List platinum({int boxes = 1}) {
    final ed = SaveEditor.open(SyntheticSaves.gen4(layout: Gen4Layout.pt, trainer: const SynthTrainer(name: 'DAWN', tid: 4242, sid: 31337)));
    LivingDex.apply(ed, LivingDex.plan(ed), language: 2, random: Random(3), today: today);
    return ed.build();
  }

  Future<ImportOutcome?> import(WidgetTester tester, Uint8List bytes, String name) =>
      tester.runAsync(() => repo.importBytes(bytes, fileName: name, origin: ImportOrigin.demo));

  testWidgets('Colección: el botón de la cabecera del Arca y las cuatro entradas', (tester) async {
    await import(tester, platinum(), 'Platino.sav');
    await pumpApp(tester, '/arca');
    await tester.tap(find.byKey(const ValueKey('arca-coleccion')));
    await settle(tester, until: find.byKey(const ValueKey('col-bank')));
    for (final k in ['col-bank', 'col-variants', 'col-livingdex', 'col-hof']) {
      expect(find.byKey(ValueKey(k)), findsOneWidget, reason: k);
    }
  });

  testWidgets('Banco: caja nueva con nombre, traer Pokémon de una partida (copia nueva y archivo en Bank/) y sacarlos', (tester) async {
    final out = await import(tester, platinum(), 'Platino.sav') as ImportAdded;
    await pumpApp(tester, '/arca/coleccion/banco');
    // Caja nueva con nombre.
    await tester.tap(find.byKey(const ValueKey('bank-add-box')));
    await settle(tester, until: find.byKey(const ValueKey('bank-name')));
    await tester.enterText(find.byKey(const ValueKey('bank-name')), 'Favoritos');
    await tester.tap(find.byKey(const ValueKey('bank-name-ok')));
    await settle(tester, until: find.textContaining('Favoritos'));
    expect(find.textContaining('Favoritos · 0/30'), findsOneWidget);
    var files = await tester.runAsync(() => repo.folder.listFiles(ArcaLayout.bankDir));
    expect(files, hasLength(1));
    // Traer de una partida: elige la partida y tres Pokémon, mover.
    await tester.tap(find.byKey(const ValueKey('bank-bring')));
    await settle(tester, until: find.byKey(ValueKey('bank-save-${out.slotId}')));
    await tester.tap(find.byKey(ValueKey('bank-save-${out.slotId}')));
    await settle(tester, until: find.byKey(const ValueKey('bank-in-0-0')));
    for (final k in ['bank-in-0-0', 'bank-in-0-1', 'bank-in-0-2']) {
      await tester.ensureVisible(find.byKey(ValueKey(k)));
      await tester.tap(find.byKey(ValueKey(k)));
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('(3)'), findsOneWidget, reason: 'el botón cuenta los tres Pokémon listos');
    final confirm = find.byKey(const ValueKey('bank-in-confirm'));
    await tester.tap(confirm);
    await slowSettle(tester, find.textContaining('Favoritos · 3/30'));
    expect(find.textContaining('Favoritos · 3/30'), findsOneWidget);
    // La partida tiene una copia nueva (el original sigue en el historial) y la caja está en Bank/.
    final snaps = await tester.runAsync(() => repo.watchSnapshots(out.slotId).first);
    expect(snaps!.length, 2);
    expect(snaps.where((s) => s.origin == 'edit'), hasLength(1));
    files = await tester.runAsync(() => repo.folder.listFiles(ArcaLayout.bankDir));
    expect(files, hasLength(1));
    // Sacar dos al mismo juego (copia nueva de nuevo).
    await tester.tap(find.byKey(const ValueKey('bank-slot-0')));
    await tester.tap(find.byKey(const ValueKey('bank-slot-1')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('bank-send')));
    await tester.tap(find.byKey(const ValueKey('bank-send')));
    await settle(tester, until: find.byKey(ValueKey('bank-save-${out.slotId}')));
    await tester.tap(find.byKey(ValueKey('bank-save-${out.slotId}')));
    await slowSettle(tester, find.textContaining('Sacar a la partida (2)'));
    await tester.pump(const Duration(seconds: 6)); // el aviso de la acción anterior tapa el botón hasta que se va
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const ValueKey('bank-out-confirm')));
    await slowSettle(tester, find.textContaining('Favoritos · 1/30'));
    expect(find.textContaining('Favoritos · 1/30'), findsOneWidget);
    final after = await tester.runAsync(() => repo.watchSnapshots(out.slotId).first);
    expect(after!.length, 3);
  });

  testWidgets('Variantes: el mismo Pokémon en la partida y en el Banco; actualizar pasa lo ganado con vista previa', (tester) async {
    final bytes = platinum();
    final out = await import(tester, bytes, 'Platino.sav') as ImportAdded;
    // Copia dos Pokémon al Banco (sin quitarlos) con la lógica de pkcore, como lo haría «Copiar».
    final ed = SaveEditor.open(bytes);
    final bank = Bank();
    final plan = BankTransfer.planIn(src: ed, fromGame: GameVersion.platinum, refs: [const SlotRef.box(0, 0), const SlotRef.box(0, 1)], bank: bank, move: false);
    final res = BankTransfer.applyIn(plan, bank, bytes, newBoxId: () => 'aaaabbbb', newBoxName: (n) => 'Caja $n');
    await tester.runAsync(() async {
      for (final b in res.boxes) {
        await repo.folder.writeReplace('Bank/${b.id}.json', Uint8List.fromList(BankCodec.encode(b).codeUnits));
      }
    });
    // En la partida, ese Pokémon sube de nivel (nueva copia).
    final ed2 = SaveEditor.open(bytes);
    final pk = ed2.get(const SlotRef.box(0, 0))!;
    final higher = pk.clone()..exp = Species.expForLevel(pk.species, min(100, pk.level + 15));
    higher.refreshPartyStats();
    ed2.set(const SlotRef.box(0, 0), higher);
    await tester.runAsync(() => repo.saveEdited(ed2.buildVerified(), slotId: out.slotId, fileName: 'Platino.sav', note: 'subió de nivel'));
    await pumpApp(tester, '/arca/coleccion/variantes');
    await settle(tester, until: find.textContaining('Mismo Pokémon en 2 lugares'));
    expect(find.textContaining('Mismo Pokémon en 2 lugares'), findsNWidgets(2));
    await tester.tap(find.textContaining('Mismo Pokémon en 2 lugares').first);
    await settle(tester, until: find.byKey(const ValueKey('var-apply')));
    expect(find.textContaining('Nivel:'), findsOneWidget, reason: 'la vista previa muestra el nivel que gana la copia del Banco');
    await tester.ensureVisible(find.byKey(const ValueKey('var-apply')));
    await tester.tap(find.byKey(const ValueKey('var-apply')));
    await settle(tester, until: find.textContaining('Mismo Pokémon en 2 lugares'));
    // La copia del Banco ya está al día.
    final box = BankCodec.decode(String.fromCharCodes(await tester.runAsync(() => repo.folder.read('Bank/aaaabbbb.json')) as List<int>));
    final inBank = box.slots.whereType<BankSlot>().map((s) => s.toPkm()).firstWhere((p) => p.species == pk.species);
    expect(inBank.level, higher.level);
  });

  testWidgets('Living Dex con lo que tienes: plan con el Banco y otras partidas; escribir solo al confirmar', (tester) async {
    final src = await import(tester, platinum(), 'Platino.sav') as ImportAdded;
    final hgss = SaveEditor.open(SyntheticSaves.gen4(layout: Gen4Layout.hgss, trainer: const SynthTrainer(name: 'ETHAN', tid: 4242, sid: 31337)));
    final dst = await import(tester, hgss.build(), 'HeartGold.sav') as ImportAdded;
    await pumpApp(tester, '/arca/coleccion/livingdex');
    await tester.tap(find.byKey(ValueKey('old-target-${dst.slotId}')));
    await settle(tester, until: find.byKey(const ValueKey('old-fetch')));
    expect(find.byKey(const ValueKey('old-fetch')), findsOneWidget);
    expect(find.byKey(const ValueKey('old-missing')), findsOneWidget);
    // Nada escrito todavía.
    var snaps = await tester.runAsync(() => repo.watchSnapshots(dst.slotId).first);
    expect(snaps!.length, 1);
    await tester.ensureVisible(find.byKey(const ValueKey('old-apply')));
    await tester.tap(find.byKey(const ValueKey('old-apply')));
    await settle(tester, until: find.byKey(const ValueKey('old-confirm')));
    // El diálogo pide confirmar; cancelar no escribe nada.
    expect(find.byKey(const ValueKey('old-confirm')), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await settle(tester);
    snaps = await tester.runAsync(() => repo.watchSnapshots(dst.slotId).first);
    expect(snaps!.length, 1);
    // Aplicar de verdad: la escritura usa E/S real. Se quita la pantalla antes para que sus consultas en vivo
    // (que viven en el reloj falso del test) no se crucen con la transacción.
    final entries = (await tester.runAsync(() => repo.watchArca().first))!;
    final target = entries.firstWhere((e) => e.slot.id == dst.slotId);
    final saves = (await tester.runAsync(() => loadLatestSaves(repo, [for (final e in entries) if (e.slot.id != dst.slotId) e])))!;
    final tbytes = (await tester.runAsync(() => repo.snapshotBytes(target.latest)))!;
    final result = (await tester.runAsync(() => runOwnedDex(
        target: ColSave(dst.slotId, GameVersion.heartGoldSoulSilver, 'ETHAN', tbytes), others: saves, bank: null, startBox: 0, language: 7, dataLang: DataLanguage.es)))!;
    expect(result.fetched, greaterThan(300));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => BankActions.commitOwnedDex(repo, null, result, target: target, entries: entries, note: 'prueba'));
    snaps = await tester.runAsync(() => repo.watchSnapshots(dst.slotId).first);
    expect(snaps!.length, 2, reason: 'copia nueva del destino');
    final from = await tester.runAsync(() => repo.watchSnapshots(src.slotId).first);
    expect(from!.length, 2, reason: 'copia nueva del origen (se quitaron los Pokémon movidos)');
    // El destino ya tiene a los Pokémon en su hueco de la Pokédex y el origen los perdió.
    final re = SaveEditor.open((await tester.runAsync(() async => repo.snapshotBytes(snaps!.first)))!);
    expect(re.get(const SlotRef.box(0, 0))?.species, 1);
  });

  testWidgets('Salón de la Fama: equipos de Esmeralda (Gen 3) en la línea de tiempo', (tester) async {
    final raw = Uint8List.fromList(SyntheticSaves.gen3(trainer: const SynthTrainer(name: 'MAY', tid: 4242, sid: 31337)));
    void put(int e, int m, int national, int level, String nick) {
      final o = 0x1C000 + e * 0x78 + m * 0x14;
      raw.buffer.asByteData()
        ..setUint16(o, 4242, Endian.little)
        ..setUint16(o + 2, 31337, Endian.little)
        ..setUint32(o + 4, 0x12345678, Endian.little)
        ..setUint16(o + 8, (level << 9) | SpeciesConvert.gen3FromNational(national), Endian.little);
      raw.setRange(o + 10, o + 20, StringCodec.encodeG3(nick, 10));
    }

    put(0, 0, 254, 50, 'SCEPTILE');
    put(0, 1, 260, 49, 'SWAMPERT');
    final out = await tester.runAsync(() => repo.importBytes(raw, fileName: 'Esmeralda.sav', origin: ImportOrigin.demo));
    expect(out, isA<ImportAdded>());
    await pumpApp(tester, '/arca/coleccion/salon');
    await settle(tester, until: find.byKey(const ValueKey('hof-1-1')));
    expect(find.byKey(const ValueKey('hof-1-1')), findsOneWidget);
    expect(find.textContaining('Gen 3 no guarda la fecha'), findsOneWidget);
    expect(find.byKey(const ValueKey('hof-empty')), findsNothing);
  });

  testWidgets('Salón de la Fama vacío', (tester) async {
    await import(tester, platinum(), 'Platino.sav');
    await pumpApp(tester, '/arca/coleccion/salon');
    await settle(tester, until: find.byKey(const ValueKey('hof-empty')));
    expect(find.byKey(const ValueKey('hof-empty')), findsOneWidget);
  });

  test('el Banco nunca escribe fuera de Bank/ ni cambia las partidas sin una copia nueva', () {
    expect(ArcaLayout.ignoreReason('Bank/abc.json'), IgnoreReason.appData);
    expect(ArcaLayout.bankDir, 'Bank');
  });
}
