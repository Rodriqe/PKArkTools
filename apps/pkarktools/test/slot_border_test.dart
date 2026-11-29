import 'dart:io' as io;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/common/event_mark.dart';
import 'package:pkarktools/ui/common/shadow_mark.dart';
import 'package:pkarktools/ui/common/species_avatar.dart';
import 'package:pkarktools/ui/detail/pokemon_views.dart';
import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

/// Borde de huecos de evento / oscuro: el hueco conserva tamaño y contenido
/// (sin banda interior ni encogimiento); borde sólido de 2 dp en la arista + brillo exterior.
/// Con `SLOT_SHOT=<dir>` guarda PNG de una fila de huecos (claro y oscuro).
/// Carga las fuentes reales de la app y MaterialIcons (si no, el texto y los iconos salen como cuadrados).
Future<void> _loadFonts() async {
  Future<void> load(String family, Future<ByteData> Function() data) async {
    final l = FontLoader(family)..addFont(data());
    await l.load();
  }

  for (final (fam, file) in [
    ('Manrope', 'assets/fonts/Manrope.ttf'),
    ('Bricolage', 'assets/fonts/BricolageGrotesque.ttf'),
    ('NotoSansSymbols', 'assets/fonts/NotoSansSymbols-Subset.ttf'),
    ('NotoSansSymbols2', 'assets/fonts/NotoSansSymbols2-Subset.ttf'),
  ]) {
    await load(fam, () async => ByteData.sublistView(io.File(file).readAsBytesSync()));
  }
  final flutterBin = io.Process.runSync('which', ['flutter']).stdout.toString().trim();
  final sdk = io.File(flutterBin).resolveSymbolicLinksSync();
  final icons = io.File('${io.File(sdk).parent.path}/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  await load('MaterialIcons', () async => ByteData.sublistView(icons.readAsBytesSync()));
}

void main() {
  Pkm mon(bool shiny) => SyntheticSaves.synthPkm(PkFormat.pk3, SynthMon(25, shiny: shiny), const SynthTrainer(), 1, GameVersion.emerald);

  Widget row(ThemeData theme) {
    Widget slot(Pkm p, {bool shadow = false, String? event}) =>
        SizedBox(width: 72, height: 72, child: BoxSlot(p: p, hover: false, locked: false, warnings: 0, onTap: () {}, shadow: shadow, event: event));
    return ProviderScope(
      child: MaterialApp(
        theme: theme,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: RepaintBoundary(
              key: const Key('shot'),
              child: Container(
                color: theme.scaffoldBackgroundColor,
                padding: const EdgeInsets.all(20),
                child: Row(mainAxisSize: MainAxisSize.min, spacing: 14, children: [
                  slot(mon(false), event: 'Card'),
                  slot(mon(true), event: 'Card'),
                  slot(mon(true)),
                  slot(mon(false), shadow: true),
                  slot(mon(false)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  for (final (name, theme) in [('light', AppTheme.light()), ('dark', AppTheme.dark())]) {
    testWidgets('same tile size and avatar as a normal one / $name', (t) async {
      await t.pumpWidget(row(theme));
      final slots = find.byType(BoxSlot);
      expect(slots, findsNWidgets(5));
      final normal = t.getRect(slots.at(4));
      final normalAv = t.getRect(find.descendant(of: slots.at(4), matching: find.byType(SpeciesAvatar)));
      for (final i in [0, 1, 2, 3]) {
        expect((t.getSize(slots.at(i)) - normal.size as Offset).distance, lessThan(0.01), reason: 'tile $i');
        final av = t.getRect(find.descendant(of: slots.at(i), matching: find.byType(SpeciesAvatar)));
        expect((av.size - normalAv.size as Offset).distance, lessThan(0.01));
        expect(((av.topLeft - t.getTopLeft(slots.at(i))) - (normalAv.topLeft - normal.topLeft)).distance, lessThan(0.01), reason: 'avatar not shifted $i');
      }
      // Sin aura interior; borde de 2 dp con el color de la marca, brillo solo en marcados.
      expect(find.byKey(const ValueKey('event-aura')), findsNothing);
      expect(find.byKey(const ValueKey('shadow-aura')), findsNothing);
      expect(find.byKey(const ValueKey('mark-glow')), findsNWidgets(3));
      for (final (i, color) in [(0, EventMark.color), (1, EventMark.color), (3, ShadowMark.color)]) {
        final m = t.widget<Material>(find.descendant(of: slots.at(i), matching: find.byType(Material)).first);
        final side = (m.shape! as RoundedRectangleBorder).side;
        expect(side.width, 2);
        expect(side.color, color(t.element(slots.at(i))));
      }
      final plain = t.widget<Material>(find.descendant(of: slots.at(2), matching: find.byType(Material)).first);
      expect((plain.shape! as RoundedRectangleBorder).side, BorderSide.none);
    });

    testWidgets('PNG / $name', (t) async {
      final dir = io.Platform.environment['SLOT_SHOT'];
      if (dir == null) return;
      await t.runAsync(_loadFonts);
      await t.pumpWidget(row(theme));
      await t.pump(const Duration(milliseconds: 300));
      final b = t.renderObject<RenderRepaintBoundary>(find.byKey(const Key('shot')));
      await t.runAsync(() async {
        final img = await b.toImage(pixelRatio: 3);
        final png = await img.toByteData(format: ui.ImageByteFormat.png);
        io.File('$dir/boxrow-$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    });
  }
}
