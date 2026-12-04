import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pkcore/pkcore.dart';

import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/game_icons.dart';
import '../common/species_avatar.dart';
import '../dex/dex_tile.dart' show TypeChip;
import '../editor/pickers.dart';
import '../tools/champions_screen.dart' show championsCandidatesProvider;
import 'mega_ability.dart';

/// Opciones de especie: solo las permitidas en la regulación vigente.
List<PickOption> championsSpeciesOptions(BuildContext context) {
  final out = <PickOption>[];
  for (final (i, s) in ChampionsDex.allowedSpecies().indexed) {
    final k = s.key!;
    out.add(PickOption(i, pokemonName(context, k.$1, k.$2, GameVersion.scarletViolet), trailing: _TypeChips(s.types)));
  }
  return out;
}

PokemonType _type(String showdownName) {
  final id = Showdown.typeId(showdownName);
  return id == null ? PokemonType.none : PokemonType.values[id + 1];
}

/// Tipo de PKArkTools a partir de un nombre de tipo de Showdown.
PokemonType championsPokemonType(String showdownName) => _type(showdownName);

/// Chips de tipo a partir de nombres de tipo de Showdown.
class _TypeChips extends StatelessWidget {
  const _TypeChips(this.types);
  final List<String> types;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 4,
    runSpacing: 2,
    alignment: WrapAlignment.end,
    children: [for (final t in types) TypeChip(_type(t), dense: true)],
  );
}

/// Categoría de un movimiento: «Físico / Especial / Estado».
String moveCategoryLabel(String category, bool es) => switch (category) {
  'Physical' => es ? 'Físico' : 'Physical',
  'Special' => es ? 'Especial' : 'Special',
  _ => es ? 'Estado' : 'Status',
};

IconData _categoryIcon(String c) => switch (c) {
  'Physical' => Icons.flash_on_rounded,
  'Special' => Icons.auto_awesome_rounded,
  _ => Icons.shield_outlined,
};

/// «+1 prioridad» / «−4 prioridad» (null si es 0).
String? movePriorityLabel(ChampionsMove m, bool es) {
  if (!m.hasPriority) return null;
  final n = m.priority > 0 ? '+${m.priority}' : '\u2212${-m.priority}';
  return es ? '$n prioridad' : '$n priority';
}

/// «Físico · Pot. 90 · +1 prioridad» (o «Estado» sin potencia).
String moveSummary(ChampionsMove m, bool es) {
  final c = moveCategoryLabel(m.category, es);
  final base = m.basePower > 0 ? '$c · ${es ? 'Pot.' : 'Power'} ${m.basePower}' : c;
  final pr = movePriorityLabel(m, es);
  return pr == null ? base : '$base · $pr';
}

/// Detalle completo (precisión, PP, contacto, objetivo, descripción) para el tooltip.
String moveDetail(ChampionsMove m, bool es, DataLanguage lang) {
  final acc = m.accuracy == 0 ? (es ? 'no falla' : 'never misses') : '${m.accuracy}%';
  final target = m.isSpread
      ? (es ? 'varios objetivos en dobles' : 'spread in doubles')
      : (es ? 'un objetivo' : 'single target');
  final contact = m.isContact ? (es ? 'hace contacto' : 'makes contact') : (es ? 'sin contacto' : 'no contact');
  return [
    ?movePriorityLabel(m, es),
    '${es ? 'Precisión' : 'Accuracy'} $acc',
    'PP ${m.pp}',
    contact,
    target,
    ChampionsDex.moveDesc(m, lang),
  ].where((x) => x.isNotEmpty).join('\n');
}

/// Línea con icono de categoría, tipo y potencia de un movimiento y, debajo,
/// prioridad (resaltada si no es 0) y descripción en una línea; el resto, en el tooltip.
class MoveInfoLine extends StatelessWidget {
  const MoveInfoLine(this.move, {super.key});
  final ChampionsMove move;

  @override
  Widget build(BuildContext context) {
    final es = context.isSpanish;
    final muted = context.text.bodySmall!.copyWith(color: context.tokens.muted);
    final pr = movePriorityLabel(move, es);
    final desc = ChampionsDex.moveDesc(move, context.dataLang);
    final base = move.basePower > 0
        ? '${moveCategoryLabel(move.category, es)} · ${es ? 'Pot.' : 'Power'} ${move.basePower}'
        : moveCategoryLabel(move.category, es);
    return Tooltip(
      message: moveDetail(move, es, context.dataLang),
      child: Column(
        key: const ValueKey('move-info'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TypeChip(_type(move.type), dense: true),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_categoryIcon(move.category), size: 14, color: context.tokens.muted),
                  const SizedBox(width: 3),
                  Flexible(child: Text(base, style: muted)),
                ],
              ),
            ],
          ),
          if (pr != null || desc.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text.rich(
                TextSpan(
                  children: [
                    if (pr != null)
                      TextSpan(
                        text: desc.isEmpty ? pr : '$pr · ',
                        style: TextStyle(fontWeight: FontWeight.w700, color: context.colors.primary),
                      ),
                    if (desc.isNotEmpty) TextSpan(text: desc),
                  ],
                ),
                key: const ValueKey('move-info-desc'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
            ),
        ],
      ),
    );
  }
}

/// Ancho de un campo: todo el disponible en pantallas estrechas, [wide] en las anchas.
double _fieldWidth(double avail, double wide) => avail < wide + 40 ? avail : wide;

/// Editor de un [ChampionsBuild]: especie, Mega, naturaleza, puntos de
/// estadística (con las estadísticas finales) y, si [full], habilidad,
/// objeto y movimientos.
class ChampionsBuildEditor extends StatefulWidget {
  const ChampionsBuildEditor({
    super.key,
    required this.build,
    required this.onChanged,
    this.full = true,
    this.keyPrefix = 'build',
  });
  final ChampionsBuild build;
  final VoidCallback onChanged;
  final bool full;
  final String keyPrefix;

  @override
  State<ChampionsBuildEditor> createState() => _ChampionsBuildEditorState();
}

class _ChampionsBuildEditorState extends State<ChampionsBuildEditor> {
  late List<ChampionsSpecies> _allowed = ChampionsDex.allowedSpecies();

  ChampionsBuild get b => widget.build;

  void _set(VoidCallback f) {
    setState(f);
    widget.onChanged();
  }

  void _setSpecies(ChampionsSpecies s) => _set(() {
    b.speciesId = s.id;
    b.megaId = '';
    if (!s.abilities.contains(b.ability)) b.ability = s.abilities.isEmpty ? '' : s.abilities.first;
    b.moves = [
      for (final m in b.moves)
        if (ChampionsDex.canLearn(s, m)) m,
    ];
  });

  @override
  void didUpdateWidget(covariant ChampionsBuildEditor old) {
    super.didUpdateWidget(old);
    _allowed = ChampionsDex.allowedSpecies();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.dataLang;
    final es = context.isSpanish;
    final s = b.species;
    final p = widget.keyPrefix;
    final options = championsSpeciesOptions(context);
    final index = s == null ? -1 : _allowed.indexWhere((x) => x.id == s.id);
    final megas = s == null ? const <ChampionsSpecies>[] : ChampionsDex.allowedMegas(s);
    final stats = b.stats;
    final total = b.sp.fold(0, (a, v) => a + v);
    final problems = b.problems(es: es);
    final base = b.battleSpecies?.baseStats ?? List.filled(6, 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Aire arriba: la etiqueta flotante sobresale del campo y, dentro de un
        // ExpansionTile (que recorta a su contenido), se cortaba.
        const SizedBox(height: 10),
        Row(
          children: [
            if (b.battleSpecies?.iconKey case (final sp, final f))
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: SpeciesAvatar(species: sp, form: f, game: GameVersion.scarletViolet, size: 44),
              ),
            Expanded(
              child: SearchPicker(
                key: ValueKey('$p-species'),
                label: context.l10n.compSpecies,
                options: options,
                value: index,
                wrap: true,
                labelFor: (_) => s?.name ?? '',
                onSelected: (i) => _setSpecies(_allowed[i]),
              ),
            ),
          ],
        ),
        if (megas.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                key: ValueKey('$p-mega-none'),
                label: Text(context.l10n.compNoMega),
                selected: b.megaId.isEmpty,
                onSelected: (_) => _set(() => b.megaId = ''),
              ),
              for (final m in megas)
                ChoiceChip(
                  key: ValueKey('$p-mega-${m.id}'),
                  label: Text(m.name),
                  selected: b.megaId == m.id,
                  onSelected: (_) => _set(() {
                    b.megaId = m.id;
                    b.item = m.megaStone;
                  }),
                ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth;
            final ab = s == null ? null : ChampionsDex.ability(s.abilities.contains(b.ability) ? b.ability : '');
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: _fieldWidth(w, 300),
                  child: DropdownButtonFormField<int>(
                    key: ValueKey('$p-nature-${b.nature}'),
                    initialValue: b.nature,
                    isExpanded: true,
                    itemHeight: null,
                    decoration: InputDecoration(labelText: context.l10n.toolsNature, isDense: true),
                    selectedItemBuilder: (_) => [
                      for (var n = 0; n < 25; n++)
                        Align(alignment: Alignment.centerLeft, child: Text(_natureLabel(n, lang), softWrap: true)),
                    ],
                    items: [
                      for (var n = 0; n < 25; n++) DropdownMenuItem(value: n, child: Text(_natureLabel(n, lang))),
                    ],
                    onChanged: (n) => _set(() => b.nature = n ?? 0),
                  ),
                ),
                if (widget.full && s != null) ...[
                  SizedBox(
                    width: _fieldWidth(w, 300),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DropdownButtonFormField<String>(
                          key: ValueKey('$p-ability-${s.id}-${b.ability}'),
                          initialValue: s.abilities.contains(b.ability) ? b.ability : null,
                          isExpanded: true,
                          itemHeight: null,
                          decoration: InputDecoration(labelText: context.l10n.toolsAbility, isDense: true),
                          selectedItemBuilder: (_) => [
                            for (final a in s.abilities)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(ChampionsDex.abilityName(a, lang), softWrap: true),
                              ),
                          ],
                          items: [
                            for (final a in s.abilities)
                              DropdownMenuItem(
                                value: a,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(ChampionsDex.abilityName(a, lang)),
                                      if (ChampionsDex.abilityDesc(a, lang).isNotEmpty)
                                        Text(
                                          ChampionsDex.abilityDesc(a, lang),
                                          key: ValueKey('$p-ability-opt-$a'),
                                          style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                          onChanged: (a) => _set(() => b.ability = a ?? ''),
                        ),
                        if (ab != null && ChampionsDex.abilityDesc(ab.id, lang).isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4, left: 2),
                            child: Text(
                              ChampionsDex.abilityDesc(ab.id, lang),
                              key: ValueKey('$p-ability-desc'),
                              style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
                            ),
                          ),
                        MegaAbilityNote(key: ValueKey('$p-mega-ability'), mega: b.shownMega),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: _fieldWidth(w, 280),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SearchPicker(
                          key: ValueKey('$p-item'),
                          label: context.l10n.toolsItem,
                          allowNone: true,
                          wrap: true,
                          options: [
                            for (final (i, it) in ChampionsDex.allItems.indexed)
                              PickOption(
                                i + 1,
                                ChampionsDex.itemName(it.id, lang),
                                subtitle: ChampionsDex.itemDesc(it.id, lang),
                                leading: ItemIcon(item: Showdown.itemId(it.name, 9) ?? 0, size: 28),
                              ),
                          ],
                          value: ChampionsDex.allItems.indexWhere((x) => x.id == b.item) + 1,
                          onSelected: (i) => _set(() => b.item = i == 0 ? '' : ChampionsDex.allItems[i - 1].id),
                        ),
                        if (ChampionsDex.itemDesc(b.item, lang).isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4, left: 2),
                            child: Text(
                              ChampionsDex.itemDesc(b.item, lang),
                              key: ValueKey('$p-item-desc'),
                              style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 14),
        _SpTable(
          prefix: p,
          base: base,
          sp: b.sp,
          stats: stats,
          nature: b.nature,
          lang: lang,
          onChanged: (i, v) => _set(() => b.setSp(i, v)),
        ),
        const SizedBox(height: 6),
        Text(
          '${context.l10n.compSpTotal(ChampionsStats.maxTotal, total)} · ${context.l10n.compSpLeft(ChampionsStats.left(b.sp))}',
          key: ValueKey('$p-sp-total'),
          style: context.text.bodySmall!.copyWith(
            color: total > ChampionsStats.maxTotal ? context.colors.error : context.tokens.muted,
          ),
        ),
        if (b.spClamped)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              context.l10n.compSpCapped,
              key: ValueKey('$p-sp-capped'),
              style: context.text.bodySmall!.copyWith(color: context.colors.error),
            ),
          ),
        if (widget.full && s != null) ...[
          const SizedBox(height: 12),
          _MovesPicker(prefix: p, set: b, species: s, onChanged: () => _set(() {})),
        ],
        for (final pr in problems)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded, size: 16, color: context.colors.error),
                const SizedBox(width: 6),
                Expanded(child: Text(pr, style: context.text.bodySmall)),
              ],
            ),
          ),
      ],
    );
  }

  static String _natureLabel(int n, DataLanguage lang) {
    final e = GameStrings.natureEffect(n);
    final name = GameStrings.nature(n, lang);
    if (e == null) return name;
    return '$name (+${Legality.statName(e.$1, lang)} −${Legality.statName(e.$2, lang)})';
  }
}

class _SpTable extends StatelessWidget {
  const _SpTable({
    required this.prefix,
    required this.base,
    required this.sp,
    required this.stats,
    required this.nature,
    required this.lang,
    required this.onChanged,
  });
  final String prefix;
  final List<int> base;
  final List<int> sp;
  final List<int> stats;
  final int nature;
  final DataLanguage lang;
  final void Function(int, int) onChanged;

  static const double maxWidth = 760;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const SizedBox(width: _SpRow.labelW),
                SizedBox(
                  width: _SpRow.baseW,
                  child: Text('Base', style: context.text.labelSmall, textAlign: TextAlign.right),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(context.l10n.compStatPoints, style: context.text.labelSmall),
                  ),
                ),
              ],
            ),
            for (var i = 0; i < 6; i++)
              _SpRow(
                key: ValueKey('$prefix-sp-row-$i'),
                prefix: prefix,
                index: i,
                zebra: i.isOdd,
                base: base[i],
                sp: sp[i],
                stat: stats[i],
                natureTenths: StatCalc.natureTenths(nature, i),
                lang: lang,
                onChanged: onChanged,
              ),
          ],
        ),
      ),
    );
  }
}

class _SpRow extends StatefulWidget {
  const _SpRow({
    super.key,
    required this.prefix,
    required this.index,
    required this.zebra,
    required this.base,
    required this.sp,
    required this.stat,
    required this.natureTenths,
    required this.lang,
    required this.onChanged,
  });
  static const double labelW = 76, baseW = 36, fieldW = 44, statW = 44;
  final String prefix;
  final int index;
  final bool zebra;
  final int base, sp, stat, natureTenths;
  final DataLanguage lang;
  final void Function(int, int) onChanged;

  @override
  State<_SpRow> createState() => _SpRowState();
}

class _SpRowState extends State<_SpRow> {
  final _focus = FocusNode();
  bool _dragging = false, _hover = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final i = widget.index;
    final num = context.text.titleMedium!.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    final active = _dragging || _focus.hasFocus;
    final cs = context.colors;
    final bg = active
        ? cs.primary.withValues(alpha: 0.14)
        : _hover
        ? cs.onSurface.withValues(alpha: 0.07)
        : widget.zebra
        ? cs.onSurface.withValues(alpha: 0.035)
        : Colors.transparent;
    final natureColor = switch (widget.natureTenths) {
      11 => cs.primary,
      9 => cs.error,
      _ => null,
    };
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Container(
        key: ValueKey('${widget.prefix}-sp-bg-$i'),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: [
            SizedBox(
              width: _SpRow.labelW,
              child: Text(
                Legality.statName(i, widget.lang),
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: natureColor, fontWeight: active ? FontWeight.w700 : null),
              ),
            ),
            SizedBox(
              width: _SpRow.baseW,
              child: Text(
                '${widget.base}',
                textAlign: TextAlign.right,
                style: TextStyle(color: context.tokens.muted),
              ),
            ),
            Expanded(
              child: Slider(
                key: ValueKey('${widget.prefix}-sp-slider-$i'),
                value: widget.sp.clamp(0, ChampionsStats.maxPerStat).toDouble(),
                max: ChampionsStats.maxPerStat.toDouble(),
                divisions: ChampionsStats.maxPerStat,
                onChangeStart: (_) => setState(() => _dragging = true),
                onChangeEnd: (_) => setState(() => _dragging = false),
                onChanged: (v) => widget.onChanged(i, v.round()),
              ),
            ),
            SizedBox(
              width: _SpRow.fieldW,
              child: _SpField(
                key: ValueKey('${widget.prefix}-sp-$i'),
                value: widget.sp,
                focusNode: _focus,
                onChanged: (v) => widget.onChanged(i, v),
              ),
            ),
            SizedBox(
              width: _SpRow.statW,
              child: Text(
                '${widget.stat}',
                key: ValueKey('${widget.prefix}-stat-$i'),
                textAlign: TextAlign.right,
                style: num,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpField extends StatefulWidget {
  const _SpField({super.key, required this.value, required this.onChanged, this.focusNode});
  final FocusNode? focusNode;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  State<_SpField> createState() => _SpFieldState();
}

class _SpFieldState extends State<_SpField> {
  late final _c = TextEditingController(text: '${widget.value}');

  @override
  void didUpdateWidget(covariant _SpField old) {
    super.didUpdateWidget(old);
    if (int.tryParse(_c.text) != widget.value) _c.text = '${widget.value}';
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _c,
    focusNode: widget.focusNode,
    keyboardType: TextInputType.number,
    textAlign: TextAlign.right,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
    decoration: const InputDecoration(isDense: true, border: OutlineInputBorder(), contentPadding: EdgeInsets.all(6)),
    onChanged: (v) => widget.onChanged(int.tryParse(v) ?? 0),
  );
}

class _MovesPicker extends StatelessWidget {
  const _MovesPicker({required this.prefix, required this.set, required this.species, required this.onChanged});
  final String prefix;
  final ChampionsBuild set;
  final ChampionsSpecies species;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final lang = context.dataLang;
    final learn = ChampionsDex.learnset(species);
    final es = context.isSpanish;
    final options = [
      for (final m in learn)
        PickOption(
          m.index + 1,
          ChampionsDex.moveName(m, lang),
          subtitle: moveSummary(m, es),
          trailing: TypeChip(_type(m.type), dense: true),
        ),
    ];
    return LayoutBuilder(
      builder: (context, c) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < 4; i++)
            SizedBox(
              width: c.maxWidth < 520
                  ? c.maxWidth
                  : (c.maxWidth - 8) / 2 < 300
                  ? (c.maxWidth - 8) / 2
                  : 300,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SearchPicker(
                    key: ValueKey('$prefix-move-$i'),
                    label: '${context.l10n.compMove} ${i + 1}',
                    allowNone: true,
                    dense: true,
                    wrap: true,
                    options: options,
                    value: i < set.moves.length ? (ChampionsDex.move(set.moves[i])?.index ?? -1) + 1 : 0,
                    onSelected: (v) {
                      final id = v == 0 ? '' : ChampionsDex.allMoves[v - 1].id;
                      final list = [...set.moves];
                      if (i < list.length) {
                        if (id.isEmpty) {
                          list.removeAt(i);
                        } else {
                          list[i] = id;
                        }
                      } else if (id.isNotEmpty) {
                        list.add(id);
                      }
                      set.moves = list;
                      onChanged();
                    },
                  ),
                  if (i < set.moves.length && ChampionsDex.move(set.moves[i]) != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4, left: 2),
                      child: KeyedSubtree(
                        key: ValueKey('$prefix-move-info-$i'),
                        child: MoveInfoLine(ChampionsDex.move(set.moves[i])!),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Elige un Pokémon de las partidas del Arca y lo convierte a Champions.
Future<ChampionsBuild?> pickFromArk(BuildContext context) => showModalBottomSheet<ChampionsBuild>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const _ArkPicker(),
);

class _ArkPicker extends ConsumerWidget {
  const _ArkPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(championsCandidatesProvider(context.dataLang));
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (all) {
          final usable = [
            for (final c in all)
              if (!c.pk.isEgg && ChampionsDex.byKey(c.pk.species, c.pk.form) != null) c,
          ]..sort((a, b) => (b.result.eligible ? 1 : 0) - (a.result.eligible ? 1 : 0));
          if (usable.isEmpty) return Center(child: Text(context.l10n.toolsThereAreNoPokemon));
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  context.l10n.compFromArkNote,
                  style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: usable.length,
                  itemBuilder: (context, i) {
                    final c = usable[i];
                    return ListTile(
                      key: ValueKey('ark-pick-$i'),
                      leading: SpeciesAvatar(
                        species: c.pk.species,
                        form: c.pk.form,
                        game: c.game,
                        shiny: c.pk.isShiny,
                        size: 40,
                      ),
                      title: Text(
                        '${pokemonName(context, c.pk.species, c.pk.form, c.game)} · ${context.l10n.level(c.pk.level)}',
                      ),
                      subtitle: Text('${gameTitle(context, c.game)} · ${c.trainer} · ${c.where}'),
                      trailing: Icon(
                        c.result.eligible ? Icons.check_circle_rounded : Icons.cancel_rounded,
                        color: c.result.eligible ? const Color(0xFF52C98A) : context.colors.error,
                      ),
                      onTap: () => Navigator.pop(context, ChampionsBuild.fromPkm(c.pk)),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Pide un texto de Showdown y devuelve los sets que se pudieron leer.
Future<List<ChampionsBuild>?> pasteFromShowdown(BuildContext context) async {
  final text = await showDialog<String>(context: context, builder: (_) => const _PasteDialog());
  if (text == null) return null;
  return [
    for (final s in Showdown.parse(text))
      if (ChampionsBuild.fromShowdown(s) case (:final build, convertedEvs: _)) build,
  ];
}

class _PasteDialog extends StatefulWidget {
  const _PasteDialog();

  @override
  State<_PasteDialog> createState() => _PasteDialogState();
}

class _PasteDialogState extends State<_PasteDialog> {
  final _ctl = TextEditingController();

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.compPasteShowdown),
    content: SizedBox(
      width: 480,
      child: TextField(
        key: const ValueKey('paste-showdown-text'),
        controller: _ctl,
        minLines: 6,
        maxLines: 12,
        style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          hintText: 'Garchomp @ Life Orb\nEVs: 32 Atk / 32 Spe\n…',
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
      ),
      FilledButton(
        key: const ValueKey('paste-showdown-ok'),
        onPressed: () => Navigator.pop(context, _ctl.text),
        child: Text(MaterialLocalizations.of(context).okButtonLabel),
      ),
    ],
  );
}
