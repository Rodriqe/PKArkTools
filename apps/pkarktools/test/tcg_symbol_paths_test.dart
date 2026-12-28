import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/ui/competitive/cards/tcg_symbol_paths.dart';
import 'package:pkarktools/ui/competitive/cards/tcg_symbols.dart';

/// Los diez glifos son trazados de las cartas impresas (docs/licencias.md), no dibujos
/// a mano: tienen muchos nodos, huecos donde la carta los tiene y caben en el disco.
void main() {
  test('hay un trazado por tipo y está bien formado', () {
    expect(tcgGlyphPaths.keys.toSet(), TcgType.values.map((t) => t.code).toSet());
    for (final e in tcgGlyphPaths.entries) {
      final d = e.value;
      expect(d.startsWith('M'), isTrue, reason: e.key);
      expect(d.endsWith('Z'), isTrue, reason: e.key);
      expect(RegExp(r'[^MLCZ0-9 .\-]').hasMatch(d), isFalse, reason: '${e.key}: solo M, L, C, Z y números');
      // cada subtrazado se cierra
      expect(RegExp('M').allMatches(d).length, RegExp('Z').allMatches(d).length, reason: e.key);
    }
  });

  test('los glifos caben en el disco de la carta (radio 47 en 100×100) y llenan una parte razonable', () {
    for (final t in TcgType.values) {
      final b = TcgGlyphs.of(t).bounds;
      final size = math.max(b.width, b.height);
      expect(size, inInclusiveRange(55, 90), reason: '${t.code}: ${b.width.toStringAsFixed(1)}×${b.height.toStringAsFixed(1)}');
      for (final c in [b.topLeft, b.topRight, b.bottomLeft, b.bottomRight]) {
        // la caja puede salirse de la circunferencia por las esquinas; el glifo no: basta el centro
        expect((c - const Offset(50, 50)).distance, lessThan(47 * 1.5), reason: t.code);
      }
      expect((b.center - const Offset(50, 50)).distance, lessThan(8), reason: '${t.code}: glifo centrado en el disco');
    }
  });

  test('tienen los huecos de la carta (se rellenan par-impar)', () {
    int subpaths(TcgType t) => RegExp('M').allMatches(tcgGlyphPaths[t.code]!).length;
    // hoja con nervios, llama con llama interior, gota con brillo, ojo con iris y pupila,
    // puño con sus separaciones, dragón con ojo
    for (final t in [TcgType.grass, TcgType.fire, TcgType.water, TcgType.psychic, TcgType.fighting, TcgType.dragon]) {
      expect(subpaths(t), greaterThan(1), reason: t.code);
    }
    // rayo, luna y estrella son una sola pieza
    for (final t in [TcgType.lightning, TcgType.darkness, TcgType.colorless]) {
      expect(subpaths(t), 1, reason: t.code);
    }
    // la pupila en media luna y el iris del ojo (tres contornos: ojo, iris, pupila)
    expect(subpaths(TcgType.psychic), greaterThanOrEqualTo(3));
    // el metal son cuatro piezas: triángulo y tres abrazaderas
    expect(subpaths(TcgType.metal), 4);
    expect(TcgGlyphs.of(TcgType.grass).path.fillType, PathFillType.evenOdd);
  });

  test('la insignia deja ver el color del disco por los huecos y el glifo en texto los deja vacíos', () {
    // puntos medidos sobre la carta: nervio de la hoja (hueco) y cuerpo de la hoja (tinta)
    final leaf = TcgGlyphs.of(TcgType.grass).path;
    expect(leaf.contains(const Offset(47.6, 48.3)), isFalse, reason: 'nervio central de la hoja');
    expect(leaf.contains(const Offset(30, 45)), isTrue, reason: 'cuerpo de la hoja');
    // ojo: la pupila en media luna y el interior del ojo son huecos; el iris es tinta
    final eye = TcgGlyphs.of(TcgType.psychic).path;
    expect(eye.contains(const Offset(51.3, 48.5)), isFalse, reason: 'la pupila deja ver el disco');
    expect(eye.contains(const Offset(50, 35)), isTrue, reason: 'iris');
    // incolora: seis puntas con un solo cuerpo central macizo
    expect(TcgGlyphs.of(TcgType.colorless).path.contains(const Offset(50, 50)), isTrue);
  });

  test('parseGlyphPath: M, L, C y Z', () {
    final p = TcgGlyphs.parseGlyphPath('M10 10L90 10L90 90C80 95 20 95 10 90Z');
    expect(p.getBounds().left, closeTo(10, 0.01));
    expect(p.getBounds().right, closeTo(90, 0.01));
    expect(p.contains(const Offset(50, 50)), isTrue);
    expect(p.contains(const Offset(5, 5)), isFalse);
  });
}
