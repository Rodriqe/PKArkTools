import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pkcore/pkcore.dart';

import '../../data/arca_repository.dart';
import '../../data/collection/bank_actions.dart';
import '../../data/collection/collection_providers.dart';
import '../../data/collection/collection_scan.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/species_avatar.dart';
import '../editor/pickers.dart' show GameTextX;
import 'collection_common.dart';

/// Living Dex con lo que tienes (2.7): propone un plan con Pokémon reales del Banco y de otras partidas.
class OwnedDexScreen extends ConsumerStatefulWidget {
  const OwnedDexScreen({super.key});

  @override
  ConsumerState<OwnedDexScreen> createState() => _OwnedDexScreenState();
}

class _OwnedDexScreenState extends ConsumerState<OwnedDexScreen> {
  ArcaEntry? _target;
  int _startBox = 0;
  OwnedDexResult? _result;
  bool _working = false, _busy = false;
  Object? _error;
  int _boxCount = 0;

  ArcaRepository get _repo => ref.read(arcaRepositoryProvider);

  Future<void> _compute(ArcaEntry e) async {
    final spanish = context.isSpanish;
    final lang = context.dataLang;
    final entries = await ref.read(arcaEntriesProvider.future);
    final bank = await ref.read(bankProvider.future);
    if (!mounted) return;
    setState(() {
      _target = e;
      _result = null;
      _working = true;
      _error = null;
    });
    try {
      final targetBytes = await _repo.snapshotBytes(e.latest);
      _boxCount = SaveEditor.open(targetBytes).boxCount;
      final others = await loadLatestSaves(_repo, [for (final x in entries) if (x.slot.id != e.slot.id) x]);
      final result = await runOwnedDex(
        target: ColSave(e.slot.id, e.game, e.slot.trainerName, targetBytes),
        others: others,
        bank: bank?.bank,
        startBox: _startBox.clamp(0, _boxCount == 0 ? 0 : _boxCount - 1),
        language: spanish ? 7 : 2,
        dataLang: lang,
      );
      if (mounted && _target == e) {
        setState(() {
          _result = result;
          _working = false;
        });
      }
    } catch (err) {
      if (mounted) {
        setState(() {
          _error = err;
          _working = false;
        });
      }
    }
  }

  Future<void> _apply(OwnedDexResult r) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final e = _target!;
    final entries = await ref.read(arcaEntriesProvider.future);
    final store = ref.read(bankStoreProvider);
    if (!mounted) return;
    final title = gameTitle(context, e.game, e.slot.versionId);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.oldConfirmTitle),
        content: Text(l10n.oldConfirmBody('${1 + r.sources.length}')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel)),
          FilledButton(key: const ValueKey('old-confirm'), onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.oldReview)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      // Primero se añade al destino y después se quita de los orígenes: si algo falla, un Pokémon queda repetido, nunca perdido.
      await BankActions.commitOwnedDex(_repo, store, r, target: e, entries: entries, note: l10n.oldNote(r.moves.length));
      if (store != null) ref.invalidate(bankProvider);
      messenger.showSnackBar(SnackBar(content: Text(l10n.oldDone(title, r.moves.length))));
      nav.pop();
    } catch (err) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.bankFailed('$err'))));
      if (mounted) setState(() => _busy = false);
    }
  }

  /// «HeartGold/SoulSilver», «Rojo Fuego/Verde Hoja»: el título sin «Pokémon», sin los «Oro/Plata» de delante y sin espacios
  /// alrededor de la barra.
  static String _shortGame(BuildContext c, ArcaEntry e) => gameTitle(c, e.game, e.slot.versionId)
      .replaceFirst(RegExp(r'^Pokémon '), '')
      .replaceAll(RegExp(r'\b(Oro|Plata) (?=HeartGold|SoulSilver)'), '')
      .replaceAll(' / ', '/\u2060'); // sin salto de línea tras la barra

  String _reason(BuildContext c, OwnedDexMissing m) => switch (m) {
        OwnedDexMissing.noRoom => c.l10n.oldNoRoom,
        OwnedDexMissing.cannotMove => c.l10n.oldCannotMove,
        OwnedDexMissing.notOwned => c.l10n.oldNotOwned,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = ref.watch(arcaEntriesProvider).value ?? const <ArcaEntry>[];
    final targets = [for (final e in entries) if (LivingDexDb.supports(e.game) && !e.damaged) e];
    final r = _result;
    final e = _target;
    return ColPage(
      title: l10n.oldTitle,
      subtitle: l10n.oldIntro,
      bottom: r == null || (r.moves.isEmpty && r.relocations == 0)
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  key: const ValueKey('old-apply'),
                  onPressed: _busy ? null : () => _apply(r),
                  icon: const Icon(Icons.fact_check_outlined),
                  label: Text(l10n.oldReview),
                ),
              ),
            ),
      children: [
        ColLabel(l10n.oldPickTarget),
        if (targets.isEmpty) ColNote(l10n.oldUnsupported),
        for (final t in targets)
          ColCard(
            key: ValueKey('old-target-${t.slot.id}'),
            selected: e?.slot.id == t.slot.id,
            onTap: _working ? null : () => _compute(t),
            child: Row(children: [
              Icon(e?.slot.id == t.slot.id ? Icons.radio_button_checked : Icons.radio_button_off, color: context.tokens.shiny),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(gameTitle(context, t.game, t.slot.versionId), style: context.text.titleSmall),
                  Text('${t.slot.trainerName} · ${t.slot.displayTid}', style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
                ]),
              ),
            ]),
          ),
        if (e != null && _boxCount > 1)
          Row(children: [
            Text(l10n.oldStartBox),
            const SizedBox(width: 12),
            DropdownButton<int>(
              key: const ValueKey('old-start'),
              value: _startBox.clamp(0, _boxCount - 1),
              items: [for (var b = 0; b < _boxCount; b++) DropdownMenuItem(value: b, child: Text('${b + 1}'))],
              onChanged: _working ? null : (v) {
                _startBox = v ?? 0;
                _compute(e);
              },
            ),
          ]),
        if (_working)
          Padding(padding: const EdgeInsets.all(24), child: Center(child: Column(children: [const CircularProgressIndicator(), const SizedBox(height: 12), Text(l10n.oldWorking)]))),
        if (_error != null) ColNote(l10n.loadError('$_error'), error: true),
        if (r != null && e != null) ...[
          const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${r.kept + r.moves.length}', key: const ValueKey('old-have'), style: context.text.displayMedium),
            const SizedBox(width: 8),
            Expanded(child: Text(l10n.oldDexOf(_shortGame(context, e), '${r.total}'), style: context.text.bodyMedium!.copyWith(color: context.tokens.muted))),
          ]),
          if (r.excludedSpecies > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(l10n.oldExcluded(r.excludedSpecies), key: const ValueKey('old-excluded'), style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
            ),
          ColLabel(l10n.oldPlan),
          if (r.moves.isEmpty && r.relocations == 0) ColNote(l10n.oldNothing, key: const ValueKey('old-nothing')),
          if (r.fetched > 0)
            ColCard(
              key: const ValueKey('old-fetch'),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.oldFetch(r.fetched), style: context.text.titleSmall),
                Text(r.fromSaves == 0 ? l10n.oldFetchFromBank : (r.fromBank == 0 ? l10n.oldFetchFromSaves(r.fromSaves) : l10n.oldFetchFrom(r.fromSaves)),
                    style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
              ]),
            ),
          if (r.evolutions > 0)
            ColCard(
              key: const ValueKey('old-evolve'),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.oldEvolve(r.evolutions), style: context.text.titleSmall),
                Text(l10n.oldEvolveDesc, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
              ]),
            ),
          if (r.kept > 0) ColNote(l10n.oldKept(r.kept)),
          if (r.relocations > 0) ColNote(l10n.oldRelocated(r.relocations)),
          if (r.compact) ColNote(l10n.oldCompact),
          if (r.losingItem > 0) ColNote(l10n.oldLosesItem(r.losingItem), icon: Icons.warning_amber_rounded),
          if (r.missing.isNotEmpty)
            ColCard(
              key: const ValueKey('old-missing'),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.oldMissing(r.missing.length), style: context.text.titleSmall),
                Text(l10n.oldMissingDesc, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
                const SizedBox(height: 8),
                Wrap(spacing: 4, runSpacing: 4, children: [
                  for (final m in r.missing.take(60))
                    Tooltip(
                      message: '${pokemonName(context, m.species, m.form, e.game)} · ${_reason(context, m.reason)}',
                      child: Opacity(opacity: 0.55, child: SpeciesAvatar(species: m.species, form: m.form, game: e.game, size: 34, shinyBadge: false)),
                    ),
                ]),
                if (r.missing.length > 60) Text('+${r.missing.length - 60}', style: context.text.bodySmall),
              ]),
            ),
          ColNote(l10n.oldFoot),
        ],
      ],
    );
  }
}
