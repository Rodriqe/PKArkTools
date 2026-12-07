#!/usr/bin/env python3
"""Genera las tablas del Pokéwalker de HeartGold/SoulSilver para pkcore.

Uso:
    python3 tool/gen_pokewalker_data.py <ruta a PKHeX.Core> <pokewalker.html de altissimo1> \
        packages/pkcore/lib/src/data/generated/pokewalker_data.dart

Fuentes (todas con licencia compatible, GPL-3.0):
  * PKHeX.Core (GPL-3.0, https://github.com/kwsch/PKHeX), `PokewalkerCourse4`,
    `EncounterStatic4Pokewalker` y `PokewalkerRNG`:
      - Resources/legality/wild/Gen4/encounter_walker4.pkl: por ruta, 6 ranuras de
        12 bytes (u16 especie, u8 nivel, u8 género 0♂ 1♀ 2 sin género, 4×u16 movimientos).
        Es el mismo recurso con el que PKHeX valida los Pokémon capturados con el Pokéwalker.
      - Resources/byte/personal/personal_hgss: amistad base de la especie (offset 0x12).
      - Resources/text/game/walkercourses_hgss/text_walkercourses_{en,es}.txt: nombres de las rutas.
      - Resources/text/items/text_Items_en.txt: nombres de objetos (id de Gen 4 = línea).
  * «Pokéwalker Information» de Altissimo1
    (https://altissimo1.github.io/Main-Series/HGSS/pokewalker.html, GPL-3.0,
    https://github.com/Altissimo1/altissimo1.github.io, commit 2203b855 del 2026-10-22):
    vatios para desbloquear cada ruta, tipos ventajosos, y por ruta los pasos y
    el peso (probabilidad) de cada Pokémon y de los 10 objetos. Las rutas siguen
    el orden de PKHeX (0 = Refreshing Field … 26 = Amity Meadow).

La mecánica (1 vatio cada 20 pasos, Pokéradar 10 W, radar de objetos 3 W, EXP 1 por paso,
combate de 4 PS y tabla de captura) está documentada en `docs/usuario/paseo.md` con
las fuentes (Cave of Dragonflies «Pokéwalker Battle Mechanics», Bulbapedia).

Solo biblioteca estándar. Salida: `kWalkerCourses`, una cadena compacta por ruta.
"""
import os
import re
import struct
import sys
from html.parser import HTMLParser

PK, HTML, OUT = sys.argv[1], sys.argv[2], sys.argv[3]

SPECIES_SLOTS = 6
SLOT_SIZE = 12
COURSES = 27
# Ids de tipo de PKHeX moderno (Normal=0 … Steel=8, Fire=9 …).
TYPES = ['Normal', 'Fighting', 'Flying', 'Poison', 'Ground', 'Rock', 'Bug', 'Ghost', 'Steel', 'Fire',
         'Water', 'Grass', 'Electric', 'Psychic', 'Ice', 'Dragon', 'Dark', 'Fairy']
ITEM_ALIASES = {  # nombre de Gen 4 de la página → nombre de la lista de PKHeX
    'parlyz heal': 'paralyze heal',
    'energypowder': 'energy powder',
    'tinymushroom': 'tiny mushroom',
    'poisonpowder': 'poison powder',
    'x special': 'x sp. atk',
    'x defend': 'x defense',
}


def read_text(rel):
    with open(os.path.join(PK, 'Resources', 'text', rel), encoding='utf-8-sig') as f:
        return [l.rstrip('\r\n') for l in f.read().split('\n')]


def norm(s):
    return re.sub(r'[^a-z0-9]', '', s.lower())


# --------------------------------------------------------------------- PKHeX
walker = open(os.path.join(PK, 'Resources', 'legality', 'wild', 'Gen4', 'encounter_walker4.pkl'), 'rb').read()
assert len(walker) == COURSES * SPECIES_SLOTS * SLOT_SIZE, len(walker)
personal = open(os.path.join(PK, 'Resources', 'byte', 'personal', 'personal_hgss'), 'rb').read()
names_en = [n for n in read_text('game/walkercourses_hgss/text_walkercourses_en.txt') if n]
names_es = [n for n in read_text('game/walkercourses_hgss/text_walkercourses_es.txt') if n]
assert len(names_en) == COURSES and len(names_es) == COURSES
items_en = read_text('items/text_Items_en.txt')
item_ids = {}
for i, n in enumerate(items_en):
    if n and i <= 467 and norm(n) not in item_ids:
        item_ids[norm(n)] = i


def item_id(name):
    tm = re.match(r'TM(\d+) ', name)
    if tm:  # Gen 4: MT01 = 328 … MT92 = 419
        return 327 + int(tm.group(1))
    key = ITEM_ALIASES.get(name.lower(), name)
    if norm(key) not in item_ids:
        raise SystemExit(f'objeto desconocido: {name}')
    return item_ids[norm(key)]


# ------------------------------------------------------------- altissimo1
class Page(HTMLParser):
    """Recorre h4 (ruta), p (desbloqueo) y las dos tablas (Pokémon, Objetos)."""

    def __init__(self):
        super().__init__()
        self.courses = []  # dict(id, text, pokemon rows, item rows)
        self.cur = None
        self.tag = ''
        self.cell = None
        self.row = None
        self.table = None
        self.in_p = False
        self.p_text = ''

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == 'h4' and a.get('id'):
            self.cur = {'id': a['id'], 'unlock': '', 'pokemon': [], 'items': []}
            self.courses.append(self.cur)
        elif tag == 'p' and self.cur is not None and not self.cur['unlock']:
            self.in_p, self.p_text = True, ''
        elif tag == 'caption':
            self.tag = 'caption'
        elif tag == 'tr':
            self.row = []
        elif tag == 'td' and self.row is not None:
            self.cell = ''

    def handle_endtag(self, tag):
        if tag == 'p' and self.in_p:
            self.in_p = False
            self.cur['unlock'] = ' '.join(self.p_text.split())
        elif tag == 'caption':
            self.tag = ''
        elif tag == 'td' and self.cell is not None:
            self.row.append(' '.join(self.cell.split()))
            self.cell = None
        elif tag == 'tr' and self.row is not None:
            if self.cur is not None and self.table and self.row:
                self.cur[self.table].append(self.row)
            self.row = None

    def handle_data(self, data):
        if self.in_p:
            self.p_text += data
        elif self.tag == 'caption':
            self.table = 'pokemon' if data.strip() == 'Pokémon' else 'items' if data.strip() == 'Items' else None
        elif self.cell is not None:
            self.cell += data


page = Page()
page.feed(open(HTML, encoding='utf-8').read())
assert len(page.courses) == COURSES, len(page.courses)


def parse_unlock(text):
    """(tipo, vatios, requiere Pokédex Nacional, [3 tipos ventajosos])."""
    m = re.search(r'Advantageous types are (.*?)\.', text)
    adv = [TYPES.index(t.strip()) for t in re.split(r',\s*(?:and\s+)?|\s+and\s+', m.group(1)) if t.strip()]
    assert len(adv) == 3, text
    w = re.search(r'requires (\d+) watts( and the National Pok.dex)? to unlock', text)
    if w:
        return 'w', int(w.group(1)), 1 if w.group(2) else 0, adv
    if 'GTS' in text:
        return 'gts', 0, 0, adv
    if 'Jirachi' in text:
        return 'jirachi', 0, 0, adv
    if 'Wi-Fi' in text:
        return 'wifi', 0, 0, adv
    if 'Nintendo event' in text:
        return 'nintendo', 0, 0, adv
    if 'event' in text:
        return 'event', 0, 0, adv
    raise SystemExit('desbloqueo desconocido: ' + text)


def pokemon_rows(rows):
    """Las filas de la tabla alternan (datos, iconos de tipo); solo vale la de datos."""
    out = []
    for r in rows:
        if len(r) >= 8 and r[0] in ('A', 'B', 'C'):
            out.append(r)
    assert len(out) == 6, out
    return out


lines = []
for c in range(COURSES):
    pc = page.courses[c]
    kind, watts, dex, adv = parse_unlock(pc['unlock'])
    prows = pokemon_rows(pc['pokemon'])
    mons = []
    for s in range(SPECIES_SLOTS):
        sp, lv, gender, m1, m2, m3, m4 = struct.unpack_from('<HBB4H', walker, (c * SPECIES_SLOTS + s) * SLOT_SIZE)
        r = prows[s]
        group = 'ABC'[s // 2]
        assert r[0] == group, (c, s, r)
        steps, weight = int(r[-2]), int(r[-1])
        assert int(r[3]) == lv, (c, s, r, lv)  # el nivel de la página coincide con PKHeX
        friend = personal[sp * 0x2C + 0x12]  # amistad base del OT (PersonalInfo4.BaseFriendship)
        mons.append((sp, lv, gender, (m1, m2, m3, m4), steps, weight, friend))
    items = []
    for r in pc['items']:
        items.append((item_id(r[0]), int(r[1]), int(r[2])))
    assert len(items) == 10, (c, items)
    pm = ';'.join(f'{sp},{lv},{g},{m[0]}.{m[1]}.{m[2]}.{m[3]},{st},{w},{fr}' for sp, lv, g, m, st, w, fr in mons)
    it = ';'.join(f'{i},{st},{w}' for i, st, w in items)
    row = f"{names_en[c]}|{names_es[c]}|{kind}|{watts}|{dex}|{'.'.join(map(str, adv))}|{pm}|{it}"
    lines.append("  '" + row.replace("'", "\\'") + "',")

with open(OUT, 'w', encoding='utf-8') as f:
    f.write('''// GENERADO por tool/gen_pokewalker_data.py: no editar a mano.
// Fuentes: PKHeX.Core (GPL-3.0) `encounter_walker4.pkl` + nombres de rutas, y
// «Pokéwalker Information» de Altissimo1 (GPL-3.0, commit 2203b855):
// vatios de desbloqueo, tipos ventajosos, pasos y pesos de Pokémon y objetos.
//
// Cada ruta, en el orden de PKHeX `PokewalkerCourse4` (0 = Refreshing Field … 26 = Amity Meadow):
//   nombreEn|nombreEs|desbloqueo|vatios|pokedexNacional|tipos|pokémon|objetos
//   desbloqueo: w (vatios) | gts | jirachi | wifi | nintendo | event
//   tipos: 3 ids de tipo separados por «.»
//   pokémon (6, grupos A A B B C C): especie,nivel,género(0♂ 1♀ 2 sin género),mov.mov.mov.mov,pasos,peso,amistad base
//   objetos (10, de más a menos pasos): id Gen 4,pasos,peso
const List<String> kWalkerCourses = <String>[
''')
    f.write('\n'.join(lines))
    f.write('\n];\n')
print(f'{COURSES} rutas -> {OUT}')
