import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pkcore/pkcore.dart';

import '../../data/arca_repository.dart';
import '../../data/collection/bank_actions.dart';
import '../../data/collection/bank_store.dart';
import '../../data/collection/collection_providers.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/species_avatar.dart';
import '../editor/pickers.dart' show GameTextX;
import 'collection_common.dart';

String _skipText(BuildContext context, BankSkip s) => switch (s) {
      BankSkip.lockedSlot => context.l10n.bankSkipLocked,
      BankSkip.lastInParty => context.l10n.bankSkipLastParty,
      BankSkip.unsupported => context.l10n.bankSkipUnsupported,
      BankSkip.blocked => context.l10n.bankSkipBlocked,
      BankSkip.illegal => context.l10n.bankSkipIllegal,
      BankSkip.noSpace => context.l10n.bankSkipNoSpace,
      BankSkip.itemLoss => context.l10n.bankSkipItemLoss,
    };

/// Elección de una partida del Arca (lista de partidas).
class _SaveList extends StatelessWidget {
  const _SaveList({required this.entries, required this.selectedId, required this.onPick});
  final List<ArcaEntry> entries;
  final int? selectedId;
  final ValueChanged<ArcaEntry> onPick;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return ColNote(context.l10n.bankNoSaves);
    return Column(children: [
      for (final e in entries)
        ColCard(
          key: ValueKey('bank-save-${e.slot.id}'),
          selected: selectedId == e.slot.id,
          onTap: () => onPick(e),
          child: Row(children: [
            Icon(selectedId == e.slot.id ? Icons.radio_button_checked : Icons.radio_button_off, color: context.tokens.shiny),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(gameTitle(context, e.game, e.slot.versionId), style: context.text.titleSmall),
                Text('${e.slot.trainerName} · ${e.slot.displayTid}', style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
              ]),
            ),
          ]),
        ),
    ]);
  }
}

/// De una partida al Banco: elegir partida y Pokémon (o llegar con la selección ya hecha), modo, caja y confirmar.
class BankInScreen extends ConsumerStatefulWidget {
  const BankInScreen({super.key, this.slotId, this.initial = const [], this.boxId});

  /// Partida de origen (si se llega desde su selección múltiple).
  final int? slotId;
  final List<SlotRef> initial;

  /// Caja del Banco de destino preferida.
  final String? boxId;

  static Future<void> open(BuildContext context, {int? slotId, List<SlotRef> initial = const [], String? boxId}) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BankInScreen(slotId: slotId, initial: initial, boxId: boxId)));

  @override
  ConsumerState<BankInScreen> createState() => _BankInScreenState();
}

class _BankInScreenState extends ConsumerState<BankInScreen> {
  ArcaEntry? _entry;
  Uint8List? _bytes;
  SaveEditor? _ed;
  late final Set<SlotRef> _sel = {...widget.initial};
  String? _boxId;
  bool _move = true, _cloneOk = false, _busy = false;
  Object? _error;

  ArcaRepository get _repo => ref.read(arcaRepositoryProvider);

  @override
  void initState() {
    super.initState();
    _boxId = widget.boxId;
    if (widget.slotId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final e = (await ref.read(arcaEntriesProvider.future)).where((x) => x.slot.id == widget.slotId).firstOrNull;
        if (e != null && mounted) await _pick(e, keepSelection: true);
      });
    }
  }

  Future<void> _pick(ArcaEntry e, {bool keepSelection = false}) async {
    setState(() {
      _entry = e;
      _ed = null;
      if (!keepSelection) _sel.clear();
    });
    try {
      final bytes = await _repo.snapshotBytes(e.latest);
      if (!mounted || _entry != e) return;
      setState(() {
        _bytes = bytes;
        _ed = SaveEditor.open(bytes);
      });
    } catch (err) {
      if (mounted) setState(() => _error = err);
    }
  }

  List<SlotRef> get _all {
    final ed = _ed!;
    return [
      for (var i = 0; i < ed.partyCount; i++) SlotRef.party(i),
      for (var b = 0; b < ed.boxCount; b++)
        for (var s = 0; s < ed.boxSlotCount; s++)
          if (ed.get(SlotRef.box(b, s)) != null) SlotRef.box(b, s),
    ];
  }

  Future<void> _confirm(BankState state, BankInPlan plan) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final store = ref.read(bankStoreProvider)!;
    final e = _entry!;
    setState(() => _busy = true);
    try {
      final out = BankTransfer.applyIn(
        plan,
        state.bank,
        _bytes!,
        newBoxId: store.newId,
        newBoxName: (n) => l10n.bankDefaultBox(n),
        source: '${gameTitle(context, e.game, e.slot.versionId)} · ${e.slot.trainerName}',
      );
      await BankActions.commitIn(_repo, store, out, slotId: e.slot.id, fileName: e.latest.fileName, note: l10n.bankNoteIn(out.count));
      ref.invalidate(bankProvider);
      messenger.showSnackBar(SnackBar(content: Text(l10n.bankDoneIn(out.count))));
      nav.pop();
    } catch (err) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.bankFailed('$err'))));
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = ref.watch(arcaEntriesProvider).value ?? const <ArcaEntry>[];
    final state = ref.watch(bankProvider).value;
    final readOnly = ref.watch(bankStoreProvider)?.readOnly ?? true;
    final ed = _ed;
    BankInPlan? plan;
    if (ed != null && state != null && _sel.isNotEmpty) {
      plan = BankTransfer.planIn(
        src: ed,
        fromGame: _entry!.game,
        refs: [for (final r in _all) if (_sel.contains(r)) r],
        bank: state.bank,
        preferredBox: _boxId,
        move: _move,
      );
    }
    final skipped = plan == null ? const <BankInItem>[] : [for (final i in plan.items) if (!i.ok) i];
    final needsClone = plan != null && plan.hasTrackers && !_cloneOk;
    final canGo = plan != null && plan.ready.isNotEmpty && !_busy && !needsClone && !readOnly && !(_move && (ed?.readOnly ?? true));
    return ColPage(
      title: l10n.bankBring,
      back: '/arca/coleccion/banco',
      bottom: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            key: const ValueKey('bank-in-confirm'),
            onPressed: canGo ? () => _confirm(state!, plan!) : null,
            icon: const Icon(Icons.inventory_2_outlined),
            label: Text(plan == null ? l10n.bankConfirmIn : '${l10n.bankConfirmIn} (${plan.ready.length})'),
          ),
        ),
      ),
      children: [
        if (_error != null) ColNote(l10n.loadError('$_error'), error: true),
        if (readOnly) ColNote(l10n.bankNetworkNote, icon: Icons.lock_outline_rounded),
        ColLabel(l10n.bankPickSave),
        _SaveList(entries: entries, selectedId: _entry?.slot.id, onPick: (e) => _pick(e)),
        if (_entry != null && ed == null) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
        if (ed != null) ...[
          ColLabel(l10n.bankPickPokemon),
          for (var i = -1; i < ed.boxCount; i++) ..._boxSection(ed, i),
          const SizedBox(height: 8),
          if (state != null)
            Row(children: [
              Expanded(
                child: DropdownButton<String?>(
                  key: const ValueKey('bank-in-box'),
                  isExpanded: true,
                  value: state.bank.boxes.any((b) => b.id == _boxId) ? _boxId : null,
                  hint: Text(l10n.bankNewBox),
                  items: [for (final b in state.bank.boxes) DropdownMenuItem(value: b.id, child: Text('${b.name} (${b.count}/${BankBox.slotCount})'))],
                  onChanged: (v) => setState(() => _boxId = v),
                ),
              ),
            ]),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(l10n.bankMoveMode, maxLines: 2, textAlign: TextAlign.center), icon: const Icon(Icons.drive_file_move_outline)),
              ButtonSegment(value: false, label: Text(l10n.bankCopyMode), icon: const Icon(Icons.copy_rounded)),
            ],
            selected: {_move},
            onSelectionChanged: (s) => setState(() => _move = s.first),
          ),
          if (plan != null) ...[
            ColLabel(l10n.bankPreview),
            Text('${l10n.bankReady(plan.ready.length)}${skipped.isEmpty ? '' : ' · ${l10n.bankSkipped(skipped.length)}'}',
                key: const ValueKey('bank-in-preview'), style: context.text.titleSmall),
            for (final s in skipped)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: ColNote('${monName(context, s.source, _entry!.game)} — ${_skipText(context, s.skip!)}', icon: Icons.block_rounded, error: true),
              ),
            if (plan.hasTrackers)
              ColCard(
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _cloneOk,
                  onChanged: (v) => setState(() => _cloneOk = v ?? false),
                  title: Text(l10n.bankCloneWarn),
                ),
              ),
          ],
          ColNote(l10n.bankFootnote),
        ],
      ],
    );
  }

  List<Widget> _boxSection(SaveEditor ed, int box) {
    final refs = box < 0
        ? [for (var i = 0; i < ed.partyCount; i++) SlotRef.party(i)]
        : [for (var s = 0; s < ed.boxSlotCount; s++) if (ed.get(SlotRef.box(box, s)) != null) SlotRef.box(box, s)];
    if (refs.isEmpty) return const [];
    final title = box < 0 ? context.l10n.toolsParty : ed.boxName(box);
    return [
      Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 4),
        child: Row(children: [
          Expanded(child: Text(title, style: context.text.titleSmall)),
          TextButton(
            onPressed: () => setState(() => refs.every(_sel.contains) ? _sel.removeAll(refs) : _sel.addAll(refs)),
            child: Text(refs.every(_sel.contains) ? context.l10n.selClear : '${refs.length}'),
          ),
        ]),
      ),
      MonGrid(cells: [
        for (final r in refs)
          MonCell(
            key: ValueKey('bank-in-${r.box}-${r.slot}'),
            pk: ed.get(r),
            game: _entry!.game,
            selected: _sel.contains(r),
            onTap: () => setState(() => _sel.contains(r) ? _sel.remove(r) : _sel.add(r)),
          ),
      ]),
    ];
  }
}

/// Del Banco a una partida: partida de destino, caja inicial, vista previa con la legalidad de cada uno y confirmar.
class BankOutScreen extends ConsumerStatefulWidget {
  const BankOutScreen({super.key, required this.refs});
  final List<BankRef> refs;

  static Future<void> open(BuildContext context, List<BankRef> refs) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BankOutScreen(refs: refs)));

  @override
  ConsumerState<BankOutScreen> createState() => _BankOutScreenState();
}

class _BankOutScreenState extends ConsumerState<BankOutScreen> {
  ArcaEntry? _dest;
  Uint8List? _bytes;
  SaveEditor? _ed;
  int? _startBox;
  bool _move = true, _cloneOk = false, _allowLoss = false, _busy = false;
  Object? _error;

  ArcaRepository get _repo => ref.read(arcaRepositoryProvider);

  Future<void> _pick(ArcaEntry e) async {
    setState(() {
      _dest = e;
      _ed = null;
      _startBox = null;
    });
    try {
      final bytes = await _repo.snapshotBytes(e.latest);
      if (!mounted || _dest != e) return;
      setState(() {
        _bytes = bytes;
        _ed = SaveEditor.open(bytes);
      });
    } catch (err) {
      if (mounted) setState(() => _error = err);
    }
  }

  Future<void> _confirm(BankState state, BankOutPlan plan) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final store = ref.read(bankStoreProvider)!;
    final e = _dest!;
    final title = gameTitle(context, e.game, e.slot.versionId);
    setState(() => _busy = true);
    try {
      final out = BankTransfer.applyOut(plan, state.bank, _bytes!);
      await BankActions.commitOut(_repo, store, out, slotId: e.slot.id, fileName: e.latest.fileName, note: l10n.bankNoteOut(out.count));
      ref.invalidate(bankProvider);
      messenger.showSnackBar(SnackBar(content: Text(l10n.bankDoneOut(title, out.count))));
      nav.pop();
    } catch (err) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.bankFailed('$err'))));
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = ref.watch(arcaEntriesProvider).value ?? const <ArcaEntry>[];
    final state = ref.watch(bankProvider).value;
    final readOnly = ref.watch(bankStoreProvider)?.readOnly ?? true;
    final ed = _ed;
    BankOutPlan? plan;
    if (ed != null && state != null) {
      plan = BankTransfer.planOut(
        bank: state.bank,
        refs: widget.refs,
        dst: ed,
        toGame: _dest!.game,
        startBox: _startBox ?? 0,
        move: _move,
        language: context.isSpanish ? 7 : 2,
        dataLang: context.dataLang,
        allowItemLoss: _allowLoss,
      );
    }
    final needsClone = plan != null && plan.hasTrackers && !_cloneOk;
    final canGo = plan != null && plan.ready.isNotEmpty && !_busy && !needsClone && !ed!.readOnly && !(readOnly && _move);
    return ColPage(
      title: l10n.bankSend,
      back: '/arca/coleccion/banco',
      bottom: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            key: const ValueKey('bank-out-confirm'),
            onPressed: canGo ? () => _confirm(state!, plan!) : null,
            icon: const Icon(Icons.output_rounded),
            label: Text(plan == null ? l10n.bankConfirmOut : '${l10n.bankConfirmOut} (${plan.ready.length})'),
          ),
        ),
      ),
      children: [
        Text(l10n.bankFromBank(widget.refs.length), style: context.text.titleSmall),
        if (_error != null) ColNote(l10n.loadError('$_error'), error: true),
        ColLabel(l10n.bankDestPickFirst),
        _SaveList(entries: entries, selectedId: _dest?.slot.id, onPick: _pick),
        if (_dest != null && ed == null) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
        if (ed != null && plan != null) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: DropdownButton<int?>(
              key: const ValueKey('bank-out-start'),
              value: _startBox,
              items: [
                DropdownMenuItem(value: null, child: Text(l10n.transferFirstFree)),
                for (var b = 0; b < ed.boxCount; b++) DropdownMenuItem(value: b, child: Text(l10n.transferFromBox(ed.boxName(b)))),
              ],
              onChanged: (v) => setState(() => _startBox = v),
            ),
          ),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(l10n.transferModeMove), icon: const Icon(Icons.drive_file_move_outline)),
              ButtonSegment(value: false, label: Text(l10n.transferModeCopy), icon: const Icon(Icons.copy_rounded)),
            ],
            selected: {_move},
            onSelectionChanged: (s) => setState(() => _move = s.first),
          ),
          ColLabel(l10n.bankPreview),
          if (plan.viaHome) ColNote(l10n.bankHomeWarn, icon: Icons.swap_calls_rounded),
          for (final i in plan.items) _outTile(context, i, ed),
          if (plan.items.any((i) => i.skip == BankSkip.itemLoss) || _allowLoss)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _allowLoss,
              onChanged: (v) => setState(() => _allowLoss = v ?? false),
              title: Text(l10n.bankAllowItemLoss),
            ),
          if (plan.hasTrackers)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _cloneOk,
              onChanged: (v) => setState(() => _cloneOk = v ?? false),
              title: Text(l10n.bankCloneWarn),
            ),
        ],
      ],
    );
  }

  Widget _outTile(BuildContext context, BankOutItem i, SaveEditor ed) {
    final l10n = context.l10n;
    final ok = i.ok;
    final color = ok ? const Color(0xFF52C98A) : context.colors.error;
    final pk = i.result.pk ?? i.source;
    return ColCard(
      key: ValueKey('bank-out-${i.from.boxId}-${i.from.slot}'),
      child: Row(children: [
        SpeciesAvatar(species: pk.species, form: pk.form, game: _dest!.game, shiny: pk.isShiny, size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${monName(context, pk, _dest!.game)} · ${l10n.level(pk.level)}', style: context.text.titleSmall),
            Text(
              ok
                  ? l10n.transferGoesTo(l10n.slotBox(ed.boxName(i.target!.box), i.target!.slot + 1))
                  : _skipText(context, i.skip ?? BankSkip.blocked),
              style: context.text.bodySmall!.copyWith(color: ok ? context.tokens.muted : color),
            ),
          ]),
        ),
        Icon(ok ? Icons.check_circle_rounded : Icons.block_rounded, color: color),
      ]),
    );
  }
}
