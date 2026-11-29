#!/usr/bin/env python3
"""Genera packages/pkcore/lib/src/data/generated/ability_es.dart: descripciones
de habilidades en español (textos oficiales de los juegos) a partir de los CSV
de PokeAPI (BSD-3-Clause).

Uso: python3 tool/gen_ability_es.py <dir_csv_pokeapi> <commit> <fecha_commit>
  CSV: abilities.csv, ability_flavor_text.csv, version_groups.csv
  Fuente: https://github.com/PokeAPI/pokeapi (data/v2/csv), siempre dentro de .scratch/.
  (commit y fecha: `gh api repos/PokeAPI/pokeapi/commits/master`.)

Para cada habilidad se toma el texto en español (language_id 7) del grupo de
versiones más reciente que lo tenga. La clave es el id de Showdown (el
identificador de PokeAPI sin guiones). Sin texto, la app usa el inglés.
"""
import csv, json, os, sys

src, commit, date = sys.argv[1], sys.argv[2], sys.argv[3]
out = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                   '../packages/pkcore/lib/src/data/generated/ability_es.dart')

def rows(name):
    with open(os.path.join(src, name), newline='', encoding='utf-8') as f:
        return list(csv.DictReader(f))

ident = {int(r['id']): r['identifier'].replace('-', '') for r in rows('abilities.csv')}
order = {int(r['id']): int(r['order']) for r in rows('version_groups.csv')}
best = {}
for r in rows('ability_flavor_text.csv'):
    if r['language_id'] != '7':
        continue
    a, vg = int(r['ability_id']), int(r['version_group_id'])
    text = ' '.join(r['flavor_text'].split())
    if a in ident and text and (a not in best or order[vg] > best[a][0]):
        best[a] = (order[vg], text)
data = {ident[a]: t for a, (_, t) in sorted(best.items(), key=lambda x: ident[x[0]])}

with open(out, 'w', encoding='utf-8') as f:
    f.write('// GENERADO por tool/gen_ability_es.py — no editar a mano.\n')
    f.write(f'// Fuente: PokeAPI (BSD-3-Clause), data/v2/csv, commit {commit} ({date}).\n')
    f.write('// ignore_for_file: lines_longer_than_80_chars\n\n')
    f.write(f"const kAbilityEsCommit = '{commit}';\n")
    f.write(f"const kAbilityEsDate = '{date}';\n\n")
    f.write("const kAbilityEsJson = r'''\n")
    f.write(json.dumps(data, ensure_ascii=False, separators=(',', ':')))
    f.write("\n''';\n")
print(len(data), 'abilities')
