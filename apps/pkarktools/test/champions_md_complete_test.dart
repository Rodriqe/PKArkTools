import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/data/sprites/sprites.dart';
import 'package:pkcore/pkcore.dart';

/// Cada Pokémon y Mega del formato vigente de `data/champions/champions.json`
/// debe poder elegirse y estar completo en el calculador de daño, el de
/// estadísticas y el editor de equipos (los tres eligen entre
/// `ChampionsDex.allowedSpecies()` / `allowedMegas()` y leen los mismos datos).
void main() {
  final j = jsonDecode(File('../../data/champions/champions.json').readAsStringSync()) as Map<String, Object?>;
  final allowed = (j['allowed']! as List).cast<String>();
  final megas = (j['megas']! as List).cast<String>();

  test('el JSON del repositorio es el integrado (misma regulación y listas)', () {
    final b = ChampionsData.builtin;
    expect(b.regulation.code, (j['regulation']! as Map)['code']);
    expect(b.allowedIds, allowed);
    expect(b.allowed.length, allowed.length - 1, reason: 'sin la forma vetada');
    expect(b.megaIds, megas);
  });

  // Showdown (banlist «Greninja-Bond») la veta: no existe hoy en Champions,
  // aunque la lista oficial incluya «0658-001 Greninja (Battle Bond)».
  final banned = allowed.where(ChampionsFormat.isBannedId).toList();

  test('Greninja Vínculo está vetado: no se ofrece en ningún selector', () {
    expect(banned, ['greninjabond']);
    expect(ChampionsDex.allowedSpecies().map((s) => s.id), isNot(contains('greninjabond')));
    expect(ChampionsDex.allowedSpecies().map((s) => s.id), contains('greninja'));
    expect(ChampionsFormat.isAllowed(658, 1), isFalse);
    expect(ChampionsFormat.isAllowed(658, 0), isTrue);
    // Al importarlo (Showdown, Top, partida, equipo guardado) pasa a Greninja.
    final set = Showdown.parse('Greninja-Bond @ Focus Sash\nAbility: Battle Bond\n- Surf').first;
    final b = ChampionsBuild.fromShowdown(set)!.build;
    expect(b.speciesId, 'greninja');
    expect(ChampionsDex.species('greninja')!.abilities, contains(b.ability));
    expect(ChampionsBuild.fromJson({'species': 'greninjabond'}).speciesId, 'greninja');
  });

  group('especies y formas permitidas', () {
    for (final id in allowed.where((i) => !banned.contains(i))) {
      test(id, () {
        final s = ChampionsDex.species(id);
        expect(s, isNotNull, reason: '$id no está en el dex de combate');
        expect(s!.isMega, isFalse);
        expect(s.key, isNotNull, reason: '$id no se resuelve a especie/forma de PKArkTools');
        expect(ChampionsDex.allowedSpecies().map((e) => e.id), contains(id), reason: 'no sale en los selectores');
        expect(s.baseStats, hasLength(6));
        expect(s.baseStats.every((v) => v > 0), isTrue);
        expect(s.types, isNotEmpty);
        expect(s.types.every((t) => Showdown.typeId(t) != null), isTrue);
        expect(s.abilities, isNotEmpty);
        for (final a in s.abilities) {
          final ab = ChampionsDex.ability(a);
          expect(ab, isNotNull, reason: 'habilidad $a');
          expect(ChampionsDex.abilityName(a, DataLanguage.es), isNotEmpty);
          expect(ChampionsDex.abilityName(a, DataLanguage.en), isNotEmpty);
        }
        expect(ChampionsDex.learnset(s), isNotEmpty, reason: 'sin movimientos en Champions');
        expect(ChampionsDex.byKey(s.key!.$1, s.key!.$2)?.id, id, reason: 'byKey no devuelve la misma especie');
        final k = s.iconKey!;
        expect(Sprites.pokemon(k.$1, form: k.$2), isNotNull, reason: 'sin icono');
        for (final lang in DataLanguage.values) {
          expect(SpeciesForms.displayName(k.$1, k.$2, GameVersion.scarletViolet, lang), isNotEmpty);
        }
        expect(Species.name(k.$1, SpeciesLanguage.es), isNotEmpty);
        expect(Species.name(k.$1, SpeciesLanguage.en), isNotEmpty);
      });
    }
  });

  group('Megaevoluciones', () {
    for (final id in megas) {
      test(id, () {
        final m = ChampionsDex.species(id);
        expect(m, isNotNull, reason: '$id no está en el dex de combate');
        expect(m!.isMega, isTrue);
        final base = ChampionsDex.species(m.megaOf);
        expect(base, isNotNull, reason: 'especie base ${m.megaOf}');
        expect(allowed, contains(base!.id), reason: 'la base no está permitida');
        expect(ChampionsDex.allowedMegas(base).map((e) => e.id), contains(id), reason: 'no sale al elegir Mega');
        expect(m.baseStats.every((v) => v > 0), isTrue);
        expect(m.types, isNotEmpty);
        expect(m.abilities, isNotEmpty);
        for (final a in m.abilities) {
          expect(ChampionsDex.ability(a), isNotNull, reason: 'habilidad $a');
        }
        expect(ChampionsDex.learnset(m), isNotEmpty);
        // Piedra: existe como objeto, con nombre en es/en.
        expect(m.megaStone, isNotEmpty);
        final it = ChampionsDex.item(m.megaStone);
        expect(it, isNotNull, reason: 'objeto ${m.megaStone}');
        expect(ChampionsDex.itemName(m.megaStone, DataLanguage.es), isNotEmpty);
        expect(ChampionsDex.itemName(m.megaStone, DataLanguage.en), isNotEmpty);
        expect(ChampionsDex.itemName(m.megaStone, DataLanguage.es), isNot(m.megaStone));
        // Icono: el de la Mega o, si no, el de la especie base.
        final k = m.iconKey;
        expect(k, isNotNull, reason: 'sin especie/forma para el icono');
        expect(Sprites.pokemon(k!.$1, form: k.$2), isNotNull, reason: 'sin icono');
        expect(m.key, isNotNull);
      });
    }
  });
}
