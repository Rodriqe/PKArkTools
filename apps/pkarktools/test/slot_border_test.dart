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

/// Borde de huecos de evento / oscuro: va sobre la tesela de color (mismo rect y radio),
/// 2 dp + brillo exterior; el hueco no tiene fondo ni marco propio y mide lo mismo que uno normal.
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
      // Sin aura interior ni marco extra: el hueco vuelve a ser transparente y sin borde propio.
      expect(find.byKey(const ValueKey('event-aura')), findsNothing);
      expect(find.byKey(const ValueKey('shadow-aura')), findsNothing);
      for (final i in [0, 1, 2, 3, 4]) {
        final m = t.widget<Material>(find.descendant(of: slots.at(i), matching: find.byType(Material)).first);
        expect(m.color, Colors.transparent, reason: 'no raised background $i');
        expect((m.shape! as RoundedRectangleBorder).side, BorderSide.none, reason: 'no outer frame $i');
      }
      // Borde y brillo solo en los marcados, sobre la tesela de color: mismo rect que el avatar.
      expect(find.byKey(const ValueKey('mark-glow')), findsNWidgets(3));
      expect(find.byKey(const ValueKey('mark-outline')), findsNWidgets(3));
      for (final (i, color) in [(0, EventMark.color), (1, EventMark.color), (3, ShadowMark.color)]) {
        final av = find.descendant(of: slots.at(i), matching: find.byType(SpeciesAvatar));
        final outline = find.descendant(of: av, matching: find.byKey(const ValueKey('mark-outline')));
        final glow = find.descendant(of: av, matching: find.byKey(const ValueKey('mark-glow')));
        expect(t.getRect(outline), t.getRect(av), reason: 'outline rect == card rect $i');
        expect(t.getRect(glow), t.getRect(av), reason: 'glow rect == card rect $i');
        expect(t.widget<SpeciesAvatar>(av).mark, color(t.element(slots.at(i))));
      }
      for (final i in [2, 4]) {
        expect(t.widget<SpeciesAvatar>(find.descendant(of: slots.at(i), matching: find.byType(SpeciesAvatar))).mark, isNull);
      }
      // Insignias con el centro en la esquina de la tesela, enteras dentro de la celda del
      // hueco y sin tapar el número de nivel.
      for (final i in [0, 1, 2, 3]) {
        final cell = t.getRect(slots.at(i));
        final card = t.getRect(find.descendant(of: slots.at(i), matching: find.byType(SpeciesAvatar)));
        final level = t.getRect(find.descendant(of: slots.at(i), matching: find.text('5')));
        final k = SlotMarkBadges.cornerOf(card.width);
        for (final (key, corner) in [
          ('shiny-badge', card.topLeft + Offset(k, k)),
          ('event-mark', card.topRight + Offset(-k, k)),
          ('shadow-mark', card.bottomRight + Offset(-k, -k)),
        ]) {
          final f = find.descendant(of: slots.at(i), matching: find.byKey(ValueKey(key)));
          if (f.evaluate().isEmpty) continue;
          final b = t.getRect(f);
          expect((b.center - corner).distance, lessThan(0.01), reason: '$key centred on the card corner ($i)');
          expect(cell.inflate(0.01).contains(b.topLeft) && cell.inflate(0.01).contains(b.bottomRight), isTrue, reason: '$key inside the cell ($i)');
          expect(b.overlaps(level), isFalse, reason: '$key over the level ($i)');
        }
      }
      expect(find.descendant(of: slots.at(0), matching: find.byKey(const ValueKey('shiny-badge'))), findsNothing);
      expect(find.descendant(of: slots.at(1), matching: find.byKey(const ValueKey('shiny-badge'))), findsOneWidget);
      expect(find.descendant(of: slots.at(2), matching: find.byKey(const ValueKey('shiny-badge'))), findsOneWidget);
      expect(find.byKey(const ValueKey('event-mark')), findsNWidgets(2));
      expect(find.byKey(const ValueKey('shadow-mark')), findsOneWidget);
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
        io.File('$dir/final-$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    });
  }
}
