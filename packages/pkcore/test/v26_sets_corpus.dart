import 'dart:convert';
import 'dart:io' as io;

/// Sets de Showdown para el legalizador (2.6): los de la regulación vigente de Competitivo
/// (`data/champions/meta.json`) y unos clásicos de cada época, con y sin EVs/objeto/variocolor.
List<String> showdownCorpus() {
  final out = <String>[..._classics];
  final f = io.File('../../data/champions/meta.json');
  if (f.existsSync()) {
    final meta = jsonDecode(f.readAsStringSync()) as Map<String, Object?>;
    final list = ((meta['sets']! as Map<String, Object?>)['list']! as List<Object?>).cast<Map<String, Object?>>();
    var n = 0;
    for (final s in list) {
      final sets = (s['sets']! as List<Object?>).cast<Map<String, Object?>>().take(2);
      for (final set in sets) {
        final b = StringBuffer('${s['species']}');
        if (set['item'] != null) b.write(' @ ${set['item']}');
        b.writeln();
        if (set['ability'] != null) b.writeln('Ability: ${set['ability']}');
        // Reparto de EVs que cambia con el índice para probar varias formas.
        b.writeln(const ['EVs: 252 Atk / 4 SpD / 252 Spe', 'EVs: 252 HP / 252 SpA / 4 Spe', 'EVs: 4 HP / 252 SpD / 252 Spe', ''][n % 4]);
        if (set['nature'] != null) b.writeln('${set['nature']} Nature');
        if (n % 5 == 4) b.writeln('Shiny: Yes');
        for (final m in set['moves']! as List<Object?>) {
          b.writeln('- $m');
        }
        out.add(b.toString().replaceAll(RegExp(r'\n\n+'), '\n'));
        n++;
      }
    }
  }
  return out;
}

const _classics = <String>[
  'Gengar @ Life Orb\nAbility: Levitate\nTimid Nature\nEVs: 252 SpA / 4 SpD / 252 Spe\n- Shadow Ball\n- Focus Blast\n- Sludge Bomb\n- Thunderbolt',
  'Garchomp @ Choice Scarf\nAbility: Rough Skin\nJolly Nature\nEVs: 252 Atk / 4 SpD / 252 Spe\n- Earthquake\n- Outrage\n- Stone Edge\n- Fire Fang',
  'Blissey @ Leftovers\nAbility: Natural Cure\nBold Nature\nEVs: 252 HP / 252 Def / 4 SpD\n- Soft-Boiled\n- Toxic\n- Seismic Toss\n- Protect',
  'Tyranitar @ Leftovers\nAbility: Sand Stream\nAdamant Nature\nEVs: 252 HP / 252 Atk / 4 SpD\n- Crunch\n- Stone Edge\n- Pursuit\n- Dragon Dance',
  'Snorlax\nAbility: Immunity\nCareful Nature\nEVs: 252 HP / 4 Atk / 252 SpD\n- Rest\n- Sleep Talk\n- Curse\n- Body Slam',
  'Charizard @ Leftovers\nAbility: Blaze\nTimid Nature\nShiny: Yes\nEVs: 252 SpA / 252 Spe\n- Flamethrower\n- Air Slash\n- Roost\n- Solar Beam',
  'Alakazam\nTimid Nature\nEVs: 252 SpA / 252 Spe\n- Psychic\n- Recover\n- Thunder Wave\n- Seismic Toss',
  'Starmie\nTimid Nature\nEVs: 252 SpA / 252 Spe\n- Surf\n- Ice Beam\n- Thunderbolt\n- Recover',
  'Gyarados @ Leftovers\nAbility: Intimidate\nAdamant Nature\nEVs: 252 Atk / 252 Spe\n- Dragon Dance\n- Waterfall\n- Earthquake\n- Bounce',
  'Pikachu @ Light Ball\nAbility: Static\nTimid Nature\nEVs: 252 SpA / 252 Spe\n- Thunderbolt\n- Surf\n- Grass Knot\n- Volt Tackle',
  'Mewtwo\nTimid Nature\n- Psychic\n- Ice Beam\n- Thunderbolt\n- Recover',
  'Dragonite @ Choice Band\nAbility: Inner Focus\nAdamant Nature\nEVs: 252 Atk / 252 Spe\n- Dragon Claw\n- Extreme Speed\n- Earthquake\n- Fire Punch',
  'Metagross @ Choice Band\nAbility: Clear Body\nAdamant Nature\nEVs: 252 Atk / 252 Spe\n- Meteor Mash\n- Earthquake\n- Explosion\n- Hammer Arm',
  'Lucario @ Life Orb\nAbility: Justified\nAdamant Nature\nEVs: 252 Atk / 252 Spe\n- Close Combat\n- Meteor Mash\n- Extreme Speed\n- Swords Dance',
  'Greninja @ Life Orb\nAbility: Protean\nTimid Nature\nEVs: 252 SpA / 252 Spe\n- Hydro Pump\n- Ice Beam\n- Gunk Shot\n- Dark Pulse',
  'Corviknight @ Leftovers\nAbility: Pressure\nImpish Nature\nEVs: 252 HP / 252 Def\n- Brave Bird\n- Roost\n- Defog\n- Body Press',
  'Dragapult @ Choice Specs\nAbility: Infiltrator\nTimid Nature\nEVs: 252 SpA / 252 Spe\n- Shadow Ball\n- Draco Meteor\n- Flamethrower\n- U-turn',
  'Gholdengo @ Choice Scarf\nAbility: Good as Gold\nTimid Nature\nEVs: 252 SpA / 252 Spe\n- Make It Rain\n- Shadow Ball\n- Focus Blast\n- Trick',
  'Kingambit @ Black Glasses\nAbility: Defiant\nAdamant Nature\nEVs: 252 HP / 252 Atk\n- Kowtow Cleave\n- Sucker Punch\n- Iron Head\n- Swords Dance',
  'Pidgeot\nAbility: Keen Eye\nJolly Nature\n- Roost\n- Hurricane\n- Heat Wave\n- U-turn',
];
