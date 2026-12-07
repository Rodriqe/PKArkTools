import 'dart:math';

import 'package:pkcore/pkcore.dart';

/// Corpus de Pokémon deliberadamente rotos para el legalizador (2.6).
///
/// Cada caso parte de un Pokémon creado por `PkmFactory` (que ya suele ser ilegal) y le añade un
/// defecto: lugar o nivel de encuentro incoherentes, Poké Ball que no existía, movimientos
/// imposibles, variocolor, naturaleza o habilidad pedidas, objeto, EVs…
class BrokenCase {
  BrokenCase(this.name, this.pk);
  final String name;
  final Pkm pk;
}

/// Especies del corpus de [game]: una muestra repartida de las que tienen plantilla en la Living Dex.
List<(int, int)> corpusSpecies(GameVersion game, int count, Random rnd) {
  final versions = LivingDexDb.versionsOf(game);
  final all = <(int, int)>{};
  for (final v in versions) {
    for (final e in LivingDexDb.forVersion(v)) {
      if (e.creatable) all.add((e.species, e.form));
    }
  }
  final list = all.toList()..sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2));
  // Especies que solo salen de un evento (el legalizador las crea con un Regalo Misterioso real).
  final events = <(int, int)>{
    for (final g in EventDb.creatableIn(game))
      if (!g.isEgg && !all.contains((g.species, g.form))) (g.species, g.form),
  }.toList()..sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2));
  events.shuffle(rnd);
  list.shuffle(rnd);
  final out = list.take(count).toList()..addAll(events.take(max(2, count ~/ 5)));
  return out;
}

/// Todos los defectos del corpus para una especie.
List<BrokenCase> brokenVariants(GameVersion game, TrainerData trainer, int species, int form, Random rnd,
    {int? versionId, int language = 2}) {
  final table = GameDataTable.forGame(game);
  final out = <BrokenCase>[];
  Pkm base(int level) {
    final pk = PkmFactory.create(game, trainer, species: species, form: form, level: level, language: language, versionId: versionId, random: rnd);
    pk.dataGame = game;
    return pk;
  }

  final f = PkFormat.forGame(game);
  final personal = table.entry(species, form);
  final abilities = personal?.abilities ?? const <int>[];

  // 1) Tal cual lo crea la fábrica.
  out.add(BrokenCase('plain', base(30)));

  // 2) Lugar y nivel de encuentro rotos + Ball inexistente.
  if (f.generation >= 3) {
    final pk = base(50);
    pk.metLocation = 1 + rnd.nextInt(30);
    pk.metLevel = 100;
    pk.ball = f.generation >= 5 ? 16 : 0;
    pk.refreshChecksum();
    out.add(BrokenCase('badorigin', pk));
  }

  // 3) Movimientos imposibles (de otra especie al azar).
  {
    final pk = base(40);
    final other = table.levelUpMoves(1 + rnd.nextInt(150), 0).map((m) => m.move).toList();
    final pool = [...other, 15, 19, 57, 70, 89, 126, 248, 337, 434, 520];
    for (var i = 0; i < 4; i++) {
      pk.setMove(i, pool[rnd.nextInt(pool.length)], context: table.context);
    }
    out.add(BrokenCase('badmoves', pk));
  }

  // 4) Variocolor + naturaleza + habilidad (si hay dos), con objeto y EVs.
  {
    final pk = base(55);
    if (f.generation >= 3) {
      pk.setShiny(true, random: rnd);
      pk.nature = rnd.nextInt(25);
      if (abilities.length > 1) pk.setAbilitySlot(abilities.length > 2 && rnd.nextBool() ? 2 : rnd.nextInt(2));
      final held = ItemTables.held(game).toList();
      if (held.isNotEmpty) pk.heldItem = held[rnd.nextInt(held.length)];
      pk.setEvs([252, 0, 0, 252, 6, 0].map((v) => f.generation >= 6 ? min(252, v) : v).toList());
      pk.setNickname('Mote${rnd.nextInt(90)}');
    } else {
      pk.setShiny(true, random: rnd);
    }
    pk.refreshPartyStats();
    pk.refreshChecksum();
    out.add(BrokenCase('shiny', pk));
  }

  // 5) Nivel 100 con movimientos que solo vienen por huevo.
  {
    final pk = base(100);
    final egg = table.eggMoves(species, form);
    for (var i = 0; i < 4 && i < egg.length; i++) {
      pk.setMove(i, egg[i], context: table.context);
    }
    if (f.generation >= 3) pk.metLevel = 5;
    out.add(BrokenCase('eggmoves', pk));
  }
  return out;
}
