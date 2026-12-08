import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pkcore/pkcore.dart';

import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/game_icons.dart';
import '../common/species_avatar.dart';
import '../editor/pickers.dart' show GameTextX;
import 'legalize_text.dart';

/// En las pruebas se pone a `false` para no lanzar isolates (la búsqueda corre en el mismo hilo).
bool legalizeInIsolate = true;

/// Lo que el usuario aceptó al legalizar: el Pokémon final y la nota del snapshot.
class LegalizedChoice {
  const LegalizedChoice(this.pk, this.note);
  final Pkm pk;
  final String note;
}

typedef _Job = (Pkm, GameVersion, int?, DataLanguage);

LegalizeResult _job(_Job a) => Legalizer.legalize(
  a.$1.clone(),
  a.$2,
  versionId: a.$3,
  lang: a.$4,
  force: true,
);

/// Busca el encuentro real (en otro hilo cuando se puede: con variocolor en Gen 3–4 puede tardar).
Future<LegalizeResult> runLegalize(
  Pkm pk,
  GameVersion game,
  int? versionId,
  DataLanguage lang,
) {
  final job = (pk.clone()..dataGame = game, game, versionId, lang);
  if (!legalizeInIsolate) return Future(() => _job(job));
  return compute(_job, job);
}

/// «Legalizar»: busca un encuentro real del juego y muestra el antes y el después (lo que se mantiene,
/// lo que cambia y el resultado del validador). Si hay que sacrificar algo que eligió el usuario,
/// no lo cambia en silencio: explica por qué y ofrece alternativas ya comprobadas.
class LegalizeScreen extends StatefulWidget {
  const LegalizeScreen({
    super.key,
    required this.game,
    required this.pk,
    this.versionId,
  });
  final GameVersion game;
  final Pkm pk;
  final int? versionId;

  /// Abre la pantalla (navegador raíz) y devuelve lo aceptado, o null si se deja como está.
  static Future<LegalizedChoice?> open(
    BuildContext context, {
    required GameVersion game,
    required Pkm pk,
    int? versionId,
  }) => Navigator.of(context, rootNavigator: true).push<LegalizedChoice>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => LegalizeScreen(game: game, pk: pk, versionId: versionId),
    ),
  );

  @override
  State<LegalizeScreen> createState() => _LegalizeScreenState();
}

class _LegalizeScreenState extends State<LegalizeScreen> {
  LegalizeResult? _result;
  Object? _error;
  LzAlternative? _picked;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    try {
      final r = await runLegalize(
        widget.pk,
        widget.game,
        widget.versionId,
        context.dataLang,
      );
      if (mounted) setState(() => _result = r);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  String get _speciesName =>
      pokemonName(context, widget.pk.species, widget.pk.form, widget.game);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = _result;
    final Widget body;
    if (_error != null) {
      body = _Message(icon: Icons.error_outline_rounded, text: '$_error');
    } else if (r == null) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 18),
            Text(
              l10n.lzWorking(gameTitle(context, widget.game, widget.versionId)),
              style: context.text.bodyMedium!.copyWith(
                color: context.tokens.muted,
              ),
            ),
          ],
        ),
      );
    } else if (_picked != null) {
      final a = _picked!;
      body = _ResultView(
        key: const ValueKey('legalize-preview'),
        game: widget.game,
        original: widget.pk,
        result: a.pokemon,
        changes: a.changes,
        kept: Legalizer.keptTraits(
          widget.pk,
          a.pokemon,
          widget.game,
          sacrificed: a.sacrificed,
        ),
        sacrificed: a.sacrificed,
        onBack: () => setState(() => _picked = null),
        onApply: () => _apply(a.pokemon, a.changes),
      );
    } else if (r.alreadyLegal) {
      body = _Message(
        icon: Icons.verified_rounded,
        text: l10n.lzAlready,
        color: const Color(0xFF52C98A),
      );
    } else if (r.ok) {
      body = _ResultView(
        key: const ValueKey('legalize-result'),
        game: widget.game,
        original: widget.pk,
        result: r.pokemon!,
        changes: r.changes,
        kept: r.kept,
        onApply: () => _apply(r.pokemon!, r.changes),
      );
    } else {
      body = _CantView(
        game: widget.game,
        original: widget.pk,
        versionId: widget.versionId,
        result: r,
        onPick: (a) => setState(() => _picked = a),
        onLeave: () => Navigator.of(context).pop(),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.lzTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(top: false, child: body),
    );
  }

  void _apply(Pkm pk, List<LzChange> changes) {
    final l10n = context.l10n;
    final lines = [
      l10n.lzNoteSaved(_speciesName),
      for (final c in changes.take(5))
        if (c.field != LzField.pid && c.field != LzField.date)
          '${lzFieldLabel(l10n, c.field)}: ${c.before} → ${c.after}',
    ];
    Navigator.of(context).pop(LegalizedChoice(pk, lines.join('\n')));
  }
}

// =================================================================== resultado (antes y después)

class _ResultView extends StatelessWidget {
  const _ResultView({
    super.key,
    required this.game,
    required this.original,
    required this.result,
    required this.changes,
    required this.kept,
    required this.onApply,
    this.sacrificed = const {},
    this.onBack,
  });
  final GameVersion game;
  final Pkm original, result;
  final List<LzChange> changes;
  final Set<LzTrait> kept, sacrificed;
  final VoidCallback onApply;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final valid = !Legality.check(
      result,
      game,
    ).any((i) => i.severity == LegalitySeverity.warning);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        if (onBack != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const ValueKey('legalize-back'),
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: Text(l10n.lzBack),
            ),
          ),
        _PokemonHeader(pk: result, game: game),
        const SizedBox(height: 18),
        _SectionLabel(l10n.lzKept),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final t in LzTrait.values)
              if (kept.contains(t) && lzTraitShown(t, result))
                _KeptChip(trait: t, pk: result, game: game),
          ],
        ),
        const SizedBox(height: 18),
        _SectionLabel(l10n.lzChanges),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: tokens.raised,
            borderRadius: BorderRadius.circular(16),
          ),
          child: changes.isEmpty
              ? Text(
                  l10n.lzNoDifferences,
                  style: context.text.bodyMedium!.copyWith(color: tokens.muted),
                )
              : Column(
                  children: [
                    for (final c in changes)
                      _ChangeRow(
                        change: c,
                        original: original,
                        result: result,
                        game: game,
                        kept: kept,
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: tokens.raised,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(
                valid ? Icons.check_circle_rounded : Icons.error_rounded,
                size: 20,
                color: valid ? _ok : warnRed,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  sacrificed.isEmpty ? l10n.lzValid : l10n.lzValidAlt,
                  key: const ValueKey('legalize-valid'),
                  style: context.text.titleSmall!.copyWith(
                    color: valid ? _ok : warnRed,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FilledButton(
          key: const ValueKey('legalize-apply'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: valid ? onApply : null,
          child: Text(l10n.lzApply),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.lzApplyHint,
          textAlign: TextAlign.center,
          style: context.text.bodySmall!.copyWith(color: tokens.muted),
        ),
      ],
    );
  }
}

const _ok = Color(0xFF52C98A);
const warnRed = Color(0xFFEF6B6B);

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: context.text.labelMedium!.copyWith(
      color: context.colors.primary,
      fontWeight: FontWeight.w800,
      letterSpacing: 1,
    ),
  );
}

/// Sprite, nombre y nivel del Pokémon, con su Poké Ball y su objeto.
class _PokemonHeader extends StatelessWidget {
  const _PokemonHeader({required this.pk, required this.game});
  final Pkm pk;
  final GameVersion game;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final name = pokemonName(context, pk.species, pk.form, game);
    final nick = pk.isNicknamed ? pk.nickname : null;
    final gen = pk.format.generation;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tokens.raised,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          SpeciesAvatar(
            species: pk.species,
            form: pk.form,
            game: game,
            female: pk.gender == 1,
            shiny: pk.isShiny,
            egg: false,
            size: 52,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${nick ?? name}${pk.isShiny ? ' ★' : ''}',
                  style: context.text.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  [if (nick != null) name, l10n.level(pk.level)].join(' · '),
                  style: context.text.bodySmall!.copyWith(color: tokens.muted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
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
      ),
    );
  }
}

/// «Se mantiene»: una etiqueta por cosa que el usuario eligió y sigue igual.
class _KeptChip extends StatelessWidget {
  const _KeptChip({required this.trait, required this.pk, required this.game});
  final LzTrait trait;
  final Pkm pk;
  final GameVersion game;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    Widget? lead;
    var label = lzTraitLabel(l10n, trait);
    switch (trait) {
      case LzTrait.shiny:
        label = '$label ★';
      case LzTrait.item:
        lead = ItemIcon(
          item: pk.heldItem,
          generation: pk.format.generation,
          size: 18,
        );
      case LzTrait.species:
        lead = SpeciesAvatar(
          species: pk.species,
          form: pk.form,
          game: game,
          size: 18,
          shinyBadge: false,
        );
      default:
    }
    return Container(
      key: ValueKey('kept-${trait.name}'),
      padding: EdgeInsets.fromLTRB(lead == null ? 12 : 8, 5, 12, 5),
      decoration: BoxDecoration(
        color: tokens.sunken,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (lead != null) ...[lead, const SizedBox(width: 6)],
          Text(label, style: context.text.labelMedium),
        ],
      ),
    );
  }
}

/// Una fila de «Cambia»: etiqueta y «antes → después» (el antes tachado, el después en verde).
class _ChangeRow extends StatelessWidget {
  const _ChangeRow({
    required this.change,
    required this.original,
    required this.result,
    required this.game,
    required this.kept,
  });
  final LzChange change;
  final Pkm original, result;
  final GameVersion game;
  final Set<LzTrait> kept;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final c = change;
    final old = context.text.bodyMedium!.copyWith(
      color: tokens.muted,
      decoration: TextDecoration.lineThrough,
    );
    final neu = context.text.bodyMedium!.copyWith(
      color: _ok,
      fontWeight: FontWeight.w800,
    );
    Widget value;
    switch (c.field) {
      case LzField.pid:
        value = Text(lzPidText(l10n, kept), style: neu);
      case LzField.ball:
        value = Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          runSpacing: 4,
          children: [
            BallIcon(ball: original.ball, size: 20),
            Text(c.before, style: old),
            const Text('→'),
            BallIcon(ball: result.ball, size: 20),
            Text(c.after, style: neu),
          ],
        );
      case LzField.item:
        value = Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          runSpacing: 4,
          children: [
            if (original.heldItem != 0)
              ItemIcon(
                item: original.heldItem,
                generation: original.format.generation,
                size: 20,
              ),
            Text(c.before, style: old),
            const Text('→'),
            if (result.heldItem != 0)
              ItemIcon(
                item: result.heldItem,
                generation: result.format.generation,
                size: 20,
              ),
            Text(c.after, style: neu),
          ],
        );
      case LzField.relearn:
        value = Text(l10n.lzRelearnAdjusted, style: neu);
      default:
        value = Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          runSpacing: 2,
          children: [
            Text(c.before.isEmpty ? '—' : c.before, style: old),
            const Text('→'),
            Text(c.after.isEmpty ? '—' : c.after, style: neu),
          ],
        );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              lzFieldLabel(l10n, c.field),
              style: context.text.labelMedium!.copyWith(color: tokens.muted),
            ),
          ),
          Expanded(child: value),
        ],
      ),
    );
  }
}

// =================================================================== cuando no se puede

class _CantView extends StatelessWidget {
  const _CantView({
    required this.game,
    required this.original,
    required this.versionId,
    required this.result,
    required this.onPick,
    required this.onLeave,
  });
  final GameVersion game;
  final Pkm original;
  final int? versionId;
  final LegalizeResult result;
  final ValueChanged<LzAlternative> onPick;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        _PokemonHeader(pk: original, game: game),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: tokens.raised,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: warnRed.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.lzCantTitle,
                key: const ValueKey('legalize-cant'),
                style: context.text.titleSmall!.copyWith(color: warnRed),
              ),
              const SizedBox(height: 6),
              Text(
                lzWhy(
                  context,
                  result.blocks,
                  result.blockedMoves,
                  pokemonName(context, original.species, original.form, game),
                  game,
                  versionId,
                ),
                style: context.text.bodySmall!.copyWith(
                  color: tokens.muted,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _SectionLabel(l10n.lzOptions),
        const SizedBox(height: 8),
        for (var i = 0; i < result.alternatives.length; i++)
          _AltTile(
            key: ValueKey('legalize-alt-$i'),
            alt: result.alternatives[i],
            original: original,
            game: game,
            onTap: () => onPick(result.alternatives[i]),
          ),
        _OptionTile(
          key: const ValueKey('legalize-keep'),
          leading: Icon(Icons.block_rounded, color: tokens.muted),
          title: l10n.lzKeepAsIs,
          subtitle: l10n.lzKeepAsIsDesc,
          onTap: onLeave,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.lzNever,
          style: context.text.bodySmall!.copyWith(color: tokens.muted),
        ),
      ],
    );
  }
}

class _AltTile extends StatelessWidget {
  const _AltTile({
    super.key,
    required this.alt,
    required this.original,
    required this.game,
    required this.onTap,
  });
  final LzAlternative alt;
  final Pkm original;
  final GameVersion game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pk = alt.pokemon;
    final Widget lead;
    if (alt.sacrificed.contains(LzTrait.item) && original.heldItem != 0) {
      lead = ItemIcon(
        item: original.heldItem,
        generation: original.format.generation,
        size: 30,
      );
    } else if (alt.source == LzSource.egg && alt.sacrificed.isEmpty) {
      lead = SpeciesAvatar(
        species: pk.species,
        form: pk.form,
        game: game,
        egg: true,
        size: 34,
        shinyBadge: false,
      );
    } else if (alt.sacrificed.contains(LzTrait.shiny)) {
      lead = Icon(Icons.auto_awesome_outlined, color: context.tokens.shiny);
    } else {
      lead = Icon(Icons.swap_horiz_rounded, color: context.colors.primary);
    }
    final place = pk.format.isGameBoy
        ? ''
        : EncounterTables.locationName(
            pk.version,
            alt.location,
            context.dataLang,
          );
    final subtitle = pk.format.isGameBoy
        ? l10n.lzAltSubGb
        : (alt.source == LzSource.egg
              ? l10n.lzAltSubEgg(LzDiff.eggOrigin(pk, context.dataLang))
              : l10n.lzAltSub('${alt.encounterLevel}', place));
    return _OptionTile(
      leading: lead,
      title: lzAltTitle(context, alt, original, game),
      subtitle: subtitle,
      onTap: onTap,
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    super.key,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final Widget leading;
  final String title, subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: tokens.raised,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
            child: Row(
              children: [
                SizedBox(width: 36, child: Center(child: leading)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: context.text.titleSmall),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: context.text.bodySmall!.copyWith(
                          color: tokens.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: tokens.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.color});
  final IconData icon;
  final String text;
  final Color? color;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 42, color: color ?? context.tokens.muted),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: context.text.bodyLarge,
          ),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
        ],
      ),
    ),
  );
}
