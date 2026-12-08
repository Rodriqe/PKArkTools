import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pkcore/pkcore.dart';

import '../../data/collection/bank_store.dart';
import '../../data/collection/collection_providers.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import 'bank_flows.dart';
import 'collection_common.dart';

/// Banco de Pokémon (2.7): cajas sin límite y con nombre guardadas en `Bank/` del Arca.
class BankScreen extends ConsumerStatefulWidget {
  const BankScreen({super.key});

  @override
  ConsumerState<BankScreen> createState() => _BankScreenState();
}

class _BankScreenState extends ConsumerState<BankScreen> {
  String? _boxId;
  final Set<int> _sel = {};
  bool _busy = false;

  Future<String?> _askName(String title, String initial) async {
    final c = TextEditingController(text: initial);
    final l10n = context.l10n;
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(key: const ValueKey('bank-name'), controller: c, autofocus: true, maxLength: 40, decoration: InputDecoration(labelText: l10n.bankBoxName)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel)),
          FilledButton(key: const ValueKey('bank-name-ok'), onPressed: () => Navigator.pop(ctx, c.text.trim()), child: Text(MaterialLocalizations.of(ctx).okButtonLabel)),
        ],
      ),
    );
  }

  Future<void> _newBox(BankState state) async {
    final store = ref.read(bankStoreProvider)!;
    final name = await _askName(context.l10n.bankNewBox, context.l10n.bankDefaultBox(state.bank.boxes.length + 1));
    if (name == null || name.isEmpty || !mounted) return;
    setState(() => _busy = true);
    final box = await store.create(name, position: state.bank.boxes.length);
    ref.invalidate(bankProvider);
    if (mounted) {
      setState(() {
        _boxId = box.id;
        _sel.clear();
        _busy = false;
      });
    }
  }

  Future<void> _rename(BankState state, BankBox box) async {
    final store = ref.read(bankStoreProvider)!;
    final name = await _askName(context.l10n.bankRename, box.name);
    if (name == null || name.isEmpty || !mounted) return;
    box.name = name;
    await store.save(box);
    ref.invalidate(bankProvider);
  }

  Future<void> _delete(BankState state, BankBox box) async {
    final store = ref.read(bankStoreProvider)!;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    if (box.count > 0) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.bankDeleteOnlyEmpty)));
      return;
    }
    await store.retire(box);
    ref.invalidate(bankProvider);
    if (mounted) setState(() => _boxId = null);
    messenger.showSnackBar(SnackBar(content: Text(l10n.bankBoxDeleted)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = ref.watch(bankStoreProvider);
    final async = ref.watch(bankProvider);
    final state = async.value;
    if (store == null) return ColPage(title: l10n.bankTitle, children: [ColNote(l10n.bankNoFolder)]);
    if (state == null) {
      return ColPage(title: l10n.bankTitle, children: [if (async.hasError) ColNote(l10n.loadError('${async.error}'), error: true) else const Center(child: CircularProgressIndicator())]);
    }
    final bank = state.bank;
    final box = bank.boxes.where((b) => b.id == _boxId).firstOrNull ?? bank.boxes.firstOrNull;
    final readOnly = store.readOnly;
    final refs = [for (final i in _sel.toList()..sort()) if (box != null) BankRef(box.id, i)];
    return ColPage(
      title: l10n.bankTitle,
      subtitle: l10n.bankSubtitle('${bank.boxes.length}', bank.total),
      back: '/arca/coleccion',
      children: [
        if (readOnly) ColNote(l10n.bankNetworkNote, icon: Icons.lock_outline_rounded),
        if (state.unreadable.isNotEmpty) ColNote(l10n.bankUnreadable(state.unreadable.length), icon: Icons.warning_amber_rounded),
        if (state.newer.isNotEmpty) ColNote(l10n.bankNewer(state.newer.length), icon: Icons.update_rounded),
        SizedBox(
          height: 44,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (final b in bank.boxes)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  key: ValueKey('bank-box-${b.id}'),
                  selected: b.id == box?.id,
                  label: Text(b.name),
                  onSelected: (_) => setState(() {
                    _boxId = b.id;
                    _sel.clear();
                  }),
                ),
              ),
            if (!readOnly)
              ActionChip(key: const ValueKey('bank-add-box'), avatar: const Icon(Icons.add_rounded, size: 18), label: Text(l10n.bankNewBox), onPressed: _busy ? null : () => _newBox(state)),
          ]),
        ),
        const SizedBox(height: 12),
        if (box == null)
          ColNote(l10n.bankEmptyBox)
        else ...[
          Row(children: [
            Expanded(child: Text('${box.name} · ${box.count}/${BankBox.slotCount}', style: context.text.titleSmall)),
            if (!readOnly)
              PopupMenuButton<String>(
                key: const ValueKey('bank-box-menu'),
                onSelected: (v) => v == 'rename' ? _rename(state, box) : _delete(state, box),
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'rename', child: Text(l10n.bankRename)),
                  PopupMenuItem(value: 'delete', child: Text(l10n.bankDeleteBox)),
                ],
              ),
          ]),
          const SizedBox(height: 8),
          MonGrid(cells: [
            for (var i = 0; i < BankBox.slotCount; i++)
              MonCell(
                key: ValueKey('bank-slot-$i'),
                pk: box.slots[i]?.toPkm(),
                game: box.slots[i]?.game,
                selected: _sel.contains(i),
                onTap: () => setState(() => _sel.contains(i) ? _sel.remove(i) : _sel.add(i)),
              ),
          ]),
          if (box.count == 0) Padding(padding: const EdgeInsets.only(top: 12), child: ColNote(l10n.bankEmptyBox)),
        ],
        ColLabel(l10n.bankBringTitle),
        if (_sel.isNotEmpty) Text(l10n.bankSelected(_sel.length), key: const ValueKey('bank-selected'), style: context.text.titleSmall),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: FilledButton.icon(
              key: const ValueKey('bank-bring'),
              onPressed: readOnly ? null : () async {
                await BankInScreen.open(context, boxId: box?.id);
                if (mounted) setState(_sel.clear);
              },
              icon: const Icon(Icons.download_rounded),
              label: Text(l10n.bankBring),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              key: const ValueKey('bank-send'),
              onPressed: refs.isEmpty ? null : () async {
                await BankOutScreen.open(context, refs);
                if (mounted) setState(_sel.clear);
              },
              icon: const Icon(Icons.output_rounded),
              label: Text(l10n.bankSend),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        ColNote(l10n.bankFootnote),
      ],
    );
  }
}
