import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pkcore/pkcore.dart';

import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../common/event_mark.dart';
import '../common/format.dart';
import '../common/shadow_mark.dart';
import '../dex/dex_text.dart';
import '../dex/dex_tile.dart';

/// Búsqueda global: un solo buscador sobre la copia más reciente de cada
/// partida del Arca (reutiliza el índice de la Dex; no toca los saves).
class GlobalSearchScreen extends ConsumerStatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  ConsumerState<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends ConsumerState<GlobalSearchScreen> {
  final _name = TextEditingController();
  final _lvMin = TextEditingController();
  final _lvMax = TextEditingController();
  SpecimenQuery _q = const SpecimenQuery();

  @override
  void dispose() {
    _name.dispose();
    _lvMin.dispose();
    _lvMax.dispose();
    super.dispose();
  }

  void _set(SpecimenQuery Function(SpecimenQuery) f) => setState(() => _q = f(_q));

  void _clear() {
    _name.clear();
    _lvMin.clear();
    _lvMax.clear();
    setState(() => _q = const SpecimenQuery());
  }

  @override
  Widget build(BuildContext context) {
    final dexAsync = ref.watch(globalDexProvider);
    final l10n = context.l10n;
    final tokens = context.tokens;
    final compact = MediaQuery.sizeOf(context).width < 720;
    final pad = compact ? 16.0 : 32.0;
    final dex = dexAsync.value;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go('/arca'),
        ),
        title: Text(l10n.gsTitle),
      ),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: dex == null
                ? (dexAsync.hasError ? Center(child: Text(l10n.loadError('${dexAsync.error}'))) : const Center(child: CircularProgressIndicator()))
                : _body(context, dex, pad, tokens),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, GlobalDex dex, double pad, ArcaTokens tokens) {
    final l10n = context.l10n;
    final lang = context.dexLang;
    final text = _name.text.trim();
    // Especies que cumplen el texto (nombre o número).
    final named = text.isEmpty ? null : dex.filter(DexFilter(query: text), lang: lang).toSet();
    final one = named != null && named.length == 1 ? named.first : null;
    final q = _q.copyWith(
      lang: lang,
      species: () => one,
      form: () => one == null ? null : _q.form,
      levelMin: () => int.tryParse(_lvMin.text.trim()),
      levelMax: () => int.tryParse(_lvMax.text.trim()),
    );
    var results = dex.search(q);
    if (named != null && one == null) results = [for (final r in results) if (named.contains(r.specimen.species)) r];

    final games = {for (final s in dex.sources) s.game}.toList()..sort((a, b) => a.index.compareTo(b.index));
    final ribbons = <RibbonInfo>[for (final k in dex.ribbonsInUse) ?Ribbons.info(k)]
      ..sort((a, b) => a.name(lang).compareTo(b.name(lang)));
    final items = dex.heldItemsInUse(lang).toList()..sort();

    Widget menu<T>(Key key, String label, T? value, List<(T?, String)> options, void Function(T?) on) {
      final selected = value != null;
      final current = options.firstWhere((o) => o.$1 == value, orElse: () => options.first).$2;
      return PopupMenuButton<int>(
        key: key,
        tooltip: label,
        onSelected: (i) => on(options[i].$1),
        itemBuilder: (context) => [for (final (i, (v, t)) in options.indexed) CheckedPopupMenuItem(value: i, checked: v == value, child: Text(t))],
        child: Chip(
          label: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 180), child: Text(selected ? current : label, overflow: TextOverflow.ellipsis)),
          deleteIcon: const Icon(Icons.arrow_drop_down_rounded, size: 18),
          onDeleted: () {},
          side: BorderSide(color: selected ? context.colors.primary : tokens.hairline),
          backgroundColor: selected ? context.colors.primary.withValues(alpha: 0.16) : null,
        ),
      );
    }

    Widget lv(Key key, TextEditingController c, String label) => SizedBox(
          width: 92,
          child: TextField(
            key: key,
            controller: c,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: label, isDense: true),
          ),
        );

    final forms = one == null ? const <int>[] : DexForms.collectable(one);
    final active = q.activeCount + (named != null && one == null ? 1 : 0);
    const maxShown = 200;
    return CustomScrollView(slivers: [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(pad, 8, pad, 0),
        sliver: SliverToBoxAdapter(
          child: TextField(
            key: const ValueKey('gs-name'),
            controller: _name,
            onChanged: (_) => setState(() => _q = _q.copyWith(form: () => null)),
            decoration: InputDecoration(
              hintText: l10n.gsSpeciesHint,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _name.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.dexClear,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _name.clear();
                        _set((x) => x.copyWith(form: () => null));
                      },
                    ),
            ),
          ),
        ),
      ),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(pad, 12, pad, 0),
        sliver: SliverToBoxAdapter(
          child: Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            if (forms.length > 1)
              menu<int>(const ValueKey('gs-form'), l10n.gsForm, _q.form,
                  [(null, l10n.gsAnyForm), for (final f in forms) (f, pokemonName(context, one!, f, null))], (v) => _set((x) => x.copyWith(form: () => v))),
            FilterChip(
              key: const ValueKey('gs-shiny'),
              avatar: Icon(Icons.auto_awesome, size: 16, color: tokens.shiny),
              label: Text(l10n.dexFilterShiny),
              selected: _q.shiny,
              onSelected: (v) => _set((x) => x.copyWith(shiny: v)),
            ),
            FilterChip(
              key: const ValueKey('gs-event'),
              avatar: Icon(Icons.card_giftcard_rounded, size: 16, color: EventMark.color(context)),
              label: Text(l10n.gsEvent),
              selected: _q.event,
              onSelected: (v) => _set((x) => x.copyWith(event: v)),
            ),
            FilterChip(
              key: const ValueKey('gs-shadow'),
              avatar: Icon(Icons.heart_broken_rounded, size: 16, color: ShadowMark.color(context)),
              label: Text(l10n.gsShadow),
              selected: _q.shadow,
              onSelected: (v) => _set((x) => x.copyWith(shadow: v)),
            ),
            lv(const ValueKey('gs-lv-min'), _lvMin, l10n.gsLevelMin),
            lv(const ValueKey('gs-lv-max'), _lvMax, l10n.gsLevelMax),
            menu<int>(const ValueKey('gs-gen'), l10n.dexFilterGeneration, _q.generation,
                [(null, l10n.dexAnyGeneration), for (var g = 1; g <= 9; g++) (g, genRegionLabel(context, g))], (v) => _set((x) => x.copyWith(generation: () => v))),
            menu<GameVersion>(const ValueKey('gs-game'), l10n.dexFilterGame, _q.game,
                [(null, l10n.dexAnyGame), for (final g in games) (g, shortGame(context, g))], (v) => _set((x) => x.copyWith(game: () => v))),
            menu<String>(const ValueKey('gs-item'), l10n.heldItem, _q.heldItem,
                [(null, l10n.gsAnyItem), for (final i in items) (i, i)], (v) => _set((x) => x.copyWith(heldItem: () => v))),
            menu<String>(const ValueKey('gs-ribbon'), l10n.gsRibbon, _q.ribbon,
                [(null, l10n.gsAnyRibbon), for (final r in ribbons) (r.key, r.name(lang))], (v) => _set((x) => x.copyWith(ribbon: () => v))),
          ]),
        ),
      ),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(pad, 12, pad, 8),
        sliver: SliverToBoxAdapter(
          child: Row(children: [
            Expanded(
              child: Text(active == 0 ? l10n.gsAllCount(results.length) : l10n.gsResults(results.length),
                  style: context.text.labelLarge!.copyWith(color: tokens.muted)),
            ),
            if (active > 0 || text.isNotEmpty)
              TextButton.icon(
                key: const ValueKey('gs-clear'),
                onPressed: _clear,
                icon: const Icon(Icons.filter_alt_off_rounded, size: 18),
                label: Text(l10n.dexClear),
              ),
          ]),
        ),
      ),
      if (results.isEmpty)
        SliverPadding(
          padding: EdgeInsets.fromLTRB(pad, 24, pad, 0),
          sliver: SliverToBoxAdapter(
            child: Text(dex.sources.isEmpty ? l10n.gsNoSaves : l10n.dexNoResults, style: context.text.bodyLarge!.copyWith(color: tokens.muted)),
          ),
        ),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(pad, 0, pad, 120),
        sliver: SliverList.separated(
          itemCount: results.length > maxShown ? maxShown + 1 : results.length,
          separatorBuilder: (_, _) => Divider(height: 1, color: tokens.hairline),
          itemBuilder: (context, i) {
            if (i == maxShown) {
              return Padding(
                padding: const EdgeInsets.all(12),
                child: Text(l10n.gsMore(results.length - maxShown), style: context.text.labelLarge!.copyWith(color: tokens.muted)),
              );
            }
            return _ResultTile(dex: dex, r: results[i]);
          },
        ),
      ),
    ]);
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.dex, required this.r});
  final GlobalDex dex;
  final DexSpecimenRef r;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final src = dex.sources[r.source];
    final p = r.specimen;
    final name = p.egg ? l10n.egg : pokemonName(context, p.species, p.form, src.game);
    final where = p.inParty ? l10n.dexInParty('${p.slot + 1}') : l10n.dexInBox('${p.box + 1}', '${p.slot + 1}');
    return ListTile(
      key: ValueKey('gs-${src.id}-${p.box}-${p.slot}'),
      leading: DexIcon(species: p.species, form: p.form, status: DexStatus.caught, size: 44, gigantamax: p.gigantamax, shiny: p.shiny),
      title: Row(children: [
        Flexible(child: Text(p.nickname != null ? '${p.nickname} · $name' : name, maxLines: 1, overflow: TextOverflow.ellipsis)),
        if (p.shiny) Padding(padding: const EdgeInsets.only(left: 4), child: Icon(Icons.auto_awesome, size: 14, color: tokens.shiny)),
        if (p.event != null) Padding(padding: const EdgeInsets.only(left: 4), child: EventBadge(name: p.event!, size: 16)),
        if (p.shadow) const Padding(padding: EdgeInsets.only(left: 4), child: ShadowBadge()),
      ]),
      subtitle: Text('${src.trainer} · ${shortGame(context, src.game)} · $where', maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: p.egg ? null : Text(l10n.level(p.level), style: context.text.labelLarge),
      onTap: () => context.go('/arca/save/${src.id}?box=${p.box}&slot=${p.slot}'),
    );
  }
}
