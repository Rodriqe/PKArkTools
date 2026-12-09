#!/usr/bin/env node
// Contraste opcional con @smogon/calc (modo Champions, generación 0): lee un
// JSON de casos de damage_ref.js (con las tiradas del simulador de Showdown) y
// compara las 16 tiradas que da la calculadora oficial de Smogon con las del
// simulador. Sirve para ver dónde difieren Showdown y su calculadora; no se
// ejecuta en CI (necesita npm).
//
//   mkdir -p .scratch/calc && (cd .scratch/calc && npm init -y && npm install --ignore-scripts @smogon/calc@0.12.0)
//   node tool/showdown_ref/calc_ref.js .scratch/sd/ps packages/pkcore/test/data/champions_damage_items_ref.json
'use strict';
const fs = require('fs');
const path = require('path');
const ps = path.resolve(process.argv[2] || '.scratch/sd/ps');
const file = process.argv[3] || 'packages/pkcore/test/data/champions_damage_items_ref.json';
const calc = require(path.resolve('.scratch/calc/node_modules/@smogon/calc'));
const { Dex } = require(path.join(ps, 'dist/sim'));
const dex = Dex.mod('champions');
const gen = calc.Generations.get(0);
const STATS = ['hp', 'atk', 'def', 'spa', 'spd', 'spe'];
const WEATHER = { sun: 'Sun', rain: 'Rain', sand: 'Sand', snow: 'Snow' };
const TERRAIN = { electric: 'Electric', grassy: 'Grassy', psychic: 'Psychic', misty: 'Misty' };

function mon(sd) {
  const sp = dex.species.get(sd.mega || sd.species);
  const maxhp = sp.baseStats.hp + sd.sp[0] + 75;
  return new calc.Pokemon(gen, sp.name, {
    nature: sd.nature, evs: Object.fromEntries(STATS.map((k, i) => [k, sd.sp[i]])),
    ability: sd.mega ? Object.values(sp.abilities)[0] : dex.abilities.get(sd.ability).name,
    item: sd.item ? dex.items.get(sd.item).name : undefined, boosts: sd.boosts, status: sd.status || undefined,
    curHP: sd.hpPercent >= 100 ? undefined : Math.max(1, Math.floor(maxhp * sd.hpPercent / 100)),
  });
}

const ref = JSON.parse(fs.readFileSync(file, 'utf8'));
let ok = 0, bad = 0, err = 0;
const byItem = {};
for (const c of ref.cases) {
  if (c.expected.immune) continue;
  let rolls;
  try {
    const f = c.field;
    const field = new calc.Field({
      gameType: f.doubles ? 'Doubles' : 'Singles', weather: WEATHER[f.weather], terrain: TERRAIN[f.terrain],
      attackerSide: { isHelpingHand: !!f.helpingHand },
      defenderSide: { isReflect: !!f.reflect, isLightScreen: !!f.lightScreen, isAuroraVeil: !!f.auroraVeil },
    });
    const m = dex.moves.get(c.move);
    const r = calc.calculate(gen, mon(c.attacker), mon(c.defender), new calc.Move(gen, m.name, { isCrit: !!f.crit }), field);
    rolls = Array.isArray(r.damage) ? (Array.isArray(r.damage[0]) ? r.damage[0] : r.damage) : [r.damage];
  } catch (e) { rolls = ['error: ' + e.message]; }
  // La calculadora no conoce alguna especie/movimiento del caso: no cuenta como diferencia.
  if (String(rolls[0]).startsWith('error')) { err++; continue; }
  const same = rolls.join(',') === c.expected.rolls.join(',');
  same ? ok++ : bad++;
  const key = c.item || '(aleatorio)';
  byItem[key] = byItem[key] || { ok: 0, bad: 0, ex: null };
  byItem[key][same ? 'ok' : 'bad']++;
  if (!same && !byItem[key].ex) byItem[key].ex = `${c.attacker.species}(${c.attacker.item}) ${c.move} → ${c.defender.species}(${c.defender.item}) ${JSON.stringify(c.field)}\n     showdown ${c.expected.rolls}\n     calc     ${rolls}`;
}
console.log(`@smogon/calc vs simulador: ${ok} iguales, ${bad} distintos, ${err} que la calculadora no sabe calcular`);
for (const [k, v] of Object.entries(byItem)) if (v.bad) console.log(`- ${k}: ${v.bad} distintos de ${v.ok + v.bad}\n   ${v.ex}`);
