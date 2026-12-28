import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Un ataque de una carta (texto tal cual lo da TCGdex).
@immutable
class TcgAttack {
  const TcgAttack({required this.name, this.cost = const [], this.damage, this.effect = ''});

  factory TcgAttack.fromJson(Map<String, Object?> j) => TcgAttack(
    name: (j['name'] as String?) ?? '',
    cost: [for (final c in (j['cost'] as List?) ?? const []) c as String],
    damage: j['damage']?.toString(),
    effect: (j['effect'] as String?) ?? '',
  );

  final String name;
  final List<String> cost;
  final String? damage;
  final String effect;
}

/// Habilidad (o regla) de una carta.
@immutable
class TcgAbility {
  const TcgAbility({required this.name, this.type = '', this.effect = ''});

  factory TcgAbility.fromJson(Map<String, Object?> j) =>
      TcgAbility(name: (j['name'] as String?) ?? '', type: (j['type'] as String?) ?? '', effect: (j['effect'] as String?) ?? '');

  final String name, type, effect;
}

/// Debilidad o resistencia: tipo y valor («×2», «-30»).
@immutable
class TcgTypeValue {
  const TcgTypeValue(this.type, this.value);
  final String type, value;
}

/// Los datos de una carta en un idioma (inglés o español).
@immutable
class TcgCardText {
  const TcgCardText({
    required this.name,
    this.hp,
    this.evolveFrom = '',
    this.trainerType = '',
    this.effect = '',
    this.retreat,
    this.set = '',
    this.types = const [],
    this.attacks = const [],
    this.abilities = const [],
    this.weakness = const [],
    this.resistance = const [],
    this.image,
  });

  factory TcgCardText.fromJson(Map<String, Object?> j) {
    List<TcgTypeValue> tv(Object? v) => [
      for (final w in (v as List?) ?? const []) TcgTypeValue((w as Map)['type'] as String, (w['value'] as String?) ?? ''),
    ];
    return TcgCardText(
      name: j['name']! as String,
      hp: (j['hp'] as num?)?.toInt(),
      evolveFrom: (j['evolveFrom'] as String?) ?? '',
      trainerType: (j['trainerType'] as String?) ?? '',
      effect: (j['effect'] as String?) ?? '',
      retreat: (j['retreat'] as num?)?.toInt(),
      set: (j['set'] as String?) ?? '',
      types: [for (final t in (j['types'] as List?) ?? const []) t as String],
      attacks: [for (final a in (j['attacks'] as List?) ?? const []) TcgAttack.fromJson((a as Map).cast())],
      abilities: [for (final a in (j['abilities'] as List?) ?? const []) TcgAbility.fromJson((a as Map).cast())],
      weakness: tv(j['weakness']),
      resistance: tv(j['resistance']),
      image: j['image'] as String?,
    );
  }

  final String name, evolveFrom, trainerType, effect;

  /// Nombre del set en este idioma.
  final String set;
  final int? hp, retreat;
  /// Símbolos de tipo («G», «R», «W», «L», «P», «F», «D», «M», «N», «C»): no
  /// dependen del idioma (la app los dibuja, ver `tcg_symbols.dart`).
  final List<String> types;
  final List<TcgAttack> attacks;
  final List<TcgAbility> abilities;
  final List<TcgTypeValue> weakness, resistance;

  /// URL base de la imagen en TCGdex (sin calidad ni extensión).
  final String? image;
}

/// Fase de una carta Pokémon (el generador solo la publica si la ha podido
/// confirmar con la línea evolutiva o la carta impresa).
enum TcgStage { basic, stage1, stage2 }

/// Energía Básica de verdad, o Energía Especial.
enum TcgEnergyKind { basic, special }

/// Sección de una lista de mazo.
enum TcgSection { pokemon, trainer, energy }

/// Una carta del catálogo del documento (clave «MEG 54»: código de set de
/// Limitless + número sin ceros).
@immutable
class TcgCard {
  const TcgCard({
    required this.key,
    required this.category,
    required this.en,
    this.es,
    this.tcgdex,
    this.legal = false,
    this.number = '',
    this.imageFrom,
    this.stage,
    this.energy,
  });

  factory TcgCard.fromJson(String key, Map<String, Object?> j) => TcgCard(
    key: key,
    category: TcgSection.values.byName(j['category']! as String),
    en: TcgCardText.fromJson((j['en']! as Map).cast()),
    es: j['es'] == null ? null : TcgCardText.fromJson((j['es']! as Map).cast()),
    tcgdex: j['tcgdex'] as String?,
    legal: j['legal'] == true,
    number: (j['number'] as String?) ?? '',
    imageFrom: j['imageFrom'] as String?,
    stage: _byName(TcgStage.values, j['stage']),
    energy: _byName(TcgEnergyKind.values, j['energy']),
  );

  final String key;
  final TcgSection category;

  /// Datos en inglés (siempre) y en español (si TCGdex tiene la carta en
  /// español; lo que le falte ya viene completado con el inglés).
  final TcgCardText en;
  final TcgCardText? es;
  final String? tcgdex;
  final bool legal;
  final String number;

  /// Id de la impresión de la que sale la imagen cuando la de esta carta no
  /// existe en TCGdex (Energías Básicas de MEE/SVE).
  final String? imageFrom;

  /// Fase (solo Pokémon, y solo si está confirmada) y tipo de energía (solo Energías).
  final TcgStage? stage;
  final TcgEnergyKind? energy;

  /// Datos en el idioma de la app; sin la carta en español, los ingleses.
  TcgCardText text({required bool spanish}) => spanish ? (es ?? en) : en;

  /// Imagen en el idioma de la app; sin la española, la inglesa.
  String? imageBase({required bool spanish}) => (spanish ? es?.image : null) ?? en.image;
}

T? _byName<T extends Enum>(List<T> values, Object? name) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return null;
}

/// Una línea de una lista: carta (por clave), copias y sección.
@immutable
class TcgListEntry {
  const TcgListEntry({required this.code, required this.number, required this.count, required this.section});

  final String code, number;
  final int count;
  final TcgSection section;

  /// Clave en `cards` (el número sin ceros a la izquierda).
  String get key => '$code ${normalizeTcgNumber(number)}';
}

/// «054» → «54», «TG05» → «tg5» (la misma normalización que el generador).
String normalizeTcgNumber(String n) {
  final s = n.trim().toLowerCase();
  final m = RegExp(r'^([a-z]*)0*(\d+)([a-z]*)$').firstMatch(s);
  return m == null ? s : '${m.group(1)}${m.group(2)}${m.group(3)}';
}

/// La lista de un jugador (sin su identidad) en un torneo.
@immutable
class TcgList {
  const TcgList({
    required this.id,
    required this.tournamentId,
    required this.placing,
    required this.players,
    required this.date,
    required this.wins,
    required this.losses,
    required this.ties,
    required this.cards,
    required this.legal,
  });

  factory TcgList.fromJson(String id, Map<String, Object?> j) {
    final rec = (j['record']! as List).cast<num>();
    return TcgList(
      id: id,
      tournamentId: j['tournament']! as String,
      placing: (j['placing'] as num?)?.toInt(),
      players: (j['players']! as num).toInt(),
      date: DateTime.parse(j['date']! as String),
      wins: rec[0].toInt(),
      losses: rec[1].toInt(),
      ties: rec[2].toInt(),
      legal: j['legal'] == true,
      cards: [
        for (final c in j['cards']! as List)
          TcgListEntry(
            code: (c as List)[0] as String,
            number: c[1] as String,
            count: (c[2] as num).toInt(),
            section: TcgSection.values.byName(c[3] as String),
          ),
      ],
    );
  }

  final String id, tournamentId;
  final int? placing;
  final int players, wins, losses, ties;
  final DateTime date;
  final List<TcgListEntry> cards;

  /// Legal en Estándar (comprobado por el generador con TCGdex).
  final bool legal;

  int get total => cards.fold(0, (a, c) => a + c.count);
  int totalOf(TcgSection s) => cards.where((c) => c.section == s).fold(0, (a, c) => a + c.count);
  List<TcgListEntry> section(TcgSection s) => [for (final c in cards) if (c.section == s) c];
}

/// Mazo (arquetipo de Limitless) con sus resultados en la ventana.
@immutable
class TcgDeck {
  const TcgDeck({
    required this.id,
    required this.name,
    required this.icons,
    required this.count,
    required this.wins,
    required this.losses,
    required this.ties,
    this.listId,
  });

  factory TcgDeck.fromJson(Map<String, Object?> j) => TcgDeck(
    id: j['id']! as String,
    name: j['name']! as String,
    icons: [for (final i in (j['icons'] as List?) ?? const []) i as String],
    count: (j['count']! as num).toInt(),
    wins: (j['wins']! as num).toInt(),
    losses: (j['losses']! as num).toInt(),
    ties: (j['ties']! as num).toInt(),
    listId: j['list'] as String?,
  );

  final String id, name;
  final List<String> icons;
  final int count, wins, losses, ties;

  /// Mejor lista reciente (clave de `lists`); null si ninguna es válida.
  final String? listId;

  /// Victorias / (victorias + derrotas + empates), en %; null sin partidas.
  double? get winRate => winRatePct(wins, losses, ties);
}

/// % de victorias = victorias / (victorias + derrotas + empates) · 100.
double? winRatePct(int wins, int losses, int ties) {
  final games = wins + losses + ties;
  return games == 0 ? null : 100 * wins / games;
}

/// Torneo reciente con el mazo ganador.
@immutable
class TcgTournament {
  const TcgTournament({
    required this.id,
    required this.name,
    required this.date,
    required this.players,
    required this.url,
    required this.winnerDeckId,
    required this.winnerDeckName,
    required this.winnerIcons,
    required this.wins,
    required this.losses,
    required this.ties,
    this.listId,
  });

  factory TcgTournament.fromJson(Map<String, Object?> j) {
    final w = (j['winner']! as Map).cast<String, Object?>();
    final rec = (w['record']! as List).cast<num>();
    return TcgTournament(
      id: j['id']! as String,
      name: j['name']! as String,
      date: DateTime.parse(j['date']! as String),
      players: (j['players']! as num).toInt(),
      url: j['url']! as String,
      winnerDeckId: w['deck']! as String,
      winnerDeckName: w['name']! as String,
      winnerIcons: [for (final i in (w['icons'] as List?) ?? const []) i as String],
      wins: rec[0].toInt(),
      losses: rec[1].toInt(),
      ties: rec[2].toInt(),
      listId: w['list'] as String?,
    );
  }

  final String id, name, url, winnerDeckId, winnerDeckName;
  final DateTime date;
  final int players, wins, losses, ties;
  final List<String> winnerIcons;
  final String? listId;
}

class TcgMetaException implements Exception {
  TcgMetaException(this.message, {this.futureSchema});
  final String message;
  final int? futureSchema;
  @override
  String toString() => 'TcgMetaException: $message';
}

/// `data/tcg/meta.json` ya leído y comprobado (docs/datos-tcg.md).
class TcgMeta {
  TcgMeta._({
    required this.generatedAt,
    required this.from,
    required this.to,
    required this.tournamentCount,
    required this.totalDecks,
    required this.minPlayers,
    required this.decks,
    required this.tournaments,
    required this.lists,
    required this.cards,
  });

  static const schemaVersion = 2;

  final DateTime generatedAt;

  /// Primer y último día (UTC) de los torneos usados.
  final DateTime from, to;
  final int tournamentCount, totalDecks, minPlayers;

  /// Mazos publicados, de más a menos jugados.
  final List<TcgDeck> decks;

  /// Torneos, del más reciente al más antiguo.
  final List<TcgTournament> tournaments;
  final Map<String, TcgList> lists;
  final Map<String, TcgCard> cards;

  bool get isEmpty => decks.isEmpty && tournaments.isEmpty;

  /// % de uso de un mazo = jugadores con ese mazo / todos los mazos del periodo.
  double usagePct(TcgDeck d) => totalDecks == 0 ? 0 : 100 * d.count / totalDecks;

  TcgList? listOf(TcgDeck d) => d.listId == null ? null : lists[d.listId];
  TcgList? winnerList(TcgTournament t) => t.listId == null ? null : lists[t.listId];

  TcgDeck? deckById(String id) {
    for (final d in decks) {
      if (d.id == id) return d;
    }
    return null;
  }

  TcgTournament? tournamentById(String id) {
    for (final t in tournaments) {
      if (t.id == id) return t;
    }
    return null;
  }

  static TcgMeta parse(String text) {
    try {
      final j = (jsonDecode(text) as Map).cast<String, Object?>();
      final v = j['schemaVersion'];
      if (v is! int) throw TcgMetaException('schemaVersion');
      if (v < schemaVersion) throw TcgMetaException('older schema');
      if (v > schemaVersion) throw TcgMetaException('newer schema', futureSchema: v);
      if ((j['format'] as Map?)?['id'] != 'STANDARD') throw TcgMetaException('format');
      final src = (j['source']! as Map).cast<String, Object?>();
      final cards = {
        for (final e in (j['cards']! as Map).entries) e.key as String: TcgCard.fromJson(e.key as String, (e.value as Map).cast()),
      };
      final lists = {
        for (final e in (j['lists']! as Map).entries) e.key as String: TcgList.fromJson(e.key as String, (e.value as Map).cast()),
      };
      for (final l in lists.values) {
        for (final c in l.cards) {
          if (!cards.containsKey(c.key)) throw TcgMetaException('card ${c.key}');
        }
      }
      return TcgMeta._(
        generatedAt: DateTime.parse(j['generatedAt']! as String),
        from: DateTime.parse(src['from']! as String),
        to: DateTime.parse(src['to']! as String),
        tournamentCount: (src['tournaments']! as num).toInt(),
        totalDecks: (src['decks']! as num).toInt(),
        minPlayers: (src['minPlayers']! as num).toInt(),
        decks: [for (final d in j['decks']! as List) TcgDeck.fromJson((d as Map).cast())],
        tournaments: [for (final t in j['tournaments']! as List) TcgTournament.fromJson((t as Map).cast())],
        lists: lists,
        cards: cards,
      );
    } on TcgMetaException {
      rethrow;
    } catch (e) {
      throw TcgMetaException('$e');
    }
  }
}
