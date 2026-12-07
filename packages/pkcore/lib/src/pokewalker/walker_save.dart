import 'dart:typed_data';

import '../util/bytes.dart';

/// Campos del Pokéwalker dentro del bloque general de HeartGold/SoulSilver (PKHeX `SAV4HGSS`):
/// pasos totales, vatios y máscara de rutas desbloqueadas (bit = id de ruta de PKHeX).
class HgssWalkerBlock {
  HgssWalkerBlock(this._g, this._trainer);

  final Uint8List _g;
  final int _trainer;

  static const _ofs = 0xE704;

  /// Todas las rutas del juego internacional (sin Sightseeing, exclusiva de Japón y Corea).
  static const coursesAllInternational = 0x027FFFFF;

  /// Pasos totales que el juego tiene registrados.
  int get steps => _g.u32le(_ofs);
  set steps(int v) => _g.setU32le(_ofs, v.clamp(0, 0xFFFFFFFF));

  /// Vatios del save (0–99 999).
  int get watts => _g.u32le(_ofs + 4);
  set watts(int v) => _g.setU32le(_ofs + 4, v.clamp(0, 99999));

  /// Máscara de rutas desbloqueadas.
  int get coursesMask => _g.u32le(_ofs + 8);
  set coursesMask(int v) => _g.setU32le(_ofs + 8, v & 0xFFFFFFFF);

  bool courseUnlocked(int course) => (coursesMask >> course) & 1 == 1;

  /// Idioma del save (id de PKHeX: 1 JA, 2 EN, 3 FR, 4 IT, 5 DE, 7 ES, 8 KO; 0 si no lo guarda).
  int get language => _g[_trainer + 0x19];

  /// ¿Tiene la Pokédex Nacional?
  bool get nationalDex => (_g[_trainer + 0x1D] & 2) == 2;
}
