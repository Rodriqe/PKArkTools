import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/arca_session.dart' show arcaRepositoryProvider;

/// Qué se ve dentro de Combate: lo del videojuego (Pokémon Champions) o las
/// cartas (TCG físico / TCG Live).
enum CombatMode { game, cards }

/// La última elección se recuerda en las preferencias de este dispositivo.
class CombatModeNotifier extends Notifier<CombatMode> {
  static const key = 'combatMode';

  @override
  CombatMode build() {
    _load();
    return CombatMode.game;
  }

  Future<void> _load() async {
    try {
      final v = await ref.read(arcaRepositoryProvider).getSetting(key);
      if (v == CombatMode.cards.name && ref.mounted && state != CombatMode.cards) state = CombatMode.cards;
    } catch (_) {
      // Sin preferencias disponibles: se queda en «Videojuego».
    }
  }

  Future<void> set(CombatMode mode) async {
    state = mode;
    try {
      await ref.read(arcaRepositoryProvider).setSetting(key, mode.name);
    } catch (_) {}
  }
}

final combatModeProvider = NotifierProvider<CombatModeNotifier, CombatMode>(CombatModeNotifier.new);
