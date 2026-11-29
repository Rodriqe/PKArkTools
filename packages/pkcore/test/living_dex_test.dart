import 'dart:io' as io;
import 'dart:math';
import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';
import 'package:test/test.dart';

/// Generador de Living Dex.
///
/// Con `LIVINGDEX_OUT=<carpeta>` genera la Living Dex completa (normal y
/// variocolor, dos entrenadores) en saves sintéticos de un juego por versión y
/// escribe cada Pokémon leído de vuelta del save como archivo suelto, para
/// comprobarlo con el oráculo PKHeX (`tool/check_living_dex_pkhex.sh`).
const _trainers = [
  (SynthTrainer(name: 'Prueba', tid: 4242, sid: 31337, gender: 1), 7, false),
  (SynthTrainer(name: 'Tester', tid: 60123, sid: 999, gender: 0), 2, true),
];

SynthTrainer _v(SynthTrainer t, int? v) =>
    SynthTrainer(name: t.name.length > 7 && v != null && v < 10 ? t.name.substring(0, 7) : t.name, tid: t.tid, sid: t.sid, gender: t.gender, versionId: v);

/// Saves sintéticos vacíos por juego (código corto, juego, bytes).
List<(String, GameVersion, Uint8List)> syntheticSaves(SynthTrainer t) {
  SynthTrainer gb(SynthTrainer t) => SynthTrainer(name: t.name.toUpperCase().substring(0, min(7, t.name.length)), tid: t.tid, gender: t.gender);
  return [
    ('rb', GameVersion.redBlue, SyntheticSaves.gen1(trainer: gb(t))),
    ('c', GameVersion.crystal, SyntheticSaves.gen2(crystal: true, trainer: gb(t))),
    ('e', GameVersion.emerald, SyntheticSaves.gen3(trainer: t)),
    ('frlg', GameVersion.fireRedLeafGreen, SyntheticSaves.gen3(game: GameVersion.fireRedLeafGreen, trainer: t)),
    ('pt', GameVersion.platinum, SyntheticSaves.gen4(layout: Gen4Layout.pt, trainer: t)),
    ('hgss', GameVersion.heartGoldSoulSilver, SyntheticSaves.gen4(layout: Gen4Layout.hgss, trainer: t)),
    ('b2w2', GameVersion.black2White2, SyntheticSaves.gen5(layout: Gen5Layout.b2w2, trainer: _v(t, 22))),
    ('xy', GameVersion.xy, SyntheticSaves.ctr(layout: CtrLayout.xy, trainer: _v(t, 24))),
    ('oras', GameVersion.omegaRubyAlphaSapphire, SyntheticSaves.ctr(layout: CtrLayout.oras, trainer: _v(t, 26))),
    ('usum', GameVersion.ultraSunUltraMoon, SyntheticSaves.ctr(layout: CtrLayout.usum, trainer: _v(t, 32))),
    ('lgpe', GameVersion.letsGo, SyntheticSaves.letsGo(trainer: _v(t, 42))),
    ('swsh', GameVersion.swordShield, SyntheticSaves.swordShield(trainer: _v(t, 44))),
    ('bdsp', GameVersion.brilliantDiamondShiningPearl, SyntheticSaves.bdsp(trainer: t)),
    ('pla', GameVersion.legendsArceus, SyntheticSaves.legendsArceus(trainer: t)),
    ('sv', GameVersion.scarletViolet, SyntheticSaves.scarletViolet(trainer: _v(t, 50))),
    ('za', GameVersion.legendsZA, SyntheticSaves.legendsZA(trainer: t)),
    ('colo', GameVersion.colosseum, SyntheticSaves.colosseum(trainer: t)),
    ('xd', GameVersion.xd, SyntheticSaves.xd(trainer: t)),
  ];
}

void main() {
  final out = io.Platform.environment['LIVINGDEX_OUT'];

  test('tabla: todas las versiones de los juegos principales', () {
    for (final g in GameVersion.values) {
      if (g.isStorage) {
        expect(LivingDexDb.supports(g), isFalse, reason: '$g');
        continue;
      }
      expect(LivingDexDb.supports(g), isTrue, reason: '$g');
      for (final v in LivingDexDb.versionsOf(g)) {
        final rows = LivingDexDb.forVersion(v);
        // Colosseum/XD: pocos encuentros propios (el resto sale de origen GBA, ver el grupo siguiente).
        expect(rows.where((e) => e.creatable).length, greaterThan(g == GameVersion.xd ? 0 : (g == GameVersion.colosseum ? -1 : 100)), reason: '$g $v');
      }
    }
  });

  group('Colosseum y XD', () {
    LivingDexPlan planOf(Uint8List raw) => LivingDex.plan(SaveEditor.open(raw));
    final colo = planOf(SyntheticSaves.colosseum(trainer: _trainers[1].$1));
    final xd = planOf(SyntheticSaves.xd(trainer: _trainers[1].$1));

    test('plan: Gen 3 completa, nativos antes que origen GBA, capacidad de las cajas', () {
      for (final p in [colo, xd]) {
        expect(p.slots.map((s) => s.species).toSet().length, greaterThan(300));
        expect(p.slots.every((s) => s.species <= 386), isTrue);
        expect(p.slots.where((s) => s.gbaVersion != null), isNotEmpty);
        expect(p.slots.where((s) => s.shadow != null), isNotEmpty);
      }
      expect(colo.capacity, 90);
      expect(xd.capacity, 240);
      expect(colo.fits, isFalse);
      // Unown: las 28 letras (origen Rojo Fuego/Verde Hoja) y Deoxys en forma normal.
      expect(xd.slots.where((s) => s.species == 201).length, 28);
      expect(xd.slots.any((s) => s.species == 386 && s.form == 0), isTrue);
      // XD: Pokémon propios del juego (Poké Spot y estáticos) y oscuros purificados.
      expect(xd.slots.any((s) => s.entry != null && s.gbaVersion == null && s.species == 152), isTrue);
      expect(xd.slots.any((s) => s.shadow != null && s.species == 144), isTrue, reason: 'Articuno oscuro');
      // Los oscuros nunca son variocolor; con variocolor se usa el origen GBA si lo hay.
      expect(xd.slots.where((s) => s.shadow != null).every((s) => !s.canBeShiny && s.shinyLocked), isTrue);
    });

    test('generar: oscuros purificados, entrenador del save y origen GBA', () {
      final ed = SaveEditor.open(SyntheticSaves.xd(trainer: _trainers[1].$1));
      final plan = LivingDex.plan(ed);
      final res = LivingDex.apply(ed, plan, language: 2, random: Random(7));
      expect(res.written, 240);
      expect(res.left, isNotEmpty);
      final again = SaveEditor.open(ed.build());
      final t = again.readTrainer();
      var shadows = 0, gba = 0, own = 0;
      for (var b = 0; b < again.boxCount; b++) {
        for (var s = 0; s < again.boxSlotCount; s++) {
          final pk = again.get(SlotRef.box(b, s))!;
          expect(pk.tid, t.tid);
          expect(pk.sid, t.sid);
          expect(pk.otName, t.name);
          if (pk.gc!.shadowId != 0) {
            shadows++;
            expect(pk.gc!.isPurified, isTrue, reason: '${pk.species}');
            expect(pk.isShiny, isFalse);
          } else if (pk.version == 15) {
            own++;
          } else {
            gba++;
            expect([1, 2, 3, 4, 5], contains(pk.version));
          }
        }
      }
      expect(shadows, greaterThan(0));
      expect(gba, greaterThan(100));
      expect(own, greaterThan(0));
    });

    test('resumen: lo que no entra se explica', () {
      final ed = SaveEditor.open(SyntheticSaves.colosseum(trainer: _trainers[1].$1));
      final plan = LivingDex.plan(ed);
      final m = livingDexMissing(plan, LivingDex.apply(ed, plan, shiny: true, random: Random(5)));
      expect(m[LivingDexMissingReason.doesNotFit], isNotEmpty);
      expect(m[LivingDexMissingReason.eventOnly] ?? m[LivingDexMissingReason.notObtainable], isNotEmpty);
    });
  });

  test('formas: excluye las de combate e incluye regionales y cosméticas', () {
    final sv = LivingDexDb.forVersion(50);
    bool has(int s, int f) => sv.any((e) => e.species == s && e.form == f && e.creatable);
    expect(has(25, 0), isTrue);
    expect(has(26, 1), isTrue, reason: 'Raichu de Alola');
    expect(has(1006, 0) || has(1005, 0), isTrue);
    final battle = sv.where((e) => e.exclusion == LivingDexExclusion.battleOnly).map((e) => e.species).toSet();
    expect(battle, containsAll([648, 888]), reason: 'Meloetta danza, Zacian');
    final xy = LivingDexDb.forVersion(24);
    expect(xy.where((e) => e.species == 666 && e.creatable).length, greaterThanOrEqualTo(15), reason: 'Vivillon');
    final e = LivingDexDb.forVersion(4);
    expect(e.where((x) => x.species == 201 && x.creatable).length, 28, reason: 'Unown en Rojo Fuego');
  });

  test('formas cosméticas: Furfrou, Vivillon, Meowstic hembra, Unown y evoluciones por intercambio', () {
    LivingDexEntry? e(int v, int s, int f) =>
        LivingDexDb.forVersion(v).where((x) => x.species == s && x.form == f).firstOrNull;
    // X/Y: los cortes de Furfrou vuelven a la forma base en la caja; en USUL se guardan.
    expect(e(24, 676, 0)!.creatable, isTrue);
    expect(e(24, 676, 3)!.exclusion, LivingDexExclusion.boxReverts);
    expect(e(32, 676, 3)!.creatable, isTrue);
    // Vivillon: 18 dibujos con su región; Elegante y Poké Ball solo por evento.
    expect(LivingDexDb.forVersion(24).where((x) => x.species == 666 && x.creatable).length, 18);
    expect(e(24, 666, 19)!.exclusion, LivingDexExclusion.eventOnlyForm);
    // Meowstic hembra en Gen 6–7.
    expect(e(24, 678, 1)!.creatable, isTrue);
    expect(e(32, 678, 1)!.creatable, isTrue);
    // DBPR: las 28 letras de Unown y Alakazam (evolución por intercambio con su entrenador).
    expect(LivingDexDb.forVersion(48).where((x) => x.species == 201 && x.creatable).length, 28);
    expect(e(48, 65, 0)!.creatable, isTrue);
  });

  test('resumen: lo que no se generó agrupado por motivo', () {
    final ed = SaveEditor.open(SyntheticSaves.gen1(trainer: const SynthTrainer(name: 'RED')));
    final plan = LivingDex.plan(ed);
    final res = LivingDex.apply(ed, plan, shiny: true, random: Random(3));
    final m = livingDexMissing(plan, res);
    expect(m[LivingDexMissingReason.doesNotFit] ?? const [], isEmpty);
    final xy = SaveEditor.open(SyntheticSaves.ctr(layout: CtrLayout.xy, trainer: const SynthTrainer(name: 'Serena', versionId: 24)));
    final p2 = LivingDex.plan(xy);
    final m2 = livingDexMissing(p2, LivingDex.apply(xy, p2, shiny: true, random: Random(4)));
    expect(m2[LivingDexMissingReason.boxReverts], contains((676, 1)));
    expect(m2[LivingDexMissingReason.eventOnly], contains((666, 19)));
    expect(m2[LivingDexMissingReason.battleOnly], isNotEmpty);
    expect(m2[LivingDexMissingReason.shinyImpossible], isNotEmpty);
  });

  test('solo por evento (distribución terminada): míticos sin encuentro propio', () {
    expect(LivingDexDb.eventOnly(151), isTrue, reason: 'Mew (Isla Lejana exige el Mapa Viejo)');
    expect(LivingDexDb.eventOnly(385), isTrue, reason: 'Jirachi');
    expect(LivingDexDb.eventOnly(25), isFalse);
    expect(LivingDexDb.eventOnly(1019), isFalse, reason: 'no legendario');
    expect(LivingDexDb.eventOnly(150), isFalse, reason: 'Mewtwo estático');
  });

  group('generar en un save', () {
    for (final (code, _, raw) in syntheticSaves(_trainers[1].$1)) {
      test(code, () {
        final ed = SaveEditor.open(raw);
        final plan = LivingDex.plan(ed);
        expect(plan.slots, isNotEmpty);
        // Orden de la Pokédex nacional.
        for (var i = 1; i < plan.slots.length; i++) {
          final a = plan.slots[i - 1], b = plan.slots[i];
          expect(a.species < b.species || (a.species == b.species && a.form < b.form), isTrue, reason: '$code $i');
        }
        final res = LivingDex.apply(ed, plan, shiny: true, language: 2, random: Random(1));
        expect(res.written, min(plan.slots.length, plan.capacity));
        expect(res.left.length, max(0, plan.slots.length - plan.capacity));
        final again = SaveEditor.open(ed.build());
        final t = again.readTrainer();
        var n = 0, shiny = 0;
        for (var b = 0; b < again.boxCount; b++) {
          for (var s = 0; s < again.boxSlotCount; s++) {
            final pk = again.get(SlotRef.box(b, s));
            if (pk == null) continue;
            final slot = plan.slots[n++];
            expect((pk.species, LivingDexFactory.formOf(pk)), (slot.species, slot.form), reason: code);
            if (pk.isShiny) shiny++;
            if (slot.gift != null) continue; // eventos con OT/ID fijos
            if (!pk.format.isGameBoy) expect(pk.tid, t.tid, reason: '$code $pk');
            expect(pk.otName, t.name, reason: '$code ${pk.species}');
          }
        }
        expect(n, res.written);
        expect(shiny, greaterThan(res.written ~/ 2), reason: '$code: $shiny de ${res.written}');
      });
    }
  });

  test('Let\'s Go: fecha de recepción = fecha de encuentro con cualquier «hoy» y zona horaria', () {
    final days = [
      DateTime(2026, 11, 29, 23, 30), // UTC-3 de noche (el día UTC ya es el siguiente)
      DateTime.utc(2026, 11, 29, 10).add(const Duration(hours: 14)), // UTC+14
      DateTime(2028, 2, 29, 0, 5),
    ];
    for (final d in days) {
      final ed = SaveEditor.open(SyntheticSaves.letsGo(trainer: _v(_trainers[1].$1, 42)));
      final plan = LivingDex.plan(ed);
      final b = LivingDex.generate(ed, plan, today: d, random: Random(1));
      for (final pk in b.pokemon.take(60)) {
        expect([pk.data[0xCB], pk.data[0xCC], pk.data[0xCD]], [d.year - 2000, d.month, d.day], reason: '$d ${pk.species}');
        expect(pk.metDate, DateTime(d.year, d.month, d.day));
      }
    }
  });

  test('archivos para el oráculo PKHeX', skip: out == null ? 'sin LIVINGDEX_OUT' : null, () {
    io.Directory(out!).createSync(recursive: true);
    // Let's Go con distintos «hoy» (fecha de recepción coherente con la de encuentro).
    final days = [DateTime(2026, 11, 29, 23, 30), DateTime.utc(2026, 11, 29, 10).add(const Duration(hours: 14)), DateTime(2028, 2, 29, 0, 5)];
    for (var di = 0; di < days.length; di++) {
      final ed = SaveEditor.open(SyntheticSaves.letsGo(trainer: _v(_trainers[0].$1, 42)));
      final plan = LivingDex.plan(ed);
      final batch = LivingDex.generate(ed, plan, today: days[di], language: 2, random: Random(di));
      batch.edit().applyTo(ed);
      final again = SaveEditor.open(ed.build());
      for (var b = 0; b < again.boxCount; b++) {
        for (var sl = 0; sl < again.boxSlotCount; sl++) {
          final pk = again.get(SlotRef.box(b, sl));
          if (pk == null) continue;
          io.File('$out/ld_lgpeday${di}_0_${pk.species.toString().padLeft(4, '0')}_${pk.form}_${b * 100 + sl}.${pk.format.extension}').writeAsBytesSync(pk.toFile());
        }
      }
    }
    // Colosseum y XD: sus cajas no caben los 386, así que además se escribe el plan entero
    // (sin límite de cajas) para que PKHeX compruebe todos los huecos.
    for (var ti = 0; ti < _trainers.length; ti++) {
      final (st, lang, shiny) = _trainers[ti];
      for (final (code, game, raw) in syntheticSaves(st)) {
        if (!game.isColosseumOrXd) continue;
        final ed = SaveEditor.open(raw);
        final plan = LivingDex.plan(ed);
        final tr = ed.readTrainer();
        final kind = game == GameVersion.colosseum ? GcKind.ck3 : GcKind.xk3;
        var n = 0;
        for (var slot in plan.slots) {
          if (shiny && !slot.canBeShiny && slot.shinyFallback != null) slot = slot.shinyFallback!;
          final pk = LivingDex.create(slot, game, tr,
              version: plan.version, language: lang, shiny: shiny && slot.canBeShiny, random: Random(ti * 1000 + n));
          io.File('$out/ld_${code}full_${ti}_${pk.species.toString().padLeft(4, '0')}_${LivingDexFactory.formOf(pk)}_${n++}.${kind.extension}')
              .writeAsBytesSync(GcPkm.toFile(pk, kind));
        }
      }
    }
    for (var ti = 0; ti < _trainers.length; ti++) {
      final (st, lang, shiny) = _trainers[ti];
      for (final (code, _, raw) in syntheticSaves(st)) {
        final ed = SaveEditor.open(raw);
        final plan = LivingDex.plan(ed);
        LivingDex.apply(ed, plan, shiny: shiny, language: ed.format.isGameBoy ? 2 : lang, random: Random(ti));
        final again = SaveEditor.open(ed.build());
        for (var b = 0; b < again.boxCount; b++) {
          for (var s = 0; s < again.boxSlotCount; s++) {
            final pk = again.get(SlotRef.box(b, s));
            if (pk == null) continue;
            final name = 'ld_${code}_${ti}_${pk.species.toString().padLeft(4, '0')}_${LivingDexFactory.formOf(pk)}_${b * 100 + s}';
            if (pk.gc != null) {
              io.File('$out/$name.${pk.gc!.kind.extension}').writeAsBytesSync(GcPkm.toFile(pk, pk.gc!.kind));
              continue;
            }
            io.File('$out/$name.${pk.format.extension}').writeAsBytesSync(pk.toFile());
          }
        }
      }
    }
  });
}
