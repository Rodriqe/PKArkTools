import 'package:pkcore/pkcore.dart';
import 'package:test/test.dart';

import 'v25_fixtures.dart';

void main() {
  group('Pokédex: marcar todo como visto / capturado (2.5)', () {
    for (final fx in v25Fixtures) {
      test(fx.name, () {
        final original = fx.build(const [], const {});
        final e = SaveEditor.open(original);
        final dex = e.pokedex;
        if (dex == null) {
          // Sin Pokédex editable: la acción no existe.
          expect(() => const PokedexEdit.bulk(PokedexBulk.markAllSeen).applyTo(e), throwsA(isA<SaveEditException>()));
          return;
        }
        final total = dex.species.length;
        expect(total, greaterThan(100));
        // Una especie ya capturada y otra solo vista: marcar «visto» no las toca.
        final caughtMon = dex.species.first;
        final seenMon = dex.species.skip(1).first;
        dex.apply(DexEntry(caughtMon, seen: true, caught: true));
        dex.apply(DexEntry(seenMon, seen: true));

        const PokedexEdit.bulk(PokedexBulk.markAllSeen).applyTo(e);
        var out = e.build();
        expect(SaveDetector.read(out).checksum, isNot(ChecksumStatus.invalid));
        var re = SaveEditor.open(out).pokedex!;
        expect(re.counts.seen, total, reason: 'todas vistas');
        expect(re.counts.caught, 1, reason: 'solo la que ya estaba capturada');
        expect(re.isCaught(caughtMon), isTrue);
        expect(re.isCaught(seenMon), isFalse);
        // Géneros y formas donde el juego los guarda.
        if (re.hasGender) {
          for (final s in re.species.take(80)) {
            expect(re.genderMask(s) & re.allGenders(s), re.allGenders(s), reason: 'géneros de #$s');
          }
        }
        if (re.hasForms) {
          for (final s in re.species.where((s) => re.formCount(s) > 1).take(300)) {
            expect(re.formMask(s) & re.allForms(s), re.allForms(s), reason: 'formas de #$s');
          }
        }

        const PokedexEdit.bulk(PokedexBulk.markAllCaught).applyTo(e);
        out = e.build();
        expect(SaveDetector.read(out).checksum, isNot(ChecksumStatus.invalid));
        re = SaveEditor.open(out).pokedex!;
        expect(re.counts.seen, total);
        expect(re.counts.caught, total);
        // Sin variocolor nuevo.
        expect(re.counts.shiny, 0);
        // Repetirlo no cambia nada.
        final again = SaveEditor.open(out);
        const PokedexEdit.bulk(PokedexBulk.markAllCaught).applyTo(again);
        expect(again.build(), out);
      });
    }

    test('solo especies del juego: Gen 1 tiene 151 y Gen 2 tiene 251', () {
      expect(SaveEditor.open(v25Fixtures[0].build(const [], const {})).pokedex!.species.length, 151);
      expect(SaveEditor.open(v25Fixtures[2].build(const [], const {})).pokedex!.species.length, 251);
    });
  });
}
