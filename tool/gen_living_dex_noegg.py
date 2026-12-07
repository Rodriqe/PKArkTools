#!/usr/bin/env python3
"""Genera la segunda tabla de plantillas del legalizador (sin huevos) de pkcore.

Uso: python3 tool/gen_living_dex_noegg.py .scratch/ldex_noegg/livingdex_noegg.jsonl \
        packages/pkcore/lib/src/data/generated/living_dex_data.dart \
        packages/pkcore/lib/src/data/generated/living_dex_noegg_data.dart

Entrada: `livingdex` del oráculo con `LDEX_NOEGG=1` (encuentro salvaje o estático, nunca un huevo).
Solo se conservan las filas cuya plantilla de la Living Dex es un huevo (en el resto, la
plantilla normal ya es salvaje o estática). Mismo formato que `gen_living_dex_data.py`.
"""
import base64, json, re, sys

SRC, LD, OUT = sys.argv[1], sys.argv[2], sys.argv[3]


def rle(b):
    o = bytearray(); i = 0
    while i < len(b):
        if b[i] == 0:
            j = i
            while j < len(b) and b[j] == 0 and j - i < 255:
                j += 1
            o += bytes([0, j - i]); i = j
        else:
            o.append(b[i]); i += 1
    return base64.b64encode(bytes(o)).decode()


old = open(LD, encoding='utf-8').read()
meta0 = re.findall(r"^  '(.*)',$", re.split(r'\nconst List<String> ', old)[1], re.M)
egg = set()
for m in meta0:
    vs, s, f, st = m.split('|')
    if st.startswith('e,'):
        for v in vs.split('.'):
            egg.add((int(v), int(s), int(f)))

rows = [json.loads(l) for l in open(SRC, encoding='utf-8') if l.strip()]
meta, tpl, alt = [], [], []
for r in rows:
    if 'tpl' not in r or r.get('mode') == 'bad':
        continue
    vs = r.get('vs', [r['v']])
    if not any((v, r['s'], r['f']) in egg for v in vs):
        continue
    k = {'egg': 'e', 'static': 's', 'wild': 'w'}[r['kind']]
    m = {'free': 'f', 'm1': '1', 'keep': 'k', 'cxd': 'c'}[r['mode']]
    sm = {'free': 'f', 'm1': '1', 'cxd': 'c'}.get(r.get('smode'), '-')
    fl = ('L' if r.get('locked') else '') + ('S' if r.get('shinyFixed') else '') + ('F' if r.get('fateful') else '')
    fl += 'M' if r.get('maxlair') else ''
    ex = ','.join(str(x) for x in [r.get('ab', '-'), r.get('gd', '-'), format(r['nt'], 'x') if 'nt' in r else '-', r.get('ba', '-'), r.get('iv', '-')])
    st = f"{k},{m},{sm},{fl},{r['encSpecies']},{r['level']},{ex}"
    tpl.append(rle(base64.b64decode(r['tpl'])))
    alt.append(rle(base64.b64decode(r['alt'])) if r.get('alt') else '')
    meta.append('.'.join(str(v) for v in vs) + f"|{r['s']}|{r['f']}|{st}")

with open(OUT, 'w', encoding='utf-8') as f:
    f.write('// GENERADO por tool/gen_living_dex_noegg.py desde PKHeX.Core (GPL-3.0). No editar a mano.\n')
    f.write('// Fuente: tools/pkhex_oracle, comando `livingdex` con LDEX_NOEGG=1 (encuentro salvaje o estático).\n')
    f.write('// ignore_for_file: lines_longer_than_80_chars\n\n')
    f.write(f'/// Filas (versión/especie/forma): {len(meta)}.\n')
    for name, items, doc in [
        ('kLivingDexNoEggMeta', meta, "'versiones|especie|forma|estado' (como kLivingDexMeta)."),
        ('kLivingDexNoEggTpl', tpl, 'Plantilla: Pokémon almacenado descifrado (ceros comprimidos, base64).'),
        ('kLivingDexNoEggAlt', alt, 'Plantilla alternativa (modo keep); vacío si no hay.'),
    ]:
        f.write(f'/// {doc}\nconst List<String> {name} = [\n')
        for it in items:
            f.write(f"  '{it}',\n")
        f.write('];\n\n')
print(f'{len(meta)} filas → {OUT}')
