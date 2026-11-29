import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

void main() {
  test('Bullet Punch: prioridad +1, contacto', () {
    final m = ChampionsDex.move('bulletpunch')!;
    expect(m.priority, 1);
    expect(m.hasPriority, isTrue);
    expect(m.isContact, isTrue);
    expect(m.accuracy, 100);
    expect(m.pp, greaterThan(0));
    expect(m.shortDesc, 'Usually goes first.');
    expect(ChampionsDex.moveDesc(m, DataLanguage.en), 'Usually goes first.');
    expect(ChampionsDex.moveDesc(m, DataLanguage.es), isNot('Usually goes first.'));
    expect(ChampionsDex.moveDesc(m, DataLanguage.es), isNotEmpty);
  });

  test('todos los movimientos tienen PP y descripción; precisión 0 = no falla', () {
    for (final m in ChampionsDex.allMoves) {
      expect(m.pp, greaterThan(0), reason: m.id);
      expect(m.accuracy, inInclusiveRange(0, 100), reason: m.id);
      expect(ChampionsDex.moveDesc(m, DataLanguage.en), isNotEmpty, reason: m.id);
    }
    expect(ChampionsDex.allMoves.any((m) => m.accuracy == 0), isTrue);
    expect(ChampionsDex.move('quickattack')!.hasPriority, isTrue);
    expect(ChampionsDex.move('earthquake')!.hasPriority, isFalse);
    expect(ChampionsDex.move('earthquake')!.isSpread, isTrue);
  });
}
