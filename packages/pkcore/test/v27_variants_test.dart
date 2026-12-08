import 'dart:io' as io;
import 'dart:math';

import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

import 'v27_common.dart';

/// Variantes vinculadas (2.7): el mismo Pokémon en varias partidas recibe lo que ganó en otra.
///
/// Con `V27_ORACLE_OUT=<carpeta>` escribe (para `tool/check_v27_pkhex.sh`) cada versión actualizada releída de
/// su save (`vs_*`) y la versión de la que sale la mejora (`vssrc_*`).
const _routes = <(String, String)>[
  ('e', 'pt'), ('frlg', 'hgss'), ('pt', 'b2w2'), ('hgss', 'b2w2'), ('b2w2', 'xy'), ('b2w2', 'oras'),
  ('xy', 'usum'), ('oras', 'usum'), ('usum', 'swsh'), ('usum', 'sv'), ('swsh', 'sv'), ('sv', 'swsh'), ('bdsp', 'sv'),
];

/// Mejora «jugada» de un Pokémon: sube de nivel, gana EVs, cintas válidas y puntos de concurso.
Pkm improve(Pkm pk, GameVersion game) {
  final p = pk.clone()..dataGame = game;
  final lvl = min(100, p.level + 9);
  p.exp = Species.expForLevel(p.species, lvl);
  if (!p.format.isGameBoy) p.setEvs([252, 252, 6, 0, 0, 0]);
  // Estadísticas de concurso máximas (con brillo máximo, siempre coherentes) solo en Pokémon de origen Gen 3/4.
  final origin = OriginGames.generation(p.version) ?? 0;
  if (p.hasContestStats && (origin == 3 || origin == 4)) {
    for (var i = 0; i < 6; i++) {
      p.setContestStat(i, 255);
    }
  }
  // Una cinta sencilla que el juego da a cualquier Pokémon con esfuerzo máximo.
  final effort = Ribbons.info('RibbonEffort');
  if (effort != null && Ribbons.forFormat(p.format).any((r) => r.key == effort.key) && Ribbons.isObtainable(p, effort)) Ribbons.set(p, 'RibbonEffort', 1);
  p.refreshPartyStats();
  p.refreshChecksum();
  return p;
}

void main() {
  final out = io.Platform.environment['V27_ORACLE_OUT'];
  var groupsWithChanges = 0, ribbonGains = 0;

  test('señas: mismo EC/PID y entrenador; Gen 1/2 y huevos no se vinculan', () {
    final (g, raw) = v27Saves(trainerA)['pt']!;
    final ed = SaveEditor.open(filled(raw));
    final a = ed.get(boxRefs(ed, 1).first)!;
    final b = a.clone();
    expect(Variants.keyOf(a), Variants.keyOf(b));
    b.otName = 'OTRO';
    expect(Variants.keyOf(a), isNot(Variants.keyOf(b)));
    final c = a.clone()..sid = a.sid ^ 1;
    expect(Variants.keyOf(a), isNot(Variants.keyOf(c)));
    final gb = SaveEditor.open(filled(v27Saves(trainerA)['rb']!.$2)).get(const SlotRef.box(0, 0));
    if (gb != null) expect(Variants.keyOf(gb), isNull);
    expect(g, GameVersion.platinum);
  });

  test('un grupo de una sola versión no es una variante', () {
    final (g, raw) = v27Saves(trainerA)['e']!;
    final ed = SaveEditor.open(filled(raw));
    final all = [
      for (final r in boxRefs(ed, 10)) VariantMember(ref: r, pk: ed.get(r)!, game: g, label: 'e'),
    ];
    expect(Variants.group(all), isEmpty);
  });

  for (final (s, d) in _routes) {
    test('variantes $s → $d: lo que gana una versión se pasa a la otra, legal', () {
      final all = v27Saves(trainerA);
      final (sg, sraw) = all[s]!;
      final (dg, draw) = all[d]!;
      // El mismo entrenador en las dos partidas.
      final srcBytes = filled(sraw);
      final se = SaveEditor.open(srcBytes);
      final refs = boxRefs(se, 12, step: 3);
      final dst = SaveEditor.open(draw);
      final plan = BatchTransfer.plan(src: se, fromGame: sg, refs: refs, dst: dst, toGame: dg, move: false, language: 2, today: DateTime(2026, 11, 30), random: Random(5));
      if (plan.ready.isEmpty) return;
      final dstBytes = BatchTransfer.apply(plan, srcBytes, draw, move: false).destination;
      final de = SaveEditor.open(dstBytes);
      // Versión de origen mejorada (el jugador siguió jugando en esa partida).
      final srcImproved = SaveEditor.open(srcBytes);
      final members = <VariantMember>[];
      final updatedSrc = <SlotRef, Pkm>{};
      for (final i in plan.ready) {
        final pk = improve(se.get(i.from)!, sg);
        updatedSrc[i.from] = pk;
        srcImproved.set(i.from, pk);
        members.add(VariantMember(ref: ('s', i.from), pk: srcImproved.get(i.from)!, game: sg, label: 'src'));
        members.add(VariantMember(ref: ('d', i.target!), pk: de.get(i.target!)!, game: dg, label: 'dst'));
      }
      final groups = Variants.group(members);
      expect(groups.length, plan.ready.length, reason: 'cada Pokémon copiado se vincula con su original');
      final dstOut = SaveEditor.open(dstBytes);
      var k = 0;
      for (final g in groups) {
        final vp = Variants.plan(g);
        final up = vp.updates.firstWhere((u) => (u.member.ref as (String, SlotRef)).$1 == 'd');
        if (up.changed) groupsWithChanges++;
        ribbonGains += up.changes.where((c) => c.field == VariantField.ribbons).length;
        // Lo que se pasa al destino no deja nada ilegal que no lo estuviera ya.
        if (up.updated != null) {
          final before = Legality.check(up.member.pk, dg).where((x) => x.severity == LegalitySeverity.warning).length;
          final after = Legality.check(up.updated!, dg).where((x) => x.severity == LegalitySeverity.warning).length;
          expect(after, lessThanOrEqualTo(before), reason: '$s→$d ${up.member.pk.species}');
          expect(up.updated!.level, greaterThanOrEqualTo(up.member.pk.level));
          dstOut.set((up.member.ref as (String, SlotRef)).$2, up.updated);
        }
        // La versión de origen no pierde nada: ya es la mejor.
        final upSrc = vp.updates.firstWhere((u) => (u.member.ref as (String, SlotRef)).$1 == 's');
        for (final c in upSrc.changes) {
          expect(c.field, isNot(VariantField.level));
        }
      }
      final re = SaveEditor.open(dstOut.build());
      if (out != null) {
        for (final g in groups) {
          final up = Variants.plan(g).updates.firstWhere((u) => (u.member.ref as (String, SlotRef)).$1 == 'd');
          if (!up.changed) continue;
          final pk = re.get((up.member.ref as (String, SlotRef)).$2)!;
          io.File('$out/vs_${s}_${d}_${k}_${pk.species}.${pk.format.extension}').writeAsBytesSync(pk.toFile());
          final sp = srcImproved.get((g.members.first.ref as (String, SlotRef)).$2)!;
          io.File('$out/vssrc_${s}_${d}_${k}_${sp.species}.${sp.format.extension}').writeAsBytesSync(sp.toFile());
          k++;
        }
      }
    });
  }

  test('hacia una generación anterior solo pasa lo que el formato guarda y deja legal', () {
    final all = v27Saves(trainerA);
    final (pg, praw) = all['pt']!;
    final (xg, xraw) = all['xy']!;
    // Un Pokémon de Platino que se copió a X/Y; en X/Y gana cintas, EVs y nivel; Platino debe recibirlo si cabe.
    final pe = SaveEditor.open(filled(praw));
    final ref = boxRefs(pe, 1).first;
    final dst = SaveEditor.open(xraw);
    final plan = BatchTransfer.plan(src: pe, fromGame: pg, refs: [ref], dst: dst, toGame: xg, move: false, language: 2, today: DateTime(2026, 11, 30), random: Random(5));
    expect(plan.ready, isNotEmpty);
    final xe = SaveEditor.open(BatchTransfer.apply(plan, pe.build(), xraw, move: false).destination);
    final xpk = improve(xe.get(plan.ready.single.target!)!, xg);
    Ribbons.giveAllValid(xpk); // cintas de Gen 6 que Gen 4 no guarda
    final g = VariantGroup('k', [
      VariantMember(ref: 'p', pk: pe.get(ref)!, game: pg, label: 'Platino'),
      VariantMember(ref: 'x', pk: xpk, game: xg, label: 'X/Y'),
    ]);
    final vp = Variants.plan(g);
    final up = vp.updates.first;
    // Lo que no cabe en Gen 4 no se pasa y se explica; lo que cabe y es legal sí.
    expect(up.skipped.every((s) => s.reason == 'format' || s.reason == 'legality'), isTrue);
    if (up.updated != null) {
      expect(Legality.check(up.updated!, pg).where((x) => x.severity == LegalitySeverity.warning).length,
          lessThanOrEqualTo(Legality.check(pe.get(ref)!, pg).where((x) => x.severity == LegalitySeverity.warning).length));
    }
  });

  tearDownAll(() {
    expect(groupsWithChanges, greaterThan(30), reason: 'las rutas actualizan Pokémon');
    expect(ribbonGains, greaterThan(0), reason: 'se pasan cintas');
  });
}
