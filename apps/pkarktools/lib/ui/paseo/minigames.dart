import 'package:flutter/material.dart';
import 'package:pkcore/pkcore.dart';

import '../../data/walk_runner.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/species_avatar.dart';
import 'paseo_widgets.dart';

/// Pantalla 3 del Paseo (Pokéradar): 4 matas, una se mueve; al tocarla aparece un Pokémon de la ruta y se combate
/// con Atacar, Esquivar y Lanzar Poké Ball (reglas del Pokéwalker: 4 PS cada uno).
class RadarPage extends StatelessWidget {
  const RadarPage({super.key, required this.runner, required this.round});
  final WalkRunner runner;
  final RadarRound round;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: runner,
      builder: (context, _) {
        final b = round.battle;
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.pwRadarTitle),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text('${runner.session.wattsLeft} W', key: const ValueKey('pw-radar-watts'), style: context.text.labelLarge),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    if (b == null && !round.missed) ...[
                      Text(
                        l10n.pwRadarHint,
                        key: const ValueKey('pw-radar-hint'),
                        style: context.text.bodyMedium!.copyWith(color: context.tokens.muted),
                      ),
                      const SizedBox(height: 14),
                      _patches(context),
                    ],
                    if (round.missed) ...[
                      _patches(context, enabled: false),
                      const SizedBox(height: 14),
                      Text(l10n.pwRadarMissed, key: const ValueKey('pw-radar-missed'), style: context.text.titleSmall),
                    ],
                    if (b != null) _battle(context, b),
                    if (runner.session.captures.isNotEmpty) ...[
                      PaseoLabel(l10n.pwCaptures),
                      for (final c in runner.session.captures)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: PaseoCard(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            child: Row(
                              children: [
                                SpeciesAvatar(
                                  species: c.pk.species,
                                  size: 32,
                                  game: GameVersion.heartGoldSoulSilver,
                                  female: c.pk.gender == 1,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${speciesName(context, c.pk.species)} · ${l10n.pwLevel(c.pk.level)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.text.titleSmall,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                    const SizedBox(height: 18),
                    Text(l10n.pwRadarNote, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
                    if (round.over) ...[
                      const SizedBox(height: 18),
                      FilledButton(
                        key: const ValueKey('pw-radar-back'),
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.pwBackToWalk),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Cuadrícula 2×2 de matas.
  Widget _patches(BuildContext context, {bool enabled = true}) => GridView.count(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    crossAxisCount: 2,
    mainAxisSpacing: 10,
    crossAxisSpacing: 10,
    children: [
      for (var i = 0; i < WalkerRules.radarPatches; i++)
        Bush(
          key: ValueKey('pw-bush-$i'),
          semantics: '${i + 1}',
          label: i == round.active && enabled ? '!' * round.marks : null,
          state: i == round.active && enabled ? BushState.hit : BushState.idle,
          onTap: enabled ? () => runner.tapPatch(round, i) : null,
        ),
    ],
  );

  Widget _battle(BuildContext context, RadarBattle b) {
    final l10n = context.l10n;
    final slot = runner.session.course.slots[round.slotIndex];
    final name = speciesName(context, slot.species);
    final walker = runner.session.walker;
    final over = b.end != BattleEnd.none;
    final chance = (RadarBattle.catchChance(b.wildHp) * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PaseoCard(
          key: const ValueKey('pw-wild'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SpeciesAvatar(species: slot.species, size: 46, game: GameVersion.heartGoldSoulSilver, female: slot.gender == 1),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.pwWild(name), style: context.text.titleSmall),
                        Text(l10n.pwLevel(slot.level), style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _Hp(label: l10n.pwHpWild, hp: b.wildHp, key: const ValueKey('pw-hp-wild')),
              const SizedBox(height: 6),
              _Hp(label: l10n.pwHpYou, hp: b.walkerHp, key: const ValueKey('pw-hp-you'), species: walker.species),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (!over) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                key: const ValueKey('pw-act-attack'),
                onPressed: () => runner.act(round, WalkerAction.attack),
                child: Text(l10n.pwActAttack),
              ),
              OutlinedButton(
                key: const ValueKey('pw-act-evade'),
                onPressed: () => runner.act(round, WalkerAction.evade),
                child: Text(l10n.pwActEvade),
              ),
              FilledButton(
                key: const ValueKey('pw-act-catch'),
                onPressed: () => runner.act(round, WalkerAction.catchIt),
                child: Text(l10n.pwActCatch),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.pwCatchChance('$chance'),
            key: const ValueKey('pw-chance'),
            style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
          ),
        ] else
          Text(_endText(context, b.end, name), key: const ValueKey('pw-radar-end'), style: context.text.titleSmall),
      ],
    );
  }

  String _endText(BuildContext context, BattleEnd end, String name) {
    final l10n = context.l10n;
    return switch (end) {
      BattleEnd.caught => l10n.pwEndCaught(name),
      BattleEnd.brokeFree => l10n.pwEndBrokeFree,
      BattleEnd.fled => l10n.pwEndFled,
      BattleEnd.wildFainted => l10n.pwEndWildFainted,
      BattleEnd.walkerFainted => l10n.pwEndWalkerFainted,
      BattleEnd.none => '',
    };
  }
}

/// Barra de 4 PS en cuatro tramos.
class _Hp extends StatelessWidget {
  const _Hp({super.key, required this.label, required this.hp, this.species});
  final String label;
  final int hp;
  final int? species;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: 84,
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.labelMedium),
      ),
      Expanded(
        child: Row(
          children: [
            for (var i = 0; i < WalkerRules.battleHp; i++)
              Expanded(
                child: Container(
                  height: 10,
                  margin: EdgeInsets.only(right: i == WalkerRules.battleHp - 1 ? 0 : 4),
                  decoration: BoxDecoration(
                    color: i < hp ? const Color(0xFF58C98A) : context.tokens.sunken,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(width: 8),
      Text('${hp.clamp(0, 4)}/4', style: context.text.labelSmall),
    ],
  );
}

/// Búsqueda de objetos (Dowsing Machine): 6 matas en 3×2, 2 intentos y pistas «cerca / lejos».
class DowsingPage extends StatelessWidget {
  const DowsingPage({super.key, required this.runner, required this.round});
  final WalkRunner runner;
  final DowsingRound round;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: runner,
      builder: (context, _) {
        final d = round.dowsing;
        final name = itemName(context, round.item);
        final hint = switch (round.last) {
          DowsingResult.near => l10n.pwNear,
          DowsingResult.far => l10n.pwFar,
          DowsingResult.found => l10n.pwFound(name),
          DowsingResult.over => l10n.pwNotFound,
          null => l10n.pwDowseHint,
        };
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.pwDowseTitle),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(child: Text('${runner.session.wattsLeft} W', style: context.text.labelLarge)),
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    Text(hint, key: const ValueKey('pw-dowse-hint'), style: context.text.titleSmall),
                    const SizedBox(height: 14),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      children: [
                        for (var i = 0; i < WalkerRules.dowsingPatches; i++)
                          Bush(
                            key: ValueKey('pw-dig-$i'),
                            semantics: '${i + 1}',
                            label: round.tried.contains(i) ? (i == d.hidden ? '★' : '·') : null,
                            state: round.tried.contains(i) ? (i == d.hidden ? BushState.hit : BushState.empty) : BushState.idle,
                            onTap: d.finished || round.tried.contains(i) ? null : () => runner.dig(round, i),
                          ),
                      ],
                    ),
                    if (round.last == DowsingResult.found) ...[
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ItemChip(item: round.item),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Text(l10n.pwDowseNote, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
                    if (d.finished) ...[
                      const SizedBox(height: 18),
                      FilledButton(
                        key: const ValueKey('pw-dowse-back'),
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.pwBackToWalk),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
