#!/usr/bin/env python3
"""Genera packages/pkcore/lib/src/data/generated/released_held_data.dart.

Uso: dotnet .scratch/oracle-bin/PkhexOracle.dll helditems .scratch/helditems.json
     python3 tool/gen_released_held.py .scratch/helditems.json packages/pkcore/lib/src/data/generated/released_held_data.dart

Objetos que PKHeX (GPL-3.0, `ItemRestrictions.IsHeldItemAllowed`) deja llevar equipados por contexto.
"""
import base64, json, struct, sys

src, out = sys.argv[1], sys.argv[2]
d = json.load(open(src))
with open(out, 'w', encoding='utf-8') as f:
    f.write('// GENERADO por tool/gen_released_held.py desde PKHeX.Core (GPL-3.0). No editar a mano.\n')
    f.write('// Fuente: tools/pkhex_oracle, comando `helditems`.\n')
    f.write('// ignore_for_file: lines_longer_than_80_chars\n\n')
    f.write('/// Contexto de PKHeX -> objetos equipables (ids u16 little-endian, base64).\n')
    f.write('const Map<String, String> kReleasedHeld = {\n')
    for k, v in sorted(d.items()):
        f.write(f"  '{k}': '{base64.b64encode(struct.pack('<%dH' % len(v), *v)).decode()}',\n")
    f.write('};\n')
print('ok', out)
