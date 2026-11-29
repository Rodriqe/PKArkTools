import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/common/shadow_mark.dart';
import 'package:pkarktools/ui/common/species_avatar.dart';

/// Insignias de evento / oscuro / variocolor en un hueco: mismo tamaño, esquinas
/// distintas, dentro del avatar y sin solaparse (temas claro y oscuro, 64 y 52 dp).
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
                SpeciesAvatar(species: 25, shiny: shiny, size: avatar),
                SlotMarkBadges(avatar: avatar, shadow: shadow, event: event),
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
          for (final b in all) {
            expect(av.contains(b.topLeft) && av.contains(b.bottomRight - const Offset(.01, .01)), isTrue, reason: 'badge inside avatar');
            expect(b.width, closeTo(avatar * 0.36, 0.01));
            expect(b.height, b.width);
          }
          for (var i = 0; i < all.length; i++) {
            for (var j = i + 1; j < all.length; j++) {
              expect(all[i].overlaps(all[j]), isFalse, reason: 'badges overlap');
            }
          }
          if (event != null) {
            expect(event.right, av.right);
            expect(event.top, av.top);
          }
          if (shadow != null) {
            expect(shadow.right, av.right);
            expect(shadow.bottom, av.bottom);
          }
          if (shiny != null) {
            expect(shiny.left, av.left);
            expect(shiny.top, av.top);
          }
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
