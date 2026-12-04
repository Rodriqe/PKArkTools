import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/data/update/champions_meta.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/competitive/build_editor.dart';
import 'package:pkarktools/ui/competitive/suggested_sets.dart';
import 'package:pkcore/pkcore.dart';

/// La habilidad de la Mega se ve: en el editor («✦ Al megaevolucionar: …» con
/// su descripción) y compacta («Base → Mega (Mega)») en la lista del equipo.
Widget _app(String lang, Widget home) => ProviderScope(
  child: MaterialApp(
    theme: AppTheme.dark(),
    locale: Locale(lang),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: home)),
  ),
);

String _text(WidgetTester t, String key) => (t.widget(find.byKey(ValueKey(key))) as Text).data!;

void main() {
  for (final size in [const Size(320, 640), const Size(1280, 800)]) {
    for (final lang in ['es', 'en']) {
      final dl = lang == 'es' ? DataLanguage.es : DataLanguage.en;
      final tag = '${size.width.toInt()} $lang';

      testWidgets('editor: la Mega elegida enseña su habilidad ($tag)', (t) async {
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final b = ChampionsBuild(speciesId: 'salamence', ability: 'intimidate', moves: ['dragondance']);
        await t.pumpWidget(_app(lang, ChampionsBuildEditor(build: b, onChanged: () {}, keyPrefix: 'm')));
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('mega-ability')), findsNothing);
        await t.tap(find.byKey(const ValueKey('m-mega-salamencemega')));
        await t.pumpAndSettle();
        final l10n = await AppLocalizations.delegate.load(Locale(lang));
        expect(_text(t, 'mega-ability'), l10n.compMegaAbility(ChampionsDex.abilityName('aerilate', dl)));
        expect(_text(t, 'mega-ability'), startsWith('✦ '));
        expect(_text(t, 'mega-ability-desc'), ChampionsDex.abilityDesc('aerilate', dl));
        // La habilidad normal sigue siendo la elegida.
        expect(b.ability, 'intimidate');
        expect(find.byKey(const ValueKey('m-ability-desc')), findsOneWidget);
        await t.tap(find.byKey(const ValueKey('m-mega-none')));
        await t.pumpAndSettle();
        // Sigue con la megapiedra puesta: la línea se queda.
        expect(b.item, 'salamencite');
        expect(find.byKey(const ValueKey('mega-ability')), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('editor: Mega X o Y, la elegida ($tag)', (t) async {
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final b = ChampionsBuild(speciesId: 'charizard', ability: 'blaze', moves: ['flamethrower']);
        await t.pumpWidget(_app(lang, ChampionsBuildEditor(build: b, onChanged: () {}, keyPrefix: 'm')));
        await t.pumpAndSettle();
        final l10n = await AppLocalizations.delegate.load(Locale(lang));
        for (final (id, ab) in [('charizardmegax', 'toughclaws'), ('charizardmegay', 'drought')]) {
          await t.tap(find.byKey(ValueKey('m-mega-$id')));
          await t.pumpAndSettle();
          expect(_text(t, 'mega-ability'), l10n.compMegaAbility(ChampionsDex.abilityName(ab, dl)));
          expect(_text(t, 'mega-ability-desc'), ChampionsDex.abilityDesc(ab, dl));
        }
        expect(t.takeException(), isNull);
      });

      testWidgets('lista del equipo: «Base → Mega (Mega)» sin desbordar ($tag)', (t) async {
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final b = ChampionsBuild(
          speciesId: 'salamence',
          megaId: 'salamencemega',
          ability: 'intimidate',
          item: 'salamencite',
          moves: ['hypervoice', 'dragondance', 'protect', 'earthquake'],
        );
        await t.pumpWidget(_app(lang, SizedBox(width: size.width < 400 ? 150 : 300, child: MemberGearSummary(b))));
        await t.pumpAndSettle();
        final l10n = await AppLocalizations.delegate.load(Locale(lang));
        expect(
          _text(t, 'member-ability'),
          l10n.compAbilityToMega(ChampionsDex.abilityName('intimidate', dl), ChampionsDex.abilityName('aerilate', dl)),
        );
        expect(_text(t, 'member-ability'), endsWith(' (Mega)'));
        // Sin Mega, solo la habilidad normal.
        final plain = ChampionsBuild(speciesId: 'salamence', ability: 'intimidate', item: 'choicescarf');
        await t.pumpWidget(_app(lang, MemberGearSummary(plain)));
        await t.pumpAndSettle();
        expect(_text(t, 'member-ability'), ChampionsDex.abilityName('intimidate', dl));
        expect(t.takeException(), isNull);
      });
    }
  }

  testWidgets('tooltip del set sugerido y sets del Top usan «Base → Mega (Mega)»', (t) async {
    late BuildContext ctx;
    await t.pumpWidget(_app('en', Builder(builder: (c) { ctx = c; return const SizedBox(); })));
    const set = SuggestedSet(item: 'Salamencite', ability: 'Intimidate', nature: 'Jolly', moves: ['Hyper Voice']);
    final sal = ChampionsDex.species('salamence');
    expect(setDetail(ctx, set, species: sal), contains('Intimidate → Aerilate (Mega)'));
    expect(setDetail(ctx, set), isNot(contains('Mega')));
    const top = MetaSet(species: 'Salamence', item: 'Salamencite', ability: 'Intimidate');
    expect(top.mega?.id, 'salamencemega');
    expect(const MetaSet(species: 'Salamence', item: 'Choice Scarf').mega, isNull);
  });
}
