import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pkcore/pkcore.dart';

import '../../data/collection/bank_actions.dart';
import '../../data/collection/collection_providers.dart';
import '../../data/collection/collection_scan.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/species_avatar.dart';
import '../editor/pickers.dart' show GameTextX;
import 'collection_common.dart';

/// Los grupos de variantes: se calculan al abrir la pantalla (todas las partidas y el Banco).
final variantGroupsProvider = FutureProvider.autoDispose<List<VariantGroup>>((ref) async {
  final repo = ref.watch(arcaRepositoryProvider);
  final entries = await ref.watch(arcaEntriesProvider.future);
  final bank = await ref.watch(bankProvider.future);
  final saves = await loadLatestSaves(repo, entries);
  return scanVariants(saves, bank?.bank);
});

String locText(BuildContext context, VariantMember m) {
  final loc = m.ref as ColLoc;
  return loc.isBank ? context.l10n.varInBank(loc.label) : '${gameTitle(context, loc.game)} · ${loc.label}';
}

/// Lista de Pokémon vinculados (el mismo Pokémon en varias partidas o en el Banco).
class VariantsScreen extends ConsumerWidget {
  const VariantsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(variantGroupsProvider);
    return ColPage(
      title: l10n.varTitle,
      subtitle: l10n.varSubtitle,
      children: [
        ...switch (async) {
          AsyncData(:final value) when value.isEmpty => [ColNote(l10n.varEmpty, key: const ValueKey('var-empty'))],
          AsyncData(:final value) => [
              for (final g in value) _GroupCard(group: g),
            ],
          AsyncError(:final error) => [ColNote(l10n.loadError('$error'), error: true)],
          _ => [
              Padding(padding: const EdgeInsets.all(24), child: Center(child: Column(children: [const CircularProgressIndicator(), const SizedBox(height: 12), Text(l10n.varScanning)]))),
            ],
        },
        ColNote(l10n.varFoot),
      ],
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.group});
  final VariantGroup group;

  @override
  Widget build(BuildContext context) {
    final first = group.members.first;
    final pk = first.pk;
    final plan = Variants.plan(group, lang: context.dataLang);
    return ColCard(
      key: ValueKey('var-group-${group.key}'),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => VariantDetailScreen(group: group))),
      child: Row(children: [
        SpeciesAvatar(species: pk.species, form: pk.form, game: first.game, shiny: pk.isShiny, size: 46),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${monName(context, pk, first.game)} · ${context.l10n.hofOt(pk.otName)}', style: context.text.titleSmall),
            Text(context.l10n.varSameIn(group.members.length), style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
          ]),
        ),
        if (plan.isEmpty)
          Text(context.l10n.varUpToDate, style: context.text.labelMedium!.copyWith(color: const Color(0xFF52C98A), fontWeight: FontWeight.w800))
        else
          Icon(Icons.sync_alt_rounded, color: context.tokens.shiny),
      ]),
    );
  }
}

String _fieldName(BuildContext context, VariantField f) => switch (f) {
      VariantField.level => context.l10n.varFieldLevel,
      VariantField.evs => context.l10n.varFieldEvs,
      VariantField.ribbons => context.l10n.varFieldRibbons,
      VariantField.contest => context.l10n.varFieldContest,
    };

/// Un Pokémon vinculado: sus versiones, qué le falta a cada una y «Actualizar las demás versiones» con vista previa.
class VariantDetailScreen extends ConsumerStatefulWidget {
  const VariantDetailScreen({super.key, required this.group});
  final VariantGroup group;

  @override
  ConsumerState<VariantDetailScreen> createState() => _VariantDetailScreenState();
}

class _VariantDetailScreenState extends ConsumerState<VariantDetailScreen> {
  bool _busy = false;

  Future<void> _apply(VariantPlan plan) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final repo = ref.read(arcaRepositoryProvider);
    final store = ref.read(bankStoreProvider);
    final bank = await ref.read(bankProvider.future);
    final entries = await ref.read(arcaEntriesProvider.future);
    setState(() => _busy = true);
    try {
      var n = 0;
      // Saves: una copia nueva por partida con todos sus cambios.
      final bySave = <int, List<VariantUpdate>>{};
      for (final u in plan.changes) {
        final loc = u.member.ref as ColLoc;
        if (!loc.isBank) bySave.putIfAbsent(loc.slotId!, () => []).add(u);
      }
      for (final e in bySave.entries) {
        final entry = entries.firstWhere((x) => x.slot.id == e.key);
        final Uint8List bytes = await repo.snapshotBytes(entry.latest);
        final ed = SaveEditor.open(bytes);
        for (final u in e.value) {
          final loc = u.member.ref as ColLoc;
          final cur = ed.get(loc.slot!);
          // El Pokémon sigue donde estaba (la partida pudo cambiar desde que se escaneó).
          if (cur == null || Variants.keyOf(cur) != widget.group.key) continue;
          ed.set(loc.slot!, u.updated!);
          n++;
        }
        await BankActions.commitSave(repo, ed.buildVerified(), slotId: e.key, fileName: entry.latest.fileName, note: l10n.varNote(e.value.length));
      }
      // Banco: cada caja afectada.
      if (store != null && bank != null) {
        final boxes = <String, BankBox>{};
        for (final u in plan.changes) {
          final loc = u.member.ref as ColLoc;
          if (!loc.isBank) continue;
          final box = boxes.putIfAbsent(loc.boxId!, () => bank.bank.box(loc.boxId!)!);
          final old = box.slots[loc.bankSlot];
          if (old == null) continue;
          box.slots[loc.bankSlot] = BankSlot.of(u.updated!, old.game, source: old.source, addedAt: old.addedAt);
          n++;
        }
        for (final b in boxes.values) {
          await store.save(b);
        }
        ref.invalidate(bankProvider);
      }
      ref.invalidate(variantGroupsProvider);
      messenger.showSnackBar(SnackBar(content: Text(l10n.varDone(n))));
      nav.pop();
    } catch (err) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.bankFailed('$err'))));
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final g = widget.group;
    final first = g.members.first;
    final plan = Variants.plan(g, lang: context.dataLang);
    final readOnly = ref.watch(bankStoreProvider)?.readOnly ?? true;
    return ColPage(
      title: monName(context, first.pk, first.game),
      subtitle: '${l10n.hofOt(first.pk.otName)} · ${l10n.varSameIn(g.members.length)}',
      back: '/arca/coleccion/variantes',
      children: [
        ColCard(
          child: Row(children: [
            SpeciesAvatar(species: first.pk.species, form: first.pk.form, game: first.game, shiny: first.pk.isShiny, size: 54),
            const SizedBox(width: 12),
            Expanded(child: Text(l10n.varLatestOnly, style: context.text.bodySmall!.copyWith(color: context.tokens.muted))),
          ]),
        ),
        ColLabel(l10n.varVersions),
        for (final u in plan.updates) _versionTile(context, u),
        const SizedBox(height: 8),
        if (plan.isEmpty)
          ColNote(l10n.varNothing, key: const ValueKey('var-nothing'))
        else ...[
          ColLabel(l10n.varPreview),
          for (final u in plan.changes)
            ColCard(
              key: ValueKey('var-preview-${u.member.pk.pid}-${plan.updates.indexOf(u)}'),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(locText(context, u.member), style: context.text.titleSmall),
                for (final c in u.changes)
                  Text('${_fieldName(context, c.field)}: ${c.detail != null && c.field == VariantField.ribbons ? c.detail : '${c.before} → ${c.after}'}',
                      style: context.text.bodySmall),
                for (final s in u.skipped)
                  Text('${_fieldName(context, s.field)}: ${s.reason == 'legality' ? l10n.varSkipLegality : l10n.varSkipFormat}',
                      style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
              ]),
            ),
          const SizedBox(height: 8),
          FilledButton.icon(
            key: const ValueKey('var-apply'),
            onPressed: _busy || (readOnly && plan.changes.any((u) => (u.member.ref as ColLoc).isBank)) ? null : () => _apply(plan),
            icon: const Icon(Icons.sync_rounded),
            label: Text(l10n.varApply),
          ),
        ],
        const SizedBox(height: 12),
        ColNote(l10n.varFoot),
      ],
    );
  }

  Widget _versionTile(BuildContext context, VariantUpdate u) {
    final l10n = context.l10n;
    final pk = u.member.pk;
    final what = [for (final c in u.changes) _fieldName(context, c.field)].join(', ');
    return ColCard(
      key: ValueKey('var-version-${widget.group.members.indexOf(u.member)}'),
      child: Row(children: [
        SpeciesAvatar(species: pk.species, form: pk.form, game: u.member.game, shiny: pk.isShiny, size: 38),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${locText(context, u.member)} · ${l10n.level(pk.level)}', style: context.text.titleSmall),
            Text(u.changed ? l10n.varMissing(what) : l10n.varUpToDate, style: context.text.bodySmall!.copyWith(color: u.changed ? context.tokens.shiny : context.tokens.muted)),
          ]),
        ),
      ]),
    );
  }
}
