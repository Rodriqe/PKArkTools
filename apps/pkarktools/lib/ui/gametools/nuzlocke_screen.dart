import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pkcore/pkcore.dart';

import '../../data/collection/nuzlocke_store.dart';
import '../../editing/draft.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../collection/collection_common.dart';
import '../common/format.dart';
import '../common/species_avatar.dart';
import '../editor/pickers.dart' show GameTextX;
import 'gametools_common.dart';

/// Nuzlocke y «Dónde atrapar» (2.8): el primer Pokémon capturado en cada lugar de la partida y las rutas, tipos y niveles de
/// cada especie en ese juego. Solo lee la partida; lo único que se guarda es la caja de «caídos» (en `Nuzlocke/` del Arca).
class NuzlockeScreen extends ConsumerStatefulWidget {
  const NuzlockeScreen({super.key, required this.snapshotId, required this.game, this.initialTab = 0});
  final int snapshotId;
  final GameVersion game;
  final int initialTab;

  static Future<void> open(BuildContext context, {required int snapshotId, required GameVersion game, int initialTab = 0}) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => NuzlockeScreen(snapshotId: snapshotId, game: game, initialTab: initialTab)));

  @override
  ConsumerState<NuzlockeScreen> createState() => _NuzlockeScreenState();
}

class _NuzlockeScreenState extends ConsumerState<NuzlockeScreen> {
  late int _tab = widget.initialTab;
  Set<int> _faint = {};
  String? _identity;
  final _search = TextEditingController();
  int? _species;

  NuzlockeStore? get _store {
    final repo = ref.read(arcaRepositoryProvider);
    return repo.hasFolder ? NuzlockeStore(repo.folder) : null;
  }

  @override
  void initState() {
    super.initState();
    _loadFaint();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadFaint() async {
    try {
      final repo = ref.read(arcaRepositoryProvider);
      final snap = await repo.snapshot(widget.snapshotId);
      final entries = await ref.read(arcaEntriesProvider.future);
      final slot = entries.where((e) => e.slot.id == snap.slotId).firstOrNull?.slot;
      _identity = slot?.identityKey;
      final store = _store;
      if (_identity != null && store != null) {
        final boxes = await store.load(_identity!);
        if (mounted) setState(() => _faint = boxes);
      }
    } catch (_) {
      // sin caja guardada: se empieza sin caídos
    }
  }

  Future<void> _setBox(int? box) async {
    setState(() => _faint = box == null ? {} : {box});
    final store = _store;
    if (_identity != null && store != null) {
      try {
        await store.save(_identity!, _faint);
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ed = ref.watch(draftProvider(widget.snapshotId)).editor;
    if (ed == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return ColPage(
      title: l10n.nuzTitle,
      subtitle: _tab == 0 ? l10n.nuzIntro : null,
      children: [
        SegmentedButton<int>(
          key: const ValueKey('nuz-tabs'),
          segments: [
            if (Nuzlocke.supports(widget.game)) ButtonSegment(value: 0, label: Text(l10n.nuzTabEnc), icon: const Icon(Icons.flag_outlined)),
            ButtonSegment(value: 1, label: Text(l10n.nuzTabCatch), icon: const Icon(Icons.travel_explore_rounded)),
          ],
          selected: {Nuzlocke.supports(widget.game) ? _tab : 1},
          onSelectionChanged: (s) => setState(() => _tab = s.first),
        ),
        const SizedBox(height: 12),
        if (_tab == 0 && Nuzlocke.supports(widget.game)) ..._encounters(context, ed) else ..._where(context),
      ],
    );
  }

  List<Widget> _encounters(BuildContext context, SaveEditor ed) {
    final l10n = context.l10n;
    final game = widget.game;
    final rep = Nuzlocke.read(ed, game, faintedBoxes: _faint, lang: context.dataLang);
    return [
      Row(children: [
        Expanded(child: Text(l10n.nuzFaintedBox, style: context.text.titleSmall)),
        DropdownButton<int?>(
          key: const ValueKey('nuz-box'),
          value: _faint.isEmpty ? null : _faint.first,
          items: [
            DropdownMenuItem(value: null, child: Text(l10n.nuzNoBox)),
            for (var b = 0; b < ed.boxCount; b++) DropdownMenuItem(value: b, child: Text(ed.boxName(b))),
          ],
          onChanged: _setBox,
        ),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        GtChip(l10n.nuzAlive(rep.alive), gold: true),
        const SizedBox(width: 6),
        GtChip(l10n.nuzDead(rep.fainted)),
      ]),
      const SizedBox(height: 12),
      if (rep.entries.isEmpty) ColNote(l10n.nuzEmpty),
      for (final e in rep.entries)
        ColCard(
          key: ValueKey('nuz-enc-${e.location}'),
          child: Row(children: [
            SpeciesAvatar(species: e.pk.species, form: e.pk.form, game: game, shiny: e.pk.isShiny, female: e.pk.gender == 1, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${e.name} · ${monName(context, e.pk, game)}', style: context.text.titleSmall),
                Text(e.fainted ? l10n.nuzCaughtDead : l10n.nuzCaughtAlive, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
              ]),
            ),
            Icon(e.fainted ? Icons.close_rounded : Icons.check_rounded, color: e.fainted ? context.colors.error : const Color(0xFF52C98A)),
          ]),
        ),
      if (rep.open.isNotEmpty)
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            key: const ValueKey('nuz-open'),
            tilePadding: EdgeInsets.zero,
            title: Text(l10n.nuzOpen(rep.open.length), style: context.text.titleSmall),
            children: [
              for (final r in rep.open)
                ListTile(dense: true, contentPadding: EdgeInsets.zero, title: Text(r.name), subtitle: Text(l10n.nuzNone, style: context.text.bodySmall!.copyWith(color: context.tokens.muted))),
            ],
          ),
        ),
    ];
  }

  List<Widget> _where(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.dataLang;
    final game = widget.game;
    final table = GameDataTable.forGame(game);
    final q = _search.text.trim().toLowerCase();
    final matches = <int>[];
    if (q.isNotEmpty) {
      for (var sp = 1; sp <= table.maxSpecies && matches.length < 24; sp++) {
        if (!table.hasSpecies(sp)) continue;
        if (Species.name(sp, lang == DataLanguage.es ? SpeciesLanguage.es : SpeciesLanguage.en).toLowerCase().contains(q)) matches.add(sp);
      }
    }
    final sp = _species;
    final found = sp == null ? null : WhereToCatch.find(game, sp, lang: lang);
    return [
      TextField(
        key: const ValueKey('catch-search'),
        controller: _search,
        onChanged: (_) => setState(() {
          _species = null;
        }),
        decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: l10n.catchHint, border: const OutlineInputBorder()),
      ),
      const SizedBox(height: 10),
      if (sp == null)
        for (final m in matches)
          ListTile(
            key: ValueKey('catch-sp-$m'),
            contentPadding: EdgeInsets.zero,
            leading: SpeciesAvatar(species: m, game: game, size: 36, shinyBadge: false),
            title: Text(speciesName(context, m)),
            onTap: () => setState(() => _species = m),
          ),
      if (sp != null && found != null) ...[
        ColCard(
          child: Row(children: [
            SpeciesAvatar(species: sp, game: game, size: 46, shinyBadge: false),
            const SizedBox(width: 12),
            Expanded(child: Text(speciesName(context, sp), style: context.text.titleMedium)),
            TextButton(onPressed: () => setState(() => _species = null), child: Text(MaterialLocalizations.of(context).closeButtonLabel)),
          ]),
        ),
        if (found.spots.isEmpty) ColNote(l10n.catchNone, icon: Icons.block_rounded),
        if (found.viaEvolution.isNotEmpty) ColNote(l10n.catchVia(speciesName(context, found.viaEvolution.first)), icon: Icons.auto_awesome_rounded),
        for (final s in found.spots)
          ColCard(
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.name, style: context.text.titleSmall),
                  Text(
                    '${_kind(context, s.kind)} · ${s.minLevel == s.maxLevel ? l10n.catchLevel(s.minLevel) : l10n.catchLevels('${s.minLevel}', '${s.maxLevel}')}',
                    style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
                  ),
                ]),
              ),
              Flexible(
                child: Text(
                  s.versions.length == LivingDexDb.versionsOf(game).length ? '' : [for (final v in s.versions) ((context.isSpanish ? GameTitles.nameEs(v) : GameTitles.nameEn(v)) ?? '').replaceFirst('Pokémon ', '')].where((x) => x.isNotEmpty).join(' · '),
                  textAlign: TextAlign.end,
                  style: context.text.labelSmall!.copyWith(color: context.tokens.muted),
                ),
              ),
            ]),
          ),
      ],
      const SizedBox(height: 8),
      ColNote(l10n.catchFoot),
    ];
  }

  String _kind(BuildContext c, EncounterKind k) {
    final l10n = c.l10n;
    return switch (k) {
      EncounterKind.wild => l10n.kindWild,
      EncounterKind.static => l10n.kindStatic,
      EncounterKind.gift => l10n.kindGift,
      EncounterKind.trade => l10n.kindTrade,
      EncounterKind.raid => l10n.kindRaid,
    };
  }
}
