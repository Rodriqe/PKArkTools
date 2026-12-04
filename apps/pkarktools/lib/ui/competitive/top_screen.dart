import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pkcore/pkcore.dart';

import '../../data/team_store.dart';
import '../../data/update/champions_meta.dart';
import '../../data/update/champions_update.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/species_avatar.dart';
import '../editor/pickers.dart' show GameTextX;
import 'damage_screen.dart';
import 'mega_ability.dart';
import 'stats_screen.dart';
import 'teams_screen.dart' show teamStoreProvider, teamsProvider;

/// «Top» de Competitivo: los 50 Pokémon más usados, los mejores equipos y los
/// equipos ganadores de los últimos torneos, solo de la regulación vigente.
/// Los datos los genera `tool/gen_champions_meta.py` (docs/datos-top.md).
class TopScreen extends ConsumerWidget {
  const TopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(championsDataProvider);
    final l10n = context.l10n;
    final status = ref.watch(championsMetaProvider);
    final meta = status.value?.meta;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.compTopTitle),
          bottom: TabBar(
            tabs: [
              Tab(
                key: const ValueKey('top-tab-pokemon'),
                text: l10n.topTabPokemon,
              ),
              Tab(key: const ValueKey('top-tab-teams'), text: l10n.topTabTeams),
              Tab(
                key: const ValueKey('top-tab-winners'),
                text: l10n.topTabWinners,
              ),
            ],
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: TabBarView(
                children: [
                  _Page(
                    meta: meta,
                    loading: status.isLoading,
                    section: _Section.usage,
                  ),
                  _Page(
                    meta: meta,
                    loading: status.isLoading,
                    section: _Section.teams,
                  ),
                  _Page(
                    meta: meta,
                    loading: status.isLoading,
                    section: _Section.events,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _Section { usage, teams, events }

class _Page extends StatelessWidget {
  const _Page({
    required this.meta,
    required this.loading,
    required this.section,
  });
  final ChampionsMeta? meta;
  final bool loading;
  final _Section section;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reg = ChampionsFormat.regulation.code;
    final m = meta;
    if (m == null) {
      return _Message(
        key: const ValueKey('top-nodata'),
        loading: loading,
        text: l10n.topNoData(reg),
      );
    }
    final src = switch (section) {
      _Section.usage => m.usageSource,
      _Section.teams => m.teamsSource,
      _Section.events => m.eventsSource,
    };
    final empty = switch (section) {
      _Section.usage => m.usage.isEmpty,
      _Section.teams => m.teams.isEmpty,
      _Section.events => m.events.isEmpty,
    };
    if (empty || src == null) {
      return _Message(
        key: const ValueKey('top-nosection'),
        loading: false,
        text: l10n.topNoSection(reg),
      );
    }
    final attr = switch (section) {
      _Section.usage =>
        m.usageFromTournaments
            ? l10n.topAttrUsageTournaments(
                reg,
                (src['tournaments'] as num).toInt(),
                (src['teams'] as num).toInt(),
                m.generatedAt.toUtc().toIso8601String().substring(0, 10),
              )
            : l10n.topAttrUsage('${src['month']}', reg),
      _Section.teams => l10n.topAttrTeams(
        '${src['from']}',
        (src['minPlayers'] as num).toInt(),
        reg,
        '${src['to']}',
      ),
      _Section.events => l10n.topAttrEvents(
        (src['minPlayers'] as num).toInt(),
        reg,
      ),
    };
    final children = <Widget>[
      Text(
        attr,
        key: ValueKey('top-attr-${section.name}'),
        style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
      ),
      if (section == _Section.usage && m.usageFromTournaments)
        Text(
          l10n.topUsageEarlyNote,
          key: const ValueKey('top-early-note'),
          style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
        ),
      if (section == _Section.usage)
        Text(
          l10n.topSourceNote,
          style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
        ),
      const SizedBox(height: 8),
      switch (section) {
        _Section.usage => const SizedBox.shrink(),
        _Section.teams => Column(
          children: [
            for (final (i, t) in m.teams.indexed)
              _TeamTile(key: ValueKey('top-team-$i'), team: t, showEvent: true),
          ],
        ),
        _Section.events => Column(
          children: [
            for (final (i, e) in m.events.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.topTournament(e.date, e.name),
                      key: ValueKey('top-event-$i'),
                      style: context.text.titleSmall,
                    ),
                    Text(
                      l10n.topPlayers(e.players),
                      style: context.text.bodySmall!.copyWith(
                        color: context.tokens.muted,
                      ),
                    ),
                    for (final (j, r) in e.results.indexed)
                      _TeamTile(
                        key: ValueKey('top-win-$i-$j'),
                        team: r,
                        showEvent: false,
                      ),
                  ],
                ),
              ),
          ],
        ),
      },
    ];
    if (section == _Section.usage) {
      // Hasta 50 Pokémon: lista perezosa (las filas se construyen al llegar a ellas).
      final header = children.sublist(0, children.length - 1);
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        itemCount: header.length + m.usage.length,
        itemBuilder: (_, i) => i < header.length
            ? header[i]
            : _UsageTile(m.usage[i - header.length]),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: children,
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({super.key, required this.loading, required this.text});
  final bool loading;
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: loading
          ? const CircularProgressIndicator()
          : Text(
              text,
              textAlign: TextAlign.center,
              style: context.text.bodyLarge!.copyWith(
                color: context.tokens.muted,
              ),
            ),
    ),
  );
}

String _pct(double v) => '${v.toStringAsFixed(1)}%';

String placingLabel(AppLocalizations l10n, int p) => switch (p) {
  1 => l10n.topPlace1,
  2 => l10n.topPlace2,
  <= 4 => l10n.topPlaceTop4,
  _ => l10n.topPlaceTop8,
};

/// Guarda [team] como equipo nuevo en Mis equipos. Devuelve el equipo guardado
/// o null si no hay carpeta del Arca.
Future<StoredTeam?> saveToMyTeams(
  WidgetRef ref,
  BuildContext context,
  ChampionsTeam team,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final store = ref.read(teamStoreProvider);
  if (store == null) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.topNoFolder)));
    return null;
  }
  try {
    final saved = await store.save(team);
    ref.invalidate(teamsProvider);
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.topSaved(saved.team.name))),
    );
    return saved;
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text('${l10n.compTeamSaveFailed} $e')),
    );
    return null;
  }
}

class _UsageTile extends ConsumerWidget {
  const _UsageTile(this.u);
  final MetaUsage u;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final muted = context.text.bodySmall!.copyWith(color: context.tokens.muted);
    Widget block(String title, List<String> lines, {List<String> subs = const []}) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.text.labelLarge),
          for (final (i, l) in lines.indexed) ...[
            Text(l, style: context.text.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
            if (i < subs.length && subs[i].isNotEmpty) Text(subs[i], style: muted),
          ],
        ],
      ),
    );
    final build = u.commonSet.toBuild();
    final mega = u.commonSet.mega;
    // Con Mega en el set más común, cada habilidad va como «Base → Mega (Mega)».
    String ability(String raw) {
      final id = ChampionsDex.toId(raw);
      return mega == null || ChampionsDex.ability(id) == null ? raw : abilityWithMega(context, id, mega);
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        key: ValueKey('top-usage-${u.rank}'),
        shape: const Border(),
        collapsedShape: const Border(),
        leading: MetaSprite(u.commonSet, size: 40),
        title: Text('#${u.rank} ${u.name}', overflow: TextOverflow.ellipsis),
        trailing: Text(_pct(u.usage), style: context.text.titleSmall),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          block(l10n.topSecAbilities, [
            for (final a in u.abilities) '${ability(a.$1)} · ${_pct(a.$2)}',
          ]),
          block(l10n.topSecItems, [
            for (final a in u.items) '${a.$1} · ${_pct(a.$2)}',
          ], subs: [
            for (final a in u.items) ChampionsDex.itemDesc(ChampionsDex.itemByName(a.$1)?.id ?? '', context.dataLang),
          ]),
          block(l10n.topSecMoves, [
            for (final a in u.moves) '${a.$1} · ${_pct(a.$2)}',
          ]),
          if (u.spreads.isNotEmpty)
            block(l10n.topSecSpreads, [
              for (final s in u.spreads)
                '${s.nature} ${s.sp.join('/')} · ${_pct(s.pct)}',
            ])
          else if (u.natures.isNotEmpty)
            block(l10n.topSecNatures, [
              for (final n in u.natures) '${n.$1} · ${_pct(n.$2)}',
            ]),
          Text(u.commonSet.toShowdown().replaceAll('\n', ' · '), style: muted),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                key: ValueKey('top-damage-${u.rank}'),
                onPressed: build == null
                    ? null
                    : () => openDamageCalc(context, ref, build),
                child: Text(l10n.topUseDamage),
              ),
              OutlinedButton(
                key: ValueKey('top-stats-${u.rank}'),
                onPressed: build == null
                    ? null
                    : () => openStatsCalc(context, ref, build),
                child: Text(l10n.topOpenStats),
              ),
              FilledButton.tonal(
                key: ValueKey('top-copy-${u.rank}'),
                onPressed: build == null
                    ? null
                    : () => saveToMyTeams(
                        ref,
                        context,
                        ChampionsTeam(name: u.name, members: [build]),
                      ),
                child: Text(l10n.topCopyTeam),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Habilidad de un set del Top; con la megapiedra de su especie, «Base → Mega (Mega)».
String _setAbility(BuildContext context, MetaSet s) {
  final mega = s.mega;
  final id = ChampionsDex.toId(s.ability);
  return mega == null || ChampionsDex.ability(id) == null ? s.ability : abilityWithMega(context, id, mega);
}

class _TeamTile extends ConsumerWidget {
  const _TeamTile({super.key, required this.team, required this.showEvent});
  final MetaTeam team;
  final bool showEvent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final place = placingLabel(l10n, team.placing);
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExpansionTile(
            shape: const Border(),
            collapsedShape: const Border(),
            title: Text(
              showEvent ? '$place · ${team.event}' : place,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showEvent)
                  Text('${team.date} · ${l10n.topPlayers(team.players)}'),
                const SizedBox(height: 6),
                Wrap(
                  key: const ValueKey('top-team-sprites'),
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final s in team.sets) MetaSprite(s, size: 40),
                  ],
                ),
              ],
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showEvent)
                Text(
                  l10n.topTournament(team.date, team.event),
                  style: context.text.labelLarge,
                ),
              const SizedBox(height: 4),
              for (final s in team.sets)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '${s.species}${s.item.isEmpty ? '' : ' @ ${s.item}'}\n'
                    '${[if (s.ability.isNotEmpty) _setAbility(context, s), if (s.nature.isNotEmpty) s.nature].join(' · ')}'
                    '${s.moves.isEmpty ? '' : '\n${s.moves.join(' / ')}'}',
                    style: context.text.bodyMedium,
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: FilledButton.tonal(
              key: const ValueKey('top-import'),
              onPressed: () {
                final name = '${team.event} · $place';
                final t = team.toTeam(
                  name.length > 60 ? name.substring(0, 60) : name,
                );
                saveToMyTeams(ref, context, t);
              },
              child: Text(l10n.topImportTeam),
            ),
          ),
        ],
      ),
    );
  }
}

/// Icono de la especie de un set (con su Mega si la lleva), con el nombre como
/// tooltip (pulsación larga en el móvil). Sin icono si la especie no existe en Champions.
class MetaSprite extends StatelessWidget {
  const MetaSprite(this.set, {super.key, this.size = 40});
  final MetaSet set;
  final double size;

  @override
  Widget build(BuildContext context) {
    final key = set.toBuild()?.battleSpecies?.iconKey;
    final icon = key == null
        ? Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.tokens.muted.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(size / 4),
            ),
            child: Text(
              set.species.substring(
                0,
                set.species.length < 2 ? set.species.length : 2,
              ),
              style: context.text.labelMedium,
            ),
          )
        : SpeciesAvatar(
            species: key.$1,
            form: key.$2,
            game: GameVersion.scarletViolet,
            size: size,
          );
    return Tooltip(message: set.species, child: icon);
  }
}
