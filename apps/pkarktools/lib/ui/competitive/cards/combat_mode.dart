import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/arca_session.dart' show arcaRepositoryProvider;

/// Qué se ve dentro de Combate: Pokémon Champions («Champions») o el Pokémon
/// TCG («TCG», cartas físicas / TCG Live).
///
/// Los nombres `game` y `cards` son el valor que se guarda en las preferencias
/// (`combatMode`): no se renombran para que la elección ya guardada siga valiendo.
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
      // Sin preferencias disponibles: se queda en «Champions».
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
