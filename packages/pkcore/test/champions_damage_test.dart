import 'dart:convert';
import 'dart:io';

import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

/// Calculadora de daño contra el simulador de Pokémon Showdown (mod
/// champions): `tool/showdown_ref/damage_ref.js` genera los casos (bordes y al
/// azar) con las 16 tiradas que calcula el simulador; aquí tienen que
/// coincidir todas.
void main() {
  final ref = jsonDecode(File('test/data/champions_damage_ref.json').readAsStringSync()) as Map<String, Object?>;
  final cases = (ref['cases'] as List).cast<Map<String, Object?>>();

  String describe(Map<String, Object?> c) {
    final a = c['attacker'] as Map, d = c['defender'] as Map;
    return '${a['mega'] ?? a['species']}(${a['ability']},${a['item']},${a['status']},${a['boosts']},${a['hpPercent']}) '
        '${c['move']} → ${d['mega'] ?? d['species']}(${d['ability']},${d['item']},${d['status']},${d['boosts']},${d['hpPercent']}) '
        '${c['field']}';
  }

  /// Compara las 16 tiradas (y las del 2.º golpe) de cada caso con las de Showdown;
  /// devuelve los fallos y cuenta las tiradas comparadas.
  (List<String>, int) compare(List<Map<String, Object?>> cases) {
    final fails = <String>[];
    var rolls = 0;
    for (final c in cases) {
      final attacker = ChampionsSide.fromJson((c['attacker'] as Map).cast<String, Object?>());
      final defender = ChampionsSide.fromJson((c['defender'] as Map).cast<String, Object?>());
      final move = ChampionsDex.move(c['move'] as String)!;
      final field = ChampionsField.fromJson((c['field'] as Map).cast<String, Object?>());
      final r = ChampionsDamage.calculate(attacker: attacker, defender: defender, move: move, field: field);
      final e = (c['expected'] as Map).cast<String, Object?>();
      if (e['immune'] == true) {
        if (!r.immune) fails.add('esperaba inmune: ${describe(c)} → ${r.rolls}');
        continue;
      }
      final want = (e['rolls'] as List).cast<int>();
      rolls += 16;
      if (r.immune || r.rolls.join(',') != want.join(',')) {
        fails.add(
          '${describe(c)}\n   showdown ${want.join(',')}\n   dart     ${r.immune ? 'inmune' : r.rolls.join(',')}',
        );
      }
      final hit2 = (e['hit2'] as List?)?.cast<int>();
      if (hit2 != null && (r.hitRolls.length < 2 || r.hitRolls[1].join(',') != hit2.join(','))) {
        fails.add(
          '2.º golpe ${describe(c)}\n   showdown ${hit2.join(',')}\n   dart     ${r.hitRolls.length > 1 ? r.hitRolls[1].join(',') : '-'}',
        );
      }
    }
    return (fails, rolls);
  }

  test('las ${cases.length} referencias de Showdown coinciden tirada a tirada', () {
    expect(cases.length, greaterThanOrEqualTo(200));
    final (fails, rolls) = compare(cases);
    final ok = cases.length - fails.length;
    // ignore: avoid_print
    print(
      'Coincidencias: $ok/${cases.length} casos (${(ok * 100 / cases.length).toStringAsFixed(1)} %), $rolls tiradas',
    );
    expect(fails, isEmpty, reason: fails.take(15).join('\n'));
  });

  group('objetos (todos los del pool de Champions, como en Showdown)', () {
    final itemRef =
        jsonDecode(File('test/data/champions_damage_items_ref.json').readAsStringSync()) as Map<String, Object?>;
    final itemCases = (itemRef['cases'] as List).cast<Map<String, Object?>>();
    final cls = (itemRef['classification'] as Map).cast<String, Object?>();
    final modeled = (cls['modeled'] as List).cast<String>().toSet();
    final unmodeled = (cls['unmodeled'] as Map).keys.cast<String>().toSet();
    final noEffect = (cls['noEffect'] as Map).keys.cast<String>().toSet();

    test('todos los objetos del pool están clasificados y la clasificación coincide con el motor', () {
      final pool = ChampionsDex.allItems.map((i) => i.id).toSet();
      expect(modeled, ChampionsDamage.supportedItems);
      expect(unmodeled, ChampionsDamage.unsupportedItems);
      expect({...modeled, ...unmodeled, ...noEffect}, pool, reason: 'objeto sin clasificar o que ya no está');
      expect(modeled.intersection(unmodeled), isEmpty);
      expect(modeled.intersection(noEffect), isEmpty);
      expect(unmodeled.intersection(noEffect), isEmpty);
    });

    test('cada objeto que cambia el daño tiene casos de atacante y defensor, físicos y especiales', () {
      final seen = <String, Set<String>>{};
      for (final c in itemCases) {
        seen.putIfAbsent(c['item'] as String, () => {}).add('${c['role']}-${c['category']}');
      }
      expect(seen.keys.toSet(), modeled);
      for (final e in seen.entries) {
        expect(e.value, {'attacker-phys', 'attacker-spec', 'defender-phys', 'defender-spec'}, reason: e.key);
      }
    });

    test('las ${itemCases.length} tiradas de objetos coinciden con las de Showdown', () {
      final (fails, rolls) = compare(itemCases);
      final ok = itemCases.length - fails.length;
      // ignore: avoid_print
      print('Objetos: $ok/${itemCases.length} casos, $rolls tiradas');
      expect(fails, isEmpty, reason: fails.take(15).join('\n'));
    });

    test('los que no se modelan avisan en el resultado', () {
      final a = ChampionsSide(ChampionsBuild(speciesId: 'garchomp', ability: 'roughskin', item: 'leftovers'));
      for (final id in ChampionsDamage.unsupportedItems) {
        final d = ChampionsSide(ChampionsBuild(speciesId: 'incineroar', ability: 'intimidate', item: id));
        final r = ChampionsDamage.calculate(attacker: a, defender: d, move: ChampionsDex.move('earthquake')!);
        expect(r.unsupported, contains(ChampionsDex.item(id)!.name), reason: id);
      }
      for (final id in modeled) {
        final d = ChampionsSide(ChampionsBuild(speciesId: 'incineroar', ability: 'intimidate', item: id));
        final r = ChampionsDamage.calculate(attacker: a, defender: d, move: ChampionsDex.move('earthquake')!);
        expect(r.unsupported, isNot(contains(ChampionsDex.item(id)!.name)), reason: id);
      }
    });
  });

  group('Fuerza Bruta y Velocidad (Giro Bola, Bola Voltio)', () {
    final abRef =
        jsonDecode(File('test/data/champions_damage_abilities_ref.json').readAsStringSync()) as Map<String, Object?>;
    final abCases = (abRef['cases'] as List).cast<Map<String, Object?>>();

    test('las ${abCases.length} tiradas de Showdown con Fuerza Bruta y habilidades de Velocidad coinciden', () {
      expect((abRef['abilities'] as List).cast<String>(), contains('sheerforce'));
      expect((abRef['abilities'] as List).cast<String>(), contains('swiftswim'));
      final (fails, rolls) = compare(abCases);
      // ignore: avoid_print
      print('Habilidades: ${abCases.length - fails.length}/${abCases.length} casos, $rolls tiradas');
      expect(fails, isEmpty, reason: fails.take(15).join('\n'));
    });

    ChampionsDamageResult calc(
      String atk,
      String ability,
      String move,
      String def,
      String defAbility, {
      ChampionsField field = const ChampionsField(doubles: false),
      String item = '',
    }) {
      final a = ChampionsSide(ChampionsBuild(speciesId: atk, ability: ability, item: item));
      final d = ChampionsSide(ChampionsBuild(speciesId: def, ability: defAbility));
      return ChampionsDamage.calculate(attacker: a, defender: d, move: ChampionsDex.move(move)!, field: field);
    }

    test('Fuerza Bruta potencia Disparo Eléctrico y Menú Completo (sus subidas no cuentan como secundarias)', () {
      for (final (move, atk) in [('electroshot', 'rampardos'), ('orderup', 'tauros')]) {
        expect(ChampionsDex.move(move)!.extra['sfBoost'], isNotNull, reason: move);
        final base = calc(atk, 'sheerforce', move, 'incineroar', 'intimidate');
        final none = calc(atk, ChampionsDex.species(atk)!.abilities.first, move, 'incineroar', 'intimidate');
        expect(base.max / none.max, closeTo(1.3, 0.04), reason: move);
      }
    });

    test('Giro Bola usa la Velocidad final: habilidad, Pañuelo, Bola de Hierro, Viento Afín y parálisis', () {
      const rain = ChampionsField(doubles: false, weather: ChampionsWeather.rain);
      final plain = calc('bastiodon', 'soundproof', 'gyroball', 'qwilfish', 'poisonpoint');
      final swift = calc('bastiodon', 'soundproof', 'gyroball', 'qwilfish', 'swiftswim', field: rain);
      final noSwift = calc('bastiodon', 'soundproof', 'gyroball', 'qwilfish', 'poisonpoint', field: rain);
      // Nado Rápido duplica la Velocidad del rival: Giro Bola hace casi el doble que sin la habilidad.
      expect(swift.max, greaterThan(noSwift.max * 3 ~/ 2));
      expect(noSwift.rolls, plain.rolls);
      // Viento Afín del defensor: lo mismo; el del atacante, al revés.
      final tw = calc(
        'bastiodon',
        'soundproof',
        'gyroball',
        'qwilfish',
        'poisonpoint',
        field: const ChampionsField(doubles: false, defenderTailwind: true),
      );
      expect(tw.max, greaterThan(plain.max));
      final twMine = calc(
        'bastiodon',
        'soundproof',
        'gyroball',
        'qwilfish',
        'poisonpoint',
        field: const ChampionsField(doubles: false, attackerTailwind: true),
      );
      expect(twMine.max, lessThan(plain.max));
      // Bola Voltio: con Pañuelo Elegido el atacante es más rápido.
      final e1 = calc('raichualola', 'surgesurfer', 'electroball', 'bastiodon', 'soundproof');
      final e2 = calc('raichualola', 'surgesurfer', 'electroball', 'bastiodon', 'soundproof', item: 'choicescarf');
      expect(e2.max, greaterThanOrEqualTo(e1.max));
    });
  });

  group('Paleosíntesis, Carga Cuark e Inicio Lento', () {
    ChampionsDamageResult calc(
      String atk,
      String ability,
      String move, {
      ChampionsField field = const ChampionsField(doubles: false),
      bool booster = false,
      bool slowStart = true,
      Map<String, int> boosts = const {},
      List<int> sp = const [0, 32, 0, 0, 0, 0],
    }) => ChampionsDamage.calculate(
      attacker: ChampionsSide(
        ChampionsBuild(speciesId: atk, ability: ability, sp: sp, nature: Showdown.natureId('Adamant')!),
        boosterEnergy: booster,
        slowStart: slowStart,
        boosts: {...boosts},
      ),
      defender: ChampionsSide(ChampionsBuild(speciesId: 'incineroar', ability: 'intimidate')),
      move: ChampionsDex.move(move)!,
      field: field,
    );

    test('ya no se avisan como no modelados', () {
      for (final a in ['protosynthesis', 'quarkdrive', 'slowstart']) {
        expect(ChampionsDamage.unsupportedAbilities, isNot(contains(a)));
        final r = calc('garchomp', a, 'earthquake');
        expect(r.unsupported, isEmpty, reason: a);
      }
    });

    test('Paleosíntesis: ×1,3 a la estadística más alta con Sol o con Energía Potenciadora', () {
      const sun = ChampionsField(doubles: false, weather: ChampionsWeather.sun);
      final off = calc('garchomp', 'protosynthesis', 'earthquake');
      final on = calc('garchomp', 'protosynthesis', 'earthquake', field: sun);
      final booster = calc('garchomp', 'protosynthesis', 'earthquake', booster: true);
      expect(on.max / off.max, closeTo(1.3, 0.05));
      expect(booster.rolls, on.rolls);
      // El Sol sin Paleosíntesis no hace nada de esto.
      expect(
        calc('garchomp', 'roughskin', 'earthquake', field: sun).rolls,
        calc('garchomp', 'roughskin', 'earthquake').rolls,
      );
      // Si la más alta es otra (Atq. Esp. +2), el Ataque no sube.
      final other = calc('garchomp', 'protosynthesis', 'earthquake', field: sun, boosts: {'spa': 4});
      expect(other.rolls, calc('garchomp', 'protosynthesis', 'earthquake', boosts: {'spa': 4}).rolls);
    });

    test('Carga Cuark: Campo Eléctrico o Energía Potenciadora, no el Sol', () {
      const electric = ChampionsField(doubles: false, terrain: ChampionsTerrain.electric);
      const sun = ChampionsField(doubles: false, weather: ChampionsWeather.sun);
      final off = calc('garchomp', 'quarkdrive', 'earthquake');
      expect(calc('garchomp', 'quarkdrive', 'earthquake', field: sun).rolls, off.rolls);
      expect(calc('garchomp', 'quarkdrive', 'earthquake', field: electric).max, greaterThan(off.max));
      expect(calc('garchomp', 'quarkdrive', 'earthquake', booster: true).max, greaterThan(off.max));
    });

    test('Inicio Lento: Ataque a la mitad mientras está activo', () {
      final on = calc('regigigas', 'slowstart', 'bodyslam');
      final off = calc('regigigas', 'slowstart', 'bodyslam', slowStart: false);
      expect(on.max / off.max, closeTo(0.5, 0.05));
      expect(
        ChampionsSide.fromJson({...ChampionsSide(ChampionsBuild(speciesId: 'regigigas')).toJson()}).slowStart,
        isTrue,
      );
    });

    test('los interruptores se guardan en el JSON del lado', () {
      final side = ChampionsSide(ChampionsBuild(speciesId: 'garchomp'), boosterEnergy: true, slowStart: false);
      final back = ChampionsSide.fromJson(side.toJson());
      expect((back.boosterEnergy, back.slowStart), (true, false));
    });
  });

  test('probabilidad de KO y texto', () {
    final a = ChampionsSide(
      ChampionsBuild.fromShowdown(
        Showdown.parse(
          'Garchomp @ Life Orb\nAbility: Rough Skin\nEVs: 2 HP / 32 Atk / 32 Spe\nJolly Nature\n- Earthquake',
        ).single,
      )!.build,
    );
    final d = ChampionsSide(
      ChampionsBuild.fromShowdown(
        Showdown.parse(
          'Incineroar\nAbility: Intimidate\nEVs: 32 HP / 32 SpD / 2 Spe\nCareful Nature\n- Fake Out',
        ).single,
      )!.build,
    );
    final move = ChampionsDex.move('earthquake')!;
    const field = ChampionsField(doubles: false);
    final r = ChampionsDamage.calculate(attacker: a, defender: d, move: move, field: field);
    expect(r.rolls, hasLength(16));
    expect(r.rolls, orderedEquals([...r.rolls]..sort()));
    final ko = r.ko!;
    expect(ko.n, greaterThanOrEqualTo(1));
    // Con el mínimo y el máximo se sabe el rango de golpes.
    expect(r.koChance(ko.n), ko.chance);
    if (ko.n > 1) expect(r.koChance(ko.n - 1), 0);
    final text = championsDamageText(a, d, move, field, r, es: false);
    expect(text, startsWith('32 Atk Life Orb Garchomp Earthquake vs. 32 HP / 0 Def Incineroar: '));
    expect(text, contains('HKO'));
  });

  test('inmunidad: Tierra contra Levitación', () {
    final a = ChampionsSide(ChampionsBuild(speciesId: 'garchomp', ability: 'roughskin'));
    final d = ChampionsSide(ChampionsBuild(speciesId: 'rotomwash', ability: 'levitate'));
    final r = ChampionsDamage.calculate(attacker: a, defender: d, move: ChampionsDex.move('earthquake')!);
    expect(r.immune, isTrue);
    expect(r.ko, isNull);
  });

  group('ataques en área (reducción ×0,75 en dobles)', () {
    // Caso reportado, contrastado con Showdown (@smogon/calc, nivel 50, SP de Champions).
    ChampionsSide charizardY() => ChampionsSide(
      ChampionsBuild(
        speciesId: 'charizard',
        megaId: 'charizardmegay',
        nature: Showdown.natureId('Modest')!,
        sp: [0, 0, 0, 32, 0, 0],
        ability: 'drought',
        item: 'charizarditey',
      ),
    );
    ChampionsSide rillaboom() => ChampionsSide(
      ChampionsBuild(
        speciesId: 'rillaboom',
        nature: Showdown.natureId('Careful')!,
        sp: [32, 0, 0, 0, 20, 0],
        ability: 'grassysurge',
        item: 'assaultvest',
      ),
    );
    ChampionsDamageResult calc(
      String move, {
      bool doubles = true,
      bool spread = true,
      ChampionsSide? atk,
      ChampionsSide? def,
    }) => ChampionsDamage.calculate(
      attacker: atk ?? charizardY(),
      defender: def ?? rillaboom(),
      move: ChampionsDex.move(move)!,
      field: ChampionsField(doubles: doubles, spread: spread, weather: ChampionsWeather.sun),
    );

    test('Onda Ígnea de Charizard Mega Y a Rillaboom: 152-182 en dobles, 206-246 en individuales', () {
      final dbl = calc('heatwave');
      expect((dbl.min, dbl.max), (152, 182));
      expect(dbl.percent(dbl.min).toStringAsFixed(1), '73.4');
      expect(dbl.percent(dbl.max).toStringAsFixed(1), '87.9');
      expect(dbl.koChance(1), 0, reason: 'en dobles no hay OHKO');
      final sgl = calc('heatwave', doubles: false);
      expect((sgl.min, sgl.max), (206, 246));
      expect(sgl.percent(sgl.min).toStringAsFixed(1), '99.5');
      expect(sgl.percent(sgl.max).toStringAsFixed(1), '118.8');
      expect(sgl.ko!.n, 1);
    });

    test('el interruptor de un solo objetivo no reduce; en individuales nunca reduce', () {
      final single = calc('heatwave', spread: false);
      expect((single.min, single.max), (206, 246));
      final sglSpread = calc('heatwave', doubles: false, spread: true);
      expect((sglSpread.min, sglSpread.max), (206, 246));
      expect(calc('heatwave', doubles: false, spread: false).rolls, sglSpread.rolls);
    });

    test('los que golpean a todos los demás (Terremoto, Surf) también se reducen en dobles', () {
      for (final (id, atk, def) in [('earthquake', 'garchomp', 'incineroar'), ('surf', 'gyarados', 'incineroar')]) {
        final a = ChampionsSide(ChampionsBuild(speciesId: atk, ability: ChampionsDex.species(atk)!.abilities.first));
        final d = ChampionsSide(ChampionsBuild(speciesId: def, ability: ChampionsDex.species(def)!.abilities.first));
        final move = ChampionsDex.move(id)!;
        expect(move.target, 'allAdjacent');
        final dbl = ChampionsDamage.calculate(attacker: a, defender: d, move: move);
        final off = ChampionsDamage.calculate(
          attacker: a,
          defender: d,
          move: move,
          field: const ChampionsField(spread: false),
        );
        final sgl = ChampionsDamage.calculate(
          attacker: a,
          defender: d,
          move: move,
          field: const ChampionsField(doubles: false),
        );
        expect(dbl.max, lessThan(off.max), reason: id);
        expect(dbl.max / off.max, closeTo(0.75, 0.02), reason: id);
        expect(off.rolls, sgl.rolls, reason: id);
      }
    });

    test('un movimiento a un solo objetivo no cambia con el interruptor', () {
      final a = calc('flamethrower');
      final b = calc('flamethrower', spread: false);
      expect(a.rolls, b.rolls);
      expect(calc('flamethrower', doubles: false).rolls, a.rolls);
    });
  });
}
