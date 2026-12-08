import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/data/qr_codec.dart';
import 'package:pkcore/pkcore.dart';

/// QR (2.8): dibujar un equipo y volver a leerlo de la imagen, como en escritorio.
void main() {
  test('un equipo de Showdown sobrevive a QR → PNG → lectura', () {
    String sample(String n, String i) => '$n @ $i\nAbility: Pressure\nLevel: 50\nEVs: 252 HP / 4 Def / 252 SpA\nModest Nature\nIVs: 0 Atk\n- Surf\n- Ice Beam\n- Thunderbolt\n- Protect';
    final team = [for (final (n, i) in [('Garchomp', 'Leftovers'), ('Tyranitar', 'Choice Band'), ('Gengar', 'Life Orb'), ('Lucario', 'Expert Belt'), ('Milotic', 'Sitrus Berry'), ('Metagross', 'Lum Berry')]) sample(n, i)].join('\n\n');
    final text = QrTeamCodec.encode(team);
    final png = QrCodec.png(text);
    final read = QrCodec.decodeImage(png);
    expect(read, text);
    expect(QrTeamCodec.decode(read!)!.trim(), team.trim());
  });

  test('un set corto y una imagen sin QR', () {
    const one = 'Pikachu @ Light Ball\nAbility: Static\nTimid Nature\n- Thunderbolt';
    expect(QrCodec.decodeImage(QrCodec.png(one)), one);
    expect(QrCodec.decodeImage(Uint8List.fromList([1, 2, 3])), isNull);
    const accent = 'Flabébé (F) @ Floette Stone\nNickname: Pokémon ♀\n- Moonblast';
    expect(QrCodec.decodeImage(QrCodec.png(accent)), accent);
  });
}
