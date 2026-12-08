import 'dart:math';

import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';
import 'package:test/test.dart';

import 'v26_corpus.dart';
import 'v26_saves.dart';
import 'v26_sets_corpus.dart';

const _t = SynthTrainer(name: 'Prueba', tid: 4242, sid: 31337, gender: 1);

/// Ningún texto que ve el usuario (legalizador y constructor de sets) debe llevar «id N» ni «sin nombre»:
/// todos los lugares (incluidos los de huevo, Guardería e intercambio) tienen su nombre real.
void main() {
  final bad = RegExp(r'\bid \d|sin nombre|unnamed|#\d');

  // Lo que se muestra del resultado (después de legalizar): ningún «lugar desconocido» tampoco.
  final results = <String>[];
  void check(Pkm pk, int location, List<String> sink) {
    if (pk.format.isGameBoy) return;
    results.addAll([EncounterTables.locationName(pk.version, pk.metLocation), EncounterTables.locationName(pk.version, pk.metLocation, DataLanguage.en)]);
    if (pk.eggLocation > 0) results.add(LzDiff.eggPlace(pk, DataLanguage.es));
    for (final lang in DataLanguage.values.where((l) => l == DataLanguage.es || l == DataLanguage.en)) {
      sink
        ..add(EncounterTables.locationName(pk.version, location, lang))
        ..add(EncounterTables.locationName(pk.version, pk.metLocation, lang))
        ..add(LzDiff.eggOrigin(pk, lang));
      if (pk.eggLocation > 0) sink.add(LzDiff.eggPlace(pk, lang));
    }
  }

  test('legalizador y sets: ningún texto de lugar con «id» ni «sin nombre» (es y en)', () {
    final strings = <String>[];
    final corpus = showdownCorpus();
    for (final (code, game, raw) in v26Saves(_t)) {
      if (!Legalizer.supports(game)) continue;
      final rnd = Random(code.hashCode);
      final trainer = SaveEditor.open(raw).readTrainer();
      for (final (s, f) in corpusSpecies(game, 6, rnd)) {
        for (final c in brokenVariants(game, trainer, s, f, rnd, language: game.generation <= 2 ? 2 : 7)) {
          for (final lang in [DataLanguage.es, DataLanguage.en]) {
            final res = Legalizer.legalize(c.pk, game, random: rnd, today: DateTime(2026, 12, 7), force: true, lang: lang);
            for (final ch in res.changes) {
              strings.addAll([ch.before, ch.after, ch.detail ?? '']);
            }
            if (res.pokemon != null) check(res.pokemon!, res.encounter?.location ?? 0, strings);
            for (final a in res.alternatives) {
              check(a.pokemon, a.location, strings);
              for (final ch in a.changes) {
                strings.addAll([ch.before, ch.after, ch.detail ?? '']);
              }
            }
          }
        }
      }
      for (final text in corpus.take(25)) {
        for (final r in SetBuilder.buildAll(text, game, trainer, language: game.generation <= 2 ? 2 : 7, random: rnd, today: DateTime(2026, 12, 7))) {
          if (r.pokemon != null) check(r.pokemon!, r.pokemon!.metLocation, strings);
          for (final a in r.alternatives) {
            check(a.pokemon, a.location, strings);
          }
        }
      }
    }
    expect(strings.length, greaterThan(500));
    final offenders = {for (final s in strings) if (bad.hasMatch(s)) s};
    expect(offenders, isEmpty);
    expect({for (final s in results) if (s.contains('desconocido') || s.contains('unknown')) s}, isEmpty);
  });

  test('frases naturales del huevo: «Huevo de la Guardería»', () {
    final pk = PkmFactory.create(GameVersion.platinum, const TrainerData(name: 'Dawn', tid: 1, sid: 2), species: 445, level: 30, random: Random(1))
      ..eggLocation = 2000;
    expect(LzDiff.eggOrigin(pk, DataLanguage.es), 'Huevo de la Guardería');
    expect(LzDiff.eggOrigin(pk, DataLanguage.en), 'Day Care egg');
    pk.eggLocation = 2002;
    expect(LzDiff.eggOrigin(pk, DataLanguage.es), 'Huevo de un intercambio');
    expect(EncounterTables.locationName(12, 4), isNot(contains('sin nombre')));
    expect(EncounterTables.locationName(12, 4), 'Pueblo Sosiego');
  });
}
