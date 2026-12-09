# Mecánicas de Pokémon Champions (fuente: Pokémon Showdown)

Esto es lo que usan la calculadora de estadísticas y la de daño de la pestaña
**Competitivo**. Todo sale del código de **Pokémon Showdown** (MIT),
`smogon/pokemon-showdown`, commit
[`c7fa6f1`](https://github.com/smogon/pokemon-showdown/tree/c7fa6f16503de510c319239b5b2d29d4f7abd8c4),
mod `data/mods/champions/`. Lo que el código no deja claro se dice; no se
inventa nada.

## Estadísticas

| Qué | Cómo | Fuente (archivo:línea) |
|---|---|---|
| Nivel | **50 fijo**: «Adjust Level = 50» (sube o baja a 50; el mod cambia el «Adjust Level Down = 50» de las Flat Rules generales) | `data/mods/champions/rulesets.ts:46` (`flatrules`) y `:6` (`standardag`) |
| IVs | **31 en todo**: el validador rechaza un set con algún IV distinto | `sim/team-validator.ts:1166-1169` |
| Puntos de estadística (SP) | Sustituyen a los EVs (se guardan en `set.evs`): **0–32 por estadística** | `sim/team-validator.ts:1314-1319` |
| Total de SP | **66** como máximo | `sim/dex-formats.ts:328-330` (`evLimit = 66`) |
| PS | `base + SP + 75` | `data/mods/champions/scripts.ts:24-26` |
| Resto | `base + SP + 20`, después la naturaleza | `data/mods/champions/scripts.ts:27` |
| Naturaleza | ×1,1 / ×0,9 truncando: `tr(tr(stat × 110, 16) / 100)` | `data/mods/champions/scripts.ts:30-38` |
| Teracristalización | **No existe** (`canTerastallize` devuelve `null`) | `data/mods/champions/scripts.ts:179-181` |
| Megaevolución | Sí, con su megapiedra (`canMegaEvo`) | `data/mods/champions/scripts.ts:182-193` |

Las fórmulas son las de nivel 50 con IVs 31 de los juegos principales,
reescritas: con `SP` puntos la estadística es la misma que con
`EV = 8·SP − 4` EVs (el primer punto vale 4 EVs y los demás 8; lo dice el
comentario de `scripts.ts:17-18`, que usa esa equivalencia con «Level Clause
Mod»). PKArkTools lo usa para **cargar un Pokémon de una partida**:
`SP = (⌊EV/4⌋ + 1) / 2` da la misma estadística a nivel 50. **No es una regla
oficial de transferencia** (HOME → Champions): la app lo indica.

El modo «Level Clause Mod» (estadísticas que dependen del nivel,
`scripts.ts:14-23`) solo lo usan formatos de Showdown como *Random Battle*;
los formatos oficiales (VGC, BSS) no, así que la calculadora no lo ofrece.

Comprobación: `packages/pkcore/test/champions_stats_test.dart` compara 400
casos (todas las especies y Megas de Champions, naturalezas y repartos al
azar) con lo que calcula el simulador de Showdown
(`tool/showdown_ref/stats_ref.js`), y todos coinciden.

## Datos de combate

`tool/gen_champions_dex.js` genera
`packages/pkcore/lib/src/data/generated/champions_dex.dart` desde el mod:
especies y Megas que existen en Champions (estadísticas base, tipos,
habilidades, peso), sus movimientos aprendibles
(`data/mods/champions/learnsets.ts`), los movimientos con los cambios del mod
(`data/mods/champions/moves.ts`: potencias, PP…), los objetos y las
habilidades. **Qué especies se pueden usar** no sale de aquí, sino de la
regulación vigente (`data/champions/champions.json`, ver
[Formato oficial](usuario/formato-oficial.md)).

Para regenerarlo (todo dentro de `.scratch/`):

```sh
git -C .scratch/sd init ps && cd .scratch/sd/ps   # checkout del commit de arriba
npm_config_cache="$PWD/../../npm-cache" npm install --ignore-scripts esbuild@0.25 ts-chacha20 preact preact-render-to-string sockjs
node node_modules/esbuild/install.js && node build
cd ../../.. && node tool/gen_champions_dex.js .scratch/sd/ps
node tool/showdown_ref/stats_ref.js .scratch/sd/ps > packages/pkcore/test/data/champions_stats_ref.json
```

## Daño

`packages/pkcore/lib/src/tools/champions_damage.dart` reproduce
`getDamage` (`sim/battle-actions.ts:1643-1780`) y el `modifyDamage` del mod
(`data/mods/champions/scripts.ts:196-310`). En Champions no hay
teracristalización, así que no hay STAB ×2 de Tera ni el mínimo de 60 de
potencia.

Orden (todo en enteros, como Showdown):

1. Tipo del movimiento (Bola Clima, Normalidad, -ate y Dragonize, Voz Fluida)
   e inmunidades: tabla de tipos, Levitación/Eelevate/Globo Helio para Tierra,
   absorciones (Absorbe Fuego, Absorbe Agua, Pararrayos…), Antibalas,
   Insonorizar, Superguarda y Campo Psíquico contra movimientos con prioridad.
2. Potencia base: las fórmulas propias de cada movimiento (peso, PS, velocidad,
   cambios de estadística…) y luego el evento `BasePower`.
3. Ataque y Defensa con sus cambios (el crítico ignora los que perjudican) y
   los eventos `ModifyAtk`/`ModifySpA`/`ModifyDef`/`ModifySpD`.
4. `⌊⌊⌊2·50/5+2⌋ · potencia · A / D⌋ / 50⌋ + 2`, varios objetivos ×0,75,
   clima, crítico ×1,5, tirada (85–100 %), STAB ×1,5 (Adaptabilidad ×2),
   tipos, quemadura ×0,5 y el evento `ModifyDamage` (Vidasfera, Cinta Experto,
   bayas, Multiescamas, pantallas: ×0,5 en individuales y ×2732/4096 en dobles).

Los modificadores de cada evento se encadenan en base 4096 (`chainModify`,
`sim/battle.ts:2337-2346`) en el orden en que el simulador ejecuta los
manejadores (`comparePriority`, `sim/battle.ts:409-416`): prioridad,
velocidad del Pokémon que lo lleva y tipo de efecto (`resolvePriority`,
`sim/battle.ts:957-1022`). Si atacante y defensor tienen exactamente la misma
velocidad, Showdown sortea el orden y el resultado puede variar en 1 punto de
daño; la calculadora pone primero al atacante.

**Comprobación**: `tool/showdown_ref/damage_ref.js` monta un combate real del
mod para cada caso (dobles con un compañero neutro, o individuales), pone
clima, campo, pantallas, cambios, estado y PS, y llama a `getDamage` forzando
cada una de las 16 tiradas. `packages/pkcore/test/champions_damage_test.dart`
compara las 16 tiradas de 357 casos (57 de bordes y 300 al azar entre las
especies, Megas, habilidades, objetos y movimientos de la regulación vigente):
**357/357 (100 %)**. Pasadas más largas (4057 casos al azar, 5620 de objetos y
33 725 de habilidades, una por una en el atacante y en el defensor) también
dan 100 %.

**Fuerza Bruta**: Showdown la aplica (×5325/4096, prioridad 21) si el movimiento
tiene efectos secundarios (`hasSheerForce`) o lleva la marca
`hasSheerForceBoost`, que tienen Disparo Eléctrico y Menú Completo: sus subidas
no son «secundarias» pero también reciben el aumento. `gen_champions_dex.js` la
exporta como `sfBoost` en el `extra` del movimiento.

**Velocidad** (`getStat('spe')`; Giro Bola y Bola Voltio la usan de los dos
Pokémon, y el orden de los modificadores): cambio de estadística →
`ModifySpe` encadenado en base 4096 (Clorofila, Nado Rápido, Ímpetu Arena,
Quitanieves y Surf Surge ×2 con su clima o terreno, Pies Rápidos ×1,5 con
estado, Liberación ×2 si el objeto se ha gastado, Pañuelo Elegido ×1,5, Bola de
Hierro ×0,5, Viento Afín ×2 del lado) → parálisis, que va la última: parte
entera de la mitad, salvo con Pies Rápidos. Liberación solo cuenta si la
semilla o la Gema se han gastado en el cálculo: un Pokémon que simplemente no
lleva objeto no tiene el volátil.

**Paleosíntesis y Carga Cuark** (volátil con `bestStat`, `getBestStat(false,
true)`): con Sol (Paleosíntesis), Campo Eléctrico (Carga Cuark) o Energía
Potenciadora, suben ×5325/4096 la estadística más alta (×1,5 la Velocidad). Se
elige entre Atq, Def, Atq. Esp., Def. Esp. y Vel. con los cambios de
estadística de ese momento y sin otros modificadores; en un empate gana la
primera de ese orden. El simulador no deja escoger la estadística, así que la
pantalla tampoco: solo el interruptor **Energía Potenciadora** de cada lado
(el objeto ya gastado: quien la usó no lleva otro). Prioridad 5 en Ataque y
Atq. Esp., 6 en Defensa y Def. Esp.

**Inicio Lento**: Ataque (prioridad 5) y Velocidad ×0,5 mientras dura su cuenta
atrás de 5 turnos. Interruptor **Inicio Lento activo**, activado por defecto
como en el simulador y en @smogon/calc.

**Votos (Pledge)**: Voto Fuego, Agua y Planta están marcados `Past` en el mod de
Champions: no existen en el juego, así que el pantano (Velocidad ×0,25 del lado
de Voto Planta) y el mar de fuego (daño residual) no pueden darse y no tienen
interruptor; el daño residual tampoco entra en el KO.

El barrido de habilidades (`damage_ref.js <ps> abilities [n] [ids]`) compara con
el simulador todas las habilidades modeladas y todas las que no están en
`unsupportedAbilities` (212, incluidas Paleosíntesis y Carga Cuark, que hoy no
tiene ninguna especie permitida); `champions_damage_abilities_ref.json` guarda
los casos de Fuerza Bruta y de las habilidades de Velocidad, Inicio Lento,
Paleosíntesis y Carga Cuark (528).

### Objetos

Los 178 objetos del pool de Champions están clasificados en
`classification` de `packages/pkcore/test/data/champions_damage_items_ref.json`
(lo genera `node tool/showdown_ref/damage_ref.js .scratch/sd/ps items`, que
falla si aparece un objeto sin clasificar; el test también). Ese mismo archivo
trae 424 casos del simulador: cada objeto que cambia el daño, en el atacante y
en el defensor, con un movimiento físico y uno especial (más Giro Bola/Bola
Voltio para la Velocidad). Coinciden las 16 tiradas de los 424.

**Modelados (52)**, con su prioridad en el evento (mayor = antes):

| Objeto | Evento de Showdown | Qué hace en la calculadora |
|---|---|---|
| Tipo-potenciadores (18: Carbón, Imán…, Pluma Feérica) | `onBasePower` (15) | ×4915/4096 si el movimiento es de su tipo |
| Cinta Fuerte / Gafas Especiales | `onBasePower` (16) | ×4505/4096 físico / especial |
| Gema Normal | volátil `gem`, `onBasePower` (14) | ×5325/4096 con movimientos Normales; se gasta (Acrobacia ya cuenta sin objeto) |
| **Cinta Elegida** / **Gafas Elegidas** | `onModifyAtk` / `onModifySpA` (1) | ×1,5 Ataque / Atq. Esp. (también Pulso Corporal y Juego Sucio: va por categoría) |
| Bola Luminosa | `onModifyAtk`/`onModifySpA` (1) | ×2 si es Pikachu |
| Chaleco Asalto | `onModifySpD` (1) | ×1,5 Def. Esp. |
| **Semillas de terreno** (Eléctrica, Hierba: Def; Psíquica, Niebla: Def. Esp.) | `onTerrainChange`/`useItem` | con su terreno activo suben +1 la estadística (sobre los cambios que ya tenga, tope +6) y se gastan (Acrobacia/Desarme cuentan sin objeto) |
| Vidasfera / Cinta Experto | `onModifyDamage` (0) | ×5324/4096 / ×4915/4096 si es supereficaz |
| 17 bayas de tipo + Chilan | `onSourceModifyDamage` (0) | ×0,5 en el primer golpe (supereficaz; Chilan: Normal); Nerviosismo (Unnerve) del atacante impide comerla |
| Pañuelo Elegido | `onModifySpe` | ×1,5 Velocidad (orden de los modificadores, Giro Bola, Bola Voltio) |
| Bola de Hierro | `onModifySpe`, `onEffectiveness`, `isGrounded` | ×0,5 Velocidad; el defensor está en el suelo y **a un defensor Volador** el Tierra le hace daño neutro (0 a *cada* tipo, como el simulador y @smogon/calc) |
| Globo | `isGrounded` | el portador no está en el suelo |

Zoquete (Klutz) hace que el Pokémon ignore su objeto (`ignoringItem`), también
las semillas y la Gema (en el pool ningún objeto lo evita); Acrobacia y
Desarme miran el objeto que lleva, no el que funciona. Predicción (Forecast)
de Castform cambia su tipo según el clima.

**Cambian el KO y no se modelan (6)**, y la app lo avisa: Metronome (depende de
los usos seguidos), Focus Sash y Focus Band (dejan a 1 PS), Sitrus Berry, Oran
Berry y Leftovers (curan entre golpes o turnos).

**No cambian el daño de un golpe (120)**: 85 megapiedras (solo permiten
megaevolucionar; la Mega ya es la forma elegida) y 35 más: bayas que curan
estados o PP, precisión (Bright Powder, Wide Lens, Zoom Lens), prioridad
(Quick Claw), retroceso (King's Rock), crítico (Scope Lens, Leek: el crítico es
un interruptor, no se calcula su probabilidad), duración de pantallas, clima y
terreno (Light Clay, las rocas, Terrain Extender), efectos tras el golpe (Shell
Bell, Rocky Helmet, Red Card, Eject Button, Weakness Policy, Adrenaline Orb,
Mirror Herb…), Toxic/Flame Orb (el estado se elige a mano) y las hierbas. La
lista exacta y el motivo de cada uno están en `classification.noEffect`.

Contraste opcional con la calculadora de Smogon: `node tool/showdown_ref/calc_ref.js`
(necesita `@smogon/calc` en `.scratch/calc`). Su modo Champions (0.12.0) no
aplica Cinta/Gafas Elegidas ni Chaleco Asalto y difiere en movimientos de
turno de carga y de efecto propio; el simulador del mod es la referencia.

**No se tiene en cuenta** (la app lo avisa cuando aparece):

* Habilidades: Analítico, Ímpetu Ardiente/Tóxico, Unaware, Compiescolta,
  Cloud Nine/Air Lock, Metal Pesado/Liviano,
  Rastro, Impostor, Libero/Mutatipo, Sturdy y las que dependen del turno o de
  aliados (ver `unsupportedAbilities`).
* Objetos: Metrónomo, Banda Focus/Cinta Focus, Baya Zidra, Baya Aranja y Restos
  (no cambian el daño de un golpe, pero sí el KO).
* Movimientos con daño que depende de lo que pasó antes (Contraataque, Puño
  Furia, Desquite, Represalia, Último Lugar…), los de KO directo y Premonición.
* Varios golpes: los golpes siguientes ya no tienen la baya ni Multiescamas;
  2–5 golpes se reparten 35/35/15/15 % (`sim/battle-actions.ts`, muestra de
  `multihit`). El KO no cuenta la curación ni el daño residual.

## Solucionador de objetivos

`packages/pkcore/lib/src/tools/champions_solver.dart` (usado por la calculadora
de estadísticas) no tiene fórmulas propias de daño: llama a `ChampionsDamage`.

* **Velocidad**: estadística → cambio de estadística (×(2+n)/2) → Pañuelo y
  Viento Afín con `ChampionsSpeed.modify`; hay que superar al rival
  estrictamente.
* **Aguantar**: para cada valor de Defensa (0–32) busca por bisección los PS
  mínimos (el daño no depende de los PS) y se queda con las combinaciones no
  dominadas. «Siempre» = el daño máximo no llega a los PS; «15/16» = como
  mucho una tirada debilita (`koChance(1) ≤ 1/16`).
* **Debilitar**: bisección sobre los puntos ofensivos con `koChance(n) = 1`.
* **Varios objetivos**: búsqueda en profundidad sobre las opciones mínimas de
  cada objetivo (máximo por estadística, ≤ 32 y ≤ 66 en total).
* Chaleco Asalto y Mineral Evolutivo no están en Champions: la pantalla no los
  ofrece (el solucionador admite el modificador, pero no se usa).
