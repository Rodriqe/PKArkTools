import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

import 'v27_common.dart';
import 'v28_common.dart';

/// Nuzlocke y «Dónde atrapar» (2.8).
void main() {
  final saves = v28Saves(trainerA);

  test('Nuzlocke: primer encuentro por lugar, caídos por caja y rutas sin encuentro', () {
    for (final code in ['e', 'frlg', 'pt', 'hgss', 'b2w2', 'xy', 'oras', 'usum']) {
      final (game, raw) = saves[code]!;
      expect(Nuzlocke.supports(game), isTrue, reason: code);
      final ed = SaveEditor.open(raw);
      final trainer = ed.readTrainer();
      // Tres Pokémon salvajes de rutas distintas del entrenador (el primero de Ruta X llega antes que el segundo).
      final v = LivingDexDb.versionsOf(game).first;
      final wild = [
        for (final s in EncounterTables.forVersion(v))
          if (s.kind == EncounterKind.wild && EncounterTables.hasLocationName(v, s.location)) s,
      ];
      expect(wild, isNotEmpty);
      final locs = <int>{};
      final picked = <EncounterSlot>[];
      for (final s in wild) {
        if (locs.add(s.location)) picked.add(s);
        if (picked.length == 3) break;
      }
      var box = 0, slot = 0;
      for (final s in picked) {
        final pk = PkmFactory.create(game, trainer, species: s.species, level: s.minLevel)
          ..metLocation = s.location
          ..dataGame = game;
        ed.set(SlotRef.box(box, slot++), pk);
        if (s == picked.first) {
          // Un segundo Pokémon del mismo lugar, en otra caja: el primero sigue siendo el de la caja 0.
          final second = pk.clone()..dataGame = game;
          ed.set(const SlotRef.box(2, 0), second);
        }
      }
      final rep = Nuzlocke.read(ed, game, faintedBoxes: {2});
      expect(rep.entries.map((e) => e.location).toSet(), picked.map((s) => s.location).toSet(), reason: code);
      expect(rep.entries.length, 3, reason: code);
      expect(rep.fainted, 0, reason: '$code: el segundo, en la caja de caídos, no cuenta como primer encuentro');
      expect(rep.open.every((r) => !locs.contains(r.location)), isTrue);
      final asFainted = Nuzlocke.read(ed, game, faintedBoxes: {0});
      expect(asFainted.fainted, greaterThan(0), reason: code);
      expect(rep.entries.every((e) => e.name.isNotEmpty && !e.name.contains('#')), isTrue);
    }
  });

  test('Dónde atrapar: lugares, niveles y tipos; preevolución cuando la propia no sale', () {
    final (e, _) = saves['e']!;
    final r = WhereToCatch.find(e, 263); // Zigzagoon
    expect(r.spots, isNotEmpty);
    expect(r.spots.every((s) => s.minLevel > 0 && s.maxLevel >= s.minLevel && s.name.isNotEmpty), isTrue);
    expect(r.viaEvolution, isEmpty);
    // Alguna especie evolucionada no sale sola y se captura como su preevolución.
    final via = [for (var sp = 1; sp <= 386; sp++) WhereToCatch.find(e, sp)].where((r) => r.viaEvolution.isNotEmpty);
    expect(via, isNotEmpty);
    expect(via.first.spots.every((s) => s.species == via.first.viaEvolution.first), isTrue);
    final (pt, _) = saves['pt']!;
    final eevee = WhereToCatch.find(pt, 133);
    expect(eevee.spots.any((s) => s.kind == EncounterKind.gift || s.kind == EncounterKind.static), isTrue);
    // Ningún lugar sin nombre en ningún juego soportado.
    for (final (game, _) in saves.values) {
      if (!WhereToCatch.supports(game)) continue;
      for (final sp in [1, 4, 7, 25, 133, 143]) {
        for (final s in WhereToCatch.find(game, sp).spots) {
          expect(s.name, isNot(contains('#')), reason: '$game $sp');
        }
      }
    }
  });
}
