import 'package:flutter/material.dart';
import 'package:pkcore/pkcore.dart';

import '../../theme/app_theme.dart';
import '../common/format.dart';
import '../editor/pickers.dart' show GameTextX;

/// La habilidad al megaevolucionar en una línea corta: «Intimidación → Piel
/// Celeste (Mega)». [baseAbility] es el id de la habilidad normal (puede ir
/// vacío); [mega] la Mega. Sin Mega devuelve solo la habilidad normal.
String abilityWithMega(BuildContext context, String baseAbility, ChampionsSpecies? mega) {
  final lang = context.dataLang;
  final l10n = context.l10n;
  final megaAb = ChampionsDex.megaAbilityId(mega);
  final base = baseAbility.isEmpty ? '' : ChampionsDex.abilityName(baseAbility, lang);
  if (megaAb.isEmpty) return base;
  final to = ChampionsDex.abilityName(megaAb, lang);
  return base.isEmpty ? l10n.compAbilityMegaOnly(to) : l10n.compAbilityToMega(base, to);
}

/// Bajo la habilidad de un editor: «✦ Al megaevolucionar: …» con la
/// descripción de la habilidad de la Mega. No pinta nada si [mega] es null.
class MegaAbilityNote extends StatelessWidget {
  const MegaAbilityNote({super.key, required this.mega, this.top = 4});
  final ChampionsSpecies? mega;
  final double top;

  @override
  Widget build(BuildContext context) {
    final id = ChampionsDex.megaAbilityId(mega);
    if (id.isEmpty) return const SizedBox.shrink();
    final lang = context.dataLang;
    final desc = ChampionsDex.abilityDesc(id, lang);
    final style = context.text.bodySmall!.copyWith(color: context.tokens.muted);
    return Padding(
      padding: EdgeInsets.only(top: top, left: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.compMegaAbility(ChampionsDex.abilityName(id, lang)),
            key: const ValueKey('mega-ability'),
            style: style.copyWith(fontWeight: FontWeight.w700),
          ),
          if (desc.isNotEmpty) Text(desc, key: const ValueKey('mega-ability-desc'), style: style),
        ],
      ),
    );
  }
}
