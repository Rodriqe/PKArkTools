// Pulido de la navegación (2.8): los iconos nunca se sustituyen por letras, los ya precargados se pintan en el primer
// fotograma y la Dex no enseña una rueda de carga con la pantalla vacía.
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/app.dart';
import 'package:pkarktools/data/sprites/sprite_cache.dart';
import 'package:pkarktools/data/sprites/sprites.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/memory_folder_fs.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/providers.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/common/species_avatar.dart';
import 'package:pkarktools/ui/common/sprite_image.dart';
import 'package:pkcore/pkcore.dart';

import 'arca_folder_test.dart' show memoryDb;

final _png = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, //
  0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x44, 0x41,
  0x54, 0x78, 0x9C, 0x63, 0xF8, 0xCF, 0xC0, 0xF0, 0x1F, 0x00, 0x05, 0x00, 0x01, 0xFF, 0x89, 0x99, 0x3D, 0x1D, 0x00, 0x00,
  0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

Widget _app(Widget child) => MaterialApp(
      theme: AppTheme.dark(),
      locale: const Locale('es'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  testWidgets('sin icono el avatar muestra la tesela vacía: ni iniciales ni letras', (t) async {
    // La caché global de los tests está desactivada: el icono no estará nunca.
    await t.pumpWidget(_app(const SpeciesAvatar(species: 25, size: 56)));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.descendant(of: find.byType(SpeciesAvatar), matching: find.byType(Text)), findsNothing);
    expect(find.byType(RichText), findsNothing);
  });

  testWidgets('un icono precargado se pinta en el primer fotograma y uno que llega tarde aparece con fundido', (t) async {
    final prev = SpriteCache.instance;
    SpriteCache.instance = SpriteCache(strictSizes: false, directory: () async => null, fetcher: (u) async => _png);
    addTearDown(() => SpriteCache.instance = prev);
    final warm = Sprites.pokemon(25)!;
    final cold = Sprites.pokemon(26)!;
    await t.runAsync(() => SpriteImage.precache([warm]));

    await t.pumpWidget(_app(Column(mainAxisSize: MainAxisSize.min, children: [
      SpriteImage(key: const ValueKey('warm'), sprite: warm, size: 40, fallback: const Text('Pi')),
      SpriteImage(key: const ValueKey('cold'), sprite: cold, size: 40, fallback: const Text('Ra')),
    ])));
    // Sin esperar nada más: el precargado ya está pintado; el otro todavía no.
    expect(find.text('Pi'), findsNothing);
    expect(find.text('Ra'), findsOneWidget);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await t.pump();
    expect(find.text('Ra'), findsNothing);
    // El que llega tarde entra con un fundido (opacidad creciente), no de golpe.
    final fade = find.descendant(of: find.byKey(const ValueKey('cold')), matching: find.byType(Opacity));
    expect(fade, findsOneWidget);
    expect(t.widget<Opacity>(fade).opacity, lessThan(1));
    await t.pump(const Duration(milliseconds: 400));
    expect(t.widget<Opacity>(fade).opacity, 1);
  });

  testWidgets('la Dex mientras se calcula muestra un esqueleto, no una rueda de carga vacía', (t) async {
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    t.platformDispatcher.localesTestValue = [const Locale('es')];
    addTearDown(t.platformDispatcher.clearLocalesTestValue);
    final never = Completer<GlobalDex>();
    final repo = ArcaRepository(memoryDb(), ArcaFolder(MemoryFolderFs()));
    await t.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [arcaRepositoryProvider.overrideWithValue(repo), globalDexProvider.overrideWith((ref) => never.future)],
      child: const PKArkToolsApp(initialLocation: '/dex'),
    ));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Dex'), findsWidgets); // el título ya está
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });
}
