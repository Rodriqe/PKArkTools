import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pkcore/pkcore.dart';

import '../../data/tracking_store.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/game_icons.dart';
import '../dex/dex_text.dart';
import '../dex/dex_tile.dart';
import 'ribbon_hunter_screen.dart' show ribbonGameColor;

const _ok = Color(0xFF3FA66B);

/// Seguimiento en `RibbonHunter/Tracking/` del Arca (null si aún no hay carpeta).
final trackingStoreProvider = Provider<TrackingStore?>((ref) {
  final repo = ref.watch(arcaRepositoryProvider);
  return repo.hasFolder ? TrackingStore(repo.folder) : null;
});

class TrackingNotifier extends AsyncNotifier<TrackingFile> {
  @override
  Future<TrackingFile> build() async {
    final store = ref.watch(trackingStoreProvider);
    if (store == null) return TrackingFile();
    return store.load();
  }

  /// Añade (o ignora si ya está) y guarda. Lanza si no se pudo guardar.
  Future<void> add(TrackedPokemon t) async {
    final store = ref.read(trackingStoreProvider);
    if (store == null) throw StateError('no folder');
    final file = await future;
    if (file.items.any((x) => RibbonTracking.matches(x, t.key))) return;
    final next = TrackingFile([...file.items, t]);
    await store.save(next);
    state = AsyncData(next);
  }

  /// Recalcula las claves antiguas de Gen 1/2 (esquema 1) con la Dex y guarda.
  Future<void> migrate(GlobalDex dex) async {
    final store = ref.read(trackingStoreProvider);
    final file = state.value;
    if (store == null || file == null || !file.items.any((t) => RibbonTracking.isLegacyGbKey(t.key))) return;
    final next = TrackingFile([...file.items]);
    if (RibbonTracking.migrate(dex, next) == 0) return;
    try {
      await store.save(next);
      state = AsyncData(next);
    } catch (_) {}
  }

  Future<void> remove(String key) async {
    final store = ref.read(trackingStoreProvider);
    if (store == null) return;
    final file = await future;
    final next = TrackingFile([for (final x in file.items) if (x.key != key) x]);
    await store.save(next);
    state = AsyncData(next);
  }
}

final trackingProvider = AsyncNotifierProvider<TrackingNotifier, TrackingFile>(TrackingNotifier.new);

/// Ruta del detalle de un Pokémon en seguimiento.
String ribbonTrackingPath(String key) => '/cintas/seguimiento/${Uri.encodeComponent(key)}';

/// Añade el ejemplar de [key] al seguimiento y avisa. Devuelve si salió bien.
Future<bool> trackKey(BuildContext context, ProviderContainer container, String key, int species, int form, String? nickname) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  try {
    await container.read(trackingProvider.notifier).add(TrackedPokemon(key: key, species: species, form: form, nickname: nickname));
    messenger.showSnackBar(SnackBar(content: Text(l10n.rtAdded)));
    return true;
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('${l10n.rtSaveFailed} $e')));
    return false;
  }
}

Future<bool> trackSpecimen(BuildContext context, WidgetRef ref, DexSpecimen p) async {
  final key = p.key;
  if (key == null) return false;
  return trackKey(context, ProviderScope.containerOf(context, listen: false), key, p.species, p.form, p.nickname);
}

/// Seguir las cintas de un Pokémon abierto en el editor de un save (misma clave estable).
Future<bool> trackPokemon(BuildContext context, Pkm pk) =>
    trackKey(context, ProviderScope.containerOf(context, listen: false), RibbonTracking.keyOf(pk), pk.species, pk.form,
        pk.isNicknamed ? pk.nickname : null);

/// ¿Se puede ofrecer «Seguir sus cintas» para [pk] aquí? (hay guía y hay Arca con carpeta)
bool canTrackPokemon(BuildContext context, Pkm pk) {
  if (pk.isEgg || !RibbonMaster.has(pk.species, pk.form)) return false;
  try {
    final c = ProviderScope.containerOf(context, listen: false);
    return c.read(trackingStoreProvider) != null;
  } catch (_) {
    return false;
  }
}

/// Botón «Seguir sus cintas» de un ejemplar (pasa a «Siguiendo» si ya está).
class TrackRibbonsButton extends ConsumerWidget {
  const TrackRibbonsButton({super.key, required this.specimen});
  final DexSpecimen specimen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final key = specimen.key;
    if (key == null || !RibbonMaster.has(specimen.species, specimen.form)) return const SizedBox.shrink();
    final tracked = ref.watch(trackingProvider).value?.items.any((t) => RibbonTracking.matches(t, key)) ?? false;
    return tracked
        ? OutlinedButton.icon(
            key: ValueKey('rt-track-$key'),
            onPressed: () => context.go(ribbonTrackingPath(key)),
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.rtTracking),
          )
        : FilledButton.tonalIcon(
            key: ValueKey('rt-track-$key'),
            onPressed: () => trackSpecimen(context, ref, specimen),
            icon: const Icon(Icons.flag_outlined),
            label: Text(l10n.rtTrackIts),
          );
  }
}

String _place(AppLocalizations l10n, DexSpecimen p) =>
    p.inParty ? l10n.dexInParty('${p.slot + 1}') : l10n.dexInBox('${p.box + 1}', '${p.slot + 1}');

String _linkName(AppLocalizations l10n, TransferLink l) => switch (l) {
      TransferLink.palPark => l10n.rtLinkPalPark,
      TransferLink.pokeTransfer => l10n.rtLinkPokeTransfer,
      TransferLink.bank => l10n.rtLinkBank,
      TransferLink.bankToHome => l10n.rtLinkBankToHome,
      TransferLink.virtualConsole => l10n.rtLinkVc,
      TransferLink.oneWayHome => l10n.rtLinkOneWayHome,
      TransferLink.home => l10n.rtLinkHome,
      TransferLink.trade => l10n.rtLinkTrade,
    };

/// Lo que se sabe de un Pokémon en seguimiento ahora mismo.
class _Resolved {
  _Resolved(this.tracked, this.found, this.dex);
  final TrackedPokemon tracked;
  final DexSpecimenRef? found;
  final GlobalDex dex;

  DexSource? get source => found == null ? null : dex.sources[found!.source];
  DexSpecimen? get specimen => found?.specimen;
  int get species => specimen?.species ?? tracked.species;
  int get form => specimen?.form ?? tracked.form;
  RibbonGame? get game => source == null ? null : RibbonGame.fromGameVersion(source!.game);
  RibbonRoute? get route => RibbonMaster.route(species, form);
  TrackingReport? get report {
    final r = route, g = game, s = specimen;
    return r == null || g == null || s == null ? null : RibbonTracking.report(r, s.ribbons, g);
  }
}

_Resolved _resolve(GlobalDex dex, TrackedPokemon t) => _Resolved(t, RibbonTracking.find(dex, t), dex);

String _displayName(BuildContext context, _Resolved r) {
  final base = SpeciesForms.displayName(r.species, r.form, null, context.dexLang);
  final nick = r.specimen?.nickname ?? r.tracked.nickname;
  return nick == null ? base : '$nick · $base';
}

// =========================================================================== Lista

class RibbonTrackingScreen extends ConsumerWidget {
  const RibbonTrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final store = ref.watch(trackingStoreProvider);
    final tracking = ref.watch(trackingProvider);
    final dex = ref.watch(globalDexProvider);
    final dexValue = dex.value;
    if (dexValue != null && tracking.value != null) {
      Future.microtask(() => ref.read(trackingProvider.notifier).migrate(dexValue));
    }
    final compact = MediaQuery.sizeOf(context).width < 720;
    final pad = compact ? 16.0 : 32.0;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.rtTitle),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go('/cintas'),
        ),
      ),
      floatingActionButton: store == null
          ? null
          : FloatingActionButton.extended(
              key: const ValueKey('rt-add'),
              onPressed: () => showAddPicker(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.rtAdd),
            ),
      body: store == null
          ? const _NoFolder()
          : tracking.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => _NoFolder(error: '$e'),
              data: (file) => Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(pad, 12, pad, 110),
                    children: [
                      Text(
                        l10n.rtWhere(TrackingStore.dir),
                        style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
                      ),
                      const SizedBox(height: 10),
                      if (file.items.isEmpty)
                        Padding(padding: const EdgeInsets.only(top: 24), child: Text(l10n.rtEmpty, key: const ValueKey('rt-empty')))
                      else if (dex.value == null)
                        const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
                      else
                        for (final t in file.items) _TrackedCard(resolved: _resolve(dex.value!, t)),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _NoFolder extends StatelessWidget {
  const _NoFolder({this.error});
  final String? error;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.folder_off_outlined, size: 40, color: context.tokens.muted),
              const SizedBox(height: 12),
              Text(context.l10n.rtNoFolder, key: const ValueKey('rt-no-folder'), textAlign: TextAlign.center),
              if (error != null) Text(error!, style: context.text.bodySmall),
              const SizedBox(height: 12),
              FilledButton(
                key: const ValueKey('rt-choose-folder'),
                onPressed: () => context.go('/ajustes'),
                child: Text(context.l10n.compChooseFolder),
              ),
            ],
          ),
        ),
      );
}

/// Barra de progreso + «N de M posibles» + «Siguiente».
class _ProgressBlock extends StatelessWidget {
  const _ProgressBlock({required this.report});
  final TrackingReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final lang = context.dexLang;
    final next = report.next;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(value: report.fraction, minHeight: 8, color: _ok, backgroundColor: tokens.hairline),
        ),
        const SizedBox(height: 6),
        Text(l10n.rtProgress(report.have, report.possible, report.percent), style: context.text.labelLarge),
        const SizedBox(height: 6),
        if (next != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (next.entry.info != null) ...[RibbonIcon(ribbon: next.entry.info!, size: 24), const SizedBox(width: 8)],
              Expanded(
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: l10n.rtNext(next.entry.name(lang)), style: const TextStyle(fontWeight: FontWeight.w700)),
                    TextSpan(text: ' · ${l10n.rtNextAt(next.game.name(lang))}', style: TextStyle(color: tokens.muted)),
                  ]),
                  key: const ValueKey('rt-next'),
                ),
              ),
            ],
          )
        else
          Text(l10n.rtDone, style: context.text.bodySmall!.copyWith(color: tokens.muted)),
      ],
    );
  }
}

class _TrackedCard extends ConsumerWidget {
  const _TrackedCard({required this.resolved});
  final _Resolved resolved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final r = resolved;
    final report = r.report;
    final src = r.source;
    final p = r.specimen;
    return Card(
      key: ValueKey('rt-card-${r.tracked.key}'),
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.go(ribbonTrackingPath(r.tracked.key)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  DexIcon(species: r.species, form: r.form, status: DexStatus.caught, size: 48, shiny: p?.shiny ?? false),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_displayName(context, r), style: context.text.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text(
                          src == null || p == null
                              ? l10n.rtNotFound
                              : l10n.rtNow('${src.trainer} · ${shortGame(context, src.game)}', _place(l10n, p)),
                          style: context.text.bodySmall!.copyWith(color: src == null ? context.colors.error : tokens.muted),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: tokens.muted),
                ],
              ),
              const SizedBox(height: 10),
              if (report != null)
                _ProgressBlock(report: report)
              else
                Text(src == null ? l10n.rtNotFoundHint : l10n.rtDone, style: context.text.bodySmall!.copyWith(color: tokens.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

// =========================================================================== Añadir

Future<void> showAddPicker(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const _AddPicker(),
    );

String _fold(String s) => s.toLowerCase().replaceAll(RegExp('[áàäâ]'), 'a').replaceAll(RegExp('[éèëê]'), 'e').replaceAll(RegExp('[íìïî]'), 'i').replaceAll(RegExp('[óòöô]'), 'o').replaceAll(RegExp('[úùüû]'), 'u');

class _AddPicker extends ConsumerStatefulWidget {
  const _AddPicker();

  @override
  ConsumerState<_AddPicker> createState() => _AddPickerState();
}

class _AddPickerState extends ConsumerState<_AddPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final dex = ref.watch(globalDexProvider).value;
    final tracked = ref.watch(trackingProvider).value?.items ?? const <TrackedPokemon>[];
    final q = _fold(_q.trim());
    final rows = <DexSpecimenRef>[];
    // Una misma clave en otra partida es el mismo ejemplar (copia); en la misma, son gemelos.
    final seenKeys = <String, int>{};
    if (dex != null) {
      for (final e in dex.entries) {
        for (final r in e.specimens) {
          final p = r.specimen;
          if (p.egg || p.key == null || !RibbonMaster.has(p.species, p.form)) continue;
          if (tracked.any((t) => RibbonTracking.matches(t, p.key))) continue;
          if (q.isNotEmpty) {
            final hay = _fold([
              SpeciesForms.displayName(p.species, p.form, null, DataLanguage.es),
              SpeciesForms.displayName(p.species, p.form, null, DataLanguage.en),
              p.nickname ?? '',
              dex.sources[r.source].trainer,
            ].join(' '));
            if (!hay.contains(q)) continue;
          }
          if ((seenKeys[p.key!] ??= r.source) == r.source) rows.add(r);
        }
      }
    }
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.85,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(l10n.rtPickTitle, style: context.text.titleLarge),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              key: const ValueKey('rt-pick-search'),
              onChanged: (v) => setState(() => _q = v),
              decoration: InputDecoration(hintText: l10n.rtPickSearch, prefixIcon: const Icon(Icons.search_rounded)),
            ),
          ),
          Expanded(
            child: dex == null
                ? const Center(child: CircularProgressIndicator())
                : rows.isEmpty
                    ? Padding(padding: const EdgeInsets.all(24), child: Text(l10n.rtPickNone))
                    : ListView.builder(
                        itemCount: rows.length.clamp(0, 200),
                        itemBuilder: (context, i) {
                          final r = rows[i];
                          final p = r.specimen;
                          final src = dex.sources[r.source];
                          final name = SpeciesForms.displayName(p.species, p.form, null, context.dexLang);
                          return ListTile(
                            key: ValueKey('rt-pick-${p.key}'),
                            leading: DexIcon(species: p.species, form: p.form, status: DexStatus.caught, size: 40, shiny: p.shiny),
                            title: Text(p.nickname != null ? '${p.nickname} · $name' : name, maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text(
                              l10n.rtNow('${src.trainer} · ${shortGame(context, src.game)}', _place(l10n, p)),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: tokens.muted),
                            ),
                            trailing: FilledButton(
                              key: ValueKey('rt-pick-track-${p.key}'),
                              onPressed: () async {
                                if (await trackSpecimen(context, ref, p) && context.mounted) Navigator.of(context).pop();
                              },
                              child: Text(l10n.rtTrack),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

// =========================================================================== Detalle

class RibbonTrackingDetail extends ConsumerWidget {
  const RibbonTrackingDetail({super.key, required this.trackKey});
  final String trackKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tracking = ref.watch(trackingProvider).value;
    final dex = ref.watch(globalDexProvider).value;
    final t = tracking?.items.where((x) => x.key == trackKey).firstOrNull;
    final compact = MediaQuery.sizeOf(context).width < 720;
    final pad = compact ? 16.0 : 32.0;
    final back = IconButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      icon: const Icon(Icons.arrow_back_rounded),
      onPressed: () => context.canPop() ? context.pop() : context.go('/cintas/seguimiento'),
    );
    if (t == null || dex == null) {
      return Scaffold(
        appBar: AppBar(leading: back, title: Text(l10n.rtTitle)),
        body: Center(child: tracking == null || dex == null ? const CircularProgressIndicator() : Text(l10n.rtNotFound)),
      );
    }
    final r = _resolve(dex, t);
    final report = r.report;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: back,
          title: Text(_displayName(context, r), maxLines: 1, overflow: TextOverflow.ellipsis),
          bottom: TabBar(
            tabs: [
              Tab(key: const ValueKey('rt-tab-grid'), text: l10n.rtTabGrid),
              Tab(key: const ValueKey('rt-tab-route'), text: l10n.rtTabRoute),
            ],
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: report == null
                ? ListView(
                    padding: EdgeInsets.fromLTRB(pad, 12, pad, 110),
                    children: [
                      _DetailHeader(resolved: r),
                      const SizedBox(height: 16),
                      Text(l10n.rtNotFoundHint),
                      const SizedBox(height: 16),
                      Align(alignment: Alignment.centerLeft, child: _StopButton(trackKey: t.key)),
                    ],
                  )
                : TabBarView(
                    children: [
                      _GridTab(header: _DetailHeader(resolved: r), report: report, pad: pad, stop: _StopButton(trackKey: t.key)),
                      _RouteTab(header: _DetailHeader(resolved: r), report: report, pad: pad, stop: _StopButton(trackKey: t.key)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _StopButton extends ConsumerWidget {
  const _StopButton({required this.trackKey});
  final String trackKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return OutlinedButton.icon(
      key: const ValueKey('rt-stop'),
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        final router = GoRouter.of(context);
        try {
          await ref.read(trackingProvider.notifier).remove(trackKey);
          messenger.showSnackBar(SnackBar(content: Text(l10n.rtStopped)));
          router.go('/cintas/seguimiento');
        } catch (e) {
          messenger.showSnackBar(SnackBar(content: Text('${l10n.rtSaveFailed} $e')));
        }
      },
      icon: const Icon(Icons.flag_outlined),
      label: Text(l10n.rtStop),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({required this.resolved});
  final _Resolved resolved;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final r = resolved;
    final report = r.report;
    final src = r.source, p = r.specimen;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DexIcon(species: r.species, form: r.form, status: DexStatus.caught, size: 56, shiny: p?.shiny ?? false),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                src == null || p == null ? l10n.rtNotFound : l10n.rtNow('${src.trainer} · ${shortGame(context, src.game)}', _place(l10n, p)),
                style: context.text.bodySmall!.copyWith(color: src == null ? context.colors.error : tokens.muted),
              ),
              const SizedBox(height: 6),
              if (report != null) _ProgressBlock(report: report),
            ],
          ),
        ),
      ],
    );
  }
}

// ----------------------------------------------------------------------- Cuadrícula

class _GridTab extends StatelessWidget {
  const _GridTab({required this.header, required this.report, required this.pad, required this.stop});
  final Widget stop, header;
  final TrackingReport report;
  final double pad;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final groups = <int, List<RibbonStatus>>{};
    for (final s in report.statuses) {
      groups.putIfAbsent(s.entry.games.isEmpty ? 0 : s.entry.games.first.generation, () => []).add(s);
    }
    final gens = groups.keys.toList()..sort();
    int count(RibbonMark m) => report.statuses.where((s) => s.mark == m).length;
    return LayoutBuilder(builder: (context, c) {
      final width = c.maxWidth - pad * 2;
      final cols = width >= 700 ? 3 : (width >= 440 ? 2 : 1);
      const gap = 8.0;
      final w = (width - gap * (cols - 1)) / cols;
      return ListView(
        key: const PageStorageKey('rt-grid'),
        padding: EdgeInsets.fromLTRB(pad, 12, pad, 110),
        children: [
          header,
          const SizedBox(height: 12),
          Text(
            l10n.rtLegend(count(RibbonMark.have), count(RibbonMark.missing), count(RibbonMark.impossible)),
            style: context.text.bodySmall!.copyWith(color: tokens.muted),
          ),
          for (final g in gens) ...[
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 8),
              child: Text(l10n.rtGen(g), style: context.text.titleMedium),
            ),
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [for (final s in groups[g]!) SizedBox(width: w, child: _RibbonTile(status: s))],
            ),
          ],
          const SizedBox(height: 24),
          Align(alignment: Alignment.centerLeft, child: stop),
        ],
      );
    });
  }
}

class _RibbonTile extends StatelessWidget {
  const _RibbonTile({required this.status});
  final RibbonStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final lang = context.dexLang;
    final e = status.entry;
    final has = status.mark == RibbonMark.have;
    final imp = status.mark == RibbonMark.impossible;
    final reason = switch (status.reason) {
      ImpossibleReason.event => l10n.rtReasonEvent,
      ImpossibleReason.closedOnline => l10n.rtReasonClosed,
      ImpossibleReason.unreachable => l10n.rtReasonUnreachable(e.games.map((g) => g.name(lang)).join(' / ')),
      null => null,
    };
    final color = has ? _ok : tokens.hairline;
    return Container(
      key: ValueKey('rt-ribbon-${e.key}-${status.mark.name}'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color, width: has ? 1.6 : 1),
        color: has ? _ok.withValues(alpha: 0.10) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (e.info != null)
            Opacity(opacity: has ? 1 : 0.4, child: RibbonIcon(ribbon: e.info!, size: 32, dim: !has))
          else
            const SizedBox(width: 32),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.name(lang),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelLarge!.copyWith(
                    color: has ? null : tokens.muted,
                    decoration: imp ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (has)
                  Text(l10n.rtHas, style: context.text.bodySmall!.copyWith(color: _ok))
                else if (reason != null)
                  Text(reason, style: context.text.bodySmall!.copyWith(color: tokens.muted))
                else
                  Text(l10n.rtMissing, style: context.text.bodySmall!.copyWith(color: tokens.muted)),
              ],
            ),
          ),
          if (has) Icon(Icons.check_circle_rounded, size: 18, color: _ok),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------------- Ruta

class _RouteTab extends StatelessWidget {
  const _RouteTab({required this.header, required this.report, required this.pad, required this.stop});
  final TrackingReport report;
  final double pad;
  final Widget stop, header;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final lang = context.dexLang;
    return ListView(
      key: const PageStorageKey('rt-route'),
      padding: EdgeInsets.fromLTRB(pad, 12, pad, 110),
      children: [
        header,
        const SizedBox(height: 12),
        for (final s in report.steps)
          Card(
            key: ValueKey('rt-step-${s.step.game.id}'),
            margin: const EdgeInsets.only(bottom: 8),
            color: s.here ? ribbonGameColor(s.step.game).withValues(alpha: 0.16) : null,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 6,
                        height: 38,
                        decoration: BoxDecoration(color: ribbonGameColor(s.step.game), borderRadius: BorderRadius.circular(3)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.step.game.name(lang),
                              style: context.text.titleSmall!.copyWith(color: s.passed ? tokens.muted : null),
                            ),
                            Text(
                              l10n.rtEarnedHere(s.earned, s.possible),
                              style: context.text.bodySmall!.copyWith(color: tokens.muted),
                            ),
                          ],
                        ),
                      ),
                      if (s.here)
                        Chip(
                          key: const ValueKey('rt-here'),
                          label: Text(l10n.rtHere),
                          avatar: const Icon(Icons.place_rounded, size: 16),
                          visualDensity: VisualDensity.compact,
                        )
                      else if (s.passed)
                        Chip(
                          label: Text(l10n.rtPassed),
                          avatar: Icon(Icons.check_rounded, size: 16, color: _ok),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                  if (s.exit != null && !s.passed) ...[
                    const SizedBox(height: 6),
                    Text(l10n.rtThen(_linkName(l10n, s.exit!)), style: context.text.bodySmall!.copyWith(color: tokens.muted)),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        Align(alignment: Alignment.centerLeft, child: stop),
      ],
    );
  }
}
