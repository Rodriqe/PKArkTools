#!/usr/bin/env python3
"""Genera data/champions/meta.json: el «Top» de Competitivo (uso, equipos y
equipos ganadores) de la regulación VIGENTE de data/champions/champions.json.

  python3 tool/gen_champions_meta.py                  # descarga y escribe
  python3 tool/gen_champions_meta.py --validate FILE  # solo valida un meta.json

Fuentes (docs/usuario/competitivo.md y docs/datos-top.md):
  * Smogon, estadísticas mensuales de uso: https://www.smogon.com/stats/<AAAA-MM>/
    formato gen9champions<vgc2026regmc>, corte 1630: ranking de uso
    (<formato>-1630.txt) y detalle (moveset/<formato>-1630.txt: habilidades,
    objetos, movimientos y repartos «Naturaleza:PS/At/Df/AE/DE/Ve» en puntos).
  * Limitless VGC, API pública sin clave (https://docs.limitlesstcg.com/developer):
    torneos de la regulación y sus equipos (naturaleza, objeto, habilidad y
    movimientos; sin reparto de puntos).

Sets sugeridos («Sets sugeridos» de Mis equipos y de la calculadora): para
cada Pokémon con datos suficientes, 1–3 sets calculados con las MISMAS fuentes
de uso (nunca texto de análisis de Smogon, que es de su autoría): con Smogon, los
repartos más comunes con el objeto, la habilidad y los movimientos más usados;
con torneos, las combinaciones completas (objeto + habilidad + naturaleza +
4 movimientos) que más se repiten en las listas de equipos.

Reglas: solo GET anónimos; ≤ 1 petición cada 7 s a Limitless (su límite es
50 cada 5 min); si todo está vacío o es de otra regulación, sale con error sin
escribir nada. Las secciones que fallan quedan a null (la app dice «aún sin
datos»); solo es un error si no queda ninguna.
"""
import argparse
import datetime as dt
import json
import re
import sys
import time
import unicodedata
import urllib.request
from pathlib import Path

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parent.parent
CHAMPIONS = ROOT / 'data/champions/champions.json'
OUT = ROOT / 'data/champions/meta.json'
SCHEMA = 1  # documento con uso de Smogon; con uso desde torneos va SCHEMA_TOURNAMENTS
SCHEMA_TOURNAMENTS = 2
UA = 'pkarktools-data/1.0'

SMOGON = 'https://www.smogon.com/stats'
LIMITLESS = 'https://play.limitlesstcg.com/api'
CUTOFF = 1630
TOP_N = 20  # equipos
USAGE_N = 50  # Pokémon del Top de uso
WINDOW_DAYS = 30  # equipos: torneos de los últimos 30 días
MIN_PLAYERS_TEAMS = 48
MIN_PLAYERS_EVENTS = 32
MAX_EVENTS_FETCH = 24
EVENTS_SHOWN = 6
EVENT_PLACES = 4  # 1.º, 2.º y Top 4
TEAM_PLACES = 8
PAUSE = 7.0  # s entre peticiones a Limitless
MIN_PLAYERS_USAGE = 16  # uso desde torneos: jugadores mínimos por torneo
MAX_USAGE_FETCH = 40
MIN_USAGE_TOURNAMENTS = 3  # por debajo de estos mínimos el uso queda vacío
MIN_USAGE_TEAMS = 50
MIN_SET_TEAMS = 10  # sets sugeridos: equipos mínimos que llevan al Pokémon
MIN_SET_COUNT = 2  # y veces mínimas que se repite una combinación completa
MAX_SETS = 3
MIN_SMOGON_USAGE = 1.0  # % de uso mínimo en Smogon para sugerir sets


class MetaError(Exception):
    pass


def get(url: str) -> bytes:
    for attempt in range(3):
        try:
            req = urllib.request.Request(url, headers={'User-Agent': UA})
            with urllib.request.urlopen(req, timeout=60) as r:
                return r.read()
        except OSError as e:
            if attempt == 2:
                raise MetaError(f'{url}: {e}')
            time.sleep(5 * (attempt + 1))
    raise AssertionError


# ---- Smogon ------------------------------------------------------------

def smogon_format(regulation_name: str) -> str:
    """«VGC 2026 Reg M-C» → gen9championsvgc2026regmc."""
    return 'gen9champions' + re.sub(r'[^a-z0-9]', '', regulation_name.lower())


def parse_usage(text: str) -> tuple[int, list[dict]]:
    """Tabla de uso (<formato>-1630.txt) → (batallas, [{rank, name, usage}])."""
    m = re.search(r'Total battles:\s*(\d+)', text)
    battles = int(m.group(1)) if m else 0
    rows = []
    for line in text.splitlines():
        m = re.match(r'\|\s*(\d+)\s*\|\s*(\S.*?)\s*\|\s*([\d.]+)%\s*\|', line)
        if m:
            rows.append({'rank': int(m.group(1)), 'name': m.group(2), 'usage': round(float(m.group(3)), 3)})
    return battles, rows


def parse_moveset(text: str) -> dict[str, dict]:
    """moveset/<formato>-1630.txt → {nombre: {abilities, items, moves, spreads}}."""
    out: dict[str, dict] = {}
    cur: dict | None = None
    section = ''
    lines = text.splitlines()
    for i, line in enumerate(lines):
        if not line.startswith('|'):
            continue
        body = line.strip().strip('|').strip()
        if i + 1 < len(lines) and i > 0 and lines[i - 1].startswith('+--') and lines[i + 1].startswith('+--') \
                and not body.startswith('Raw count') and body not in ('Abilities', 'Items', 'Spreads', 'Moves',
                                                                      'Teammates', 'Checks and Counters'):
            cur = out.setdefault(body, {'abilities': [], 'items': [], 'moves': [], 'spreads': []})
            section = ''
            continue
        if cur is None:
            continue
        if body in ('Abilities', 'Items', 'Spreads', 'Moves', 'Teammates', 'Checks and Counters'):
            section = body
            continue
        m = re.match(r'(.+?)\s+(-?[\d.]+)%$', body)
        if not m or m.group(1) == 'Other':
            continue
        name, pct = m.group(1), round(float(m.group(2)), 3)
        if section == 'Abilities':
            cur['abilities'].append([name, pct])
        elif section == 'Items':
            cur['items'].append([name, pct])
        elif section == 'Moves':
            cur['moves'].append([name, pct])
        elif section == 'Spreads':
            sm = re.fullmatch(r'(\w+):(\d+)/(\d+)/(\d+)/(\d+)/(\d+)/(\d+)', name)
            if sm:
                cur['spreads'].append({'nature': sm.group(1), 'sp': [int(sm.group(k)) for k in range(2, 8)], 'pct': pct})
    return out


def build_usage(reg: dict, now: dt.datetime) -> dict:
    fmt = smogon_format(reg['name'])
    months = []
    y, mo = now.year, now.month
    for _ in range(3):
        months.append(f'{y:04d}-{mo:02d}')
        mo -= 1
        if mo == 0:
            y, mo = y - 1, 12
    last = None
    for month in months:
        try:
            usage_txt = get(f'{SMOGON}/{month}/{fmt}-{CUTOFF}.txt').decode('utf-8', 'replace')
            moveset_txt = get(f'{SMOGON}/{month}/moveset/{fmt}-{CUTOFF}.txt').decode('utf-8', 'replace')
        except MetaError as e:
            last = e
            continue
        usage = usage_from_text(reg, fmt, month, usage_txt, moveset_txt)
        try:
            usage['_sets'] = sets_from_smogon(reg, fmt, month, usage_txt, moveset_txt)
        except MetaError as e:
            print(f'aviso: sets Smogon: {e}', file=sys.stderr)
        return usage
    raise MetaError(f'Smogon: sin estadísticas de {fmt} en {months}: {last}')


def usage_from_text(reg: dict, fmt: str, month: str, usage_txt: str, moveset_txt: str) -> dict:
    battles, rows = parse_usage(usage_txt)
    detail = parse_moveset(moveset_txt)
    mons = []
    for r in rows:
        d = detail.get(r['name'])
        if d is None or not d['moves']:
            continue
        mons.append({
            'rank': r['rank'], 'name': r['name'], 'usage': r['usage'],
            'abilities': d['abilities'][:3], 'items': d['items'][:5],
            'moves': d['moves'][:8], 'spreads': d['spreads'][:4],
        })
        if len(mons) == USAGE_N:
            break
    if not mons:
        raise MetaError('Smogon: ningún Pokémon con detalle')
    return {
        'source': {
            'kind': 'smogon',
            'name': 'Smogon usage stats', 'url': f'{SMOGON}/{month}/', 'month': month,
            'format': fmt, 'rating': CUTOFF, 'battles': battles,
        },
        'pokemon': mons,
    }


# ---- Uso desde torneos (si Smogon aún no publica el formato) -------------

def reg_start(reg: dict) -> dt.datetime:
    """Inicio de la regulación (UTC), de champions.json."""
    s = reg.get('startsAt') or f"{reg['from']}T00:00:00Z"
    return dt.datetime.fromisoformat(s.replace('Z', '+00:00'))


def _top(counter: dict, n: int, total: int) -> list[list]:
    rows = sorted(counter.items(), key=lambda kv: (-kv[1], kv[0]))[:n]
    return [[k, round(100.0 * v / total, 3)] for k, v in rows]


def prev_code(code: str) -> str:
    """«M-D» → «M-C» (formato con el que Limitless etiqueta aún torneos de la nueva)."""
    m = re.fullmatch(r'(.*-)([A-Z])', code)
    return m.group(1) + chr(ord(m.group(2)) - 1) if m and m.group(2) > 'A' else ''


def _letter(code: str) -> str:
    return code.rsplit('-', 1)[-1].lower()


def _norm_name(name: str) -> str:
    return unicodedata.normalize('NFKC', name or '').casefold()


def _reg_tokens(name: str, letter: str) -> tuple[bool, bool]:
    """(nombra la regulación `letter`, nombra otra) en el nombre de un torneo.
    «M-D», «MD», «Reg D», «Reg. M-D», «RegMD»; las letras «matemáticas» en
    negrita (𝗠-𝐃) se normalizan con NFKC."""
    s = _norm_name(name)
    mine = other = False
    for m in re.finditer(r'(?<![a-z0-9])(?:reg(?:ulation)?[\s.\-_]*(?:m[\s\-_]?)?|m-?)([a-z])(?![a-z0-9])', s):
        if m.group(1) == letter:
            mine = True
        else:
            other = True
    return mine, other


def select_tournaments(reg: dict, tournaments: list[dict]) -> list[tuple[dt.datetime, dict]]:
    """Torneos VGC de la regulación vigente: formato == código; o, si Limitless
    aún no tiene el formato (CUSTOM, el anterior o vacío), con fecha ≥ inicio
    de la regulación y un nombre que nombre la regulación vigente (y no otra)."""
    code, start = reg['code'], reg_start(reg)
    loose = {'CUSTOM', '', prev_code(code)}
    out = []
    for t in tournaments:
        if t.get('game') != 'VGC':
            continue
        fmt = t.get('format') or ''
        d = dt.datetime.fromisoformat(t['date'].replace('Z', '+00:00'))
        if fmt == code:
            out.append((d, t))
        elif fmt in loose and d >= start:
            mine, other = _reg_tokens(t.get('name', ''), _letter(code))
            if mine and not other:
                out.append((d, t))
    return out


def species_key(p: dict) -> str:
    """Clave de especie/forma de un Pokémon de Limitless («ninetales-alola» → ninetalesalola)."""
    return re.sub(r'[^a-z0-9]', '', _norm_name(p.get('id') or p.get('name') or ''))


def filter_legal(standings: list[dict] | None, eligible: set[str] | None) -> list[dict] | None:
    """Quita (decklist = None) los equipos con algún Pokémon no elegible; si más
    de la mitad de los equipos con lista son ilegales, descarta el torneo ([]).
    Las megas se miran por su especie base (el id de Limitless es la base)."""
    if eligible is None or not standings:
        return standings
    out, with_list, bad = [], 0, 0
    for x in standings:
        dl = x.get('decklist')
        if isinstance(dl, list) and dl:
            with_list += 1
            if not all(isinstance(p, dict) and species_key(p) in eligible for p in dl[:6]):
                bad += 1
                x = {**x, 'decklist': None}
        out.append(x)
    return [] if with_list and bad * 2 > with_list else out


def _usage_candidates(reg: dict, now: dt.datetime, tournaments: list[dict]) -> list[tuple[dt.datetime, dict]]:
    """Torneos VGC de la regulación vigente, acabados (≥ 12 h) y con jugadores
    suficientes, desde el inicio de la regulación; los más recientes primero."""
    start = reg_start(reg)
    cand = []
    for d, t in select_tournaments(reg, tournaments):
        if d < start or d > now - dt.timedelta(hours=12) or t.get('players', 0) < MIN_PLAYERS_USAGE:
            continue
        cand.append((d, t))
    cand.sort(key=lambda x: x[0], reverse=True)
    return cand[:MAX_USAGE_FETCH]


def used_list(used: list) -> list[dict]:
    """[(fecha, torneo)] → [{id, name, date}] para dejar constancia en `source`."""
    return [{'id': t['id'], 'name': clean_name(t['name']), 'date': d.date().isoformat()}
            for d, t in sorted(used, key=lambda x: x[0], reverse=True)]


def _walk_teams(cand, fetch_standings):
    """Recorre los equipos de los torneos acabados: [(fecha, [Pokémon únicos del equipo])]."""
    for d, t in cand:
        st = fetch_standings(t['id'])
        if not st or any(not isinstance(x.get('placing'), int) for x in st):
            continue  # sin acabar
        teams = []
        for x in st:
            dl = x.get('decklist')
            if not isinstance(dl, list) or not dl:
                continue
            seen, mons = set(), []
            for p in dl[:6]:
                if not isinstance(p, dict) or not p.get('name') or p['name'] in seen:
                    continue
                seen.add(p['name'])
                mons.append(p)
            if mons:
                teams.append(mons)
        if teams:
            yield d, t, teams


def usage_from_tournaments(reg: dict, now: dt.datetime, tournaments: list[dict], fetch_standings) -> dict:
    """Uso = % de equipos que llevan cada Pokémon (una vez por equipo), con sus
    objetos, movimientos, habilidades, naturalezas y teras más comunes. Solo
    torneos acabados de la regulación vigente (formato y fecha ≥ inicio)."""
    code = reg['code']
    cand = _usage_candidates(reg, now, tournaments)
    species: dict[str, dict] = {}
    n_teams, used = 0, []
    for d, t, teams in _walk_teams(cand, fetch_standings):
        for mons in teams:
            for p in mons:
                s = species.setdefault(p['name'], {'n': 0, 'ab': {}, 'it': {}, 'mv': {}, 'na': {}, 'te': {}})
                s['n'] += 1
                for key, val in (('ab', p.get('ability')), ('it', p.get('item')), ('na', p.get('nature')), ('te', p.get('tera'))):
                    if val:
                        s[key][val] = s[key].get(val, 0) + 1
                for m in {m for m in (p.get('attacks') or []) if m}:
                    s['mv'][m] = s['mv'].get(m, 0) + 1
        n_teams += len(teams)
        used.append((d, t))
    if len(used) < MIN_USAGE_TOURNAMENTS or n_teams < MIN_USAGE_TEAMS:
        raise MetaError(f'torneos: {len(used)} torneos y {n_teams} equipos de {code}, por debajo del mínimo')
    ranked = sorted(species.items(), key=lambda kv: (-kv[1]['n'], kv[0]))
    mons = []
    for name, s in ranked:
        if not s['mv']:
            continue
        n = s['n']
        mons.append({
            'rank': len(mons) + 1, 'name': name, 'usage': round(100.0 * n / n_teams, 3),
            'abilities': _top(s['ab'], 3, n), 'items': _top(s['it'], 5, n),
            'moves': _top(s['mv'], 8, n), 'spreads': [],
            'natures': _top(s['na'], 3, n), 'tera': _top(s['te'], 3, n),
        })
        if len(mons) == USAGE_N:
            break
    return {
        'source': {
            'kind': 'tournaments', 'name': 'Limitless VGC', 'url': 'https://play.limitlesstcg.com/',
            'api': 'https://docs.limitlesstcg.com/developer', 'format': code,
            'from': min(d for d, _ in used).date().isoformat(), 'to': max(d for d, _ in used).date().isoformat(),
            'tournaments': len(used), 'teams': n_teams, 'used': used_list(used),
        },
        'pokemon': mons,
    }


# ---- Sets sugeridos -------------------------------------------------------

def sets_from_tournaments(reg: dict, now: dt.datetime, tournaments: list[dict], fetch_standings) -> dict:
    """Por Pokémon (con ≥ MIN_SET_TEAMS equipos): hasta MAX_SETS combinaciones
    completas (objeto + habilidad + naturaleza + 4 movimientos) repetidas al
    menos MIN_SET_COUNT veces, de más a menos comunes. Si ninguna se repite, un
    único set «compuesto» con lo más común de cada campo (`composite`)."""
    code = reg['code']
    species: dict[str, dict] = {}
    n_teams, used = 0, []
    for d, t, teams in _walk_teams(_usage_candidates(reg, now, tournaments), fetch_standings):
        for mons in teams:
            for p in mons:
                moves = [m for m in (p.get('attacks') or []) if m][:4]
                if not moves:
                    continue
                s = species.setdefault(p['name'], {'n': 0, 'combo': {}, 'ab': {}, 'it': {}, 'na': {}, 'mv': {}})
                s['n'] += 1
                item, ab, na = p.get('item') or '', p.get('ability') or '', p.get('nature') or ''
                key = (item, ab, na, tuple(sorted(moves)))
                c = s['combo'].setdefault(key, {'count': 0, 'moves': moves})
                c['count'] += 1
                for k, v in (('it', item), ('ab', ab), ('na', na)):
                    if v:
                        s[k][v] = s[k].get(v, 0) + 1
                for m in set(moves):
                    s['mv'][m] = s['mv'].get(m, 0) + 1
        n_teams += len(teams)
        used.append((d, t))
    if len(used) < MIN_USAGE_TOURNAMENTS or n_teams < MIN_USAGE_TEAMS:
        raise MetaError(f'sets: {len(used)} torneos y {n_teams} equipos de {code}, por debajo del mínimo')
    out = []
    for name, s in sorted(species.items(), key=lambda kv: (-kv[1]['n'], kv[0])):
        n = s['n']
        if n < MIN_SET_TEAMS:
            continue
        groups = sorted(
            ((k, c) for k, c in s['combo'].items() if c['count'] >= MIN_SET_COUNT),
            key=lambda kc: (-kc[1]['count'], kc[0]),
        )[:MAX_SETS]
        if groups:
            sets = [{'item': k[0], 'ability': k[1], 'nature': k[2], 'moves': c['moves'],
                     'teams': c['count'], 'pct': round(100.0 * c['count'] / n, 1)} for k, c in groups]
        else:
            top = lambda d: next(iter(_top(d, 1, n)), [''])[0]  # noqa: E731
            sets = [{'item': top(s['it']), 'ability': top(s['ab']), 'nature': top(s['na']),
                     'moves': [m for m, _ in _top(s['mv'], 4, n)], 'composite': True}]
        out.append({'species': name, 'teams': n, 'usage': round(100.0 * n / n_teams, 3), 'sets': sets})
    if not out:
        raise MetaError('sets: ningún Pokémon con equipos suficientes')
    return {
        'source': {
            'kind': 'tournaments', 'name': 'Limitless VGC', 'url': 'https://play.limitlesstcg.com/',
            'api': 'https://docs.limitlesstcg.com/developer', 'format': code,
            'from': min(d for d, _ in used).date().isoformat(), 'to': max(d for d, _ in used).date().isoformat(),
            'tournaments': len(used), 'teams': n_teams, 'minTeams': MIN_SET_TEAMS, 'used': used_list(used),
        },
        'list': out,
    }


def sets_from_smogon(reg: dict, fmt: str, month: str, usage_txt: str, moveset_txt: str) -> dict:
    """Por Pokémon con ≥ MIN_SMOGON_USAGE % de uso: hasta MAX_SETS repartos de
    puntos más comunes (con su naturaleza) sobre el objeto, la habilidad y los 4
    movimientos más usados. Solo estadísticas: nada del texto de análisis."""
    battles, rows = parse_usage(usage_txt)
    detail = parse_moveset(moveset_txt)
    out = []
    for r in rows:
        d = detail.get(r['name'])
        if r['usage'] < MIN_SMOGON_USAGE or d is None or not d['moves'] or not d['spreads']:
            continue
        base = {'item': d['items'][0][0] if d['items'] else '', 'ability': d['abilities'][0][0] if d['abilities'] else '',
                'moves': [m for m, _ in d['moves'][:4]]}
        out.append({
            'species': r['name'], 'usage': r['usage'],
            'sets': [{**base, 'nature': sp['nature'], 'sp': sp['sp'], 'pct': sp['pct']} for sp in d['spreads'][:MAX_SETS]],
        })
    if not out:
        raise MetaError('sets: ningún Pokémon de Smogon con repartos')
    return {
        'source': {
            'kind': 'smogon', 'name': 'Smogon usage stats', 'url': f'{SMOGON}/{month}/', 'month': month,
            'format': fmt, 'rating': CUTOFF, 'battles': battles, 'minUsage': MIN_SMOGON_USAGE,
        },
        'list': out,
    }


# ---- Limitless ---------------------------------------------------------

def parse_team(decklist) -> list[dict] | None:
    if not isinstance(decklist, list) or not decklist:
        return None
    team = []
    for p in decklist[:6]:
        if not isinstance(p, dict) or not p.get('name'):
            return None
        s = {
            'species': p['name'], 'item': p.get('item') or '', 'ability': p.get('ability') or '',
            'nature': p.get('nature') or '', 'moves': [m for m in (p.get('attacks') or []) if m][:4],
        }
        team.append(s)
    return team if len(team) >= 1 else None


def finished_places(standings: list[dict], max_place: int) -> list[tuple[int, list[dict]]]:
    """[(puesto, equipo)] con puesto ≤ max_place; vacío si el torneo no ha acabado."""
    if not standings or any(not isinstance(x.get('placing'), int) for x in standings):
        return []
    out = []
    for x in sorted(standings, key=lambda x: x['placing']):
        if x['placing'] > max_place:
            break
        t = parse_team(x.get('decklist'))
        if t:
            out.append((x['placing'], t))
    return out


def team_key(team: list[dict]) -> str:
    return '|'.join(sorted(f"{s['species']}/{s['item']}" for s in team))


def clean_name(text: str) -> str:
    """Nombre de torneo sin caracteres de control ni U+FFFD (no se pueden pintar);
    los emoji se conservan: la app lleva Noto Emoji de respaldo."""
    out = ''.join(c for c in text if c.isprintable() and c != '\ufffd' or c == ' ')
    return re.sub(r'\s+', ' ', out).strip() or text.strip()


def build_events(reg: dict, now: dt.datetime, tournaments: list[dict], fetch_standings) -> tuple[dict, dict]:
    """(teams, events) a partir de la lista de torneos y una función id → standings."""
    code = reg['code']
    since = now - dt.timedelta(days=WINDOW_DAYS)
    cand = []
    for d, t in select_tournaments(reg, tournaments):
        if d < since or d > now - dt.timedelta(hours=12) or t.get('players', 0) < MIN_PLAYERS_EVENTS:
            continue
        cand.append((d, t))
    cand.sort(key=lambda x: x[0], reverse=True)
    cand = cand[:MAX_EVENTS_FETCH]
    events, team_rows, seen, used = [], [], set(), []
    for d, t in cand:
        places = finished_places(fetch_standings(t['id']), TEAM_PLACES)
        if not places:
            continue
        info = {'id': t['id'], 'name': clean_name(t['name']), 'date': d.date().isoformat(), 'players': t['players'],
                'url': f"https://play.limitlesstcg.com/tournament/{t['id']}"}
        used.append((d, t))
        if len(events) < EVENTS_SHOWN:
            events.append({**info, 'results': [{'placing': p, 'team': tm} for p, tm in places if p <= EVENT_PLACES]})
        if t['players'] >= MIN_PLAYERS_TEAMS:
            for p, tm in places:
                k = team_key(tm)
                if k in seen:
                    continue
                seen.add(k)
                team_rows.append((p, -t['players'], -d.timestamp(), {**{k2: info[k2] for k2 in ('id', 'name', 'date', 'players', 'url')}, 'placing': p, 'team': tm}))
    team_rows.sort(key=lambda r: r[:3])
    src = {'name': 'Limitless VGC', 'url': 'https://play.limitlesstcg.com/', 'api': 'https://docs.limitlesstcg.com/developer',
           'format': code, 'from': since.date().isoformat(), 'to': now.date().isoformat()}
    src['used'] = used_list(used)
    teams = {'source': {**src, 'minPlayers': MIN_PLAYERS_TEAMS}, 'list': [r[3] for r in team_rows[:TOP_N]]} if team_rows else None
    evs = {'source': {**src, 'minPlayers': MIN_PLAYERS_EVENTS}, 'list': events} if events else None
    return teams, evs


def limitless_fetch():
    last = [0.0]

    def call(path: str):
        wait = PAUSE - (time.monotonic() - last[0])
        if wait > 0:
            time.sleep(wait)
        last[0] = time.monotonic()
        return json.loads(get(f'{LIMITLESS}/{path}'))

    return call


# ---- documento ---------------------------------------------------------

def assemble(reg: dict, now: dt.datetime, usage, teams, events, sets=None) -> dict:
    return {
        'schemaVersion': SCHEMA_TOURNAMENTS if (usage or {}).get('source', {}).get('kind') == 'tournaments' else SCHEMA,
        'generatedAt': now.strftime('%Y-%m-%dT%H:%M:%SZ'),
        'regulation': {'code': reg['code'], 'name': reg['name']},
        'usage': usage, 'teams': teams, 'events': events, 'sets': sets,
    }


def validate(doc: dict, regulation_code: str | None = None, allow_empty: bool = False) -> None:
    def need(c, msg):
        if not c:
            raise MetaError(msg)

    need(doc.get('schemaVersion') in (SCHEMA, SCHEMA_TOURNAMENTS), 'schemaVersion')
    reg = doc.get('regulation') or {}
    need(reg.get('code'), 'regulation.code')
    if regulation_code:
        need(reg['code'] == regulation_code, f"regulación {reg['code']} ≠ {regulation_code}")
    need(re.fullmatch(r'\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ', doc.get('generatedAt', '')), 'generatedAt')
    parts = [doc.get(k) for k in ('usage', 'teams', 'events', 'sets')]
    need(any(parts) or allow_empty, 'sin datos: usage, teams y events vacíos')
    u = doc.get('usage')
    if u:
        src = u['source']
        need(src['url'], 'usage.source')
        if src.get('kind') == 'tournaments':
            need(doc['schemaVersion'] == SCHEMA_TOURNAMENTS, 'usage de torneos pide schemaVersion 2')
            need(src['format'] == reg['code'], 'usage de otra regulación')
            need(src['from'] and src['to'] and src['tournaments'] >= 1 and src['teams'] >= 1, 'usage.source de torneos')
        else:
            need(src['month'], 'usage.source')
            need(src['format'].endswith(re.sub(r'[^a-z0-9]', '', reg['name'].lower())), 'usage de otra regulación')
        need(len(u['pokemon']) > 0, 'usage.pokemon')
        for p in u['pokemon']:
            need(p['name'] and p['moves'], 'usage: Pokémon sin movimientos')
            for sp in p['spreads']:
                need(len(sp['sp']) == 6 and sum(sp['sp']) <= 66 and max(sp['sp']) <= 32, f"reparto {sp['sp']}")
    st = doc.get('sets')
    if st:
        need(st['source']['url'], 'sets.source')
        fmt = st['source']['format']
        need(fmt == reg['code'] or fmt.endswith(re.sub(r'[^a-z0-9]', '', reg['name'].lower())), 'sets de otra regulación')
        need(st['list'], 'sets.list')
        for e in st['list']:
            need(e['species'] and e['sets'], 'sets: Pokémon sin sets')
            for x in e['sets']:
                need(1 <= len(x['moves']) <= 4, f"sets: movimientos de {e['species']}")
                if x.get('sp') is not None:
                    need(len(x['sp']) == 6 and sum(x['sp']) <= 66 and max(x['sp']) <= 32, f"sets: reparto {x['sp']}")
    for key in ('teams', 'events'):
        sec = doc.get(key)
        if not sec:
            continue
        need(sec['source']['format'] == reg['code'], f'{key}: otra regulación')
        need(sec['list'], f'{key}.list')
        rows = sec['list'] if key == 'teams' else [r for e in sec['list'] for r in e['results']]
        need(rows, f'{key}: sin equipos')
        for r in rows:
            need(1 <= len(r['team']) <= 6 and all(s['species'] for s in r['team']), f'{key}: equipo no válido')
    if doc.get('events'):
        for e in doc['events']['list']:
            need(e['name'] and e['date'] and e['url'], 'events: evento incompleto')


def build_meta(reg: dict, now: dt.datetime, prev: dict | None, smogon_usage, call, eligible: set[str] | None = None) -> dict:
    """Documento de hoy. Uso: Smogon si ya publicó el formato; si no, el de los
    torneos de la regulación vigente; si no hay bastantes, vacío. Una sección que
    hoy no se pudo bajar conserva la anterior solo si es de la misma regulación;
    con regulación nueva y sin datos se escribe vacío (nunca datos viejos)."""
    usage = teams = events = sets = None
    cache: dict[str, list] = {}

    def standings(tid):
        if tid not in cache:
            cache[tid] = filter_legal(call(f'tournaments/{tid}/standings'), eligible)
        return cache[tid]

    tournaments = None
    try:
        tournaments = call('tournaments?game=VGC&limit=200')
    except (MetaError, ValueError, KeyError) as e:
        print(f'aviso: torneos: {e}', file=sys.stderr)
    try:
        usage = smogon_usage(reg, now)
        sets = (usage or {}).pop('_sets', None)
    except MetaError as e:
        print(f'aviso: uso Smogon: {e}', file=sys.stderr)
    if tournaments is not None:
        try:
            teams, events = build_events(reg, now, tournaments, standings)
        except (MetaError, ValueError, KeyError) as e:
            print(f'aviso: torneos: {e}', file=sys.stderr)
        if usage is None:
            try:
                usage = usage_from_tournaments(reg, now, tournaments, standings)
            except (MetaError, ValueError, KeyError) as e:
                print(f'aviso: uso desde torneos: {e}', file=sys.stderr)
        if sets is None:
            try:
                sets = sets_from_tournaments(reg, now, tournaments, standings)
            except (MetaError, ValueError, KeyError) as e:
                print(f'aviso: sets desde torneos: {e}', file=sys.stderr)
    same = bool(prev) and prev.get('regulation', {}).get('code') == reg['code']
    if same:
        usage = usage or prev.get('usage')
        teams, events = teams or prev.get('teams'), events or prev.get('events')
        sets = sets or prev.get('sets')
    doc = assemble(reg, now, usage, teams, events, sets)
    # Un doc vacío vale mientras esta regulación no haya tenido datos; nunca
    # sustituye a uno de la misma regulación que sí los tenía.
    had = same and any(prev.get(k) for k in ('usage', 'teams', 'events', 'sets'))
    validate(doc, reg['code'], allow_empty=not had)
    return doc


def commit_message(doc: dict) -> str:
    """Mensaje de commit de la Action: regulación y origen del uso (Smogon con
    mes, o torneos con su recuento)."""
    msg = 'Champions meta: ' + doc['regulation']['code']
    src = (doc.get('usage') or {}).get('source') or {}
    if src.get('kind') == 'tournaments':
        msg += f", usage tournaments {src.get('tournaments', 0)}/{src.get('teams', 0)} teams"
    elif src.get('month'):
        msg += f", usage Smogon {src['month']}"
    return msg


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--validate', metavar='FILE')
    ap.add_argument('--commit-message', metavar='FILE', help='imprime el mensaje de commit de un meta.json')
    args = ap.parse_args()
    try:
        if args.commit_message:
            print(commit_message(json.load(open(args.commit_message, encoding='utf-8'))))
            return
        if args.validate:
            doc = json.load(open(args.validate, encoding='utf-8'))
            # Un documento vacío solo es válido para la regulación vigente
            # (la nueva, aún sin datos). Que una regulación con datos no se
            # vacíe lo garantiza build_meta al generar.
            cur = json.load(open(CHAMPIONS, encoding='utf-8'))['regulation']['code'] if CHAMPIONS.exists() else None
            validate(doc, allow_empty=bool(cur) and (doc.get('regulation') or {}).get('code') == cur)
            print('meta.json válido')
            return
        champions = json.load(open(CHAMPIONS, encoding='utf-8'))
        reg = champions['regulation']
        now = dt.datetime.now(dt.timezone.utc)
        prev = json.load(open(OUT, encoding='utf-8')) if OUT.exists() else None
        eligible = set(champions.get('allowed') or []) or None
        doc = build_meta(reg, now, prev, build_usage, limitless_fetch(), eligible)
    except MetaError as e:
        raise SystemExit(f'gen_champions_meta: {e}')
    # Sin cambios reales (salvo la hora de generación): no se reescribe.
    new = json.dumps(doc, ensure_ascii=False, indent=1) + '\n'
    if OUT.exists():
        old = json.load(open(OUT, encoding='utf-8'))
        a = {k: v for k, v in old.items() if k != 'generatedAt'}
        b = {k: v for k, v in doc.items() if k != 'generatedAt'}
        if a == b:
            print('Sin cambios.')
            return
    OUT.write_text(new, encoding='utf-8')
    print(f'Escrito {OUT.relative_to(ROOT)}')


if __name__ == '__main__':
    main()
