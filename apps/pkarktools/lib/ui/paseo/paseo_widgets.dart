import 'package:flutter/material.dart';
import 'package:pkcore/pkcore.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../common/game_icons.dart';
import '../common/species_avatar.dart';

/// Colores de la pantalla LCD del Pokéwalker (iguales en tema claro y oscuro: es un «aparato»).
const kLcdBg = Color(0xFFC9D6A3);
const kLcdInk = Color(0xFF2E3A1C);
const kLcdBorder = Color(0xFF3A4258);
const kLcdScene = Color(0xFFB0C482);

const kBushDark = Color(0xFF2B5E3A);
const kBushLight = Color(0xFF3F8F55);
const kBushHit = Color(0xFFF3C24F);

/// Etiqueta de sección en mayúsculas (dorada), como en la maqueta.
class PaseoLabel extends StatelessWidget {
  const PaseoLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 6),
    child: Text(
      text.toUpperCase(),
      style: context.text.labelSmall!.copyWith(color: context.tokens.shiny, fontWeight: FontWeight.w800, letterSpacing: 1),
    ),
  );
}

/// Aviso fijo al entrar: solo vale para partidas de HeartGold y SoulSilver.
class HgssNotice extends StatelessWidget {
  const HgssNotice({super.key});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: context.tokens.glow,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: context.tokens.shiny.withValues(alpha: 0.5)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, size: 20, color: context.tokens.shiny),
        const SizedBox(width: 10),
        Expanded(
          child: Text(context.l10n.pwHgssOnly, style: context.text.bodyMedium!.copyWith(fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );
}

/// Tarjeta del Paseo.
class PaseoCard extends StatelessWidget {
  const PaseoCard({super.key, required this.child, this.selected = false, this.onTap, this.padding = const EdgeInsets.all(12)});
  final Widget child;
  final bool selected;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: t.raised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: selected ? BorderSide(color: t.shiny, width: 2) : BorderSide(color: t.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Marco LCD verde con borde gris, la «pantalla» del paseo.
class LcdPanel extends StatelessWidget {
  const LcdPanel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: kLcdBg,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: kLcdBorder, width: 6),
    ),
    padding: const EdgeInsets.all(12),
    child: DefaultTextStyle.merge(
      style: const TextStyle(color: kLcdInk, fontFamily: AppTheme.body, fontWeight: FontWeight.w700),
      child: child,
    ),
  );
}

/// Escena del paseo: el Pokémon avanza sobre la hierba (salta suavemente; sin animación si el sistema la reduce).
class WalkScene extends StatefulWidget {
  const WalkScene({super.key, required this.species, this.female = false, this.height = 112});
  final int species;
  final bool female;
  final double height;

  @override
  State<WalkScene> createState() => _WalkSceneState();
}

class _WalkSceneState extends State<WalkScene> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: Container(
      height: widget.height,
      color: kLcdScene,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _ScanLines())),
          Positioned(
            left: 0,
            right: 0,
            bottom: 10,
            child: Center(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, child) =>
                    Transform.translate(offset: Offset(0, -6 * Curves.easeInOut.transform(_c.value)), child: child),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(color: kLcdInk, borderRadius: BorderRadius.circular(14)),
                  child: SpeciesAvatar(species: widget.species, size: 48, female: widget.female, game: GameVersion.heartGoldSoulSilver),
                ),
              ),
            ),
          ),
          Positioned(left: 0, right: 0, bottom: 0, child: Container(height: 12, color: kLcdInk.withValues(alpha: 0.45))),
        ],
      ),
    ),
  );
}

class _ScanLines extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = kLcdInk.withValues(alpha: 0.07)
      ..strokeWidth = 2;
    for (var y = 0.0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(_ScanLines old) => false;
}

/// Una mata de hierba para el Pokéradar y la búsqueda de objetos.
class Bush extends StatelessWidget {
  const Bush({super.key, required this.onTap, this.label, this.state = BushState.idle, this.semantics});
  final VoidCallback? onTap;
  final String? label;
  final BushState state;
  final String? semantics;

  @override
  Widget build(BuildContext context) {
    final hit = state == BushState.hit;
    final empty = state == BushState.empty;
    return Semantics(
      button: true,
      label: semantics,
      child: GestureDetector(
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: RadialGradient(
                center: const Alignment(0, 0.2),
                colors: hit
                    ? const [kBushHit, Color(0xFFB8862A)]
                    : empty
                    ? [kBushDark.withValues(alpha: 0.55), kBushDark.withValues(alpha: 0.35)]
                    : const [kBushLight, kBushDark],
              ),
              boxShadow: hit ? [BoxShadow(color: kBushHit.withValues(alpha: 0.4), spreadRadius: 3)] : null,
            ),
            alignment: Alignment.center,
            child: FittedBox(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  label ?? '',
                  style: TextStyle(
                    color: hit ? const Color(0xFF1B1F31) : const Color(0xFFD8F2DE),
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum BushState { idle, hit, empty }

/// Cifra grande con su etiqueta (EXP, Capturas, Objetos).
class PaseoStat extends StatelessWidget {
  const PaseoStat({super.key, required this.value, required this.label, this.valueKey});
  final String value;
  final String label;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
    decoration: BoxDecoration(
      color: context.tokens.raised,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: context.tokens.hairline),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            key: valueKey,
            style: context.text.titleMedium!.copyWith(fontWeight: FontWeight.w800, fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.labelSmall!.copyWith(color: context.tokens.muted),
        ),
      ],
    ),
  );
}

/// Objeto con su icono (lista de objetos del paseo).
class ItemChip extends StatelessWidget {
  const ItemChip({super.key, required this.item, this.count = 1});
  final int item;
  final int count;

  @override
  Widget build(BuildContext context) {
    final name = GameStrings.item(item, 4, context.isSpanish ? DataLanguage.es : DataLanguage.en);
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 4, 10, 4),
      decoration: BoxDecoration(color: context.tokens.sunken, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ItemIcon(item: item, generation: 4, size: 22),
          const SizedBox(width: 4),
          Flexible(
            child: Text(count > 1 ? '$name ×$count' : name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.labelMedium),
          ),
        ],
      ),
    );
  }
}

/// Nombre del bolsillo de HGSS.
String pouchName(AppLocalizations l10n, String type) => switch (type) {
  'Items' => l10n.pouchItems,
  'KeyItems' => l10n.pouchKey,
  'Balls' => l10n.pouchBalls,
  'TMHMs' => l10n.pouchTms,
  'Berries' => l10n.pouchBerries,
  'Medicine' => l10n.pouchMedicine,
  'BattleItems' => l10n.pouchBattle,
  'MailItems' => l10n.pouchMail,
  _ => type,
};

/// Nombre de un objeto de Gen 4 en el idioma de la interfaz.
String itemName(BuildContext context, int item) => GameStrings.item(item, 4, context.isSpanish ? DataLanguage.es : DataLanguage.en);

/// Nombre de una ruta en el idioma de la interfaz.
String courseName(BuildContext context, WalkerCourse c) => c.name(context.isSpanish);

/// Texto de un problema al entregar un paseo.
String problemText(BuildContext context, WalkProblemInfo p, {int captures = 0}) {
  final l10n = context.l10n;
  return switch (p.problem) {
    WalkProblem.notHgss => l10n.pwProblemNotHgss,
    WalkProblem.readOnly => l10n.pwProblemReadOnly,
    WalkProblem.otherTrainer => l10n.pwProblemOtherTrainer,
    WalkProblem.walkerMissing => l10n.pwProblemWalkerMissing,
    WalkProblem.noBoxSpace => l10n.pwProblemNoBoxSpace,
    WalkProblem.noPouch => l10n.pwProblemNoPouch(itemName(context, p.item ?? 0)),
    WalkProblem.pouchFull => l10n.pwProblemPouchFull(itemName(context, p.item ?? 0), pouchName(l10n, p.pouch ?? '')),
    WalkProblem.alreadyReturned => l10n.pwProblemAlreadyReturned,
  };
}
