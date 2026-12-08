import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pkcore/pkcore.dart';

import '../../data/collection/collection_scan.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import 'collection_common.dart';

/// Los Salones de la Fama de todas las partidas (solo lectura).
final hofProvider = FutureProvider.autoDispose<List<HofSave>>((ref) async {
  final repo = ref.watch(arcaRepositoryProvider);
  final entries = await ref.watch(arcaEntriesProvider.future);
  final saves = await loadLatestSaves(repo, entries, where: HallOfFame.supports);
  return scanHallOfFame(saves);
});

/// Un equipo campeón con su procedencia, para ordenarlos en la línea de tiempo.
class _Row {
  _Row(this.save, this.entry);
  final HofSave save;
  final HofEntry entry;
}

/// Salón de la Fama (2.7): línea de tiempo de los equipos campeones de todas las partidas; solo lectura.
class HofScreen extends ConsumerWidget {
  const HofScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(hofProvider);
    return ColPage(
      title: l10n.hofTitle,
      subtitle: l10n.hofSubtitle,
      children: [
        ...switch (async) {
          AsyncData(:final value) when value.isEmpty => [ColNote(l10n.hofEmpty, key: const ValueKey('hof-empty'))],
          AsyncData(:final value) => _timeline(context, value),
          AsyncError(:final error) => [ColNote(l10n.loadError('$error'), error: true)],
          _ => [Padding(padding: const EdgeInsets.all(24), child: Center(child: Column(children: [const CircularProgressIndicator(), const SizedBox(height: 12), Text(l10n.hofScanning)])))],
        },
        ColNote(l10n.hofSupported),
      ],
    );
  }

  List<Widget> _timeline(BuildContext context, List<HofSave> saves) {
    final rows = [for (final s in saves) for (final e in s.entries) _Row(s, e)];
    // Con fecha: de la más reciente a la más antigua; sin fecha (Gen 3): al final, por partida y número.
    rows.sort((a, b) {
      final da = a.entry.date, db = b.entry.date;
      if (da != null && db != null) return db.compareTo(da);
      if (da != null) return -1;
      if (db != null) return 1;
      final c = a.save.slotId.compareTo(b.save.slotId);
      return c != 0 ? c : b.entry.number.compareTo(a.entry.number);
    });
    final l10n = context.l10n;
    return [
      for (final r in rows)
        ColCard(
          key: ValueKey('hof-${r.save.slotId}-${r.entry.number}'),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              [
                gameTitle(context, r.save.game),
                r.entry.date == null ? l10n.hofNoDate : MaterialLocalizations.of(context).formatShortDate(r.entry.date!),
                r.save.trainer,
              ].join(' · '),
              style: context.text.labelLarge!.copyWith(color: context.tokens.muted),
            ),
            const SizedBox(height: 8),
            MonGrid(cells: [
              for (final m in r.entry.team) _member(context, m, r.save.game),
            ]),
            if (r.entry.clears != null && r.entry.clears! > 0)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text(l10n.hofClears(r.entry.clears! + 1), style: context.text.bodySmall)),
          ]),
        ),
    ];
  }

  Widget _member(BuildContext context, HofMember m, GameVersion game) {
    final name = m.nickname.isNotEmpty ? m.nickname : pokemonName(context, m.species, m.form, game);
    return Tooltip(
      message: '${context.l10n.hofMember('${m.level}', name)}${m.otName == null ? '' : ' · ${context.l10n.hofOt(m.otName!)}'}',
      child: MonCell(pk: _stub(m, game), game: game),
    );
  }

  /// Un `Pkm` mínimo solo para pintar el sprite real (especie, forma, variocolor).
  Pkm _stub(HofMember m, GameVersion game) {
    final f = PkFormat.forGame(game);
    final pk = Pkm.fromDecrypted(f, Uint8List(f.partySize));
    pk.species = m.species;
    if (f.generation >= 4) pk.form = m.form;
    pk.dataGame = game;
    pk.pid = m.pid;
    pk.tid = m.tid;
    pk.sid = m.sid;
    // Sin datos de PID/ID (campos a cero) el resto no sería variocolor «por casualidad»: manda lo que dice el Salón.
    if (pk.isShiny != m.shiny) pk.setShiny(m.shiny);
    return pk;
  }
}
