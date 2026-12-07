import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/app.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/db/arca_database.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/folder_fs.dart';
import 'package:pkarktools/editing/draft.dart';
import 'package:pkarktools/providers.dart';
import 'package:pkarktools/ui/detail/pokemon_views.dart';
import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'arca_screen_test.dart' show settle;

/// Interfaz de la 2.5: selección múltiple, medallas, atajos de mochila, marcas de
/// Pokédex y evolución por intercambio, con una partida de Esmeralda de ejemplo.
void main() {
  late ArcaDatabase db;
  late Directory tmp;
  late ArcaRepository repo;

  setUp(() async {
    db = ArcaDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    tmp = await Directory.systemTemp.createTemp('v25_ui_test');
    repo = ArcaRepository(db, ArcaFolder(IoFolderFs(tmp)));
  });

  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  Future<int> importSave(WidgetTester tester) async {
    final out = await tester.runAsync(
      () => repo.importBytes(
        SyntheticSaves.gen3(
          trainer: const SynthTrainer(name: 'MAY'),
          party: const [SynthMon(25, level: 30)],
          boxes: {
            0: const [SynthMon(150, level: 70), SynthMon(64, level: 20), SynthMon(1, level: 5), SynthMon(4, level: 9), SynthMon(75, level: 30)],
          },
        ),
        fileName: 'Esmeralda.sav',
        origin: ImportOrigin.demo,
      ),
    );
    return (out! as ImportAdded).snapshotId;
  }

  Future<ProviderContainer> open(WidgetTester tester, {Size size = const Size(1400, 2600)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.localesTestValue = const [Locale('es')];
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(ProviderScope(overrides: [arcaRepositoryProvider.overrideWithValue(repo)], child: const PKArkToolsApp()));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
    await settle(tester);
    await tester.tap(find.text('MAY'));
    await settle(tester, until: find.byKey(const ValueKey('tool-showdown-import')));
    return ProviderScope.containerOf(tester.element(find.byKey(const ValueKey('tool-sort'))));
  }

  SaveEditor editorOf(ProviderContainer c, int id) => c.read(draftProvider(id)).editor!;

  Finder slot(int i) => find.byType(BoxSlot).at(i);

  testWidgets('selección múltiple: pulsación larga, tocar, duplicar, liberar y deshacer', (tester) async {
    final id = await importSave(tester);
    final c = await open(tester);
    expect(find.byKey(const ValueKey('sel-count')), findsNothing, reason: 'sin selección no hay barra');

    await tester.longPress(slot(0));
    await tester.pump();
    expect(find.byKey(const ValueKey('sel-count')), findsOneWidget);
    expect(find.text('1 seleccionado'), findsOneWidget);
    await tester.tap(slot(1));
    await tester.pump();
    expect(find.text('2 seleccionados'), findsOneWidget);
    // Tocar uno ya elegido lo quita.
    await tester.tap(slot(1));
    await tester.pump();
    expect(find.text('1 seleccionado'), findsOneWidget);
    await tester.tap(slot(1));
    await tester.tap(slot(2));
    await tester.pump();
    expect(find.text('3 seleccionados'), findsOneWidget);

    // Duplicar: tres copias nuevas en los primeros huecos libres.
    await tester.tap(find.byKey(const ValueKey('sel-duplicate')));
    await tester.pump();
    var e = editorOf(c, id);
    final boxed = [for (var s = 0; s < e.boxSlotCount; s++) e.get(SlotRef.box(0, s))?.species];
    expect(boxed.where((s) => s == 150).length, 2);
    expect(boxed.where((s) => s == 64).length, 2);
    expect(find.byKey(const ValueKey('sel-count')), findsNothing, reason: 'la selección se vacía al terminar');
    expect(c.read(draftProvider(id)).dirty, isTrue);

    // Liberar: confirma y se puede deshacer.
    await tester.longPress(slot(0));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('sel-release')));
    await settle(tester);
    expect(find.text('¿Liberar 1 Pokémon?'), findsOneWidget);
    await tester.tap(find.text('Liberar').last);
    await settle(tester);
    e = editorOf(c, id);
    expect(e.get(const SlotRef.box(0, 0)), isNull);
    c.read(draftProvider(id).notifier).undo();
    await tester.pump();
    expect(editorOf(c, id).get(const SlotRef.box(0, 0))!.species, 150);
  });

  testWidgets('escritorio: Mayús + clic elige y la ✕ cancela la selección', (tester) async {
    await importSave(tester);
    await open(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tap(slot(2));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(find.text('1 seleccionado'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sel-clear')));
    await tester.pump();
    expect(find.byKey(const ValueKey('sel-count')), findsNothing);
  });

  testWidgets('seleccionados: mover a caja y evolucionar los que puedan', (tester) async {
    final id = await importSave(tester);
    final c = await open(tester);
    // Kadabra (caja 1, hueco 2) y Graveler (hueco 5) evolucionan por intercambio; Mewtwo no.
    await tester.longPress(slot(0));
    await tester.tap(slot(1));
    await tester.tap(slot(4));
    await tester.pump();
    expect(find.byKey(const ValueKey('sel-evolve')), findsOneWidget);
    expect(find.text('Evolucionar los que puedan (2)'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sel-evolve')));
    await tester.pump();
    var e = editorOf(c, id);
    expect(e.get(const SlotRef.box(0, 1))!.species, 65);
    expect(e.get(const SlotRef.box(0, 4))!.species, 76);
    expect(e.get(const SlotRef.box(0, 0))!.species, 150);

    await tester.longPress(slot(2));
    await tester.tap(slot(3));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('sel-move')));
    await settle(tester, until: find.byKey(const ValueKey('move-box-2')));
    await tester.tap(find.byKey(const ValueKey('move-box-2')));
    await settle(tester);
    e = editorOf(c, id);
    expect({for (var s = 0; s < 2; s++) e.get(SlotRef.box(2, s))?.species}, {1, 4});
    expect(e.get(const SlotRef.box(0, 2)), isNull);
  });

  testWidgets('medallas y Pokédex en la pestaña Entrenador', (tester) async {
    final id = await importSave(tester);
    final c = await open(tester);
    await tester.tap(find.text('Entrenador'));
    await settle(tester, until: find.byKey(const ValueKey('hoenn-stone')));
    expect(find.text('MEDALLAS DE HOENN · 0/8'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('hoenn-stone')));
    await tester.tap(find.byKey(const ValueKey('hoenn-stone')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('hoenn-rain')));
    await tester.pump();
    expect(find.text('MEDALLAS DE HOENN · 2/8'), findsOneWidget);
    var b = editorOf(c, id).badges!.group(BadgeRegion.hoenn)!;
    expect(b.states, [true, false, false, false, false, false, false, true]);
    await tester.ensureVisible(find.byKey(const ValueKey('badges-hoenn-all')));
    await tester.tap(find.byKey(const ValueKey('badges-hoenn-all')));
    await tester.pump();
    b = editorOf(c, id).badges!.group(BadgeRegion.hoenn)!;
    expect(b.count, 8);

    // Pokédex: marcar todo como visto (con confirmación).
    final dex = editorOf(c, id).pokedex!;
    expect(dex.counts.seen, isNot(dex.species.length));
    await tester.ensureVisible(find.byKey(const ValueKey('dex-mark-seen')));
    await tester.tap(find.byKey(const ValueKey('dex-mark-seen')));
    await settle(tester);
    await tester.tap(find.text('Marcar todo como visto').last);
    await settle(tester);
    final d2 = editorOf(c, id).pokedex!;
    expect(d2.counts.seen, d2.species.length);
    expect(d2.counts.caught, lessThan(d2.species.length));
  });

  testWidgets('mochila: rellenar bolsillo y kit de curación', (tester) async {
    final id = await importSave(tester);
    final c = await open(tester);
    await tester.tap(find.text('Inventario'));
    await settle(tester, until: find.byKey(const ValueKey('bag-fill')));
    expect(find.byKey(const ValueKey('bag-preset-allTms')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('bag-preset-healingKit')));
    await tester.pump();
    await tester.tap(find.text('Aplicar cambios').first);
    await settle(tester);
    var items = editorOf(c, id).readInventory()!.firstWhere((p) => p.type == 'Items').items;
    final potion = items.where((x) => GameStrings.itemFor(x.item, GameVersion.emerald, DataLanguage.en) == 'Potion').single;
    expect(potion.count, 99);
    // Rellenar: sube al máximo lo que hay (y no añade nada).
    await tester.tap(find.byKey(const ValueKey('bag-fill')));
    await tester.pump();
    await tester.tap(find.text('Aplicar cambios').first);
    await settle(tester);
    items = editorOf(c, id).readInventory()!.firstWhere((p) => p.type == 'Items').items;
    expect(items.every((x) => x.count == 99), isTrue);
  });

  testWidgets('evolución por intercambio: pantalla con lista y botón', (tester) async {
    final id = await importSave(tester);
    final c = await open(tester);
    await tester.tap(find.byKey(const ValueKey('tool-trade-evolution')));
    await settle(tester, until: find.text('Otros que pueden evolucionar'));
    expect(find.text('OTROS QUE PUEDEN EVOLUCIONAR'), findsOneWidget);
    expect(find.byKey(const ValueKey('evo-other-caja 1[1]')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('evo-other-go-caja 1[1]')));
    await tester.pump();
    expect(editorOf(c, id).get(const SlotRef.box(0, 1))!.species, 65);
    expect(find.byKey(const ValueKey('evo-other-caja 1[1]')), findsNothing, reason: 'ya no puede evolucionar');
  });
}
