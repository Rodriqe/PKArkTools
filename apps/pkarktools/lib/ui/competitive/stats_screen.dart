import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pkcore/pkcore.dart';

import '../../data/team_store.dart';
import '../../data/update/champions_update.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/species_avatar.dart';
import '../dex/dex_tile.dart' show TypeChip;
import '../editor/pickers.dart';
import 'build_editor.dart';
import 'damage_screen.dart';
import 'stats_targets.dart';
import 'suggested_sets.dart';
import 'teams_screen.dart' show teamStoreProvider, teamsProvider;

/// Un set de ejemplo para empezar: el primero permitido (Garchomp si está).
ChampionsBuild defaultChampionsBuild() {
  final allowed = ChampionsDex.allowedSpecies();
  final s = allowed.firstWhere((x) => x.id == 'garchomp', orElse: () => allowed.first);
  return ChampionsBuild(speciesId: s.id, ability: s.abilities.isEmpty ? '' : s.abilities.first);
}

const _up = Color(0xFF2E9E5B);

/// Set que se manda a la calculadora de estadísticas desde otra pantalla
/// («Abrir en la calculadora de estadísticas»).
class StatsSeed extends Notifier<ChampionsBuild?> {
  @override
  ChampionsBuild? build() => null;

  void set(ChampionsBuild? b) => state = b;
}

final statsSeedProvider = NotifierProvider<StatsSeed, ChampionsBuild?>(StatsSeed.new);

/// Lleva [b] a la calculadora de estadísticas de Competitivo.
void openStatsCalc(BuildContext context, WidgetRef ref, ChampionsBuild b) {
  ref.read(statsSeedProvider.notifier).set(b.copy());
  context.go('/competitivo/estadisticas');
}

/// Calculadora de estadísticas de Competitivo (reglas de Champions): puntos,
/// naturaleza, barras, modificadores y objetivos que se resuelven solos.
class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  ChampionsBuild _build = defaultChampionsBuild();
  ChampionsMods _mods = ChampionsMods();
  List<SolverTarget> _targets = [];
  SolveResult? _result;

  /// Naturaleza elegida con toques: estadística ↑ y ↓ (null = neutra).
  int? _upStat;

  /// Miembro de Mis equipos del que viene (para «actualizar»).
  (StoredTeam, int)? _origin;

  /// Reparto A del comparador (puntos y naturaleza).
  ({List<int> sp, int nature})? _pinned;

  static const _tenthsUp = 11, _tenthsDown = 9;

  @override
  void initState() {
    super.initState();
    final seed = ref.read(statsSeedProvider);
    if (seed != null) {
      _build = seed;
      _mods = ChampionsMods(scarf: seed.item == 'choicescarf');
      _targets = [for (final j in seed.targets) ?SolverTarget.fromJson(j)];
      WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(statsSeedProvider.notifier).set(null));
    }
    _syncNature();
    _recalc();
  }

  int get _used => _build.sp.fold(0, (a, b) => a + b);
  int get _left => ChampionsStats.maxTotal - _used;

  void _syncNature() {
    _upStat = null;
    for (var i = 1; i < 6; i++) {
      final t = StatCalc.natureTenths(_build.nature, i);
      if (t == _tenthsUp) _upStat = i;
    }
  }

  /// Vuelve a resolver los objetivos (rápido: milisegundos).
  void _recalc() {
    if (_targets.isEmpty || _build.battleSpecies == null) {
      _result = null;
      return;
    }
    _result = ChampionsSolver.solve(_build, _mods, _targets);
  }

  void _touch([VoidCallback? f]) => setState(() {
    f?.call();
    _recalc();
  });

  void _load(ChampionsBuild b, {(StoredTeam, int)? origin}) => _touch(() {
    _build = b;
    _origin = origin;
    _mods = ChampionsMods(scarf: b.item == 'choicescarf');
    _targets = [for (final j in b.targets) ?SolverTarget.fromJson(j)];
    _syncNature();
  });

  Future<void> _fromArk() async {
    final b = await pickFromArk(context);
    if (b != null && mounted) _load(b);
  }

  Future<void> _fromShowdown() async {
    final list = await pasteFromShowdown(context);
    if (list != null && list.isNotEmpty && mounted) _load(list.first);
  }

  Future<void> _fromTeams() async {
    final data = await ref.read(teamsProvider.future);
    if (!mounted) return;
    final b = await showModalBottomSheet<ChampionsBuild>(context: context, builder: (_) => const TeamMemberPicker());
    if (b == null || !mounted) return;
    // De qué equipo y posición viene (por especie y puntos iguales).
    (StoredTeam, int)? origin;
    for (final t in data.teams) {
      for (final (i, m) in t.team.members.indexed) {
        if (origin == null &&
            m.speciesId == b.speciesId &&
            m.megaId == b.megaId &&
            _same(m.sp, b.sp) &&
            m.nature == b.nature) {
          origin = (t, i);
        }
      }
    }
    _load(b, origin: origin);
  }

  static bool _same(List<int> a, List<int> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _setSpecies(ChampionsSpecies s) => _touch(() {
    _build.speciesId = s.id;
    _build.megaId = '';
    _build.item = _build.item == 'choicescarf' ? '' : _build.item;
    _build.ability = s.abilities.isEmpty ? '' : s.abilities.first;
    _origin = null;
    // Los movimientos de los objetivos de daño dependen de la especie.
    for (final t in _targets) {
      if (t is KoTarget && (t.move == null || !ChampionsDex.canLearn(s, t.moveId))) {
        final l = damagingMoves(s);
        t.moveId = l.isEmpty ? '' : l.first.id;
      }
    }
  });

  /// Marca háptica suave al pasar por 0/16/32 con el deslizador (solo móvil).
  static bool get _hasHaptics =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  void _slideSp(int i, double raw) {
    final before = _build.sp[i];
    _setSp(i, raw.round());
    final after = _build.sp[i];
    if (after != before && (after == 0 || after == 16 || after == 32) && _hasHaptics) {
      HapticFeedback.selectionClick();
    }
  }

  /// Toque en el número: campo numérico validado (0 hasta lo que permiten los puntos que quedan).
  Future<void> _editSp(int i) async {
    final maxFit = (_build.sp[i] + _left).clamp(0, ChampionsStats.maxPerStat);
    final v = await showDialog<int>(
      context: context,
      builder: (_) => _SpDialog(initial: _build.sp[i], max: maxFit),
    );
    if (v != null) _setSp(i, v);
  }

  void _setSp(int i, int v) {
    final maxFit = (_build.sp[i] + _left).clamp(0, ChampionsStats.maxPerStat);
    setState(() {
      _build.setSp(i, v.clamp(0, maxFit));
      _build.spClamped = v > maxFit;
    });
  }

  void _setNature(int n) => _touch(() {
    _build.nature = n;
    _syncNature();
  });

  int _natureFor(int up, int down) {
    for (var n = 0; n < 25; n++) {
      if (StatCalc.natureTenths(n, up) == _tenthsUp && StatCalc.natureTenths(n, down) == _tenthsDown) return n;
    }
    return 0;
  }

  /// Toque en una estadística: la primera sube (↑), las siguientes bajan (↓);
  /// otro toque en la que sube la deja neutra.
  void _tapStat(int i) {
    if (i == 0) return;
    final base = _build.battleSpecies?.baseStats ?? List.filled(6, 0);
    int defaultDown(int up) {
      final c = [3, 1]..remove(up);
      if (c.length == 1) return c.first;
      return base[1] <= base[3] ? 1 : 3;
    }

    if (_upStat == null) {
      _setNature(_natureFor(i, defaultDown(i)));
    } else if (i == _upStat) {
      _setNature(0);
    } else {
      _setNature(_natureFor(_upStat!, i));
    }
  }

  void _preset(String name) {
    final s = _build.battleSpecies;
    final base = s?.baseStats ?? List.filled(6, 0);
    _touch(() {
      switch (name) {
        case 'fast':
          final phys = base[1] >= base[3];
          _build.sp = ChampionsSolver.preset(phys ? 'fast' : 'fastSpecial');
          _build.nature = RivalSpec.natureUp(5, {phys ? 1 : 3, 0});
        case 'reset':
          _build.sp = List.filled(6, 0);
          _build.nature = 0;
        default:
          _build.sp = ChampionsSolver.preset(name);
      }
      _syncNature();
    });
  }

  ChampionsBuild _export() {
    final b = _build.copy();
    b.targets = [for (final t in _targets) t.toJson()];
    if (_mods.scarf && b.megaId.isEmpty) b.item = 'choicescarf';
    return b;
  }

  // ---- acciones --------------------------------------------------------

  Future<void> _copyShowdown() async {
    await Clipboard.setData(ClipboardData(text: _export().toShowdown()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.toolsCopiedToClipboard)));
    }
  }

  Future<void> _saveToTeam() async {
    final store = ref.read(teamStoreProvider);
    final l10n = context.l10n;
    if (store == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.stNoTeamFolder)));
      return;
    }
    final data = await ref.read(teamsProvider.future);
    if (!mounted) return;
    final name = _build.species?.name ?? _build.speciesId;
    final choice = await showModalBottomSheet<(StoredTeam?, bool)>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.7),
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(title: Text(l10n.stSaveTeam, style: ctx.text.titleMedium)),
              if (_origin != null)
                ListTile(
                  key: const ValueKey('stats-save-update'),
                  leading: const Icon(Icons.sync_rounded),
                  title: Text(l10n.stUpdateIn(name, _origin!.$1.team.name)),
                  onTap: () => Navigator.pop(ctx, (_origin!.$1, true)),
                ),
              ListTile(
                key: const ValueKey('stats-save-new'),
                leading: const Icon(Icons.add_rounded),
                title: Text(l10n.compNewTeam),
                onTap: () => Navigator.pop(ctx, (null, false)),
              ),
              for (final (i, t) in data.teams.indexed)
                ListTile(
                  key: ValueKey('stats-save-team-$i'),
                  leading: const Icon(Icons.groups_rounded),
                  title: Text(
                    t.team.members.length >= ChampionsTeam.maxMembers
                        ? l10n.stTeamFull(t.team.name)
                        : l10n.stAddToTeam(t.team.name),
                  ),
                  enabled: t.team.members.length < ChampionsTeam.maxMembers,
                  onTap: () => Navigator.pop(ctx, (t, false)),
                ),
            ],
          ),
        ),
      ),
    );
    if (choice == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final member = _export();
      final StoredTeam saved;
      if (choice.$1 == null) {
        saved = await store.save(ChampionsTeam(name: l10n.compNewTeam, members: [member]));
      } else if (choice.$2 && _origin != null) {
        final t = choice.$1!;
        if (_origin!.$2 < t.team.members.length) {
          t.team.members[_origin!.$2] = member;
        } else {
          t.team.members.add(member);
        }
        saved = await store.save(t.team, previous: t);
      } else {
        final t = choice.$1!;
        t.team.members.add(member);
        saved = await store.save(t.team, previous: t);
        _origin = (saved, t.team.members.length - 1);
      }
      ref.invalidate(teamsProvider);
      messenger.showSnackBar(SnackBar(content: Text(l10n.stSavedIn(saved.team.name))));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('${l10n.compTeamSaveFailed} $e')));
    }
  }

  // ---- interfaz --------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    ref.watch(championsDataProvider);
    final l10n = context.l10n;
    final lang = context.dataLang;
    final s = _build.species;
    final bs = _build.battleSpecies;
    final base = bs?.baseStats ?? List.filled(6, 0);
    final stats = _build.stats;
    final eff = _mods.effective(stats);
    final problems = _build.problems(es: context.isSpanish);
    final megas = s == null ? const <ChampionsSpecies>[] : ChampionsDex.allowedMegas(s);
    final allowed = ChampionsDex.allowedSpecies();
    final index = s == null ? -1 : allowed.indexWhere((x) => x.id == s.id);
    final bst = base.fold(0, (a, b) => a + b);
    final pct = s == null ? 0 : (ChampionsSolver.speedPercentile(s) * 100).round();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.compStatsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
        children: [
          Text(
            l10n.compChampionsRules(ChampionsStats.maxPerStat, ChampionsStats.maxTotal),
            style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                key: const ValueKey('stats-from-ark'),
                onPressed: _fromArk,
                icon: const Icon(Icons.inventory_2_outlined),
                label: Text(l10n.compLoadFromArkShort),
              ),
              OutlinedButton.icon(
                key: const ValueKey('stats-suggested-set'),
                onPressed: () => showSuggestedSetsSheet(context, _build, () => _touch(() {
                  _mods = ChampionsMods(scarf: _build.item == 'choicescarf');
                  _syncNature();
                })),
                icon: const Icon(Icons.auto_awesome_rounded),
                label: Text(l10n.setsLoad),
              ),
              OutlinedButton.icon(
                key: const ValueKey('stats-from-teams'),
                onPressed: _fromTeams,
                icon: const Icon(Icons.groups_rounded),
                label: Text(l10n.compLoadFromTeams),
              ),
              OutlinedButton.icon(
                key: const ValueKey('stats-from-showdown'),
                onPressed: _fromShowdown,
                icon: const Icon(Icons.content_paste_rounded),
                label: Text(l10n.compPasteShowdown),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Cabecera: sprite, nombre, tipos, total base y percentil de Velocidad.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (bs?.iconKey case (final sp, final f))
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: SpeciesAvatar(species: sp, form: f, game: GameVersion.scarletViolet, size: 64),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SearchPicker(
                      key: const ValueKey('stats-species'),
                      label: l10n.compSpecies,
                      options: championsSpeciesOptions(context),
                      value: index,
                      wrap: true,
                      labelFor: (_) => bs?.name ?? '',
                      onSelected: (i) => _setSpecies(allowed[i]),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 4,
                      runSpacing: 2,
                      children: [
                        for (final t in bs?.types ?? const <String>[]) TypeChip(championsPokemonType(t), dense: true),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(l10n.stBst('$bst'), key: const ValueKey('stats-bst'), style: context.text.bodySmall),
                    Text(
                      l10n.stSpeedPct('$pct'),
                      key: const ValueKey('stats-speed-pct'),
                      style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
                    ),
                  ],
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
                  key: const ValueKey('stats-mega-none'),
                  label: Text(l10n.compNoMega),
                  selected: _build.megaId.isEmpty,
                  onSelected: (_) => _touch(() => _build.megaId = ''),
                ),
                for (final m in megas)
                  ChoiceChip(
                    key: ValueKey('stats-mega-${m.id}'),
                    label: Text(m.name),
                    selected: _build.megaId == m.id,
                    onSelected: (_) => _touch(() {
                      _build.megaId = m.id;
                      _build.item = m.megaStone;
                    }),
                  ),
              ],
            ),
          ],
          const Divider(height: 28),
          // Contador de puntos y presets.
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.stCounter('$_used', '${ChampionsStats.maxTotal}', '$_left'),
                  key: const ValueKey('stats-sp-total'),
                  style: context.text.titleMedium!.copyWith(color: _left < 0 ? context.colors.error : null),
                ),
              ),
            ],
          ),
          if (_build.spClamped)
            Text(
              l10n.compSpCapped,
              key: const ValueKey('stats-sp-capped'),
              style: context.text.bodySmall!.copyWith(color: context.colors.error),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final (k, label) in [
                ('fast', l10n.stPresetFast),
                ('tank', l10n.stPresetTank),
                ('balanced', l10n.stPresetBalanced),
                ('reset', l10n.stPresetReset),
              ])
                ActionChip(key: ValueKey('stats-preset-$k'), label: Text(label), onPressed: () => _preset(k)),
            ],
          ),
          const SizedBox(height: 8),
          Text(l10n.stNatureHint, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
          for (var i = 0; i < 6; i++) _statRow(context, i, base[i], stats[i], eff[i], lang),
          const SizedBox(height: 4),
          Text(l10n.stBarsLegend, style: context.text.labelSmall!.copyWith(color: context.tokens.muted)),
          const SizedBox(height: 10),
          DropdownButtonFormField<int>(
            key: ValueKey('stats-nature-${_build.nature}'),
            initialValue: _build.nature,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.stNatureClassic, isDense: true),
            items: [
              for (var n = 0; n < 25; n++)
                DropdownMenuItem(value: n, child: Text(_natureLabel(n, lang), softWrap: true)),
            ],
            onChanged: (n) => _setNature(n ?? 0),
          ),
          const Divider(height: 28),
          _modifiers(context, s, lang),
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
          const Divider(height: 28),
          StatsTargetsSection(
            me: _build,
            targets: _targets,
            result: _result,
            onChanged: () => _touch(),
            onApply: (sp) => _touch(() {
              _build.sp = [...sp];
            }),
          ),
          const Divider(height: 28),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                key: const ValueKey('stats-save-team'),
                onPressed: _saveToTeam,
                icon: const Icon(Icons.save_outlined),
                label: Text(l10n.stSaveTeam),
              ),
              FilledButton.tonalIcon(
                key: const ValueKey('stats-to-damage'),
                onPressed: () => openDamageCalc(context, ref, _export()),
                icon: const Icon(Icons.flash_on_rounded),
                label: Text(l10n.compUseInDamage),
              ),
              OutlinedButton.icon(
                key: const ValueKey('stats-compare'),
                onPressed: () => setState(() => _pinned = (sp: [..._build.sp], nature: _build.nature)),
                icon: const Icon(Icons.compare_arrows_rounded),
                label: Text(l10n.stCompare),
              ),
              OutlinedButton.icon(
                key: const ValueKey('stats-copy'),
                onPressed: _copyShowdown,
                icon: const Icon(Icons.copy_rounded),
                label: Text(l10n.stCopyShowdown),
              ),
            ],
          ),
          if (_pinned != null) _compare(context, bs, stats, lang),
        ],
      ),
    );
  }

  String _natureLabel(int n, DataLanguage lang) {
    final e = GameStrings.natureEffect(n);
    final name = GameStrings.nature(n, lang);
    if (e == null) return name;
    return '$name (+${Legality.statName(e.$1, lang)} −${Legality.statName(e.$2, lang)})';
  }

  Color _natureColor(BuildContext context, int i) => switch (StatCalc.natureTenths(_build.nature, i)) {
    _tenthsUp => _up,
    _tenthsDown => context.colors.error,
    _ => context.colors.primary,
  };

  Widget _statRow(BuildContext context, int i, int base, int final_, int eff, DataLanguage lang) {
    final tenths = StatCalc.natureTenths(_build.nature, i);
    final color = _natureColor(context, i);
    final sp = _build.sp[i];
    final maxFit = (sp + _left).clamp(0, ChampionsStats.maxPerStat);
    final label = Legality.statName(i, lang);
    final num = context.text.titleMedium!.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: 84,
                child: InkWell(
                  key: ValueKey('stats-nature-tap-$i'),
                  borderRadius: BorderRadius.circular(6),
                  onTap: i == 0 ? null : () => _tapStat(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            label,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: tenths == 10 ? null : color, fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (tenths != 10)
                          Icon(
                            tenths == _tenthsUp ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                            key: ValueKey('stats-nature-arrow-$i'),
                            size: 14,
                            color: color,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _StatBar(key: ValueKey('stats-bar-$i'), base: base, value: final_, color: color),
              ),
              SizedBox(
                width: 56,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('$final_', key: ValueKey('stats-stat-$i'), style: num),
                    if (eff != final_)
                      Text(
                        '→ $eff',
                        key: ValueKey('stats-eff-$i'),
                        style: context.text.labelSmall!.copyWith(color: context.colors.primary),
                      ),
                  ],
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(
              context,
            ).copyWith(trackHeight: 3, overlayShape: const RoundSliderOverlayShape(overlayRadius: 14)),
            child: Slider(
              key: ValueKey('stats-slider-$i'),
              value: sp.toDouble(),
              min: 0,
              max: ChampionsStats.maxPerStat.toDouble(),
              divisions: ChampionsStats.maxPerStat,
              label: '$sp',
              onChanged: (v) => _slideSp(i, v),
            ),
          ),
          Row(
            children: [
              Text('$base', style: context.text.labelSmall!.copyWith(color: context.tokens.muted)),
              const Spacer(),
              _StepButton(
                key: ValueKey('stats-minus-$i'),
                icon: Icons.remove_rounded,
                onTap: sp > 0 ? () => _setSp(i, sp - 1) : null,
                onLong: sp > 0 ? () => _setSp(i, sp - 4) : null,
              ),
              SizedBox(
                width: 40,
                child: InkWell(
                  key: ValueKey('stats-sp-tap-$i'),
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => _editSp(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text('$sp', key: ValueKey('stats-sp-$i'), textAlign: TextAlign.center, style: num),
                  ),
                ),
              ),
              _StepButton(
                key: ValueKey('stats-plus-$i'),
                icon: Icons.add_rounded,
                onTap: sp < maxFit ? () => _setSp(i, sp + 1) : null,
                onLong: sp < maxFit ? () => _setSp(i, sp + 4) : null,
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 52,
                child: OutlinedButton(
                  key: ValueKey('stats-max-$i'),
                  style: OutlinedButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(52, 36)),
                  onPressed: sp == maxFit ? null : () => _setSp(i, maxFit),
                  child: Text('$maxFit'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _modifiers(BuildContext context, ChampionsSpecies? s, DataLanguage lang) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.stModifiers, style: context.text.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            if (ChampionsDex.item('choicescarf') != null)
              FilterChip(
                key: const ValueKey('stats-mod-scarf'),
                label: Text(l10n.stScarf),
                selected: _mods.scarf,
                onSelected: (v) => _touch(() => _mods.scarf = v),
              ),
          ],
        ),
        ExpansionTile(
          key: const ValueKey('stats-stages'),
          tilePadding: EdgeInsets.zero,
          title: Text(l10n.stStages),
          children: [
            for (var i = 1; i < 6; i++)
              Row(
                children: [
                  Expanded(child: Text(Legality.statName(i, lang))),
                  IconButton(
                    key: ValueKey('stats-stage-minus-$i'),
                    onPressed: _mods.stages[i] <= -6 ? null : () => _touch(() => _mods.stages[i]--),
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  SizedBox(
                    width: 36,
                    child: Text(
                      _mods.stages[i] > 0 ? '+${_mods.stages[i]}' : '${_mods.stages[i]}',
                      key: ValueKey('stats-stage-$i'),
                      textAlign: TextAlign.center,
                      style: context.text.titleMedium,
                    ),
                  ),
                  IconButton(
                    key: ValueKey('stats-stage-plus-$i'),
                    onPressed: _mods.stages[i] >= 6 ? null : () => _touch(() => _mods.stages[i]++),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  Widget _compare(BuildContext context, ChampionsSpecies? bs, List<int> statsB, DataLanguage lang) {
    final l10n = context.l10n;
    final a = _pinned!;
    final base = bs?.baseStats ?? List.filled(6, 0);
    final statsA = ChampionsStats.all(base: base, sp: a.sp, nature: a.nature, shedinja: bs?.num == 292);
    final totalA = a.sp.fold(0, (x, y) => x + y);
    final tt = context.text.bodyMedium!.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return Card(
      key: const ValueKey('stats-compare-card'),
      margin: const EdgeInsets.only(top: 14),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(l10n.stCompare, style: context.text.titleSmall)),
                TextButton(
                  key: const ValueKey('stats-compare-pin'),
                  onPressed: () => setState(() => _pinned = (sp: [..._build.sp], nature: _build.nature)),
                  child: Text(l10n.stPin),
                ),
                IconButton(
                  key: const ValueKey('stats-compare-close'),
                  tooltip: l10n.stClose,
                  onPressed: () => setState(() => _pinned = null),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Text(l10n.stCompareHint, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
            const SizedBox(height: 8),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(1.6),
                1: FlexColumnWidth(),
                2: FlexColumnWidth(),
                3: FixedColumnWidth(44),
              },
              children: [
                TableRow(
                  children: [
                    const SizedBox.shrink(),
                    Text(l10n.stCompareA, style: context.text.labelSmall, textAlign: TextAlign.right),
                    Text(l10n.stCompareB, style: context.text.labelSmall, textAlign: TextAlign.right),
                    const SizedBox.shrink(),
                  ],
                ),
                for (var i = 0; i < 6; i++)
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(Legality.statName(i, lang), overflow: TextOverflow.ellipsis),
                      ),
                      Text('${statsA[i]}', key: ValueKey('stats-cmp-a-$i'), textAlign: TextAlign.right, style: tt),
                      Text('${statsB[i]}', key: ValueKey('stats-cmp-b-$i'), textAlign: TextAlign.right, style: tt),
                      Text(
                        statsB[i] == statsA[i] ? '' : '${statsB[i] > statsA[i] ? '+' : ''}${statsB[i] - statsA[i]}',
                        textAlign: TextAlign.right,
                        style: tt.copyWith(color: statsB[i] > statsA[i] ? _up : context.colors.error),
                      ),
                    ],
                  ),
                TableRow(
                  children: [
                    Text('SP', style: context.text.labelSmall),
                    Text('$totalA', textAlign: TextAlign.right, style: tt),
                    Text('$_used', textAlign: TextAlign.right, style: tt),
                    const SizedBox.shrink(),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Barra de una estadística: clara = base, de color = final a nivel 50.
class _StatBar extends StatelessWidget {
  const _StatBar({super.key, required this.base, required this.value, required this.color});
  final int base, value;
  final Color color;

  static const _scale = 360.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final w = c.maxWidth;
      return SizedBox(
        height: 14,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(color: context.tokens.sunken, borderRadius: BorderRadius.circular(7)),
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: w * (base / _scale).clamp(0.0, 1.0),
              child: DecoratedBox(
                decoration: BoxDecoration(color: color.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(7)),
              ),
            ),
            Positioned(
              left: 0,
              top: 3,
              bottom: 3,
              width: w * (value / _scale).clamp(0.0, 1.0),
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _StepButton extends StatelessWidget {
  const _StepButton({super.key, required this.icon, required this.onTap, required this.onLong});
  final IconData icon;
  final VoidCallback? onTap, onLong;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onLongPress: onLong,
    child: IconButton.filledTonal(
      onPressed: onTap,
      icon: Icon(icon),
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints.tightFor(width: 40, height: 40),
    ),
  );
}

/// Diálogo para escribir los puntos de una estadística (0 … [max]).
class _SpDialog extends StatefulWidget {
  const _SpDialog({required this.initial, required this.max});
  final int initial, max;

  @override
  State<_SpDialog> createState() => _SpDialogState();
}

class _SpDialogState extends State<_SpDialog> {
  late final TextEditingController _ctl = TextEditingController(text: '${widget.initial}');
  String? _error;

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _submit() {
    final n = int.tryParse(_ctl.text.trim());
    if (n == null || n < 0 || n > widget.max) {
      setState(() => _error = context.l10n.stSpRange(widget.max));
      return;
    }
    Navigator.pop(context, n);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final m = MaterialLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.stSpEditTitle),
      content: TextField(
        key: const ValueKey('stats-sp-field'),
        controller: _ctl,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
        decoration: InputDecoration(helperText: l10n.stSpRange(widget.max), errorText: _error),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(m.cancelButtonLabel)),
        FilledButton(key: const ValueKey('stats-sp-ok'), onPressed: _submit, child: Text(m.okButtonLabel)),
      ],
    );
  }
}
