#!/usr/bin/env python3
"""Genera packages/pkcore/lib/src/data/generated/item_es.dart: descripciones
de objetos en español (textos oficiales de los juegos) a partir de los CSV
de PokeAPI (BSD-3-Clause).

Uso: python3 tool/gen_item_es.py <dir_csv_pokeapi> <commit> <fecha_commit> <ids.txt>
  CSV: items.csv, item_flavor_text.csv, version_groups.csv
  Fuente: https://github.com/PokeAPI/pokeapi (data/v2/csv), siempre dentro de .scratch/.
  (commit y fecha: `gh api repos/PokeAPI/pokeapi/commits/master`.)

Para cada objeto se toma el texto en español (language_id 7) del grupo de
versiones más reciente que lo tenga. La clave es el id de Showdown (el
identificador de PokeAPI sin guiones). Sin texto, la app usa el inglés.
"""
import csv, json, os, sys

src, commit, date = sys.argv[1], sys.argv[2], sys.argv[3]
# Ids de Showdown de los objetos con combate (gen9 + champions; uno por línea):
# `Dex.mod(m).items.all()` con `exists && !isNonstandard`.
wanted = set(open(sys.argv[4]).read().split())
out = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                   '../packages/pkcore/lib/src/data/generated/item_es.dart')

def rows(name):
    with open(os.path.join(src, name), newline='', encoding='utf-8') as f:
        return list(csv.DictReader(f))

# PokeAPI llama `stick` al objeto que Showdown llama `leek`.
ALIAS = {'stick': 'leek'}
ident = {int(r['id']): ALIAS.get(r['identifier'], r['identifier']).replace('-', '') for r in rows('items.csv')}
order = {int(r['id']): int(r['order']) for r in rows('version_groups.csv')}
best = {}
for r in rows('item_flavor_text.csv'):
    if r['language_id'] != '7':
        continue
    a, vg = int(r['item_id']), int(r['version_group_id'])
    text = ' '.join(r['flavor_text'].split())
    if ident.get(a) in wanted and text and (a not in best or order[vg] > best[a][0]):
        best[a] = (order[vg], text)
data = {ident[a]: t for a, (_, t) in sorted(best.items(), key=lambda x: ident[x[0]])}

with open(out, 'w', encoding='utf-8') as f:
    f.write('// GENERADO por tool/gen_item_es.py — no editar a mano.\n')
    f.write(f'// Fuente: PokeAPI (BSD-3-Clause), data/v2/csv, commit {commit} ({date}).\n')
    f.write('// ignore_for_file: lines_longer_than_80_chars\n\n')
    f.write(f"const kItemEsCommit = '{commit}';\n")
    f.write(f"const kItemEsDate = '{date}';\n\n")
    f.write("const kItemEsJson = r'''\n")
    f.write(json.dumps(data, ensure_ascii=False, separators=(',', ':')))
    f.write("\n''';\n")
print(len(data), 'items')
