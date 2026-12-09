import 'package:flutter/material.dart';
import 'package:pkcore/pkcore.dart';

import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/species_avatar.dart';
import '../dex/dex_tile.dart' show TypeChip;
import '../editor/pickers.dart';
import 'build_editor.dart' show championsPokemonType, championsSpeciesOptions, moveSummary;
import 'damage_screen.dart' show TeamMemberPicker;
import 'mega_ability.dart';
import 'team_coverage_screen.dart' show championsSpeciesLabel;

String _weatherName(BuildContext c, ChampionsWeather w) => switch (w) {
  ChampionsWeather.none => c.l10n.compNone,
  ChampionsWeather.sun => c.l10n.compSun,
  ChampionsWeather.rain => c.l10n.compRain,
  ChampionsWeather.sand => c.l10n.compSand,
  ChampionsWeather.snow => c.l10n.compSnow,
};

ChampionsField _field(
  ChampionsField f, {
  bool? doubles,
  bool? spread,
  ChampionsWeather? weather,
  bool? helpingHand,
  bool? crit,
}) => ChampionsField(
  doubles: doubles ?? f.doubles,
  weather: weather ?? f.weather,
  terrain: f.terrain,
  reflect: f.reflect,
  lightScreen: f.lightScreen,
  auroraVeil: f.auroraVeil,
  helpingHand: helpingHand ?? f.helpingHand,
  attackerTailwind: f.attackerTailwind,
  defenderTailwind: f.defenderTailwind,
  crit: crit ?? f.crit,
  spread: spread ?? f.spread,
);

/// Movimientos de daño que la calculadora sabe calcular.
List<ChampionsMove> damagingMoves(ChampionsSpecies s) => [
  for (final m in ChampionsDex.learnset(s))
    if (ChampionsDamage.moveSupported(m)) m,
];

/// Nombre corto de un objetivo («Superar a Garchomp»).
String targetLabel(BuildContext context, SolverTarget t) {
  final l10n = context.l10n;
  String who(RivalSpec r) {
    final s = r.battleSpecies;
    return s == null ? '' : ' · ${championsSpeciesLabel(context, s)}';
  }

  return switch (t) {
    OutspeedTarget() => '${l10n.stOutspeed}${who(t.rival)}',
    SurviveTarget() => '${l10n.stSurvive}${who(t.attacker)}',
    KoTarget() => '${l10n.stKo}${who(t.rival)}',
  };
}

/// Un objetivo nuevo con valores razonables.
SolverTarget newTarget(String kind, ChampionsBuild me) {
  final allowed = ChampionsDex.allowedSpecies();
  final first = allowed.firstWhere((s) => s.id == 'garchomp', orElse: () => allowed.first);
  final rival = RivalSpec(speciesId: first.id, ability: '');
  String firstMove(ChampionsSpecies? s) {
    final l = s == null ? const <ChampionsMove>[] : damagingMoves(s);
    return l.isEmpty ? '' : l.first.id;
  }

  return switch (kind) {
    'survive' => SurviveTarget(attacker: rival, moveId: firstMove(first)),
    'ko' => KoTarget(rival: rival, moveId: firstMove(me.species)),
    _ => OutspeedTarget(rival: rival),
  };
}

/// Sección «Objetivos» de la calculadora: editor de cada objetivo y el
/// resultado del solucionador.
class StatsTargetsSection extends StatelessWidget {
  const StatsTargetsSection({
    super.key,
    required this.me,
    required this.targets,
    required this.result,
    required this.onChanged,
    required this.onApply,
  });
  final ChampionsBuild me;
  final List<SolverTarget> targets;
  final SolveResult? result;

  /// Algo cambió (hay que volver a calcular).
  final VoidCallback onChanged;
  final void Function(List<int> sp) onApply;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.stTargets, style: context.text.titleMedium)),
            PopupMenuButton<String>(
              key: const ValueKey('stats-add-target'),
              tooltip: l10n.stAddTarget,
              onSelected: (k) {
                targets.add(newTarget(k, me));
                onChanged();
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'outspeed',
                  key: const ValueKey('stats-add-outspeed'),
                  child: Text(l10n.stOutspeed),
                ),
                PopupMenuItem(value: 'survive', key: const ValueKey('stats-add-survive'), child: Text(l10n.stSurvive)),
                PopupMenuItem(value: 'ko', key: const ValueKey('stats-add-ko'), child: Text(l10n.stKo)),
              ],
              child: Chip(avatar: const Icon(Icons.add_rounded, size: 18), label: Text(l10n.stAddTarget)),
            ),
          ],
        ),
        Text(l10n.stTargetsHelp, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
        for (final (i, t) in targets.indexed)
          _TargetCard(
            key: ValueKey('stats-target-$i-${t.kind}'),
            index: i,
            target: t,
            me: me,
            check: result != null && i < result!.checks.length ? result!.checks[i] : null,
            result: result,
            onRemove: () {
              targets.removeAt(i);
              onChanged();
            },
            onChanged: onChanged,
          ),
        if (targets.isNotEmpty && result != null) _Summary(targets: targets, result: result!, onApply: onApply),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.targets, required this.result, required this.onApply});
  final List<SolverTarget> targets;
  final SolveResult result;
  final void Function(List<int>) onApply;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String names(List<int> ix) => ix.map((i) => '${i + 1}. ${targetLabel(context, targets[i])}').join('; ');
    final lines = <String>[];
    final r = result;
    if (r.ok) {
      lines.add(l10n.stAllMet('${r.total}', '${ChampionsStats.maxTotal - r.total}'));
    } else {
      lines.add(l10n.stFail('${ChampionsStats.maxTotal}'));
      if (r.impossible.isNotEmpty) lines.add(l10n.stImpossible(names(r.impossible)));
      if (r.conflicts.isNotEmpty) lines.add(l10n.stConflict('${ChampionsStats.maxTotal}', names(r.conflicts)));
    }
    return Card(
      key: const ValueKey('stats-summary'),
      margin: const EdgeInsets.only(top: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  r.ok ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                  color: r.ok ? const Color(0xFF2E9E5B) : context.colors.error,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(lines.first, key: const ValueKey('stats-summary-text'))),
              ],
            ),
            for (final x in lines.skip(1))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(x, style: context.text.bodySmall),
              ),
            if (r.sp != null && r.sp!.any((v) => v > 0)) ...[
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                key: const ValueKey('stats-apply'),
                onPressed: () => onApply(r.sp!),
                icon: const Icon(Icons.done_all_rounded),
                label: Text(l10n.stApply),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TargetCard extends StatelessWidget {
  const _TargetCard({
    super.key,
    required this.index,
    required this.target,
    required this.me,
    required this.check,
    required this.result,
    required this.onRemove,
    required this.onChanged,
  });
  final int index;
  final SolverTarget target;
  final ChampionsBuild me;
  final TargetCheck? check;
  final SolveResult? result;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  String get p => 'stats-t$index';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = target;
    return Card(
      margin: const EdgeInsets.only(top: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${index + 1}. ${switch (t) {
                      OutspeedTarget() => l10n.stOutspeed,
                      SurviveTarget() => l10n.stSurvive,
                      KoTarget() => l10n.stKo,
                    }}',
                    style: context.text.titleSmall,
                  ),
                ),
                IconButton(
                  key: ValueKey('$p-remove'),
                  tooltip: l10n.stRemove,
                  onPressed: onRemove,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            switch (t) {
              OutspeedTarget() => _outspeed(context, t),
              SurviveTarget() => _survive(context, t),
              KoTarget() => _ko(context, t),
            },
            const SizedBox(height: 8),
            _ResultLine(prefix: p, text: _resultText(context), ok: _met),
          ],
        ),
      ),
    );
  }

  // ---- resultado ------------------------------------------------------

  bool get _met => check?.possible ?? false;

  String _resultText(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.dataLang;
    final c = check;
    if (c == null) return '';
    final t = target;
    String pct(Object? v) => (v! as double).toStringAsFixed(1);
    List<int>? mine() {
      final sp = result?.sp;
      if (sp != null && result!.ok) return sp;
      if (c.options.isEmpty) return null;
      final best = [...c.options]..sort((a, b) => a.fold(0, (x, y) => x + y).compareTo(b.fold(0, (x, y) => x + y)));
      return best.first;
    }

    switch (t) {
      case OutspeedTarget():
        final rv = '${c.info['rival']}', mn = '${c.info['mine']}';
        if (t.trickRoom) {
          return c.possible ? l10n.stTrickOk(mn, rv, '${c.info['maxSp']}') : l10n.stTrickNo(mn, rv);
        }
        if (c.possible) return l10n.stOutspeedOk('${mine()![5]}', mn, rv);
        final fixes = (c.info['fixes'] as List?) ?? const [];
        final base = l10n.stOutspeedNo(mn, rv);
        if (fixes.isEmpty) return base;
        final opts = [
          for (final f in fixes.cast<Map<String, Object?>>())
            l10n.stFixPoints(
              [
                if (f['nature'] == true) l10n.stFixNature,
                if (f['scarf'] == true) l10n.stScarf,
                if (f['tailwind'] == true) l10n.stMyTailwind,
              ].join(' + '),
              '${f['points']}',
            ),
        ];
        return '$base. ${l10n.stSuggest(opts.join(' / '))}';
      case SurviveTarget():
        if (t.move == null || !ChampionsDamage.moveSupported(t.move!)) return l10n.stNoMove;
        final stat = Legality.statName(c.info['stat'] as int? ?? t.defStat, lang);
        if (!c.possible) return l10n.stSurviveNo(stat, pct(c.info['min']), pct(c.info['max']));
        final o = mine()!;
        return l10n.stSurviveOk('${o[0]}', '${o[t.defStat]}', stat, '${o[0] + o[t.defStat]}');
      case KoTarget():
        if (t.move == null || !ChampionsDamage.moveSupported(t.move!)) return l10n.stNoMove;
        final stat = Legality.statName(t.offStat, lang);
        if (!c.possible) return l10n.stKoNo(pct(c.info['min']), pct(c.info['max']));
        return l10n.stKoOk('${mine()![t.offStat]}', stat);
    }
  }

  // ---- editores --------------------------------------------------------

  Widget _outspeed(BuildContext context, OutspeedTarget t) {
    final l10n = context.l10n;
    final refs = [
      (SpeedRef.min, l10n.stRefMin),
      (SpeedRef.neutral0, l10n.stRefNeutral0),
      (SpeedRef.neutral32, l10n.stRefNeutral32),
      (SpeedRef.max, l10n.stRefMax),
      (SpeedRef.exact, l10n.stRefExact),
      if (t.rival.build != null) (SpeedRef.build, l10n.stRefBuild),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RivalEditor(
          prefix: p,
          spec: t.rival,
          label: l10n.stRival,
          showSpread: false,
          showAbility: false,
          onChanged: () {
            if (t.rival.kind == SpreadKind.build && t.rival.build != null) {
              t.ref = SpeedRef.build;
              t.rivalScarf = t.rival.build!.item == 'choicescarf';
            } else if (t.ref == SpeedRef.build) {
              t.ref = SpeedRef.neutral32;
            }
            onChanged();
          },
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<SpeedRef>(
          key: ValueKey('$p-ref-${t.ref.name}'),
          initialValue: t.ref,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.stRefLabel, isDense: true),
          items: [for (final (v, label) in refs) DropdownMenuItem(value: v, child: Text(label))],
          onChanged: (v) {
            t.ref = v ?? t.ref;
            onChanged();
          },
        ),
        if (t.ref == SpeedRef.exact)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _IntField(
              key: ValueKey('$p-exact'),
              label: l10n.stExactSpeed,
              value: t.exact,
              onChanged: (v) {
                t.exact = v;
                onChanged();
              },
            ),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            _chip('$p-my-scarf', l10n.stMyScarf, t.selfScarf, (v) => t.selfScarf = v),
            _chip('$p-my-tw', l10n.stMyTailwind, t.selfTailwind, (v) => t.selfTailwind = v),
            _chip('$p-rv-scarf', l10n.stRivalScarf, t.rivalScarf, (v) => t.rivalScarf = v),
            _chip('$p-rv-tw', l10n.stRivalTailwind, t.rivalTailwind, (v) => t.rivalTailwind = v),
            _chip('$p-tr', l10n.stTrickRoom, t.trickRoom, (v) => t.trickRoom = v),
          ],
        ),
      ],
    );
  }

  Widget _chip(String key, String label, bool value, void Function(bool) set) => FilterChip(
    key: ValueKey(key),
    label: Text(label),
    selected: value,
    onSelected: (v) {
      set(v);
      onChanged();
    },
  );

  Widget _moveField(
    BuildContext context,
    String key,
    ChampionsSpecies? s,
    String moveId,
    void Function(String) set, {
    String? label,
  }) {
    final lang = context.dataLang;
    final moves = s == null ? const <ChampionsMove>[] : damagingMoves(s);
    final es = context.isSpanish;
    return SearchPicker(
      key: ValueKey(key),
      label: label ?? context.l10n.compMove,
      wrap: true,
      options: [
        for (final m in moves)
          PickOption(
            m.index + 1,
            ChampionsDex.moveName(m, lang),
            subtitle: moveSummary(m, es),
            trailing: TypeChip(championsPokemonType(m.type), dense: true),
          ),
      ],
      value: moveId.isEmpty ? 0 : (ChampionsDex.move(moveId)?.index ?? -1) + 1,
      onSelected: (v) {
        set(v == 0 ? '' : ChampionsDex.allMoves[v - 1].id);
        onChanged();
      },
    );
  }

  Widget _fieldChips(BuildContext context, ChampionsField f, void Function(ChampionsField) set, {bool help = true}) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            _chip('$p-doubles', l10n.compDoubles, f.doubles, (v) => set(_field(f, doubles: v))),
            if (f.doubles) _chip('$p-spread', l10n.compSpread, f.spread, (v) => set(_field(f, spread: v))),
            if (help) _chip('$p-hh', l10n.compHelpingHand, f.helpingHand, (v) => set(_field(f, helpingHand: v))),
            _chip('$p-crit', l10n.compCrit, f.crit, (v) => set(_field(f, crit: v))),
          ],
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<ChampionsWeather>(
          key: ValueKey('$p-weather-${f.weather.name}'),
          initialValue: f.weather,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.compWeather, isDense: true),
          items: [
            for (final w in ChampionsWeather.values) DropdownMenuItem(value: w, child: Text(_weatherName(context, w))),
          ],
          onChanged: (w) {
            set(_field(f, weather: w ?? ChampionsWeather.none));
            onChanged();
          },
        ),
      ],
    );
  }

  Widget _survive(BuildContext context, SurviveTarget t) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RivalEditor(
          prefix: p,
          spec: t.attacker,
          label: l10n.stAttacker,
          onChanged: () {
            // Si el atacante cambia, su movimiento tiene que poder aprenderlo.
            final s = t.attacker.battleSpecies;
            if (s != null && (t.move == null || !ChampionsDex.canLearn(s, t.moveId))) {
              final l = damagingMoves(s);
              t.moveId = l.isEmpty ? '' : l.first.id;
            }
            onChanged();
          },
        ),
        const SizedBox(height: 10),
        _moveField(context, '$p-move', t.attacker.battleSpecies, t.moveId, (v) => t.moveId = v),
        const SizedBox(height: 8),
        _fieldChips(context, t.field, (f) => t.field = f),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            _chip('$p-intimidate', l10n.stIntimidate, t.intimidate, (v) => t.intimidate = v),
            ChoiceChip(
              key: ValueKey('$p-always'),
              label: Text(l10n.stAlways),
              selected: !t.fifteenOf16,
              onSelected: (_) {
                t.fifteenOf16 = false;
                onChanged();
              },
            ),
            ChoiceChip(
              key: ValueKey('$p-fifteen'),
              label: Text(l10n.stFifteen),
              selected: t.fifteenOf16,
              onSelected: (_) {
                t.fifteenOf16 = true;
                onChanged();
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _ko(BuildContext context, KoTarget t) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RivalEditor(prefix: p, spec: t.rival, label: l10n.stRival, onChanged: onChanged),
        const SizedBox(height: 10),
        _moveField(context, '$p-move', me.battleSpecies, t.moveId, (v) => t.moveId = v),
        const SizedBox(height: 8),
        _fieldChips(context, t.field, (f) => t.field = f, help: false),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              key: ValueKey('$p-ohko'),
              label: Text(l10n.stOhko),
              selected: t.uses == 1,
              onSelected: (_) {
                t.uses = 1;
                onChanged();
              },
            ),
            ChoiceChip(
              key: ValueKey('$p-2hko'),
              label: Text(l10n.stTwoHit),
              selected: t.uses == 2,
              onSelected: (_) {
                t.uses = 2;
                onChanged();
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _ResultLine extends StatelessWidget {
  const _ResultLine({required this.prefix, required this.text, required this.ok});
  final String prefix;
  final String text;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          ok ? Icons.check_rounded : Icons.close_rounded,
          size: 18,
          color: ok ? const Color(0xFF2E9E5B) : context.colors.error,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, key: ValueKey('$prefix-result'), style: context.text.bodyMedium),
        ),
      ],
    );
  }
}

/// Un número entero editable.
class _IntField extends StatefulWidget {
  const _IntField({super.key, required this.label, required this.value, required this.onChanged});
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  State<_IntField> createState() => _IntFieldState();
}

class _IntFieldState extends State<_IntField> {
  late final _c = TextEditingController(text: '${widget.value}');

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _c,
    keyboardType: TextInputType.number,
    decoration: InputDecoration(labelText: widget.label, isDense: true),
    onChanged: (v) {
      final n = int.tryParse(v);
      if (n != null) widget.onChanged(n.clamp(1, 999));
    },
  );
}

/// Rival: especie (o miembro de Mis equipos), Mega, reparto y habilidad.
class _RivalEditor extends StatelessWidget {
  const _RivalEditor({
    required this.prefix,
    required this.spec,
    required this.label,
    required this.onChanged,
    this.showSpread = true,
    this.showAbility = true,
  });
  final String prefix;
  final RivalSpec spec;
  final String label;
  final VoidCallback onChanged;
  final bool showSpread;
  final bool showAbility;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.dataLang;
    final allowed = ChampionsDex.allowedSpecies();
    final base = spec.species;
    final index = base == null ? -1 : allowed.indexWhere((x) => x.id == base.id);
    final bs = spec.battleSpecies;
    final megas = base == null || spec.kind == SpreadKind.build
        ? const <ChampionsSpecies>[]
        : ChampionsDex.allowedMegas(base);
    final kinds = [
      (SpreadKind.max, l10n.stSpreadMax),
      (SpreadKind.neutral, l10n.stSpreadNeutral),
      (SpreadKind.none, l10n.stSpreadNone),
      if (spec.build != null) (SpreadKind.build, l10n.stSpreadBuild),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (bs?.iconKey case (final s, final f))
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SpeciesAvatar(species: s, form: f, game: GameVersion.scarletViolet, size: 40),
              ),
            Expanded(
              child: SearchPicker(
                key: ValueKey('$prefix-rival'),
                label: label,
                options: championsSpeciesOptions(context),
                value: index,
                wrap: true,
                labelFor: (_) => base == null ? '' : championsSpeciesLabel(context, base),
                onSelected: (i) {
                  spec.speciesId = allowed[i].id;
                  spec.megaId = '';
                  spec.ability = '';
                  if (spec.kind == SpreadKind.build) spec.kind = SpreadKind.max;
                  spec.build = null;
                  onChanged();
                },
              ),
            ),
            IconButton(
              key: ValueKey('$prefix-from-team'),
              tooltip: l10n.stPickFromTeams,
              icon: const Icon(Icons.groups_rounded),
              onPressed: () async {
                final b = await showModalBottomSheet<ChampionsBuild>(
                  context: context,
                  builder: (_) => const TeamMemberPicker(),
                );
                if (b == null) return;
                spec
                  ..speciesId = b.speciesId
                  ..megaId = b.megaId
                  ..ability = b.ability
                  ..build = b
                  ..kind = SpreadKind.build;
                onChanged();
              },
            ),
          ],
        ),
        if (megas.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  key: ValueKey('$prefix-rival-mega-none'),
                  label: Text(l10n.compNoMega),
                  selected: spec.megaId.isEmpty,
                  onSelected: (_) {
                    spec.megaId = '';
                    spec.ability = '';
                    onChanged();
                  },
                ),
                for (final m in megas)
                  ChoiceChip(
                    key: ValueKey('$prefix-rival-mega-${m.id}'),
                    label: Text(m.name),
                    selected: spec.megaId == m.id,
                    onSelected: (_) {
                      spec.megaId = m.id;
                      spec.ability = '';
                      onChanged();
                    },
                  ),
              ],
            ),
          ),
        if (showSpread) ...[
          const SizedBox(height: 10),
          DropdownButtonFormField<SpreadKind>(
            key: ValueKey('$prefix-spread-${spec.kind.name}'),
            initialValue: spec.kind,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.stSpreadLabel, isDense: true),
            items: [for (final (v, text) in kinds) DropdownMenuItem(value: v, child: Text(text))],
            onChanged: (v) {
              spec.kind = v ?? spec.kind;
              onChanged();
            },
          ),
        ],
        if (showAbility && bs != null && bs.abilities.length > 1 && spec.kind != SpreadKind.build) ...[
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            key: ValueKey('$prefix-ability-${bs.id}-${spec.ability}'),
            initialValue: bs.abilities.contains(spec.ability) ? spec.ability : bs.abilities.first,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.toolsAbility, isDense: true),
            items: [
              for (final a in bs.abilities) DropdownMenuItem(value: a, child: Text(ChampionsDex.abilityName(a, lang))),
            ],
            onChanged: (a) {
              spec.ability = a ?? '';
              onChanged();
            },
          ),
        ],
        if (showAbility && spec.kind != SpreadKind.build && bs != null && bs.isMega)
          MegaAbilityNote(key: ValueKey('$prefix-mega-ability'), mega: bs, top: 6),
      ],
    );
  }
}
