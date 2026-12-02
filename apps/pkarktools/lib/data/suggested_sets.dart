import 'package:pkcore/pkcore.dart';

import 'update/champions_meta.dart';

/// Qué pasó al aplicar un set sugerido a un [ChampionsBuild].
class SetApplyResult {
  const SetApplyResult({
    required this.applied,
    this.skippedMoves = 0,
    this.itemSkipped = false,
    this.abilitySkipped = false,
    this.spClamped = false,
  });

  /// false si el Pokémon no está permitido en la regulación: no se tocó nada.
  final bool applied;

  /// Movimientos del set que ese Pokémon no puede aprender en Champions.
  final int skippedMoves;
  final bool itemSkipped, abilitySkipped;

  /// El reparto de puntos del set pasaba de 32 por estadística o de 66 y se recortó.
  final bool spClamped;

  bool get complete => applied && skippedMoves == 0 && !itemSkipped && !abilitySkipped && !spClamped;
}

/// Aplica [s] a [b] respetando la regulación vigente: solo especies
/// permitidas, objetos y habilidades que existan (y la habilidad, de la
/// especie), movimientos que pueda aprender, y puntos con tope de 32 por
/// estadística y 66 en total. Con una piedra Mega de la especie activa su
/// Mega, y con otro objeto la desactiva. Sin reparto de puntos en el set se
/// conservan los actuales.
SetApplyResult applySuggestedSet(ChampionsBuild b, SuggestedSet s) {
  final sp = b.species;
  if (sp == null || !ChampionsDex.allowedSpecies().any((x) => x.id == sp.id)) {
    return const SetApplyResult(applied: false);
  }
  var itemSkipped = false, abilitySkipped = false;

  final nat = s.nature.isEmpty ? null : Showdown.natureId(s.nature);
  if (nat != null) b.nature = nat;

  if (s.item.isNotEmpty) {
    final item = ChampionsDex.itemByName(s.item);
    if (item == null) {
      itemSkipped = true;
    } else {
      b.item = item.id;
      b.megaId = '';
      for (final m in ChampionsDex.allowedMegas(sp)) {
        if (m.megaStone == item.id) b.megaId = m.id;
      }
    }
  }

  if (s.ability.isNotEmpty) {
    final id = ChampionsDex.toId(s.ability);
    if (sp.abilities.contains(id)) {
      b.ability = id;
    } else {
      abilitySkipped = true;
    }
  }

  var skipped = 0;
  final moves = <String>[];
  for (final name in s.moves) {
    final id = ChampionsDex.toId(name);
    if (ChampionsDex.canLearn(sp, id) && !moves.contains(id)) {
      if (moves.length < 4) moves.add(id);
    } else {
      skipped++;
    }
  }
  if (moves.isNotEmpty) b.moves = moves;

  var clamped = false;
  if (s.sp != null) {
    b.sp = s.sp!;
    clamped = b.spClamped;
  }
  return SetApplyResult(
    applied: true,
    skippedMoves: skipped,
    itemSkipped: itemSkipped,
    abilitySkipped: abilitySkipped,
    spClamped: clamped,
  );
}

/// Papel de un set, para etiquetarlo con una frase corta.
enum SetRole { scarfSweeper, trickRoomSetter, fakeOutSupport, setupSweeper, glassCannon, bulkySupport, tank, balanced }

const _setupMoves = {
  'Swords Dance',
  'Dragon Dance',
  'Nasty Plot',
  'Calm Mind',
  'Quiver Dance',
  'Bulk Up',
  'Shell Smash',
  'Belly Drum',
  'Coil',
  'Work Up',
  'Agility',
  'Tail Glow',
  'Geomancy',
  'Shift Gear',
  'Victory Dance',
  'Hone Claws',
  'Curse',
  'Autotomize',
  'Rock Polish',
  'Growth',
};
const _supportMoves = {
  'Follow Me',
  'Rage Powder',
  'Parting Shot',
  'Helping Hand',
  'Icy Wind',
  'Tailwind',
  'Wide Guard',
  'Quick Guard',
  'Spore',
  'Will-O-Wisp',
  'Thunder Wave',
  'Taunt',
  'Encore',
};
const _offNatures = {
  'Adamant',
  'Jolly',
  'Modest',
  'Timid',
  'Naive',
  'Hasty',
  'Lonely',
  'Mild',
  'Rash',
  'Naughty',
  'Brave',
  'Quiet',
};
const _defNatures = {'Bold', 'Impish', 'Calm', 'Careful', 'Relaxed', 'Sassy', 'Gentle', 'Lax'};
const _frailItems = {
  'Focus Sash',
  'Life Orb',
  'Choice Band',
  'Choice Specs',
  'Expert Belt',
  'Muscle Band',
  'Wise Glasses',
  'Weakness Policy',
};
const _bulkyItems = {
  'Sitrus Berry',
  'Leftovers',
  'Assault Vest',
  'Rocky Helmet',
  'Safety Goggles',
  'Covert Cloak',
  'Shell Bell',
  'Aguav Berry',
  'Figy Berry',
  'Wiki Berry',
  'Mago Berry',
  'Iapapa Berry',
};

/// Papel de [s] con una regla fija (mismo set → misma etiqueta), por este
/// orden: Pañuelo Elección → Espacio Raro → Sorpresa con apoyo → movimientos
/// de mejora → reparto de puntos (ofensivo al máximo y sin resistencia = cañón
/// de cristal; PS y defensas invertidos = tanque o apoyo resistente) o, sin
/// reparto, objeto, naturaleza y movimientos de estado.
SetRole classifySet(SuggestedSet s) {
  final moves = {...s.moves};
  if (s.item == 'Choice Scarf') return SetRole.scarfSweeper;
  if (moves.contains('Trick Room')) return SetRole.trickRoomSetter;
  final sp = s.sp;
  final offense = sp == null ? 0 : (sp[1] > sp[3] ? sp[1] : sp[3]);
  final bulk = sp == null ? 0 : sp[0] + sp[2] + sp[4];
  // Un ofensivo con Sorpresa y Protección (Sneasler) no es de apoyo.
  if (moves.contains('Fake Out') &&
      (moves.any(_supportMoves.contains) || !(sp == null ? _offNatures.contains(s.nature) : offense >= 28))) {
    return SetRole.fakeOutSupport;
  }
  if (moves.any(_setupMoves.contains)) return SetRole.setupSweeper;
  var status = 0;
  for (final m in s.moves) {
    final d = ChampionsDex.move(ChampionsDex.toId(m));
    if (d != null && d.category == 'Status' && m != 'Protect' && m != 'Detect') status++;
  }
  final offNature = _offNatures.contains(s.nature), defNature = _defNatures.contains(s.nature);
  if (sp != null) {
    if (offense >= 28 && bulk <= 8) return SetRole.glassCannon;
    if (bulk >= 24) return status >= 2 || offense < 12 ? SetRole.bulkySupport : SetRole.tank;
    return SetRole.balanced;
  }
  if (defNature) return status >= 2 ? SetRole.bulkySupport : SetRole.tank;
  if (_bulkyItems.contains(s.item) && !offNature) return status >= 2 ? SetRole.bulkySupport : SetRole.tank;
  if (offNature && (_frailItems.contains(s.item) || status == 0)) return SetRole.glassCannon;
  return SetRole.balanced;
}

/// Copia de lo que cambia [applySuggestedSet], para deshacer.
({String mega, String item, String ability, int nature, List<String> moves, List<int> sp}) snapshotBuild(
  ChampionsBuild b,
) => (mega: b.megaId, item: b.item, ability: b.ability, nature: b.nature, moves: [...b.moves], sp: b.sp);

void restoreBuild(
  ChampionsBuild b,
  ({String mega, String item, String ability, int nature, List<String> moves, List<int> sp}) s,
) {
  b.megaId = s.mega;
  b.item = s.item;
  b.ability = s.ability;
  b.nature = s.nature;
  b.moves = [...s.moves];
  b.sp = s.sp;
}
