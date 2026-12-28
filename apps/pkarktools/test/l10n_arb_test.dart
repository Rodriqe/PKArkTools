import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Los textos nuevos (y los de siempre) existen en los dos idiomas, con los
/// mismos parámetros, sin huecos ni repeticiones sospechosas.
Map<String, String> _arb(String lang) {
  final raw = jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;
  return {for (final e in raw.entries) if (!e.key.startsWith('@') && e.value is String) e.key: e.value as String};
}

Set<String> _params(String s) {
  // Parámetros de primer nivel: `{name}` y el selector de los plurales.
  final out = <String>{};
  for (final m in RegExp(r'\{(\w+)(?:,\s*plural,|\})').allMatches(s)) {
    out.add(m.group(1)!);
  }
  // Parámetros usados dentro de las ramas de un plural.
  for (final m in RegExp(r'\{(\w+)\}').allMatches(s)) {
    out.add(m.group(1)!);
  }
  return out;
}

void main() {
  final es = _arb('es');
  final en = _arb('en');
  final tcg = es.keys.where((k) => k.startsWith('tcg')).toList();

  test('es y en tienen exactamente las mismas claves', () {
    expect(en.keys.toSet().difference(es.keys.toSet()), isEmpty, reason: 'sólo en inglés');
    expect(es.keys.toSet().difference(en.keys.toSet()), isEmpty, reason: 'sólo en español');
    expect(tcg.length, greaterThan(40));
  });

  test('mismos parámetros en los dos idiomas y sin textos vacíos o con espacios sobrantes', () {
    for (final k in es.keys) {
      if (k.startsWith('tcg')) expect(_params(es[k]!), _params(en[k]!), reason: k);
      for (final v in [es[k]!, en[k]!]) {
        expect(v.trim(), isNotEmpty, reason: k);
        expect(v, equals(v.trim()), reason: '$k: espacios en los bordes');
        expect(v.contains('  '), isFalse, reason: '$k: doble espacio');
        if (k.startsWith('tcg')) {
          expect(v.contains(RegExp(r'\s[,.;:]')), isFalse, reason: '$k: espacio antes de puntuación');
        }
      }
    }
  });

  test('los plurales tienen «=1» y «other» en los dos idiomas', () {
    for (final k in tcg) {
      for (final v in [es[k]!, en[k]!]) {
        if (v.contains('plural,')) {
          expect(v, contains('=1{'), reason: k);
          expect(v, contains('other{'), reason: k);
        }
      }
    }
  });

  test('textos de cartas: ninguno sin traducir ni repetido', () {
    // Iguales en los dos idiomas a propósito: nombres propios, siglas o plantillas.
    const sameOnPurpose = {
      'tcgTabTop', 'tcgSectionPokemon', 'tcgCardLabel', 'tcgSetNumber', 'tcgHeaderLine',
      'tcgModeChampions', 'tcgModeChampionsFull', 'tcgModeTcg', 'tcgModeTcgFull',
    };
    for (final k in tcg) {
      if (sameOnPurpose.contains(k)) continue;
      expect(es[k], isNot(en[k]), reason: '$k sin traducir');
    }
    // Dos claves con el mismo texto en un mismo idioma suelen ser un copia-pega.
    for (final map in [es, en]) {
      final seen = <String, String>{};
      for (final k in tcg) {
        final prev = seen[map[k]];
        expect(prev, isNull, reason: '$k repite el texto de $prev');
        seen[map[k]!] = k;
      }
    }
  });

  test('selector de Combate: «Champions» / «TCG», igual en es y en, con el nombre completo para accesibilidad', () {
    for (final map in [es, en]) {
      expect(map['tcgModeChampions'], 'Champions');
      expect(map['tcgModeTcg'], 'TCG');
      expect(map['tcgModeChampionsFull'], 'Pokémon Champions');
      expect(map['tcgModeTcgFull'], 'Pokémon TCG');
    }
  });

  test('lo que se ve no lleva marcas internas (ids, claves, HTML)', () {
    for (final k in tcg) {
      for (final v in [es[k]!, en[k]!]) {
        expect(v.contains(RegExp(r'<[a-z/]')), isFalse, reason: k);
        expect(v.contains(RegExp(r'\btcg[A-Z]')), isFalse, reason: '$k deja ver una clave');
        expect(v.contains(RegExp(r'\b[0-9a-f]{24}\b')), isFalse, reason: '$k deja ver un id');
      }
    }
  });

  test('términos oficiales del JCC en español', () {
    expect(es['tcgSectionTrainer'], 'Entrenador');
    expect(es['tcgSectionEnergy'], 'Energía');
    expect(es['tcgWeakness'], 'Debilidad');
    expect(es['tcgResistance'], 'Resistencia');
    expect(es['tcgRetreat'], 'Coste de retirada');
    expect(es['tcgHp'], startsWith('PS\u00a0'));
    expect(es['tcgAbilities'], 'Habilidades');
    expect(es['tcgAttacks'], 'Ataques');
  });
}
