import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

/// Límites de puntos de estadística: 32 por estadística y 66 en total, en
/// todas las vías por las que entran puntos al modelo.
void main() {
  int total(ChampionsBuild b) => b.sp.fold(0, (a, v) => a + v);

  test('ChampionsStats.clampSp / room / left', () {
    expect(ChampionsStats.clampSp([40, -3, 5]), [32, 0, 5, 0, 0, 0]);
    expect(ChampionsStats.clampSp([32, 32, 32, 32, 32, 32]), [32, 32, 2, 0, 0, 0]);
    expect(ChampionsStats.clampSp([32, 32, 2, 0, 0, 0]), [32, 32, 2, 0, 0, 0]);
    expect(ChampionsStats.room([32, 32, 0, 0, 0, 0], 2), 2);
    expect(ChampionsStats.room([32, 32, 2, 0, 0, 0], 0), 32);
    expect(ChampionsStats.room([32, 32, 2, 0, 0, 0], 3), 0);
    expect(ChampionsStats.left([32, 32, 0, 0, 0, 0]), 2);
    expect(ChampionsStats.left(List.filled(6, 0)), 66);
  });

  test('constructor y asignación recortan y avisan', () {
    final b = ChampionsBuild(speciesId: 'garchomp', sp: [32, 32, 32, 32, 0, 0]);
    expect(b.sp, [32, 32, 2, 0, 0, 0]);
    expect(b.spClamped, isTrue);
    b.sp = [10, 10, 10, 10, 10, 10];
    expect(b.spClamped, isFalse);
    expect(total(b), 60);
    b.sp = [33, 0, 0, 0, 0, 0];
    expect(b.sp[0], 32);
    expect(b.spClamped, isTrue);
    expect(ChampionsBuild(speciesId: 'garchomp', sp: [1, 2]).sp, [1, 2, 0, 0, 0, 0]);
    expect(ChampionsBuild(speciesId: 'garchomp').spClamped, isFalse);
  });

  test('setSp: bordes 32 y 66', () {
    final b = ChampionsBuild(speciesId: 'garchomp');
    expect(b.setSp(0, 32), 32);
    expect(b.spClamped, isFalse);
    expect(b.setSp(1, 33), 32);
    expect(b.spClamped, isTrue);
    expect(b.setSp(2, 5), 2); // solo quedan 2
    expect(b.sp, [32, 32, 2, 0, 0, 0]);
    expect(b.setSp(3, 1), 0);
    expect(b.setSp(0, 31), 31); // liberar puntos
    expect(b.setSp(3, 1), 1);
    expect(b.setSp(5, -4), 0);
    expect(total(b), 66);
    expect(() => b.sp[0] = 1, throwsUnsupportedError, reason: 'no se edita en sitio');
  });

  test('copy conserva el reparto', () {
    final b = ChampionsBuild(speciesId: 'garchomp', sp: [32, 32, 2, 0, 0, 0]);
    expect(b.copy().sp, b.sp);
  });

  test('JSON de equipo: valores de más se recortan', () {
    final b = ChampionsBuild.fromJson({
      'species': 'garchomp',
      'sp': [40, 40, 40, 0, 0, 0],
    });
    expect(b.sp, [32, 32, 2, 0, 0, 0]);
    expect(b.spClamped, isTrue);
    final ok = ChampionsBuild.fromJson({
      'species': 'garchomp',
      'sp': [32, 32, 2, 0, 0, 0],
    });
    expect(ok.spClamped, isFalse);
    final text = ChampionsTeam(name: 't', members: [ChampionsBuild(speciesId: 'garchomp')]).encode().replaceFirst(
      RegExp(r'"sp": \[[^\]]*\]'),
      '"sp": [32,32,32,32,32,32]',
    );
    expect(text, contains('[32,32,32,32,32,32]'));
    final team = ChampionsTeam.decode(text);
    expect(total(team.members.first), 66);
  });

  test('importar de Showdown: EVs clásicos y puntos que no caben', () {
    final classic = Showdown.parse('Garchomp\nEVs: 252 HP / 252 Atk / 252 Spe');
    final r = ChampionsBuild.fromShowdown(classic.first)!;
    expect(r.convertedEvs, isTrue);
    expect(total(r.build), lessThanOrEqualTo(66));
    for (final v in r.build.sp) {
      expect(v, lessThanOrEqualTo(32));
    }
    // Puntos ya de Champions pero pasados: 32 × 3 = 96.
    final over = Showdown.parse('Garchomp\nEVs: 32 HP / 32 Atk / 32 Spe');
    final o = ChampionsBuild.fromShowdown(over.first)!;
    expect(total(o.build), lessThanOrEqualTo(66));
    // Exactamente 66 con 32 como máximo: se respeta.
    final edge = Showdown.parse('Garchomp\nEVs: 32 HP / 32 Atk / 2 Spe');
    final e = ChampionsBuild.fromShowdown(edge.first)!;
    expect(e.convertedEvs, isFalse);
    expect(e.build.sp, [32, 32, 0, 0, 0, 2]);
    expect(e.build.spClamped, isFalse);
  });
}
