import 'dart:isolate';
import 'dart:typed_data';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pkcore/pkcore.dart';

import '../../data/arca_repository.dart';
import '../../data/db/arca_database.dart';
import '../../data/steps/step_source.dart';
import '../../data/walker_providers.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/species_avatar.dart';
import 'paseo_widgets.dart';

// Los trabajos de otro isolate se crean aquí, fuera de los `State`: un closure creado dentro de un método
// arrastra todo su contexto (incluido el widget) y no se puede enviar.
Future<WalkStartInfo> _inspectInIsolate(Uint8List bytes, int? versionId) =>
    Isolate.run(() => WalkStart.inspect(bytes, versionId: versionId));

Future<WalkSession> _beginInIsolate(
  Uint8List bytes,
  SlotRef pick,
  int course,
  String sha,
  String key,
  int? versionId,
  WalkStepSource kind,
) => Isolate.run(
  () => WalkStart.begin(bytes, walkerAt: pick, courseId: course, snapshotSha256: sha, saveKey: key, versionId: versionId, source: kind),
);

/// Pantalla 1 del Paseo: elegir la partida (una copia del Arca), el Pokémon y la ruta.
class WalkSetupScreen extends ConsumerStatefulWidget {
  const WalkSetupScreen({super.key, this.snapshotId, this.slotId});

  /// Copia concreta de la que sale el Pokémon (desde el detalle de una partida); null = la última.
  final int? snapshotId;
  final int? slotId;

  @override
  ConsumerState<WalkSetupScreen> createState() => _WalkSetupScreenState();
}

class _WalkSetupScreenState extends ConsumerState<WalkSetupScreen> {
  SaveSlot? _slot;
  Snapshot? _snapshot;
  Future<WalkStartInfo>? _info;
  SlotRef? _pick;
  int? _course;
  bool _busy = false;
  String? _error;
  bool _denied = false;
  Set<int> _walkingPids = const {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    final repo = ref.read(arcaRepositoryProvider);
    SaveSlot? slot;
    Snapshot? snap;
    if (widget.snapshotId != null) {
      snap = await repo.snapshot(widget.snapshotId!);
      slot = await (repo.db.select(repo.db.saveSlots)..where((s) => s.id.equals(snap!.slotId))).getSingleOrNull();
    } else {
      final entries = await repo.watchArca().first;
      final hgss = [
        for (final e in entries)
          if (e.game == GameVersion.heartGoldSoulSilver) e,
      ];
      final want = widget.slotId == null ? null : hgss.where((e) => e.slot.id == widget.slotId).firstOrNull;
      final e = want ?? hgss.firstOrNull;
      slot = e?.slot;
      snap = e?.latest;
    }
    if (!mounted) return;
    if (slot != null && snap != null) _choose(slot, snap);
  }

  /// Elige la partida y la copia y lee sus Pokémon y rutas (en otro isolate).
  void _choose(SaveSlot slot, Snapshot snap) {
    final repo = ref.read(arcaRepositoryProvider);
    final versionId = slot.versionId;
    setState(() {
      _slot = slot;
      _snapshot = snap;
      _pick = null;
      _course = null;
      _error = null;
      _info = () async {
        final bytes = await repo.snapshotBytes(snap);
        final info = await _inspectInIsolate(bytes, versionId);
        final walks = await ref.read(walksProvider.future);
        final pids = {
          for (final w in walks.walks)
            if (w.session.status == WalkStatus.walking && w.session.saveKey == slot.identityKey) w.session.walker.pid,
        };
        if (mounted) {
          setState(() {
            _walkingPids = pids;
            _course ??= info.courses.isEmpty ? null : info.courses.first.id;
            _pick ??= info.candidates.where((c) => !pids.contains(c.pk.pid)).firstOrNull?.ref;
          });
        }
        return info;
      }();
    });
  }

  Future<bool> _ensureSteps() async {
    final src = ref.read(stepSourceProvider);
    var access = await src.access();
    if (access == StepAccess.unsupported) return false;
    if (access != StepAccess.granted) {
      if (access == StepAccess.notAsked) {
        // La primera vez se explica qué se lee y para qué (antes de que salga el aviso del sistema).
        if (!mounted) return false;
        if (await _askPermission(src) != true) return false;
      }
      access = await src.request();
    }
    if (mounted) setState(() => _denied = access != StepAccess.granted);
    return access == StepAccess.granted;
  }

  Future<bool?> _askPermission(StepSource src) {
    final l10n = context.l10n;
    final ios = src.kind == WalkStepSource.healthKit;
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const ValueKey('pw-perm-dialog'),
        title: Text(l10n.pwPermTitle),
        content: Text(ios ? l10n.pwPermBodyIos : l10n.pwPermBodyAndroid),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.pwPermNotNow)),
          FilledButton(
            key: const ValueKey('pw-perm-continue'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.pwPermContinue),
          ),
        ],
      ),
    );
  }

  Future<void> _start(WalkStartInfo info) async {
    final slot = _slot, snap = _snapshot, pick = _pick, course = _course;
    if (slot == null || snap == null || pick == null || course == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final repo = ref.read(arcaRepositoryProvider);
    final store = ref.read(walkerStoreProvider);
    final src = ref.read(stepSourceProvider);
    final l10n = context.l10n;
    try {
      if (store == null) throw StateError('no folder');
      if (!await _ensureSteps()) {
        setState(() => _busy = false);
        return;
      }
      final bytes = await repo.snapshotBytes(snap);
      final key = slot.identityKey, sha = snap.sha256, versionId = slot.versionId, kind = src.kind;
      final session = await _beginInIsolate(bytes, pick, course, sha, key, versionId, kind);
      // Primera lectura: fija la referencia del contador (Android) o los pasos iniciales (iOS).
      final r = await src.read(session.startedAt);
      if (r?.raw != null) session.applyCounter(r!.raw!, DateTime.now());
      if (r?.total != null) session.applyTotal(r!.total!, DateTime.now());
      await store.save(session);
      ref.invalidate(walksProvider);
      if (mounted) context.go('/arca/paseo/ver/${session.id}');
    } catch (e) {
      if (mounted) setState(() => _error = l10n.pwStartFailed('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickSave() async {
    final entries = [
      for (final e in ref.read(arcaEntriesProvider).value ?? const <ArcaEntry>[])
        if (e.game == GameVersion.heartGoldSoulSilver) e,
    ];
    if (entries.isEmpty) return;
    final l10n = context.l10n;
    final chosen = await _listSheet<ArcaEntry>(
      l10n.pwSave,
      (ctx) => [
        for (final e in entries)
          ListTile(
            key: ValueKey('pw-save-${e.slot.id}'),
            leading: _GameBadge(versionId: e.slot.versionId),
            title: Text('${_gameName(e.slot.versionId)} · ${e.slot.trainerName}'),
            subtitle: Text(l10n.pwCopyOf(formatDate(ctx, e.latest.importedAt))),
            selected: e.slot.id == _slot?.id,
            onTap: () => Navigator.pop(ctx, e),
          ),
      ],
    );
    if (chosen != null) _choose(chosen.slot, chosen.latest);
  }

  Future<T?> _listSheet<T>(String title, List<Widget> Function(BuildContext) children) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (ctx) => ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(title, style: ctx.text.titleMedium),
        ),
        ...children(ctx),
      ],
    ),
  );

  Future<void> _pickCopy() async {
    final slot = _slot;
    if (slot == null) return;
    final l10n = context.l10n;
    final repo = ref.read(arcaRepositoryProvider);
    final copies =
        await (repo.db.select(repo.db.snapshots)
              ..where((s) => s.slotId.equals(slot.id))
              ..orderBy([(s) => OrderingTerm.desc(s.importedAt)])
              ..limit(40))
            .get();
    if (!mounted) return;
    final chosen = await _listSheet<Snapshot>(
      l10n.pwChooseCopy,
      (ctx) => [
        for (final s in copies)
          ListTile(
            key: ValueKey('pw-copy-${s.id}'),
            title: Text(l10n.pwCopyOf(formatDate(ctx, s.importedAt, withTime: true))),
            subtitle: Text(s.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
            selected: s.id == _snapshot?.id,
            onTap: () => Navigator.pop(ctx, s),
          ),
      ],
    );
    if (chosen != null) _choose(slot, chosen);
  }

  Future<void> _pickPokemon(WalkStartInfo info) async {
    final l10n = context.l10n;
    final chosen = await showModalBottomSheet<SlotRef>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (ctx) => _PokemonPicker(info: info, selected: _pick, busy: _walkingPids, title: l10n.pwChoosePokemon),
    );
    if (chosen != null) setState(() => _pick = chosen);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final compact = MediaQuery.sizeOf(context).width < 720;
    final pad = compact ? 16.0 : 32.0;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/arca/paseo')),
        title: Text(l10n.pwNew),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: FutureBuilder<WalkStartInfo>(
              future: _info,
              builder: (context, snap) {
                final info = snap.data;
                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(pad, 8, pad, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const HgssNotice(key: ValueKey('pw-hgss-only')),
                            PaseoLabel(l10n.pwSave),
                            _saveCard(context, info),
                            if (snap.hasError)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  l10n.pwLoadFailed('${snap.error}'),
                                  key: const ValueKey('pw-load-error'),
                                  style: TextStyle(color: context.colors.error),
                                ),
                              ),
                            if (info != null) ...[
                              PaseoLabel(l10n.pwPokemon),
                              _pokemonCard(context, info),
                              PaseoLabel(l10n.pwRoute),
                              _routes(context, info),
                            ] else if (snap.connectionState == ConnectionState.waiting && _info != null)
                              const Padding(
                                padding: EdgeInsets.all(32),
                                child: Center(child: CircularProgressIndicator()),
                              ),
                            const SizedBox(height: 12),
                            Text(l10n.pwSetupNote, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
                          ],
                        ),
                      ),
                    ),
                    // Barra fija: el botón de empezar siempre a la vista, aunque la lista de rutas sea larga.
                    Container(
                      padding: EdgeInsets.fromLTRB(pad, 10, pad, 12),
                      decoration: BoxDecoration(
                        color: context.tokens.base,
                        border: Border(top: BorderSide(color: context.tokens.hairline)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_denied) _Denied(onRetry: () => _start(info!)),
                          if (_error != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                _error!,
                                key: const ValueKey('pw-start-error'),
                                style: TextStyle(color: context.colors.error),
                              ),
                            ),
                          FilledButton(
                            key: const ValueKey('pw-start'),
                            onPressed: info == null || _pick == null || _course == null || _busy || info.readOnly
                                ? null
                                : () => _start(info),
                            child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(l10n.pwStart)),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _saveCard(BuildContext context, WalkStartInfo? info) {
    final l10n = context.l10n;
    final slot = _slot, snap = _snapshot;
    if (slot == null || snap == null) {
      return PaseoCard(child: Text(l10n.pwNoHgss, style: context.text.bodyMedium));
    }
    final title = '${_gameName(slot.versionId)} · ${slot.trainerName} (${slot.displayTid})';
    return PaseoCard(
      key: const ValueKey('pw-save-card'),
      onTap: _pickSave,
      child: Row(
        children: [
          _GameBadge(versionId: slot.versionId),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
                const SizedBox(height: 2),
                Text(
                  [
                    l10n.pwCopyOf(formatDate(context, snap.importedAt)),
                    if (info != null) l10n.pwWattsSaved(formatMoney(context, info.watts)),
                  ].join(' · '),
                  style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
                ),
              ],
            ),
          ),
          TextButton(key: const ValueKey('pw-other-copy'), onPressed: _pickCopy, child: Text(l10n.pwChangeCopy)),
        ],
      ),
    );
  }

  Widget _pokemonCard(BuildContext context, WalkStartInfo info) {
    final l10n = context.l10n;
    final cand = info.candidates.where((c) => c.ref == _pick).firstOrNull;
    if (cand == null) return PaseoCard(onTap: () => _pickPokemon(info), child: Text(l10n.pwChoosePokemon));
    final pk = cand.pk;
    final place = cand.ref.isParty ? l10n.dexInParty('${cand.ref.slot + 1}') : l10n.dexInBox('${cand.ref.box + 1}', '${cand.ref.slot + 1}');
    return PaseoCard(
      key: const ValueKey('pw-pokemon-card'),
      selected: true,
      onTap: () => _pickPokemon(info),
      child: Row(
        children: [
          SpeciesAvatar(species: pk.species, size: 46, game: GameVersion.heartGoldSoulSilver, female: pk.gender == 1, shiny: pk.isShiny),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${pk.isNicknamed ? pk.nickname : speciesName(context, pk.species)} · ${l10n.pwLevel(pk.level)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  place,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall!.copyWith(color: context.tokens.muted),
                ),
              ],
            ),
          ),
          Icon(Icons.unfold_more_rounded, color: context.tokens.muted),
        ],
      ),
    );
  }

  Widget _routes(BuildContext context, WalkStartInfo info) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth - 8) / 2;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final course in WalkerCourses.all.where((c) => !c.unlock.isEvent || info.courses.any((x) => x.id == c.id)))
              SizedBox(
                width: w,
                child: _RouteTile(
                  course: course,
                  unlocked: info.courses.any((x) => x.id == course.id),
                  selected: _course == course.id,
                  label: _unlockLabel(l10n, course),
                  onTap: () => setState(() => _course = course.id),
                ),
              ),
          ],
        );
      },
    );
  }

  String _unlockLabel(dynamic l10n, WalkerCourse c) {
    final w = formatMoney(context, c.watts);
    if (c.unlock.isEvent) return l10n.pwRouteEvent as String;
    if (c.watts == 0) return l10n.pwRouteFree as String;
    return (c.needsNationalDex ? l10n.pwRouteWattsDex(w) : l10n.pwRouteWatts(w)) as String;
  }
}

/// «HeartGold», «SoulSilver» o, si la partida no dice cuál es, los dos.
String _gameName(int? versionId) => switch (versionId) {
  7 => 'HeartGold',
  8 => 'SoulSilver',
  _ => 'HeartGold / SoulSilver',
};

class _RouteTile extends StatelessWidget {
  const _RouteTile({required this.course, required this.unlocked, required this.selected, required this.label, required this.onTap});
  final WalkerCourse course;
  final bool unlocked;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Opacity(
      opacity: unlocked ? 1 : 0.5,
      child: Material(
        color: t.sunken,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: selected ? BorderSide(color: context.colors.tertiary, width: 2) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('pw-route-${course.id}'),
          onTap: unlocked ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        courseName(context, course),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.labelLarge!.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    if (!unlocked) Icon(Icons.lock_outline_rounded, size: 14, color: t.muted),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall!.copyWith(color: t.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GameBadge extends StatelessWidget {
  const _GameBadge({required this.versionId});
  final int? versionId;

  @override
  Widget build(BuildContext context) {
    final ss = versionId == 8;
    return Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(11),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: const [0.55, 0.55],
          colors: ss ? const [Color(0xFF9AA7C0), Color(0xFFB9C3D6)] : const [Color(0xFFD9A441), Color(0xFFC08A2E)],
        ),
      ),
      child: Text(
        ss ? 'SS' : 'HG',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
      ),
    );
  }
}

class _Denied extends StatelessWidget {
  const _Denied({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        key: const ValueKey('pw-denied'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: context.colors.errorContainer.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.pwPermDenied, style: context.text.bodyMedium),
            const SizedBox(height: 8),
            OutlinedButton(key: const ValueKey('pw-retry'), onPressed: onRetry, child: Text(l10n.pwRetry)),
          ],
        ),
      ),
    );
  }
}

/// Lista de Pokémon de la copia (equipo y cajas) con búsqueda.
class _PokemonPicker extends StatefulWidget {
  const _PokemonPicker({required this.info, required this.selected, required this.busy, required this.title});
  final WalkStartInfo info;
  final SlotRef? selected;
  final Set<int> busy;
  final String title;

  @override
  State<_PokemonPicker> createState() => _PokemonPickerState();
}

class _PokemonPickerState extends State<_PokemonPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final q = _q.trim().toLowerCase();
    final list = [
      for (final c in widget.info.candidates)
        if (q.isEmpty ||
            speciesName(context, c.pk.species).toLowerCase().contains(q) ||
            (c.pk.isNicknamed && c.pk.nickname.toLowerCase().contains(q)))
          c,
    ];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              key: const ValueKey('pw-search'),
              onChanged: (v) => setState(() => _q = v),
              decoration: InputDecoration(
                hintText: l10n.pwSearchPokemon,
                prefixIcon: const Icon(Icons.search_rounded),
                isDense: true,
                filled: true,
                fillColor: context.tokens.sunken,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, i) {
                final c = list[i];
                final busy = widget.busy.contains(c.pk.pid);
                final place = c.ref.isParty ? l10n.dexInParty('${c.ref.slot + 1}') : l10n.dexInBox('${c.ref.box + 1}', '${c.ref.slot + 1}');
                return ListTile(
                  key: ValueKey('pw-pick-${c.ref.box}-${c.ref.slot}'),
                  enabled: !busy,
                  selected: c.ref == widget.selected,
                  leading: SpeciesAvatar(
                    species: c.pk.species,
                    size: 38,
                    game: GameVersion.heartGoldSoulSilver,
                    female: c.pk.gender == 1,
                    shiny: c.pk.isShiny,
                  ),
                  title: Text(
                    '${c.pk.isNicknamed ? c.pk.nickname : speciesName(context, c.pk.species)} · ${l10n.pwLevel(c.pk.level)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(busy ? l10n.pwWalkerBusy : place, maxLines: 1, overflow: TextOverflow.ellipsis),
                  onTap: busy ? null : () => Navigator.pop(context, c.ref),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
