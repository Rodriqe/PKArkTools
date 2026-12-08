import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

/// Equipos por QR (2.8): ida y vuelta del texto de Showdown.
void main() {
  const one = 'Garchomp @ Choice Scarf\nAbility: Rough Skin\nEVs: 4 HP / 252 Atk / 252 Spe\nJolly Nature\n- Earthquake\n- Outrage\n- Stone Edge\n- Swords Dance';
  String sample(String name, String item) =>
      '$name @ $item\nAbility: Pressure\nLevel: 50\nEVs: 252 HP / 4 Def / 252 SpA\nModest Nature\nIVs: 0 Atk\n- Surf\n- Ice Beam\n- Thunderbolt\n- Protect';

  test('un set corto va tal cual y se recupera', () {
    final q = QrTeamCodec.encode(one);
    expect(q, one);
    expect(QrTeamCodec.decode(q), one);
  });

  test('un equipo largo va comprimido y cabe en un QR', () {
    final team = [for (final (n, i) in [('Garchomp', 'Leftovers'), ('Tyranitar', 'Choice Band'), ('Gengar', 'Life Orb'), ('Lucario', 'Expert Belt'), ('Milotic', 'Sitrus Berry'), ('Metagross', 'Lum Berry')]) sample(n, i)].join('\n\n');
    expect(team.length, greaterThan(QrTeamCodec.plainLimit));
    final q = QrTeamCodec.encode(team);
    expect(q.startsWith(QrTeamCodec.prefix), isTrue);
    expect(QrTeamCodec.fits(q), isTrue, reason: '${q.length} caracteres');
    final back = QrTeamCodec.decode(q)!;
    expect(back.trim(), team.trim());
    expect(Showdown.parse(back).length, 6);
  });

  test('basura y QR ajenos: se rechazan', () {
    expect(QrTeamCodec.decode('https://example.com'), isNull);
    expect(QrTeamCodec.decode('PKARK1:@@@@'), isNull);
    expect(QrTeamCodec.decode(''), isNull);
  });
}
