import 'package:flutter/material.dart';
import 'package:pkcore/pkcore.dart';

import '../../theme/app_theme.dart';
import '../collection/collection_common.dart';
import '../common/format.dart';

/// Una etiqueta pequeña (naturaleza, IVs heredados…).
class GtChip extends StatelessWidget {
  const GtChip(this.text, {super.key, this.gold = false, this.leading});
  final String text;
  final bool gold;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: gold ? t.shiny.withValues(alpha: 0.16) : t.sunken,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (leading != null) ...[leading!, const SizedBox(width: 5)],
        Flexible(child: Text(text, style: context.text.labelMedium!.copyWith(color: gold ? t.shiny : null, fontWeight: FontWeight.w700))),
      ]),
    );
  }
}

/// Todos los Pokémon (que no sean huevos) de una partida: equipo y cajas.
List<SlotRef> monsOf(SaveEditor ed, {bool eggs = false}) => [
      for (var i = 0; i < ed.partyCount; i++)
        if (ed.get(SlotRef.party(i)) case final p? when eggs || !p.isEgg) SlotRef.party(i),
      for (var b = 0; b < ed.boxCount; b++)
        for (var s = 0; s < ed.boxSlotCount; s++)
          if (ed.get(SlotRef.box(b, s)) case final p? when eggs || !p.isEgg) SlotRef.box(b, s),
    ];

/// Elige un Pokémon de la partida (equipo o una caja a la vez).
Future<SlotRef?> pickMonFromSave(BuildContext context, {required SaveEditor editor, required GameVersion game, SlotRef? selected, bool Function(Pkm)? where}) =>
    showModalBottomSheet<SlotRef>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => _PickSheet(editor: editor, game: game, selected: selected, where: where),
    );

class _PickSheet extends StatefulWidget {
  const _PickSheet({required this.editor, required this.game, this.selected, this.where});
  final SaveEditor editor;
  final GameVersion game;
  final SlotRef? selected;
  final bool Function(Pkm)? where;

  @override
  State<_PickSheet> createState() => _PickSheetState();
}

class _PickSheetState extends State<_PickSheet> {
  late int _box = widget.selected?.box ?? (widget.editor.partyCount > 0 ? -1 : 0);

  @override
  Widget build(BuildContext context) {
    final ed = widget.editor;
    final refs = _box < 0
        ? [for (var i = 0; i < ed.partyCount; i++) SlotRef.party(i)]
        : [for (var s = 0; s < ed.boxSlotCount; s++) SlotRef.box(_box, s)];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        DropdownButton<int>(
          key: const ValueKey('gt-pick-box'),
          isExpanded: true,
          value: _box,
          items: [
            if (ed.partyCount > 0) DropdownMenuItem(value: -1, child: Text(context.l10n.toolsParty)),
            for (var b = 0; b < ed.boxCount; b++) DropdownMenuItem(value: b, child: Text(ed.boxName(b))),
          ],
          onChanged: (v) => setState(() => _box = v ?? 0),
        ),
        const SizedBox(height: 8),
        Flexible(
          child: SingleChildScrollView(
            child: MonGrid(cells: [
              for (final r in refs)
                MonCell(
                  key: ValueKey('gt-pick-${r.box}-${r.slot}'),
                  pk: ed.get(r) != null && !ed.get(r)!.isEgg && (widget.where?.call(ed.get(r)!) ?? true) ? ed.get(r) : null,
                  game: widget.game,
                  selected: r == widget.selected,
                  onTap: () => Navigator.of(context).pop(r),
                ),
            ]),
          ),
        ),
      ]),
    );
  }
}
