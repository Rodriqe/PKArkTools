import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pkcore/pkcore.dart';

import '../../data/arca_repository.dart';
import '../../data/folder/arca_folder.dart';
import '../../data/walker_providers.dart';
import '../../data/walker_store.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/species_avatar.dart';
import 'paseo_widgets.dart';

/// Lo que se muestra antes de guardar: el plan de la entrega y la legalidad de cada captura.
class ReturnPreview {
  ReturnPreview(this.plan, this.legal);
  final WalkReturnPlan plan;

  /// Una entrada por captura: ¿sin avisos de legalidad?
  final List<bool> legal;
}

ReturnPreview _buildPreview(Uint8List bytes, String sessionJson) {
  final s = WalkSession.decode(sessionJson);
  final plan = WalkReturn.plan(bytes, s);
  final legal = [
    for (final c in plan.captures)
      Legality.check(c.pk, GameVersion.heartGoldSoulSilver).where((i) => i.severity == LegalitySeverity.warning).isEmpty,
  ];
  return ReturnPreview(plan, legal);
}

Future<ReturnPreview> _previewInIsolate(Uint8List bytes, String json) => Isolate.run(() => _buildPreview(bytes, json));

Future<Uint8List> _applyInIsolate(Uint8List bytes, String json) =>
    Isolate.run(() => WalkReturn.apply(bytes, WalkSession.decode(json)).bytes);

/// Pantalla 4 del Paseo: resumen y «Guardar copia nueva en el Arca». La partida original y las copias del
/// historial no se tocan: se escribe una copia nueva con el Pokémon actualizado, las capturas y los objetos.
class WalkReturnScreen extends ConsumerStatefulWidget {
  const WalkReturnScreen({super.key, required this.walkId});
  final String walkId;

  @override
  ConsumerState<WalkReturnScreen> createState() => _WalkReturnScreenState();
}

class _WalkReturnScreenState extends ConsumerState<WalkReturnScreen> {
  StoredWalk? _stored;
  ArcaEntry? _entry;
  ReturnPreview? _preview;
  Object? _error;
  bool _missingSave = false;
  bool _busy = false;
  int? _savedSlot;
  bool _newer = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final store = ref.read(walkerStoreProvider);
      if (store == null) return;
      final data = await store.list();
      final stored = data.walks.where((w) => w.session.id == widget.walkId).firstOrNull;
      if (stored == null) {
        if (mounted) setState(() => _error = StateError('walk'));
        return;
      }
      final entries = await ref.read(arcaRepositoryProvider).watchArca().first;
      final entry = entries.where((e) => e.slot.identityKey == stored.session.saveKey).firstOrNull;
      if (entry == null) {
        if (mounted) {
          setState(() {
            _stored = stored;
            _missingSave = true;
          });
        }
        return;
      }
      final bytes = await ref.read(arcaRepositoryProvider).snapshotBytes(entry.latest);
      final json = stored.session.encode();
      final p = await _previewInIsolate(bytes, json);
      if (!mounted) return;
      setState(() {
        _stored = stored;
        _entry = entry;
        _preview = p;
        _newer = entry.latest.sha256 != stored.session.snapshotSha256;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _save() async {
    final stored = _stored, entry = _entry;
    if (stored == null || entry == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final l10n = context.l10n;
    final repo = ref.read(arcaRepositoryProvider);
    final store = ref.read(walkerStoreProvider)!;
    try {
      final bytes = await repo.snapshotBytes(entry.latest);
      final json = stored.session.encode();
      final result = await _applyInIsolate(bytes, json);
      final outcome = await repo.saveEdited(
        result,
        slotId: entry.slot.id,
        fileName: '${entry.slot.trainerName}-paseo.sav',
        note: 'Paseo del Pokéwalker / Pokéwalker walk: ${stored.session.walker.species} · ${stored.session.course.nameEn}',
      );
      if (outcome is ImportFailed) throw StateError(outcome.reason);
      final sha = ArcaFolder.sha256Of(result);
      // Se marca como entregado (queda como historial; nunca se borra).
      final session = WalkSession.decode(json)
        ..status = WalkStatus.returned
        ..returnedSha256 = sha
        ..returnedAt = DateTime.now();
      await store.save(session, path: stored.path);
      ref.invalidate(walksProvider);
      if (mounted) setState(() => _savedSlot = entry.slot.id);
    } catch (e) {
      if (mounted) setState(() => _error = l10n.pwSaveFailed('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pad = MediaQuery.sizeOf(context).width < 720 ? 16.0 : 32.0;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/arca/paseo/ver/${widget.walkId}')),
        title: Text(l10n.pwReturnTitle),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: _body(context, pad)),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, double pad) {
    final l10n = context.l10n;
    if (_missingSave) {
      return Padding(
        padding: EdgeInsets.all(pad),
        child: Text(l10n.pwSaveMissing, key: const ValueKey('pw-save-missing')),
      );
    }
    if (_stored == null || _preview == null) {
      return _error != null
          ? Padding(
              padding: EdgeInsets.all(pad),
              child: Text('$_error', style: TextStyle(color: context.colors.error)),
            )
          : const Center(child: CircularProgressIndicator());
    }
    final s = _stored!.session;
    final plan = _preview!.plan;
    final w = s.walker;
    final done = _savedSlot != null || s.status == WalkStatus.returned;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(pad, 8, pad, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_newer && !done)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                l10n.pwNewerCopy,
                key: const ValueKey('pw-newer'),
                style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
              ),
            ),
          PaseoCard(
            key: const ValueKey('pw-walker-summary'),
            child: Row(
              children: [
                SpeciesAvatar(species: w.species, size: 46, game: GameVersion.heartGoldSoulSilver, female: w.gender == 1),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.walkerBefore == null
                            ? speciesName(context, w.species)
                            : '${speciesName(context, w.species)} · ${plan.leveledUp ? l10n.pwLevelUp('${plan.levelBefore}', '${plan.levelAfter}') : l10n.pwNoLevelUp('${plan.levelBefore}')}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          l10n.pwExpGain(formatMoney(context, plan.expGained)),
                          if (plan.friendshipAfter > plan.friendshipBefore)
                            l10n.pwFriendshipGain(plan.friendshipAfter - plan.friendshipBefore),
                        ].join(' · '),
                        style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (plan.captures.isNotEmpty) ...[
            PaseoLabel(l10n.pwToPc(plan.boxesUsed.map(l10n.pwBox).join(', '))),
            for (var i = 0; i < plan.captures.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: PaseoCard(
                  key: ValueKey('pw-cap-$i'),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Row(
                    children: [
                      SpeciesAvatar(
                        species: plan.captures[i].pk.species,
                        size: 34,
                        game: GameVersion.heartGoldSoulSilver,
                        female: plan.captures[i].pk.gender == 1,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${speciesName(context, plan.captures[i].pk.species)} · ${l10n.pwLevel(plan.captures[i].pk.level)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleSmall,
                            ),
                            Text(
                              l10n.pwOriginWalker(courseName(context, s.course)),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _preview!.legal[i] ? l10n.pwLegal : l10n.pwNotLegal,
                        style: TextStyle(
                          color: _preview!.legal[i] ? const Color(0xFF3FA66B) : context.colors.error,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
          if (plan.items.isNotEmpty) ...[
            PaseoLabel(l10n.pwToBag),
            Wrap(spacing: 6, runSpacing: 6, children: [for (final i in plan.items) ItemChip(item: i.item)]),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: Text(l10n.pwWattsForSave, style: context.text.bodyMedium)),
              Text(
                '${plan.wattsAfter >= plan.wattsBefore ? '+' : ''}${formatMoney(context, plan.wattsAfter - plan.wattsBefore)} W',
                key: const ValueKey('pw-watts-gain'),
                style: context.text.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(child: Text(l10n.pwStepsTotal, style: context.text.bodyMedium)),
              Text(formatMoney(context, s.steps), style: context.text.titleSmall),
            ],
          ),
          if (plan.announcedCourses.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.pwNewRoutes(plan.announcedCourses.map((id) => courseName(context, WalkerCourses.byId(id))).join(', ')),
                key: const ValueKey('pw-new-routes'),
                style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
              ),
            ),
          if (!plan.ok) ...[
            const SizedBox(height: 14),
            for (final p in plan.problems)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline_rounded, size: 18, color: context.colors.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        problemText(context, p),
                        key: ValueKey('pw-problem-${p.problem.name}'),
                        style: context.text.bodyMedium!.copyWith(color: context.colors.error),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 18),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '$_error',
                key: const ValueKey('pw-save-error'),
                style: TextStyle(color: context.colors.error),
              ),
            ),
          if (done) ...[
            Text(
              l10n.pwSaved,
              key: const ValueKey('pw-saved'),
              style: context.text.titleSmall!.copyWith(color: const Color(0xFF3FA66B)),
            ),
            const SizedBox(height: 10),
            if (_savedSlot != null)
              OutlinedButton(
                key: const ValueKey('pw-open-save'),
                onPressed: () => context.go('/arca/save/$_savedSlot'),
                child: Text(l10n.pwOpenSave),
              ),
          ] else ...[
            FilledButton(
              key: const ValueKey('pw-save-copy'),
              onPressed: plan.ok && !_busy ? _save : null,
              child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(l10n.pwSaveCopy)),
            ),
            const SizedBox(height: 10),
            Text(l10n.pwSaveNote, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
          ],
        ],
      ),
    );
  }
}
