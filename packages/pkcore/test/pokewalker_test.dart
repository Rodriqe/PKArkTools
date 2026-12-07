import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';
import 'package:test/test.dart';

/// Pokéwalker de HGSS (Paseo): tablas de rutas, vatios/EXP, Pokéradar y radar de objetos, sesión JSON y
/// ida y vuelta sobre saves sintéticos. La legalidad con PKHeX está en `pokewalker_oracle_test.dart`.
const _trainer = SynthTrainer(name: 'Rigo', tid: 7427, sid: 31337, gender: 0);

/// Save HGSS sintético con Typhlosion de nivel 38 en el equipo y Typhlosion en la caja 1.
Uint8List _save({List<SynthMon?> box0 = const []}) => SyntheticSaves.gen4(
      layout: Gen4Layout.hgss,
      trainer: _trainer,
      party: const [SynthMon(157, level: 38), SynthMon(25, level: 20)],
      boxes: {0: box0},
    );

Uint8List _withWalkerBlock(Uint8List raw, {int watts = 0, int mask = 0, int steps = 0}) {
  final ed = SaveEditor.open(raw);
  ed.pokewalker!
    ..watts = watts
    ..coursesMask = mask
    ..steps = steps;
  return ed.build();
}

WalkSession _begin(Uint8List raw, {int course = 0, int walker = 0, int seed = 1}) => WalkStart.begin(raw,
    walkerAt: SlotRef.party(walker),
    courseId: course,
    snapshotSha256: 'a' * 64,
    saveKey: 'hgss:7427:31337:Rigo',
    versionId: 7,
    now: DateTime(2026, 12, 1, 10),
    random: Random(seed));

void main() {
  group('tablas de rutas (PKHeX + Altissimo1)', () {
    final all = WalkerCourses.all;

    test('27 rutas en el orden de PKHeX, con 6 Pokémon y 10 objetos', () {
      expect(all.length, 27);
      expect(all.first.nameEn, 'Refreshing Field');
      expect(all[2].nameEn, 'Rugged Road');
      expect(all.last.nameEn, 'Amity Meadow');
      expect(all[14].nameEs, 'Senda Glacial');
      for (final c in all) {
        expect(c.slots.length, 6, reason: c.nameEn);
        expect(c.items.length, 10, reason: c.nameEn);
        expect(c.types.length, 3, reason: c.nameEn);
      }
    });

    test('Refreshing Field: especies, niveles, movimientos, pasos y pesos', () {
      final c = all[0];
      expect([for (final s in c.slots) s.species], [115, 84, 29, 32, 16, 161]);
      expect([for (final s in c.slots) s.level], [8, 8, 5, 5, 5, 5]);
      expect([for (final s in c.slots) s.gender], [1, 1, 1, 0, 0, 1]);
      expect(c.slots[0].moves, [4, 43, 252, 0]); // Puño Cometa, Malicioso, Sorpresa
      expect([for (final s in c.slots) s.steps], [3000, 2000, 500, 2000, 0, 0]);
      expect([for (final s in c.slots) s.weight], [50, 70, 75, 75, 100, 100]);
      expect(c.items.first.item, 28); // Revivir
      expect(c.items.last.item, 17); // Poción
      expect(c.items.last.steps, 0);
      expect(c.items.last.weight, 100);
      expect(c.types, [9, 6, 2]); // Fuego, Bicho, Volador
    });

    test('desbloqueo: vatios, Pokédex Nacional y rutas de evento', () {
      expect([for (final c in all.take(8)) c.watts], [0, 0, 50, 200, 500, 1000, 2000, 3000]);
      expect(all.take(8).every((c) => c.unlock == WalkerUnlock.watts && !c.needsNationalDex), isTrue);
      expect([for (final c in all.skip(8).take(12)) c.watts], [5000, 7500, 10000, 15000, 20000, 25000, 30000, 40000, 50000, 65000, 80000, 100000]);
      expect(all.skip(8).take(12).every((c) => c.needsNationalDex), isTrue);
      expect(all[20].unlock, WalkerUnlock.gts); // Beyond the Sea
      expect(all[21].unlock, WalkerUnlock.jirachi); // Night Sky's Edge
      expect(all[22].unlock, WalkerUnlock.wifi); // Yellow Forest
      expect(all.skip(20).every((c) => c.unlock.isEvent), isTrue);
    });

    test('estructura: grupo C sin pasos y peso 100, objetos de más a menos pasos, último siempre', () {
      for (final c in all) {
        expect(c.slots[4].steps, 0, reason: c.nameEn);
        expect(c.slots[5].steps, 0, reason: c.nameEn);
        expect(c.slots[4].weight, 100, reason: c.nameEn);
        // Los grupos más lejanos exigen más pasos que los cercanos.
        expect(c.slots[0].steps, greaterThanOrEqualTo(c.slots[2].steps), reason: c.nameEn);
        expect(c.slots[2].steps, greaterThanOrEqualTo(c.slots[4].steps), reason: c.nameEn);
        expect(c.items.last.steps, 0, reason: c.nameEn);
        expect(c.items.last.weight, 100, reason: c.nameEn);
        for (final s in c.slots) {
          expect(s.moves.first, isNot(0), reason: c.nameEn);
          expect(s.level, inInclusiveRange(5, 35), reason: c.nameEn);
        }
      }
    });

    test('todos los objetos de las rutas tienen bolsillo en HGSS', () {
      final ed = SaveEditor.open(_save());
      final pouches = ed.readInventory()!;
      for (final c in all) {
        for (final it in c.items) {
          expect(pouches.any((p) => p.legalItems.contains(it.item)), isTrue, reason: '${c.nameEn}: objeto ${it.item}');
        }
      }
    });
  });

  group('vatios, EXP y amistad', () {
    test('1 vatio cada 20 pasos; los vatios del save se limitan a 99 999', () {
      expect(WalkerRules.wattsForSteps(19), 0);
      expect(WalkerRules.wattsForSteps(20), 1);
      expect(WalkerRules.wattsForSteps(6412), 320);
      expect(WalkerRules.wattsAfter(1240, 320, 10), 1550);
      expect(WalkerRules.wattsAfter(99990, 500, 0), 99999);
      expect(WalkerRules.wattsAfter(0, 5, 10), 0);
    });

    test('1 EXP por paso hasta el siguiente nivel; el exceso se pierde', () {
      // Typhlosion (curva «media-lenta»): nivel 38 → 39.
      final exp38 = Species.expForLevel(157, 38);
      final toNext = Species.expForLevel(157, 39) - exp38;
      var r = WalkerRules.walkExp(157, exp38, 100);
      expect((r.gained, r.oldLevel, r.newLevel), (100, 38, 38));
      r = WalkerRules.walkExp(157, exp38, toNext + 5000);
      expect(r.gained, toNext);
      expect(r.newExp, Species.expForLevel(157, 39));
      expect((r.oldLevel, r.newLevel), (38, 39));
      expect(WalkerRules.walkExp(157, Species.expForLevel(157, 100), 99999).gained, 0);
    });

    test('amistad: +1 con 5 000 pasos y la subida de nivel de Gen 4 (+5/+3/+2)', () {
      expect(WalkerRules.friendshipAfter(70, 4999, leveledUp: false), 70);
      expect(WalkerRules.friendshipAfter(70, 5000, leveledUp: false), 71);
      expect(WalkerRules.friendshipAfter(70, 6000, leveledUp: true), 76);
      expect(WalkerRules.friendshipAfter(150, 10, leveledUp: true), 153);
      expect(WalkerRules.friendshipAfter(220, 10, leveledUp: true), 222);
      expect(WalkerRules.friendshipAfter(254, 9000, leveledUp: true), 255);
    });
  });

  group('Pokéradar y radar de objetos', () {
    final c = WalkerCourses.byId(0);

    test('probabilidades de encuentro: A y B solo con sus pasos; C el resto', () {
      // picks 0,0 → Kangaskhan (A, 50 %), Nidoran♀ (B, 75 %), Pidgey (C).
      const picks = [0, 0, 0];
      expect(WalkerRules.encounterOdds(c, picks, 0, advantage: false), [0.0, 0.0, 1.0]);
      expect(WalkerRules.encounterOdds(c, picks, 500, advantage: false), [0.0, 0.75, 0.25]);
      expect(WalkerRules.encounterOdds(c, picks, 3000, advantage: false), [0.5, 0.25, 0.25]);
      // Con Doduo (A, 70 %): Doduo 70 %, Nidoran 5 %, el resto 25 % (ejemplo de Altissimo1).
      final odds = WalkerRules.encounterOdds(c, const [1, 0, 0], 2000, advantage: false);
      expect([for (final o in odds) (o * 100).round()], [70, 5, 25]);
    });

    test('tipo ventajoso: −25 % de pasos en los Pokémon (no en los objetos)', () {
      expect(WalkerRules.requiredSteps(500, advantage: true), 375);
      expect(WalkerRules.requiredSteps(3000, advantage: false), 3000);
      expect(WalkerRules.hasAdvantage(c, 9, 0), isTrue); // Fuego
      expect(WalkerRules.hasAdvantage(c, 10, 11), isFalse);
      const picks = [0, 0, 0];
      expect(WalkerRules.encounterOdds(c, picks, 375, advantage: true), [0.0, 0.75, 0.25]);
      expect(WalkerRules.encounterOdds(c, picks, 375, advantage: false), [0.0, 0.0, 1.0]);
    });

    test('objetos: probabilidad exacta, el último siempre sale', () {
      expect(WalkerRules.itemOdds(c, 0), [0, 0, 0, 0, 0, 0, 0, 0, 0, 1]);
      final o = WalkerRules.itemOdds(c, 300); // Baya Aranja (50) y Poción
      expect(o[8], 0.5);
      expect(o[9], 0.5);
      for (final steps in [0, 300, 1000, 5000, 99999]) {
        expect(WalkerRules.itemOdds(c, steps).reduce((a, b) => a + b), closeTo(1, 1e-12));
      }
      // Con todos los pasos: Revivir 20 %, Cura Total 0,8·20 %…
      final all = WalkerRules.itemOdds(c, 5000);
      expect(all[0], closeTo(0.2, 1e-12));
      expect(all[1], closeTo(0.8 * 0.2, 1e-12));
    });

    test('pickEncounter y pickItem son coherentes con las probabilidades (muestreo)', () {
      final r = Random(3);
      final counts = [0, 0, 0];
      const picks = [1, 0, 0];
      for (var i = 0; i < 20000; i++) {
        final s = WalkerRules.pickEncounter(c, picks, 2000, advantage: false, rand: r.nextInt(100));
        counts[WalkerRules.chosenSlots(picks).indexOf(s)]++;
      }
      expect(counts[0] / 20000, closeTo(0.70, 0.02));
      expect(counts[1] / 20000, closeTo(0.05, 0.01));
      var potions = 0;
      for (var i = 0; i < 20000; i++) {
        if (WalkerRules.pickItem(c, 300, () => r.nextInt(100)).item == 17) potions++;
      }
      expect(potions / 20000, closeTo(0.5, 0.02));
    });

    test('combate: probabilidades de captura (tabla de Cave of Dragonflies)', () {
      expect(RadarBattle.catchChance(4), closeTo(0.1756, 0.0005));
      expect(RadarBattle.catchChance(3), closeTo(0.2875, 0.0005));
      expect(RadarBattle.catchChance(2), closeTo(0.4930, 0.0005));
      expect(RadarBattle.catchChance(1), closeTo(0.9127, 0.0005));
      for (final o in RadarBattle.wildOdds.values) {
        expect(o.reduce((a, b) => a + b), 100);
      }
    });

    test('combate: reglas de cada turno', () {
      int ok() => 0; // todos los controles salen bien
      // Ambos atacan: el salvaje pierde 1 y el Pokémon que pasea 1.
      var b = RadarBattle();
      b.turn(WalkerAction.attack, rand: 0, shakes: ok); // rand 0 → el salvaje ataca
      expect((b.wildHp, b.walkerHp, b.state), (3, 3, WildState.hit));
      // Ataco y el salvaje esquiva (rand 50 en Hit: 40 ataca, 30 esquiva): contraataque.
      b = RadarBattle(state: WildState.hit);
      b.turn(WalkerAction.attack, rand: 50, shakes: ok);
      expect((b.wildHp, b.walkerHp, b.state), (4, 3, WildState.counterattack));
      // Ataco y huye (rand 99): golpe crítico de 2 PS y contraataque de 1.
      b = RadarBattle();
      b.turn(WalkerAction.attack, rand: 99, shakes: ok);
      expect((b.wildHp, b.walkerHp, b.state), (2, 3, WildState.criticalHit));
      // Esquivo y huye: se escapa.
      b = RadarBattle();
      expect(b.turn(WalkerAction.evade, rand: 99, shakes: ok), BattleEnd.fled);
      // Esquivo y ataca (contraataque mío).
      b = RadarBattle();
      b.turn(WalkerAction.evade, rand: 0, shakes: ok);
      expect((b.wildHp, b.walkerHp, b.state), (3, 4, WildState.hit));
      // Ambos esquivan: pausa.
      b = RadarBattle();
      b.turn(WalkerAction.evade, rand: 50, shakes: ok);
      expect((b.wildHp, b.walkerHp, b.state), (4, 4, WildState.staredown));
      // Capturar a 1 PS con los tres controles bien: capturado; si falla uno, el ball se abre.
      b = RadarBattle(wildHp: 1);
      expect(b.turn(WalkerAction.catchIt, rand: 0, shakes: ok), BattleEnd.caught);
      b = RadarBattle(wildHp: 1);
      expect(b.turn(WalkerAction.catchIt, rand: 0, shakes: () => 99), BattleEnd.brokeFree);
    });

    test('combate: tasa de captura simulada a 4 y 1 PS', () {
      final r = Random(11);
      int caught(int hp) {
        var n = 0;
        for (var i = 0; i < 20000; i++) {
          final b = RadarBattle(wildHp: hp);
          if (b.turn(WalkerAction.catchIt, rand: 0, shakes: () => r.nextInt(100)) == BattleEnd.caught) n++;
        }
        return n;
      }

      expect(caught(4) / 20000, closeTo(0.1756, 0.015));
      expect(caught(1) / 20000, closeTo(0.9127, 0.015));
    });

    test('radar de objetos: primer fallo da pista y el segundo termina', () {
      var d = Dowsing(0);
      expect(d.guess(1), DowsingResult.near);
      expect(d.guess(5), DowsingResult.over);
      expect(d.finished, isTrue);
      d = Dowsing(0);
      expect(d.guess(2), DowsingResult.far);
      expect(d.guess(0), DowsingResult.found);
      d = Dowsing(4);
      expect(d.guess(4), DowsingResult.found);
      expect(d.guess(0), DowsingResult.over);
      expect(Dowsing.isNear(0, 4), isTrue); // diagonal
      expect(Dowsing.isNear(0, 2), isFalse);
      expect(Dowsing.isNear(3, 3), isFalse);
    });
  });

  group('captura (PID, PS y datos de origen del Pokéwalker)', () {
    test('PID: nunca variocolor, con la naturaleza y el género de la ruta', () {
      final r = Random(5);
      for (var i = 0; i < 3000; i++) {
        final tid = r.nextInt(65536), sid = r.nextInt(65536);
        final course = WalkerCourses.byId(r.nextInt(27));
        final slot = course.slots[r.nextInt(6)];
        final t = WalkerTrainer(name: 'A', tid: tid, sid: sid, gender: 0, language: 2, version: 7);
        final pk = WalkerCapture.create(slot, t, now: DateTime(2026, 1 + i % 12, 1 + i % 28, i % 24, i % 60, i % 60), random: r);
        expect(pk.isShiny, isFalse, reason: 'shiny $tid $sid ${pk.pid}');
        expect(pk.gender, slot.gender);
        final ratio = GameDataTable.forGame(GameVersion.heartGoldSoulSilver).entry(slot.species)!.genderRatio;
        expect(WalkerCapture.pidFits(pk.pid, pk.nature, slot.gender, ratio), isTrue, reason: '${slot.species} $tid $sid');
        expect(pk.nature, lessThan(24));
      }
    });

    test('Pokémon capturado: ruta 0, ranura 0 (Kangaskhan ♀ nv. 8)', () {
      const t = WalkerTrainer(name: 'Rigo', tid: 7427, sid: 31337, gender: 0, language: 7, version: 8);
      final pk = WalkerCapture.create(WalkerCourses.byId(0).slots[0], t, now: DateTime(2026, 12, 1, 9, 30, 15), random: Random(1));
      expect(pk.species, 115);
      expect(pk.level, 8);
      expect(pk.gender, 1);
      expect(pk.ball, 4);
      expect(pk.metLocation, 233);
      expect(pk.metLevel, 8);
      expect(pk.version, 8);
      expect(pk.tid, 7427);
      expect(pk.sid, 31337);
      expect(pk.otName, 'Rigo');
      expect(pk.nickname, Species.name(115, SpeciesLanguage.es).toUpperCase());
      expect(pk.isNicknamed, isFalse);
      expect(pk.moves, [4, 43, 252, 0]);
      expect([for (var i = 0; i < 3; i++) pk.pp(i)], [MoveData.basePp(4, '4'), MoveData.basePp(43, '4'), MoveData.basePp(252, '4')]);
      expect(pk.pp(3), 0);
      expect(pk.isShiny, isFalse);
      expect(pk.metDate, DateTime(2026, 12, 1));
      expect(pk.friendship, WalkerCourses.byId(0).slots[0].baseFriendship);
      expect(pk.evs, everyElement(0));
    });

    test('PS: dos rand() de la semilla de la hora, como el Pokéwalker (sin Stroll)', () {
      final seed = WalkerCapture.seedNoStroll(DateTime(2026, 12, 1, 9, 30, 15));
      expect(seed >> 24, ((12 * 1) + 30 + 15) & 0xFF);
      expect((seed >> 16) & 0xFF, 9);
      expect(seed & 0xFFFF, 26);
      final r = Lcrng(seed);
      final lo = r.next15(), hi = r.next15();
      expect(WalkerCapture.iv32(seed), (hi << 15) | lo);
      final pk = WalkerCapture.create(WalkerCourses.byId(3).slots[0], const WalkerTrainer(name: 'A', tid: 1, sid: 2, gender: 0, language: 2, version: 7),
          now: DateTime(2026, 12, 1, 9, 30, 15), random: Random(1));
      expect(pk.ivs, [lo & 31, (lo >> 5) & 31, (lo >> 10) & 31, (hi >> 5) & 31, (hi >> 10) & 31, hi & 31]);
    });

    test('la legalidad de pkcore también los da por buenos (lugar «Pokéwalker» y movimientos especiales)', () {
      const t = WalkerTrainer(name: 'Rigo', tid: 7427, sid: 31337, gender: 0, language: 2, version: 7);
      var n = 0;
      for (final c in WalkerCourses.all) {
        for (final s in c.slots) {
          final pk = WalkerCapture.create(s, t, now: DateTime(2026, 12, 1, 10, n % 60, 5), random: Random(n++));
          expect(Legality.check(pk, GameVersion.heartGoldSoulSilver), isEmpty, reason: '${c.nameEn} ${s.species}');
        }
      }
      expect(EncounterTables.locationName(7, 233, DataLanguage.en), 'Pokéwalker');
    });

    test('Pikachu nv. 10 y Geodude nv. 8 conservan 20 PP en el cuarto hueco vacío', () {
      const t = WalkerTrainer(name: 'A', tid: 1, sid: 2, gender: 0, language: 2, version: 7);
      final yellow = WalkerCourses.byId(22); // Yellow Forest: Pikachu
      final pika = yellow.slots.firstWhere((s) => s.level == 10 && s.moves[3] == 0);
      expect(WalkerCapture.create(pika, t, now: DateTime(2026, 1, 1), random: Random(1)).pp(3), 20);
      final geo = WalkerCourses.byId(2).slots.firstWhere((s) => s.species == 74);
      expect(WalkerCapture.create(geo, t, now: DateTime(2026, 1, 1), random: Random(1)).pp(3), 20);
      expect(WalkerCapture.create(WalkerCourses.byId(0).slots[0], t, now: DateTime(2026, 1, 1), random: Random(1)).pp(3), 0);
    });
  });

  group('sesión (JSON del Arca)', () {
    test('codifica y decodifica sin perder nada', () {
      final raw = _withWalkerBlock(_save(), watts: 1240, mask: 0x3);
      final s = _begin(raw, course: 1)
        ..steps = 6412
        ..radarUses = 2
        ..dowsingUses = 1
        ..source = WalkStepSource.sensor
        ..lastRaw = 10000;
      s.captures.add(WalkCapture(
          WalkerCapture.create(s.course.slots[4], s.trainer, now: DateTime(2026, 12, 1, 12), random: Random(2)), DateTime(2026, 12, 1, 12), 4));
      s.items.addAll([17, 150]);
      final back = WalkSession.decode(s.encode());
      expect(back.encode(), s.encode());
      expect(back.id, s.id);
      expect(back.steps, 6412);
      expect(back.wattsEarned, 320);
      expect(back.wattsSpent, 2 * 10 + 3);
      expect(back.wattsLeft, 297);
      expect(back.captures.single.pk.toFile(), s.captures.single.pk.toFile());
      expect(back.items, [17, 150]);
      expect(back.walker.toFile(), s.walker.toFile());
      expect(back.trainer.name, 'Rigo');
      expect(back.picks, s.picks);
      expect(back.course.nameEn, 'Noisy Forest');
    });

    test('rechaza lo que no es un paseo o es de una versión futura', () {
      expect(() => WalkSession.decode('{"schema":"otra-cosa"}'), throwsFormatException);
      expect(() => WalkSession.decode('[]'), throwsA(anything));
      final j = _begin(_save()).toJson()..['schemaVersion'] = 99;
      expect(() => WalkSession.decode(_json(j)), throwsFormatException);
    });

    test('contador del teléfono: suma el aumento, tolera reinicios; HealthKit: total que nunca baja', () {
      final s = _begin(_save());
      final now = DateTime(2026, 12, 1, 11);
      expect(s.applyCounter(5000, now), 0); // primera lectura: solo referencia
      expect(s.applyCounter(5120, now), 120);
      expect(s.applyCounter(5120, now), 0);
      expect(s.applyCounter(80, now), 80); // el teléfono se reinició
      expect(s.steps, 200);
      s.applyTotal(150, now);
      expect(s.steps, 200);
      s.applyTotal(900, now);
      expect(s.steps, 900);
      expect(s.stepsToNextWatt, 20);
      s.applyTotal(913, now);
      expect(s.stepsToNextWatt, 7);
    });
  });

  group('ida y vuelta sobre un save HGSS (leer → pasear → escribir → releer)', () {
    test('inspect: entrenador, vatios, rutas y Pokémon', () {
      final info = WalkStart.inspect(_withWalkerBlock(_save(), watts: 250), versionId: 8);
      expect(info.trainer.name, 'Rigo');
      expect(info.trainer.tid, 7427);
      expect(info.trainer.sid, 31337);
      expect(info.trainer.version, 8);
      expect(info.watts, 250);
      expect([for (final c in info.courses) c.id], [0, 1, 2, 3]); // 0, 0, 50 y 200 vatios
      expect(info.candidates.length, 2);
      expect(info.candidates.first.pk.species, 157);
    });

    test('solo HGSS', () {
      expect(() => WalkStart.inspect(SyntheticSaves.gen4(layout: Gen4Layout.pt)), throwsA(isA<SaveEditException>()));
      expect(WalkStart.supports(GameVersion.platinum), isFalse);
    });

    test('begin elige un Pokémon de cada grupo y no toca los bytes de la copia', () {
      final raw = _withWalkerBlock(_save());
      final copy = Uint8List.fromList(raw);
      final s = _begin(raw);
      expect(raw, copy);
      expect(s.picks.length, 3);
      expect(s.picks.every((p) => p == 0 || p == 1), isTrue);
      expect(s.walker.species, 157);
      expect((s.originBox, s.originSlot), (-1, 0));
      expect(() => _begin(raw, course: 5), throwsA(isA<SaveEditException>())); // Dim Cave: sin vatios
    });

    test('volver: EXP, nivel, amistad, vatios, pasos, capturas, objetos y rutas', () {
      final raw = _withWalkerBlock(_save(), watts: 1240, steps: 100000);
      final before = SaveEditor.open(raw);
      final w0 = before.get(const SlotRef.party(0))!;
      final course = WalkerCourses.byId(1);
      final s = _begin(raw, course: 1)
        ..steps = 6412
        ..radarUses = 1
        ..dowsingUses = 2;
      const t = WalkerTrainer(name: 'Rigo', tid: 7427, sid: 31337, gender: 0, language: 2, version: 7);
      s.captures
        ..add(WalkCapture(WalkerCapture.create(course.slots[4], t, now: DateTime(2026, 12, 1, 12), random: Random(1)), DateTime(2026, 12, 1, 12), 4))
        ..add(WalkCapture(WalkerCapture.create(course.slots[5], t, now: DateTime(2026, 12, 1, 12, 1), random: Random(2)), DateTime(2026, 12, 1, 12, 1), 5));
      s.items.addAll([150, 150, 17]); // 2 Bayas Zidra… (150 Baya Safre) y una Poción

      final plan = WalkReturn.plan(raw, s);
      expect(plan.ok, isTrue, reason: '${plan.problems}');
      final r = WalkReturn.apply(raw, s, now: DateTime(2026, 12, 1, 20));
      final after = SaveEditor.open(r.bytes);
      expect(after.integrityIssues, isEmpty);

      // El Pokémon que paseó: sigue en su hueco, con 1 EXP por paso (como mucho hasta el siguiente nivel).
      final w1 = after.get(const SlotRef.party(0))!;
      final toNext = Species.expForLevel(157, w0.level + 1) - w0.exp;
      expect(w1.exp, w0.exp + (6412 < toNext ? 6412 : toNext));
      expect(w1.pid, w0.pid);
      expect(w1.moves, w0.moves, reason: 'no aprende movimientos al subir de nivel');
      expect(w1.species, 157, reason: 'no evoluciona');
      expect(w1.friendship, WalkerRules.friendshipAfter(w0.friendship, 6412, leveledUp: w1.level > w0.level));
      expect(plan.walkerAt, const SlotRef.party(0));

      // Capturas en los primeros huecos libres de la caja 1.
      expect(r.plan.captures.map((c) => (c.ref.box, c.ref.slot)), [(0, 0), (0, 1)]);
      expect(r.plan.boxesUsed, {1});
      expect(after.get(const SlotRef.box(0, 0))!.metLocation, 233);
      expect(after.get(const SlotRef.box(0, 1))!.species, course.slots[5].species);
      // Pokédex: capturadas.
      expect(after.pokedex!.isCaught(course.slots[4].species), isTrue);

      // Objetos y bolsillos.
      int count(int item) => after.readInventory()!.expand((p) => p.items).where((e) => e.item == item).fold(0, (a, e) => a + e.count);
      expect(count(150), 2);
      expect(count(17), 1);
      expect(r.plan.items.map((i) => i.item), [150, 150, 17]);
      expect(r.plan.items.first.pouch, 'Berries');

      // Vatios (320 ganados − 10 − 6) y pasos en los campos del juego; ya no son 1 240.
      final wb = after.pokewalker!;
      expect(wb.watts, 1240 + 320 - 16);
      expect(wb.steps, 100000 + 6412);
      // 100 000 pasos = 5 000 W acumulados: todas las rutas de vatios previas a la Pokédex Nacional.
      expect(r.plan.newCourses, [0, 1, 2, 3, 4, 5, 6, 7]);
      // Antes del paseo (1 240 W y 100 000 pasos = 5 000 W acumulados) ya se podían usar todas esas: nada que anunciar.
      expect(r.plan.announcedCourses, isEmpty);
      for (final id in r.plan.newCourses) {
        expect(wb.courseUnlocked(id), isTrue);
      }

      // Nada más cambió: la copia original no se modificó y el resto del save coincide.
      expect(SaveEditor.open(raw).get(const SlotRef.party(0))!.exp, w0.exp);
      expect(after.readTrainer().name, 'Rigo');
      expect(after.get(const SlotRef.party(1))!.toFile(), before.get(const SlotRef.party(1))!.toFile());
    });

    test('rutas nuevas: solo se anuncian las que antes no estaban disponibles', () {
      final raw = _save();
      final s = _begin(raw)..steps = 6412; // 320 W de golpe
      final plan = WalkReturn.plan(raw, s);
      expect(plan.newCourses, [0, 1, 2, 3], reason: 'las de 0, 50 y 200 W (el save no tiene ninguna bandera)');
      expect(plan.announcedCourses, [2, 3], reason: 'las de 0 W ya se podían elegir');
    });

    test('la EXP de caja y de equipo coincide con el nivel y las estadísticas de equipo se actualizan', () {
      final raw = _withWalkerBlock(_save());
      final s = _begin(raw)..steps = 1000000;
      final r = WalkReturn.apply(raw, s);
      final w = SaveEditor.open(r.bytes).get(const SlotRef.party(0))!;
      expect(w.level, 39);
      expect(w.partyStats[0], greaterThan(SaveEditor.open(raw).get(const SlotRef.party(0))!.partyStats[0]));
      expect(r.plan.leveledUp, isTrue);
      expect((r.plan.levelBefore, r.plan.levelAfter), (38, 39));
    });

    test('sin caja libre no se escribe nada y se explica el motivo', () {
      final ed = SaveEditor.open(_save());
      final filler = ed.get(const SlotRef.party(1))!;
      for (var b = 0; b < ed.boxCount; b++) {
        for (var i = 0; i < ed.boxSlotCount; i++) {
          ed.set(SlotRef.box(b, i), filler);
        }
      }
      final raw = ed.build();
      final s = _begin(raw)..steps = 500;
      const t = WalkerTrainer(name: 'Rigo', tid: 7427, sid: 31337, gender: 0, language: 2, version: 7);
      s.captures.add(WalkCapture(WalkerCapture.create(s.course.slots[4], t, now: DateTime(2026), random: Random(1)), DateTime(2026), 4));
      final plan = WalkReturn.plan(raw, s);
      expect(plan.ok, isFalse);
      expect(plan.problems.single.problem, WalkProblem.noBoxSpace);
      expect(() => WalkReturn.apply(raw, s), throwsA(isA<SaveEditException>()));
    });

    test('bolsillo lleno (999) o sin hueco: se bloquea', () {
      final ed = SaveEditor.open(_save());
      final pouches = ed.readInventory()!;
      final med = pouches.firstWhere((p) => p.legalItems.contains(17));
      ed.writeInventory([med.withItems(const [InventoryItem(17, 999)])]);
      final raw = ed.build();
      final s = _begin(raw)..items.add(17);
      expect(WalkReturn.plan(raw, s).problems.single.problem, WalkProblem.pouchFull);
      // Bolsillo sin hueco libre.
      final ed2 = SaveEditor.open(_save());
      final full = ed2.readInventory()!.firstWhere((p) => p.type == 'Berries');
      ed2.writeInventory([full.withItems([for (var i = 0; i < full.capacity; i++) InventoryItem(full.legalItems[i], 1)])]);
      final s2 = _begin(ed2.build())..items.add(150);
      expect(WalkReturn.plan(ed2.build(), s2).ok, isTrue, reason: 'la Baya ya existe: solo suma 1');
      final berries = full.legalItems.where((i) => i != 150).take(full.capacity).toList();
      final ed3 = SaveEditor.open(_save());
      ed3.writeInventory([full.withItems([for (final i in berries) InventoryItem(i, 1)])]);
      final raw3 = ed3.build();
      final plan3 = WalkReturn.plan(raw3, _begin(raw3)..items.add(150));
      expect(plan3.ok || plan3.problems.single.problem == WalkProblem.pouchFull, isTrue);
    });

    test('otro entrenador, Pokémon ausente, paseo ya entregado y juego distinto', () {
      final raw = _withWalkerBlock(_save());
      final s = _begin(raw);
      final other = SyntheticSaves.gen4(
          layout: Gen4Layout.hgss, trainer: const SynthTrainer(name: 'Otro', tid: 1, sid: 2), party: const [SynthMon(157, level: 38)]);
      final probs = WalkReturn.plan(other, s).problems.map((p) => p.problem).toSet();
      expect(probs, containsAll([WalkProblem.otherTrainer, WalkProblem.walkerMissing]));
      expect(WalkReturn.plan(SyntheticSaves.gen4(layout: Gen4Layout.pt), s).problems.single.problem, WalkProblem.notHgss);
      s.status = WalkStatus.returned;
      expect(WalkReturn.plan(raw, s).problems.map((p) => p.problem), contains(WalkProblem.alreadyReturned));
    });

    test('si el Pokémon cambió de hueco (se movió a una caja), se encuentra y se actualiza ahí', () {
      final raw = _withWalkerBlock(_save());
      final s = _begin(raw);
      final ed = SaveEditor.open(raw);
      ed.swap(const SlotRef.party(0), const SlotRef.box(2, 5));
      final moved = ed.build();
      final plan = WalkReturn.plan(moved, s..steps = 100);
      expect(plan.ok, isTrue);
      expect(plan.walkerAt, const SlotRef.box(2, 5));
    });

    test('copia dañada: no se empieza un paseo', () {
      final raw = _withWalkerBlock(_save());
      final bad = Uint8List.fromList(raw)..[Gen4Layout.partitionSize + 0x100] ^= 0xFF;
      expect(() => WalkStart.begin(bad, walkerAt: const SlotRef.party(0), courseId: 0, snapshotSha256: 'a', saveKey: 'k'), throwsA(anything));
    });

    test('rutas disponibles: por vatios, Pokédex Nacional y banderas del save', () {
      expect(WalkReturn.availableCourses(0, 0, false).map((c) => c.id), [0, 1]);
      expect(WalkReturn.availableCourses(3000, 0, false).map((c) => c.id), [0, 1, 2, 3, 4, 5, 6, 7]);
      expect(WalkReturn.availableCourses(99999, 0, false).length, 8);
      expect(WalkReturn.availableCourses(99999, 0, true).length, 19, reason: 'la de 100 000 W no se alcanza con el saldo');
      expect(WalkReturn.availableCourses(WalkReturn.effectiveWatts(500, 2000000), 0, true).length, 20, reason: 'sí con los vatios acumulados');
      expect(WalkReturn.availableCourses(0, 1 << 22, false).map((c) => c.id), [0, 1, 22]); // evento ya desbloqueado
    });
  });
}

String _json(Map<String, Object?> j) => jsonEncode(j);
