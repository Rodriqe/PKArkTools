import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/data/sprites/sprite_manifest.g.dart';
import 'package:pkarktools/data/sprites/sprites.dart';
import 'package:pkcore/pkcore.dart';

/// Every Pokémon name the competitive screens can show resolves to the right
/// species+form and to the form's own icon (never the base form or initials).
String _slug(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

/// Champions' Vivillon is the Fancy pattern (0666-018 in the official list).
const _overrides = {'vivillon': 'svivillon-ofancy'};

/// Independent expectation: the icon file whose name (minus the HOME `s` prefix
/// and the `-o`/`-` form separators) spells the Showdown id. Null if the set has none.
String? expectedIcon(String id, bool mega) {
  final names = <String>{
    for (final e in kSpriteFiles.entries)
      if (e.key == 'pokemon' || e.key == 'pokemon_champions')
        for (final f in e.value.split(',')) f.substring(0, f.lastIndexOf(':')),
  };
  final hits = [
    for (final n in names)
      if (n.startsWith('s') && !n.endsWith('-s') && _slug(n.substring(1)) == id) n,
  ];
  return hits.length == 1 ? hits.first : null;
}

void main() {
  final j = jsonDecode(File('../../data/champions/champions.json').readAsStringSync()) as Map<String, Object?>;
  final meta = jsonDecode(File('../../data/champions/meta.json').readAsStringSync()) as Map<String, Object?>;
  final ids = [...(j['allowed']! as List).cast<String>(), ...(j['megas']! as List).cast<String>()];

  // Showdown / Limitless spellings from owner reports (not all are in Champions).
  final showdownNames = {
    'Typhlosion-Hisui', 'Arcanine-Hisui', 'Ninetales-Alola', 'Floette-Eternal', 'Raichu-Mega-Y', 'Tauros-Paldea-Aqua',
    'Basculegion-F', 'Indeedee-F', 'Rotom-Wash', 'Urshifu-Rapid-Strike', 'Ogerpon-Wellspring', 'Zoroark-Hisui',
    'Samurott-Hisui', 'Decidueye-Hisui', 'Sinistcha-Masterpiece', 'Maushold-Four', 'Tatsugiri-Droopy',
    'Goodra-Hisui', 'Avalugg-Hisui', 'Slowbro-Galar', 'Stunfisk-Galar',
  };
  final names = <String>{
    'Hisuian Typhlosion', 'Alolan Ninetales', 'Eternal Flower Floette',
    'Tatsugiri Droopy Form', 'Mega Charizard X', 'Indeedee ♀', 'Basculegion ♀',
  };
  void collect(Object? o) {
    if (o is Map) {
      final s = o['species'] ?? o['name'];
      if (s is String && (o.containsKey('moves') || o.containsKey('usage') || o.containsKey('sets') || o.containsKey('item'))) names.add(s);
      o.values.forEach(collect);
    } else if (o is List) {
      o.forEach(collect);
    }
  }
  for (final k in ['usage', 'teams', 'events', 'sets']) {
    collect(meta[k]);
  }

  String? iconOf(ChampionsSpecies s) {
    final k = s.iconKey;
    return k == null ? null : Sprites.pokemon(k.$1, form: k.$2)?.name;
  }

  test('every M-D entry and Mega: own icon', () {
    final bad = <String>[];
    for (final id in ids) {
      final s = ChampionsDex.species(id);
      if (s == null) {
        bad.add('$id: not in dex');
        continue;
      }
      final want = _overrides[id] ?? expectedIcon(id, s.isMega);
      final got = iconOf(s);
      if (want == null) {
        if (got == null) bad.add('$id: no icon at all');
        continue;
      }
      if (got != want) bad.add('$id: key=${s.iconKey} got=$got want=$want');
    }
    expect(bad, isEmpty, reason: '${bad.length}:\n${bad.join('\n')}');
  });

  /// Test-side oracle: Limitless display name -> Showdown id.
  String oracleId(String n) {
    final t = n.replaceAll('♀', 'f').replaceAll('♂', 'm');
    for (final e in {'Alolan ': 'alola', 'Galarian ': 'galar', 'Hisuian ': 'hisui', 'Paldean ': 'paldea'}.entries) {
      if (t.startsWith(e.key)) {
        final rest = t.substring(e.key.length);
        final m = RegExp(r'^(.*?) \((\w+) Breed\)$').firstMatch(rest);
        return m != null ? _slug('${m[1]}${e.value}${m[2]}') : _slug('$rest${e.value}');
      }
    }
    if (t.startsWith('Mega ')) return _slug('${t.substring(5).replaceAll(' ', '')}mega').replaceFirstMapped(RegExp(r'^(charizard|mewtwo)([xy])mega$'), (m) => '${m[1]}mega${m[2]}');
    if (t.endsWith(' Flower Floette')) return 'floette${_slug(t.split(' ').first)}';
    return _slug(t.replaceAll(RegExp(r' Form$'), ''));
  }

  test('every name in meta.json and the owner reports resolves to the right form and icon', () {
    final bad = <String>[];
    for (final n in names) {
      final set = Showdown.parse('$n\n- Protect').first;
      final sp = ChampionsBuild.fromShowdown(set)?.build.battleSpecies;
      final want = oracleId(n);
      if (sp == null) {
        bad.add('$n: no species (want $want)');
        continue;
      }
      if (sp.id != want) bad.add('$n: species=${sp.id} want=$want');
      final wantIcon = _overrides[want] ?? expectedIcon(want, sp.isMega);
      if (wantIcon != null && iconOf(sp) != wantIcon) bad.add('$n: icon=${iconOf(sp)} want=$wantIcon');
      if (iconOf(sp) == null) bad.add('$n: no icon');
    }
    expect(bad, isEmpty, reason: '${bad.length}:\n${bad.join('\n')}');
  });

  test('every Champions Mega has its own Mega icon, different from the base form', () {
    final bad = <String>[];
    var n = 0;
    for (final s in ChampionsDex.allSpecies.where((s) => s.isMega)) {
      n++;
      final k = s.iconKey;
      final ref = k == null ? null : Sprites.pokemon(k.$1, form: k.$2);
      final base = k == null ? null : Sprites.pokemon(k.$1);
      final shiny = k == null ? null : Sprites.pokemon(k.$1, form: k.$2, shiny: true);
      if (ref == null || ref == base || !ref.name.contains('mega')) bad.add('${s.name}: key=$k icon=$ref base=$base');
      if (shiny == null || shiny == ref) bad.add('${s.name}: no own shiny icon ($shiny)');
    }
    expect(n, greaterThan(80));
    expect(bad, isEmpty, reason: 'no Mega icon in PKHeX nor Showdown sets: $bad');
  });

  test('display spellings canonicalise to Showdown names', () {
    expect(Showdown.canonicalName('Paldean Tauros (Aqua Breed)'), 'Tauros-Paldea-Aqua');
    expect(Showdown.canonicalName('Hisuian Typhlosion'), 'Typhlosion-Hisui');
    expect(Showdown.canonicalName('Alolan Ninetales'), 'Ninetales-Alola');
    expect(Showdown.canonicalName('Eternal Flower Floette'), 'Floette-Eternal');
    expect(Showdown.canonicalName('Typhlosion-Hisui'), 'Typhlosion-Hisui');
    expect(Showdown.canonicalName('Mr. Mime'), 'Mr. Mime');
    expect(Showdown.canonicalName('Mr. Rime'), 'Mr. Rime');
    expect(Showdown.canonicalName('Rotom Wash'), 'Rotom-Wash');
  });

  test('Showdown spellings map to species+form and the form icon', () {
    final bad = <String>[];
    for (final n in showdownNames) {
      final rs = [for (final g in [GameVersion.scarletViolet, GameVersion.legendsZA]) Showdown.resolveSpecies(n, g)];
      final r = rs.firstWhere((r) => r != null && r.formFound, orElse: () => null);
      if (r == null) {
        bad.add('$n: not resolved ($r)');
        continue;
      }
      final id = _slug(n);
      final want = expectedIcon(id, false);
      final got = Sprites.pokemon(r.species, form: r.form, female: r.female)?.name;
      if (want != null && got != want) bad.add('$n: (${r.species},${r.form}) got=$got want=$want');
    }
    expect(bad, isEmpty, reason: '${bad.length}:\n${bad.join('\n')}');
  });
}
