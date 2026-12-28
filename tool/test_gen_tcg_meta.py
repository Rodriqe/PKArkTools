#!/usr/bin/env python3
"""Tests de tool/gen_tcg_meta.py con copias reales (recortadas) de Limitless y
TCGdex en tool/fixtures/tcg_meta/world.json (descargadas el 2026-12-28; los
nombres y usuarios de los jugadores están sustituidos por «Player N»).

  python3 tool/test_gen_tcg_meta.py
"""
import copy
import datetime as dt
import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
import gen_tcg_meta as g  # noqa: E402

FIX = json.loads((Path(__file__).resolve().parent / 'fixtures/tcg_meta/world.json').read_text(encoding='utf-8'))
NOW = g.parse_date(FIX['now'])
WORLD = FIX['limitless']


class FakeHttp(g.Http):
    """Sirve TCGdex desde el fixture; lo que no está, 404."""

    def __init__(self):
        super().__init__(None)
        self.calls = []

    def json(self, url):
        self.calls.append(url)
        return copy.deepcopy(FIX['tcgdex'].get(url))

    def exists(self, url):
        return FIX['head'].get(url, False)


def fake_limitless(path):
    if path.startswith('tournaments?'):
        return copy.deepcopy(WORLD['tournaments'])
    _, tid, kind = path.split('/')
    return copy.deepcopy(WORLD['details'][tid] if kind == 'details' else WORLD['standings'][tid])


def build(**kw):
    return g.build(NOW, copy.deepcopy(WORLD['tournaments']), kw.get('limitless', fake_limitless),
                   g.TcgDex(kw.get('http', FakeHttp())), log=lambda *_: None)


DOC = build()


class NumbersTest(unittest.TestCase):
    def test_norm_number(self):
        self.assertEqual(g.norm_number('054'), '54')
        self.assertEqual(g.norm_number('54'), '54')
        self.assertEqual(g.norm_number('TG05'), 'tg5')
        self.assertEqual(g.norm_number('SV107'), 'sv107')
        self.assertEqual(g.norm_number('100'), '100')


class SetMappingTest(unittest.TestCase):
    def test_codes_map_to_tcgdex_ids(self):
        dex = g.TcgDex(FakeHttp())
        # Los códigos de Limitless son `abbreviation.official` del set.
        self.assertEqual(dex.set_ids('MEG'), ['me01'])
        self.assertEqual(dex.find_id('MEG', '54'), 'me01-054')
        self.assertEqual(dex.find_id('MEG', '054'), 'me01-054')
        self.assertEqual(dex.set_ids('MEE'), ['mee'])
        self.assertIsNone(dex.find_id('MEG', '9999'))
        self.assertEqual(dex.set_ids('NOPE'), [])

    def test_every_card_of_every_list_resolves(self):
        for key, c in DOC['cards'].items():
            self.assertIn('tcgdex', c, key)
            self.assertTrue(c['legal'] or c.get('legal') is False)
        # Único aviso esperado: nombres españoles de TCGdex con palabras inglesas
        # (datos reales de la fixture; no se corrigen sin fuente oficial).
        self.assertTrue(all('palabras inglesas' in w for w in DOC['_warnings']), DOC['_warnings'])
        self.assertFalse(any('sin imagen' in w for w in DOC['_warnings']))


class TournamentsTest(unittest.TestCase):
    def test_selection_criteria(self):
        ids = {t['id'] for t in DOC['tournaments']}
        names = {t['name'] for t in DOC['tournaments']}
        for t in WORLD['tournaments']:
            if t['players'] < g.MIN_PLAYERS or t['format'] != 'STANDARD':
                self.assertNotIn(t['id'], ids)
            if 'Dragapult-Free' in t['name']:
                self.assertNotIn(t['name'], names)
        old = [t for t in WORLD['tournaments'] if g.parse_date(t['date']) < NOW - dt.timedelta(days=g.WINDOW_DAYS)]
        self.assertTrue(old)
        for t in old:
            self.assertNotIn(t['id'], ids)
        self.assertEqual(len(DOC['tournaments']), 5)

    def test_special_rules(self):
        self.assertTrue(g.special_rules(None, 'Pokemon TCG Lounge: Dragapult-Free Tournament #2'))
        self.assertTrue(g.special_rules({'bannedCards': [{'name': 'x'}]}, 'Weekly #4'))
        self.assertTrue(g.special_rules({'specialRules': ['x']}, 'Weekly #4'))
        self.assertTrue(g.special_rules({}, 'HAIL HYDRA Tournament #3 (W/ Banlist)'))
        self.assertFalse(g.special_rules({'bannedCards': [], 'phases': []}, 'SEASAC League Challenge #15'))

    def test_special_tournament_is_dropped_by_details(self):
        # El del fixture con `specialRules`/`bannedCards` no sale aunque su nombre sea normal.
        flagged = [tid for tid, d in WORLD['details'].items() if d.get('bannedCards') or d.get('specialRules')]
        self.assertTrue(flagged)
        for tid in flagged:
            self.assertNotIn(tid, {t['id'] for t in DOC['tournaments']})

    def test_unfinished_and_too_few(self):
        w = copy.deepcopy(WORLD)
        for tid in list(w['standings']):
            for s in w['standings'][tid]:
                s['placing'] = None

        def lim(path):
            if path.startswith('tournaments?'):
                return w['tournaments']
            _, tid, kind = path.split('/')
            return w['details'][tid] if kind == 'details' else w['standings'][tid]
        with self.assertRaises(g.MetaError):
            g.build(NOW, w['tournaments'], lim, g.TcgDex(FakeHttp()), log=lambda *_: None)

    def test_winner_and_players(self):
        for t in DOC['tournaments']:
            standings = WORLD['standings'][t['id']]
            win = next(s for s in standings if s['placing'] == 1)
            self.assertEqual(t['winner']['deck'], win['deck']['id'])
            rec = win['record']
            self.assertEqual(t['winner']['record'], [rec['wins'], rec['losses'], rec['ties']])
            self.assertEqual(t['players'], next(x for x in WORLD['tournaments'] if x['id'] == t['id'])['players'])
        dates = [t['date'] for t in DOC['tournaments']]
        self.assertEqual(dates, sorted(dates, reverse=True))


class DecksTest(unittest.TestCase):
    def test_counts_and_record_recomputed(self):
        used = {t['id'] for t in DOC['tournaments']}
        stats = {}
        total = 0
        for tid in used:
            for s in WORLD['standings'][tid]:
                total += 1
                d = stats.setdefault(s['deck']['id'], [0, 0, 0, 0])
                d[0] += 1
                d[1] += s['record']['wins']
                d[2] += s['record']['losses']
                d[3] += s['record']['ties']
        self.assertEqual(DOC['source']['decks'], total)
        self.assertTrue(DOC['decks'])
        for d in DOC['decks']:
            self.assertEqual([d['count'], d['wins'], d['losses'], d['ties']], stats[d['id']])
            self.assertGreaterEqual(d['count'], g.MIN_DECK_COUNT)
        counts = [d['count'] for d in DOC['decks']]
        self.assertEqual(counts, sorted(counts, reverse=True))
        self.assertNotIn('other', {d['id'] for d in DOC['decks']})

    def test_percentages(self):
        # % de victorias = victorias / (victorias + derrotas + empates).
        self.assertEqual(g.pct(1, 4), 25.0)
        self.assertEqual(g.pct(0, 0), 0.0)
        d = DOC['decks'][0]
        self.assertEqual(g.pct(d['wins'], d['wins'] + d['losses'] + d['ties']),
                         round(100 * d['wins'] / (d['wins'] + d['losses'] + d['ties']), 2))

    def test_lists_are_60_cards_and_legal(self):
        self.assertTrue(DOC['lists'])
        for lid, l in DOC['lists'].items():
            self.assertEqual(sum(c[2] for c in l['cards']), 60, lid)
            self.assertEqual(l['total'], 60)
            self.assertTrue(l['legal'])
            for code, number, count, section in l['cards']:
                self.assertIn(f'{code} {g.norm_number(number)}', DOC['cards'])
                self.assertIn(section, g.SECTIONS)

    def test_best_list_is_the_best_placing(self):
        d = DOC['decks'][0]
        l = DOC['lists'][d['list']]
        used = {t['id'] for t in DOC['tournaments']}
        places = [s['placing'] for tid in used for s in WORLD['standings'][tid]
                  if s['deck']['id'] == d['id'] and s['placing'] and s['decklist']]
        self.assertEqual(l['placing'], min(places))

    def test_list_key_order(self):
        a = {'placing': 1, 'players': 60, 'date': '2026-12-20T00:00:00Z', 'wins': 5, 'losses': 0, 'ties': 0}
        b = {**a, 'players': 200}
        c = {**a, 'placing': 2, 'players': 900}
        d = {**a, 'date': '2026-12-26T00:00:00Z'}
        e = {**a, 'placing': None}
        self.assertEqual(sorted([a, c, e, b, d], key=g.list_key), [b, d, a, c, e])

    def test_no_player_data(self):
        text = json.dumps(DOC, ensure_ascii=False)
        self.assertNotRegex(text, r'[Pp]layer ?\d')
        self.assertNotIn('"country"', text)
        self.assertNotIn('"player"', text)

    def test_entry_drops_identity(self):
        e = g.entry({'name': 'Real Name', 'player': 'user1', 'country': 'ES', 'placing': 3,
                     'record': {'wins': 1, 'losses': 2, 'ties': 0}, 'deck': {'id': 'x', 'name': 'X', 'icons': ['a']},
                     'decklist': None}, {'id': 't', 'date': '2026-12-20T00:00:00Z', 'players': 70})
        self.assertNotIn('Real Name', json.dumps(e))
        self.assertNotIn('user1', json.dumps(e))
        self.assertNotIn('country', e)
        self.assertNotIn('name', e)


class CardsTest(unittest.TestCase):
    def test_images_and_basic_energy(self):
        for key, c in DOC['cards'].items():
            self.assertTrue(c['en'].get('image'), key)
            self.assertTrue(c['en']['image'].startswith('https://assets.tcgdex.net/en/'))
            if 'es' in c and c['es'].get('image'):
                self.assertTrue(c['es']['image'].startswith('https://assets.tcgdex.net/es/'))
        # Las Energías Básicas de MEE no tienen imagen en TCGdex: salen de otra impresión.
        mee = [(k, c) for k, c in DOC['cards'].items() if k.startswith('MEE ')]
        self.assertTrue(mee)
        for k, c in mee:
            self.assertIn('imageFrom', c, k)
            self.assertEqual(c['en']['energyType'], 'Normal')

    def test_language_fallback_never_other_language(self):
        en = {'name': 'Abra', 'hp': 50, 'attacks': [{'name': 'Hit', 'effect': 'Do it.', 'damage': 10}]}
        es = {'name': 'Abra', 'attacks': [{'name': 'Golpe', 'damage': 10}]}
        m = g.merge_es(en, es)
        self.assertEqual(m['attacks'][0], {'name': 'Golpe', 'effect': 'Do it.', 'damage': 10})
        self.assertEqual(m['hp'], 50)
        # Distinto número de ataques: se queda con los ingleses enteros.
        es2 = {'name': 'Abra', 'attacks': []}
        self.assertEqual(g.merge_es(en, es2)['attacks'], en['attacks'])

    def test_missing_spanish_card_uses_english(self):
        http = FakeHttp()
        real = http.json

        def no_es(url):
            return None if '/v2/es/' in url else real(url)
        http.json = no_es
        doc = build(http=http)
        self.assertTrue(doc['cards'])
        for c in doc['cards'].values():
            self.assertNotIn('es', c)
            self.assertTrue(c['en']['image'])

    def test_alt_print_for_card_without_image(self):
        dex = g.TcgDex(FakeHttp())
        warnings = []
        rec = g.resolve_card(dex, 'MEE', '13', 'Psychic Energy', 'energy', warnings)
        self.assertEqual(rec['imageFrom'], 'sv03.5-207')
        self.assertTrue(rec['es']['image'].startswith('https://assets.tcgdex.net/es/'))
        self.assertEqual(warnings, [])

    def test_unknown_card_is_reported(self):
        dex = g.TcgDex(FakeHttp())
        warnings = []
        rec = g.resolve_card(dex, 'ZZZ', '1', 'Mystery Card', 'trainer', warnings)
        self.assertNotIn('tcgdex', rec)
        self.assertEqual(rec['en'], {'name': 'Mystery Card'})
        self.assertTrue(warnings and 'ZZZ 1' in warnings[0])


class TextCleanTest(unittest.TestCase):
    def test_html_is_removed_keeping_the_card_language(self):
        s = '<p>Busca <span class="energy-symbol Fire" title="Fuego">Fire</span> y <em>(sin Debilidad)</em>.</p><p>Fin</p>'
        self.assertEqual(g.plain_text(s), 'Busca Fuego y (sin Debilidad).\n\nFin')
        self.assertEqual(g.plain_text('Sin marcas'), 'Sin marcas')
        self.assertIsNone(g.plain_text(None))

    def test_no_html_and_no_rarity_in_the_document(self):
        text = json.dumps(DOC['cards'])
        self.assertNotIn('<span', text)
        self.assertNotIn('<em>', text)
        self.assertNotIn('<p>', text)
        self.assertNotIn('"rarity"', text)

    def test_mixed_language_names_are_reported_not_invented(self):
        self.assertTrue(g.mixed_language('Energía Psychic Telepática', 'Telepathic Psychic Energy'))
        self.assertTrue(g.mixed_language('Energía Water Burbujeante', 'Bubbling Water Energy'))
        self.assertFalse(g.mixed_language('Energía Psíquica Básica', 'Basic Psychic Energy'))
        self.assertFalse(g.mixed_language('Dreepy', 'Dreepy'))

        class H(FakeHttp):
            def json(self, url):
                v = super().json(url)
                if v and '/es/cards/' in url and v.get('id') == 'mee-013':
                    v['name'] = 'Energía Psychic Básica'
                return v
        warnings = []
        rec = g.resolve_card(g.TcgDex(H()), 'MEE', '13', 'x', 'energy', warnings)
        self.assertEqual(rec['es']['name'], 'Energía Psychic Básica')  # se deja como viene
        self.assertTrue(any('palabras inglesas' in w and 'MEE 13' in w for w in warnings))


class RateLimitTest(unittest.TestCase):
    def test_waits_when_the_limit_is_reached(self):
        sleeps = []

        class H(g.Http):
            n = 0

            def request(self, url, method='GET'):
                H.n += 1
                left = max(0, 3 - H.n)
                return 200, {'ratelimit': f'"50-in-5min"; r={left}; t=120'}, b'[]'

        lim = g.Limitless(H(None), sleep=sleeps.append, margin=2)
        lim('tournaments')  # r=2 ≤ margen: la siguiente espera
        self.assertEqual(sleeps, [])
        lim('tournaments')
        self.assertEqual(sleeps, [121])
        lim('tournaments')  # r=1: espera otra vez
        self.assertEqual(sleeps, [121, 121])

    def test_429_retries_after_reset(self):
        sleeps = []
        answers = [(429, {'ratelimit': '"50-in-5min"; r=0; t=30'}, b''), (200, {}, b'[1]')]

        class H(g.Http):
            def request(self, url, method='GET'):
                return answers.pop(0)

        self.assertEqual(g.Limitless(H(None), sleep=sleeps.append)('x'), [1])
        self.assertEqual(sleeps, [31])


class ValidateTest(unittest.TestCase):
    def doc(self):
        return {k: v for k, v in copy.deepcopy(DOC).items() if not k.startswith('_')}

    def test_good_doc(self):
        g.validate(self.doc())

    def test_bad_docs(self):
        d = self.doc()
        d['schemaVersion'] = 9
        with self.assertRaises(g.MetaError):
            g.validate(d)
        d = self.doc()
        d['lists']['L1']['cards'][0][2] += 1
        with self.assertRaises(g.MetaError):
            g.validate(d)
        d = self.doc()
        d['decks'] = []
        with self.assertRaises(g.MetaError):
            g.validate(d)
        d = self.doc()
        d['tournaments'][0]['players'] = 10
        with self.assertRaises(g.MetaError):
            g.validate(d)
        d = self.doc()
        d['tournaments'][0]['winner']['player'] = 'someone'
        with self.assertRaises(g.MetaError):
            g.validate(d)
        d = self.doc()
        del d['cards'][next(iter(d['cards']))]
        with self.assertRaises(g.MetaError):
            g.validate(d)

    def test_write_keeps_last_when_unchanged(self):
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / 'meta.json'
            self.assertTrue(g.write_doc(DOC, out))
            later = {**DOC, 'generatedAt': '2027-01-01T00:00:00Z'}
            self.assertFalse(g.write_doc(later, out))
            self.assertEqual(json.loads(out.read_text())['generatedAt'], DOC['generatedAt'])
            self.assertNotIn('_warnings', json.loads(out.read_text()))
            self.assertTrue(g.write_doc({**DOC, 'decks': DOC['decks'][:-1]}, out))

    def test_commit_message(self):
        self.assertEqual(g.commit_message(DOC), f"TCG meta: Standard, 5 tournaments/{DOC['source']['decks']} decks")


if __name__ == '__main__':
    unittest.main()
