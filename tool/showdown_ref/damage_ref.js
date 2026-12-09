#!/usr/bin/env node
// Casos de referencia de la calculadora de daño de Champions: el simulador de
// Pokémon Showdown (mod champions) monta un combate real con cada caso y
// calcula las 16 tiradas del primer golpe (y del segundo con Parental Bond).
//
//   node tool/showdown_ref/damage_ref.js .scratch/sd/ps [n] > packages/pkcore/test/data/champions_damage_ref.json
//   node tool/showdown_ref/damage_ref.js .scratch/sd/ps items [casos por objeto] > packages/pkcore/test/data/champions_damage_items_ref.json
//
// El modo `items` genera, para cada objeto del pool de Champions que cambia el
// daño de un golpe, casos con el objeto en el atacante y en el defensor, con un
// movimiento físico y uno especial (y la clasificación de los 178 objetos).
//
// Casos: unos fijos que buscan los bordes (inmunidades, críticos, ataques a
// varios objetivos, bayas, Multiscale, Parental Bond, Mega Sol…) y el resto
// al azar (semilla fija) entre las especies permitidas en la regulación
// vigente, con sus habilidades, objetos y movimientos de Champions.
'use strict';
const fs = require('fs');
const path = require('path');
const ps = path.resolve(process.argv[2] || '.scratch/sd/ps');
const ITEMS_MODE = process.argv[3] === 'items';
const PER_ITEM = Number(process.argv[4] || 3); // casos por objeto, lado y categoría (en el lado natural del objeto)
const N = ITEMS_MODE ? 0 : Number(process.argv[3] || 260);
const { Dex, Battle, PRNG } = require(path.join(ps, 'dist/sim'));
const dex = Dex.mod('champions');
const prng = new PRNG([7, 7, 7, 7]);
const STATS = ['hp', 'atk', 'def', 'spa', 'spd', 'spe'];
const tr = (n, b) => b ? (n >>> 0) % (2 ** b) : n >>> 0;

const champ = JSON.parse(fs.readFileSync(path.join(__dirname, '../../data/champions/champions.json'), 'utf8'));
const allowed = champ.allowed.map(id => dex.species.get(id)).filter(s => s.exists);
const megas = champ.megas.map(id => dex.species.get(id)).filter(s => s.exists);

// Lo que modela la calculadora (packages/pkcore/lib/src/tools/champions_damage.dart).
const unsupportedAbilities = new Set(('analytic supremeoverlord stakeout unaware friendguard cloudnine airlock heavymetal ' +
  'lightmetal flowergift powerspot battery steelyspirit aurabreak fairyaura darkaura ' +
  'neutralizinggas gorillatactics libero protean stancechange disguise iceface merciless rivalry toxicboost flareboost ' +
  'defeatist plus minus unseenfist piercingdrill sturdy contrary simple trace imposter').split(' '));
const unsupportedMoves = new Set(('assurance avalanche beatup comeuppance counter endeavor expandingforce ficklebeam ' +
  'finalgambit fissure guillotine hardpress horndrill infernalparade lashout lastrespects metalburst mirrorcoat ' +
  'mistyexplosion payback ragefist ragingbull risingvoltage round sheercold spitup stompingtantrum superfang ' +
  'temperflare terrainpulse tripleaxel watershuriken aurawheel gravapple barbbarrage fling beakblast focuspunch ' +
  'shellsidearm pollenpuff struggle futuresight doomdesire').split(' '));
const items = ('silverpowder blackglasses dragonfang magnet fairyfeather blackbelt charcoal sharpbeak spelltag miracleseed ' +
  'softsand nevermeltice silkscarf poisonbarb twistedspoon hardstone metalcoat mysticwater tangaberry colburberry ' +
  'habanberry wacanberry roseliberry chopleberry occaberry cobaberry kasibberry rindoberry shucaberry yacheberry ' +
  'kebiaberry payapaberry chartiberry babiriberry passhoberry chilanberry lifeorb expertbelt muscleband wiseglasses ' +
  'choicescarf airballoon leftovers choiceband choicespecs electricseed grassyseed psychicseed mistyseed normalgem ' +
  'ironball assaultvest').split(' ');

function learnset(s) {
  const base = s.isMega ? dex.species.get(s.baseSpecies) : s;
  const l = dex.species.getLearnsetData(base.id);
  return l && l.learnset ? Object.keys(l.learnset) : [];
}
function damagingMoves(s) {
  return learnset(s).map(id => dex.moves.get(id)).filter(m => m.exists && !m.isNonstandard &&
    m.category !== 'Status' && !unsupportedMoves.has(m.id) && !m.ohko).map(m => m.id);
}
const pick = a => a[prng.random(a.length)];
function randomSp() {
  const sp = [0, 0, 0, 0, 0, 0];
  let left = prng.random(67);
  while (left > 0) { const i = prng.random(6); if (sp[i] < 32) { sp[i]++; left--; } }
  return sp;
}

// Un lado del combate en el formato de ChampionsSide.toJson (Dart).
function side(s, opts = {}) {
  const isMega = !!s.isMega;
  const base = isMega ? dex.species.get(s.baseSpecies) : s;
  let abilities = Object.values(base.abilities).map(a => dex.abilities.get(a).id);
  abilities = abilities.filter(a => !unsupportedAbilities.has(a));
  return {
    species: base.id,
    ...(isMega ? { mega: s.id } : {}),
    nature: opts.nature || pick(dex.natures.all()).name,
    sp: opts.sp || randomSp(),
    ability: opts.ability ?? (abilities.length ? pick(abilities) : ''),
    item: isMega ? dex.items.get(s.requiredItem).id : (opts.item ?? (prng.random(3) ? pick(items) : '')),
    moves: [],
    boosts: opts.boosts || {},
    status: opts.status || '',
    hpPercent: opts.hpPercent || 100,
    ...(opts.boosterEnergy ? { boosterEnergy: true } : {}),
    ...(opts.slowStart === false ? { slowStart: false } : {}),
  };
}

function showdownSet(sd) {
  const sp = dex.species.get(sd.mega || sd.species);
  const ability = sd.mega ? Object.values(sp.abilities)[0] : sd.ability;
  return {
    species: sp.name, ability, item: sd.item, nature: sd.nature, level: 50, moves: ['protect'],
    evs: Object.fromEntries(STATS.map((k, i) => [k, sd.sp[i]])), ivs: Object.fromEntries(STATS.map(k => [k, 31])),
  };
}

const weathers = { none: '', sun: 'sunnyday', rain: 'raindance', sand: 'sandstorm', snow: 'snowscape' };
const terrains = { none: '', electric: 'electricterrain', grassy: 'grassyterrain', psychic: 'psychicterrain', misty: 'mistyterrain' };

/** Monta el combate del caso y devuelve [battle, atacante, defensor]. */
function setup(c) {
  const b = new Battle({ formatid: c.field.doubles ? 'gen9championsvgc2026regmc' : 'gen9championsbssregmc', seed: [1, 2, 3, 4] });
  // En dobles, un compañero neutro (Snorlax con Inmunidad: sin efectos sobre el daño).
  const filler = { species: 'Snorlax', ability: 'Immunity', item: '', nature: 'Hardy', level: 50, moves: ['protect'] };
  const team = sd => c.field.doubles ? [showdownSet(sd), filler] : [showdownSet(sd)];
  b.setPlayer('p1', { team: team(c.attacker) });
  b.setPlayer('p2', { team: team(c.defender) });
  b.makeChoices(c.field.doubles ? 'team 12' : 'team 1', c.field.doubles ? 'team 12' : 'team 1');
  const a = b.p1.active[0], d = b.p2.active[0];
  b.field.clearWeather();
  b.field.clearTerrain();
  // Una habilidad de terreno de la entrada (Electrogénesis…) puede haber gastado la semilla: se devuelve el objeto
  // antes de poner el terreno del caso.
  for (const [p, sd] of [[a, c.attacker], [d, c.defender]]) if (p.item !== dex.items.get(sd.item).id) p.setItem(sd.item);
  for (const sc of Object.keys(b.p2.sideConditions)) b.p2.removeSideCondition(sc);
  if (c.field.reflect) b.p2.addSideCondition('reflect', d);
  if (c.field.lightScreen) b.p2.addSideCondition('lightscreen', d);
  if (c.field.auroraVeil) b.p2.addSideCondition('auroraveil', d);
  for (const [p, sd] of [[a, c.attacker], [d, c.defender]]) {
    p.clearBoosts();
    for (const [k, v] of Object.entries(sd.boosts)) p.boosts[k] = v;
    // Estado puesto a mano (p. ej. quemado de antes de que hubiera Campo de Niebla).
    p.clearStatus();
    if (sd.status) { p.status = sd.status; p.statusState = b.initEffectState({ id: sd.status, target: p }); }
    p.hp = sd.hpPercent >= 100 ? p.maxhp : Math.max(1, Math.min(p.maxhp, Math.floor(p.maxhp * sd.hpPercent / 100)));
    for (const v of Object.keys(p.volatiles)) p.removeVolatile(v);
  }
  if (c.field.helpingHand) a.addVolatile('helpinghand', a);
  if (c.field.attackerTailwind) b.p1.addSideCondition('tailwind', a);
  if (c.field.defenderTailwind) b.p2.addSideCondition('tailwind', d);
  // Inicio Lento: la cuenta atrás de 5 turnos empieza al entrar; el caso puede darlo por terminado.
  for (const [p, sd] of [[a, c.attacker], [d, c.defender]]) if (sd.slowStart === false) delete p.abilityState.counter;
  // El clima y el terreno van después de los cambios de estadística: las semillas (onTerrainChange) se gastan y suben
  // +1 encima de ellos, y Paleosíntesis / Carga Cuark eligen su estadística con los cambios del caso.
  if (weathers[c.field.weather]) b.field.setWeather(weathers[c.field.weather], a);
  if (terrains[c.field.terrain]) b.field.setTerrain(terrains[c.field.terrain], a);
  // Energía Potenciadora: activa Paleosíntesis / Carga Cuark sin Sol ni Campo Eléctrico.
  for (const [p, sd] of [[a, c.attacker], [d, c.defender]]) {
    const id = p.ability;
    if (sd.boosterEnergy && ['protosynthesis', 'quarkdrive'].includes(id)) p.addVolatile(id, p, dex.items.get('boosterenergy'));
  }
  for (const p of b.getAllActive()) p.updateSpeed();
  return [b, a, d];
}

function activeMove(b, a, d, c, hit) {
  let move = b.dex.getActiveMove(c.move);
  b.activeMove = move; b.activePokemon = a; b.activeTarget = d;
  b.singleEvent('ModifyType', move, null, a, d, move, move);
  b.singleEvent('ModifyMove', move, null, a, d, move, move);
  move = b.runEvent('ModifyType', a, d, move, move);
  move = b.runEvent('ModifyMove', a, d, move, move);
  b.activeMove = move;
  if (c.field.crit) move.willCrit = true;
  else if (!move.willCrit) move.willCrit = false;
  move.spreadHit = c.field.doubles && c.field.spread && ['allAdjacentFoes', 'allAdjacent'].includes(move.target);
  if (hit) { move.multihitType = 'parentalbond'; move.hit = hit; }
  // Gema Normal: se gasta antes de calcular el daño y deja el volátil `gem` (+30 %).
  b.runEvent('TryPrimaryHit', d, a, move);
  return move;
}

function battleAbility(sd) {
  return sd.mega ? dex.abilities.get(Object.values(dex.species.get(sd.mega).abilities)[0]).id : sd.ability;
}

function evaluate(c) {
  if ([c.attacker, c.defender].some(sd => unsupportedAbilities.has(battleAbility(sd)))) return { tie: true };
  // Inmunidades (TryHit: habilidades, campo psíquico; y tipos en getDamage).
  {
    const [b, a, d] = setup(c);
    if (a.speed === d.speed) return { tie: true };
    const move = activeMove(b, a, d, c);
    const ok = b.runEvent('TryHit', d, a, move);
    if (!ok) return { immune: true };
    if (!d.runImmunity(move)) return { immune: true };
  }
  const parental = c.attacker.ability === 'parentalbond' || (c.attacker.mega && dex.species.get(c.attacker.mega).abilities[0] === 'Parental Bond');
  const out = { immune: false, rolls: [] };
  const hits = parental && !dex.moves.get(c.move).multihit ? [1, 2] : [0];
  for (const hit of hits) {
    const rolls = [];
    for (let r = 15; r >= 0; r--) {
      const [b, a, d] = setup(c);
      const move = activeMove(b, a, d, c, hit || undefined);
      if (move.spreadHit && hit) { move.multihitType = undefined; }
      if (hit === 2) {
        // Segundo golpe: sin la baya ni Multiscale (el primero ya golpeó).
        if (d.item && d.getItem().isBerry) d.setItem('');
        if (d.hp === d.maxhp) d.hp = d.maxhp - 1;
      }
      b.randomizer = bd => tr(tr(bd * (100 - r)) / 100);
      const dmg = b.actions.getDamage(a, d, move, true);
      if (dmg === false || dmg === null || dmg === undefined) return { immune: true };
      rolls.push(dmg);
    }
    if (hit === 2 && !c.field.spread) out.hit2 = rolls; else if (hit !== 2) out.rolls = rolls;
  }
  return out;
}

function randomCase() {
  const doubles = prng.random(10) < 7;
  const aS = prng.random(5) === 0 && megas.length ? pick(megas) : pick(allowed);
  const dS = prng.random(6) === 0 && megas.length ? pick(megas) : pick(allowed);
  const moves = damagingMoves(aS);
  if (!moves.length) return null;
  const st = prng.random(10);
  return {
    attacker: side(aS, {
      boosts: prng.random(4) === 0 ? { [pick(['atk', 'spa'])]: prng.random(5) - 2 } : {},
      status: st === 0 ? 'brn' : st === 1 ? 'par' : '',
      hpPercent: prng.random(6) === 0 ? pick([20, 33, 50]) : 100,
    }),
    defender: side(dS, {
      boosts: prng.random(4) === 0 ? { [pick(['def', 'spd'])]: prng.random(5) - 2 } : {},
      status: prng.random(10) === 0 ? pick(['psn', 'brn']) : '',
      hpPercent: prng.random(8) === 0 ? 60 : 100,
    }),
    move: pick(moves),
    field: {
      doubles,
      weather: prng.random(3) === 0 ? pick(['sun', 'rain', 'sand', 'snow']) : 'none',
      terrain: prng.random(4) === 0 ? pick(['electric', 'grassy', 'psychic', 'misty']) : 'none',
      reflect: prng.random(6) === 0,
      lightScreen: prng.random(6) === 0,
      auroraVeil: prng.random(10) === 0,
      helpingHand: doubles && prng.random(6) === 0,
      attackerTailwind: prng.random(12) === 0,
      defenderTailwind: prng.random(12) === 0,
      crit: prng.random(7) === 0,
      spread: prng.random(5) !== 0,
    },
  };
}

// Casos fijos de bordes.
const S = id => dex.species.get(id);
const F = (o = {}) => ({ doubles: true, weather: 'none', terrain: 'none', reflect: false, lightScreen: false,
  auroraVeil: false, helpingHand: false, attackerTailwind: false, defenderTailwind: false, crit: false,
  spread: true, ...o });
const fixed = [];
function edge(a, aOpts, dS, dOpts, move, field) {
  const legal = s => s.exists && s.tier !== 'Illegal' && !s.isNonstandard;
  if (!legal(a) || !legal(dS)) { process.stderr.write(`caso fijo omitido: ${a.id} → ${dS.id}\n`); return; }
  fixed.push({ attacker: side(a, aOpts), defender: side(dS, dOpts), move, field: F(field) });
}
edge(S('garchomp'), { ability: 'roughskin', item: 'lifeorb', nature: 'Jolly', sp: [2, 32, 0, 0, 0, 32] }, S('incineroar'), { ability: 'intimidate', item: '', nature: 'Careful', sp: [32, 0, 0, 0, 32, 2] }, 'earthquake', {});
edge(S('garchomp'), { ability: 'roughskin', item: '', nature: 'Adamant' }, S('corviknight'), { ability: 'pressure', item: '' }, 'earthquake', {});
edge(S('garchomp'), { ability: 'roughskin', item: '' }, S('rotomwash'), { ability: 'levitate', item: '' }, 'earthquake', {});
edge(S('garchomp'), { ability: 'roughskin', item: '' }, S('excadrill'), { ability: 'sandrush', item: 'airballoon' }, 'earthquake', {});
edge(S('kingambit'), { ability: 'defiant', item: '' }, S('gengar'), { ability: 'cursedbody', item: '' }, 'bodyslam', {});
edge(S('pikachu'), { ability: 'static', item: 'lightball' }, S('garchomp'), { ability: 'roughskin', item: '' }, 'thunderbolt', {});
edge(S('garchomp'), { ability: 'roughskin', item: '' }, S('rotomwash'), { ability: 'levitate', item: '' }, 'dragonclaw', { auroraVeil: true }); edge(S('rotomwash'), { ability: 'levitate', item: '' }, S('gyarados'), { ability: 'intimidate', item: '' }, 'thunderbolt', {});
edge(S('charizard'), { ability: 'blaze', item: 'charcoal', hpPercent: 20 }, S('venusaur'), { ability: 'chlorophyll', item: 'occaberry' }, 'flamethrower', { weather: 'sun' });
edge(S('incineroar'), { ability: 'intimidate', item: '' }, S('dragonite'), { ability: 'multiscale', item: '' }, 'flareblitz', { crit: true });
edge(S('dragonite'), { ability: 'innerfocus', item: '' }, S('dragonite'), { ability: 'multiscale', item: 'yacheberry' }, 'icepunch', {});
edge(S('kangaskhanmega'), {}, S('incineroar'), { ability: 'intimidate', item: '' }, 'doubleedge', { doubles: false });
edge(S('meganiummega'), {}, S('incineroar'), { ability: 'intimidate', item: '' }, 'weatherball', { weather: 'rain' });
edge(S('garchomp'), { ability: 'roughskin', item: '' }, S('incineroar'), { ability: 'intimidate', item: '' }, 'rockslide', { spread: true, reflect: true });
edge(S('garchomp'), { ability: 'roughskin', item: '' }, S('incineroar'), { ability: 'intimidate', item: '' }, 'rockslide', { doubles: false, reflect: true });
edge(S('scizor'), { ability: 'technician', item: '' }, S('gardevoir'), { ability: 'trace', item: '' }, 'bulletpunch', {});
// Onda Ígnea contra Chaleco Asalto, a ambos rivales y a uno solo (Dobles / Individuales).
for (const f of [{ weather: 'sun' }, { weather: 'sun', spread: false }, { weather: 'sun', doubles: false }]) {
  edge(S('charizardmegay'), { nature: 'Modest', sp: [0, 0, 0, 32, 0, 0] }, S('rillaboom'), { ability: 'grassysurge', item: 'assaultvest', nature: 'Careful', sp: [32, 0, 0, 0, 20, 0] }, 'heatwave', f);
}
edge(S('gengar'), { ability: 'cursedbody', item: '' }, S('kangaskhan'), { ability: 'scrappy', item: '' }, 'shadowball', {});
// Fuerza Bruta: movimientos con efectos secundarios, y los que llevan `hasSheerForceBoost` (sus subidas no son «secundarias»).
for (const m of ['electroshot', 'orderup', 'flamethrower', 'crunch', 'closecombat']) {
  edge(S('tauros'), { ability: 'sheerforce', item: 'lifeorb' }, S('garchomp'), { ability: 'roughskin', item: '' }, m, { doubles: false });
  edge(S('rampardos'), { ability: 'sheerforce', item: '' }, S('porygonz'), { ability: 'adaptability', item: '' }, m, {});
}
// Velocidad en Giro Bola / Bola Voltio: habilidades de clima y terreno, Pies Rápidos, Liberación (con la semilla gastada),
// Pañuelo Elegido, Bola de Hierro, Viento Afín, parálisis (va la última) y cambios de Velocidad.
const slow = { sp: [32, 0, 32, 0, 2, 0], nature: 'Brave', boosts: { spe: -1 } };
edge(S('qwilfish'), { ability: 'swiftswim', sp: [0, 32, 0, 0, 0, 20] }, S('blaziken'), { ability: 'speedboost', item: 'colburberry' }, 'gyroball', { weather: 'rain', auroraVeil: true });
edge(S('bastiodon'), { ...slow, ability: 'soundproof', item: 'ironball' }, S('venusaur'), { ability: 'chlorophyll' }, 'gyroball', { weather: 'sun' });
edge(S('bastiodon'), { ...slow, ability: 'soundproof' }, S('excadrill'), { ability: 'sandrush', item: 'choicescarf' }, 'gyroball', { weather: 'sand' });
edge(S('bastiodon'), { ...slow, ability: 'soundproof' }, S('ninetalesalola'), { ability: 'slushrush' }, 'gyroball', { weather: 'snow', doubles: false });
edge(S('bastiodon'), { ...slow, ability: 'soundproof' }, S('raichualola'), { ability: 'surgesurfer' }, 'gyroball', { terrain: 'electric', defenderTailwind: true });
edge(S('bastiodon'), { ...slow, ability: 'soundproof' }, S('gyarados'), { ability: 'intimidate', status: 'par', item: 'choicescarf' }, 'gyroball', {});
edge(S('bastiodon'), { ...slow, ability: 'soundproof' }, S('gengar'), { ability: 'cursedbody', status: 'brn' }, 'gyroball', { attackerTailwind: true });
edge(S('raichualola'), { ability: 'surgesurfer' }, S('bastiodon'), { ability: 'soundproof', item: 'ironball' }, 'electroball', { terrain: 'electric' });
edge(S('raichualola'), { ability: 'surgesurfer', status: 'par', item: 'choicescarf' }, S('bastiodon'), { ...slow, ability: 'soundproof' }, 'electroball', {});
edge(S('hawlucha'), { ability: 'unburden', item: 'electricseed' }, S('bastiodon'), { ability: 'soundproof' }, 'electroball', { terrain: 'electric' });
edge(S('hawlucha'), { ability: 'unburden', item: '' }, S('bastiodon'), { ability: 'soundproof' }, 'electroball', {});
edge(S('infernape'), { ability: 'quickfeet', status: 'par' }, S('bastiodon'), { ability: 'soundproof' }, 'electroball', {});
edge(S('infernape'), { ability: 'quickfeet', status: 'brn', item: 'choicescarf' }, S('bastiodon'), { ability: 'soundproof' }, 'electroball', { attackerTailwind: true });
// Paleosíntesis / Carga Cuark (la estadística más alta, con los cambios del momento; Energía Potenciadora) e Inicio Lento.
const best = { sp: [0, 32, 0, 0, 0, 20], nature: 'Adamant' };
edge(S('garchomp'), { ...best, ability: 'protosynthesis' }, S('incineroar'), { ability: 'intimidate' }, 'earthquake', { weather: 'sun', doubles: false });
edge(S('garchomp'), { ...best, ability: 'protosynthesis', boosterEnergy: true, boosts: { spa: 2 } }, S('incineroar'), { ability: 'intimidate' }, 'dragonpulse', {});
edge(S('garchomp'), { ...best, ability: 'protosynthesis', boosts: { spe: 2 } }, S('bastiodon'), { ability: 'soundproof' }, 'gyroball', { weather: 'sun' });
edge(S('bastiodon'), { ability: 'soundproof' }, S('garchomp'), { ...best, ability: 'protosynthesis', boosts: { spe: 1 } }, 'gyroball', { weather: 'sun', doubles: false });
edge(S('glimmora'), { ability: 'quarkdrive', sp: [0, 0, 0, 32, 0, 20], nature: 'Modest' }, S('incineroar'), { ability: 'intimidate' }, 'powergem', { terrain: 'electric' });
edge(S('glimmora'), { ability: 'quarkdrive', sp: [0, 0, 0, 32, 0, 20], nature: 'Modest' }, S('incineroar'), { ability: 'intimidate' }, 'powergem', { terrain: 'psychic' });
edge(S('hatterene'), { ability: 'magicbounce' }, S('garchomp'), { ...best, ability: 'quarkdrive', boosterEnergy: true, boosts: { def: 2 }, item: '' }, 'psychic', {});
edge(S('hatterene'), { ability: 'magicbounce' }, S('garchomp'), { ...best, ability: 'quarkdrive', boosts: { spd: 1 }, sp: [0, 0, 0, 0, 32, 0] }, 'psychic', { terrain: 'electric' });
edge(S('hatterene'), { ability: 'magicbounce' }, S('garchomp'), { ...best, ability: 'protosynthesis', sp: [0, 0, 32, 0, 0, 0] }, 'shadowball', { weather: 'sun' });
edge(S('regigigas'), { ability: 'slowstart', nature: 'Adamant', sp: [0, 32, 0, 0, 0, 0] }, S('incineroar'), { ability: 'intimidate' }, 'bodyslam', { doubles: false });
edge(S('regigigas'), { ability: 'slowstart', nature: 'Adamant', sp: [0, 32, 0, 0, 0, 0], slowStart: false }, S('incineroar'), { ability: 'intimidate' }, 'bodyslam', { doubles: false });
edge(S('regigigas'), { ability: 'slowstart', nature: 'Adamant', item: 'choicescarf', status: 'par' }, S('bastiodon'), { ability: 'soundproof' }, 'electroball', { attackerTailwind: true });
edge(S('bastiodon'), { ability: 'soundproof' }, S('regigigas'), { ability: 'slowstart' }, 'gyroball', {});
edge(S('bastiodon'), { ability: 'soundproof' }, S('regigigas'), { ability: 'slowstart', slowStart: false }, 'gyroball', {});

// ---------------------------------------------------------------------------
// Modo `items`: todos los objetos del pool de Champions.
// ---------------------------------------------------------------------------
const typeItems = {
  silverpowder: 'Bug', blackglasses: 'Dark', dragonfang: 'Dragon', magnet: 'Electric', fairyfeather: 'Fairy',
  blackbelt: 'Fighting', charcoal: 'Fire', sharpbeak: 'Flying', spelltag: 'Ghost', miracleseed: 'Grass',
  softsand: 'Ground', nevermeltice: 'Ice', silkscarf: 'Normal', poisonbarb: 'Poison', twistedspoon: 'Psychic',
  hardstone: 'Rock', metalcoat: 'Steel', mysticwater: 'Water',
};
const berries = {
  tangaberry: 'Bug', colburberry: 'Dark', habanberry: 'Dragon', wacanberry: 'Electric', roseliberry: 'Fairy',
  chopleberry: 'Fighting', occaberry: 'Fire', cobaberry: 'Flying', kasibberry: 'Ghost', rindoberry: 'Grass',
  shucaberry: 'Ground', yacheberry: 'Ice', kebiaberry: 'Poison', payapaberry: 'Psychic', chartiberry: 'Rock',
  babiriberry: 'Steel', passhoberry: 'Water', chilanberry: 'Normal',
};
const seeds = { electricseed: 'electric', grassyseed: 'grassy', psychicseed: 'psychic', mistyseed: 'misty' };
// Los que la calculadora modela (ChampionsDamage.supportedItems).
const modeled = [...Object.keys(typeItems), ...Object.keys(berries), ...Object.keys(seeds), 'lifeorb', 'expertbelt',
  'muscleband', 'wiseglasses', 'lightball', 'choiceband', 'choicespecs', 'choicescarf', 'airballoon', 'ironball',
  'assaultvest', 'normalgem'];
// Cambian el daño o el KO y no se modelan (ChampionsDamage.unsupportedItems), con el motivo.
const unmodeled = {
  metronome: 'depende de cuántos turnos seguidos se repite el movimiento',
  focussash: 'deja a 1 PS desde PS completos: cambia el KO, no las tiradas',
  focusband: 'azar de aguantar con 1 PS: cambia el KO, no las tiradas',
  sitrusberry: 'cura entre golpes: cambia el KO en varios turnos',
  oranberry: 'cura entre golpes: cambia el KO en varios turnos',
  leftovers: 'cura entre turnos: cambia el KO en varios turnos',
};
// No cambian el daño de un golpe en getDamage (no son un modificador de las 16 tiradas).
const noEffect = {
  cheriberry: 'cura un estado', chestoberry: 'cura un estado', pechaberry: 'cura un estado', rawstberry: 'cura un estado',
  aspearberry: 'cura un estado', persimberry: 'cura la confusión', lumberry: 'cura un estado', leppaberry: 'restaura PP',
  brightpowder: 'solo precisión', widelens: 'solo precisión', zoomlens: 'solo precisión', quickclaw: 'solo prioridad',
  kingsrock: 'solo retroceso', shellbell: 'cura al atacante tras golpear', scopelens: 'solo la probabilidad de crítico',
  leek: 'solo la probabilidad de crítico', lightclay: 'solo la duración de las pantallas',
  toxicorb: 'envenena al portador al acabar el turno (el estado se elige a mano)',
  flameorb: 'quema al portador al acabar el turno (el estado se elige a mano)',
  icyrock: 'solo la duración del clima', smoothrock: 'solo la duración del clima', heatrock: 'solo la duración del clima',
  damprock: 'solo la duración del clima', shedshell: 'solo escapar de trampas', bigroot: 'solo la cura por drenaje',
  rockyhelmet: 'daña al atacante tras el golpe', redcard: 'expulsa al atacante tras el golpe',
  bindingband: 'solo el daño de las trampas', ejectbutton: 'cambia al portador tras el golpe',
  weaknesspolicy: 'sube Ataque tras el golpe (no cambia ese golpe)', adrenalineorb: 'sube Velocidad tras Intimidación',
  terrainextender: 'solo la duración del terreno', mirrorherb: 'copia subidas del rival', whiteherb: 'restaura bajadas',
  mentalherb: 'cura efectos de ataque',
};

function itemPool() {
  return dex.items.all().filter(i => i.exists && !i.isNonstandard);
}
function classification() {
  const out = { modeled, unmodeled, noEffect: {} };
  for (const i of itemPool()) {
    if (modeled.includes(i.id) || unmodeled[i.id]) continue;
    if (i.megaStone) out.noEffect[i.id] = 'megapiedra: solo permite megaevolucionar (la Mega ya es la forma elegida)';
    else if (noEffect[i.id]) out.noEffect[i.id] = noEffect[i.id];
    else throw new Error(`objeto sin clasificar: ${i.id} (${Object.keys(i).filter(k => /^on[A-Z]/.test(k)).join(',')})`);
  }
  for (const id of modeled) if (!dex.items.get(id).exists) throw new Error(`no existe: ${id}`);
  return out;
}

let universeCache;
function moveUniverse() {
  if (universeCache) return universeCache;
  const ids = new Set();
  for (const sp of allowed) for (const id of damagingMoves(sp)) ids.add(id);
  universeCache = [...ids].sort().map(id => dex.moves.get(id)).filter(m => m.basePower >= 40 && !m.basePowerCallback &&
    !m.damageCallback && !m.damage && !m.multihit && !m.willCrit && !m.onModifyType && !m.onBasePower &&
    !m.overrideOffensiveStat && !m.overrideOffensivePokemon && !m.overrideDefensiveStat && !m.selfdestruct &&
    !m.ignoreDefensive && !m.ignoreAbility && ['normal', 'allAdjacentFoes', 'allAdjacent'].includes(m.target));
  return universeCache;
}
const pickMove = (type, cat) => {
  const l = moveUniverse().filter(m => (!type || m.type === type) && m.category === cat);
  return l.length ? pick(l).id : null;
};
const weakTo = (type, sp) => dex.getEffectiveness(type, sp) > 0;
const monWhere = f => { const l = allowed.filter(f); return l.length ? pick(l) : pick(allowed); };
const TYPES = dex.types.all().map(t => t.name).filter(t => t !== 'Stellar' && t !== '???');
const SPECIAL_MOVES = { phys: 'gyroball', spec: 'electroball' };

/** Un caso de un objeto en un lado (role) con una categoría (phys|spec). */
function itemCase(item, role, cat, natural) {
  const category = cat === 'phys' ? 'Physical' : 'Special';
  const holder = role === 'attacker';
  const type = typeItems[item] || berries[item] || (item === 'normalgem' ? 'Normal' : null);
  const field = { doubles: prng.random(2) === 0, terrain: 'none', spread: true };
  if (seeds[item]) field.terrain = seeds[item];
  else if (prng.random(5) === 0) field.terrain = pick(['electric', 'grassy', 'psychic', 'misty']);
  if (prng.random(5) === 0) field.weather = pick(['sun', 'rain', 'sand', 'snow']);
  if (prng.random(6) === 0) field.crit = true;
  let moveType = natural && type ? type : null;
  if (!moveType && natural && (item === 'expertbelt' || item === 'ironball' || item === 'airballoon')) {
    moveType = item === 'expertbelt' ? pick(TYPES) : 'Ground';
  }
  let move = pickMove(moveType, category);
  if (!move) move = pickMove(null, category);
  let aSp = pick(allowed), dSp = pick(allowed);
  const aOpts = {}, dOpts = {};
  if (holder) aOpts.item = item; else dOpts.item = item;
  if (item === 'lightball') { aSp = S(holder ? 'pikachu' : pick(allowed).id); if (!holder) dSp = S('pikachu'); }
  if (item === 'choicescarf' || item === 'ironball') {
    if (natural || item === 'choicescarf') move = SPECIAL_MOVES[cat];
    if (item === 'ironball' && !holder && prng.random(2) === 0) {
      move = pickMove('Ground', category); dSp = monWhere(s => s.types.includes('Flying'));
    }
  }
  if (natural && !holder) {
    const m = dex.moves.get(move);
    if (berries[item] && item !== 'chilanberry') dSp = monWhere(s => weakTo(m.type, s));
    if (item === 'airballoon' && prng.random(2) === 0) dSp = monWhere(s => !s.types.includes('Flying'));
  }
  if (natural && holder && item === 'expertbelt') {
    const m = dex.moves.get(move);
    dSp = monWhere(s => weakTo(m.type, s));
  }
  if (seeds[item] && role === 'attacker' && cat === 'phys') move = 'bodypress';
  if (seeds[item] && role === 'attacker' && cat === 'spec') move = pickMove(null, 'Special');
  const sd = (sp, o) => side(sp, { ...o, boosts: prng.random(5) === 0 ? { [pick(['atk', 'spa', 'def', 'spd'])]: prng.random(5) - 2 } : {} });
  const out = { item, role, category: cat, attacker: sd(aSp, aOpts), defender: sd(dSp, dOpts), move, field: F(field) };
  return out;
}

function itemSuite() {
  const cases = [];
  let ties = 0;
  const naturalRoles = id => {
    if (typeItems[id] || ['lifeorb', 'expertbelt', 'muscleband', 'wiseglasses', 'lightball', 'choiceband', 'choicespecs',
      'normalgem'].includes(id)) return ['attacker'];
    if (berries[id] || seeds[id] || ['assaultvest', 'airballoon'].includes(id)) return ['defender'];
    return ['attacker', 'defender']; // choicescarf, ironball
  };
  for (const item of modeled) {
    for (const role of ['attacker', 'defender']) {
      for (const cat of ['phys', 'spec']) {
        const natural = naturalRoles(item).includes(role);
        const wanted = natural ? PER_ITEM : Math.max(1, Math.round(PER_ITEM / 3));
        let got = 0;
        for (let tries = 0; got < wanted && tries < 60; tries++) {
          const c = itemCase(item, role, cat, natural);
          if (!c.move) continue;
          const e = evaluate(c);
          if (e.tie) { ties++; continue; }
          // Un caso donde el objeto debería actuar no vale si el golpe es inmune (salvo el Globo, que lo provoca).
          if (natural && e.immune && !(item === 'airballoon' && dex.moves.get(c.move).type === 'Ground')) continue;
          cases.push({ ...c, expected: e });
          got++;
        }
        if (!got) throw new Error(`sin caso: ${item} ${role} ${cat}`);
      }
    }
  }
  return { cases, ties };
}

// ---------------------------------------------------------------------------
// Modo `abilities`: barrido de habilidades y de Velocidad (Giro Bola, Bola Voltio).
//   node tool/showdown_ref/damage_ref.js <ps> abilities [casos por habilidad] [id,id…] > ref.json
// Sin lista de ids recorre todas las habilidades modeladas de las especies permitidas; con lista, solo esas.
// ---------------------------------------------------------------------------
const SPEED_ABILITIES = ['chlorophyll', 'swiftswim', 'sandrush', 'slushrush', 'surgesurfer', 'quickfeet', 'unburden', 'slowstart',
  'protosynthesis', 'quarkdrive'];

function abilityCase(id, role, cat) {
  const category = cat === 'phys' ? 'Physical' : 'Special';
  const holder = role === 'attacker';
  const own = allowed.filter(sp => Object.values(sp.abilities).some(a => dex.abilities.get(a).id === id));
  const sp1 = own.length ? pick(own) : pick(allowed);
  const sp2 = pick(allowed);
  const field = { doubles: prng.random(2) === 0, terrain: 'none', spread: true };
  if (prng.random(2) === 0) field.weather = pick(['sun', 'rain', 'sand', 'snow']);
  if (prng.random(2) === 0) field.terrain = pick(['electric', 'grassy', 'psychic', 'misty']);
  if (prng.random(6) === 0) field.crit = true;
  if (prng.random(4) === 0) field.attackerTailwind = true;
  if (prng.random(4) === 0) field.defenderTailwind = true;
  const speedMove = SPEED_ABILITIES.includes(id) || prng.random(4) === 0;
  let move = speedMove ? SPECIAL_MOVES[cat] : pickMove(null, category);
  if (id === 'sheerforce' && prng.random(2) === 0) move = pick(['electroshot', 'orderup']);
  if (!move) move = pickMove(null, category);
  // La Energía Potenciadora es el objeto que ya se ha gastado: quien la usó no lleva otro.
  const sdOpts = h => ({ ...(h ? { ability: id } : {}), item: prng.random(3) === 0 ? pick(['choicescarf', 'ironball', 'electricseed', 'psychicseed', 'normalgem', 'lifeorb', '']) : '',
    status: prng.random(5) === 0 ? pick(['par', 'brn', 'psn']) : '',
    boosts: prng.random(3) === 0 ? { [pick(['atk', 'def', 'spa', 'spd', 'spe'])]: prng.random(9) - 4 } : {},
    boosterEnergy: prng.random(3) === 0, slowStart: prng.random(4) !== 0 });
  const noItemWithBooster = o => (o.boosterEnergy ? { ...o, item: '' } : o);
  return { ability: id, role, category: cat, attacker: side(holder ? sp1 : sp2, noItemWithBooster(sdOpts(holder))),
    defender: side(holder ? sp2 : sp1, noItemWithBooster(sdOpts(!holder))), move, field: F(field) };
}

/** Las habilidades que el motor dice modelar (`supportedAbilities` de champions_damage.dart). */
function modeledAbilities() {
  const src = fs.readFileSync(path.join(__dirname, '../../packages/pkcore/lib/src/tools/champions_damage.dart'), 'utf8');
  const block = src.match(/static const supportedAbilities = \{([\s\S]*?)\};/)[1];
  return [...block.matchAll(/'(\w+)'/g)].map(m => m[1]).filter(id => dex.abilities.get(id).exists);
}

function abilitySuite(per, only) {
  // Paleosíntesis y Carga Cuark: ninguna especie permitida las tiene hoy, pero el motor las modela (se prueban con un set cualquiera).
  const ids = only || [...new Set([...allowed.flatMap(sp => Object.values(sp.abilities).map(a => dex.abilities.get(a).id)),
    'protosynthesis', 'quarkdrive', ...modeledAbilities()])]
    .filter(a => !unsupportedAbilities.has(a)).sort();
  const cases = []; let ties = 0;
  for (const id of ids) for (const role of ['attacker', 'defender']) for (const cat of ['phys', 'spec']) {
    let got = 0;
    for (let tries = 0; got < per && tries < 40; tries++) {
      const c = abilityCase(id, role, cat);
      if (!c.move) continue;
      const e = evaluate(c);
      if (e.tie) { ties++; continue; }
      cases.push({ ...c, expected: e }); got++;
    }
  }
  return { cases, ties, ids };
}

if (process.argv[3] === 'abilities') {
  const per = Number(process.argv[4] || 4);
  const only = process.argv[5] ? process.argv[5].split(',') : null;
  const { cases: ac, ties, ids } = abilitySuite(per, only);
  process.stdout.write(JSON.stringify({
    source: 'Pokémon Showdown sim, mod champions: una habilidad por caso, en el atacante y en el defensor',
    skipped_speed_ties_or_unsupported: ties, abilities: ids, cases: ac,
  }) + '\n');
  process.stderr.write(`abilities=${ids.length} cases=${ac.length} immune=${ac.filter(c => c.expected.immune).length} skipped=${ties}\n`);
  process.exit(0);
}

if (ITEMS_MODE) {
  const { cases: ic, ties } = itemSuite();
  process.stdout.write(JSON.stringify({
    source: 'Pokémon Showdown sim, mod champions: un objeto por caso, en el atacante y en el defensor',
    skipped_speed_ties_or_unsupported: ties, classification: classification(), cases: ic,
  }) + '\n');
  process.stderr.write(`items=${modeled.length} cases=${ic.length} immune=${ic.filter(c => c.expected.immune).length} skipped=${ties}\n`);
  process.exit(0);
}

const cases = [];
let ties = 0;
const all = [...fixed];
while (all.length < N + 400) { const c = randomCase(); if (c) all.push(c); }
for (const c of all) {
  if (cases.length >= fixed.length + N && cases.length >= fixed.length) break;
  const e = evaluate(c);
  if (e.tie) { ties++; continue; }
  cases.push({ ...c, expected: e });
}
process.stdout.write(JSON.stringify({
  source: 'Pokémon Showdown sim, mod champions (getDamage con cada tirada forzada)',
  skipped_speed_ties_or_unsupported: ties, cases,
}) + '\n');
process.stderr.write(`cases=${cases.length} immune=${cases.filter(c => c.expected.immune).length} skipped=${ties}\n`);
