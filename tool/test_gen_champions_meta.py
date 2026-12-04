#!/usr/bin/env python3
"""Tests de tool/gen_champions_meta.py con copias reales (recortadas) de las
fuentes en tool/fixtures/champions_meta/ (descargadas el 2026-11-29):
Smogon (uso y moveset de gen9championsvgc2026regmc, 2026-10, corte 1630) y
Limitless VGC (torneos y clasificación de M-C).

  python3 tool/test_gen_champions_meta.py
"""
import copy
import datetime as dt
import json
import sys
import unittest
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
import gen_champions_meta as g  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
FIX = ROOT / 'tool/fixtures/champions_meta'
REG = {'code': 'M-C', 'name': 'VGC 2026 Reg M-C', 'startsAt': '2026-09-09T02:00:00Z'}
NOW = dt.datetime(2026, 11, 29, 12, tzinfo=dt.timezone.utc)


def text(name):
    return (FIX / name).read_text(encoding='utf-8')


def js(name):
    return json.loads(text(name))


def standings(tid):
    return js('standings_live.json') if tid == 'live' else js('standings.json')


class CleanNameTest(unittest.TestCase):
    def test_keeps_emoji_and_strips_controls(self):
        self.assertEqual(g.clean_name('🍋Sitrus\x00 Series❤️\ufffd  #84'), '🍋Sitrus Series❤️ #84')


class SmogonTest(unittest.TestCase):
    def test_format_name(self):
        self.assertEqual(g.smogon_format('VGC 2026 Reg M-C'), 'gen9championsvgc2026regmc')
        self.assertEqual(g.smogon_format('VGC 2026 Reg M-D'), 'gen9championsvgc2026regmd')

    def test_usage_table(self):
        battles, rows = g.parse_usage(text('usage-1630.txt'))
        self.assertEqual(battles, 1649648)
        self.assertEqual(rows[0], {'rank': 1, 'name': 'Sneasler', 'usage': 35.628})
        self.assertEqual(len(rows), 3)

    def test_moveset(self):
        d = g.parse_moveset(text('moveset-1630.txt'))
        self.assertEqual(list(d)[:3], ['Sneasler', 'Rillaboom', 'Incineroar'])
        s = d['Sneasler']
        self.assertEqual(s['abilities'][0], ['Unburden', 82.369])
        self.assertEqual(s['items'][0], ['White Herb', 38.527])
        self.assertEqual(s['moves'][0], ['Close Combat', 99.694])
        self.assertEqual(s['spreads'][0], {'nature': 'Adamant', 'sp': [2, 32, 0, 0, 0, 32], 'pct': 25.368})
        self.assertNotIn('Other', [x[0] for x in s['items']])

    def test_usage_section(self):
        u = g.usage_from_text(REG, 'gen9championsvgc2026regmc', '2026-10', text('usage-1630.txt'), text('moveset-1630.txt'))
        self.assertEqual([p['name'] for p in u['pokemon']], ['Sneasler', 'Rillaboom', 'Incineroar'])
        self.assertEqual(u['source']['month'], '2026-10')
        self.assertLessEqual(len(u['pokemon'][0]['spreads']), 4)


class LimitlessTest(unittest.TestCase):
    def build(self, tournaments=None, now=NOW):
        t = tournaments or js('tournaments.json')
        return g.build_events(REG, now, t, standings)

    def test_teams_and_events(self):
        teams, events = self.build()
        self.assertEqual(teams['source']['format'], 'M-C')
        self.assertTrue(teams['list'])
        first = teams['list'][0]
        self.assertEqual(first['placing'], 1)
        self.assertEqual(len(first['team']), 6)
        self.assertEqual(set(first['team'][0]), {'species', 'item', 'ability', 'nature', 'moves'})
        self.assertEqual(first['url'], f"https://play.limitlesstcg.com/tournament/{first['id']}")
        self.assertTrue(all(len(e['results']) == 4 for e in events['list']))
        self.assertEqual([r['placing'] for r in events['list'][0]['results']], [1, 2, 3, 4])
        # La lista de equipos no repite el mismo equipo.
        keys = [g.team_key(t['team']) for t in teams['list']]
        self.assertEqual(len(keys), len(set(keys)))

    def test_other_regulation_and_small_events_are_ignored(self):
        t = js('tournaments.json')
        for x in t:
            x['format'], x['name'] = 'M-B', 'Weekly (Reg M-B)'
        self.assertEqual(self.build(t), (None, None))
        small = [x for x in js('tournaments.json') if x['players'] < g.MIN_PLAYERS_EVENTS]
        self.assertEqual(self.build(small), (None, None))

    def test_unfinished_event_is_ignored(self):
        t = [{'game': 'VGC', 'name': 'Live', 'date': '2026-11-28T10:00:00.000Z', 'format': 'M-C', 'id': 'live', 'players': 90}]
        self.assertEqual(self.build(t), (None, None))
        self.assertEqual(g.finished_places(js('standings_live.json'), 8), [])

    def test_old_events_are_ignored(self):
        self.assertEqual(self.build(now=NOW + dt.timedelta(days=90)), (None, None))


class DocumentTest(unittest.TestCase):
    def doc(self):
        usage = g.usage_from_text(REG, 'gen9championsvgc2026regmc', '2026-10', text('usage-1630.txt'), text('moveset-1630.txt'))
        teams, events = g.build_events(REG, NOW, js('tournaments.json'), standings)
        return g.assemble(REG, NOW, usage, teams, events)

    def test_valid(self):
        d = self.doc()
        g.validate(d, 'M-C')
        self.assertEqual(d['schemaVersion'], 1)

    def test_other_regulation_fails(self):
        with self.assertRaises(g.MetaError):
            g.validate(self.doc(), 'M-D')

    def test_empty_fails(self):
        d = g.assemble(REG, NOW, None, None, None)
        with self.assertRaises(g.MetaError):
            g.validate(d, 'M-C')

    def run_validate(self, doc, current):
        import contextlib, io, tempfile
        with tempfile.TemporaryDirectory(dir=ROOT / '.scratch' if (ROOT / '.scratch').is_dir() else None) as t:
            f, ch = Path(t) / 'meta.json', Path(t) / 'champions.json'
            f.write_text(json.dumps(doc), encoding='utf-8')
            ch.write_text(json.dumps({'regulation': {'code': current}}), encoding='utf-8')
            old_c, old_argv = g.CHAMPIONS, sys.argv
            g.CHAMPIONS, sys.argv = ch, ['x', '--validate', str(f)]
            try:
                with contextlib.redirect_stdout(io.StringIO()):
                    g.main()
            finally:
                g.CHAMPIONS, sys.argv = old_c, old_argv

    def test_cli_validate_empty_doc_of_current_regulation(self):
        empty = g.assemble(REG, NOW, None, None, None)
        self.run_validate(empty, 'M-C')  # regulación nueva sin datos: válido
        with self.assertRaises(SystemExit):
            self.run_validate(empty, 'M-D')  # vacío de otra regulación: no
        self.run_validate(self.doc(), 'M-C')

    def test_empty_same_regulation_with_previous_data_fails(self):
        # Hoy no se bajó nada, pero la regulación ya tenía datos: se conservan
        # (nunca se escribe vacío) y, si no hubiera nada, falla.
        prev = self.doc()
        d = g.build_meta(REG, NOW, prev, lambda *a: (_ for _ in ()).throw(g.MetaError('x')), lambda p: (_ for _ in ()).throw(g.MetaError('x')))
        self.assertTrue(d['usage'] or d['teams'] or d['events'])
        prev_empty = g.assemble(REG, NOW, None, None, None)
        with self.assertRaises(g.MetaError):
            g.validate(prev_empty, 'M-C')

    def test_bad_spread_fails(self):
        d = self.doc()
        d['usage']['pokemon'][0]['spreads'][0]['sp'] = [40, 0, 0, 0, 0, 0]
        with self.assertRaises(g.MetaError):
            g.validate(d)

    def test_usage_of_other_format_fails(self):
        d = self.doc()
        d['usage']['source']['format'] = 'gen9championsvgc2026regmd'
        with self.assertRaises(g.MetaError):
            g.validate(d)

    def test_committed_file_is_valid(self):
        p = ROOT / 'data/champions/meta.json'
        if p.exists():
            d = json.loads(p.read_text(encoding='utf-8'))
            # Sin exigir la regulación (puede ir un día por detrás de champions.json);
            # vacío solo si es el de una regulación nueva.
            g.validate(d, allow_empty=True)


REG_D = {'code': 'M-D', 'name': 'VGC 2026 Reg M-D', 'startsAt': '2026-12-02T02:00:00Z'}
NOW_D = dt.datetime(2026, 12, 20, 12, tzinfo=dt.timezone.utc)


def mon(name, item='', ability='', moves=('Protect',), nature='Jolly', tera=None):
    return {'name': name, 'item': item, 'ability': ability, 'attacks': list(moves), 'nature': nature, 'tera': tera}


def player(placing, *mons):
    return {'placing': placing, 'decklist': list(mons)}


def tour(tid, date, players=32, fmt='M-D'):
    return {'game': 'VGC', 'name': tid, 'date': date, 'format': fmt, 'id': tid, 'players': players}


def synthetic():
    """3 torneos de M-D con 20 equipos cada uno (60). Incaternoon en los 60,
    una vez por equipo aunque aparezca repetido; Garchomp en 20."""
    t = [tour(f'd{i}', f'2026-12-{10 + i}T10:00:00.000Z') for i in range(3)]
    st = {}
    for i in range(3):
        rows = []
        for k in range(20):
            inc = mon('Incineroar', 'Sitrus Berry' if k % 4 else 'Safety Goggles', 'Intimidate',
                      ('Fake Out', 'Flare Blitz') if k < 10 else ('Fake Out', 'Parting Shot'), tera='Grass' if k < 6 else None)
            team = [inc, mon('Rillaboom', 'Assault Vest', 'Grassy Surge', ('Grassy Glide',))]
            if k == 0:
                team.append(inc)  # repetido: cuenta una sola vez
            if i == 0:
                team.append(mon('Garchomp', 'Life Orb', 'Rough Skin', ('Earthquake',)))
            rows.append(player(k + 1, *team))
        st[f'd{i}'] = rows
    return t, st


class TournamentUsageTest(unittest.TestCase):
    def build(self, t=None, st=None, reg=REG_D, now=NOW_D):
        t0, st0 = synthetic()
        t, st = t if t is not None else t0, st if st is not None else st0
        return g.usage_from_tournaments(reg, now, t, lambda tid: st[tid])

    def test_counts_once_per_team_and_percentages(self):
        u = self.build()
        by = {p['name']: p for p in u['pokemon']}
        self.assertEqual(u['source']['kind'], 'tournaments')
        self.assertEqual((u['source']['tournaments'], u['source']['teams']), (3, 60))
        self.assertEqual((u['source']['from'], u['source']['to']), ('2026-12-10', '2026-12-12'))
        self.assertEqual(by['Incineroar']['usage'], 100.0)
        self.assertEqual(by['Rillaboom']['usage'], 100.0)
        self.assertAlmostEqual(by['Garchomp']['usage'], 100 * 20 / 60, places=2)
        self.assertEqual([p['rank'] for p in u['pokemon']], [1, 2, 3])

    def test_top_items_moves_abilities(self):
        inc = self.build()['pokemon'][0]
        self.assertEqual(inc['name'], 'Incineroar')
        self.assertEqual(inc['items'][0], ['Sitrus Berry', 75.0])
        self.assertEqual(inc['items'][1], ['Safety Goggles', 25.0])
        self.assertEqual(inc['moves'][0], ['Fake Out', 100.0])
        self.assertEqual(inc['moves'][1:], [['Flare Blitz', 50.0], ['Parting Shot', 50.0]])
        self.assertEqual(inc['abilities'], [['Intimidate', 100.0]])
        self.assertEqual(inc['natures'], [['Jolly', 100.0]])
        self.assertEqual(inc['tera'], [['Grass', 30.0]])

    def test_below_threshold_is_empty(self):
        t, st = synthetic()
        with self.assertRaises(g.MetaError):
            self.build(t[:2], st)  # 2 torneos
        for rows in st.values():
            del rows[8:]
        with self.assertRaises(g.MetaError):
            self.build(t, st)  # 3 torneos, 24 equipos

    def test_other_regulation_or_before_start_ignored(self):
        t, st = synthetic()
        t[0]['format'] = 'M-C'
        t[1]['date'] = '2026-12-01T10:00:00.000Z'  # antes del inicio de M-D
        with self.assertRaises(g.MetaError):
            self.build(t, st)

    def test_unfinished_tournament_ignored(self):
        t, st = synthetic()
        st['d0'][0]['placing'] = None
        with self.assertRaises(g.MetaError):
            self.build(t, st)


class SuggestedSetsTest(unittest.TestCase):
    def build(self, t=None, st=None):
        t0, st0 = synthetic()
        t, st = t if t is not None else t0, st if st is not None else st0
        return g.sets_from_tournaments(REG_D, NOW_D, t, lambda tid: st[tid])

    def test_full_set_grouping(self):
        by = {e['species']: e for e in self.build()['list']}
        inc = by['Incineroar']
        self.assertEqual(inc['teams'], 60)
        self.assertEqual(inc['usage'], 100.0)
        # 4 combinaciones completas: se quedan las 3 más comunes, de más a menos
        self.assertEqual([x['teams'] for x in inc['sets']], [24, 21, 9])
        top = inc['sets'][0]
        self.assertEqual((top['item'], top['ability'], top['nature']), ('Sitrus Berry', 'Intimidate', 'Jolly'))
        self.assertEqual(top['moves'], ['Fake Out', 'Parting Shot'])
        self.assertEqual(top['pct'], 40.0)
        self.assertNotIn('composite', top)
        self.assertEqual(inc['sets'][2]['item'], 'Safety Goggles')
        self.assertEqual(by['Garchomp']['sets'][0]['teams'], 20)
        self.assertEqual(by['Garchomp']['teams'], 20)

    def test_same_moves_other_order_is_same_set(self):
        t, st = synthetic()
        for rows in st.values():
            for r in rows:
                for p in r['decklist']:
                    if p['name'] == 'Rillaboom':
                        p['attacks'] = ['Protect', 'Grassy Glide'] if r['placing'] % 2 else ['Grassy Glide', 'Protect']
        self.assertEqual(self.build(t, st)['list'][1]['sets'][0]['teams'], 60)

    def test_minimum_sample(self):
        by = {e['species'] for e in self.build()['list']}
        self.assertIn('Garchomp', by)
        old, g.MIN_SET_TEAMS = g.MIN_SET_TEAMS, 25
        try:
            by = {e['species'] for e in self.build()['list']}
        finally:
            g.MIN_SET_TEAMS = old
        self.assertEqual(by, {'Incineroar', 'Rillaboom'})

    def test_composite_when_no_full_set_repeats(self):
        t, st = synthetic()
        for i, rows in enumerate(st.values()):
            for k, r in enumerate(rows[:5]):
                r['decklist'].append(mon('Charizard', 'Charcoal' if k else 'Sitrus Berry', 'Blaze', (f'Move{i}{k}', 'Protect')))
        e = {x['species']: x for x in self.build(t, st)['list']}['Charizard']
        self.assertEqual(e['teams'], 15)
        self.assertEqual(len(e['sets']), 1)
        c = e['sets'][0]
        self.assertTrue(c['composite'])
        self.assertEqual((c['item'], c['ability'], c['nature']), ('Charcoal', 'Blaze', 'Jolly'))
        self.assertEqual(c['moves'][0], 'Protect')
        self.assertNotIn('teams', c)

    def test_regulation_filter_and_minimums(self):
        t, st = synthetic()
        t[0]['format'] = 'M-C'
        t[1]['date'] = '2026-12-01T10:00:00.000Z'  # antes del inicio de M-D
        with self.assertRaises(g.MetaError):
            self.build(t, st)
        t, st = synthetic()
        with self.assertRaises(g.MetaError):
            self.build(t[:2], st)

    def test_smogon_sets(self):
        d = g.sets_from_smogon(REG, 'gen9championsvgc2026regmc', '2026-10', text('usage-1630.txt'), text('moveset-1630.txt'))
        self.assertEqual(d['source']['kind'], 'smogon')
        sn = d['list'][0]
        self.assertEqual(sn['species'], 'Sneasler')
        self.assertLessEqual(len(sn['sets']), 3)
        s0 = sn['sets'][0]
        self.assertEqual((s0['item'], s0['ability'], s0['nature']), ('White Herb', 'Unburden', 'Adamant'))
        self.assertEqual(s0['sp'], [2, 32, 0, 0, 0, 32])
        self.assertEqual(s0['moves'][0], 'Close Combat')
        self.assertEqual(len(s0['moves']), 4)

    def test_smogon_minimum_usage(self):
        old, g.MIN_SMOGON_USAGE = g.MIN_SMOGON_USAGE, 33.0
        try:
            d = g.sets_from_smogon(REG, 'gen9championsvgc2026regmc', '2026-10', text('usage-1630.txt'), text('moveset-1630.txt'))
        finally:
            g.MIN_SMOGON_USAGE = old
        self.assertEqual([e['species'] for e in d['list']], ['Sneasler', 'Rillaboom'])

    def test_in_document_and_validated(self):
        t, st = synthetic()
        call = lambda path: t if path.startswith('tournaments?') else st[path.split('/')[1]]  # noqa: E731
        none = lambda reg, now: (_ for _ in ()).throw(g.MetaError('x'))  # noqa: E731
        d = g.build_meta(REG_D, NOW_D, None, none, call)
        self.assertEqual(d['sets']['source']['format'], 'M-D')
        self.assertEqual(d['sets']['source']['minTeams'], g.MIN_SET_TEAMS)
        g.validate(d, 'M-D')
        d['sets']['list'][0]['sets'][0]['sp'] = [40, 0, 0, 0, 0, 0]
        with self.assertRaises(g.MetaError):
            g.validate(d, 'M-D')

    def test_smogon_wins_over_tournaments(self):
        t, st = synthetic()
        call = lambda path: t if path.startswith('tournaments?') else st[path.split('/')[1]]  # noqa: E731

        def smogon(reg, now):
            u = g.usage_from_text(REG, 'gen9championsvgc2026regmc', '2026-10', text('usage-1630.txt'), text('moveset-1630.txt'))
            u['_sets'] = g.sets_from_smogon(REG, 'gen9championsvgc2026regmc', '2026-10', text('usage-1630.txt'), text('moveset-1630.txt'))
            return u
        d = g.build_meta(REG, NOW, None, smogon, call)
        self.assertEqual(d['sets']['source']['kind'], 'smogon')
        self.assertNotIn('_sets', d['usage'])


class BuildMetaTest(unittest.TestCase):
    def call_for(self, t, st):
        return lambda path: t if path.startswith('tournaments?') else st[path.split('/')[1]]

    def smogon_ok(self, reg, now):
        return g.usage_from_text(REG, 'gen9championsvgc2026regmc', '2026-10', text('usage-1630.txt'), text('moveset-1630.txt'))

    def smogon_none(self, reg, now):
        raise g.MetaError('sin estadísticas')

    def test_falls_back_to_tournaments_schema_2(self):
        t, st = synthetic()
        d = g.build_meta(REG_D, NOW_D, None, self.smogon_none, self.call_for(t, st))
        self.assertEqual(d['schemaVersion'], 2)
        self.assertEqual(d['usage']['source']['kind'], 'tournaments')
        self.assertEqual(d['regulation']['code'], 'M-D')

    def test_smogon_preferred(self):
        t, st = synthetic()
        d = g.build_meta(REG, NOW, None, self.smogon_ok, self.call_for(t, st))
        self.assertEqual(d['usage']['source']['kind'], 'smogon')
        self.assertEqual(d['schemaVersion'], 1)

    def test_new_regulation_without_data_writes_empty_not_stale(self):
        prev = {'schemaVersion': 1, 'regulation': {'code': 'M-C'}, 'usage': {'x': 1}, 'teams': {'x': 1}, 'events': {'x': 1}}
        d = g.build_meta(REG_D, NOW_D, prev, self.smogon_none, self.call_for([], {}))
        self.assertEqual((d['usage'], d['teams'], d['events']), (None, None, None))
        self.assertEqual(d['regulation']['code'], 'M-D')

    def test_same_regulation_without_data_keeps_previous(self):
        prev = g.build_meta(REG, NOW, None, self.smogon_ok, self.call_for([], {}))
        d = g.build_meta(REG, NOW, prev, self.smogon_none, self.call_for([], {}))
        self.assertEqual(d['usage'], prev['usage'])

    def test_empty_same_regulation_with_data_fails(self):
        prev = g.build_meta(REG, NOW, None, self.smogon_ok, self.call_for([], {}))
        kept = g.build_meta(REG, NOW, prev, self.smogon_none, self.call_for(None, {}))
        self.assertEqual(kept['usage'], prev['usage'])  # nunca se sustituye por vacío
        with self.assertRaises(g.MetaError):
            g.validate({**prev, 'usage': None, 'teams': None, 'events': None, 'sets': None}, 'M-C')
        # ...pero sin ningún dato previo (nunca lo hubo) un doc vacío se acepta cada día
        empty = g.build_meta(REG_D, NOW_D, None, self.smogon_none, self.call_for([], {}))
        again = g.build_meta(REG_D, NOW_D, empty, self.smogon_none, self.call_for([], {}))
        self.assertEqual((again['usage'], again['teams'], again['events'], again['sets']), (None,) * 4)


class MdSelectionTest(unittest.TestCase):
    """Torneos reales de Limitless del 2026-12-04, cuando aún no existía el
    formato «M-D» (tool/fixtures/champions_meta/tournaments_md.json)."""
    REG = {'code': 'M-D', 'name': 'VGC 2026 Reg M-D', 'startsAt': '2026-12-02T02:00:00Z'}
    NOW = dt.datetime(2026, 12, 4, 12, tzinfo=dt.timezone.utc)

    def picked(self):
        return {t['name']: t for _, t in g.select_tournaments(self.REG, js('tournaments_md.json'))}

    def test_custom_with_md_accepted(self):
        p = self.picked()
        self.assertIn("Tenki's Cart Weekly #129 - Reg M-D", p)
        self.assertIn('Amyverse VGC Arena Reg. M-D Special ⭐ Cash Prize!', p)

    def test_mc_labeled_with_reg_md_in_name_accepted(self):
        self.assertIn('London Corviknights VGC Weekly Tour 24! (Reg M-D)', self.picked())

    def test_unicode_bold_name_accepted(self):
        self.assertTrue(any(n.startswith('𝗡𝗲𝗺𝗲') for n in self.picked()))

    def test_reg_mc_and_unrelated_rejected(self):
        p = self.picked()
        self.assertNotIn('Pre-Vegas Reg MC #2', p)
        self.assertNotIn('Hydra TCG Serbia VGC REG M-C Tournament', p)
        self.assertNotIn('VGC Gemeinde Showdown #15', p)  # CUSTOM sin nombrar la regulación
        self.assertNotIn('🇧🇷 Hit Nexus #5 | Pokémon Champions', p)

    def test_name_tokens(self):
        for n in ('Reg D cup', 'Weekly RegMD', 'REG MD TOUR-1', 'Champions-MD|#85', 'vgc md'):
            self.assertEqual(g._reg_tokens(n, 'd')[0], True, n)
        for n in ('Reg MC #2', 'Reg. M-C', 'MDX open', 'Mid-Dec', 'Wild'):
            self.assertEqual(g._reg_tokens(n, 'd')[0], False, n)
        self.assertTrue(g._reg_tokens('Reg MC #2', 'd')[1])

    def test_before_regulation_start_rejected(self):
        t = [{'game': 'VGC', 'name': 'Old Reg M-D test', 'date': '2026-12-01T10:00:00.000Z', 'format': 'CUSTOM', 'id': 'x', 'players': 50}]
        self.assertEqual(g.select_tournaments(self.REG, t), [])
        t[0]['format'] = 'M-D'  # con el formato real no hace falta el nombre
        self.assertEqual(len(g.select_tournaments(self.REG, t)), 1)

    def test_illegal_teams_dropped_and_tournament_dropped(self):
        allowed = set(json.loads((ROOT / 'data/champions/champions.json').read_text())['allowed'])
        st = js('standings_md.json')
        self.assertEqual(len(g.filter_legal(st, allowed)), 8)
        self.assertTrue(all(x['decklist'] for x in g.filter_legal(st, allowed)))
        bad = copy.deepcopy(st)
        bad[0]['decklist'][0] = {'id': 'mewtwo', 'name': 'Mewtwo', 'attacks': ['Psystrike']}
        out = g.filter_legal(bad, allowed)
        self.assertIsNone(out[0]['decklist'])
        self.assertEqual(sum(1 for x in out if x['decklist']), 7)
        for x in bad[:5]:
            x['decklist'][1] = {'id': 'mew', 'name': 'Mew', 'attacks': []}
        self.assertEqual(g.filter_legal(bad, allowed), [])

    def test_build_events_uses_selection_and_records_tournaments(self):
        allowed = set(json.loads((ROOT / 'data/champions/champions.json').read_text())['allowed'])
        t = js('tournaments_md.json')
        fetch = lambda tid: g.filter_legal(js('standings_md.json'), allowed)  # noqa: E731
        teams, events = g.build_events(self.REG, self.NOW, t, fetch)
        self.assertEqual(events['source']['format'], 'M-D')
        used = {u['name'] for u in events['source']['used']}
        self.assertIn("Tenki's Cart Weekly #129 - Reg M-D", used)
        self.assertNotIn('Pre-Vegas Reg MC #2', used)
        self.assertTrue(all({'id', 'name', 'date'} <= set(u) for u in teams['source']['used']))
        g.validate(g.assemble(self.REG, self.NOW, None, teams, events), 'M-D')


class CommitMessageTest(unittest.TestCase):
    def test_kinds(self):
        reg = {'code': 'M-D'}
        self.assertEqual(g.commit_message({'regulation': reg, 'usage': None}), 'Champions meta: M-D')
        self.assertEqual(g.commit_message({'regulation': reg, 'usage': {'source': {'kind': 'smogon', 'month': '2026-11'}}}),
                         'Champions meta: M-D, usage Smogon 2026-11')
        self.assertEqual(g.commit_message({'regulation': reg, 'usage': {'source': {'kind': 'tournaments', 'tournaments': 8, 'teams': 483}}}),
                         'Champions meta: M-D, usage tournaments 8/483 teams')


if __name__ == '__main__':
    unittest.main()
