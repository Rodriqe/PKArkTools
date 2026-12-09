import 'dart:convert';

import '../data/game_data.dart';
import '../data/generated/ability_es.dart';
import '../data/generated/item_es.dart';
import '../data/generated/move_es.dart';
import '../data/generated/champions_dex.dart';
import '../model/game.dart';
import 'champions.dart';
import 'showdown.dart';
import 'stat_calc.dart';

/// Una especie (o forma, o Megaevolución) de Pokémon Champions con sus datos
/// de combate, tal como los tiene el mod `champions` de Pokémon Showdown.
class ChampionsSpecies {
  ChampionsSpecies._(
    this.id,
    this.name,
    this.num,
    this.baseStats,
    this.types,
    this.abilities,
    this.weightKg,
    this.megaOf,
    this.megaStone,
  );

  /// Id de Showdown (`garchomp`, `charizardmegax`, `rotomwash`).
  final String id;

  /// Nombre de Showdown, en inglés (`Charizard-Mega-X`).
  final String name;

  /// Número de la Pokédex Nacional.
  final int num;

  /// PS, Ataque, Defensa, At. Esp., Def. Esp., Velocidad.
  final List<int> baseStats;

  /// Tipos en inglés, como en Showdown (`Dragon`, `Ground`).
  final List<String> types;

  /// Ids de habilidades (la oculta, si la hay, la última).
  final List<String> abilities;
  final double weightKg;

  /// Id de la especie de la que sale si es una Megaevolución.
  final String megaOf;

  /// Id de la megapiedra que la activa (vacío si no es Mega).
  final String megaStone;

  bool get isMega => megaOf.isNotEmpty;

  /// Especie y forma en las tablas de PKArkTools (null si no se resuelve).
  late final (int, int)? key = isMega
      ? ChampionsDex.species(megaOf)?.key
      : Showdown.resolveId(id, GameVersion.scarletViolet) ?? Showdown.resolveId(id, GameVersion.legendsZA);

  /// Especie y forma del icono: la de la Mega (Z-A es el juego con todas) y,
  /// si no se resuelve, la de la especie base.
  late final (int, int)? iconKey = !isMega
      ? (_iconForms[id] ?? key)
      : (_megaIconForms[id] ??
          Showdown.resolveId(id, GameVersion.legendsZA) ??
          Showdown.resolveId(id, GameVersion.scarletViolet) ??
          key);

  /// Vivillon de Champions es el patrón Fantasía (0666-018 en la lista oficial);
  /// el id «vivillon» de Showdown se resuelve a la forma 0 (Polar).
  static const _iconForms = {'vivillon': (666, 18)};

  /// Megas cuyo id de Showdown no resuelve su forma de PKHeX (Meowstic macho y
  /// hembra: formas 2 y 3 de la especie 678).
  static const _megaIconForms = {'meowsticmmega': (678, 2), 'meowsticfmega': (678, 3)};

  /// Tipos como ids de PKArkTools (Normal = 0 …).
  List<int> get typeIds => [for (final t in types) Showdown.typeId(t) ?? 0];
}

/// Un movimiento de Champions.
class ChampionsMove {
  ChampionsMove._(
    this.index,
    this.id,
    this.name,
    this.num,
    this.type,
    this.category,
    this.basePower,
    this.target,
    this.priority,
    this.flags,
    this.minHits,
    this.maxHits,
    this.critRatio,
    this.extra,
    this.accuracy,
    this.pp,
    this.shortDesc,
  );
  final int index;
  final String id;
  final String name;
  final int num;
  final String type;

  /// `Physical`, `Special` o `Status`.
  final String category;
  final int basePower;

  /// Objetivo de Showdown (`normal`, `allAdjacentFoes`, `allAdjacent`…).
  final String target;
  final int priority;
  final Set<String> flags;
  final int minHits;
  final int maxHits;
  final int critRatio;

  /// Propiedades especiales (`recoil`, `offStat`, `fixed`…).
  final Map<String, Object?> extra;

  /// Precisión en %, o 0 si no falla nunca.
  final int accuracy;
  final int pp;

  /// Descripción corta en inglés (Showdown); en español, ver [ChampionsDex.moveDesc].
  final String shortDesc;

  /// Prioridad distinta de 0 (+1, −4…).
  bool get hasPriority => priority != 0;

  /// Hace contacto.
  bool get isContact => flags.contains('contact');

  bool get isStatus => category == 'Status';
  bool get isPhysical => category == 'Physical';

  /// Golpea a varios objetivos en dobles (reducción ×0,75 si hay más de uno).
  bool get isSpread => target == 'allAdjacentFoes' || target == 'allAdjacent';
  bool get multiHit => maxHits > 1;
}

class ChampionsItem {
  const ChampionsItem._(this.id, this.name, this.num, this.shortDesc);
  final String id;
  final String name;
  final int num;

  /// Descripción corta en inglés (Showdown); en español, ver
  /// [ChampionsDex.itemDesc].
  final String shortDesc;
}

class ChampionsAbility {
  const ChampionsAbility._(this.id, this.name, this.num, this.shortDesc);
  final String id;
  final String name;
  final int num;

  /// Descripción corta en inglés (Showdown); en español, ver
  /// [ChampionsDex.abilityDesc].
  final String shortDesc;
}

/// Datos de combate de Pokémon Champions (generados por
/// `tool/gen_champions_dex.js` desde el mod `champions` de Showdown).
///
/// Qué especies se pueden usar lo decide la regulación vigente
/// ([ChampionsFormat]); estos datos solo dicen cómo es cada una.
abstract final class ChampionsDex {
  static String get sourceCommit => _d.commit;

  /// Fecha (ISO 8601) del commit de Showdown de donde salen los datos; vacía
  /// si no se conoce.
  static String get sourceDate => _d.date;

  static _DexData _d = _DexData.parse(kChampionsDexJson);

  /// Datos que lleva la app.
  static final DateTime? builtinDate = DateTime.tryParse(_d.date);

  /// Comprueba que [json] es un dex de combate usable (lanza
  /// [ChampionsDataException] si no) y devuelve su fecha. No lo aplica.
  static DateTime validate(String json) {
    final _DexData d;
    try {
      d = _DexData.parse(json);
    } catch (e) {
      throw ChampionsDataException('dex: $e');
    }
    if (d.schema > supportedSchemaVersion) {
      throw ChampionsDataException('dex: newer schema', futureSchema: d.schema);
    }
    final date = DateTime.tryParse(d.date);
    if (date == null) throw const ChampionsDataException('dex: date');
    // Cota mínima: no sustituir los datos por algo vacío o truncado.
    if (d.species.length < 100 || d.moves.length < 100 || d.items.isEmpty || d.abilities.isEmpty) {
      throw const ChampionsDataException('dex: incomplete');
    }
    return date;
  }

  /// Versión del formato del JSON que entiende esta versión de la app.
  static const supportedSchemaVersion = 1;

  /// Pasa a usar [json] (ya comprobado con [validate]); `null` vuelve a los
  /// datos integrados.
  static void use(String? json) => _d = _DexData.parse(json ?? kChampionsDexJson);

  static List<ChampionsSpecies> get allSpecies => _d.species;
  static List<ChampionsMove> get allMoves => _d.moves;
  static List<ChampionsItem> get allItems => _d.items;
  static List<ChampionsAbility> get allAbilities => _d.abilities;
  static Map<String, ChampionsSpecies> get _species => _d.speciesById;
  static Map<String, ChampionsMove> get _moves => _d.movesById;
  static Map<String, ChampionsItem> get _items => _d.itemsById;
  static Map<String, ChampionsAbility> get _abilities => _d.abilitiesById;
  static Map<String, List<int>> get _learn => _d.learn;

  static ChampionsSpecies? species(String id) => _species[id];
  static ChampionsMove? move(String id) => _moves[id];
  static ChampionsItem? item(String id) => _items[id];

  /// Objeto por su nombre en inglés (sin distinguir mayúsculas), p. ej. el de
  /// las estadísticas de uso; null si no existe.
  static ChampionsItem? itemByName(String name) {
    final n = name.trim().toLowerCase();
    for (final i in _d.items) {
      if (i.name.toLowerCase() == n) return i;
    }
    return null;
  }
  static ChampionsAbility? ability(String id) => _abilities[id];

  /// Nombre en [lang] de un movimiento por su id de Showdown, también si no
  /// existe en Champions (movimientos de otros juegos); si no se reconoce, el id.
  static String moveLabel(String id, DataLanguage lang) {
    final m = _moves[id];
    if (m != null) return moveName(m, lang);
    final n = Showdown.moveId(id);
    final s = n == null ? '' : GameStrings.move(n, lang);
    return s.isEmpty ? id : s;
  }

  /// Nombre en [lang] de un movimiento, habilidad u objeto dado por su nombre
  /// de Showdown (en inglés); si no se reconoce, el mismo texto.
  static String localizedName(String showdownName, DataLanguage lang) {
    final id = toId(showdownName);
    final m = _moves[id];
    if (m != null && m.name == showdownName) return moveName(m, lang);
    final a = _abilities[id];
    if (a != null && a.name == showdownName) return abilityName(id, lang);
    final i = _items[id];
    if (i != null && i.name == showdownName) return itemName(id, lang);
    return showdownName;
  }

  /// Normaliza un nombre a id de Showdown (`Rotom-Wash` → `rotomwash`).
  static String toId(String s) => s.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');

  /// La especie de Champions para una especie y forma de PKArkTools.
  static ChampionsSpecies? byKey(int species, int form) {
    for (final s in allSpecies) {
      if (!s.isMega && s.num == species && s.key == (species, form)) return s;
    }
    return null;
  }

  /// Megaevoluciones de [s] (normalmente una; Charizard, Mewtwo… dos).
  static List<ChampionsSpecies> megasOf(ChampionsSpecies s) => [
    for (final m in allSpecies)
      if (m.megaOf == s.id) m,
  ];

  /// La Mega de [s] que activa la megapiedra [itemId] (null si no es una
  /// megapiedra de esa especie).
  static ChampionsSpecies? megaForStone(ChampionsSpecies? s, String itemId) {
    if (s == null || itemId.isEmpty) return null;
    for (final m in megasOf(s)) {
      if (m.megaStone == itemId) return m;
    }
    return null;
  }

  /// Habilidad de una Mega (la única que tiene); vacío si [mega] no lo es.
  static String megaAbilityId(ChampionsSpecies? mega) =>
      mega == null || !mega.isMega || mega.abilities.isEmpty ? '' : mega.abilities.first;

  /// Movimientos que puede aprender [s] en Champions (los de la especie base
  /// si es una Mega).
  static List<ChampionsMove> learnset(ChampionsSpecies s) => [
    for (final i in _learn[s.isMega ? s.megaOf : s.id] ?? const <int>[]) allMoves[i],
  ];

  static bool canLearn(ChampionsSpecies s, String moveId) {
    final m = _moves[moveId];
    if (m == null) return false;
    return (_learn[s.isMega ? s.megaOf : s.id] ?? const []).contains(m.index);
  }

  /// Especies y formas permitidas en la regulación vigente que tienen datos
  /// (sin Megas: se eligen aparte, con su piedra).
  static List<ChampionsSpecies> allowedSpecies() => [
    for (final s in allSpecies)
      if (!s.isMega && s.key != null && ChampionsFormat.isAllowed(s.key!.$1, s.key!.$2)) s,
  ];

  /// Megas disponibles en la regulación vigente para [s].
  static List<ChampionsSpecies> allowedMegas(ChampionsSpecies s) => [
    for (final m in megasOf(s))
      if (ChampionsFormat.data.megaIds.contains(m.id)) m,
  ];

  /// Nombre de un movimiento en el idioma pedido (el de Showdown si no hay).
  static String moveName(ChampionsMove m, DataLanguage lang) {
    final n = m.num > 0 ? GameStrings.move(m.num, lang) : '';
    return n.isEmpty ? m.name : n;
  }

  static final Map<String, String> _moveEs = (jsonDecode(kMoveEsJson) as Map).cast<String, String>();

  /// Commit de PokeAPI de donde salen las descripciones de movimientos en español.
  static String get moveEsCommit => kMoveEsCommit;

  /// Descripción de un movimiento: en español, el texto oficial de los juegos
  /// (PokeAPI); en inglés, o si no hay traducción, la corta de Showdown.
  static String moveDesc(ChampionsMove m, DataLanguage lang) {
    if (lang == DataLanguage.es) return _moveEs[m.id] ?? m.shortDesc;
    return m.shortDesc;
  }

  static final Map<String, String> _abilityEs = (jsonDecode(kAbilityEsJson) as Map).cast<String, String>();

  /// Commit de PokeAPI de donde salen las descripciones en español.
  static String get abilityEsCommit => kAbilityEsCommit;

  /// Descripción de una habilidad: en español, el texto oficial de los juegos
  /// (PokeAPI); en inglés, o si no hay traducción, la corta de Showdown.
  static String abilityDesc(String id, DataLanguage lang) {
    final en = _abilities[id]?.shortDesc ?? '';
    if (lang == DataLanguage.es) return _abilityEs[id] ?? en;
    return en;
  }

  /// Número de habilidad por id de Showdown, de la lista de los juegos: sirve para las que el dex de Champions
  /// aún no trae (ninguna especie permitida las tiene, p. ej. Paleosíntesis y Carga Cuark).
  static final Map<String, int> _abilityNumById = {
    for (final e in GameStrings.abilityList(DataLanguage.en).indexed)
      if (e.$2.isNotEmpty) toId(e.$2): e.$1,
  };

  static String abilityName(String id, DataLanguage lang) {
    final a = _abilities[id];
    if (a == null) {
      final n = _abilityNumById[id];
      final name = n == null ? '' : GameStrings.ability(n, lang);
      return name.isEmpty ? id : name;
    }
    final n = a.num > 0 ? GameStrings.ability(a.num, lang) : '';
    return n.isEmpty ? a.name : n;
  }

  static final Map<String, String> _itemEs = (jsonDecode(kItemEsJson) as Map).cast<String, String>();

  /// Commit de PokeAPI de donde salen las descripciones de objetos en español.
  static String get itemEsCommit => kItemEsCommit;

  /// Descripción de un objeto: en español, el texto oficial de los juegos
  /// (PokeAPI); en inglés, la corta de Showdown. Si falta, una plantilla para
  /// las megapiedras y, si no, el inglés.
  static String itemDesc(String id, DataLanguage lang) {
    if (id.isEmpty) return '';
    final en = _items[id]?.shortDesc ?? '';
    final es = lang == DataLanguage.es;
    if (es && _itemEs[id] != null) return _itemEs[id]!;
    if (en.isNotEmpty && !(es && _megaOfStone(id) != null)) return en;
    final mon = _megaOfStone(id);
    if (mon == null) return en;
    final base = species(mon.megaOf);
    final gs = base == null ? '' : GameStrings.species(base.num, lang);
    final n = gs.isEmpty ? (base?.name ?? mon.name) : gs;
    return es ? 'Permite que $n megaevolucione en combate.' : 'Lets $n Mega Evolve in battle.';
  }

  static ChampionsSpecies? _megaOfStone(String id) {
    if (id.isEmpty) return null;
    for (final s in _d.species) {
      if (s.megaStone == id) return s;
    }
    return null;
  }

  static String itemName(String id, DataLanguage lang) {
    final i = _items[id];
    if (i == null) return id;
    final n = i.num > 0 ? GameStrings.item(i.num, 9, lang) : '';
    return n.isEmpty || n.startsWith('(') ? i.name : n;
  }
}

/// Estadísticas de Pokémon Champions.
///
/// Fuente: `data/mods/champions/scripts.ts` (`statModify`) de Showdown y
/// `sim/team-validator.ts` (`validateStats`, límites de puntos); ver
/// `docs/champions-mecanicas.md`. Nivel 50 fijo («Adjust Level = 50»), IVs
/// 31 en todo, y en lugar de EVs, **puntos de estadística** (SP): 0–32 por
/// estadística y 66 en total.
///
///   PS = base + SP + 75
///   resto = (base + SP + 20) × naturaleza (×1,1 / ×0,9, truncando)
abstract final class ChampionsStats {
  static const level = 50;
  static const maxPerStat = 32;
  static const maxTotal = 66;

  /// Estadística [stat] (0 = PS … 5 = Vel). [nature] < 0 = neutra.
  static int stat(int stat, {required int base, required int sp, int nature = -1, bool shedinja = false}) {
    if (stat == 0) return shedinja ? 1 : base + sp + 75;
    final v = base + sp + 20;
    final t = nature < 0 ? 10 : StatCalc.natureTenths(nature, stat);
    // Showdown: tr(tr(stat * 110, 16) / 100) (16 bits; solo importa en hackmons).
    if (t == 11) return ((v * 110) & 0xFFFF) ~/ 100;
    if (t == 9) return ((v * 90) & 0xFFFF) ~/ 100;
    return v;
  }

  static List<int> all({required List<int> base, required List<int> sp, int nature = -1, bool shedinja = false}) => [
    for (var i = 0; i < 6; i++) stat(i, base: base[i], sp: sp[i], nature: nature, shedinja: shedinja),
  ];

  /// Cuántos puntos admite la estadística [i] de [sp] como máximo: 32 por
  /// estadística y lo que quede de los 66 en total (contando los que ya
  /// tienen las demás).
  static int room(List<int> sp, int i) {
    var others = 0;
    for (var j = 0; j < sp.length; j++) {
      if (j != i) others += sp[j].clamp(0, maxPerStat);
    }
    return (maxTotal - others).clamp(0, maxPerStat);
  }

  /// Puntos que sobran hasta [maxTotal] (0 si ya se gastaron todos).
  static int left(List<int> sp) => (maxTotal - sp.fold<int>(0, (a, v) => a + v.clamp(0, maxPerStat).toInt())).clamp(0, maxTotal).toInt();

  /// Un reparto válido a partir de [sp]: cada valor entre 0 y [maxPerStat] y,
  /// si el total pasa de [maxTotal], se conservan las primeras estadísticas
  /// (PS, Ataque…) y se recortan las últimas. Siempre de 6 valores.
  static List<int> clampSp(List<int> sp) {
    final out = List<int>.filled(6, 0);
    var left = maxTotal;
    for (var i = 0; i < 6 && i < sp.length; i++) {
      out[i] = sp[i].clamp(0, maxPerStat).clamp(0, left);
      left -= out[i];
    }
    return out;
  }

  /// Problemas de un reparto de puntos (vacío si es válido).
  static List<String> problems(List<int> sp, {required bool es}) {
    final out = <String>[];
    if (sp.any((v) => v < 0 || v > maxPerStat)) {
      out.add(es ? 'Cada estadística admite de 0 a $maxPerStat puntos.' : 'Each stat takes 0 to $maxPerStat points.');
    }
    final total = sp.fold(0, (a, b) => a + b);
    if (total > maxTotal) {
      out.add(es ? 'Hay $total puntos (máximo $maxTotal).' : '$total points in total (max $maxTotal).');
    }
    return out;
  }

  /// Puntos que dan, a nivel 50 y con IVs 31, la misma estadística que [ev]
  /// EVs en los juegos principales. **No es una regla oficial de
  /// transferencia**: es la equivalencia que usa Showdown en `statModify`
  /// («el primer punto vale 4 EVs y los demás 8»), útil para cargar un
  /// Pokémon de una partida.
  static int spFromEv(int ev) => ((ev.clamp(0, 252) ~/ 4) + 1) ~/ 2;
}

/// Una copia ya leída del JSON del dex de combate.
class _DexData {
  _DexData._(this.raw)
    : schema = (raw['schemaVersion'] as int?) ?? 1,
      commit = ((raw['source'] as Map?)?['commit'] as String?) ?? '',
      date = ((raw['source'] as Map?)?['date'] as String?) ?? '' {
    species = [
      for (final e in (raw['species'] as List).cast<List<Object?>>())
        ChampionsSpecies._(
          e[0] as String,
          e[1] as String,
          e[2] as int,
          (e[3] as List).cast<int>(),
          (e[4] as List).cast<String>(),
          (e[5] as List).cast<String>(),
          (e[6] as num).toDouble(),
          e[7] as String,
          e[8] as String,
        ),
    ];
    moves = [
      for (final (i, e) in (raw['moves'] as List).cast<List<Object?>>().indexed)
        ChampionsMove._(
          i,
          e[0] as String,
          e[1] as String,
          e[2] as int,
          e[3] as String,
          e[4] as String,
          e[5] as int,
          e[6] as String,
          e[7] as int,
          {...(e[8] as String).split(' ').where((f) => f.isNotEmpty)},
          e[9] is List ? (e[9] as List)[0] as int : 1,
          e[9] is List ? (e[9] as List)[1] as int : 1,
          e[10] as int,
          (e[11] as Map).cast<String, Object?>(),
          e[12] as int,
          e[13] as int,
          e[14] as String,
        ),
    ];
    items = [
      for (final e in (raw['items'] as List).cast<List<Object?>>())
        ChampionsItem._(e[0] as String, e[1] as String, e[2] as int, e.length > 3 ? e[3] as String : ''),
    ];
    abilities = [
      for (final e in (raw['abilities'] as List).cast<List<Object?>>())
        ChampionsAbility._(e[0] as String, e[1] as String, e[2] as int, e.length > 3 ? e[3] as String : ''),
    ];
    learn = {
      for (final MapEntry(:key, :value) in (raw['learnsets'] as Map).cast<String, List<Object?>>().entries)
        key: value.cast<int>(),
    };
    speciesById = {for (final s in species) s.id: s};
    movesById = {for (final m in moves) m.id: m};
    itemsById = {for (final i in items) i.id: i};
    abilitiesById = {for (final a in abilities) a.id: a};
  }

  factory _DexData.parse(String json) => _DexData._(jsonDecode(json) as Map<String, Object?>);

  final Map<String, Object?> raw;
  final int schema;
  final String commit;
  final String date;
  late final List<ChampionsSpecies> species;
  late final List<ChampionsMove> moves;
  late final List<ChampionsItem> items;
  late final List<ChampionsAbility> abilities;
  late final Map<String, List<int>> learn;
  late final Map<String, ChampionsSpecies> speciesById;
  late final Map<String, ChampionsMove> movesById;
  late final Map<String, ChampionsItem> itemsById;
  late final Map<String, ChampionsAbility> abilitiesById;
}
