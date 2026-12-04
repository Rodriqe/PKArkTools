import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pkcore/pkcore.dart';

import '../../l10n/app_localizations.dart';

import '../../data/suggested_sets.dart';
import '../../data/update/champions_meta.dart';
import '../../theme/app_theme.dart';
import '../../theme/game_palette.dart' show TypePalette;
import '../common/format.dart';
import '../common/game_icons.dart';
import '../dex/dex_tile.dart' show TypeChip;
import '../editor/pickers.dart' show GameTextX;
import 'build_editor.dart' show championsPokemonType;
import 'mega_ability.dart';

/// Nombres de las seis estadísticas (PS … Vel) en el idioma de la interfaz.
List<String> _statNames(bool es) =>
    es ? const ['PS', 'At', 'Df', 'AE', 'DE', 'Ve'] : const ['HP', 'Atk', 'Def', 'SpA', 'SpD', 'Spe'];

String _pct(double v) => v >= 10 ? v.round().toString() : v.toStringAsFixed(1);

/// Lo que se ve de un Pokémon que no está en los datos: el motivo.
enum _Reason { noData, noneForMon }

/// «Sets sugeridos»: los más comunes de la regulación vigente para el Pokémon
/// de [build], con su fuente y muestra, y un toque para aplicar uno. Va
/// plegable dentro del editor de miembros de Mis equipos.
class SuggestedSetsSection extends ConsumerWidget {
  const SuggestedSetsSection({
    super.key,
    required this.member,
    required this.onApplied,
    this.initiallyExpanded = false,
    this.keyPrefix = 'sets',
  });

  final ChampionsBuild member;
  final VoidCallback onApplied;
  final bool initiallyExpanded;
  final String keyPrefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meta = ref.watch(championsMetaProvider).value?.meta;
    final found = meta?.suggestionsFor(member);
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: context.colors.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: ValueKey('$keyPrefix-tile'),
          initiallyExpanded: initiallyExpanded,
          leading: Icon(Icons.auto_awesome_rounded, color: context.colors.primary),
          title: Text(context.l10n.setsTitle),
          subtitle: found == null ? null : Text(_sourceLine(context, meta!, found), style: context.text.bodySmall),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          children: [SuggestedSetsList(member: member, onApplied: onApplied, keyPrefix: keyPrefix, showSource: false)],
        ),
      ),
    );
  }
}

String _sourceLine(BuildContext context, ChampionsMeta meta, SuggestedSpecies s) {
  final l10n = context.l10n;
  if (meta.setsFromTournaments) {
    return l10n.setsUsedTournaments(_pct(s.usage), meta.regulationCode);
  }
  return l10n.setsUsedSmogon(_pct(s.usage), meta.regulationCode, '${meta.setsSource?['month'] ?? ''}');
}

/// Los sets en sí (sin marco): los usa la sección de Mis equipos y la hoja de
/// la calculadora de estadísticas.
class SuggestedSetsList extends ConsumerWidget {
  const SuggestedSetsList({
    super.key,
    required this.member,
    required this.onApplied,
    this.keyPrefix = 'sets',
    this.showSource = true,
  });
  final bool showSource;
  final ChampionsBuild member;
  final VoidCallback onApplied;
  final String keyPrefix;

  void _apply(BuildContext context, SuggestedSet s) {
    final l10n = context.l10n;
    final before = snapshotBuild(member);
    final r = applySuggestedSet(member, s);
    final skipped = r.skippedMoves + (r.itemSkipped ? 1 : 0) + (r.abilitySkipped ? 1 : 0);
    final msg = !r.applied
        ? l10n.setsNotAllowed
        : skipped > 0
        ? l10n.setsAppliedPartial(skipped)
        : s.sp == null
        ? '${l10n.setsApplied} ${l10n.setsPointsKept}'
        : l10n.setsApplied;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          action: r.applied
              ? SnackBarAction(
                  label: l10n.setsUndo,
                  onPressed: () {
                    restoreBuild(member, before);
                    onApplied();
                  },
                )
              : null,
        ),
      );
    if (r.applied) onApplied();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final status = ref.watch(championsMetaProvider).value;
    final meta = status?.meta;
    final found = meta?.suggestionsFor(member);
    final muted = context.text.bodySmall!.copyWith(color: context.tokens.muted);
    if (found == null) {
      final reason = meta == null || meta.sets.isEmpty ? _Reason.noData : _Reason.noneForMon;
      final code = ChampionsFormat.regulation.code;
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          reason == _Reason.noData ? l10n.setsNoData(code) : l10n.setsNoneForMon(code),
          key: ValueKey('$keyPrefix-empty'),
          style: muted,
        ),
      );
    }
    final labels = setLabels(l10n, context.dataLang, found.sets);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showSource) ...[
          Text(_sourceLine(context, meta!, found), key: ValueKey('$keyPrefix-source'), style: muted),
          const SizedBox(height: 8),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, set) in found.sets.indexed)
              _SetButton(
                key: ValueKey('$keyPrefix-card-$i'),
                set: set,
                species: member.species,
                label: labels[i],
                applyKey: ValueKey('$keyPrefix-apply-$i'),
                onApply: () => _apply(context, set),
              ),
          ],
        ),
      ],
    );
  }
}

String roleLabel(AppLocalizations l10n, SetRole r) => switch (r) {
  SetRole.scarfSweeper => l10n.setsRoleScarf,
  SetRole.trickRoomSetter => l10n.setsRoleTrickRoom,
  SetRole.fakeOutSupport => l10n.setsRoleFakeOut,
  SetRole.setupSweeper => l10n.setsRoleSetup,
  SetRole.glassCannon => l10n.setsRoleGlass,
  SetRole.bulkySupport => l10n.setsRoleBulky,
  SetRole.tank => l10n.setsRoleTank,
  SetRole.balanced => l10n.setsRoleBalanced,
};

/// Etiquetas de los botones: el papel del set y, si dos o más sets tienen el
/// mismo, la diferencia clave como segunda palabra («Apoyo Sorpresa · Baya
/// Zidra»): el objeto si cambia, si no un movimiento que los distinga, si no
/// la naturaleza; y un número si aun así coinciden.
List<String> setLabels(AppLocalizations l10n, DataLanguage lang, List<SuggestedSet> sets) {
  final base = [for (final s in sets) roleLabel(l10n, classifySet(s))];
  String itemOf(SuggestedSet s) {
    final it = ChampionsDex.itemByName(s.item);
    return it == null ? s.item : ChampionsDex.itemName(it.id, lang);
  }

  String moveOf(SuggestedSet s, Iterable<SuggestedSet> others) {
    for (final m in s.moves) {
      if (others.every((o) => !o.moves.contains(m))) {
        final d = ChampionsDex.move(ChampionsDex.toId(m));
        return d == null ? m : ChampionsDex.moveName(d, lang);
      }
    }
    return '';
  }

  String natureOf(SuggestedSet s) {
    final n = Showdown.natureId(s.nature);
    return n == null ? s.nature : GameStrings.nature(n, lang);
  }

  final out = [...base];
  for (final role in base.toSet()) {
    final group = [
      for (var i = 0; i < sets.length; i++)
        if (base[i] == role) i,
    ];
    if (group.length < 2) continue;
    final ss = [for (final i in group) sets[i]];
    List<String> by(String Function(SuggestedSet, List<SuggestedSet>) f) => [
      for (final s in ss)
        f(s, [
          for (final o in ss)
            if (!identical(o, s)) o,
        ]),
    ];
    bool distinct(List<String> v) => v.every((x) => x.isNotEmpty) && v.toSet().length == v.length;
    var chosen = by((s, _) => itemOf(s));
    if (!distinct(chosen)) chosen = by(moveOf);
    if (!distinct(chosen)) chosen = by((s, _) => natureOf(s));
    if (!distinct(chosen)) chosen = [for (var k = 0; k < ss.length; k++) '${k + 1}'];
    for (var k = 0; k < group.length; k++) {
      out[group[k]] = '${base[group[k]]} · ${chosen[k]}';
    }
  }
  return out;
}

/// Detalle completo del set (objeto, habilidad, naturaleza, movimientos y puntos).
String setDetail(BuildContext context, SuggestedSet set, {ChampionsSpecies? species}) {
  final l10n = context.l10n;
  final lang = context.dataLang;
  final item = ChampionsDex.itemByName(set.item);
  final nat = Showdown.natureId(set.nature);
  final names = _statNames(context.isSpanish);
  final sp = set.sp;
  return [
    if (set.item.isNotEmpty) item == null ? set.item : ChampionsDex.itemName(item.id, lang),
    if (set.ability.isNotEmpty)
      abilityWithMega(
        context,
        ChampionsDex.toId(set.ability),
        ChampionsDex.megaForStone(species, item?.id ?? ChampionsDex.toId(set.item)),
      ),
    if (set.nature.isNotEmpty) nat == null ? set.nature : GameStrings.nature(nat, lang),
    [
      for (final m in set.moves)
        if (ChampionsDex.move(ChampionsDex.toId(m)) case final d?) ChampionsDex.moveName(d, lang) else m,
    ].join(' · '),
    sp == null
        ? '${l10n.setsPoints}: —'
        : '${l10n.setsPoints}: ${[for (var i = 0; i < 6; i++)
            if (sp[i] > 0) '${names[i]} ${sp[i]}'].join(' · ')}',
  ].join('\n');
}

/// Un set como botón: su papel («Cañón de cristal») y, pequeño, su uso. Un
/// toque lo aplica; pulsación larga o ratón encima enseñan el detalle.
class _SetButton extends StatelessWidget {
  const _SetButton({
    super.key,
    required this.set,
    required this.species,
    required this.label,
    required this.applyKey,
    required this.onApply,
  });
  final SuggestedSet set;
  final ChampionsSpecies? species;
  final String label;
  final Key applyKey;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.text.bodySmall!.copyWith(color: context.tokens.muted, fontSize: 11);
    return Tooltip(
      message: setDetail(context, set, species: species),
      triggerMode: TooltipTriggerMode.longPress,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 130, maxWidth: 220),
        child: OutlinedButton(
          key: applyKey,
          onPressed: onApply,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, textAlign: TextAlign.center, key: const ValueKey('set-role')),
              const SizedBox(height: 2),
              Text(
                set.pct == null ? l10n.setsMostCommon : l10n.setsUsagePct(_pct(set.pct!)),
                style: muted,
                key: const ValueKey('set-usage'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Movimiento con su tipo (píldora de color con el nombre del tipo).
class _MoveChip extends StatelessWidget {
  const _MoveChip(this.name, this.type);
  final String name;
  final PokemonType type;

  @override
  Widget build(BuildContext context) {
    final color = TypePalette.of(type);
    return Container(
      key: const ValueKey('member-move'),
      padding: const EdgeInsets.fromLTRB(8, 3, 6, 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color.withValues(alpha: 0.55)),
        borderRadius: BorderRadius.circular(10),
      ),
      // «Nombre [Tipo]» en una línea: si no cabe se recorta el nombre, nunca el tipo.
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
          ),
          const SizedBox(width: 6),
          TypeChip(type, dense: true),
        ],
      ),
    );
  }
}

/// Hoja inferior con los sets sugeridos (calculadora de estadísticas).
Future<void> showSuggestedSetsSheet(BuildContext context, ChampionsBuild build, VoidCallback onApplied) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 720),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(ctx.l10n.setsTitle, style: ctx.text.titleMedium),
              const SizedBox(height: 8),
              SuggestedSetsList(
                member: build,
                keyPrefix: 'sheet',
                onApplied: () {
                  Navigator.of(ctx).pop();
                  onApplied();
                },
              ),
            ],
          ),
        ),
      ),
    );

/// Objeto (con su icono), naturaleza, habilidad y movimientos de un miembro,
/// compactos y con salto de línea, para la lista del equipo.
class MemberGearSummary extends StatelessWidget {
  const MemberGearSummary(this.member, {super.key});
  final ChampionsBuild member;

  @override
  Widget build(BuildContext context) {
    final lang = context.dataLang;
    final muted = context.text.bodySmall!.copyWith(color: context.tokens.muted);
    final item = ChampionsDex.item(member.item);
    final iconId = item == null ? null : Showdown.itemId(item.name, 9);
    final abName = abilityWithMega(context, member.ability, member.shownMega);
    final natName = GameStrings.nature(member.nature, lang);
    final moves = [for (final id in member.moves) ?ChampionsDex.move(id)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (item != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (iconId != null) ItemIcon(item: iconId, size: 20),
                  if (iconId != null) const SizedBox(width: 3),
                  Flexible(
                    child: Text(
                      ChampionsDex.itemName(item.id, lang),
                      key: const ValueKey('member-item'),
                      style: context.text.bodySmall!.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            if (abName.isNotEmpty)
              Text(
                abName,
                key: const ValueKey('member-ability'),
                style: context.text.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            Text(natName, key: const ValueKey('member-nature'), style: muted),
          ],
        ),
        if (moves.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: LayoutBuilder(
              builder: (context, c) => Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final m in moves)
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: c.maxWidth),
                      child: _MoveChip(ChampionsDex.moveName(m, lang), championsPokemonType(m.type)),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
