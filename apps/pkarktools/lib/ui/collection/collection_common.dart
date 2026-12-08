import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pkcore/pkcore.dart';

import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/species_avatar.dart';

/// Página de la sección «Tu colección» (2.7): barra con volver, título, subtítulo y contenido.
class ColPage extends StatelessWidget {
  const ColPage({super.key, required this.title, this.subtitle, required this.children, this.back = '/arca/coleccion', this.bottom, this.actions});
  final String title;
  final String? subtitle;
  final List<Widget> children;
  final String back;
  final Widget? bottom;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 720;
    final pad = compact ? 16.0 : 32.0;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          key: const ValueKey('col-back'),
          onPressed: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go(back),
        ),
        actions: actions,
      ),
      bottomNavigationBar: bottom,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: EdgeInsets.fromLTRB(pad, compact ? 8 : 24, pad, 32),
              children: [
                Text(title, style: compact ? context.text.displaySmall : context.text.displayMedium),
                if (subtitle != null) ...[
                  const SizedBox(height: 6),
                  Text(subtitle!, style: context.text.bodyLarge!.copyWith(color: context.tokens.muted)),
                ],
                const SizedBox(height: 16),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Etiqueta de sección en dorado, como en las demás pantallas.
class ColLabel extends StatelessWidget {
  const ColLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 14, 0, 8),
        child: Text(text.toUpperCase(),
            style: context.text.labelMedium!.copyWith(color: context.tokens.shiny, fontWeight: FontWeight.w800, letterSpacing: 1)),
      );
}

/// Tarjeta con contenido.
class ColCard extends StatelessWidget {
  const ColCard({super.key, required this.child, this.onTap, this.selected = false, this.padding = const EdgeInsets.all(12)});
  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: t.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? t.shiny : t.hairline, width: selected ? 2 : 1),
        ),
        child: InkWell(borderRadius: BorderRadius.circular(16), onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

/// Un Pokémon en una cuadrícula de caja: sprite real, con marca si está elegido.
class MonCell extends StatelessWidget {
  const MonCell({super.key, required this.pk, required this.game, this.selected = false, this.onTap, this.onLongPress, this.dim = false});
  final Pkm? pk;
  final GameVersion? game;
  final bool selected, dim;
  final VoidCallback? onTap, onLongPress;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final p = pk;
    return AspectRatio(
      aspectRatio: 1,
      child: Material(
        color: p == null ? Colors.transparent : t.sunken,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: p == null ? BorderSide(color: t.hairline) : (selected ? BorderSide(color: t.shiny, width: 2) : BorderSide.none),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: p == null ? null : onTap,
          onLongPress: p == null ? null : onLongPress,
          child: p == null
              ? const SizedBox.expand()
              : Opacity(
                  opacity: dim ? 0.4 : 1,
                  child: LayoutBuilder(
                    builder: (context, c) => Stack(alignment: Alignment.center, children: [
                      SpeciesAvatar(
                        species: p.species,
                        form: p.form,
                        game: game ?? p.dataGame,
                        shiny: p.isShiny,
                        egg: p.isEgg,
                        female: p.gender == 1,
                        size: c.maxWidth - 6,
                        shinyBadge: false,
                      ),
                      if (p.isShiny)
                        Positioned(top: 2, right: 2, child: Icon(Icons.star_rounded, size: 12, color: t.shiny)),
                      if (selected)
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(color: t.shiny, shape: BoxShape.circle),
                            child: const Icon(Icons.check_rounded, size: 12, color: Color(0xFF1B1F31)),
                          ),
                        ),
                    ]),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Cuadrícula de [cells] (6 columnas).
class MonGrid extends StatelessWidget {
  const MonGrid({super.key, required this.cells, this.columns = 6});
  final List<Widget> cells;
  final int columns;

  @override
  Widget build(BuildContext context) => GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: columns,
        mainAxisSpacing: 5,
        crossAxisSpacing: 5,
        children: cells,
      );
}

/// Nota con icono (avisos y explicaciones).
class ColNote extends StatelessWidget {
  const ColNote(this.text, {super.key, this.icon = Icons.info_outline_rounded, this.error = false});
  final String text;
  final IconData icon;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final c = error ? context.colors.error : context.tokens.muted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 18, color: c),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: context.text.bodySmall!.copyWith(color: c))),
      ]),
    );
  }
}

/// Nombre del Pokémon para mostrar: mote o especie.
String monName(BuildContext context, Pkm pk, GameVersion? game) {
  if (pk.isNicknamed && pk.nickname.isNotEmpty) return pk.nickname;
  return pokemonName(context, pk.species, pk.form, game ?? pk.dataGame);
}
