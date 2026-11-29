import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/common/shadow_mark.dart';
import 'package:pkarktools/ui/common/species_avatar.dart';

/// Insignias de evento / oscuro / variocolor en un hueco: mismo tamaño, con el centro
/// en su esquina de la tesela (variocolor arriba-izq., evento arriba-der., oscuro
/// abajo-der.), enteras dentro de la zona de insignias y sin solaparse.
void main() {
  Widget app(ThemeData theme, double avatar, {bool shiny = false, bool shadow = false, String? event}) => ProviderScope(
        child: MaterialApp(
          theme: theme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
                SpeciesAvatar(species: 25, shiny: shiny, size: avatar, shinyBadge: false),
                SlotMarkBadges(avatar: avatar, shiny: shiny, shadow: shadow, event: event),
              ]),
            ),
          ),
        ),
      );

  final cases = <String, ({bool shiny, bool shadow, String? event})>{
    'normal': (shiny: false, shadow: false, event: null),
    'event': (shiny: false, shadow: false, event: 'Card'),
    'event+shiny': (shiny: true, shadow: false, event: 'Card'),
    'shadow': (shiny: false, shadow: true, event: null),
    'shadow+shiny': (shiny: true, shadow: true, event: null),
    'event+shadow+shiny': (shiny: true, shadow: true, event: 'Card'),
  };

  for (final (themeName, theme) in [('light', AppTheme.light()), ('dark', AppTheme.dark())]) {
    for (final avatar in [55.0, 52.0, 44.0]) {
      for (final e in cases.entries) {
        testWidgets('${e.key} / $themeName / $avatar', (t) async {
          await t.pumpWidget(app(theme, avatar, shiny: e.value.shiny, shadow: e.value.shadow, event: e.value.event));
          final av = t.getRect(find.byType(SpeciesAvatar));
          Rect? r(String k) => find.byKey(ValueKey(k)).evaluate().isEmpty ? null : t.getRect(find.byKey(ValueKey(k)));
          final shiny = r('shiny-badge'), event = r('event-mark'), shadow = r('shadow-mark');
          expect(shiny != null, e.value.shiny);
          expect(event != null, e.value.event != null);
          expect(shadow != null, e.value.shadow);
          final all = [?shiny, ?event, ?shadow];
          final zone = t.getRect(find.byType(SlotMarkBadges));
          expect(zone.center, av.center);
          expect(zone.width, closeTo(SlotMarkBadges.extentOf(avatar), 0.01));
          for (final b in all) {
            expect(zone.inflate(0.01).contains(b.topLeft) && zone.inflate(0.01).contains(b.bottomRight), isTrue, reason: 'badge inside zone');
            expect(b.width, closeTo(avatar * 0.36, 0.01));
            expect(b.height, b.width);
          }
          for (var i = 0; i < all.length; i++) {
            for (var j = i + 1; j < all.length; j++) {
              expect(all[i].overlaps(all[j]), isFalse, reason: 'badges overlap');
            }
          }
          // Centro de cada insignia sobre la esquina redondeada de la tesela (punto del arco a 45°).
          final k = SlotMarkBadges.cornerOf(avatar);
          if (shiny != null) expect((shiny.center - (av.topLeft + Offset(k, k))).distance, lessThan(0.01));
          if (event != null) expect((event.center - (av.topRight + Offset(-k, k))).distance, lessThan(0.01));
          if (shadow != null) expect((shadow.center - (av.bottomRight + Offset(-k, -k))).distance, lessThan(0.01));
          // Media insignia (o más) queda fuera de la tesela: el centro está sobre su arista redondeada.
          final rad = avatar * 0.3;
          for (final (b, c) in [(shiny, av.topLeft + Offset(rad, rad)), (event, av.topRight + Offset(-rad, rad)), (shadow, av.bottomRight + Offset(-rad, -rad))]) {
            if (b != null) expect(((b.center - c).distance - rad).abs(), lessThan(0.01), reason: 'centre on the rounded corner');
          }
          // La tesela no lleva la insignia propia de variocolor (la pone SlotMarkBadges).
          expect(find.descendant(of: find.byType(SpeciesAvatar), matching: find.byKey(const ValueKey('shiny-badge'))), findsNothing);
        });
      }
    }
  }

  testWidgets('shadow wins the halo colour over event', (t) async {
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      home: Builder(builder: (c) {
        expect(slotMarkColor(c, shadow: true, event: true), ShadowMark.color(c));
        expect(slotMarkColor(c, shadow: false, event: false), isNull);
        return const SizedBox();
      }),
    ));
  });
}
