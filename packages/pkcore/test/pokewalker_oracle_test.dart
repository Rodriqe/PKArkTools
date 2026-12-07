import 'dart:convert';
import 'dart:io' as io;
import 'dart:math';
import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';
import 'package:test/test.dart';

/// Legalidad de lo que genera el Paseo, comprobada con el oráculo PKHeX (tools/pkhex_oracle):
///  * los Pokémon capturados: las 27 rutas × 6 ranuras × 3 entrenadores (otros TID/SID/idioma/género/versión);
///  * el Pokémon que pasea, tras volver (EXP, nivel y amistad actualizados), con 0 errores.
///
/// El oráculo hace falta (.NET y `.scratch/oracle-bin`, ver `tool/check_pokewalker_pkhex.sh`); sin él se omite.
/// `POKEWALKER_ORACLE_DLL` cambia la ruta del `PkhexOracle.dll`.
const _trainers = [
  WalkerTrainer(name: 'Prueba', tid: 4242, sid: 31337, gender: 1, language: 2, version: 7),
  WalkerTrainer(name: 'Tester', tid: 60123, sid: 999, gender: 0, language: 7, version: 8),
  WalkerTrainer(name: 'ABCDE', tid: 1, sid: 65535, gender: 0, language: 1, version: 7),
];

String? _oracleDll() {
  final env = io.Platform.environment['POKEWALKER_ORACLE_DLL'];
  final candidates = [?env, '../../.scratch/oracle-bin/PkhexOracle.dll'];
  for (final c in candidates) {
    if (io.File(c).existsSync()) return c;
  }
  return null;
}

bool _hasDotnet() {
  try {
    return io.Process.runSync('dotnet', ['--version']).exitCode == 0;
  } on Object {
    return false;
  }
}

/// Pasa [files] por `LegalityAnalysis` de PKHeX y devuelve nombre → (válido, avisos).
Map<String, ({bool valid, List<String> issues, String encounter})> _legal(Map<String, Uint8List> files) {
  final dir = io.Directory.systemTemp.createTempSync('pkwalker_oracle_');
  try {
    for (final e in files.entries) {
      io.File('${dir.path}/${e.key}').writeAsBytesSync(e.value);
    }
    final out = '${dir.path}/legal.jsonl';
    final r = io.Process.runSync('dotnet', [_oracleDll()!, 'legal', dir.path, out]);
    expect(r.exitCode, 0, reason: '${r.stderr}');
    final rows = <String, ({bool valid, List<String> issues, String encounter})>{};
    for (final l in io.File(out).readAsLinesSync()) {
      final j = jsonDecode(l) as Map<String, Object?>;
      rows[j['file'] as String] = (
        valid: j['valid'] == true,
        issues: [for (final i in (j['issues'] as List? ?? const [])) '$i', if (j['error'] != null) '${j['error']}'],
        encounter: '${j['encounter']}',
      );
    }
    return rows;
  } finally {
    dir.deleteSync(recursive: true);
  }
}

void main() {
  final skip = (_oracleDll() == null || !_hasDotnet()) ? 'sin oráculo PKHeX (tool/check_pokewalker_pkhex.sh)' : null;

  test('capturas: 27 rutas × 6 ranuras × 3 entrenadores, 0 inválidos para PKHeX', skip: skip, () {
    final files = <String, Uint8List>{};
    var n = 0;
    for (var ti = 0; ti < _trainers.length; ti++) {
      for (final c in WalkerCourses.all) {
        for (var s = 0; s < 6; s++) {
          // Fechas distintas: cambian la semilla de los PS.
          final now = DateTime(2026, 1 + (n % 12), 1 + (n * 7 % 28), n % 24, (n * 13) % 60, (n * 29) % 60);
          final pk = WalkerCapture.create(c.slots[s], _trainers[ti], now: now, random: Random(n));
          files['c${c.id}_s${s}_t$ti.pk4'] = pk.toFile();
          n++;
        }
      }
    }
    final res = _legal(files);
    expect(res.length, files.length);
    final bad = {for (final e in res.entries) if (!e.value.valid) e.key: e.value.issues};
    expect(bad, isEmpty, reason: 'PKHeX da por inválidos: $bad');
    // Y los reconoce como encuentros del Pokéwalker (algunas ranuras se repiten entre rutas: PKHeX da la primera).
    for (final e in res.entries) {
      expect(e.value.encounter, startsWith('Pokéwalker Encounter'), reason: e.key);
    }
  });

  test('Pokémon que pasea (nivel, EXP y amistad) y capturas tras volver: 0 inválidos para PKHeX', skip: skip, () {
    final ed = SaveEditor.open(SyntheticSaves.gen4(
        layout: Gen4Layout.hgss, trainer: const SynthTrainer(name: 'Prueba', tid: 4242, sid: 31337, gender: 1)));
    LivingDex.apply(ed, LivingDex.plan(ed), language: 2, today: DateTime(2026, 11, 20), random: Random(7));
    // Unos cuantos al equipo (con estadísticas de equipo) y el save con todas las rutas.
    for (var i = 0; i < 5; i++) {
      ed.set(SlotRef.party(i), ed.get(SlotRef.box(0, i * 3)));
    }
    ed.pokewalker!
      ..watts = 99999
      ..coursesMask = HgssWalkerBlock.coursesAllInternational;
    ed.writeTrainer(ed.readTrainer().copyWith(name: 'Prueba'));
    final base = ed.build();
    final info = WalkStart.inspect(base, versionId: 7);
    expect(info.courses.length, 24, reason: 'las del juego internacional (sin Rally, Sightseeing ni Amity Meadow)');

    final before = <String, Uint8List>{};
    final after = <String, Uint8List>{};
    final stepsList = [0, 150, 4999, 5000, 12000, 99999, 1000000];
    var n = 0, levelUps = 0, captured = 0;
    for (final cand in info.candidates.where((c) => c.ref.isParty || (c.ref.box == 0 && c.ref.slot < 20) || c.ref.slot % 17 == 0)) {
      final course = info.courses[n % info.courses.length];
      final s = WalkStart.begin(base,
          walkerAt: cand.ref, courseId: course.id, snapshotSha256: 'a' * 64, saveKey: 'k', versionId: 7, random: Random(n), now: DateTime(2026, 12, 1, 10, n % 60));
      s.steps = stepsList[n % stepsList.length];
      for (var k = 0; k < n % 4; k++) {
        s.captures.add(WalkCapture(
            WalkerCapture.create(course.slots[(n + k) % 6], s.trainer, now: DateTime(2026, 12, 1, 12, k, n % 60), random: Random(n * 7 + k)),
            DateTime(2026, 12, 1, 12), (n + k) % 6));
      }
      final r = WalkReturn.apply(base, s, now: DateTime(2026, 12, 1, 18));
      expect(r.plan.ok, isTrue);
      if (r.plan.leveledUp) levelUps++;
      captured += r.plan.captures.length;
      final back = SaveEditor.open(r.bytes);
      before['w${n}_before.pk4'] = cand.pk.toFile();
      after['w${n}_after.pk4'] = back.get(cand.ref)!.toFile();
      for (final c in r.plan.captures) {
        after['w${n}_cap_${c.ref.box}_${c.ref.slot}.pk4'] = back.get(c.ref)!.toFile();
      }
      n++;
    }
    expect(n, greaterThan(20));
    expect(levelUps, greaterThan(5), reason: 'hay subidas de nivel en la muestra');
    expect(captured, greaterThan(20));
    final baseline = _legal(before);
    final res = _legal(after);
    // Solo se exige que lo que sale sea tan legal como lo que entró.
    final bad = <String, List<String>>{};
    for (final e in res.entries) {
      if (e.value.valid) continue;
      final b = baseline[e.key.replaceFirst(RegExp(r'_(after|cap_.*)\.pk4'), '_before.pk4')];
      if (e.key.contains('_cap_') || (b?.valid ?? false)) bad[e.key] = e.value.issues;
    }
    expect(bad, isEmpty, reason: 'PKHeX da por inválidos: $bad');
    expect(baseline.values.where((b) => b.valid).length, greaterThan(n * 9 ~/ 10), reason: 'la muestra de partida es legal');
    // ignore: avoid_print
    print('Paseo: $n Pokémon que pasean ($levelUps suben de nivel) y $captured capturas: ${res.length} archivos, ${res.values.where((r) => r.valid).length} válidos');
  });
}
