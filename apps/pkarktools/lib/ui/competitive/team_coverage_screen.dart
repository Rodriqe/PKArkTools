import 'package:flutter/material.dart';
import 'package:pkcore/pkcore.dart';

import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/species_avatar.dart';
import '../dex/dex_tile.dart' show TypeChip;
import '../editor/pickers.dart' show GameTextX;
import 'build_editor.dart' show championsPokemonType;

/// Nombre de una especie o Mega de Champions en el idioma de la app.
String championsSpeciesLabel(BuildContext context, ChampionsSpecies s) {
  final k = s.key;
  if (k == null || s.isMega) return s.name;
  return pokemonName(context, k.$1, k.$2, GameVersion.scarletViolet);
}

/// «×4», «×2», «½», «¼» o «0» (vacío si el daño es normal).
String multiplierLabel(double m) => switch (m) {
  0 => '0',
  0.25 => '¼',
  0.5 => '½',
  1 => '',
  _ => '×${m == m.roundToDouble() ? m.round() : m}',
};

/// Color de fondo de una celda de defensa.
Color multiplierColor(double m) => switch (m) {
  0 => const Color(0xFF5B7DB1),
  < 0.5 => const Color(0xFF2E9E68),
  < 1 => const Color(0xFF79C79D),
  1 => Colors.transparent,
  < 4 => const Color(0xFFE59A93),
  _ => const Color(0xFFD1453B),
};

/// Cobertura y debilidades de un equipo: matriz de 18 tipos × miembros con el
/// multiplicador defensivo (con las habilidades que lo cambian), totales por
/// tipo y los tipos que el equipo golpea supereficaz con sus movimientos.
class TeamCoverageScreen extends StatelessWidget {
  const TeamCoverageScreen({super.key, required this.team});
  final ChampionsTeam team;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final members = [
      for (final m in team.members)
        if (m.battleSpecies != null) m,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.compCoverageTitle)),
      body: members.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.compCoverageEmpty,
                  key: const ValueKey('coverage-empty'),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
              children: [
                Text(
                  l10n.compCoverageDefense,
                  key: const ValueKey('coverage-defense-title'),
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.compCoverageDefenseHelp(ChampionsFormat.regulation.code),
                  style: context.text.bodySmall!.copyWith(
                    color: context.tokens.muted,
                  ),
                ),
                const SizedBox(height: 10),
                _DefenseMatrix(members: members),
                const SizedBox(height: 28),
                Text(
                  l10n.compCoverageOffense,
                  key: const ValueKey('coverage-offense-title'),
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.compCoverageOffenseHelp,
                  style: context.text.bodySmall!.copyWith(
                    color: context.tokens.muted,
                  ),
                ),
                const SizedBox(height: 10),
                _OffenseList(members: members),
              ],
            ),
    );
  }
}

class _DefenseMatrix extends StatelessWidget {
  const _DefenseMatrix({required this.members});
  final List<ChampionsBuild> members;

  static const _typeW = 86.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.dataLang;
    final matrix = ChampionsAnalysis.matrix(members);
    return LayoutBuilder(
      builder: (context, c) {
        // Columnas de miembros y de totales: reparten lo que sobra, con un
        // mínimo; si no cabe, la tabla se desplaza en horizontal.
        final cols = members.length + 2;
        final cell = ((c.maxWidth - _typeW) / cols).clamp(34.0, 64.0);
        final table = Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          columnWidths: {
            0: const FixedColumnWidth(_typeW),
            for (var i = 1; i <= cols; i++) i: FixedColumnWidth(cell),
          },
          children: [
            TableRow(
              children: [
                const SizedBox.shrink(),
                for (final m in members)
                  Tooltip(
                    message: championsSpeciesLabel(context, m.battleSpecies!),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: switch (m.battleSpecies!.iconKey) {
                        (final s, final f) => SpeciesAvatar(
                          species: s,
                          form: f,
                          game: GameVersion.scarletViolet,
                          size: 30,
                        ),
                        null => const Icon(
                          Icons.help_outline_rounded,
                          size: 24,
                        ),
                      },
                    ),
                  ),
                _Head(
                  l10n.compCoverageWeak,
                  key: const ValueKey('coverage-head-weak'),
                ),
                _Head(
                  l10n.compCoverageResist,
                  key: const ValueKey('coverage-head-resist'),
                ),
              ],
            ),
            for (final (ti, t) in ChampionsAnalysis.types.indexed)
              TableRow(
                key: ValueKey('coverage-row-$t'),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 2,
                      horizontal: 2,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TypeChip(championsPokemonType(t), dense: true),
                    ),
                  ),
                  for (final (mi, cellData) in matrix[ti].indexed)
                    _Cell(
                      key: ValueKey('coverage-cell-$t-$mi'),
                      cell: cellData,
                      tooltip: cellData.changedBy.isEmpty
                          ? null
                          : ChampionsDex.ability(cellData.changedBy) != null
                          ? ChampionsDex.abilityName(cellData.changedBy, lang)
                          : ChampionsDex.itemName(cellData.changedBy, lang),
                    ),
                  _Total(
                    key: ValueKey('coverage-weak-$t'),
                    value: ChampionsAnalysis.totals(matrix[ti]).weak,
                    color: const Color(0xFFD1453B),
                  ),
                  _Total(
                    key: ValueKey('coverage-resist-$t'),
                    value:
                        ChampionsAnalysis.totals(matrix[ti]).resist +
                        ChampionsAnalysis.totals(matrix[ti]).immune,
                    color: const Color(0xFF2E9E68),
                  ),
                ],
              ),
          ],
        );
        final needed = _typeW + cell * cols;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(width: needed, child: table),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              children: [
                for (final m in const [4.0, 2.0, 0.5, 0.25, 0.0])
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 28,
                        height: 20,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: multiplierColor(m),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          multiplierLabel(m),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                Text(
                  l10n.compCoverageAbilityNote,
                  style: context.text.bodySmall!.copyWith(
                    color: context.tokens.muted,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Head extends StatelessWidget {
  const _Head(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 1),
    child: Text(
      text,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: context.text.labelSmall!.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}

class _Cell extends StatelessWidget {
  const _Cell({super.key, required this.cell, this.tooltip});
  final DefenseCell cell;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final mark = cell.changedBy.isEmpty ? '' : '*';
    final text = '${multiplierLabel(cell.mult)}$mark';
    final strong = cell.mult == 4 || cell.mult == 0 || cell.mult == 0.25;
    final child = Container(
      margin: const EdgeInsets.all(1),
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: multiplierColor(cell.mult),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: cell.mult == 1
              ? context.colors.onSurface
              : (strong ? Colors.white : Colors.black87),
        ),
      ),
    );
    return tooltip == null ? child : Tooltip(message: tooltip!, child: child);
  }
}

class _Total extends StatelessWidget {
  const _Total({super.key, required this.value, required this.color});
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.all(1),
    height: 24,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: value == 0
          ? Colors.transparent
          : color.withValues(alpha: (0.18 + 0.2 * value).clamp(0.0, 0.8)),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      value == 0 ? '·' : '$value',
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: context.colors.onSurface,
      ),
    ),
  );
}

class _OffenseList extends StatelessWidget {
  const _OffenseList({required this.members});
  final List<ChampionsBuild> members;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.dataLang;
    final off = ChampionsAnalysis.offense(members);
    final uncovered = ChampionsAnalysis.uncovered(members);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (members.every((m) => m.moves.isEmpty))
          Text(
            l10n.compCoverageNoMoves,
            key: const ValueKey('coverage-no-moves'),
          )
        else ...[
          Text(
            uncovered.isEmpty
                ? l10n.compCoverageAll
                : l10n.compCoverageMissing(uncovered.length),
            key: const ValueKey('coverage-summary'),
            style: context.text.bodyMedium!.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (uncovered.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final t in uncovered)
                  TypeChip(championsPokemonType(t), dense: true),
              ],
            ),
          ],
          const SizedBox(height: 10),
          for (final t in ChampionsAnalysis.types)
            Padding(
              key: ValueKey('coverage-off-$t'),
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 92,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TypeChip(championsPokemonType(t), dense: true),
                    ),
                  ),
                  Expanded(
                    child: off[t]!.isEmpty
                        ? Text(
                            '—',
                            style: context.text.bodySmall!.copyWith(
                              color: context.tokens.muted,
                            ),
                          )
                        : Text(
                            [
                              for (final h in off[t]!)
                                '${ChampionsDex.moveName(h.move, lang)} (${championsSpeciesLabel(context, members[h.member].battleSpecies!)})',
                            ].join(', '),
                            style: context.text.bodySmall,
                          ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
