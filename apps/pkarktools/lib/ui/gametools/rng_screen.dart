import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pkcore/pkcore.dart';

import '../../theme/app_theme.dart';
import '../collection/collection_common.dart';
import '../common/format.dart';
import '../common/species_avatar.dart';
import '../editor/pickers.dart' show GameTextX;
import '../legalize/legalize_screen.dart' show legalizeInIsolate;

/// El Pokémon con la naturaleza nueva y el texto de la nota de la copia.
class RngApplied {
  const RngApplied(this.pk, this.note);
  final Pkm pk;
  final String note;
}

typedef _RngJob = (Pkm, GameVersion);

RngPlan _rngJob(_RngJob a) => RngTool.plan(a.$1, a.$2);

/// RNG (2.8): PID, método e IV de un Pokémon de Gen 3/4 y cambio de naturaleza conservando el variocolor.
class RngScreen extends StatefulWidget {
  const RngScreen({super.key, required this.game, required this.pk});
  final GameVersion game;
  final Pkm pk;

  static bool supports(GameVersion game, Pkm pk) => RngTool.supports(game) && !pk.isEgg;

  static Future<RngApplied?> open(BuildContext context, {required GameVersion game, required Pkm pk}) =>
      Navigator.of(context).push<RngApplied>(MaterialPageRoute(builder: (_) => RngScreen(game: game, pk: pk)));

  @override
  State<RngScreen> createState() => _RngScreenState();
}

class _RngScreenState extends State<RngScreen> {
  RngPlan? _plan;
  int? _pick;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    final job = (widget.pk, widget.game);
    final p = legalizeInIsolate ? await compute(_rngJob, job) : await Future(() => _rngJob(job));
    if (mounted) setState(() => _plan = p);
  }

  static String _hex(int pid) {
    final s = pid.toRadixString(16).toUpperCase().padLeft(8, '0');
    return '${s.substring(0, 4)} ${s.substring(4)}';
  }

  String _method(BuildContext c, RngInfo i) {
    final l10n = c.l10n;
    if (i.hatched) return l10n.rngMEgg;
    return switch (i.method) {
      RngMethod.method1 => l10n.rngM1,
      RngMethod.method2 => l10n.rngM2,
      RngMethod.method3 => l10n.rngM3,
      RngMethod.method4 => l10n.rngM4,
      RngMethod.unknown => l10n.rngMNone,
    };
  }

  String _blockText(BuildContext c, RngBlock b) {
    final l10n = c.l10n;
    return switch (b) {
      RngBlock.generation => l10n.rngBlockGen,
      RngBlock.fixedPid => l10n.rngBlockFixed,
      RngBlock.method => l10n.rngBlockMethod,
      RngBlock.wildGen4 => l10n.rngBlockWild4,
      RngBlock.speciesRule || RngBlock.noFrame => l10n.rngBlockNoFrame,
      RngBlock.illegal => l10n.rngBlockIllegal,
      RngBlock.same => l10n.rngBlockSame,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.dataLang;
    final pk = widget.pk;
    final plan = _plan;
    final info = plan?.info ?? RngTool.analyze(pk);
    final sel = _pick == null ? null : plan?.options[_pick!];
    String ivs(List<int> v) => v.join('/');
    return ColPage(
      title: l10n.rngTitle,
      subtitle: '${monName(context, pk, widget.game)}${pk.isShiny ? ' ★' : ''}',
      bottom: sel == null || !sel.possible
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton(
                  key: const ValueKey('rng-apply'),
                  onPressed: () => Navigator.of(context).pop(RngApplied(sel.result!, l10n.rngNote(GameStrings.nature(sel.nature, lang), _hex(sel.result!.pid)))),
                  child: Text(pk.isShiny ? l10n.rngApplyKeep(GameStrings.nature(sel.nature, lang)) : l10n.rngApply(GameStrings.nature(sel.nature, lang))),
                ),
              ),
            ),
      children: [
        ColCard(
          key: const ValueKey('rng-info'),
          child: Column(children: [
            Row(children: [
              SpeciesAvatar(species: pk.species, form: pk.form, game: widget.game, shiny: pk.isShiny, female: pk.gender == 1, size: 46),
              const SizedBox(width: 12),
              Expanded(child: Text('${GameStrings.nature(info.nature, lang)} · ${l10n.level(pk.level)}', style: context.text.titleSmall)),
            ]),
            const SizedBox(height: 10),
            _row(context, l10n.rngPid, _hex(info.pid), mono: true),
            _row(context, l10n.rngMethod, _method(context, info)),
            if (info.seed != null) _row(context, l10n.rngSeed, _hex(info.seed!), mono: true),
            _row(context, l10n.rngIvs, ivs(info.ivs), mono: true),
          ]),
        ),
        ColLabel(l10n.rngNature),
        if (plan == null)
          Padding(padding: const EdgeInsets.all(20), child: Center(child: Column(children: [const CircularProgressIndicator(), const SizedBox(height: 10), Text(l10n.rngSearching)])))
        else
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final o in plan.options)
              Tooltip(
                message: o.block == null ? '' : _blockText(context, o.block!),
                child: ChoiceChip(
                  key: ValueKey('rng-nature-${o.nature}'),
                  label: Text(
                    GameStrings.nature(o.nature, lang),
                    style: o.possible || o.block == RngBlock.same ? null : TextStyle(decoration: TextDecoration.lineThrough, color: context.tokens.muted.withValues(alpha: 0.7)),
                  ),
                  selected: _pick == o.nature,
                  onSelected: o.possible ? (v) => setState(() => _pick = v ? o.nature : null) : null,
                ),
              ),
          ]),
        if (sel != null && sel.possible) ...[
          const SizedBox(height: 12),
          ColNote(sel.ivDistance == 0 ? l10n.rngIvsKept : l10n.rngIvsChanged(ivs(pk.ivs), ivs(sel.result!.ivs)), icon: Icons.casino_outlined),
        ],
        if (plan != null && plan.block != null) ColNote(_blockText(context, plan.block!), icon: Icons.block_rounded, error: true),
        if (plan != null && plan.block == null && !plan.any) ColNote(l10n.rngBlockNoFrame, icon: Icons.block_rounded, error: true),
        const SizedBox(height: 8),
        ColNote(l10n.rngFoot),
      ],
    );
  }

  Widget _row(BuildContext context, String k, String v, {bool mono = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Text(k, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
          const Spacer(),
          Flexible(child: Text(v, textAlign: TextAlign.end, style: context.text.titleSmall!.copyWith(fontFeatures: mono ? const [FontFeature.tabularFigures()] : null, letterSpacing: mono ? 0.6 : null))),
        ]),
      );
}
