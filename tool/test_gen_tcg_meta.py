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
    def test_printed_number(self):
        # lo que imprime la carta: el total lleva los dígitos del número
        self.assertEqual(g.printed_number('086', 88), '086/088')
        self.assertEqual(g.printed_number('034', '86'), '034/086')
        self.assertEqual(g.printed_number('047', 64), '047/064')
        self.assertEqual(g.printed_number('216', 217), '216/217')
        self.assertEqual(g.printed_number('245', 91), '245/091')   # secreta de un set de menos de 100
        self.assertEqual(g.printed_number('100', 128), '100/128')
        self.assertEqual(g.printed_number('4', 102), '4/102')      # sets antiguos sin ceros
        self.assertEqual(g.printed_number('86', 88), '86/88')
        # promos y sets sin total: solo el número
        self.assertEqual(g.printed_number('044', None), '044')
        self.assertEqual(g.printed_number('044', 0), '044')
        self.assertEqual(g.printed_number('044', ''), '044')
        # promos Black Star: solo el número, aunque TCGdex cuente un total (SVP: 225)
        self.assertEqual(g.printed_number('044', 225, 'SVP Black Star Promos'), '044')
        self.assertEqual(g.printed_number('011', 0, 'MEP Black Star Promos'), '011')
        self.assertEqual(g.printed_number('SWSH001', 307, 'SWSH Black Star Promos'), 'SWSH001')
        self.assertEqual(g.printed_number('034', 86, 'Black Bolt'), '034/086')
        # con letras se deja como lo da TCGdex
        self.assertEqual(g.printed_number('TG05', 30), 'TG05/30')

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
            self.assertEqual(c['energy'], 'basic')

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


def resolve(code, number, section=None, http=None, warnings=None):
    """Una carta real de la fixture (lista `extra`), con los avisos que da."""
    w = [] if warnings is None else warnings
    section = section or ('energy' if code in ('POR', 'CRI', 'PBL', 'ASC', 'WHT', 'MEE') else 'pokemon')
    return g.resolve_card(g.TcgDex(http or FakeHttp()), code, number, 'x', section, w), w


class TextCleanTest(unittest.TestCase):
    def test_html_is_removed_and_types_become_symbols(self):
        s = '<p>Busca <span class="energy-symbol Fire" title="Fuego">Fire</span> y <em>(sin Debilidad)</em>.</p><p>Fin</p>'
        self.assertEqual(g.plain_text(s), 'Busca {R} y (sin Debilidad).\n\nFin')
        self.assertEqual(g.plain_text('<span class="energy-symbol Lightning" title="Rayo">Lightning</span>'), '{L}')
        self.assertEqual(g.plain_text('Sin marcas'), 'Sin marcas')
        self.assertIsNone(g.plain_text(None))

    def test_english_type_words_in_spanish_become_symbols(self):
        sy = lambda t: g.symbolize(t, 'es')  # noqa: E731
        self.assertEqual(sy('a tus Pokémon Dragon de la manera'), 'a tus Pokémon {N} de la manera')
        self.assertEqual(sy('Megaevolución Colorless en juego'), 'Megaevolución {C} en juego')
        self.assertEqual(sy('el ataque Triple Escarcha por Colorless.'), 'el ataque Triple Escarcha por {C}.')
        self.assertEqual(sy('Energía Fire y cada Energía Lightning'), 'Energía {R} y cada Energía {L}')
        # El español correcto no se toca, ni el inglés se convierte en otra cosa.
        self.assertEqual(sy('Pokémon Dragón con Energía Psíquica'), 'Pokémon Dragón con Energía Psíquica')
        # En inglés solo cuando la palabra califica a un Pokémon o una Energía; «Metal Saucer» es una carta.
        self.assertEqual(g.symbolize('Your Dragon Pokémon', 'en'), 'Your {N} Pokémon')
        self.assertEqual(g.symbolize('any Colorless Mega Evolution Pokémon ex in play', 'en'), 'any {C} Mega Evolution Pokémon ex in play')
        self.assertEqual(g.symbolize('Attach a Metal Saucer. Fire Blast does 10.', 'en'), 'Attach a Metal Saucer. Fire Blast does 10.')

    def test_energy_names_use_the_official_type_word(self):
        for bad, good in (('Energía Grass Creciente', 'Energía Planta Creciente'),
                          ('Energía Fighting Rocosa', 'Energía Lucha Rocosa'),
                          ('Energía Psychic Telepática', 'Energía Psíquica Telepática'),
                          ('Energía Water Burbujeante', 'Energía Agua Burbujeante'),
                          ('Energía Metal Magnética', 'Energía Metálica Magnética'),
                          ('Energía Darkness Sombría', 'Energía Oscura Sombría'),
                          ('Energía Lightning Voltaica', 'Energía Rayo Voltaica'),
                          ('Energía Fire Ardiente', 'Energía Fuego Ardiente')):
            self.assertEqual(g.fix_energy_name(bad), (good, True))
        self.assertEqual(g.fix_energy_name('Energía Prisma'), ('Energía Prisma', False))
        self.assertEqual(g.fix_energy_name('Energía Psíquica Básica'), ('Energía Psíquica Básica', False))

    def test_real_cards_with_mixed_names_are_fixed(self):
        want = {('POR', '86'): 'Energía Planta Creciente', ('POR', '87'): 'Energía Lucha Rocosa',
                ('POR', '88'): 'Energía Psíquica Telepática', ('CRI', '84'): 'Energía Agua Burbujeante',
                ('CRI', '85'): 'Energía Metálica Magnética', ('PBL', '83'): 'Energía Oscura Sombría',
                ('PBL', '84'): 'Energía Rayo Voltaica'}
        for (code, num), name in want.items():
            rec, w = resolve(code, num)
            self.assertEqual(rec['es']['name'], name)
            self.assertEqual(w, [], (code, num))

    def test_real_cards_with_english_types_in_the_text(self):
        rec, w = resolve('DLR', '75')
        self.assertIn('a tus Pokémon {N} de la manera', rec['es']['abilities'][0]['effect'])
        rec, w = resolve('DLR', '88')
        self.assertIn('Megaevolución {C} en juego', rec['es']['abilities'][0]['effect'])
        self.assertIn('any {C} Mega Evolution Pokémon ex in play', rec['en']['abilities'][0]['effect'])
        rec, w = resolve('DLR', '75')
        self.assertIn('to your {N} Pokémon in any way', rec['en']['abilities'][0]['effect'])
        rec, w = resolve('SFA', '47')
        self.assertIn('por {C}.', rec['es']['abilities'][0]['effect'])
        rec, w = resolve('DLR', '84')
        self.assertIn('Energía {R} y cada Energía {L}', rec['es']['attacks'][0]['effect'])
        self.assertEqual(rec['en']['attacks'][0]['cost'], ['R', 'L', 'C'])

    def test_a_leftover_is_reported_when_it_cannot_be_resolved(self):
        class H(FakeHttp):
            def json(self, url):
                v = super().json(url)
                if v and '/es/cards/' in url and v.get('id') == 'me06-075':
                    v['abilities'][0]['effect'] += ' Attach it to the Pokémon.'
                return v
        rec, w = resolve('DLR', '75', http=H())
        self.assertTrue(any('sin resolver' in x and 'DLR 75' in x for x in w), w)

    def test_no_html_no_rarity_no_type_words_in_the_document(self):
        text = json.dumps(DOC['cards'])
        for bad in ('<span', '<em>', '<p>', '"rarity"', '"energyType"', '"_stage"'):
            self.assertNotIn(bad, text)
        for k, c in DOC['cards'].items():
            if 'es' in c:
                self.assertEqual(g.spanish_leftovers(c['es']), [], k)


class SymbolsTest(unittest.TestCase):
    def test_types_costs_weakness_are_codes_equal_in_both_languages(self):
        for code, num in FIX['extra']:
            rec, w = resolve(code, num)
            for lang in ('en', 'es'):
                c = rec[lang]
                for t in c.get('types', []):
                    self.assertIn(t, g.CODES)
                for a in c.get('attacks', []):
                    for t in a['cost']:
                        self.assertIn(t, g.CODES)
                for key in ('weakness', 'resistance'):
                    for x in c.get(key, []):
                        self.assertIn(x['type'], g.CODES)
            self.assertEqual(rec['en'].get('types'), rec['es'].get('types'))
            self.assertEqual([a['cost'] for a in rec['en'].get('attacks', [])],
                             [a['cost'] for a in rec['es'].get('attacks', [])])

    def test_known_values(self):
        rec, _ = resolve('SFA', '47')
        self.assertEqual(rec['en']['attacks'][0]['cost'], ['W', 'W', 'M', 'M', 'C'])
        self.assertEqual(rec['en']['types'], ['N'])
        rec, _ = resolve('DLR', '88')
        self.assertEqual(rec['en']['weakness'], [{'type': 'L', 'value': '×2'}])
        self.assertEqual(rec['es']['resistance'], [{'type': 'F', 'value': '-30'}])

    def test_disagreeing_spanish_costs_use_the_english_ones(self):
        class H(FakeHttp):
            def json(self, url):
                v = super().json(url)
                if v and '/es/cards/' in url and v.get('id') == 'sv06.5-047':
                    v['attacks'][0]['cost'] = ['Agua', 'Fuego']
                return v
        rec, w = resolve('SFA', '47', http=H())
        self.assertEqual(rec['es']['attacks'][0]['cost'], ['W', 'W', 'M', 'M', 'C'])
        self.assertTrue(any('coste' in x for x in w), w)


class EnergyKindTest(unittest.TestCase):
    def test_only_real_basic_energy_is_basic(self):
        for code, num in (('POR', '86'), ('POR', '87'), ('POR', '88'), ('CRI', '84'), ('CRI', '85'),
                          ('PBL', '83'), ('PBL', '84'), ('ASC', '216'), ('WHT', '86')):
            rec, _ = resolve(code, num)
            self.assertEqual(rec['energy'], 'special', (code, num))
        for num in ('9', '13'):
            rec, _ = resolve('MEE', num)
            self.assertEqual(rec['energy'], 'basic')
        self.assertTrue(all(c['energy'] in ('basic', 'special') for c in DOC['cards'].values() if c['category'] == 'energy'))


class StageTest(unittest.TestCase):
    def test_wrong_stage_is_corrected_with_the_confirmed_card(self):
        for (code, num), (stage, pre_en, pre_es) in {
                ('DLR', '88'): ('stage2', 'Fletchinder', 'Fletchinder'),
                ('DLR', '11'): ('stage1', 'Wimpod', 'Wimpod'),
                ('DLR', '69'): ('stage1', 'Inkay', 'Inkay'),
                ('30C', '90'): ('stage2', 'Haunter', 'Haunter')}.items():
            rec, w = resolve(code, num)
            self.assertEqual(rec['stage'], stage, (code, num))
            self.assertEqual((rec['en']['evolveFrom'], rec['es']['evolveFrom']), (pre_en, pre_es))
            self.assertEqual(w, [])
            self.assertNotIn('stage', rec['en'])

    def test_missing_evolves_from_comes_from_the_evolution_line(self):
        for code, num, stage, pre in (('DLR', '75', 'stage2', 'Hakamo-o'), ('30C', '96', 'stage1', 'Zorua'),
                                      ('DLR', '5', 'stage1', 'Cacnea')):
            rec, w = resolve(code, num)
            self.assertEqual((rec['stage'], rec['en']['evolveFrom'], rec['es']['evolveFrom']), (stage, pre, pre))
            self.assertEqual(w, [])

    def test_the_tcg_can_skip_the_baby_or_have_basic_exceptions(self):
        # Roselia es Básico en el JCC (Budew es bebé), Roserade es Fase 1.
        rec, w = resolve('DRI', '7')
        self.assertEqual(rec['stage'], 'basic')
        rec, w = resolve('DRI', '8')
        self.assertEqual((rec['stage'], rec['es']['evolveFrom'], w), ('stage1', 'Roselia de Cintia', []))
        rec, w = resolve('JTG', '117')  # Snorlax de Paul: Básico (sin Munchlax)
        self.assertEqual((rec['stage'], w), ('basic', []))
        rec, w = resolve('SSP', '57')   # Pikachu ex: Básico (sin Pichu)
        self.assertEqual((rec['stage'], w), ('basic', []))
        rec, w = resolve('PRE', '54')   # Bloodmoon Ursaluna: Básico confirmado en la carta
        self.assertEqual((rec['stage'], w), ('basic', []))
        rec, w = resolve('DRI', '127')  # «Team Rocket's Murkrow»: la especie sale sin el prefijo
        self.assertEqual((rec['stage'], w), ('basic', []))
        rec, w = resolve('SCR', '118')  # «Fan Rotom»: forma de Rotom
        self.assertEqual((rec['stage'], w), ('basic', []))

    def test_unconfirmed_conflicts_are_hidden_and_reported(self):
        saved = g.load_fixes
        g.load_fixes = lambda: {}
        try:
            rec, w = resolve('DLR', '88')
        finally:
            g.load_fixes = saved
        self.assertNotIn('stage', rec)
        self.assertNotIn('evolveFrom', rec['en'])
        self.assertNotIn('evolveFrom', rec['es'])
        self.assertTrue(any('sin confirmar' in x and 'Talonflame' in x for x in w), w)

    def test_english_and_spanish_must_agree(self):
        class H(FakeHttp):
            def json(self, url):
                v = super().json(url)
                if v and '/es/cards/' in url and v.get('id') == 'me06-075':
                    v['stage'] = 'Fase 1'
                return v
        saved = g.load_fixes
        g.load_fixes = lambda: {}
        try:
            rec, w = resolve('DLR', '75', http=H())
        finally:
            g.load_fixes = saved
        self.assertNotIn('stage', rec)
        self.assertTrue(any('sin confirmar' in x for x in w), w)

    def test_unknown_species_is_unverified_but_kept(self):
        class H(FakeHttp):
            def json(self, url):
                return None if 'pokeapi.co' in url else super().json(url)
        rec, w = resolve('DLR', '75', http=H())
        self.assertEqual(rec['stage'], 'stage2')
        self.assertTrue(any('sin verificar' in x for x in w), w)

    def test_every_card_of_the_document_has_a_coherent_stage(self):
        for k, c in DOC['cards'].items():
            if c['category'] != 'pokemon':
                continue
            if 'stage' in c:
                has = bool(c['en'].get('evolveFrom'))
                self.assertEqual(c['stage'] != 'basic', has, k)
            else:
                self.assertNotIn('evolveFrom', c['en'], k)


class ValidateCardsTest(unittest.TestCase):
    """`validate` rechaza un documento con símbolos sin dibujo, restos en inglés,
    energías mal clasificadas o fases incoherentes."""

    def doc_with(self, mutate):
        doc = copy.deepcopy({k: v for k, v in DOC.items() if not k.startswith('_')})
        extra, _ = resolve('DLR', '88')
        doc['cards']['DLR 88'] = extra
        key = next(k for k, c in doc['cards'].items() if c['category'] == 'pokemon' and c.get('es'))
        mutate(doc, doc['cards'][key])
        return doc

    def fails(self, mutate, text):
        with self.assertRaises(g.MetaError) as cm:
            g.validate(self.doc_with(mutate))
        self.assertIn(text, str(cm.exception))

    def test_the_real_document_passes(self):
        g.validate({k: v for k, v in DOC.items() if not k.startswith('_')})

    def test_printed_number_has_the_digits_of_the_card(self):
        self.fails(lambda d, c: c.__setitem__('number', '086/88'), 'dígitos de la carta impresa')
        g.validate(self.doc_with(lambda d, c: c.__setitem__('number', '086/088')))
        g.validate(self.doc_with(lambda d, c: c.__setitem__('number', '4/102')))   # sets antiguos
        g.validate(self.doc_with(lambda d, c: c.__setitem__('number', '044')))     # promo sin total

    def test_unknown_symbol_code(self):
        self.fails(lambda d, c: c['es'].__setitem__('effect', 'Hace daño por {Z}.'), 'sin dibujo')
        self.fails(lambda d, c: c['en'].__setitem__('types', ['Y']), 'sin símbolo')
        self.fails(lambda d, c: c['en'].__setitem__('weakness', [{'type': 'Fire', 'value': '×2'}]), 'sin símbolo')

    def test_english_leftovers_html_and_old_fields(self):
        self.fails(lambda d, c: c['es'].__setitem__('effect', 'Un Pokémon Dragon.'), 'palabras inglesas')
        self.fails(lambda d, c: c['es'].__setitem__('effect', '<p>Hola</p>'), 'HTML')
        self.fails(lambda d, c: c['es'].__setitem__('stage', 'Básico'), 'campos antiguos')
        self.fails(lambda d, c: c['en'].__setitem__('energyType', 'Normal'), 'campos antiguos')

    def test_energy_kind_must_match_the_card(self):
        def special_as_basic(d, c):
            d['cards']['POR 86'] = resolve('POR', '86')[0]
            d['cards']['POR 86']['energy'] = 'basic'
        self.fails(special_as_basic, 'energía')

        def basic_as_special(d, c):
            d['cards']['MEE 9'] = resolve('MEE', '9')[0]
            d['cards']['MEE 9']['energy'] = 'special'
        self.fails(basic_as_special, 'energía')

    def test_stage_must_match_evolves_from(self):
        self.fails(lambda d, c: d['cards']['DLR 88'].pop('stage'), '«Evoluciona de» sin ser evolución')
        self.fails(lambda d, c: d['cards']['DLR 88'].__setitem__('stage', 'basic'), '«Evoluciona de» sin ser evolución')

        def no_from(d, c):
            d['cards']['DLR 88']['en'].pop('evolveFrom')
            d['cards']['DLR 88']['es'].pop('evolveFrom')
        self.fails(no_from, 'sin «Evoluciona de»')


class HttpCacheTest(unittest.TestCase):
    def test_a_corrupt_cache_file_is_refetched_and_writes_are_atomic(self):
        with tempfile.TemporaryDirectory() as tmp:
            h = g.Http(tmp)
            calls = []
            h.request = lambda url, method='GET': (calls.append(url) or (200, {}, b'{"a": 1}'))
            self.assertEqual(h.json('https://x/y'), {'a': 1})
            self.assertEqual(h.json('https://x/y'), {'a': 1})
            self.assertEqual(len(calls), 1)  # la segunda sale del disco
            h._path('https://x/y', 'GET').write_text('{"a": ')  # archivo a medias
            self.assertEqual(h.json('https://x/y'), {'a': 1})
            self.assertEqual(len(calls), 2)
            self.assertEqual([p.name for p in Path(tmp).glob('*.tmp')], [])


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
