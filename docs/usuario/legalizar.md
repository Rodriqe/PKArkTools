# Legalizar en un toque y crear desde un set

Dos herramientas nuevas que usan el mismo motor: **Legalizar** arregla un
Pokémon con avisos de legalidad, y **Crear desde un set de Showdown** arma un
Pokémon legal desde un texto de Showdown o un miembro de *Competitivo → Equipos*.
Las dos buscan **encuentros reales del juego de la partida** (salvajes, fijos,
regalos, huevos y, como último recurso, eventos del Regalo Misterioso) y ajustan
solo lo necesario. Nada se guarda hasta que lo aceptas, y la partida original
nunca se toca: todo va a una copia nueva del Arca.

<p>
  <img src="../screenshots/es/v26-1-editor.png" width="220" alt="Editor con avisos y el botón Legalizar">
  <img src="../screenshots/es/v26-2-antes-despues.png" width="220" alt="Antes y después">
  <img src="../screenshots/es/v26-3-alternativas.png" width="220" alt="Cuando no se puede">
  <img src="../screenshots/es/v26-4-set.png" width="220" alt="Crear desde un set">
</p>

## Legalizar

1. Abre un Pokémon en el [editor](editor.md). Si tiene avisos graves de
   [legalidad](legalidad.md), bajo el resumen aparece **Legalizar** (y **Ver
   detalles**, con qué falla y por qué). Sin avisos, el botón no aparece.
2. La app busca un encuentro real de ese juego y construye el Pokémon con él.
   Cambia lo mínimo: lugar y nivel de encuentro, Poké Ball, juego de origen,
   PID / constante de cifrado / IV cuando el método del encuentro lo exige,
   fechas y movimientos recordables.
3. Antes de guardar ves **Se mantiene** (especie y forma, variocolor, naturaleza,
   ataques, objeto, EVs, mote y habilidad) y **Cambia** (lo anterior tachado y lo
   nuevo en verde), más el resultado del validador. El PID nuevo conserva el
   variocolor y la naturaleza según el método de cada generación.
4. **Aplicar y guardar copia** pone el Pokémon legalizado en su hueco y guarda
   una copia nueva en el Arca con una nota de lo que cambió (si había otros
   cambios sin guardar en el borrador, van en la misma copia).

### Cuando no se puede

Si la legalidad exige cambiar algo que elegiste (un ataque, el variocolor, la
habilidad, la naturaleza, el género o el objeto), **no lo cambia en silencio**.
Explica el motivo con palabras llanas y ofrece de dos a tres alternativas, todas
ya comprobadas como legales: por ejemplo cambiar un ataque por otro del mismo
tipo, quitar el variocolor o cambiar la naturaleza. Eliges una, ves el antes y el
después y la aplicas, o pulsas **Dejarlo como está** (sigue marcado como ilegal).

## Crear desde un set de Showdown

Desde las herramientas de la sección Pokémon (**Crear desde un set de
Showdown**) o desde un hueco vacío:

* **Pegar**: un set (o varios) de Pokémon Showdown. Se lee con el importador de
  [Herramientas](herramientas.md).
* **Mis equipos**: elige un miembro de un equipo de Competitivo.

Se construye un Pokémon **legal para el juego de la partida**: nivel del set,
entrenador, ID y nombre de la partida, y un encuentro real (se muestra su origen,
p. ej. «Huevo · la Guardería», y si es legal). Se coloca en el **primer hueco
libre de las cajas**. Si el set es imposible en ese juego (la especie no existe,
un ataque no se puede tener a la vez que lo demás…), lo explica y ofrece la
**opción legal más cercana**, que eliges tú.

## Cómo funciona

La lógica sigue la idea del Auto Legality Mod (PKHeX-Plugins, MIT; ver
[Licencias](../licencias.md)): buscar un encuentro real del juego, ajustar lo
necesario y generar PID e IV según el método del encuentro. Las plantillas de
encuentros salen de PKHeX (las mismas de la [Living Dex](living-dex.md), con una
segunda tabla sin huevos y medidas de qué admite cada encuentro: habilidades,
género, naturalezas, Poké Balls e IV perfectos). Cada resultado se comprueba con
el validador de la app y, en las pruebas, con PKHeX
(`tool/check_v26_pkhex.sh`).

## Límites

* **Juegos**: Gen 1–9 de los juegos principales, incluidos Let's Go y Leyendas
  Arceus / Z-A. **Colosseum, XD y los juegos de solo cajas** (Stadium, Box,
  Rancho) no se legalizan.
* Let's Go: casi todos los encuentros fijan la naturaleza, así que a menudo
  se ofrece cambiarla. Leyendas Arceus y Z-A esperan los movimientos del propio
  encuentro: solo esos valen como sustitutos.
* No se reproducen: las guaridas Dinamax de Espada/Escudo, los intercambios
  dentro del juego, los eventos de Gen 3 / Gen 6 / Let's Go y los ataques de
  Árbol de miel de Munchlax/Snorlax en Diamante/Perla/Platino.
* Alternativas: no se ofrecen para la línea de Wurmple ni para los Pokémon bebé;
  en las que salen de un huevo o un regalo solo se conservan los ataques de nivel
  o del encuentro.
* El QR llegará más adelante (2.8); aquí solo texto y *Mis equipos*.
* Siempre puede haber especies o combinaciones que PKHeX rechace y pkcore no
  sepa comprobar: ante la duda, el resultado se descarta antes que ofrecerlo.
