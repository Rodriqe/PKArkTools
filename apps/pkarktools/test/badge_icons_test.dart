import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/data/sprites/badge_icons.dart';
import 'package:pkarktools/data/sprites/sprite_cache.dart';
import 'package:pkarktools/data/sprites/sprite_manifest.g.dart';
import 'package:pkarktools/data/sprites/sprites.dart';
import 'package:pkcore/pkcore.dart';

/// Cada medalla de pkcore tiene su icono real de PokeAPI/sprites (`sprites/badges/<n>.png`)
/// en el índice y los números siguen el orden de cada región (comprobado a la vista, ver docs/licencias.md).
void main() {
  group('Iconos de medallas', () {
    test('todas las medallas de pkcore tienen icono en el índice y ninguna se repite', () {
      final files = <int>{};
      for (final d in BadgeTables.all) {
        final n = kBadgeIconFile[d.key];
        expect(n, isNotNull, reason: d.key);
        expect(Sprites.badge(d.key), isNotNull, reason: '${d.key} → $n.png está en el índice');
        expect(files.add(n!), isTrue, reason: '${d.key} no comparte archivo');
      }
      expect(kBadgeIconFile.length, BadgeTables.all.length, reason: 'sin claves de más');
      expect(files.length, 50);
    });

    test('numeración por región: Kanto 1–8, Johto 9–16, Hoenn 17–24, Sinnoh 25–32, Teselia 33–42, Kalos 43–50', () {
      void range(List<BadgeDef> defs, int first) {
        for (var i = 0; i < defs.length; i++) {
          expect(kBadgeIconFile[defs[i].key], first + i, reason: defs[i].key);
        }
      }

      range(BadgeTables.kanto, 1);
      range(BadgeTables.johto, 9);
      range(BadgeTables.hoenn, 17);
      range(BadgeTables.sinnoh, 25);
      range(BadgeTables.kalos, 43);
      // Teselia: Negro/Blanco 33–41 con Ponzoña (35) y Ola (42) de Negro 2/Blanco 2 intercaladas.
      const unova = {
        'unova-trio': 33, 'unova-basic': 34, 'unova-toxic': 35, 'unova-insect': 36, 'unova-bolt': 37,
        'unova-quake': 38, 'unova-jet': 39, 'unova-freeze': 40, 'unova-legend': 41, 'unova-wave': 42,
      };
      unova.forEach((k, v) => expect(kBadgeIconFile[k], v, reason: k));
    });

    test('las medallas salen de PokeAPI/sprites en un commit fijo y su tamaño está en el índice', () {
      expect(kSpriteSources['badge'], ('PokeAPI/sprites', 'sprites/badges'));
      expect(kSpriteCommits['PokeAPI/sprites'], hasLength(40));
      for (final d in BadgeTables.all) {
        final ref = Sprites.badge(d.key)!;
        expect(SpriteCache.urlOf(ref).toString(),
            'https://raw.githubusercontent.com/PokeAPI/sprites/${kSpriteCommits['PokeAPI/sprites']}/sprites/badges/${kBadgeIconFile[d.key]}.png');
        expect(Sprites.bytesOfRef(ref), greaterThan(1000));
      }
    });

    test('añadir las medallas no invalida la caché de iconos que ya tenían los usuarios', () {
      expect(SpriteCache.cacheVersion, '${kSpriteCommits['smogon/sprites']!.substring(0, 7)}-${kSpriteCommits['kwsch/PKHeX']!.substring(0, 7)}');
    });
  });
}
