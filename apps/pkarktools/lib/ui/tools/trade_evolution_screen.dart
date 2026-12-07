import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pkcore/pkcore.dart';

import '../../editing/draft.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/game_icons.dart';
import '../common/species_avatar.dart';
import '../editor/pickers.dart' show GameTextX;
import '../detail/pokemon_views.dart' show kSelectionGold;

/// Evolución por intercambio (2.5): la ficha del Pokémon, lo que pide el juego
/// y el botón para evolucionarlo; debajo, los demás Pokémon de la partida que
/// también pueden. Todo pasa por el borrador (se puede deshacer y se guarda
/// como copia nueva en el Arca).
class TradeEvolutionScreen extends ConsumerStatefulWidget {
  const TradeEvolutionScreen({super.key, required this.snapshotId, required this.game, this.focus});
  final int snapshotId;
  final GameVersion game;

  /// Hueco del Pokémon abierto (null = solo la lista de los que pueden evolucionar).
  final SlotRef? focus;

  static Future<void> open(BuildContext context, {required int snapshotId, required GameVersion game, SlotRef? focus}) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => TradeEvolutionScreen(snapshotId: snapshotId, game: game, focus: focus),
      ));

  @override
  ConsumerState<TradeEvolutionScreen> createState() => _TradeEvolutionScreenState();
}

class _TradeEvolutionScreenState extends ConsumerState<TradeEvolutionScreen> {
  int _option = 0;

  void _evolve(SlotRef ref0, int toSpecies, {bool close = false}) {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final editor = ref.read(draftProvider(widget.snapshotId)).editor!;
    final pk = editor.get(ref0);
    final name = pk == null ? '' : speciesName(context, toSpecies);
    try {
      ref.read(draftProvider(widget.snapshotId).notifier).apply(EvolveSlotsEdit([ref0], targets: {ref0: toSpecies}));
    } on SaveEditException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(l10n.tradeEvoDone(name))));
    if (close && mounted) Navigator.of(context).pop();
  }

  String _where(SaveEditor e, SlotRef r) {
    final l10n = context.l10n;
    return r.isParty ? l10n.tradeEvoInParty : e.boxName(r.box);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final editor = ref.watch(draftProvider(widget.snapshotId)).editor;
    if (editor == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final game = widget.game;
    final lang = context.dataLang;
    final focus = widget.focus;
    final focusPk = focus == null ? null : editor.get(focus);
    final focusOptions = focusPk == null ? const <TradeEvolutionOption>[] : TradeEvolution.options(focusPk, game);
    final needs = focusPk == null || focusOptions.isNotEmpty ? const <TradeEvolutionOption>[] : TradeEvolution.needingItem(focusPk, game);
    if (_option >= focusOptions.length) _option = 0;
    final others = [for (final c in TradeEvolution.inSave(editor)) if (c.$1 != focus) c];
    final pad = MediaQuery.sizeOf(context).width < 720 ? 16.0 : 32.0;
    String itemName(int id) => GameStrings.itemFor(id, game, lang);
    final selected = focusOptions.isEmpty ? null : focusOptions[_option];
    final writable = !editor.readOnly && editor.canEditStorage;

    return Scaffold(
      appBar: AppBar(
        title: Text(focusPk == null
            ? l10n.tradeEvoTitle
            : '${pokemonName(context, focusPk.species, focusPk.form, game)} · ${l10n.level(focusPk.level)}'),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(pad, 8, pad, 24),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (focusPk != null) ...[
                  _Panel(
                    child: Row(children: [
                      SpeciesAvatar(species: focusPk.species, form: focusPk.form, game: game, female: focusPk.gender == 1, shiny: focusPk.isShiny, size: 52),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(pokemonName(context, focusPk.species, focusPk.form, game), style: context.text.titleMedium),
                          Text(
                            focusPk.heldItem == 0 ? l10n.tradeEvoNoItem : l10n.tradeEvoHolds(itemName(focusPk.heldItem)),
                            style: context.text.bodySmall!.copyWith(color: tokens.muted),
                          ),
                        ]),
                      ),
                      if (focusPk.heldItem != 0) ItemIcon(item: focusPk.heldItem, generation: game.generation, size: 30),
                    ]),
                  ),
                  const SizedBox(height: 18),
                  _Label(l10n.tradeEvoTitle),
                  const SizedBox(height: 8),
                  if (selected != null)
                    for (var i = 0; i < focusOptions.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _OptionCard(
                          key: ValueKey('evo-option-$i'),
                          selected: i == _option,
                          onTap: () => setState(() => _option = i),
                          from: focusPk,
                          option: focusOptions[i],
                          game: game,
                          toName: pokemonName(context, focusOptions[i].toSpecies, focusOptions[i].toForm, game),
                          condition: focusOptions[i].consumesItem
                              ? l10n.tradeEvoWithItem(itemName(focusOptions[i].item))
                              : l10n.tradeEvoPlain,
                          note: focusOptions[i].consumesItem
                              ? l10n.tradeEvoConsumes(itemName(focusOptions[i].item))
                              : l10n.tradeEvoKeeps,
                        ),
                      )
                  else if (needs.isNotEmpty)
                    for (final n in needs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _Panel(
                          child: Row(children: [
                            ItemIcon(item: n.item, generation: game.generation, size: 30),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                l10n.tradeEvoNeedsItem(itemName(n.item), pokemonName(context, n.toSpecies, n.toForm, game)),
                                style: context.text.bodyMedium,
                              ),
                            ),
                          ]),
                        ),
                      )
                  else
                    _Panel(child: Text(l10n.tradeEvoCannot, style: context.text.bodyMedium)),
                  const SizedBox(height: 14),
                ],
                if (others.isNotEmpty) ...[
                  _Label(l10n.tradeEvoOthers),
                  const SizedBox(height: 8),
                  for (final c in others)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: _Panel(
                        key: ValueKey('evo-other-${c.$1}'),
                        child: Row(children: [
                          SpeciesAvatar(species: c.$2.species, form: c.$2.form, game: game, size: 36, shiny: c.$2.isShiny),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(
                                '${pokemonName(context, c.$2.species, c.$2.form, game)} → ${pokemonName(context, c.$3.first.toSpecies, c.$3.first.toForm, game)}',
                                style: context.text.titleSmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${_where(editor, c.$1)} · ${c.$2.heldItem == 0 ? l10n.tradeEvoNoItemShort : itemName(c.$2.heldItem)}',
                                style: context.text.bodySmall!.copyWith(color: tokens.muted),
                              ),
                            ]),
                          ),
                          ActionChip(
                            key: ValueKey('evo-other-go-${c.$1}'),
                            label: Text(l10n.tradeEvoAction),
                            backgroundColor: kSelectionGold.withValues(alpha: 0.18),
                            onPressed: writable ? () => _evolve(c.$1, c.$3.first.toSpecies) : null,
                          ),
                        ]),
                      ),
                    ),
                ],
                if (focusPk == null && others.isEmpty) _Panel(child: Text(l10n.tradeEvoNone, style: context.text.bodyMedium)),
                const SizedBox(height: 12),
                Text(l10n.tradeEvoFoot, style: context.text.bodySmall!.copyWith(color: tokens.muted)),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: selected == null
          ? null
          : SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(pad, 8, pad, 12),
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const ValueKey('evo-go'),
                        onPressed: writable ? () => _evolve(focus!, selected.toSpecies, close: true) : null,
                        child: Text(l10n.tradeEvoButton(pokemonName(context, selected.toSpecies, selected.toForm, game))),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(),
      style: context.text.labelMedium!.copyWith(color: kSelectionGold, fontWeight: FontWeight.w800, letterSpacing: 0.8));
}

class _Panel extends StatelessWidget {
  const _Panel({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.tokens.raised,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.tokens.hairline),
        ),
        child: child,
      );
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    super.key,
    required this.selected,
    required this.onTap,
    required this.from,
    required this.option,
    required this.game,
    required this.toName,
    required this.condition,
    required this.note,
  });
  final bool selected;
  final VoidCallback onTap;
  final Pkm from;
  final TradeEvolutionOption option;
  final GameVersion game;
  final String toName, condition, note;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Material(
      color: tokens.raised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: selected ? kSelectionGold : tokens.hairline, width: selected ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              SpeciesAvatar(species: from.species, form: from.form, game: game, size: 42, shiny: from.isShiny),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.arrow_forward_rounded, color: tokens.muted)),
              SpeciesAvatar(species: option.toSpecies, form: option.toForm, game: game, size: 42, shiny: from.isShiny),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(toName, style: context.text.titleMedium),
                  Text(condition, style: context.text.bodySmall!.copyWith(color: tokens.muted)),
                ]),
              ),
            ]),
            const SizedBox(height: 8),
            Text(note, style: context.text.bodySmall!.copyWith(color: tokens.muted)),
          ]),
        ),
      ),
    );
  }
}
