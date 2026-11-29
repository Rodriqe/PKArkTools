import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pkcore/pkcore.dart';

import '../../data/update/champions_update.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/species_avatar.dart';
import '../editor/pickers.dart';
import 'build_editor.dart' show championsSpeciesOptions;
import 'damage_screen.dart' show TeamMemberPicker;
import 'team_coverage_screen.dart' show championsSpeciesLabel;

/// Orden de velocidad de la regulación vigente a nivel 50 (estadísticas de
/// Champions): mínima, neutra y máxima de cada Pokémon, y a quién supera y
/// quién supera a un Pokémon elegido (de tus equipos o cualquiera).
class SpeedScreen extends ConsumerStatefulWidget {
  const SpeedScreen({super.key});

  @override
  ConsumerState<SpeedScreen> createState() => _SpeedScreenState();
}

class _SpeedScreenState extends ConsumerState<SpeedScreen> {
  bool _trickRoom = false;
  bool _scarf = false;
  bool _tailwind = false;
  bool _paralysis = false;
  String _bench = 'max';

  /// Pokémon de referencia (null = ninguno) y su velocidad sin modificadores.
  ChampionsSpecies? _sel;
  int _selBase = 0;
  String _selNote = '';

  void _selectSpecies(ChampionsSpecies s) => setState(() {
    _sel = s;
    _selBase = ChampionsSpeed.entry(s).max;
    _selNote = '';
  });

  Future<void> _fromTeam() async {
    final b = await showModalBottomSheet<ChampionsBuild>(
      context: context,
      builder: (_) => const TeamMemberPicker(),
    );
    final s = b?.battleSpecies;
    if (b == null || s == null || !mounted) return;
    setState(() {
      _sel = s;
      _selBase = b.stats[5];
      _selNote = 'team';
    });
  }

  int get _selSpeed => ChampionsSpeed.modify(
    _selBase,
    scarf: _scarf,
    tailwind: _tailwind,
    paralysis: _paralysis,
  );

  @override
  Widget build(BuildContext context) {
    ref.watch(championsDataProvider);
    final l10n = context.l10n;
    final entries = ChampionsSpeed.sorted(
      ChampionsSpeed.entries(),
      bench: _bench,
      trickRoom: _trickRoom,
    );
    final sel = _sel;
    final mine = _selSpeed;

    // Quién se mueve antes (con Espacio Raro, el más lento) y quién después.
    final before = <SpeedEntry>[], after = <SpeedEntry>[], tie = <SpeedEntry>[];
    if (sel != null) {
      for (final e in entries) {
        if (e.species.id == sel.id) continue;
        final v = ChampionsSpeed.benchmark(e, _bench);
        if (v == mine) {
          tie.add(e);
        } else if ((v > mine) != _trickRoom) {
          before.add(e);
        } else {
          after.add(e);
        }
      }
    }

    final options = championsSpeciesOptions(context);
    final allowed = ChampionsDex.allowedSpecies();
    final header = <Widget>[
      Text(
        l10n.compSpeedHelp,
        style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilterChip(
            key: const ValueKey('speed-trickroom'),
            label: Text(l10n.compSpeedTrickRoom),
            selected: _trickRoom,
            onSelected: (v) => setState(() => _trickRoom = v),
          ),
          FilterChip(
            key: const ValueKey('speed-scarf'),
            label: Text(l10n.compSpeedScarf),
            selected: _scarf,
            onSelected: (v) => setState(() => _scarf = v),
          ),
          FilterChip(
            key: const ValueKey('speed-tailwind'),
            label: Text(l10n.compSpeedTailwind),
            selected: _tailwind,
            onSelected: (v) => setState(() => _tailwind = v),
          ),
          FilterChip(
            key: const ValueKey('speed-paralysis'),
            label: Text(l10n.compSpeedParalysis),
            selected: _paralysis,
            onSelected: (v) => setState(() => _paralysis = v),
          ),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        l10n.compSpeedTogglesNote,
        style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
      ),
      const SizedBox(height: 14),
      Text(l10n.compSpeedPick, style: context.text.titleSmall),
      const SizedBox(height: 8),
      SearchPicker(
        key: const ValueKey('speed-species'),
        label: l10n.compSpecies,
        options: options,
        value: sel == null
            ? -1
            : allowed.indexWhere(
                (x) => x.id == (sel.isMega ? sel.megaOf : sel.id),
              ),
        labelFor: (_) => sel == null ? '' : championsSpeciesLabel(context, sel),
        onSelected: (i) => _selectSpecies(allowed[i]),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            key: const ValueKey('speed-from-team'),
            onPressed: _fromTeam,
            icon: const Icon(Icons.groups_rounded),
            label: Text(l10n.compSpeedFromTeam),
          ),
          if (sel != null)
            TextButton.icon(
              key: const ValueKey('speed-clear'),
              onPressed: () => setState(() => _sel = null),
              icon: const Icon(Icons.close_rounded),
              label: Text(l10n.compSpeedClear),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Text(l10n.compSpeedCompareWith, style: context.text.labelLarge),
      const SizedBox(height: 6),
      SegmentedButton<String>(
        key: const ValueKey('speed-bench'),
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: 'min', label: Text(l10n.compSpeedMin)),
          ButtonSegment(value: 'neutral', label: Text(l10n.compSpeedNeutral)),
          ButtonSegment(value: 'max', label: Text(l10n.compSpeedMax)),
        ],
        selected: {_bench},
        onSelectionChanged: (v) => setState(() => _bench = v.first),
      ),
      const SizedBox(height: 14),
      if (sel != null) ...[
        _SelectedCard(
          species: sel,
          speed: mine,
          baseSpeed: _selBase,
          fromTeam: _selNote == 'team',
          modified: mine != _selBase,
        ),
        const SizedBox(height: 8),
        _Group(
          key: const ValueKey('speed-before'),
          title: l10n.compSpeedBefore(before.length),
          items: before,
          bench: _bench,
        ),
        if (tie.isNotEmpty)
          _Group(
            key: const ValueKey('speed-tie'),
            title: l10n.compSpeedTie(tie.length),
            items: tie,
            bench: _bench,
          ),
        _Group(
          key: const ValueKey('speed-after'),
          title: l10n.compSpeedAfter(after.length),
          items: after,
          bench: _bench,
        ),
        const SizedBox(height: 14),
      ],
      Text(
        _trickRoom
            ? l10n.compSpeedListTitleTr(entries.length)
            : l10n.compSpeedListTitle(entries.length),
        key: const ValueKey('speed-list-title'),
        style: context.text.titleMedium,
      ),
      const SizedBox(height: 6),
      const _ListHead(),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.compSpeedTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
            itemCount: header.length + entries.length,
            itemBuilder: (context, i) {
              if (i < header.length) return header[i];
              final e = entries[i - header.length];
              return _Row(
                key: ValueKey('speed-row-${e.species.id}'),
                rank: i - header.length + 1,
                entry: e,
                bench: _bench,
                onTap: () => _selectSpecies(e.species),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SelectedCard extends StatelessWidget {
  const _SelectedCard({
    required this.species,
    required this.speed,
    required this.baseSpeed,
    required this.fromTeam,
    required this.modified,
  });
  final ChampionsSpecies species;
  final int speed;
  final int baseSpeed;
  final bool fromTeam;
  final bool modified;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      key: const ValueKey('speed-selected'),
      child: ListTile(
        leading: switch (species.iconKey) {
          (final s, final f) => SpeciesAvatar(
            species: s,
            form: f,
            game: GameVersion.scarletViolet,
            size: 40,
          ),
          null => const Icon(Icons.help_outline_rounded),
        },
        title: Text(championsSpeciesLabel(context, species)),
        subtitle: Text(
          fromTeam ? l10n.compSpeedSelTeam : l10n.compSpeedSelMax,
          style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
        ),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '$speed',
              key: const ValueKey('speed-selected-value'),
              style: context.text.titleLarge,
            ),
            if (modified)
              Text(
                '($baseSpeed)',
                style: context.text.bodySmall!.copyWith(
                  color: context.tokens.muted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({
    super.key,
    required this.title,
    required this.items,
    required this.bench,
  });
  final String title;
  final List<SpeedEntry> items;
  final String bench;

  @override
  Widget build(BuildContext context) => Card(
    child: ExpansionTile(
      title: Text(title, style: context.text.titleSmall),
      childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      expandedAlignment: Alignment.centerLeft,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final e in items)
              Chip(
                visualDensity: VisualDensity.compact,
                avatar: switch (e.species.iconKey) {
                  (final s, final f) => SpeciesAvatar(
                    species: s,
                    form: f,
                    game: GameVersion.scarletViolet,
                    size: 22,
                  ),
                  null => null,
                },
                label: Text(
                  '${championsSpeciesLabel(context, e.species)} ${ChampionsSpeed.benchmark(e, bench)}',
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

class _ListHead extends StatelessWidget {
  const _ListHead();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final st = context.text.labelSmall!.copyWith(
      color: context.tokens.muted,
      fontWeight: FontWeight.w700,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const SizedBox(width: 26 + 34 + 8),
          const Spacer(),
          SizedBox(
            width: 42,
            child: Text(
              l10n.compSpeedMin,
              textAlign: TextAlign.right,
              style: st,
            ),
          ),
          SizedBox(
            width: 52,
            child: Text(
              l10n.compSpeedNeutral,
              textAlign: TextAlign.right,
              style: st,
            ),
          ),
          SizedBox(
            width: 52,
            child: Text(
              l10n.compSpeedMax,
              textAlign: TextAlign.right,
              style: st,
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.rank,
    required this.entry,
    required this.bench,
    required this.onTap,
  });
  final int rank;
  final SpeedEntry entry;
  final String bench;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodySmall!.copyWith(color: context.tokens.muted);
    TextStyle st(String b) => b == bench
        ? context.text.bodyMedium!.copyWith(fontWeight: FontWeight.w800)
        : context.text.bodyMedium!;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            SizedBox(width: 26, child: Text('$rank', style: muted)),
            switch (entry.species.iconKey) {
              (final s, final f) => SpeciesAvatar(
                species: s,
                form: f,
                game: GameVersion.scarletViolet,
                size: 34,
              ),
              null => const SizedBox(width: 34),
            },
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                championsSpeciesLabel(context, entry.species),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(
              width: 42,
              child: Text(
                '${entry.min}',
                textAlign: TextAlign.right,
                style: st('min'),
              ),
            ),
            SizedBox(
              width: 52,
              child: Text(
                '${entry.neutral}',
                textAlign: TextAlign.right,
                style: st('neutral'),
              ),
            ),
            SizedBox(
              width: 52,
              child: Text(
                '${entry.max}',
                textAlign: TextAlign.right,
                style: st('max'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
