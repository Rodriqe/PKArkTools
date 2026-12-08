import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pkcore/pkcore.dart';

import '../../editing/draft.dart';
import '../../theme/app_theme.dart';
import '../collection/collection_common.dart';
import '../common/format.dart';
import '../common/game_icons.dart';
import '../common/species_avatar.dart';
import '../editor/pickers.dart' show GameTextX;
import '../legalize/legalize_screen.dart' show legalizeInIsolate;
import '../tools/showdown_ui.dart' show ShowdownTarget, placementFor;
import 'gametools_common.dart';

typedef _EggJob = (Pkm, Pkm, GameVersion, TrainerData, int, DataLanguage);

EggMakeResult _eggJob(_EggJob a) => EggMaker.make(a.$1, a.$2, a.$3, a.$4, language: a.$5, lang: a.$6);

/// Guardería (2.8): dos padres de la partida, un huevo legal con la herencia de ese juego, y «Eclosionar ahora».
/// Los cambios van al borrador de la partida (se pueden deshacer y se guardan como copia nueva en el Arca).
class DaycareScreen extends ConsumerStatefulWidget {
  const DaycareScreen({super.key, required this.snapshotId, required this.game});
  final int snapshotId;
  final GameVersion game;

  static Future<void> open(BuildContext context, {required int snapshotId, required GameVersion game}) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => DaycareScreen(snapshotId: snapshotId, game: game)));

  @override
  ConsumerState<DaycareScreen> createState() => _DaycareScreenState();
}

class _DaycareScreenState extends ConsumerState<DaycareScreen> {
  final List<SlotRef?> _parents = [null, null];
  bool _working = false;
  EggMakeResult? _result;

  Pkm? _mon(SaveEditor ed, int i) => _parents[i] == null ? null : ed.get(_parents[i]!);

  Future<void> _pick(SaveEditor ed, int i) async {
    final r = await pickMonFromSave(context, editor: ed, game: widget.game, selected: _parents[i]);
    if (r == null || !mounted) return;
    setState(() {
      _parents[i] = r;
      _result = null;
    });
  }

  Future<void> _make(SaveEditor ed) async {
    final a = _mon(ed, 0), b = _mon(ed, 1);
    if (a == null || b == null) return;
    setState(() {
      _working = true;
      _result = null;
    });
    final job = (a, b, widget.game, ed.readTrainer(), guessSaveLanguage(ed, fallback: context.isSpanish ? 7 : 2), context.dataLang);
    final r = legalizeInIsolate ? await compute(_eggJob, job) : await Future(() => _eggJob(job));
    if (mounted) {
      setState(() {
        _working = false;
        _result = r;
      });
    }
  }

  void _put(SaveEditor ed, Pkm pk, {required bool party, required String what}) {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final slots = placementFor(ed, 1, party ? ShowdownTarget.party : ShowdownTarget.boxes);
    if (slots.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.dayNoRoom)));
      return;
    }
    final slot = slots.first;
    try {
      ref.read(draftProvider(widget.snapshotId).notifier).apply(SetSlotEdit(slot, pk, label: what));
    } on SaveEditException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    final where = slot.isParty ? l10n.toolsParty : ed.boxName(slot.box);
    messenger.showSnackBar(SnackBar(content: Text(l10n.dayAdded(what, where))));
  }

  String _block(BuildContext c, EggBlock b, EggParents? p) {
    final l10n = c.l10n;
    return switch (b) {
      EggBlock.unsupportedGame => l10n.dayBlockUnsupported,
      EggBlock.invalidParent => l10n.dayBlockInvalid,
      EggBlock.undiscovered => l10n.dayBlockUndiscovered,
      EggBlock.twoDitto => l10n.dayBlockDitto,
      EggBlock.sameGender => l10n.dayBlockSameGender,
      EggBlock.genderless => l10n.dayBlockGenderless,
      EggBlock.noCommonGroup => l10n.dayBlockNoGroup,
      EggBlock.specialSpecies => l10n.dayBlockSpecial,
      EggBlock.needsIncense => l10n.dayBlockIncense(p == null || p.species == 0 ? '—' : speciesName(c, p.species)),
      EggBlock.noEncounter => l10n.dayBlockNoEncounter,
      EggBlock.inheritance => l10n.dayBlockInheritance,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ed = ref.watch(draftProvider(widget.snapshotId)).editor;
    if (ed == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final game = widget.game;
    final writable = !ed.readOnly && ed.canEditStorage;
    final a = _mon(ed, 0), b = _mon(ed, 1);
    final check = a != null && b != null ? EggMaker.check(a, b, game) : null;
    final res = _result;
    final out = res?.outcome;
    return ColPage(
      title: l10n.dayTitle,
      subtitle: l10n.dayIntro,
      children: [
        if (!writable) ColNote(l10n.gtNotWritable, icon: Icons.lock_outline_rounded),
        for (var i = 0; i < 2; i++) _parentCard(context, ed, i),
        if (check != null && !check.ok) ColNote(_block(context, check.block!, check), icon: Icons.block_rounded, error: true),
        const SizedBox(height: 8),
        FilledButton.icon(
          key: const ValueKey('day-make'),
          onPressed: check != null && check.ok && !_working && writable ? () => _make(ed) : null,
          icon: const Icon(Icons.egg_outlined),
          label: Text(_working ? l10n.dayMaking : l10n.dayMake),
        ),
        // Mismo espacio que entre las demás tarjetas y botones de la pantalla (8): el resultado no queda pegado al botón.
        if (_working || res != null) const SizedBox(height: 8),
        if (_working) const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
        if (res != null && out == null) ColNote(_block(context, res.block ?? EggBlock.noEncounter, res.parents), icon: Icons.block_rounded, error: true),
        if (out != null) _eggCard(context, ed, out),
        const SizedBox(height: 12),
        ColNote(l10n.dayFoot),
      ],
    );
  }

  Widget _parentCard(BuildContext context, SaveEditor ed, int i) {
    final l10n = context.l10n;
    final pk = _mon(ed, i);
    return ColCard(
      key: ValueKey('day-parent-$i'),
      onTap: () => _pick(ed, i),
      child: Row(children: [
        if (pk == null)
          const SizedBox(width: 46, height: 46, child: Icon(Icons.add_rounded))
        else
          SpeciesAvatar(species: pk.species, form: pk.form, game: widget.game, shiny: pk.isShiny, female: pk.gender == 1, size: 46),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(pk == null ? l10n.dayParent(i + 1) : '${monName(context, pk, widget.game)} ${pk.gender == 0 ? '♂' : (pk.gender == 1 ? '♀' : '')}', style: context.text.titleSmall),
            Text(
              pk == null
                  ? l10n.dayPick
                  : '${GameStrings.nature(pk.nature, context.dataLang)}${pk.heldItem == 0 ? '' : ' · ${GameStrings.itemFor(pk.heldItem, widget.game, context.dataLang)}'}',
              style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
            ),
          ]),
        ),
        if (pk != null && pk.heldItem != 0) ItemIcon(item: pk.heldItem, generation: widget.game.generation, size: 28),
        const SizedBox(width: 6),
        Text(pk == null ? '' : l10n.dayChange, style: context.text.labelMedium!.copyWith(color: context.tokens.shiny)),
      ]),
    );
  }

  Widget _eggCard(BuildContext context, SaveEditor ed, EggOutcome o) {
    final l10n = context.l10n;
    final lang = context.dataLang;
    final egg = o.egg, hatched = o.hatched;
    final inh = o.inheritance;
    final legal = Legality.check(hatched, widget.game).every((i) => i.severity != LegalitySeverity.warning);
    final partyRoom = ed.partyCount < ed.partyCapacity;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ColCard(
        key: const ValueKey('day-egg'),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Igual que las filas de los padres: icono de 46, nombre y una línea de apoyo.
          Row(children: [
            SpeciesAvatar(species: egg.species, form: egg.form, game: widget.game, egg: true, size: 46, shinyBadge: false),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.dayEggOf(pokemonName(context, egg.species, egg.form, widget.game)), style: context.text.titleSmall),
                Text(
                  legal ? '✓ ${l10n.dayLegal}' : GameStrings.nature(egg.nature, lang),
                  style: context.text.bodySmall!.copyWith(color: legal ? const Color(0xFF52C98A) : context.tokens.muted, fontWeight: legal ? FontWeight.w800 : null),
                ),
              ]),
            ),
          ]),
          const SizedBox(height: 10),
          Wrap(spacing: 6, runSpacing: 6, children: [
            GtChip(inh.natureFrom != null
                ? l10n.dayChipNatureEver(GameStrings.nature(egg.nature, lang))
                : l10n.dayChipNature(GameStrings.nature(egg.nature, lang))),
            if (inh.ivCount > 0) GtChip(l10n.dayChipIvs(inh.ivCount)),
            if (inh.eggMove != 0) GtChip(l10n.dayChipMove(GameStrings.move(inh.eggMove, lang)), gold: true),
            if (inh.ballFrom != null) GtChip(l10n.dayChipBall, leading: BallIcon(ball: hatched.ball, size: 16)),
            if (inh.abilityFrom != null) GtChip(l10n.dayChipAbility),
          ]),
        ]),
      ),
      FilledButton(
        key: const ValueKey('day-put-party'),
        onPressed: () => _put(ed, egg, party: partyRoom, what: l10n.dayWhatEgg),
        child: Text(partyRoom ? l10n.dayPutParty : l10n.dayPutBox),
      ),
      const SizedBox(height: 8),
      OutlinedButton(
        key: const ValueKey('day-hatch'),
        onPressed: () => _put(ed, hatched, party: partyRoom, what: l10n.dayWhatHatched),
        child: Text(l10n.dayHatch),
      ),
    ]);
  }
}
