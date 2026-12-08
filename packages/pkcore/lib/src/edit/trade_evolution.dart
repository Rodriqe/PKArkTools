import '../data/forms.dart';
import '../data/game_data.dart';
import '../dex/evolutions.dart';
import '../model/game.dart';
import '../pkm/pk_format.dart';
import '../pkm/pkm.dart';
import '../transfer/transfer_fields.dart';
import 'pokedex.dart';
import 'save_editor.dart';

/// Una evolución por intercambio que el Pokémon puede hacer ahora mismo.
class TradeEvolutionOption {
  const TradeEvolutionOption({
    required this.fromSpecies,
    required this.fromForm,
    required this.toSpecies,
    required this.toForm,
    this.item = 0,
  });

  final int fromSpecies, fromForm, toSpecies, toForm;

  /// Objeto que el Pokémon debe llevar (con el id del propio juego) y que se
  /// consume al evolucionar; 0 si basta con el intercambio.
  final int item;

  bool get consumesItem => item != 0;

  @override
  String toString() => '$fromSpecies-$fromForm → $toSpecies-$toForm${item != 0 ? ' (objeto $item)' : ''}';
}

/// Evolución por intercambio y por intercambio con objeto (Kadabra → Alakazam,
/// Onix + Revestimiento Metálico → Steelix…) sin salir del save.
///
/// Reglas (las del juego):
///
/// * Solo se ofrece si el juego tiene la especie evolucionada (y su forma) y,
///   cuando hace falta objeto, ese objeto existe en el juego y el Pokémon lo
///   lleva. El objeto se consume.
/// * Nivel, experiencia, movimientos, PID, IVs/EVs, Ball, origen y entrenador
///   original no cambian. Cambian la especie (y forma), los tipos y las
///   estadísticas, la habilidad (misma ranura) y el apodo si era el de la
///   especie anterior.
/// * No se añaden movimientos: los juegos solo enseñan por nivel al subir de nivel.
/// * Desde Gen 6 el Pokémon pasa a ser «de intercambio»: el juego guarda como
///   último entrenador (HT) a quien lo recibió. Si el Pokémon es del propio
///   dueño del save, el compañero de intercambio se llama [partnerName].
/// * La Pokédex del save registra la especie nueva como vista y capturada.
/// * **Excluidas**: Karrablast ↔ Shelmet (Escavalier y Accelgor se evolucionan
///   intercambiando *el par* a la vez: no se puede hacer con un solo Pokémon)
///   y los juegos sin intercambio (Leyendas Arceus, Leyendas Z-A), Let's Go
///   (ver [_noTrade]) o que no guardan Pokémon editables.
abstract final class TradeEvolution {
  /// Compañero de intercambio por defecto (HT de Gen 6+ si el Pokémon es del dueño).
  static const String partnerName = 'PKArk';

  /// Juegos donde no hay intercambio o no es un save de juego principal.
  ///
  /// Let's Go también queda fuera: PB7 guarda altura, peso y PC (CP) según la
  /// especie y PKHeX da por inválido el Pokémon evolucionado si no se recalculan
  /// (`StatIncorrectHeight/Weight/CP`); pkcore no tiene esas tablas.
  static const _noTrade = {
    GameVersion.letsGo,
    GameVersion.legendsArceus,
    GameVersion.legendsZA,
    GameVersion.colosseum,
    GameVersion.xd,
    GameVersion.boxRS,
    GameVersion.stadium,
    GameVersion.stadium2,
    GameVersion.ranch,
    GameVersion.battleRevolution,
  };

  /// Objetos que existen en los datos del juego pero que PKHeX da por «no
  /// lanzados» (`ItemUnreleased`): la Escama Bella no salió en Diamante
  /// Brillante/Perla Reluciente, así que Feebas no evoluciona allí por intercambio.
  static const _unreleased = <GameVersion, Set<int>>{
    GameVersion.brilliantDiamondShiningPearl: {537},
  };

  /// Evoluciones por intercambio de las que se excluyen los pares (método 7 de PKHeX).
  static const _pairMethod = 7;

  static String _norm(String s) => s.toLowerCase().replaceAll('’', "'");

  /// Id de [modernItem] (de la tabla de evoluciones) en el juego, o null si no existe.
  static int? gameItemId(int modernItem, GameVersion game) {
    if (modernItem == 0) return 0;
    final gen = game.generation;
    int? id;
    if (gen >= 5) {
      id = modernItem;
    } else {
      final name = _norm(GameStrings.item(modernItem, 9, DataLanguage.en));
      final list = GameStrings.itemList(gen, DataLanguage.en);
      for (var i = 1; i < list.length; i++) {
        if (_norm(list[i]) == name) {
          id = i;
          break;
        }
      }
    }
    if (id == null || (_unreleased[game]?.contains(modernItem) ?? false)) return null;
    final legal = ItemTables.held(game);
    if (legal.isNotEmpty && !legal.contains(id)) return null;
    return id;
  }

  /// Evoluciona [pk] como lo haría el juego al recibirlo por intercambio con otro
  /// save (Gen 1/2: la Cápsula del Tiempo y el cable evolucionan Kadabra, Machoke,
  /// Graveler, Haunter y los que llevan objeto). null si no evoluciona. Si hay
  /// varias opciones, la primera.
  static Pkm? evolveOnTrade(Pkm pk, GameVersion game, TrainerData trainer) {
    final o = options(pk, game);
    return o.isEmpty ? null : evolve(pk, o.first, game, trainer: trainer);
  }

  /// Evoluciones por intercambio posibles para [pk] en [game].
  static List<TradeEvolutionOption> options(Pkm pk, GameVersion game) {
    if (_noTrade.contains(game) || pk.isEgg || pk.gc != null) return const [];
    if (pk.format != PkFormat.forGame(game)) return const [];
    final table = GameDataTable.forGame(game);
    final out = <TradeEvolutionOption>[];
    for (final step in Evolutions.from(pk.species, pk.form)) {
      final kind = step.kind;
      if (step.method == _pairMethod) continue;
      if (kind != EvolutionKind.trade && kind != EvolutionKind.tradeItem) continue;
      if (!table.hasSpecies(step.to)) continue;
      if (game.generation >= 3 && !SpeciesForms.isPresent(step.to, step.toForm, game)) continue;
      var item = 0;
      if (kind == EvolutionKind.tradeItem) {
        if (game.generation == 1) continue; // Gen 1 no tiene objetos
        final id = gameItemId(step.argument, game);
        if (id == null || id == 0 || pk.heldItem != id) continue;
        item = id;
      }
      out.add(TradeEvolutionOption(
          fromSpecies: step.species, fromForm: step.form, toSpecies: step.to, toForm: step.toForm, item: item));
    }
    return out;
  }

  /// Todos los Pokémon del save (equipo y cajas) que pueden evolucionar ahora
  /// por intercambio, con sus opciones.
  static List<(SlotRef, Pkm, List<TradeEvolutionOption>)> inSave(SaveEditor editor) {
    if (_noTrade.contains(editor.game)) return const [];
    final out = <(SlotRef, Pkm, List<TradeEvolutionOption>)>[];
    void visit(SlotRef r) {
      final pk = editor.get(r);
      if (pk == null) return;
      final o = options(pk, editor.game);
      if (o.isNotEmpty) out.add((r, pk, o));
    }

    for (var i = 0; i < editor.partyCount; i++) {
      visit(SlotRef.party(i));
    }
    for (var b = 0; b < editor.boxCount; b++) {
      for (var s = 0; s < editor.boxSlotCount; s++) {
        visit(SlotRef.box(b, s));
      }
    }
    return out;
  }

  /// Evoluciones de [pk] que se podrían hacer si llevara el objeto adecuado
  /// (para explicar por qué no hay botón): (evolución, objeto con el id del juego).
  static List<TradeEvolutionOption> needingItem(Pkm pk, GameVersion game) {
    if (_noTrade.contains(game) || pk.isEgg || pk.gc != null || game.generation < 2) return const [];
    final table = GameDataTable.forGame(game);
    final out = <TradeEvolutionOption>[];
    for (final step in Evolutions.from(pk.species, pk.form)) {
      if (step.kind != EvolutionKind.tradeItem || !table.hasSpecies(step.to)) continue;
      if (game.generation >= 3 && !SpeciesForms.isPresent(step.to, step.toForm, game)) continue;
      final id = gameItemId(step.argument, game);
      if (id == null || id == 0 || pk.heldItem == id) continue;
      out.add(TradeEvolutionOption(
          fromSpecies: step.species, fromForm: step.form, toSpecies: step.to, toForm: step.toForm, item: id));
    }
    return out;
  }

  /// Devuelve [pk] evolucionado según [option]; [pk] no se modifica.
  ///
  /// [trainer] es el dueño del save (quien «recibe» el Pokémon). Lanza
  /// [SaveEditException] si la evolución no es posible para ese Pokémon.
  static Pkm evolve(Pkm pk, TradeEvolutionOption option, GameVersion game, {required TrainerData trainer}) {
    final ok = options(pk, game).any((o) => o.toSpecies == option.toSpecies && o.toForm == option.toForm);
    if (!ok) throw const SaveEditException('Este Pokémon no puede evolucionar así ahora mismo.');
    final d = pk.clone()..dataGame = game;
    final level = d.level;
    final friendship = d.friendship;
    final slot = d.abilitySlot;
    d.species = option.toSpecies;
    if (d.format.generation >= 3) d.form = option.toForm;
    if (option.consumesItem) d.heldItem = 0;
    // El juego conserva el nivel aunque la curva de experiencia de la especie nueva sea otra.
    if (d.level != level) d.level = level;
    if (!d.format.isGameBoy) d.setAbilitySlot(slot);
    if (d.format.generation >= 6) _tradedTo(d, trainer, friendship);
    if (!d.format.isGameBoy) d.refreshPartyStats();
    d.refreshChecksum();
    return d;
  }

  /// Gen 6+: último entrenador (HT), como al recibir el Pokémon en un intercambio.
  static void _tradedTo(Pkm d, TrainerData t, int friendship) {
    final isOt = d.otName == t.name && d.tid == t.tid && d.sid == t.sid && d.otGender == (t.gender ?? 0);
    if (d.htName.isEmpty) {
      d.htName = isOt ? partnerName : t.name;
      d.htGender = isOt ? 0 : (t.gender ?? 0);
      d.htLanguage = d.language;
      d.htFriendship = baseFriendship(d.species);
    }
    // Un Pokémon que ya llegó de otro juego (último entrenador obligatorio) lo conserva aunque sea del dueño.
    d.currentHandler = (isOt && d.currentHandler == 0) ? 0 : 1;
    if (d.format == PkFormat.pk8 && d.htMemory.$2 == 0 && d.htName.isNotEmpty) {
      // Espada/Escudo: PKHeX pide un recuerdo del último entrenador (el de intercambio).
      d.htMemory = (1, 4, 3, 9);
    }
  }

  /// Registra [pk] (recién evolucionado) en la Pokédex del save como el juego
  /// al evolucionar: especie vista y capturada, con su género y forma.
  static void registerInPokedex(Pokedex dex, Pkm pk) {
    final s = pk.species;
    if (!dex.contains(s)) return;
    final cur = dex.entry(s);
    dex.apply(cur.copyWith(
      seen: true,
      caught: true,
      shiny: dex.hasShiny ? (cur.shiny || pk.isShiny) : null,
      genders: dex.hasGender ? (cur.genders ?? 0) | (1 << (pk.gender == 1 ? 1 : 0)) : null,
      forms: dex.hasForms && dex.formCount(s) > 1 ? (cur.forms ?? 0) | (1 << pk.form) : null,
    ));
  }
}
