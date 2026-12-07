import '../data/game_data.dart';
import '../model/game.dart';
import 'save_editor.dart';

/// Atajos de la mochila (2.5).
enum BagPreset {
  /// Pociones, Revivir, curas de estado y Éter.
  healingKit,

  /// Todas las Poké Balls corrientes del juego (la Master Ball, de una en una).
  pokeBalls,

  /// Todas las MT del juego (bolsillo de MT/MO; no las MO).
  allTms,
}

/// Resultado de un atajo de la mochila.
class BagResult {
  const BagResult(this.pouches, {this.added = 0, this.raised = 0, this.noRoom = const []});

  /// Bolsillos resultantes (los no tocados son los mismos objetos).
  final List<InventoryPouch> pouches;

  /// Objetos nuevos y objetos cuya cantidad subió.
  final int added, raised;

  /// Objetos que no cupieron (bolsillo lleno), por id.
  final List<int> noRoom;

  bool get changed => added > 0 || raised > 0;
}

/// Rellenado de bolsillos y kits de objetos.
///
/// Solo usa objetos que existen en el juego (los de `legalItems` de cada
/// bolsillo) y respeta el máximo por objeto y el número de huecos de cada
/// bolsillo. **Nunca toca los objetos clave**: ni el bolsillo de objetos clave
/// ni, en los juegos que los mezclan con los demás (Gen 1 y los PC), los
/// objetos que el juego marca como clave, las MO ni los fósiles.
abstract final class BagTools {
  /// Bolsillos de objetos que no se rellenan nunca.
  static const _neverTypes = {'KeyItems', 'ZCrystals', 'MegaStones'};

  static const _healing = [
    'Potion', 'Super Potion', 'Hyper Potion', 'Max Potion', 'Full Restore', 'Revive', 'Max Revive', //
    'Antidote', 'Parlyz Heal', 'Paralyze Heal', 'Awakening', 'Burn Heal', 'Ice Heal', 'Full Heal', //
    'Ether', 'Max Ether', 'Elixir', 'Max Elixir',
  ];

  /// Balls que no son corrientes (eventos, zonas y concursos).
  static const _specialBalls = {'Cherish Ball', 'Safari Ball', 'Sport Ball', 'Park Ball', 'Strange Ball'};

  /// Objetos de Gen 1 que el juego trata como únicos (la lista de objetos de
  /// Gen 1 mezcla en el mismo bolsillo los objetos clave y el resto).
  static const _gen1Key = {
    'Town Map', 'Bicycle', 'Old Amber', 'Dome Fossil', 'Helix Fossil', 'Secret Key', 'Bike Voucher', 'Card Key', //
    'S.S. Ticket', 'Gold Teeth', 'Coin Case', "Oak's Parcel", 'Itemfinder', 'Silph Scope', 'Poké Flute', //
    'Lift Key', 'Exp. All', 'Old Rod', 'Good Rod', 'Super Rod',
  };

  static String _name(int id, GameVersion game) => GameStrings.itemFor(id, game, DataLanguage.en);

  static bool _isHm(String name) => RegExp(r'^HM\d+').hasMatch(name);
  static bool _isTm(String name) => RegExp(r'^TM\d+').hasMatch(name);

  /// Objetos que nunca se tocan en [game] aunque estén en un bolsillo corriente.
  static Set<int> _protected(GameVersion game, List<InventoryPouch> pouches) {
    final out = <int>{};
    for (final p in pouches) {
      if (_neverTypes.contains(p.type)) out.addAll(p.legalItems);
    }
    for (final p in pouches) {
      for (final id in p.legalItems) {
        final n = _name(id, game);
        if (_isHm(n) || (game.generation == 1 && _gen1Key.contains(n))) out.add(id);
      }
    }
    return out;
  }

  /// `true` si «Rellenar este bolsillo» tiene algo que hacer en [pouch].
  static bool canFill(InventoryPouch pouch) => !_neverTypes.contains(pouch.type) && pouch.maxCount > 1;

  /// Sube al máximo del bolsillo la cantidad de cada objeto que ya hay en
  /// `pouches[index]`. No añade objetos nuevos ni toca los objetos clave.
  static BagResult fillPouch(List<InventoryPouch> pouches, int index, GameVersion game) {
    final pouch = pouches[index];
    if (!canFill(pouch)) return BagResult(pouches);
    final keep = _protected(game, pouches);
    var raised = 0;
    final items = [
      for (final it in pouch.items)
        if (!keep.contains(it.item) && it.count < pouch.maxCount)
          () {
            raised++;
            return it.withCount(pouch.maxCount);
          }()
        else
          it,
    ];
    if (raised == 0) return BagResult(pouches);
    final out = [...pouches]..[index] = pouch.withItems(items);
    return BagResult(out, raised: raised);
  }

  /// Objetos del [preset] que existen en [game]: (índice de bolsillo, id, cantidad).
  static List<(int, int, int)> presetItems(BagPreset preset, List<InventoryPouch> pouches, GameVersion game) {
    final keep = _protected(game, pouches);
    final out = <(int, int, int)>[];
    final seen = <int>{};
    for (var i = 0; i < pouches.length; i++) {
      final p = pouches[i];
      if (_neverTypes.contains(p.type) || p.type == 'PCItems') continue;
      if (preset == BagPreset.allTms && p.type != 'TMHMs') continue;
      for (final id in p.legalItems) {
        if (keep.contains(id) || !seen.add(id)) continue;
        final n = _name(id, game);
        final max = p.maxCount;
        final target = switch (preset) {
          BagPreset.healingKit => _healing.contains(n) ? (max < 99 ? max : 99) : 0,
          BagPreset.pokeBalls => _isBall(n, p, game) ? (n == 'Master Ball' ? 1 : (max < 99 ? max : 99)) : 0,
          BagPreset.allTms => _isTm(n) ? (max > 1 ? (max < 99 ? max : 99) : 1) : 0,
        };
        if (target > 0) out.add((i, id, target));
      }
    }
    return out;
  }

  static bool _isBall(String name, InventoryPouch p, GameVersion game) {
    if (_specialBalls.contains(name)) return false;
    if (game.generation == 1) return const {'Poké Ball', 'Great Ball', 'Ultra Ball', 'Master Ball'}.contains(name);
    return p.type == 'Balls';
  }

  /// `true` si el [preset] tiene algo que ofrecer en este juego.
  static bool presetAvailable(BagPreset preset, List<InventoryPouch> pouches, GameVersion game) =>
      presetItems(preset, pouches, game).isNotEmpty;

  /// Aplica el [preset]: sube al objetivo lo que ya hay y añade lo que falta
  /// mientras quepa en el bolsillo (los que no caben salen en [BagResult.noRoom]).
  static BagResult applyPreset(BagPreset preset, List<InventoryPouch> pouches, GameVersion game) {
    final out = [...pouches];
    var added = 0, raised = 0;
    final noRoom = <int>[];
    for (final (pi, id, target) in presetItems(preset, pouches, game)) {
      final pouch = out[pi];
      final items = [...pouch.items];
      final at = items.indexWhere((e) => e.item == id);
      if (at >= 0) {
        if (items[at].count < target) {
          items[at] = items[at].withCount(target);
          raised++;
        } else {
          continue;
        }
      } else if (items.length < pouch.capacity) {
        items.add(InventoryItem(id, target));
        added++;
      } else {
        noRoom.add(id);
        continue;
      }
      out[pi] = pouch.withItems(items);
    }
    return BagResult(out, added: added, raised: raised, noRoom: noRoom);
  }
}
