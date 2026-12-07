import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pkcore/pkcore.dart';

import '../../data/steps/step_source.dart';
import '../../data/walk_runner.dart';
import '../../data/walker_providers.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/species_avatar.dart';
import 'minigames.dart';
import 'paseo_widgets.dart';

/// Pantalla 2 del Paseo: el paseo en curso (escena LCD, pasos, vatios, EXP, capturas y objetos).
class WalkScreen extends ConsumerStatefulWidget {
  const WalkScreen({super.key, required this.walkId});
  final String walkId;

  @override
  ConsumerState<WalkScreen> createState() => _WalkScreenState();
}

class _WalkScreenState extends ConsumerState<WalkScreen> with WidgetsBindingObserver {
  WalkRunner? _runner;
  bool _missing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  Future<void> _load() async {
    final store = ref.read(walkerStoreProvider);
    if (store == null) return;
    final data = await store.list();
    if (!mounted) return;
    final stored = data.walks.where((w) => w.session.id == widget.walkId).firstOrNull;
    if (stored == null) {
      setState(() => _missing = true);
      return;
    }
    final runner = WalkRunner(
      store: store,
      source: ref.read(stepSourceProvider),
      stored: stored,
      random: ref.read(walkRandomProvider),
      clock: ref.read(walkClockProvider),
    );
    await runner.init();
    if (!mounted) {
      runner.dispose();
      return;
    }
    runner.startPolling();
    setState(() => _runner = runner);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final r = _runner;
    if (r == null) return;
    if (state == AppLifecycleState.resumed) {
      r.refreshSteps();
      r.startPolling();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      r.stopPolling();
      r.flush();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final r = _runner;
    if (r != null) {
      r.stopPolling();
      r.flush().whenComplete(r.dispose);
    }
    super.dispose();
  }

  Future<void> _return() async {
    final r = _runner!;
    await r.refreshSteps(force: true);
    ref.invalidate(walksProvider);
    if (mounted) context.go('/arca/paseo/ver/${r.session.id}/volver');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = _runner;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () {
            ref.invalidate(walksProvider);
            context.go('/arca/paseo');
          },
        ),
        title: Text(r == null ? l10n.pwTitle : courseName(context, r.session.course)),
      ),
      body: SafeArea(
        child: _missing
            ? Center(child: Text(l10n.pwWalkMissing, key: const ValueKey('pw-missing')))
            : r == null
            ? const Center(child: CircularProgressIndicator())
            : ListenableBuilder(listenable: r, builder: (context, _) => _body(context, r)),
      ),
    );
  }

  Widget _body(BuildContext context, WalkRunner r) {
    final wide = MediaQuery.sizeOf(context).width >= 860;
    final pad = MediaQuery.sizeOf(context).width < 720 ? 16.0 : 32.0;
    final left = _LcdColumn(runner: r);
    final right = _ControlsColumn(runner: r, onReturn: _return, onChanged: () => setState(() {}));
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: wide ? 980 : 560),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(pad, 8, pad, 32),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: left),
                    const SizedBox(width: 24),
                    Expanded(child: right),
                  ],
                )
              : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [left, const SizedBox(height: 14), right]),
        ),
      ),
    );
  }
}

/// Escena LCD con pasos y vatios.
class _LcdColumn extends StatelessWidget {
  const _LcdColumn({required this.runner});
  final WalkRunner runner;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = runner.session;
    final w = s.walker;
    final progress = 1 - (s.stepsToNextWatt - 1) / WalkerRules.stepsPerWatt;
    final next = s.stepsToNextWatt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LcdPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WalkScene(species: w.species, female: w.gender == 1),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(l10n.pwSteps, style: const TextStyle(fontSize: 12)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        formatMoney(context, s.steps),
                        key: const ValueKey('pw-steps'),
                        style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, fontFeatures: [FontFeature.tabularFigures()]),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(l10n.pwWatts, style: const TextStyle(fontSize: 12)),
                  const Spacer(),
                  Text(
                    '${formatMoney(context, s.wattsLeft)} W',
                    key: const ValueKey('pw-watts'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 8,
                  color: kLcdInk,
                  backgroundColor: kLcdInk.withValues(alpha: 0.2),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.pwNextWatt(next),
                      key: const ValueKey('pw-next-watt'),
                      style: const TextStyle(fontSize: 11),
                      maxLines: 2,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(l10n.pwRate, style: const TextStyle(fontSize: 11)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _StatsRow(session: s),
      ],
    );
  }
}

/// Texto al pie: de dónde salen los pasos y que la app no necesita estar abierta.
String _stepNote(BuildContext context, WalkRunner r) {
  final l10n = context.l10n;
  final src = switch (r.session.source) {
    WalkStepSource.healthKit => l10n.pwSourceHealthKit,
    WalkStepSource.sensor => l10n.pwSourceSensor,
    WalkStepSource.none => l10n.pwSourceNone,
  };
  return '${l10n.pwStepsSource(src)} ${l10n.pwBackground}';
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.session});
  final WalkSession session;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final w = session.walker;
    final exp = WalkerRules.walkExp(w.species, w.exp, session.steps).gained;
    return Row(
      children: [
        Expanded(
          child: PaseoStat(valueKey: const ValueKey('pw-stat-exp'), value: '+${formatMoney(context, exp)}', label: l10n.pwExp),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: PaseoStat(
            valueKey: const ValueKey('pw-stat-captures'),
            value: '${session.captures.length}/${WalkerRules.maxCaptures}',
            label: l10n.pwCaptures,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: PaseoStat(
            valueKey: const ValueKey('pw-stat-items'),
            value: '${session.items.length}/${WalkerRules.maxItems}',
            label: l10n.pwItems,
          ),
        ),
      ],
    );
  }
}

/// Botones y listas: radar, objetos, capturas y volver.
class _ControlsColumn extends StatelessWidget {
  const _ControlsColumn({required this.runner, required this.onReturn, required this.onChanged});
  final WalkRunner runner;
  final VoidCallback onReturn;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = runner.session;
    final delivered = s.status == WalkStatus.returned;
    final tone = context.tokens;
    String? why;
    if (!delivered) {
      if (!s.canCapture) {
        why = l10n.pwCapturesFull;
      } else if (!s.canFindItem && s.wattsLeft >= WalkerRules.dowsingCost) {
        why = l10n.pwItemsFull;
      } else if (s.wattsLeft < WalkerRules.dowsingCost) {
        why = l10n.pwNeedWatts;
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (runner.access == StepAccess.denied)
          _Banner(
            key: const ValueKey('pw-denied-banner'),
            text: l10n.pwPermDeniedShort,
            action: l10n.pwRetry,
            onAction: () => runner.requestAccess(),
          ),
        if (!runner.source.canCount && !delivered) _Banner(key: const ValueKey('pw-nocount-banner'), text: l10n.pwDesktopNote),
        if (runner.readOnly) _Banner(text: l10n.pwNetworkNote),
        if (runner.saveError != null) _Banner(text: l10n.pwSaveError('${runner.saveError}')),
        if (runner.counting && s.steps == 0)
          _Banner(
            key: const ValueKey('pw-nosteps-hint'),
            text: runner.source.kind == WalkStepSource.healthKit ? l10n.pwNoStepsHintIos : l10n.pwNoStepsHintAndroid,
          ),
        if (delivered) _Banner(text: l10n.pwAlreadyReturned),
        FilledButton.icon(
          key: const ValueKey('pw-radar'),
          onPressed: runner.canRadar ? () => _radar(context) : null,
          icon: const Icon(Icons.radar_rounded),
          label: Text(l10n.pwRadar),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const ValueKey('pw-dowse'),
          onPressed: runner.canDowse ? () => _dowse(context) : null,
          icon: const Icon(Icons.travel_explore_rounded),
          label: Text(l10n.pwDowse),
        ),
        if (why != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              why,
              key: const ValueKey('pw-why'),
              style: context.text.bodySmall!.copyWith(color: tone.muted),
            ),
          ),
        if (s.captures.isNotEmpty) ...[
          PaseoLabel(l10n.pwCaptures),
          for (final c in s.captures)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: PaseoCard(
                child: Row(
                  children: [
                    SpeciesAvatar(species: c.pk.species, size: 34, game: GameVersion.heartGoldSoulSilver, female: c.pk.gender == 1),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${speciesName(context, c.pk.species)} · ${l10n.pwLevel(c.pk.level)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleSmall,
                          ),
                          Text(
                            l10n.pwCaughtBy(courseName(context, s.course)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodySmall!.copyWith(color: tone.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
        if (s.items.isNotEmpty) ...[
          PaseoLabel(l10n.pwFoundList),
          Wrap(spacing: 6, runSpacing: 6, children: [for (final i in s.items) ItemChip(item: i)]),
        ],
        const SizedBox(height: 18),
        FilledButton.tonalIcon(
          key: const ValueKey('pw-return'),
          onPressed: delivered ? null : onReturn,
          icon: const Icon(Icons.keyboard_return_rounded),
          label: Text(l10n.pwReturn),
        ),
        const SizedBox(height: 14),
        Text(
          _stepNote(context, runner),
          key: const ValueKey('pw-source-note'),
          style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
        ),
      ],
    );
  }

  Future<void> _radar(BuildContext context) async {
    final round = await runner.startRadar();
    if (round == null || !context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RadarPage(runner: runner, round: round),
      ),
    );
    onChanged();
  }

  Future<void> _dowse(BuildContext context) async {
    final round = await runner.startDowsing();
    if (round == null || !context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DowsingPage(runner: runner, round: round),
      ),
    );
    onChanged();
  }
}

class _Banner extends StatelessWidget {
  const _Banner({super.key, required this.text, this.action, this.onAction});
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: context.tokens.sunken, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: context.text.bodySmall),
          if (action != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: TextButton(onPressed: onAction, child: Text(action!)),
            ),
        ],
      ),
    ),
  );
}
