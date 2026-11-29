# Generar una Living Dex

En la ficha de una partida (pestaña **Pokémon**, encima de las cajas) el botón
**Generar Living Dex en la partida actual** llena las cajas con un Pokémon de
cada especie y forma que el juego admite, en orden de la Pokédex nacional.

1. Elige **Normal** o **Variocolor**.
2. Lee el aviso: se **sobrescriben todas las cajas** (te dice cuántas y cuántos
   Pokémon hay ahora); el equipo no se toca. La versión anterior queda en el
   **historial del Arca** y puedes volver a ella cuando quieras.
3. **Generar y guardar** crea la Living Dex y la guarda como versión nueva.

Si no cabe entera (Rojo/Azul, Oro/Plata, Leyendas…), se llenan las cajas hasta
donde quepan y el aviso dice hasta qué especie llega.

## De dónde sale cada Pokémon

Cada uno se crea a partir de un **encuentro real de tu versión** (huevo
eclosionado, estático o regalo, o salvaje; nunca un intercambio con un NPC) y,
si es una evolución, evolucionado al nivel mínimo legal. Las evoluciones por
intercambio llevan, como en el juego, el registro del entrenador con el que se
intercambiaron. Los míticos y legendarios que tu juego solo dio por evento
salen de un **evento oficial** (ver [Eventos](eventos.md)).

Todos llevan **tus datos de entrenador** (nombre, ID, género e idioma del save)
y el PID/IV con el método correcto de su encuentro. Los datos salen de PKHeX
(`tool/gen_living_dex_data.sh`) y `tool/check_living_dex_pkhex.sh` comprueba la
Living Dex completa, normal y variocolor, de 16 juegos y de Colosseum y XD:
**0 inválidos** para PKHeX.

## Variocolor

Variocolor solo donde el juego lo permite. Quedan normales (y el aviso dice
cuántos):

- los encuentros bloqueados por el juego (legendarios de Espada/Escudo,
  Escarlata/Púrpura, Leyendas, regalos fijos…) y los eventos que nunca son
  variocolor;
- en Gen 2, los Unown que no sean I o V (la letra sale de los DV);
- encuentros cuyo PID depende de una semilla que la app no reproduce
  (algunos salvajes de Gen 3–4, símbolos de Espada/Escudo, Leyendas Z-A).

En Gen 1 el variocolor no existe en el juego: se usan los DV que lo hacen
variocolor al pasarlo a Gen 2 o a Pokémon Bank.

## Qué no se incluye

- **Formas de combate**: megaevoluciones, Gigamax, regresiones primigenias,
  Castform con clima, Cherrim soleado, Darmanitan Daruma, Aegislash filo,
  Meloetta danza, Mimikyu destapado, Wishiwashi banco, Minior sin coraza…
- **Fusiones** (Kyurem blanco/negro, Necrozma melena/alas, Calyrex jinete): la
  fusión consume al otro legendario.
- **Pokémon dominantes** (Sol/Luna) y **nobles** (Leyendas Arceus).
- Especies **sin encuentro propio en tu versión** (exclusivas de la otra
  versión, solo por HOME o por intercambio).
- En X/Y y Rubí Omega/Zafiro Alfa, los **cortes de Furfrou** y **Hoopa
  desatado**: en Gen 6 vuelven a su forma base al dejarlos en la caja (solo
  existen en el equipo), así que se genera la forma base. En Sol/Luna y
  Ultrasol/Ultraluna sí se guardan los diez cortes.
- Los dibujos **Elegante** y **Poké Ball** de Vivillon (y sus
  preevoluciones): solo se repartieron por evento.

Las evoluciones por intercambio (Alakazam, Gengar…) se incluyen en todos los
juegos, también en Diamante Brillante/Perla Reluciente: llevan como último
entrenador al de un intercambio, como las acepta PKHeX.

## Colosseum y XD (GameCube)

Las cajas de GameCube son pequeñas (**Colosseum: 3 cajas = 90 huecos; XD: 8 cajas
= 240**), así que se llenan en orden de la Pokédex nacional hasta donde quepan y
el resumen dice cuántos no cupieron. Hasta los 386 de Gen 3, cada especie sale de
la primera de estas fuentes que la tenga:

1. **Encuentro propio del juego** (según PKHeX): en XD los Pokémon de los Poké
   Spot y los regalos/estáticos; en Colosseum, ninguno que no sea de un
   entrenador fijo. Llevan tu entrenador, y PID/IV como los generaría el juego
   (RNG de GameCube) con el variocolor cuando el encuentro lo permite.
2. **Pokémon oscuro ya purificado**: entra como un Pokémon normal (con el
   marcador de purificado y la Cinta Nacional) con una semilla válida para los
   bloqueos del entrenador. Los oscuros **nunca son variocolor**.
3. **Origen GBA**: el resto lleva el origen legal de un encuentro de Esmeralda
   (o, si no lo hay, Rubí/Zafiro o Rojo Fuego/Verde Hoja), como si lo hubieras
   intercambiado a la consola, con tu nombre/ID y guardado como CK3/XK3. Con
   **Variocolor**, un hueco que no puede serlo (oscuros, Poké Spot…) se rellena
   con su origen GBA si es variocolor allí. Mew, Celebi y Jirachi no tienen
   encuentro propio ni de GBA aquí (solo por evento).

Unown sale con sus 28 letras (origen Rojo Fuego/Verde Hoja) y Deoxys con la forma
que da su encuentro. El entrenador de GameCube es siempre varón, así que los
Pokémon llevan OT masculino aunque el save lo cambies.

## Resumen al terminar

Tras guardar, la app muestra cuántos Pokémon se generaron (y cuántos
variocolor) y **todo lo que no se generó, agrupado por motivo**, con los
Pokémon y formas de cada grupo: formas de combate; fusiones, dominantes y
nobles; formas que vuelven a la base en la caja; solo por evento; necesitan
la región de otra consola; sin encuentro en esta versión; variocolor
imposible (quedaron normales) y los que no cupieron.

## Límites conocidos

- **Variocolor con semilla**: algunos salvajes de Gen 3–4, los símbolos de
  Espada/Escudo y Leyendas Z-A sacan PID/IV de una semilla que la app no
  reproduce: quedan normales.
- **Míticos de Let's Go** (Mew, Meltan, Melmetal): llegan por Poké Ball Plus o
  GO con una ventana de fecha que PKHeX no acepta para un regalo recibido hoy;
  no se incluyen.
- **Colosseum/XD**: Espeon, Umbreon y Eevee de XD (PID que depende de tu ID) y
  los regalos de entrenadores fijos no se crean con origen de GameCube: salen
  con origen GBA. El variocolor de los Poké Spot no se genera.
- La **bandeja del Regalo Misterioso** solo se rellena en Gen 6–7 (ver
  [Eventos](eventos.md)).

Sí se incluyen las formas regionales (Alola, Galar, Hisui, Paldea) y las
cosméticas que se guardan en una caja: letras de Unown (también las 28 de
Diamante Brillante/Perla Reluciente), dibujos de Vivillon
(Gen 6–7 con la región de consola de cada dibujo), Alcremie, flores de
Flabébé, Shellos/Gastrodon, Burmy/Wormadam, estaciones de Deerling, Rotom,
Oricorio, Lycanroc, núcleos de Minior, Toxtricity, Urshifu, Furfrou, géneros
como forma (Meowstic, Indeedee, Basculegion, Oinkologne)… Los míticos con
formas que solo dio un evento (Arceus, Deoxys…) entran con la forma de ese
evento.

## Avisos «Fishy» de PKHeX

PKHeX no da ninguno por inválido, pero marca algunos como sospechosos
(«Fishy») sin que sea un problema: en Espada/Escudo, la falta de recuerdo del
entrenador original (el juego no siempre lo pone); en Gen 1–2, la experiencia
justo en el umbral del nivel; dibujos de Vivillon de otra región; en Leyendas
y Let's Go, evolucionados sin esfuerzo acumulado.
