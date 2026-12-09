import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pkcore/pkcore.dart';

import '../../data/update/champions_update.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/species_avatar.dart';
import '../dex/dex_tile.dart' show TypeChip;
import '../editor/pickers.dart';
import '../tools/tools_common.dart';
import 'build_editor.dart';
import 'mega_ability.dart';
import 'stats_screen.dart' show defaultChampionsBuild;
import 'teams_screen.dart' show teamsProvider;

/// Atacante que se manda a la calculadora de daño desde otra pantalla
/// («Usar en la calculadora de daño»).
class DamageSeed extends Notifier<ChampionsBuild?> {
  @override
  ChampionsBuild? build() => null;

  void set(ChampionsBuild? b) => state = b;
}

final damageSeedProvider = NotifierProvider<DamageSeed, ChampionsBuild?>(DamageSeed.new);

/// Lleva [b] como atacante a la calculadora de daño de Competitivo.
void openDamageCalc(BuildContext context, WidgetRef ref, ChampionsBuild b) {
  ref.read(damageSeedProvider.notifier).set(b.copy());
  context.go('/competitivo/danio');
}

/// Abre la calculadora encima de la pantalla actual (desde el editor, sin
/// cerrarlo).
Future<void> pushDamageCalc(BuildContext context, ChampionsBuild attacker) => Navigator.of(
  context,
  rootNavigator: true,
).push(MaterialPageRoute<void>(builder: (_) => DamageScreen(attacker: attacker)));

/// Calculadora de daño de Pokémon Champions.
class DamageScreen extends ConsumerStatefulWidget {
  const DamageScreen({super.key, this.attacker});

  /// Atacante inicial (si no, el de [damageSeedProvider] o uno de ejemplo).
  final ChampionsBuild? attacker;

  @override
  ConsumerState<DamageScreen> createState() => _DamageScreenState();
}

class _Mon {
  _Mon(this.build);
  ChampionsBuild build;
  final boosts = <String, int>{};
  String status = '';
  int hpPercent = 100;
  bool boosterEnergy = false;
  bool slowStart = true;
  int version = 0;

  ChampionsSide get side => ChampionsSide(
    build,
    boosts: {...boosts},
    status: status,
    hpPercent: hpPercent,
    boosterEnergy: boosterEnergy,
    slowStart: slowStart,
  );
}

class _DamageScreenState extends ConsumerState<DamageScreen> {
  late final _Mon _a;
  late final _Mon _d;
  String _move = '';
  bool _doubles = true;
  ChampionsWeather _weather = ChampionsWeather.none;
  ChampionsTerrain _terrain = ChampionsTerrain.none;
  bool _fieldOpen = false;
  final _open = <_Mon, bool>{};
  bool _reflect = false, _lightScreen = false, _veil = false, _hh = false, _crit = false, _spread = true;
  bool _atkTailwind = false, _defTailwind = false;

  @override
  void initState() {
    super.initState();
    final seed = widget.attacker ?? ref.read(damageSeedProvider);
    if (widget.attacker == null && seed != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(damageSeedProvider.notifier).set(null));
    }
    _a = _Mon(seed?.copy() ?? defaultChampionsBuild());
    final allowed = ChampionsDex.allowedSpecies();
    final def = allowed.firstWhere((s) => s.id == 'incineroar', orElse: () => allowed.last);
    _d = _Mon(ChampionsBuild(speciesId: def.id, ability: def.abilities.isEmpty ? '' : def.abilities.first));
    _pickDefaultMove();
  }

  void _pickDefaultMove() {
    final s = _a.build.species;
    if (s == null) return;
    final usable = [
      for (final id in _a.build.moves)
        if (ChampionsDex.move(id) case final m? when !m.isStatus) m.id,
    ];
    if (usable.isNotEmpty) {
      _move = usable.first;
      return;
    }
    final learn = ChampionsDex.learnset(s).where(ChampionsDamage.moveSupported).toList()
      // La más fuerte con STAB primero (sin las que obligan a recargar).
      ..sort((x, y) => _score(s, y).compareTo(_score(s, x)));
    _move = learn.isEmpty ? '' : learn.first.id;
  }

  static double _score(ChampionsSpecies s, ChampionsMove m) {
    if (m.extra['recharge'] != null || m.id == 'hyperbeam' || m.id == 'gigaimpact') return m.basePower * 0.5;
    return m.basePower * (s.types.contains(m.type) ? 1.5 : 1.0);
  }

  void _swap() => setState(() {
    final b = _a.build;
    _a.build = _d.build;
    _d.build = b;
    _a.version++;
    _d.version++;
    _pickDefaultMove();
  });

  Future<void> _load(_Mon m, {required bool ark}) async {
    final b = ark ? await pickFromArk(context) : (await pasteFromShowdown(context))?.firstOrNull;
    if (b == null || !mounted) return;
    setState(() {
      m.build = b;
      m.version++;
      if (identical(m, _a)) _pickDefaultMove();
    });
  }

  ChampionsField get _field => ChampionsField(
    doubles: _doubles,
    weather: _weather,
    terrain: _terrain,
    reflect: _reflect,
    lightScreen: _lightScreen,
    auroraVeil: _veil,
    helpingHand: _doubles && _hh,
    attackerTailwind: _atkTailwind,
    defenderTailwind: _defTailwind,
    crit: _crit,
    spread: _spread,
  );

  final _resultKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    ref.watch(championsDataProvider);
    final l10n = context.l10n;
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final calc = _calc();
    final attacker = _monCard(context, _a, l10n.compAttacker, 'atk');
    final defender = _monCard(context, _d, l10n.compDefender, 'def');
    final swap = IconButton.filledTonal(
      key: const ValueKey('damage-swap'),
      tooltip: l10n.compSwap,
      onPressed: _swap,
      icon: Icon(wide ? Icons.swap_horiz_rounded : Icons.swap_vert_rounded),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.compDamageTitle)),
      bottomNavigationBar: wide ? null : _summaryBar(context, calc),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: attacker),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 40), child: swap),
                  Expanded(child: defender),
                ],
              )
            else ...[
              attacker,
              Center(
                child: Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: swap),
              ),
              defender,
            ],
            const SizedBox(height: 12),
            _moveCard(context),
            const SizedBox(height: 12),
            _fieldCard(context),
            const SizedBox(height: 12),
            KeyedSubtree(key: _resultKey, child: _result(context, calc)),
            if (calc != null) ...[const SizedBox(height: 12), _details(context, calc)],
          ],
        ),
      ),
    );
  }

  String _koLabel(ChampionsDamageResult r) {
    final l10n = context.l10n;
    final ko = r.ko;
    return r.immune
        ? l10n.compNoEffect
        : ko == null
        ? l10n.compNoKo
        : ko.chance >= 1 - 1e-9
        ? l10n.compKoGuaranteed(ko.n == 1 ? 'OHKO' : '${ko.n}HKO')
        : l10n.compKoChance((ko.chance * 100).toStringAsFixed(1), ko.n == 1 ? 'OHKO' : '${ko.n}HKO');
  }

  /// Barra fija abajo (móvil): el resumen del KO siempre a la vista; al tocarla
  /// baja hasta el resultado completo.
  Widget _summaryBar(BuildContext context, _Calc? c) {
    final r = c?.r;
    final text = r == null
        ? context.l10n.compPickMove
        : r.immune
        ? context.l10n.compNoEffect
        : '${_koLabel(r)} · ${r.percent(r.min).toStringAsFixed(1)}–${r.percent(r.max).toStringAsFixed(1)}%';
    return Material(
      color: context.colors.primaryContainer,
      child: SafeArea(
        top: false,
        child: InkWell(
          key: const ValueKey('damage-bar'),
          onTap: () {
            final ctx = _resultKey.currentContext;
            if (ctx != null) Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 250));
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    key: const ValueKey('damage-bar-text'),
                    style: context.text.titleSmall!.copyWith(color: context.colors.onPrimaryContainer),
                  ),
                ),
                Icon(Icons.keyboard_arrow_down_rounded, color: context.colors.onPrimaryContainer),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _Calc? _calc() {
    final mv = ChampionsDex.move(_move);
    if (mv == null || _a.build.battleSpecies == null || _d.build.battleSpecies == null) return null;
    final a = _a.side, d = _d.side, field = _field;
    return (
      move: mv,
      a: a,
      d: d,
      field: field,
      r: ChampionsDamage.calculate(attacker: a, defender: d, move: mv, field: field),
    );
  }

  static PokemonType _typeOf(String showdownName) {
    final id = Showdown.typeId(showdownName);
    return id == null ? PokemonType.none : PokemonType.values[id + 1];
  }

  // --- Tarjetas de Pokémon -------------------------------------------------

  Future<void> _loadFromTeams(_Mon m) async {
    final b = await showModalBottomSheet<ChampionsBuild>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const TeamMemberPicker(),
    );
    if (b == null || !mounted) return;
    setState(() {
      m.build = b;
      m.version++;
      if (identical(m, _a)) _pickDefaultMove();
    });
  }

  String _summary(ChampionsBuild b) {
    final parts = <String>[
      GameStrings.nature(b.nature.clamp(0, 24), context.dataLang),
      if (b.item.isNotEmpty) ChampionsDex.itemName(b.item, context.dataLang),
      if (b.ability.isNotEmpty || b.mega != null) abilityWithMega(context, b.ability, b.mega),
      context.l10n.compSpShort(b.sp.fold(0, (x, v) => x + v)),
    ];
    return parts.join(' · ');
  }

  Widget _monCard(BuildContext context, _Mon m, String title, String prefix) {
    final l10n = context.l10n;
    final isAtk = prefix == 'atk';
    final sp = m.build.battleSpecies ?? m.build.species;
    final open = _open[m] ?? false;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: context.text.labelLarge!.copyWith(color: context.colors.primary)),
            const SizedBox(height: 4),
            InkWell(
              key: ValueKey('$prefix-card-toggle'),
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() => _open[m] = !open),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    if (sp?.iconKey case (final k, final f))
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: SpeciesAvatar(species: k, form: f, game: GameVersion.scarletViolet, size: 56),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(sp?.name ?? '—', style: context.text.titleMedium),
                          if (sp != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Wrap(
                                spacing: 4,
                                runSpacing: 2,
                                children: [for (final t in sp.types) TypeChip(_typeOf(t), dense: true)],
                              ),
                            ),
                          const SizedBox(height: 4),
                          Text(
                            _summary(m.build),
                            key: ValueKey('$prefix-summary'),
                            style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
                          ),
                          if (!open && m.build.item.isNotEmpty)
                            Text(
                              ChampionsDex.itemDesc(m.build.item, context.dataLang),
                              key: ValueKey('$prefix-item-desc'),
                              style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
                            ),
                        ],
                      ),
                    ),
                    Icon(open ? Icons.expand_less_rounded : Icons.edit_rounded, size: 22),
                  ],
                ),
              ),
            ),
            Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  key: ValueKey('$prefix-from-teams'),
                  onPressed: () => _loadFromTeams(m),
                  icon: const Icon(Icons.groups_2_outlined, size: 20),
                  label: Text(l10n.compLoadFromTeams),
                ),
                TextButton.icon(
                  key: ValueKey('$prefix-from-ark'),
                  onPressed: () => _load(m, ark: true),
                  icon: const Icon(Icons.inventory_2_outlined, size: 20),
                  label: Text(l10n.compLoadFromArkShort),
                ),
                IconButton(
                  key: ValueKey('$prefix-from-showdown'),
                  tooltip: l10n.compPasteShowdown,
                  onPressed: () => _load(m, ark: false),
                  icon: const Icon(Icons.content_paste_rounded),
                ),
              ],
            ),
            if (open) ...[
              const Divider(height: 20),
              ChampionsBuildEditor(
                key: ValueKey('$prefix-editor-${m.version}'),
                build: m.build,
                keyPrefix: prefix,
                full: true,
                onChanged: () => setState(() {
                  if (isAtk && !ChampionsDex.canLearn(m.build.species!, _move) && !m.build.moves.contains(_move)) {
                    _pickDefaultMove();
                  }
                }),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // --- Movimiento ----------------------------------------------------------

  Widget _moveCard(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.dataLang;
    final es = context.isSpanish;
    final s = _a.build.species;
    final learn = s == null ? const <ChampionsMove>[] : ChampionsDex.learnset(s).where((m) => !m.isStatus).toList();
    final own = {..._a.build.moves};
    final options = [
      for (final m in learn)
        PickOption(
          m.index + 1,
          ChampionsDex.moveName(m, lang),
          subtitle: moveSummary(m, es),
          trailing: TypeChip(_typeOf(m.type), dense: true),
          highlight: own.contains(m.id),
        ),
    ];
    final mv = ChampionsDex.move(_move);
    final showSpread = _doubles && (mv?.isSpread ?? false);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SearchPicker(
              key: ValueKey('damage-move-${_a.version}-$_move'),
              label: l10n.compMove,
              options: options,
              value: mv == null ? 0 : mv.index + 1,
              wrap: true,
              onSelected: (i) => setState(() => _move = ChampionsDex.allMoves[i - 1].id),
            ),
            if (mv != null) Padding(padding: const EdgeInsets.only(top: 6, left: 2), child: MoveInfoLine(mv)),
            if (showSpread)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SwitchListTile(
                  key: const ValueKey('damage-spread'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.compSpread),
                  value: _spread,
                  onChanged: (v) => setState(() => _spread = v),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // --- Condiciones ---------------------------------------------------------

  String _fieldSummary(BuildContext context) {
    final l10n = context.l10n;
    final parts = <String>[
      _doubles ? l10n.compDoubles : l10n.compSingles,
      if (_weather != ChampionsWeather.none) _weatherName(context, _weather),
      if (_terrain != ChampionsTerrain.none) _terrainName(context, _terrain),
      if (_crit) l10n.compCrit,
      if (_doubles && _hh) l10n.compHelpingHand,
      if (_reflect) l10n.compReflect,
      if (_lightScreen) l10n.compLightScreen,
      if (_veil) l10n.compAuroraVeil,
      if (_atkTailwind) '${l10n.compAttacker}: ${l10n.compSpeedTailwind}',
      if (_defTailwind) '${l10n.compDefender}: ${l10n.compSpeedTailwind}',
      if (_a.status.isNotEmpty) '${l10n.compAttacker}: ${_statusName(context, _a.status)}',
      if (_d.status.isNotEmpty) '${l10n.compDefender}: ${_statusName(context, _d.status)}',
      if (_a.boosterEnergy && const {'protosynthesis', 'quarkdrive'}.contains(_a.build.battleAbility))
        '${l10n.compAttacker}: ${l10n.compBoosterEnergy}',
      if (_d.boosterEnergy && const {'protosynthesis', 'quarkdrive'}.contains(_d.build.battleAbility))
        '${l10n.compDefender}: ${l10n.compBoosterEnergy}',
      if (_a.slowStart && _a.build.battleAbility == 'slowstart') '${l10n.compAttacker}: ${l10n.compSlowStart}',
      if (_d.slowStart && _d.build.battleAbility == 'slowstart') '${l10n.compDefender}: ${l10n.compSlowStart}',
      if (_a.hpPercent < 100) '${l10n.compAttacker} ${l10n.compHp} ${_a.hpPercent}%',
      if (_d.hpPercent < 100) '${l10n.compDefender} ${l10n.compHp} ${_d.hpPercent}%',
      for (final m in [(_a, l10n.compAttacker), (_d, l10n.compDefender)])
        for (final e in m.$1.boosts.entries)
          if (e.value != 0) '${m.$2} ${e.key.toUpperCase()} ${e.value > 0 ? '+' : ''}${e.value}',
    ];
    return parts.join(' · ');
  }

  static String _statusName(BuildContext context, String s) => switch (s) {
    'brn' => context.l10n.compStatusBurn,
    'par' => context.l10n.compStatusPar,
    'psn' => context.l10n.compStatusPoison,
    'slp' => context.l10n.compStatusSleep,
    _ => context.l10n.compStatusNone,
  };

  Widget _fieldCard(BuildContext context) {
    final l10n = context.l10n;
    Widget chip(String key, String label, bool v, ValueChanged<bool> f) =>
        FilterChip(key: ValueKey(key), label: Text(label), selected: v, onSelected: (x) => setState(() => f(x)));
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: const ValueKey('damage-field-toggle'),
            onTap: () => setState(() => _fieldOpen = !_fieldOpen),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.compField, style: context.text.titleSmall),
                        Text(
                          _fieldSummary(context),
                          key: const ValueKey('damage-field-summary'),
                          style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
                        ),
                      ],
                    ),
                  ),
                  Icon(_fieldOpen ? Icons.expand_less_rounded : Icons.expand_more_rounded),
                ],
              ),
            ),
          ),
          if (_fieldOpen)
            Padding(
              key: const ValueKey('damage-field-body'),
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(value: true, label: Text(l10n.compDoubles)),
                      ButtonSegment(value: false, label: Text(l10n.compSingles)),
                    ],
                    selected: {_doubles},
                    onSelectionChanged: (v) => setState(() => _doubles = v.first),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: 170,
                        child: DropdownButtonFormField<ChampionsWeather>(
                          key: const ValueKey('damage-weather'),
                          initialValue: _weather,
                          isExpanded: true,
                          decoration: InputDecoration(labelText: l10n.compWeather, isDense: true),
                          items: [
                            for (final w in ChampionsWeather.values)
                              DropdownMenuItem(value: w, child: Text(_weatherName(context, w))),
                          ],
                          onChanged: (v) => setState(() => _weather = v ?? ChampionsWeather.none),
                        ),
                      ),
                      SizedBox(
                        width: 170,
                        child: DropdownButtonFormField<ChampionsTerrain>(
                          key: const ValueKey('damage-terrain'),
                          initialValue: _terrain,
                          isExpanded: true,
                          decoration: InputDecoration(labelText: l10n.compTerrain, isDense: true),
                          items: [
                            for (final t in ChampionsTerrain.values)
                              DropdownMenuItem(value: t, child: Text(_terrainName(context, t))),
                          ],
                          onChanged: (v) => setState(() => _terrain = v ?? ChampionsTerrain.none),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      chip('damage-crit', l10n.compCrit, _crit, (v) => _crit = v),
                      if (_doubles) chip('damage-hh', l10n.compHelpingHand, _hh, (v) => _hh = v),
                      chip('damage-reflect', l10n.compReflect, _reflect, (v) => _reflect = v),
                      chip('damage-lightscreen', l10n.compLightScreen, _lightScreen, (v) => _lightScreen = v),
                      chip('damage-veil', l10n.compAuroraVeil, _veil, (v) => _veil = v),
                      chip(
                        'damage-tailwind-atk',
                        '${l10n.compAttacker}: ${l10n.compSpeedTailwind}',
                        _atkTailwind,
                        (v) => _atkTailwind = v,
                      ),
                      chip(
                        'damage-tailwind-def',
                        '${l10n.compDefender}: ${l10n.compSpeedTailwind}',
                        _defTailwind,
                        (v) => _defTailwind = v,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _monConditions(context, _a, l10n.compAttacker, 'atk', const ['atk', 'spa', 'spe']),
                  const Divider(height: 24),
                  _monConditions(context, _d, l10n.compDefender, 'def', const ['def', 'spd', 'spe']),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _monConditions(BuildContext context, _Mon m, String title, String prefix, List<String> stats) {
    final l10n = context.l10n;
    final lang = context.dataLang;
    const statIndex = {'atk': 1, 'def': 2, 'spa': 3, 'spd': 4, 'spe': 5};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('$title · ${l10n.compStages}', style: context.text.labelLarge),
        for (final s in stats)
          _Stepper(
            key: ValueKey('$prefix-boost-$s'),
            label: Legality.statName(statIndex[s]!, lang),
            value: m.boosts[s] ?? 0,
            onChanged: (v) => setState(() => m.boosts[s] = v),
          ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          key: ValueKey('$prefix-status-${m.status}'),
          initialValue: m.status,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.compStatus, isDense: true),
          items: [
            for (final s in const ['', 'brn', 'par', 'psn', 'slp'])
              DropdownMenuItem(value: s, child: Text(_statusName(context, s))),
          ],
          onChanged: (v) => setState(() => m.status = v ?? ''),
        ),
        // Paleosíntesis / Carga Cuark (Energía Potenciadora) e Inicio Lento: solo si el Pokémon tiene la habilidad.
        if (const {'protosynthesis', 'quarkdrive'}.contains(m.build.battleAbility))
          Align(
            alignment: Alignment.centerLeft,
            child: FilterChip(
              key: ValueKey('$prefix-booster'),
              label: Text(l10n.compBoosterEnergy),
              selected: m.boosterEnergy,
              onSelected: (v) => setState(() => m.boosterEnergy = v),
            ),
          ),
        if (m.build.battleAbility == 'slowstart')
          Align(
            alignment: Alignment.centerLeft,
            child: FilterChip(
              key: ValueKey('$prefix-slowstart'),
              label: Text(l10n.compSlowStart),
              selected: m.slowStart,
              onSelected: (v) => setState(() => m.slowStart = v),
            ),
          ),
        Row(
          children: [
            Text('${l10n.compHp} ${m.hpPercent}%'),
            Expanded(
              child: Slider(
                key: ValueKey('$prefix-hp'),
                value: m.hpPercent.toDouble(),
                min: 1,
                max: 100,
                onChanged: (v) => setState(() => m.hpPercent = v.round()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // --- Resultado -----------------------------------------------------------

  Widget _result(BuildContext context, _Calc? c) {
    final l10n = context.l10n;
    final box = BoxDecoration(
      color: context.colors.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: context.colors.primary.withValues(alpha: 0.35)),
    );
    if (c == null) {
      return Container(
        key: const ValueKey('damage-result'),
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: box,
        child: Text(l10n.compPickMove, style: context.text.titleMedium),
      );
    }
    final r = c.r;
    String pct(double v) => v.toStringAsFixed(1);
    final hp = r.defenderHp.toDouble(), maxHp = r.defenderMaxHp.toDouble();
    final cur = maxHp == 0 ? 0.0 : hp / maxHp;
    final low = maxHp == 0 ? 0.0 : (hp - r.max.clamp(0, r.defenderHp)) / maxHp;
    final high = maxHp == 0 ? 0.0 : (hp - r.min.clamp(0, r.defenderHp)) / maxHp;
    final dsp = c.d.build.battleSpecies ?? c.d.build.species;
    return Container(
      key: const ValueKey('damage-result'),
      padding: const EdgeInsets.all(12),
      decoration: box,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (dsp?.iconKey case (final k, final f))
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: SpeciesAvatar(species: k, form: f, game: GameVersion.scarletViolet, size: 40),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _koLabel(r),
                      key: const ValueKey('damage-ko'),
                      style: context.text.titleMedium!.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      r.immune ? l10n.compNoEffect : '${pct(r.percent(r.min))} – ${pct(r.percent(r.max))}%',
                      key: const ValueKey('damage-percent'),
                      style: context.text.titleSmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _HpBar(key: const ValueKey('damage-hpbar'), current: cur, low: low, high: high),
          if (!r.immune)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.compDamageRange(r.defenderMaxHp, r.max, r.min),
                key: const ValueKey('damage-range'),
                style: context.text.bodySmall,
              ),
            ),
        ],
      ),
    );
  }

  Widget _details(BuildContext context, _Calc c) {
    final l10n = context.l10n;
    final r = c.r;
    final text = championsDamageText(c.a, c.d, c.move, c.field, r, es: false);
    final muted = context.text.bodySmall!.copyWith(color: context.tokens.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: SelectableText(
                text,
                key: const ValueKey('damage-text'),
                style: context.text.bodyMedium!.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ),
            IconButton(
              tooltip: l10n.toolsCopy,
              onPressed: () => copyText(context, text),
              icon: const Icon(Icons.copy_rounded, size: 20),
            ),
          ],
        ),
        if (r.hits > 1 || r.hitChances.isNotEmpty)
          Text(r.hitChances.isNotEmpty ? l10n.compHitsVariable : l10n.compHits(r.hits), style: context.text.bodySmall),
        if (!r.immune && r.hitChances.isEmpty) Text('${l10n.compRolls}: ${r.rolls.join(', ')}', style: muted),
        if (r.unsupported.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l10n.compNotConsidered(
                r.unsupported.map((n) => ChampionsDex.localizedName(n, context.dataLang)).join(', '),
              ),
              key: const ValueKey('damage-not-considered'),
              style: muted,
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(l10n.compDamageLimits, style: muted),
        ),
      ],
    );
  }

  static String _weatherName(BuildContext context, ChampionsWeather w) => switch (w) {
    ChampionsWeather.none => context.l10n.compNone,
    ChampionsWeather.sun => context.l10n.compSun,
    ChampionsWeather.rain => context.l10n.compRain,
    ChampionsWeather.sand => context.l10n.compSand,
    ChampionsWeather.snow => context.l10n.compSnow,
  };

  static String _terrainName(BuildContext context, ChampionsTerrain t) => switch (t) {
    ChampionsTerrain.none => context.l10n.compNone,
    ChampionsTerrain.electric => context.l10n.compElectricTerrain,
    ChampionsTerrain.grassy => context.l10n.compGrassyTerrain,
    ChampionsTerrain.psychic => context.l10n.compPsychicTerrain,
    ChampionsTerrain.misty => context.l10n.compMistyTerrain,
  };
}

typedef _Calc = ({ChampionsMove move, ChampionsSide a, ChampionsSide d, ChampionsField field, ChampionsDamageResult r});

/// Barra de PS del defensor: color = lo que queda seguro, banda naranja = el
/// margen entre la tirada mínima y la máxima, rojo oscuro = daño seguro.
class _HpBar extends StatelessWidget {
  const _HpBar({super.key, required this.current, required this.low, required this.high});
  final double current, low, high;

  @override
  Widget build(BuildContext context) {
    final track = context.colors.onSurface.withValues(alpha: 0.12);
    final green = low > 0.5 ? const Color(0xFF52C98A) : (low > 0.2 ? const Color(0xFFE6B84A) : const Color(0xFFE5645A));
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 18,
        child: LayoutBuilder(
          builder: (context, c) {
            Widget seg(double from, double to, Color col) => Positioned(
              left: c.maxWidth * from.clamp(0.0, 1.0),
              width: c.maxWidth * (to - from).clamp(0.0, 1.0),
              top: 0,
              bottom: 0,
              child: ColoredBox(color: col),
            );
            return Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: track)),
                seg(0, low, green),
                seg(low, high, const Color(0xFFF08A24)),
                seg(high, current, const Color(0xFF8E2B2B)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class TeamMemberPicker extends ConsumerWidget {
  const TeamMemberPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(teamsProvider);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.7,
      child: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (d) {
          final items = [
            for (final t in d.teams)
              for (final m in t.team.members)
                if (m.species != null) (t.team.name, m),
          ];
          if (items.isEmpty) return Center(child: Text(context.l10n.compNoTeamsToLoad));
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, i) {
              final (team, m) = items[i];
              final sp = m.battleSpecies ?? m.species!;
              return ListTile(
                key: ValueKey('team-pick-$i'),
                leading: sp.iconKey == null
                    ? null
                    : SpeciesAvatar(
                        species: sp.iconKey!.$1,
                        form: sp.iconKey!.$2,
                        game: GameVersion.scarletViolet,
                        size: 40,
                      ),
                title: Text(sp.name),
                subtitle: Text(team),
                onTap: () => Navigator.pop(context, m.copy()),
              );
            },
          );
        },
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({super.key, required this.label, required this.value, required this.onChanged});
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label, style: context.text.bodyMedium)),
      IconButton(onPressed: value <= -6 ? null : () => onChanged(value - 1), icon: const Icon(Icons.remove_rounded)),
      SizedBox(
        width: 36,
        child: Text(value > 0 ? '+$value' : '$value', textAlign: TextAlign.center, style: context.text.titleMedium),
      ),
      IconButton(onPressed: value >= 6 ? null : () => onChanged(value + 1), icon: const Icon(Icons.add_rounded)),
    ],
  );
}
