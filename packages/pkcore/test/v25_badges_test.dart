import 'dart:typed_data';

import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';
import 'package:test/test.dart';

import 'v25_fixtures.dart';

/// Medallas esperadas por juego: región → número de medallas (todos los juegos
/// con campo de medallas conocido en PKHeX).
const _expected = <GameVersion, Map<BadgeRegion, int>>{
  GameVersion.redBlue: {BadgeRegion.kanto: 8},
  GameVersion.yellow: {BadgeRegion.kanto: 8},
  GameVersion.goldSilver: {BadgeRegion.johto: 8, BadgeRegion.kanto: 8},
  GameVersion.crystal: {BadgeRegion.johto: 8, BadgeRegion.kanto: 8},
  GameVersion.rubySapphire: {BadgeRegion.hoenn: 8},
  GameVersion.emerald: {BadgeRegion.hoenn: 8},
  GameVersion.fireRedLeafGreen: {BadgeRegion.kanto: 8},
  GameVersion.diamondPearl: {BadgeRegion.sinnoh: 8},
  GameVersion.platinum: {BadgeRegion.sinnoh: 8},
  GameVersion.heartGoldSoulSilver: {BadgeRegion.johto: 8, BadgeRegion.kanto: 8},
  GameVersion.blackWhite: {BadgeRegion.unova: 8},
  GameVersion.black2White2: {BadgeRegion.unova: 8},
  GameVersion.xy: {BadgeRegion.kalos: 8},
  GameVersion.omegaRubyAlphaSapphire: {BadgeRegion.hoenn: 8},
  GameVersion.brilliantDiamondShiningPearl: {BadgeRegion.sinnoh: 8},
};

void main() {
  group('Medallas (2.5)', () {
    for (final fx in v25Fixtures) {
      final exp = _expected[fx.game];
      test(fx.name, () {
        final original = fx.build(const [SynthMon(25, level: 12)], const {});
        final e = SaveEditor.open(original);
        final store = e.badges;
        if (exp == null) {
          expect(store, isNull, reason: 'sin medallas de gimnasio conocidas');
          expect(() => SetBadgesEdit({'kanto-boulder': true}).applyTo(e), throwsA(isA<SaveEditException>()));
          return;
        }
        store!;
        expect({for (final g in store.groups) g.region: g.defs.length}, exp);
        // Sin tocar: bytes idénticos.
        expect(e.build(), original);
        for (final g in store.groups) {
          expect(g.count, 0);
        }

        // Referencia con los checksums recalculados (los saves sintéticos no los traen).
        final base = SaveEditor.open(original);
        SetBadgesEdit({store.groups.first.defs.first.key: false}).applyTo(base);
        final baseline = base.build();

        // Activar cada medalla de una en una: solo cambia esa y ninguna otra.
        for (final g in store.groups) {
          for (var i = 0; i < g.defs.length; i++) {
            final ed = SaveEditor.open(original);
            SetBadgesEdit({g.defs[i].key: true}).applyTo(ed);
            final out = ed.build();
            expect(SaveDetector.read(out).checksum, isNot(ChecksumStatus.invalid));
            final re = SaveEditor.open(out).badges!;
            for (final g2 in re.groups) {
              for (var j = 0; j < g2.defs.length; j++) {
                expect(g2.isSet(j), g2.region == g.region && j == i, reason: '${g.defs[i].key} activa solo esa (${g2.defs[j].key})');
              }
            }
            // Y se quita de nuevo: vuelve al original byte a byte.
            final ed2 = SaveEditor.open(out);
            SetBadgesEdit({g.defs[i].key: false}).applyTo(ed2);
            final back = ed2.build();
            // Solo pueden diferir los bytes de checksum que el editor recalcula al haber cambios.
            var d = 0;
            for (var k = 0; k < back.length; k++) {
              if (back[k] != baseline[k]) d++;
            }
            expect(d, lessThan(8), reason: 'quitar la medalla deja el save igual salvo checksums');
            expect(SaveEditor.open(back).badges!.groups.every((x) => x.count == 0), isTrue);
          }
        }

        // Todas: el resto del save (equipo, entrenador) sigue igual.
        SetBadgesEdit({for (final g in store.groups) for (final d in g.defs) d.key: true}).applyTo(e);
        final out = e.build();
        final re = SaveEditor.open(out);
        expect(re.badges!.groups.every((g) => g.count == 8), isTrue);
        expect(re.party.single.species, 25);
        expect(re.readTrainer(), SaveEditor.open(original).readTrainer());
        // Solo cambian bytes (flags de medalla): nunca más de unos pocos.
        var diff = 0;
        final a = SaveEditor.open(original).buildPayload(), b = re.buildPayload();
        for (var i = 0; i < a.length && i < b.length; i++) {
          if (a[i] != b[i]) diff++;
        }
        expect(diff, lessThan(200), reason: 'solo flags de medalla y checksums');
      });
    }

    test('Oro/Plata: orden de bits de Johto (Mineral antes que Tormenta)', () {
      final e = SaveEditor.open(v25Fixtures.firstWhere((f) => f.game == GameVersion.goldSilver).build(const [], const {}));
      final before = e.buildPayload();
      SetBadgesEdit({'johto-mineral': true}).applyTo(e);
      final after = e.buildPayload();
      final diffs = [for (var i = 0; i < before.length; i++) if (before[i] != after[i]) i];
      const o = 0x23DB + 9; // dinero de Oro/Plata internacional + 9 (PKHeX `JohtoBadges` 0x23E4)
      expect(after[o], 1 << 4, reason: 'bit 4 = Mineral');
      expect(diffs.contains(o), isTrue);
      SetBadgesEdit({'johto-storm': true}).applyTo(e);
      expect(e.buildPayload()[o], (1 << 4) | (1 << 5));
    });

    test('Gen 3: son los flags de evento de medalla de PKHeX (RS 0x807, E 0x867, FRLG 0x820)', () {
      for (final (g, start) in [(GameVersion.rubySapphire, 0x807), (GameVersion.emerald, 0x867), (GameVersion.fireRedLeafGreen, 0x820)]) {
        final e = SaveEditor.open(v25Fixtures.firstWhere((f) => f.game == g).build(const [], const {}));
        SetBadgesEdit({g == GameVersion.fireRedLeafGreen ? 'kanto-earth' : 'hoenn-rain': true}).applyTo(e);
        final ev = SaveEditor.open(e.build()).events!;
        expect([for (var i = 0; i < 8; i++) ev.getFlag(start + i)], [false, false, false, false, false, false, false, true]);
      }
    });

    test('HGSS: Kanto va en otro byte que Johto', () {
      final e = SaveEditor.open(v25Fixtures.firstWhere((f) => f.game == GameVersion.heartGoldSoulSilver).build(const [], const {}));
      SetBadgesEdit({'kanto-boulder': true}).applyTo(e);
      final re = SaveEditor.open(e.build()).badges!;
      expect(re.group(BadgeRegion.kanto)!.count, 1);
      expect(re.group(BadgeRegion.johto)!.count, 0);
    });

    test('cada medalla tiene nombre es/en y clave única por región', () {
      final keys = <String>{};
      for (final d in BadgeTables.all) {
        expect(d.nameEn, isNotEmpty);
        expect(d.nameEs, isNotEmpty);
        expect(keys.add(d.key), isTrue, reason: d.key);
      }
      expect(keys.length, 8 + 8 + 8 + 8 + 10 + 8, reason: 'Kanto, Johto, Hoenn, Sinnoh, Teselia (BW + B2W2) y Kalos');
    });

    test('Uint8List sin cambios: el editor no marca nada si no se toca', () {
      final b = Uint8List.fromList(v25Fixtures.first.build(const [], const {}));
      expect(SaveEditor.open(b).build(), b);
    });
  });
}
