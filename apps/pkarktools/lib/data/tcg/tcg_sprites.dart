import 'package:pkcore/pkcore.dart';

import '../sprites/sprites.dart';

/// Del «icono» de un mazo de Limitless (`kangaskhan-mega`, `charizard-mega-x`,
/// `raging-bolt`, `zacian-crowned`…) al icono real del Pokémon que ya usa la app
/// (los iconos de HOME que se descargan bajo demanda). Nunca letras ni
/// marcadores: lo que no se reconoce (`substitute`, «otros») devuelve null.
abstract final class TcgSprites {
  static Map<String, int>? _bySlug;

  static String _slug(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  static Map<String, int> get _species => _bySlug ??= {
    for (var i = Species.max; i >= 1; i--) _slug(Species.name(i, SpeciesLanguage.en)): i,
  };

  static const _regional = {'alola': 1, 'galar': 1, 'hisui': 1, 'paldea': 1};

  /// Número de Pokédex y forma del icono de [slug]; null si no es un Pokémon.
  static (int species, int form)? resolve(String slug) {
    final parts = slug.toLowerCase().split('-');
    var form = 0;
    String? mega;
    var regional = false;
    var special = false;
    final base = <String>[];
    for (var i = 0; i < parts.length; i++) {
      final p = parts[i];
      if (i > 0 && p == 'mega') {
        mega = '';
        if (i + 1 < parts.length && const {'x', 'y', 'z'}.contains(parts[i + 1])) {
          mega = parts[i + 1].toUpperCase();
          i++;
        }
      } else if (i > 0 && _regional.containsKey(p)) {
        regional = true;
        form = _regional[p]!;
      } else if (i > 0 && const {'crowned', 'hero', 'rapid', 'single'}.contains(p)) {
        special = true;
      } else {
        base.add(p);
      }
    }
    // «mr-mime», «iron-thorns», «porygon2»: el nombre completo, sin guiones.
    final species = _species[_slug(base.join())] ?? (base.length > 1 ? _species[_slug(base.first)] : null);
    if (species == null) return null;
    final m = mega;
    if (m != null) {
      final megas = SpecialForms.of(species).where((f) => f.kind == SpecialFormKind.mega && f.form != null).toList();
      if (megas.isNotEmpty) {
        final exact = megas.where((f) => m.isNotEmpty && f.variant == m).toList();
        return (species, (exact.isNotEmpty ? exact.first : megas.first).form!);
      }
      return (species, 0);
    }
    if (regional || special) form = 1;
    return (species, form);
  }

  /// Icono para [slug] (con la forma si tiene icono propio; si no, el de la
  /// especie).
  static SpriteRef? ref(String slug) {
    final r = resolve(slug);
    if (r == null) return null;
    return Sprites.pokemon(r.$1, form: r.$2) ?? Sprites.pokemon(r.$1);
  }
}
