#!/usr/bin/env python3
"""Genera data/tcg/meta.json: el «Top de mazos» y los «Ganadores» del Pokémon
TCG (cartas físicas / TCG Live) en formato Estándar, para Combate → Cartas.

  python3 tool/gen_tcg_meta.py                  # descarga y escribe
  python3 tool/gen_tcg_meta.py --validate FILE  # solo valida un meta.json
  python3 tool/gen_tcg_meta.py --commit-message FILE

Fuentes (docs/datos-tcg.md):
  * Limitless (https://play.limitlesstcg.com/api, API pública sin clave):
    torneos de PTCG en formato STANDARD, su clasificación (mazo, récord y
    lista) y sus detalles (reglas especiales / cartas prohibidas).
  * TCGdex (https://api.tcgdex.net/v2/{en,es}): datos e imágenes de las cartas.

Reglas: solo GET anónimos; respeta las cabeceras `ratelimit` de Limitless
(50 peticiones cada 5 min: espera lo que haga falta); nunca se guardan nombres
ni usuarios de jugadores; si algo falla, sale con error sin escribir nada
(queda el último JSON bueno).
"""
import argparse
import concurrent.futures as cf
import datetime as dt
import hashlib
import json
import os
import re
import sys
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'data/tcg/meta.json'
SCHEMA = 2
UA = 'pkarktools-data/1.0'

LIMITLESS = 'https://play.limitlesstcg.com/api'
TCGDEX = 'https://api.tcgdex.net/v2'

MIN_PLAYERS = 50  # jugadores mínimos por torneo
WINDOW_DAYS = 7  # ventana reciente
MAX_TOURNAMENTS = 30  # los más recientes que cumplan los criterios
MIN_TOURNAMENTS = 3  # por debajo, no se publica nada
MIN_DECK_COUNT = 3  # mazos publicados: arquetipos con al menos tantos jugadores
DECK_SIZE = 60

# Nombres de torneo con reglas especiales (además de `specialRules` y
# `bannedCards` de /details, que es lo fiable).
SPECIAL_NAME = re.compile(
    r'dragapult[- ]?free|ban ?list|banned|no[- ]ex\b|prerelease|pre-release|draft|sealed|limited|'
    r'theme deck|rental|proxy|random|chaos|\bgauntlet\b|restricted|handicap|\bvintage\b|\bexpanded\b|'
    r'\bunlimited\b|\bglc\b|\bgym leader challenge\b|mono[- ]type|singleton|\bpauper\b',
    re.I)

# Etiquetas de TCGdex del tipo de carta, por la sección de Limitless.
SECTIONS = ('pokemon', 'trainer', 'energy')


class MetaError(Exception):
    pass


# ---- HTTP ----------------------------------------------------------------

_MISS = object()


class Http:
    """GET con reintentos y, opcionalmente, caché en disco (solo para pruebas
    locales: `TCG_CACHE_DIR`; en la Action no se usa)."""

    def __init__(self, cache_dir: str | None = None):
        self.cache = Path(cache_dir) if cache_dir else None
        if self.cache:
            self.cache.mkdir(parents=True, exist_ok=True)

    def _path(self, url: str, method: str) -> Path:
        return self.cache / (hashlib.sha1(f'{method} {url}'.encode()).hexdigest() + '.json')

    def _read(self, url: str, method: str):
        if not self.cache:
            return _MISS
        try:
            return json.loads(self._path(url, method).read_text())
        except (OSError, ValueError):
            return _MISS

    def _write(self, url: str, method: str, data) -> None:
        if not self.cache:
            return
        p = self._path(url, method)
        tmp = p.with_name(f'{p.name}.{os.getpid()}.{threading.get_ident()}.tmp')
        tmp.write_text(json.dumps(data))
        os.replace(tmp, p)  # atómico: otro hilo nunca lee un archivo a medias

    def request(self, url: str, method: str = 'GET'):
        """→ (status, headers dict en minúsculas, cuerpo bytes). No lanza por 4xx."""
        for attempt in range(4):
            try:
                req = urllib.request.Request(url, method=method, headers={'User-Agent': UA})
                with urllib.request.urlopen(req, timeout=60) as r:
                    return r.status, {k.lower(): v for k, v in r.headers.items()}, r.read()
            except urllib.error.HTTPError as e:
                headers = {k.lower(): v for k, v in e.headers.items()}
                if e.code in (429, 502, 503, 504) and attempt < 3:
                    wait = headers.get('retry-after', '')
                    time.sleep(min(float(wait) if wait.isdigit() else 10 * (attempt + 1), 330))
                    continue
                return e.code, headers, e.read()
            except OSError as e:
                if attempt == 3:
                    raise MetaError(f'{url}: {e}')
                time.sleep(3 * (attempt + 1))
        raise AssertionError

    def json(self, url: str):
        """→ JSON o None si 404."""
        cached = self._read(url, 'GET')
        if cached is not _MISS:
            return cached
        status, _, body = self.request(url)
        if status == 404:
            data = None
        elif status != 200:
            raise MetaError(f'{url}: HTTP {status}')
        else:
            data = json.loads(body)
        self._write(url, 'GET', data)
        return data

    def exists(self, url: str) -> bool:
        cached = self._read(url, 'HEAD')
        if cached is not _MISS:
            return cached
        status, _, _ = self.request(url, 'HEAD')
        if status not in (200, 404, 403):
            raise MetaError(f'{url}: HTTP {status}')
        ok = status == 200
        self._write(url, 'HEAD', ok)
        return ok


class Limitless:
    """API de Limitless respetando `ratelimit: "50-in-5min"; r=<restantes>; t=<s hasta reinicio>`."""

    def __init__(self, http: Http, sleep=time.sleep, margin: int = 2):
        self.http, self.sleep, self.margin = http, sleep, margin
        self.remaining: int | None = None
        self.reset = 300

    def __call__(self, path: str):
        if self.remaining is not None and self.remaining <= self.margin:
            print(f'  límite de Limitless: esperando {self.reset + 1} s', file=sys.stderr)
            self.sleep(self.reset + 1)
            self.remaining = None
        for attempt in range(3):
            status, headers, body = self.http.request(f'{LIMITLESS}/{path}')
            m = re.search(r'r=(\d+)', headers.get('ratelimit', ''))
            t = re.search(r't=(\d+)', headers.get('ratelimit', ''))
            if m:
                self.remaining = int(m.group(1))
            if t:
                self.reset = int(t.group(1))
            if status == 429:
                self.sleep(self.reset + 1)
                self.remaining = None
                continue
            if status != 200:
                raise MetaError(f'Limitless {path}: HTTP {status}')
            return json.loads(body)
        raise MetaError(f'Limitless {path}: demasiadas peticiones (429)')


# ---- TCGdex --------------------------------------------------------------

def norm_number(n: str) -> str:
    """«054», «54» → «54»; «TG05» → «tg5»; sirve para comparar numeraciones."""
    n = n.strip().lower()
    m = re.fullmatch(r'([a-z]*)0*(\d+)([a-z]*)', n)
    return f'{m.group(1)}{m.group(2)}{m.group(3)}' if m else n


def printed_number(num, official, set_name: str = '') -> str:
    """Número como lo imprime la carta: «086/088» (el total lleva los mismos dígitos
    que el número), «4/102» en sets antiguos, «TG05» si el set no declara total.
    Los números con letras (TG05, RC1…) se dejan como los da TCGdex. Las promos
    «Black Star» (SVP 044, MEP 011, SWSH001…) llevan solo el número aunque TCGdex
    cuente un «oficial» (comprobado sobre las cartas impresas)."""
    num = str(num).strip()
    if 'promo' in (set_name or '').lower():
        return num
    try:
        total = int(official)
    except (TypeError, ValueError):
        return num
    if total <= 0:
        return num
    t = str(total)
    if num.isdigit():
        t = t.zfill(len(num))
    return f'{num}/{t}'


def norm_name(n: str) -> str:
    return re.sub(r'[^a-z0-9]', '', n.lower().replace('é', 'e'))


class TcgDex:
    """Correspondencia de cartas de Limitless con TCGdex y sus datos (en/es)."""

    def __init__(self, http: Http):
        self.http = http
        self._lock = threading.Lock()
        self._sets: dict[str, list[str]] = {}
        self._set_cards: dict[str, dict[str, str]] = {}
        self._set_info: dict[str, dict] = {}
        self._cards: dict[tuple[str, str], dict | None] = {}
        self._img: dict[str, bool] = {}
        self._name_legal: dict[str, bool] = {}
        self.species = Species(http)

    def _cached(self, store: dict, key, fn):
        with self._lock:
            if key in store:
                return store[key]
        v = fn()
        with self._lock:
            store[key] = v
        return v

    def set_ids(self, code: str) -> list[str]:
        """Código de set de Limitless (MEG, PRE…) → ids de TCGdex, vía `abbreviation.official`."""
        def load():
            q = urllib.parse.urlencode({'abbreviation.official': f'eq:{code}'})
            rows = self.http.json(f'{TCGDEX}/en/sets?{q}') or []
            return [r['id'] for r in rows]
        return self._cached(self._sets, code, load)

    def set_cards(self, set_id: str) -> dict[str, str]:
        """{número normalizado: id de carta} de un set."""
        def load():
            d = self.http.json(f'{TCGDEX}/en/sets/{set_id}') or {}
            self._set_info[set_id] = {'releaseDate': d.get('releaseDate', ''), 'name': d.get('name', '')}
            return {norm_number(c['localId']): c['id'] for c in d.get('cards', [])}
        return self._cached(self._set_cards, set_id, load)

    def set_release(self, set_id: str) -> str:
        self.set_cards(set_id)
        return self._set_info.get(set_id, {}).get('releaseDate', '')

    def card(self, lang: str, card_id: str) -> dict | None:
        return self._cached(self._cards, (lang, card_id),
                            lambda: self.http.json(f'{TCGDEX}/{lang}/cards/{urllib.parse.quote(card_id)}'))

    def find_id(self, code: str, number: str) -> str | None:
        """(MEG, 54) → «me01-054»; None si TCGdex no lo conoce."""
        for sid in self.set_ids(code):
            cid = self.set_cards(sid).get(norm_number(number))
            if cid:
                return cid
        return None

    def image_ok(self, base: str | None) -> bool:
        if not base:
            return False
        return self._cached(self._img, base, lambda: self.http.exists(base + '/high.webp'))

    def name_legal(self, name: str) -> bool:
        """¿Alguna impresión de esa carta (mismo nombre) es legal en Estándar?
        Una carta con reimpresión legal vale aunque la impresión sea antigua."""
        def load():
            q = urllib.parse.urlencode({'name': f'eq:{name}', 'legal.standard': 'true'})
            return bool(self.http.json(f'{TCGDEX}/en/cards?{q}'))
        return self._cached(self._name_legal, name, load)

    def search(self, name: str, category: str) -> list[dict]:
        q = urllib.parse.urlencode({'name': f'eq:{name}', 'category': f'eq:{category}'})
        return self.http.json(f'{TCGDEX}/en/cards?{q}') or []


# ---- cartas --------------------------------------------------------------

# Tipos de energía del JCC: nombre de TCGdex → símbolo (el que sale en el texto
# como `{R}`). En la carta impresa son siempre símbolos, nunca palabras.
TYPE_CODES = {'Grass': 'G', 'Fire': 'R', 'Water': 'W', 'Lightning': 'L', 'Psychic': 'P', 'Fighting': 'F',
              'Darkness': 'D', 'Metal': 'M', 'Dragon': 'N', 'Colorless': 'C', 'Fairy': 'Y'}
ES_TYPE_CODES = {'Planta': 'G', 'Fuego': 'R', 'Agua': 'W', 'Rayo': 'L', 'Psíquico': 'P', 'Psíquica': 'P',
                 'Lucha': 'F', 'Oscuro': 'D', 'Oscura': 'D', 'Metálico': 'M', 'Metálica': 'M',
                 'Dragón': 'N', 'Incoloro': 'C', 'Incolora': 'C', 'Hada': 'Y'}
CODES = frozenset(TYPE_CODES.values()) - {'Y'}  # Hada ya no existe en el JCC actual: sin símbolo, no se publica
# Palabra de tipo de las Energías Básicas oficiales en español («Energía Psíquica
# Básica»): sustituye a la inglesa que TCGdex deja en algunos nombres.
ES_ENERGY_WORD = {'G': 'Planta', 'R': 'Fuego', 'W': 'Agua', 'L': 'Rayo', 'P': 'Psíquica', 'F': 'Lucha',
                  'D': 'Oscura', 'M': 'Metálica', 'C': 'Incolora', 'Y': 'Hada', 'N': 'Dragón'}
EN_TYPE_WORDS = re.compile(r'\b(' + '|'.join(TYPE_CODES) + r')\b')
# En inglés una palabra de tipo es un símbolo en la carta cuando califica a un Pokémon o una Energía
# («Dragon Pokémon», «Colorless Mega Evolution Pokémon ex»); «Metal Saucer» es un nombre de carta.
EN_TYPE_SYMBOL = re.compile(r'\b(' + '|'.join(TYPE_CODES) + r')\b(?= (?:Mega Evolution )?(?:Pok[eé]mon|Energy)\b)')
# Otras palabras inglesas que no deben quedar en un texto español.
EN_LEFTOVERS = re.compile(
    r'\b(Basic|Energy|Trainer|Supporter|Stadium|Stage|Item|Tool|the|your|you|this|that|attached|damage|opponent|'
    r'Pokemon)\b')
BASIC_ENERGY = re.compile(r'^Basic (' + '|'.join(TYPE_CODES) + r') Energy$')
STAGES = {'Basic': 'basic', 'Stage1': 'stage1', 'Stage2': 'stage2'}
ES_STAGES = {'Básico': 'basic', 'Fase 1': 'stage1', 'Fase 2': 'stage2'}
FIXES_FILE = Path(__file__).resolve().parent / 'tcg_stage_fixes.json'


def plain_text(s):
    """Texto de TCGdex sin marcas HTML (`<p>`, `<em>`, `<span class="energy-symbol
    Fire" title="Fuego">Fire</span>`): el `span` de un tipo pasa a su símbolo
    `{R}` (como en la carta impresa); los párrafos se separan con una línea en blanco."""
    if not isinstance(s, str) or '<' not in s:
        return s

    def symbol(m):
        for word in re.findall(r'[A-Za-z]+', m.group(1)):
            if word in TYPE_CODES:
                return '{' + TYPE_CODES[word] + '}'
        return m.group(2)

    s = re.sub(r'<span\b[^>]*\bclass="([^"]*)"[^>]*>(.*?)</span>', symbol, s, flags=re.S)
    s = re.sub(r'</p>\s*<p[^>]*>', '\n\n', s)
    s = re.sub(r'<br\s*/?>', '\n', s)
    s = re.sub(r'<[^>]+>', '', s)
    return re.sub(r'[ \t]+', ' ', s).strip()


def symbolize(s, lang: str):
    """Texto de una carta con los tipos como símbolos `{X}`. En español, las
    palabras de tipo inglesas que TCGdex deja sin traducir («Pokémon Dragon»,
    «por Colorless») son en la carta símbolos: se sustituyen por su código."""
    s = plain_text(s)
    if isinstance(s, str):
        rule = EN_TYPE_WORDS if lang == 'es' else EN_TYPE_SYMBOL
        s = rule.sub(lambda m: '{' + TYPE_CODES[m.group(1)] + '}', s)
    return s


def type_code(name: str, lang: str):
    return (ES_TYPE_CODES if lang == 'es' else TYPE_CODES).get(name)


def type_codes(names, lang: str, warn=None) -> list:
    out = []
    for n in names or []:
        c = type_code(n, lang)
        if c is None:
            if warn:
                warn(f'tipo desconocido «{n}» ({lang})')
            continue
        out.append(c)
    return out


def trim_card(c: dict, lang: str = 'en', warn=None) -> dict:
    """Los campos de una carta de TCGdex que enseña la app (nunca precios). Los
    tipos (de la carta, costes, debilidad, resistencia) pasan a símbolos. No se
    guardan la rareza (TCGdex la deja sin traducir en muchas cartas españolas)
    ni la fase ni el tipo de energía (se calculan aparte, ver `classify`)."""
    out: dict = {'name': c.get('name', '')}
    for k in ('hp', 'evolveFrom', 'trainerType', 'retreat', 'suffix'):
        if c.get(k) not in (None, '', []):
            out[k] = c[k]
    for k in ('stage', 'energyType'):  # solo para `classify`
        if c.get(k) not in (None, ''):
            out['_' + k] = c[k]
    if c.get('effect'):
        out['effect'] = symbolize(c['effect'], lang)
    if (c.get('set') or {}).get('name'):
        out['set'] = c['set']['name']
    if c.get('types'):
        out['types'] = type_codes(c['types'], lang, warn)
    if c.get('attacks'):
        atks = []
        for a in c['attacks']:
            o = {k: (symbolize(a[k], lang) if k == 'effect' else a[k]) for k in ('name', 'damage', 'effect')
                 if a.get(k) not in (None, '', [])}
            o['cost'] = type_codes(a.get('cost'), lang, warn)
            atks.append({k: o[k] for k in ('name', 'cost', 'damage', 'effect') if k in o})
        out['attacks'] = atks
    if c.get('abilities'):
        out['abilities'] = [
            {k: (symbolize(a[k], lang) if k == 'effect' else a[k]) for k in ('name', 'type', 'effect') if a.get(k) not in (None, '')}
            for a in c['abilities']
        ]
    for src, dst in (('weaknesses', 'weakness'), ('resistances', 'resistance')):
        if c.get(src):
            out[dst] = [{'type': type_code(w['type'], lang) or w['type'], 'value': w.get('value', '')} for w in c[src]]
    return out


def merge_es(en: dict, es: dict) -> dict:
    """El español completa con el inglés lo que no tenga (nunca otro idioma)."""
    out = dict(en)
    for k, v in es.items():
        if v not in (None, '', []):
            out[k] = v
    if en.get('attacks') and es.get('attacks') and len(en['attacks']) == len(es['attacks']):
        out['attacks'] = [{**ea, **{k: v for k, v in sa.items() if v not in (None, '', [])}}
                          for ea, sa in zip(en['attacks'], es['attacks'])]
    elif en.get('attacks'):
        out['attacks'] = en['attacks']
    return out


def mixed_language(name_es: str, name_en: str) -> bool:
    """El nombre español mezcla palabras inglesas de tipo que el nombre inglés
    no tiene en esa posición (p. ej. «Energía Psychic Telepática»)."""
    return bool(EN_TYPE_WORDS.search(name_es)) and name_es != name_en


def fix_energy_name(name_es: str):
    """«Energía Psychic Telepática» → «Energía Psíquica Telepática»: en la carta
    impresa ese hueco es el SÍMBOLO del tipo; se pone la palabra de tipo que
    usan las Energías Básicas oficiales. → (nombre, ¿cambió?)."""
    new = EN_TYPE_WORDS.sub(lambda m: ES_ENERGY_WORD[TYPE_CODES[m.group(1)]], name_es)
    return new, new != name_es


def _same_codes(a, b):
    return list(a or []) == list(b or [])


def cross_language(rec: dict, warn) -> None:
    """Los símbolos (tipos, costes, debilidad, resistencia) no dependen del
    idioma: si el español no coincide con el inglés, manda el inglés."""
    en, es = rec['en'], rec['es']
    if not _same_codes(en.get('types'), es.get('types')):
        warn('tipos distintos en inglés y español (TCGdex): se usan los ingleses')
        es['types'] = en.get('types', [])
    for ea, sa in zip(en.get('attacks') or [], es.get('attacks') or []):
        if not _same_codes(ea.get('cost'), sa.get('cost')):
            warn(f"coste de «{ea['name']}» distinto en inglés y español (TCGdex): se usa el inglés")
            sa['cost'] = ea['cost']
    for key in ('weakness', 'resistance'):
        if [w['type'] for w in en.get(key, [])] != [w['type'] for w in es.get(key, [])]:
            warn(f'{key} distinta en inglés y español (TCGdex): se usa la inglesa')
            es[key] = en.get(key, [])
        else:
            for ew, sw in zip(en.get(key, []), es.get(key, [])):
                sw['value'] = ew['value']


# ---- fase y evolución -----------------------------------------------------

class Species:
    """Línea evolutiva oficial (PokeAPI, BSD-3) para comprobar la fase y «Evoluciona de»."""

    API = 'https://pokeapi.co/api/v2/pokemon-species'

    def __init__(self, http: Http):
        self.http = http
        self._lock = threading.Lock()
        self._by_slug: dict[str, dict | None] = {}

    @staticmethod
    def slug(name: str) -> str:
        s = name.lower().replace('é', 'e').replace('’', "'").replace('♀', '-f').replace('♂', '-m')
        s = re.sub(r"[.']", '', s)
        return re.sub(r'[^a-z0-9]+', '-', s).strip('-')

    @staticmethod
    def base_name(card_name: str) -> str:
        """«Mega Golisopod ex» → «Golisopod»; «Hop's Trevenant» → «Trevenant»."""
        n = re.sub(r"^.+?['’]s ", '', card_name)
        n = re.sub(r'^(Mega|Bloodmoon|Paldean|Hisuian|Galarian|Alolan|Cornerstone Mask|Teal Mask|Wellspring Mask) ', '', n)
        n = re.sub(r' (ex|EX|V|VMAX|VSTAR|BREAK)$', '', n)
        n = re.sub(r' [XYZ]$', '', n) if re.match(r'^(Charizard|Mewtwo|Garchomp|Absol|Lucario) [XYZ]$', n) else n
        return n.strip()

    def get(self, slug: str) -> dict | None:
        with self._lock:
            if slug in self._by_slug:
                return self._by_slug[slug]
        raw = self.http.json(f'{self.API}/{slug}')
        info = None
        if raw:
            names = {n['language']['name']: n['name'] for n in raw.get('names', [])}
            pre = (raw.get('evolves_from_species') or {}).get('name')
            info = {'slug': slug, 'en': names.get('en'), 'es': names.get('es'), 'baby': bool(raw.get('is_baby')),
                    'pre': pre}
        with self._lock:
            self._by_slug[slug] = info
        return info

    def lookup(self, card_name: str) -> dict | None:
        base = self.base_name(card_name)
        words = base.split()
        for cand in dict.fromkeys([base, words[-1] if words else base]):
            info = self.get(self.slug(cand))
            if info:
                return info
        return None

    def options(self, info: dict) -> list[tuple[int, dict | None]]:
        """Fases posibles en el JCC: (fase, especie de la que evoluciona). El JCC
        salta a veces el Pokémon bebé (Budew→Roselia→Roserade es Básico→Fase 1)."""
        anc: list[dict] = []
        cur = info
        while cur and cur.get('pre'):
            p = self.get(cur['pre'])
            if not p:
                break
            anc.append(p)
            cur = p
        direct = (len(anc), anc[0] if anc else None)
        no_baby = (len([a for a in anc if not a['baby']]), anc[0] if anc and not anc[0]['baby'] else None)
        return [direct] if direct[0] == no_baby[0] and direct[1] == no_baby[1] else [direct, no_baby]


def load_fixes() -> dict:
    """Fase/«Evoluciona de» comprobadas a mano contra la carta impresa (clave «nombre|PS»)."""
    try:
        return json.loads(FIXES_FILE.read_text(encoding='utf-8')).get('confirmed', {})
    except FileNotFoundError:
        return {}


def stage_of(dex: 'TcgDex', rec: dict, warn) -> None:
    """Fija `rec['stage']` (basic|stage1|stage2) y `evolveFrom` por idioma de una
    carta Pokémon, cruzando inglés/español, «Evoluciona de» y la línea evolutiva
    oficial. Lo que se contradice y no está confirmado a mano contra la carta
    impresa (tcg_stage_fixes.json) no se muestra."""
    en, es = rec['en'], rec.get('es') or rec['en']
    s_en, s_es = en.pop('_stage', None), es.pop('_stage', None)
    if s_es is None and 'es' not in rec:
        s_es = s_en
    code_en = STAGES.get(s_en) if s_en else None
    code_es = ES_STAGES.get(s_es) if (s_es and 'es' in rec) else code_en
    ef_en, ef_es = en.get('evolveFrom'), es.get('evolveFrom')
    if code_en is None and s_en:
        warn(f"fase desconocida «{s_en}»: {en['name']} (no se muestra)")
        for e in (en, es):
            e.pop('evolveFrom', None)
        return
    info = dex.species.lookup(en['name'])
    label = f"{rec.get('tcgdex', '?')} {en['name']}"
    fixes = load_fixes()
    key = f"{en['name']}|{en.get('hp', '')}"
    ef_core = re.sub(r"^.+?['’]s ", '', ef_en) if ef_en else None
    verdict = None  # 'ok' | 'conflict' | 'unverified'
    derived = None
    if info is None:
        verdict = 'unverified'
    else:
        opts = dex.species.options(info)
        by_depth = ['basic', 'stage1', 'stage2']

        def fits(d, p):
            if code_en != by_depth[min(d, 2)]:
                return False
            return bool(p) and Species.slug(ef_core) == p['slug'] if ef_core else True

        match = [(d, p) for d, p in opts if fits(d, p)]
        if code_en and match and code_es in (None, code_en):
            verdict = 'ok'
            if code_en != 'basic' and not ef_en:
                # Falta «Evoluciona de» y la línea evolutiva lo dice sin ambigüedad.
                pre = match[0][1]
                if pre and pre.get('en'):
                    derived = pre
        else:
            verdict = 'conflict'
    if verdict == 'unverified':
        if code_en and code_es in (None, code_en):
            warn(f'fase sin verificar (especie no encontrada): {label}')
        else:
            code_en = None
    elif verdict == 'conflict':
        fx = fixes.get(key)
        if fx:
            code_en = fx['stage']
            for e in (en, es):
                e.pop('evolveFrom', None)
            if fx.get('evolveFrom'):
                pre = dex.species.lookup(fx['evolveFrom'])
                if not pre or not pre.get('en'):
                    raise MetaError(f'tcg_stage_fixes.json: especie «{fx["evolveFrom"]}» sin datos')
                derived = pre
        else:
            warn(f'fase sin confirmar (TCGdex se contradice con la línea evolutiva o el español): {label} '
                 f'fase={s_en}/{s_es} evoluciona de={ef_en}; no se muestra')
            for e in (en, es):
                e.pop('evolveFrom', None)
            code_en = None
    if code_en:
        rec['stage'] = code_en
    if derived:
        en['evolveFrom'] = derived['en']
        es['evolveFrom'] = derived.get('es') or derived['en']


def classify_energy(rec: dict, warn) -> None:
    """Energía Básica de verdad solo la «Basic X Energy»; TCGdex marca como
    «Normal» (básica) varias Energías Especiales y así lo corregimos."""
    en, es = rec['en'], rec.get('es') or rec['en']
    t_en = en.pop('_energyType', None)
    es.pop('_energyType', None)
    basic = bool(BASIC_ENERGY.match(en['name']))
    rec['energy'] = 'basic' if basic else 'special'
    if basic and t_en == 'Special':
        warn(f"energía básica marcada como especial por TCGdex: {en['name']}")
    if 'es' in rec:
        new, changed = fix_energy_name(es['name'])
        if changed:
            es['name'] = new


def resolve_card(dex: 'TcgDex', code: str, number: str, name: str, section: str, warnings: list[str]) -> dict:
    """Registro de la app para una carta de Limitless (set, número, nombre)."""
    rec: dict = {'category': section}
    cid = dex.find_id(code, number)
    en = dex.card('en', cid) if cid else None
    if not en:
        warnings.append(f'carta sin TCGdex: {code} {number} {name}')
        rec['en'] = {'name': name}
        return rec
    rec['tcgdex'] = cid
    where = f'{code} {number}'

    def warn(msg):
        warnings.append(f'{msg}: {where}')

    rec['legal'] = bool((en.get('legal') or {}).get('standard'))
    rec['en'] = trim_card(en, 'en', warn)
    es = dex.card('es', cid)
    if es:
        rec['es'] = merge_es(rec['en'], trim_card(es, 'es', warn))
        cross_language(rec, warn)
        name_es = rec['es']['name']
    num = en.get('localId', number)
    official = (en.get('set') or {}).get('cardCount', {}).get('official')
    rec['number'] = printed_number(num, official, (en.get('set') or {}).get('name', ''))
    # Fase / energía (neutras al idioma) y limpieza de los textos en español.
    if section == 'energy' or en.get('category') == 'Energy':
        classify_energy(rec, warn)
    elif en.get('category') == 'Pokemon':
        stage_of(dex, rec, warn)
    for e in (rec['en'], rec.get('es') or {}):
        e.pop('_stage', None)
        e.pop('_energyType', None)
    if 'es' in rec:
        if mixed_language(rec['es']['name'], rec['en']['name']):
            warn(f"nombre español con palabras inglesas (TCGdex) «{rec['es']['name']}»")
        for left in spanish_leftovers(rec['es']):
            warn(f'texto español con palabras inglesas sin resolver «{left}»')
    # Imágenes (base sin extensión; la app añade low/high.webp). El español usa
    # la suya si existe; si no, la inglesa: nunca otro idioma.
    if dex.image_ok(en.get('image')):
        rec['en']['image'] = en['image']
    if es and dex.image_ok(es.get('image')):
        rec['es']['image'] = es['image']
    if not rec['en'].get('image'):
        alt = alternate_print(dex, rec, en, es)
        if alt:
            rec['imageFrom'] = alt['id']
            rec['en']['image'] = alt['en']
            if alt.get('es'):
                rec.setdefault('es', dict(rec['en']))['image'] = alt['es']
            elif 'es' in rec:
                rec['es'].pop('image', None)
    return rec


def spanish_texts(es: dict):
    """Todos los textos de una carta en español: nombre, efecto, ataques y habilidades."""
    yield es.get('name', '')
    yield es.get('effect') or ''
    for a in es.get('attacks') or []:
        yield a.get('name', '')
        yield a.get('effect') or ''
    for a in es.get('abilities') or []:
        yield a.get('name', '')
        yield a.get('effect') or ''
    yield es.get('trainerType') or ''


def spanish_leftovers(es: dict) -> list[str]:
    """Palabras inglesas que quedan en un texto español (tipos ya resueltos)."""
    out = []
    for t in spanish_texts(es):
        for m in list(EN_TYPE_WORDS.finditer(t)) + list(EN_LEFTOVERS.finditer(t)):
            out.append(t[max(0, m.start() - 25):m.end() + 15].replace('\n', ' '))
    return out


def alternate_print(dex: TcgDex, rec: dict, en: dict, es: dict | None) -> dict | None:
    """Imagen real de otra impresión de la misma carta (p. ej. las Energías
    Básicas de MEE/SVE, que TCGdex no ilustra): la impresión más reciente con
    imagen del mismo nombre —en Energías, con o sin «Basic»— y del mismo tipo."""
    cat = en.get('category', '')
    names = [en['name']]
    if cat == 'Energy':
        base = re.sub(r'^Basic\s+', '', en['name'])
        names = [en['name'], base, f'Basic {base}']
    cands: dict[str, dict] = {}
    for n in dict.fromkeys(names):
        for c in dex.search(n, cat):
            if c['id'] != en['id'] and c.get('image'):
                cands[c['id']] = c
    ranked = []
    for cid in cands:
        d = dex.card('en', cid)
        if not d or d.get('category') != cat:
            continue
        if cat == 'Energy' and d.get('energyType') != en.get('energyType'):
            continue
        ranked.append((dex.set_release((d.get('set') or {}).get('id', '')), cid, d))
    ranked.sort(key=lambda r: (r[0], r[1]), reverse=True)
    for _, cid, d in ranked:
        if dex.image_ok(d.get('image')):
            out = {'id': cid, 'en': d['image']}
            e2 = dex.card('es', cid)
            if e2 and dex.image_ok(e2.get('image')):
                out['es'] = e2['image']
            return out
    return None


def is_legal(dex: TcgDex, rec: dict) -> bool:
    if rec.get('legal'):
        return True
    if not rec.get('tcgdex'):
        return False
    return dex.name_legal(rec['en']['name'])


# ---- torneos y mazos -----------------------------------------------------

def parse_date(s: str) -> dt.datetime:
    return dt.datetime.fromisoformat(s.replace('Z', '+00:00'))


def clean_text(text: str) -> str:
    return re.sub(r'[\x00-\x1f\x7f\ufffd]', '', text or '').strip()


def special_rules(details: dict | None, name: str) -> bool:
    """Torneo con reglas especiales: por nombre, `specialRules` o `bannedCards`."""
    if SPECIAL_NAME.search(name):
        return True
    d = details or {}
    return bool(d.get('bannedCards')) or bool(d.get('specialRules'))


def candidates(tournaments: list[dict], now: dt.datetime) -> list[dict]:
    """Torneos Estándar con jugadores suficientes y dentro de la ventana, del más reciente al más antiguo."""
    start = now - dt.timedelta(days=WINDOW_DAYS)
    out = [t for t in tournaments
           if t.get('format') == 'STANDARD' and t.get('game', 'PTCG') == 'PTCG'
           and t.get('players', 0) >= MIN_PLAYERS and start <= parse_date(t['date']) <= now]
    out.sort(key=lambda t: t['date'], reverse=True)
    return out


def parse_list(decklist) -> list[tuple[str, str, int, str, str]] | None:
    """decklist de Limitless → [(set, número, copias, nombre, sección)] o None."""
    if not isinstance(decklist, dict):
        return None
    rows = []
    for sec in SECTIONS:
        for c in decklist.get(sec) or []:
            try:
                rows.append((str(c['set']), str(c['number']), int(c['count']), clean_text(c['name']), sec))
            except (KeyError, TypeError, ValueError):
                return None
    return rows or None


def list_total(rows) -> int:
    return sum(r[2] for r in rows)


def entry(st: dict, tour: dict) -> dict:
    """Un jugador → registro anónimo (sin nombre, usuario ni país)."""
    deck = st.get('deck') or {}
    rec = st.get('record') or {}
    return {
        'deck': deck.get('id') or 'other', 'deckName': clean_text(deck.get('name') or 'Other'),
        'icons': [i for i in deck.get('icons') or [] if isinstance(i, str)],
        'wins': int(rec.get('wins') or 0), 'losses': int(rec.get('losses') or 0), 'ties': int(rec.get('ties') or 0),
        'placing': st.get('placing') if isinstance(st.get('placing'), int) else None,
        'rows': parse_list(st.get('decklist')), 'tid': tour['id'], 'date': tour['date'], 'players': tour['players'],
    }


def list_key(e: dict):
    """Orden de «mejor lista»: mejor puesto, torneo más grande, más reciente, mejor récord."""
    games = e['wins'] + e['losses'] + e['ties']
    wr = e['wins'] / games if games else 0
    return (e['placing'] if e['placing'] is not None else 10 ** 6, -e['players'], _neg(e['date']), -wr)


def _neg(date: str):
    return tuple(-ord(ch) for ch in date)


def pct(a: int, b: int) -> float:
    return round(100 * a / b, 2) if b else 0.0


def build(now: dt.datetime, tournaments: list[dict], limitless, dex: TcgDex, log=print) -> dict:
    """Documento de hoy a partir del listado de torneos (Limitless) y las dos APIs."""
    warnings: list[str] = []
    cand = candidates(tournaments, now)
    log(f'{len(cand)} torneos Estándar de ≥ {MIN_PLAYERS} jugadores en {WINDOW_DAYS} días')
    # Reglas especiales (details) y clasificación, del más reciente al más antiguo.
    chosen: list[tuple[dict, list[dict]]] = []
    for t in cand:
        if len(chosen) >= MAX_TOURNAMENTS:
            break
        name = clean_text(t['name'])
        if SPECIAL_NAME.search(name):
            log(f'  excluido (reglas especiales por nombre): {name}')
            continue
        if special_rules(limitless(f"tournaments/{t['id']}/details"), name):
            log(f'  excluido (reglas especiales): {name}')
            continue
        standings = limitless(f"tournaments/{t['id']}/standings")
        entries = [entry(s, t) for s in standings if isinstance(s, dict)]
        if not any(e['placing'] == 1 for e in entries):
            log(f'  excluido (sin terminar): {name}')
            continue
        chosen.append(({**t, 'name': name}, entries))

    # Cartas de las listas que se publican (se resuelven una vez cada una).
    cards: dict[str, dict] = {}
    lock = threading.Lock()

    def card_for(row) -> dict:
        key = f'{row[0]} {norm_number(row[1])}'
        with lock:
            if key in cards:
                return cards[key]
        rec = resolve_card(dex, row[0], row[1], row[3], row[4], warnings)
        with lock:
            cards[key] = rec
        return rec

    def list_ok(rows) -> bool:
        if not rows or list_total(rows) != DECK_SIZE:
            return False
        with cf.ThreadPoolExecutor(6) as ex:
            recs = list(ex.map(card_for, rows))
        return all(is_legal(dex, r) for r in recs)

    # Torneos cuyo ganador no es legal en Estándar se descartan (no es Estándar vigente).
    final: list[tuple[dict, list[dict]]] = []
    for t, entries in chosen:
        win = sorted((e for e in entries if e['placing'] == 1), key=list_key)[0]
        if win['rows'] is not None and not list_ok(win['rows']):
            log(f"  excluido (la lista ganadora no es legal en Estándar): {t['name']}")
            continue
        final.append((t, entries))
    if len(final) < MIN_TOURNAMENTS:
        raise MetaError(f'solo {len(final)} torneos válidos (mínimo {MIN_TOURNAMENTS})')

    # Estadísticas por mazo.
    decks: dict[str, dict] = {}
    total = 0
    for t, entries in final:  # del más reciente al más antiguo: el primer nombre/iconos vistos son los últimos
        for e in entries:
            if e['rows'] is None and e['deck'] == 'other':
                continue
            total += 1
            d = decks.setdefault(e['deck'], {'id': e['deck'], 'name': e['deckName'], 'icons': e['icons'],
                                             'count': 0, 'wins': 0, 'losses': 0, 'ties': 0, 'entries': []})
            d['count'] += 1
            d['wins'] += e['wins']
            d['losses'] += e['losses']
            d['ties'] += e['ties']
            d['entries'].append(e)

    lists: dict[str, dict] = {}
    list_ids: dict[tuple, str] = {}

    def add_list(e: dict) -> str:
        sig = (e['tid'], e['placing'], tuple(e['rows']))
        if sig in list_ids:
            return list_ids[sig]
        lid = f'L{len(lists) + 1}'
        list_ids[sig] = lid
        lists[lid] = {
            'tournament': e['tid'], 'placing': e['placing'], 'players': e['players'], 'date': e['date'],
            'record': [e['wins'], e['losses'], e['ties']],
            'cards': [[r[0], r[1], r[2], r[4]] for r in e['rows']],
            'total': list_total(e['rows']), 'legal': True,
        }
        return lid

    out_decks = []
    for d in sorted((x for x in decks.values() if x['id'] != 'other' and x['count'] >= MIN_DECK_COUNT),
                    key=lambda x: (-x['count'], -x['wins'], x['id'])):
        best = None
        for e in sorted((x for x in d['entries'] if x['rows']), key=list_key):
            if list_ok(e['rows']):
                best = e
                break
        out_decks.append({
            'id': d['id'], 'name': d['name'], 'icons': d['icons'], 'count': d['count'],
            'wins': d['wins'], 'losses': d['losses'], 'ties': d['ties'],
            'list': add_list(best) if best else None,
        })

    out_tours = []
    for t, entries in final:
        win = sorted((e for e in entries if e['placing'] == 1), key=list_key)[0]
        lid = add_list(win) if win['rows'] and list_ok(win['rows']) else None
        out_tours.append({
            'id': t['id'], 'name': t['name'], 'date': t['date'], 'players': t['players'],
            'url': f"https://play.limitlesstcg.com/tournament/{t['id']}",
            'winner': {'deck': win['deck'], 'name': win['deckName'], 'icons': win['icons'],
                       'record': [win['wins'], win['losses'], win['ties']], 'list': lid},
        })

    used = {f'{c[0]} {norm_number(c[1])}' for l in lists.values() for c in l['cards']}
    doc_cards = {k: cards[k] for k in sorted(used)}
    missing = [k for k, c in doc_cards.items() if not c['en'].get('image')]
    for k in missing:
        warnings.append(f"carta sin imagen: {k} {doc_cards[k]['en']['name']}")
    for k, c in doc_cards.items():
        if c.get('imageFrom'):
            log(f"  imagen de otra impresión: {k} {c['en']['name']} → {c['imageFrom']}")
    dates = sorted(t['date'][:10] for t, _ in final)
    doc = {
        'schemaVersion': SCHEMA,
        'generatedAt': now.strftime('%Y-%m-%dT%H:%M:%SZ'),
        'format': {'id': 'STANDARD', 'name': 'Standard'},
        'source': {
            'name': 'Limitless', 'url': 'https://play.limitlesstcg.com/',
            'cards': {'name': 'TCGdex', 'url': 'https://tcgdex.dev/'},
            'from': dates[0], 'to': dates[-1], 'tournaments': len(final), 'decks': total,
            'minPlayers': MIN_PLAYERS, 'windowDays': WINDOW_DAYS, 'minDeckCount': MIN_DECK_COUNT,
        },
        'decks': out_decks, 'tournaments': out_tours, 'lists': lists, 'cards': doc_cards,
        '_warnings': warnings,
    }
    return doc


# ---- validación y salida -------------------------------------------------

def validate(doc: dict) -> None:
    def need(c, msg):
        if not c:
            raise MetaError(msg)

    need(doc.get('schemaVersion') == SCHEMA, 'schemaVersion')
    need(re.fullmatch(r'\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ', doc.get('generatedAt', '')), 'generatedAt')
    need((doc.get('format') or {}).get('id') == 'STANDARD', 'format')
    src = doc.get('source') or {}
    need(src.get('url') and src.get('from') and src.get('to'), 'source')
    need(src.get('tournaments', 0) >= MIN_TOURNAMENTS, 'pocos torneos')
    need(doc.get('decks') and doc.get('tournaments'), 'sin mazos o torneos')
    need(src['decks'] >= sum(d['count'] for d in doc['decks']), 'source.decks')
    lists, cards = doc.get('lists') or {}, doc.get('cards') or {}
    for d in doc['decks']:
        need(d['id'] and d['name'] and d['count'] >= 1, 'mazo incompleto')
        need(d['list'] is None or d['list'] in lists, f"mazo {d['id']}: lista desconocida")
    for t in doc['tournaments']:
        need(t['id'] and t['name'] and t['date'] and t['players'] >= MIN_PLAYERS, 'torneo incompleto')
        need(t['winner']['list'] is None or t['winner']['list'] in lists, 'ganador: lista desconocida')
    for lid, l in lists.items():
        need(l['total'] == DECK_SIZE == sum(c[2] for c in l['cards']), f'{lid}: no son {DECK_SIZE} cartas')
        need(l['legal'], f'{lid}: no legal')
        for code, number, count, section in l['cards']:
            need(section in SECTIONS and count >= 1, f'{lid}: carta no válida')
            need(f'{code} {norm_number(number)}' in cards, f'{lid}: carta {code} {number} sin datos')
    for key, c in cards.items():
        validate_card(key, c, need)
    # Nunca datos de jugadores.
    text = json.dumps(doc)
    for banned in ('"player"', '"country"', '"username"'):
        need(banned not in text, f'dato de jugador en el documento ({banned})')


def card_texts(c: dict):
    """Todos los textos de una carta (ambos idiomas): (idioma, texto, ¿es un nombre?)."""
    for lang in ('en', 'es'):
        b = c.get(lang)
        if not b:
            continue
        yield lang, b.get('name', ''), True
        yield lang, b.get('effect') or '', False
        for a in (b.get('attacks') or []) + (b.get('abilities') or []):
            yield lang, a.get('name', ''), True
            yield lang, a.get('effect') or '', False


def validate_card(key: str, c: dict, need) -> None:
    """Coherencia de una carta publicada (los fallos impiden publicar el JSON)."""
    en, es = c.get('en') or {}, c.get('es')
    need(en.get('name'), f'{key}: sin nombre')
    n = str(c.get('number', ''))
    if '/' in n:
        left, right = n.split('/', 1)
        need(not left.isdigit() or (right.isdigit() and len(right) >= len(left)),
             f'{key}: número «{n}» sin los dígitos de la carta impresa (p. ej. 086/088)')
    for lang, t, is_name in card_texts(c):
        for code in re.findall(r'\{([^}]*)\}', t):
            need(code in CODES, f'{key}: símbolo «{{{code}}}» sin dibujo ({lang})')
        need('<' not in t, f'{key}: HTML en el texto ({lang})')
        need(lang != 'en' or is_name or not EN_TYPE_SYMBOL.search(t), f'{key}: tipo escrito con palabras en el texto inglés')
    for lang in ('en', 'es'):
        b = c.get(lang)
        if not b:
            continue
        for t in b.get('types') or []:
            need(t in CODES, f'{key}: tipo «{t}» sin símbolo')
        for a in b.get('attacks') or []:
            for t in a.get('cost') or []:
                need(t in CODES, f'{key}: coste «{t}» sin símbolo')
        for w in (b.get('weakness') or []) + (b.get('resistance') or []):
            need(w['type'] in CODES, f'{key}: debilidad «{w["type"]}» sin símbolo')
        need('stage' not in b and 'energyType' not in b, f'{key}: campos antiguos')
    if es:
        need(not spanish_leftovers(es), f'{key}: texto español con palabras inglesas {spanish_leftovers(es)[:1]}')
    if c['category'] == 'energy':
        basic = bool(BASIC_ENERGY.match(en['name']))
        need(c.get('energy') == ('basic' if basic else 'special'), f'{key}: tipo de energía incoherente ({en["name"]})')
        need('stage' not in c, f'{key}: fase en una energía')
    elif c['category'] == 'pokemon':
        need('energy' not in c, f'{key}: tipo de energía en un Pokémon')
        stage = c.get('stage')
        need(stage in (None, 'basic', 'stage1', 'stage2'), f'{key}: fase desconocida')
        for b in (en, es or {}):
            need(not (b.get('evolveFrom') and stage in (None, 'basic')), f'{key}: «Evoluciona de» sin ser evolución')
        need(stage not in ('stage1', 'stage2') or en.get('evolveFrom'), f'{key}: evolución sin «Evoluciona de»')
    else:
        need('stage' not in c and 'energy' not in c, f'{key}: campos de otra categoría')


def commit_message(doc: dict) -> str:
    s = doc['source']
    return f"TCG meta: Standard, {s['tournaments']} tournaments/{s['decks']} decks"


def write_doc(doc: dict, out: Path = OUT) -> bool:
    """Escribe el documento; False si no cambió salvo la hora de generación."""
    doc = {k: v for k, v in doc.items() if not k.startswith('_')}
    new = json.dumps(doc, ensure_ascii=False, indent=1) + '\n'
    if out.exists():
        old = json.loads(out.read_text(encoding='utf-8'))
        strip = lambda d: {k: v for k, v in d.items() if k != 'generatedAt'}  # noqa: E731
        if strip(old) == strip(doc):
            return False
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(new, encoding='utf-8')
    return True


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--validate', metavar='FILE')
    ap.add_argument('--commit-message', metavar='FILE')
    ap.add_argument('--out', metavar='FILE', help='destino (por defecto data/tcg/meta.json)')
    args = ap.parse_args()
    try:
        if args.commit_message:
            print(commit_message(json.load(open(args.commit_message, encoding='utf-8'))))
            return
        if args.validate:
            validate(json.load(open(args.validate, encoding='utf-8')))
            print('meta.json válido')
            return
        http = Http(os.environ.get('TCG_CACHE_DIR'))
        limitless = Limitless(http)
        now = dt.datetime.now(dt.timezone.utc)
        tournaments = limitless(f'tournaments?game=PTCG&format=STANDARD&limit=500')
        doc = build(now, tournaments, limitless, TcgDex(http))
        validate(doc)
    except MetaError as e:
        raise SystemExit(f'gen_tcg_meta: {e}')
    for w in doc['_warnings']:
        print(f'aviso: {w}', file=sys.stderr)
    out = Path(args.out) if args.out else OUT
    print(f'Escrito {out}' if write_doc(doc, out) else 'Sin cambios.')


if __name__ == '__main__':
    main()
