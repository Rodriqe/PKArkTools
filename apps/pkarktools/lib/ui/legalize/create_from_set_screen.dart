import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pkcore/pkcore.dart';

import '../../data/team_store.dart';
import '../../editing/draft.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/game_icons.dart';
import '../common/species_avatar.dart';
import '../competitive/teams_screen.dart' show teamsProvider;
import '../editor/pickers.dart' show GameTextX;
import '../gametools/qr_screens.dart';
import '../tools/showdown_ui.dart' show ShowdownTarget, placementFor;
import 'legalize_screen.dart' show legalizeInIsolate, warnRed;
import 'legalize_text.dart';

typedef _SetJob = (String, GameVersion, TrainerData, int?, int, DataLanguage);

List<SetBuildResult> _buildJob(_SetJob a) => SetBuilder.buildAll(
  a.$1,
  a.$2,
  a.$3,
  versionId: a.$4,
  language: a.$5,
  lang: a.$6,
);

/// Un set construido y lo que el usuario eligió hacer con él.
class _Built {
  _Built(this.r) : choice = r.ok ? -1 : (r.alternatives.isNotEmpty ? 0 : -2);
  final SetBuildResult r;

  /// -1 = el Pokémon tal cual; 0.. = una alternativa; -2 = no crearlo.
  int choice;

  Pkm? get pokemon => choice == -1
      ? r.pokemon
      : (choice >= 0 && choice < r.alternatives.length
            ? r.alternatives[choice].pokemon
            : null);
}

/// «Crear desde un set»: pega texto de Showdown o elige un miembro de Mis equipos. Arma un Pokémon legal
/// del juego del save (nivel del set, entrenador del save), enseña su origen y si es legal y lo pone en
/// el primer hueco libre de las cajas. Si el set es imposible tal cual, explica por qué y ofrece la opción
/// legal más cercana.
class CreateFromSetScreen extends ConsumerStatefulWidget {
  const CreateFromSetScreen({
    super.key,
    required this.editor,
    this.initialText = '',
  });
  final SaveEditor editor;
  final String initialText;

  /// Abre la pantalla y devuelve los Pokémon que el usuario quiere poner en las cajas.
  static Future<List<Pkm>?> open(
    BuildContext context, {
    required SaveEditor editor,
    String initialText = '',
  }) => Navigator.of(context, rootNavigator: true).push<List<Pkm>>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) =>
          CreateFromSetScreen(editor: editor, initialText: initialText),
    ),
  );

  @override
  ConsumerState<CreateFromSetScreen> createState() =>
      _CreateFromSetScreenState();
}

class _CreateFromSetScreenState extends ConsumerState<CreateFromSetScreen> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initialText,
  );
  int _tab = 0;
  bool _working = false;
  List<_Built>? _built;
  Timer? _debounce;
  int _gen = 0;

  GameVersion get game => widget.editor.game;

  @override
  void initState() {
    super.initState();
    if (widget.initialText.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _build());
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _changed(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), _build);
  }

  Future<void> _build() async {
    final text = _text.text;
    final mine = ++_gen;
    if (text.trim().isEmpty) {
      setState(() {
        _built = null;
        _working = false;
      });
      return;
    }
    setState(() => _working = true);
    final ed = widget.editor;
    final job = (
      text,
      game,
      ed.readTrainer(),
      ed.versionId,
      guessSaveLanguage(ed, fallback: context.isSpanish ? 7 : 2),
      context.dataLang,
    );
    try {
      final r = legalizeInIsolate
          ? await compute(_buildJob, job)
          : await Future(() => _buildJob(job));
      if (!mounted || mine != _gen) return;
      setState(() {
        _built = [for (final x in r) _Built(x)];
        _working = false;
      });
    } catch (_) {
      if (mounted && mine == _gen) setState(() => _working = false);
    }
  }

  List<Pkm> get _chosen => [
    for (final b in _built ?? const <_Built>[])
      if (b.pokemon != null) b.pokemon!,
  ];

  String _boxLabel(List<SlotRef> slots) {
    if (slots.isEmpty) return '';
    final r = slots.first;
    return r.isParty
        ? context.l10n.slotParty(r.slot + 1)
        : widget.editor.boxName(r.box);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final chosen = _chosen;
    final slots = placementFor(
      widget.editor,
      chosen.length,
      ShowdownTarget.boxes,
    );
    final room = slots.length >= chosen.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.csTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            _Segments(
              labels: [l10n.csPaste, l10n.csTeams, l10n.csQr],
              selected: _tab,
              onChanged: (i) => setState(() => _tab = i),
            ),
            const SizedBox(height: 12),
            if (_tab == 0) ...[
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: tokens.hairline, width: 1.5),
                ),
                child: TextField(
                  key: const ValueKey('cs-text'),
                  controller: _text,
                  onChanged: _changed,
                  minLines: 7,
                  maxLines: 14,
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                  decoration: InputDecoration(
                    hintText: l10n.csHint,
                    contentPadding: const EdgeInsets.all(12),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.csHintBody,
                style: context.text.bodySmall!.copyWith(color: tokens.muted),
              ),
            ] else if (_tab == 2)
              _QrTab(
                onText: (text) {
                  _text.text = text;
                  setState(() => _tab = 0);
                  _build();
                },
              )
            else
              _TeamsTab(
                onPick: (text) {
                  _text.text = text;
                  setState(() => _tab = 0);
                  _build();
                },
              ),
            const SizedBox(height: 16),
            if (_working)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_built == null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  l10n.csNothing,
                  textAlign: TextAlign.center,
                  style: context.text.bodyMedium!.copyWith(color: tokens.muted),
                ),
              )
            else
              for (var i = 0; i < _built!.length; i++)
                _BuiltCard(
                  key: ValueKey('cs-card-$i'),
                  built: _built![i],
                  game: game,
                  versionId: widget.editor.versionId,
                  onChoice: (c) => setState(() => _built![i].choice = c),
                ),
            if (_built != null && !_working) ...[
              const SizedBox(height: 12),
              FilledButton(
                key: const ValueKey('cs-place'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: chosen.isEmpty || !room || widget.editor.readOnly
                    ? null
                    : () => Navigator.of(context).pop(chosen),
                child: Text(
                  chosen.length <= 1
                      ? l10n.csPlace(_boxLabel(slots))
                      : l10n.csPlaceMany(_boxLabel(slots), chosen.length),
                ),
              ),
              if (!room && chosen.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.csNoRoom,
                  textAlign: TextAlign.center,
                  style: context.text.bodySmall!.copyWith(color: warnRed),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// Pestaña «QR» (2.8): escanea el QR de un equipo y lo pasa al cuadro de texto.
class _QrTab extends StatelessWidget {
  const _QrTab({required this.onText});
  final ValueChanged<String> onText;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(l10n.csQrBody, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
      const SizedBox(height: 10),
      FilledButton.icon(
        key: const ValueKey('cs-qr-scan'),
        onPressed: () async {
          final text = await QrScanScreen.open(context);
          if (text != null) onText(text);
        },
        icon: const Icon(Icons.qr_code_scanner_rounded),
        label: Text(l10n.qrScan),
      ),
    ]);
  }
}

/// Control de dos o tres pestañas, como la maqueta.
class _Segments extends StatelessWidget {
  const _Segments({
    required this.labels,
    required this.selected,
    required this.onChanged,
  });
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: tokens.raised,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: InkWell(
                key: ValueKey('cs-tab-$i'),
                borderRadius: BorderRadius.circular(9),
                onTap: () => onChanged(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == selected ? tokens.sunken : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    labels[i],
                    style: context.text.labelLarge!.copyWith(
                      fontWeight: i == selected
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: i == selected ? null : tokens.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Mis equipos: elige un miembro y su set pasa a la pestaña «Pegar».
class _TeamsTab extends ConsumerWidget {
  const _TeamsTab({required this.onPick});
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final data = ref.watch(teamsProvider);
    return data.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Text('$e'),
      data: (d) {
        if (d.teams.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              l10n.csNoTeams,
              textAlign: TextAlign.center,
              style: context.text.bodyMedium!.copyWith(
                color: context.tokens.muted,
              ),
            ),
          );
        }
        return Column(
          children: [
            for (var i = 0; i < d.teams.length; i++)
              _TeamTile(index: i, stored: d.teams[i], onPick: onPick),
          ],
        );
      },
    );
  }
}

class _TeamTile extends StatelessWidget {
  const _TeamTile({
    required this.index,
    required this.stored,
    required this.onPick,
  });
  final int index;
  final StoredTeam stored;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final team = stored.team;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: tokens.raised,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            key: ValueKey('cs-team-$index'),
            initiallyExpanded: index == 0,
            title: Text(team.name, style: context.text.titleSmall),
            subtitle: Text(
              team.members.isEmpty
                  ? l10n.csTeamEmpty
                  : l10n.csTeamMembers(team.members.length),
              style: context.text.bodySmall!.copyWith(color: tokens.muted),
            ),
            children: [
              for (var m = 0; m < team.members.length; m++)
                ListTile(
                  key: ValueKey('cs-member-$index-$m'),
                  dense: true,
                  leading: team.members[m].species == null
                      ? null
                      : SpeciesAvatar(
                          species: team.members[m].species!.num,
                          size: 34,
                          shinyBadge: false,
                        ),
                  title: Text(
                    team.members[m].species == null
                        ? '?'
                        : speciesName(context, team.members[m].species!.num),
                  ),
                  subtitle: Text(
                    // «Garchomp @ Choice Scarf»: lo que va detrás de la @ es el objeto.
                    team.members[m]
                        .toShowdown()
                        .split('\n')
                        .first
                        .split(' @ ')
                        .skip(1)
                        .join(' @ '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => onPick(team.members[m].toShowdown()),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Un set construido: su Pokémon (o por qué no se puede) y las opciones.
class _BuiltCard extends StatelessWidget {
  const _BuiltCard({
    super.key,
    required this.built,
    required this.game,
    required this.versionId,
    required this.onChoice,
  });
  final _Built built;
  final GameVersion game;
  final int? versionId;
  final ValueChanged<int> onChoice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final r = built.r;
    final title = gameTitle(context, game, versionId);
    final Widget body;
    if (r.ok) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PkLine(
            pk: r.pokemon!,
            game: game,
            origin: lzOriginText(
              context,
              r.pokemon!,
              r.result?.encounter,
              game,
            ),
          ),
          const SizedBox(height: 10),
          _Badge(ok: true, text: l10n.csLegalIn(title)),
          ..._warnings(context, r),
        ],
      );
    } else {
      final species = r.draft == null
          ? r.set.speciesText
          : pokemonName(context, r.draft!.species, r.draft!.form, game);
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (r.draft != null) _PkLine(pk: r.draft!, game: game, origin: ''),
          if (r.draft != null) const SizedBox(height: 10),
          _Badge(ok: false, text: l10n.csNotLegal(title)),
          const SizedBox(height: 6),
          Text(
            lzWhy(
              context,
              r.blocks,
              r.result?.blockedMoves ?? const [],
              species,
              game,
              versionId,
            ),
            style: context.text.bodySmall!.copyWith(
              color: tokens.muted,
              height: 1.45,
            ),
          ),
          if (r.alternatives.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              r.alternatives.length == 1 ? l10n.csClosest : l10n.csPick,
              style: context.text.labelMedium!.copyWith(
                color: context.colors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            for (var i = 0; i < r.alternatives.length; i++)
              _AltChoice(
                key: ValueKey('cs-alt-$i'),
                alt: r.alternatives[i],
                draft: r.draft!,
                game: game,
                selected: built.choice == i,
                onTap: () => onChoice(i),
              ),
            _SkipChoice(
              selected: built.choice == -2,
              onTap: () => onChoice(-2),
            ),
          ],
          ..._warnings(context, r),
        ],
      );
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.raised,
        borderRadius: BorderRadius.circular(16),
        border: r.ok ? null : Border.all(color: warnRed.withValues(alpha: 0.4)),
      ),
      child: body,
    );
  }

  List<Widget> _warnings(BuildContext context, SetBuildResult r) {
    final es = context.isSpanish;
    final ws = [for (final w in r.warnings) w.message(es: es)];
    if (ws.isEmpty) return const [];
    return [
      const SizedBox(height: 8),
      for (final w in ws)
        Text(
          '• $w',
          style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
        ),
    ];
  }
}

class _PkLine extends StatelessWidget {
  const _PkLine({required this.pk, required this.game, required this.origin});
  final Pkm pk;
  final GameVersion game;
  final String origin;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final name = pokemonName(context, pk.species, pk.form, game);
    final gen = pk.format.generation;
    return Row(
      children: [
        SpeciesAvatar(
          species: pk.species,
          form: pk.form,
          game: game,
          female: pk.gender == 1,
          shiny: pk.isShiny,
          size: 48,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${pk.isNicknamed ? pk.nickname : name}${pk.isShiny ? ' ★' : ''} · ${l10n.level(pk.level)}',
                style: context.text.titleSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (origin.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  origin,
                  style: context.text.bodySmall!.copyWith(color: tokens.muted),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
        if (gen >= 3) ...[
          const SizedBox(width: 8),
          BallIcon(ball: pk.ball, size: 26),
        ],
        if (gen >= 2 && pk.heldItem != 0) ...[
          const SizedBox(width: 6),
          ItemIcon(item: pk.heldItem, generation: gen, size: 26),
        ],
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.ok, required this.text});
  final bool ok;
  final String text;
  @override
  Widget build(BuildContext context) {
    final color = ok ? const Color(0xFF52C98A) : warnRed;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          ok ? Icons.check_circle_rounded : Icons.error_rounded,
          size: 18,
          color: color,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: context.text.titleSmall!.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class _AltChoice extends StatelessWidget {
  const _AltChoice({
    super.key,
    required this.alt,
    required this.draft,
    required this.game,
    required this.selected,
    required this.onTap,
  });
  final LzAlternative alt;
  final Pkm draft;
  final GameVersion game;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final pk = alt.pokemon;
    final place = pk.format.isGameBoy
        ? ''
        : EncounterTables.locationName(
            pk.version,
            alt.location,
            context.dataLang,
          );
    final sub = pk.format.isGameBoy
        ? l10n.lzAltSubGb
        : (alt.source == LzSource.egg
              ? l10n.lzAltSubEgg(LzDiff.eggOrigin(pk, context.dataLang))
              : l10n.lzAltSub('${alt.encounterLevel}', place));
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: selected
            ? context.colors.primary.withValues(alpha: 0.12)
            : tokens.sunken,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 20,
                  color: selected ? context.colors.primary : tokens.muted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lzAltTitle(context, alt, draft, game),
                        style: context.text.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sub,
                        style: context.text.bodySmall!.copyWith(
                          color: tokens.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (pk.format.generation >= 3)
                  BallIcon(ball: pk.ball, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkipChoice extends StatelessWidget {
  const _SkipChoice({required this.selected, required this.onTap});
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return InkWell(
      key: const ValueKey('cs-skip'),
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 20,
              color: selected ? context.colors.primary : tokens.muted,
            ),
            const SizedBox(width: 10),
            Text(
              context.l10n.csSkip,
              style: context.text.bodyMedium!.copyWith(color: tokens.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Abre «Crear desde un set» y pone lo elegido en los primeros huecos libres de las cajas del borrador.
Future<void> runCreateFromSet(
  BuildContext context,
  WidgetRef ref,
  int snapshotId,
  SaveEditor editor,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final res = await CreateFromSetScreen.open(context, editor: editor);
  if (res == null || res.isEmpty || !context.mounted) return;
  final slots = placementFor(editor, res.length, ShowdownTarget.boxes);
  var placed = 0;
  try {
    for (var i = 0; i < slots.length && i < res.length; i++) {
      ref
          .read(draftProvider(snapshotId).notifier)
          .apply(SetSlotEdit(slots[i], res[i], label: 'Creado desde un set'));
      placed++;
    }
  } on SaveEditException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  }
  if (placed > 0) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.csPlaced(placed))));
  }
}
