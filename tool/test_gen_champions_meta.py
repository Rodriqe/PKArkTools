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
REG = {'code': 'M-C', 'name': 'VGC 2026 Reg M-C'}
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
            x['format'] = 'M-B'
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
            g.validate(d)  # sin exigir la regulación: puede ir un día por detrás de champions.json


if __name__ == '__main__':
    unittest.main()
