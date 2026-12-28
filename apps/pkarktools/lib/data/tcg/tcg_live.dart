import 'package:flutter/foundation.dart';

import 'tcg_meta.dart';

/// Una línea de un texto de TCG Live: «4 Dreepy TWM 128».
@immutable
class TcgLiveLine {
  const TcgLiveLine({required this.count, required this.name, required this.code, required this.number, required this.section});

  final int count;
  final String name, code, number;
  final TcgSection section;

  @override
  bool operator ==(Object other) =>
      other is TcgLiveLine &&
      other.count == count &&
      other.name == name &&
      other.code == code &&
      other.number == number &&
      other.section == section;

  @override
  int get hashCode => Object.hash(count, name, code, number, section);

  @override
  String toString() => '$count $name $code $number';
}

/// Texto de una lista en el formato que importa Pokémon TCG Live
/// («Importar mazo»): secciones «Pokémon», «Trainer» y «Energy» con el
/// número de cartas, una línea «copias nombre-en-inglés código-de-set número»
/// por carta y «Total Cards». Siempre en inglés, sea cual sea el idioma de la
/// app, y con el código y el número tal cual los da Limitless (los que usa TCG
/// Live).
String tcgLiveText(TcgList list, TcgMeta meta) {
  final b = StringBuffer();
  const headers = {TcgSection.pokemon: 'Pokémon', TcgSection.trainer: 'Trainer', TcgSection.energy: 'Energy'};
  var first = true;
  for (final s in TcgSection.values) {
    final entries = list.section(s);
    if (entries.isEmpty) continue;
    if (!first) b.writeln();
    first = false;
    b.writeln('${headers[s]}: ${list.totalOf(s)}');
    for (final e in entries) {
      b.writeln('${e.count} ${meta.cards[e.key]!.en.name} ${e.code} ${e.number}');
    }
  }
  b
    ..writeln()
    ..writeln('Total Cards: ${list.total}');
  return b.toString();
}

/// Lee un texto de TCG Live (o de Limitless: sin cabeceras vale igual; lo que
/// no tiene sección se toma por la última cabecera vista). Devuelve las líneas
/// de carta; ignora cabeceras, vacías y «Total Cards».
List<TcgLiveLine> parseTcgLive(String text) {
  final out = <TcgLiveLine>[];
  var section = TcgSection.pokemon;
  for (final raw in text.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final h = RegExp(r'^(Pok[eé]mon|Trainers?|Energy)\s*:?\s*\d*$', caseSensitive: false).firstMatch(line);
    if (h != null) {
      final w = h.group(1)!.toLowerCase();
      section = w.startsWith('pok') ? TcgSection.pokemon : (w.startsWith('trainer') ? TcgSection.trainer : TcgSection.energy);
      continue;
    }
    if (RegExp(r'^total cards', caseSensitive: false).hasMatch(line)) continue;
    final m = RegExp(r'^(\d+)\s+(.+?)\s+([A-Za-z0-9-]+)\s+(\S+)$').firstMatch(line);
    if (m == null) continue;
    out.add(TcgLiveLine(count: int.parse(m.group(1)!), name: m.group(2)!, code: m.group(3)!, number: m.group(4)!, section: section));
  }
  return out;
}
