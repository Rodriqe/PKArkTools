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
SCHEMA = 1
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

class Http:
    """GET con reintentos y, opcionalmente, caché en disco (solo para pruebas
    locales: `TCG_CACHE_DIR`; en la Action no se usa)."""

    def __init__(self, cache_dir: str | None = None):
        self.cache = Path(cache_dir) if cache_dir else None
        if self.cache:
            self.cache.mkdir(parents=True, exist_ok=True)

    def _path(self, url: str, method: str) -> Path:
        return self.cache / (hashlib.sha1(f'{method} {url}'.encode()).hexdigest() + '.json')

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
        if self.cache and self._path(url, 'GET').exists():
            return json.loads(self._path(url, 'GET').read_text())
        status, _, body = self.request(url)
        if status == 404:
            data = None
        elif status != 200:
            raise MetaError(f'{url}: HTTP {status}')
        else:
            data = json.loads(body)
        if self.cache:
            self._path(url, 'GET').write_text(json.dumps(data))
        return data

    def exists(self, url: str) -> bool:
        if self.cache and self._path(url, 'HEAD').exists():
            return json.loads(self._path(url, 'HEAD').read_text())
        status, _, _ = self.request(url, 'HEAD')
        if status not in (200, 404, 403):
            raise MetaError(f'{url}: HTTP {status}')
        ok = status == 200
        if self.cache:
            self._path(url, 'HEAD').write_text(json.dumps(ok))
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

def plain_text(s):
    """Texto de TCGdex sin marcas HTML (`<p>`, `<em>`, `<span title="Fuego">Fire</span>`):
    de un `span` se queda con su `title` (en el idioma de la carta) y, si no
    lo tiene, con su contenido; los párrafos se separan con una línea en blanco."""
    if not isinstance(s, str) or '<' not in s:
        return s
    s = re.sub(r'<span\b[^>]*\btitle="([^"]*)"[^>]*>.*?</span>', r'\1', s, flags=re.S)
    s = re.sub(r'</p>\s*<p[^>]*>', '\n\n', s)
    s = re.sub(r'<br\s*/?>', '\n', s)
    s = re.sub(r'<[^>]+>', '', s)
    return re.sub(r'[ \t]+', ' ', s).strip()


def trim_card(c: dict) -> dict:
    """Los campos de una carta de TCGdex que enseña la app (nunca precios).
    No se guarda la rareza: TCGdex la deja sin traducir en muchas cartas
    españolas («Uncommon»)."""
    out: dict = {'name': c.get('name', '')}
    for k in ('hp', 'stage', 'evolveFrom', 'trainerType', 'energyType', 'retreat', 'suffix'):
        if c.get(k) not in (None, '', []):
            out[k] = c[k]
    if c.get('effect'):
        out['effect'] = plain_text(c['effect'])
    if (c.get('set') or {}).get('name'):
        out['set'] = c['set']['name']
    if c.get('types'):
        out['types'] = c['types']
    if c.get('attacks'):
        out['attacks'] = [
            {k: (plain_text(a[k]) if k == 'effect' else a[k]) for k in ('name', 'cost', 'damage', 'effect') if a.get(k) not in (None, '', [])}
            for a in c['attacks']
        ]
    if c.get('abilities'):
        out['abilities'] = [
            {k: (plain_text(a[k]) if k == 'effect' else a[k]) for k in ('name', 'type', 'effect') if a.get(k) not in (None, '')}
            for a in c['abilities']
        ]
    for src, dst in (('weaknesses', 'weakness'), ('resistances', 'resistance')):
        if c.get(src):
            out[dst] = [{'type': w['type'], 'value': w.get('value', '')} for w in c[src]]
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


# Palabras inglesas de tipo que TCGdex deja a veces dentro de un nombre español
# («Energía Psychic Telepática»). No se corrigen (sin fuente oficial): se avisa.
EN_TYPE_WORDS = re.compile(r'\b(Psychic|Darkness|Metal|Fighting|Lightning|Grass|Fire|Water|Colorless|Fairy|Dragon|Basic)\b')


def mixed_language(name_es: str, name_en: str) -> bool:
    """El nombre español mezcla palabras inglesas de tipo que el nombre inglés
    no tiene en esa posición (p. ej. «Energía Psychic Telepática»)."""
    return bool(EN_TYPE_WORDS.search(name_es)) and name_es != name_en


def resolve_card(dex: TcgDex, code: str, number: str, name: str, section: str, warnings: list[str]) -> dict:
    """Registro de la app para una carta de Limitless (set, número, nombre)."""
    rec: dict = {'category': section}
    cid = dex.find_id(code, number)
    en = dex.card('en', cid) if cid else None
    if not en:
        warnings.append(f'carta sin TCGdex: {code} {number} {name}')
        rec['en'] = {'name': name}
        return rec
    rec['tcgdex'] = cid
    rec['legal'] = bool((en.get('legal') or {}).get('standard'))
    rec['en'] = trim_card(en)
    es = dex.card('es', cid)
    if es:
        rec['es'] = merge_es(rec['en'], trim_card(es))
        if mixed_language(rec['es']['name'], rec['en']['name']):
            warnings.append(f"nombre español con palabras inglesas (TCGdex): {code} {number} «{rec['es']['name']}»")
    num = en.get('localId', number)
    official = (en.get('set') or {}).get('cardCount', {}).get('official')
    rec['number'] = f'{num}/{official}' if official else num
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
    # Nunca datos de jugadores.
    text = json.dumps(doc)
    for banned in ('"player"', '"country"', '"username"'):
        need(banned not in text, f'dato de jugador en el documento ({banned})')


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
