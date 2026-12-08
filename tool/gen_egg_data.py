#!/usr/bin/env python3
"""Grupos de huevo y ciclos de eclosión por juego, de los datos personales de PKHeX.Core (GPL-3.0).

Uso:
    python3 tool/gen_egg_data.py <ruta a PKHeX.Core> packages/pkcore/lib/src/data/generated

Produce `egg_data.dart`: para cada tabla de juego (misma clave que `GameDataTable`), tres bytes por entrada
(grupo de huevo 1, grupo de huevo 2, ciclos de eclosión) en base64, con el mismo índice de especie/forma que
los datos personales.
"""
import base64
import os
import sys

PK, OUT = sys.argv[1], sys.argv[2]
RAW = os.path.join(PK, 'Resources', 'byte', 'personal')

# clave: (archivo, tamaño de registro, offset ciclos, offset grupo 1, offset grupo 2 | None = grupos empaquetados en un byte)
SPEC = {
    'gs': ('personal_gs', 0x20, 0x0F, 0x17, None),
    'c': ('personal_c', 0x20, 0x0F, 0x17, None),
    'rs': ('personal_rs', 0x1C, 0x11, 0x14, 0x15),
    'e': ('personal_e', 0x1C, 0x11, 0x14, 0x15),
    'fr': ('personal_fr', 0x1C, 0x11, 0x14, 0x15),
    'dp': ('personal_dp', 0x2C, 0x11, 0x14, 0x15),
    'pt': ('personal_pt', 0x2C, 0x11, 0x14, 0x15),
    'hgss': ('personal_hgss', 0x2C, 0x11, 0x14, 0x15),
    'bw': ('personal_bw', 0x3C, 0x13, 0x16, 0x17),
    'b2w2': ('personal_b2w2', 0x4C, 0x13, 0x16, 0x17),
    'xy': ('personal_xy', 0x40, 0x13, 0x16, 0x17),
    'ao': ('personal_ao', 0x50, 0x13, 0x16, 0x17),
    'sm': ('personal_sm', 0x54, 0x13, 0x16, 0x17),
    'uu': ('personal_uu', 0x54, 0x13, 0x16, 0x17),
    'swsh': ('personal_swsh', 0xB0, 0x13, 0x16, 0x17),
    'bdsp': ('personal_bdsp', 0x44, 0x13, 0x16, 0x17),
    'sv': ('personal_sv', 0x50, 0x0D, 0x10, 0x11),
}

lines = [
    '// GENERADO por tool/gen_egg_data.py a partir de PKHeX.Core (GPL-3.0). No editar a mano.',
    '// Por tabla de juego: tres bytes por entrada (grupo de huevo 1, grupo 2, ciclos de eclosión).',
    '',
    'const Map<String, String> kEggData = <String, String>{',
]
for key, (fname, size, hatch, g1, g2) in SPEC.items():
    raw = open(os.path.join(RAW, fname), 'rb').read()
    out = bytearray()
    for i in range(len(raw) // size):
        e = raw[i * size:(i + 1) * size]
        if g2 is None:
            a, b = e[g1] & 0xF, e[g1] >> 4
        else:
            a, b = e[g1], e[g2]
        out += bytes([a, b, e[hatch]])
    lines.append(f"  '{key}': '{base64.b64encode(bytes(out)).decode()}',")
lines.append('};')
open(os.path.join(OUT, 'egg_data.dart'), 'w').write('\n'.join(lines) + '\n')
print('ok', os.path.join(OUT, 'egg_data.dart'))
