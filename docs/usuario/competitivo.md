# Competitivo (Pokémon Champions)

La pestaña **Competitivo** (🏆 en la barra lateral; **Combate** en la barra
inferior del teléfono) reúne todo lo del juego competitivo oficial, que desde
2026 se juega en **Pokémon Champions**:

* [Formato oficial](formato-oficial.md): la regulación vigente, sus reglas,
  los Pokémon permitidos y cuáles de tus partidas valen.
* **Calculadora de estadísticas** con las reglas de Champions.
* **Calculadora de daño**.
* **Orden de velocidad** de la regulación vigente.
* **Mis equipos**, guardados en tu Arca, con su cobertura y debilidades.
* **Showdown**: comprobar un equipo pegado y exportar el de una partida.
* **Top**: lo más usado, los mejores equipos y los equipos ganadores de los últimos torneos de la regulación vigente.
* **TCG**: el Top de mazos y los mazos ganadores del Pokémon TCG (cartas
  físicas / TCG Live) en Estándar; ver [TCG](#tcg-jcc-pokémon).

**Siempre la regulación vigente.** No hay selector de regulaciones: todo usa
la que vale hoy (los datos se actualizan solos, ver
[Formato oficial](formato-oficial.md)). Arriba se ve «Regulación M-C · hasta
el … · siguiente: …»; cuando cambia, cambia todo a la vez.

En el teléfono, **Actividad** ya no está en la barra inferior (seis entradas
no caben a 320 puntos de ancho): se abre con el botón 🕘 de la cabecera del
Arca. En la barra lateral del escritorio sigue en su sitio.

## Champions / TCG

Arriba hay un selector **Champions / TCG** (es el mismo en español e inglés)
que recuerda tu última elección. **Champions** es todo lo de Pokémon Champions
descrito en esta página. **TCG** es el Pokémon TCG (ver [TCG](#tcg-jcc-pokémon)).
Un lector de pantalla los anuncia como «Pokémon Champions» y «Pokémon TCG».

## Calculadora de estadísticas

Champions no usa IVs ni EVs como los juegos principales:

* **Nivel 50** fijo e **IVs al máximo** (31) en todo.
* **Puntos de estadística (SP)**: de 0 a 32 por estadística y 66 en total.
* PS = base + SP + 75; el resto = (base + SP + 20) × naturaleza.
* Megaevolución con su megapiedra; **no hay teracristalización**.

Eliges especie (solo las permitidas en la regulación vigente, con buscador),
Mega si la tiene, naturaleza y puntos, y ves las estadísticas finales.
**Cargar de mis Pokémon** toma uno de las partidas del Arca: sus EVs pasan a
los puntos que dan la misma estadística a nivel 50 (no es la conversión
oficial de HOME, la app lo indica). **Pegar de Showdown** acepta un set de
Showdown (en Champions, la línea `EVs:` lleva los puntos; si son EVs clásicos
se convierten). Las fórmulas y su fuente exacta en Showdown están en
[Mecánicas de Champions](../champions-mecanicas.md).

### Deslizadores

Cada estadística tiene un **deslizador de 0 a 32** puntos bajo su barra. Se
detiene solo en lo que permiten los puntos que quedan (nunca pasa de 66 en
total ni de 32 por estadística). **Toca el número** para escribirlo (se
valida igual). En el móvil, el deslizador da un toque suave al pasar por 0, 16
y 32. Los botones **+ / −**, los repartos rápidos y los objetivos siguen
funcionando como antes.

### Pantalla

* **Cabecera**: sprite, nombre, tipos, total de estadísticas base y en qué
  porcentaje de la regulación vigente eres más rápido (por Velocidad base).
* **Puntos**: contador «X / 66 · quedan Y». Cada estadística tiene **−** y **+**
  (de uno en uno; una pulsación larga mueve de 4 en 4) y un botón con el máximo
  que cabe (32 o lo que queda); nunca se pasa de 32 ni de 66. **Presets**:
  Atacante rápido, Tanque, Equilibrado y Reiniciar.
* **Naturaleza desde la tabla**: toca una estadística para ↑ (verde) y otra para
  ↓ (rojo); volver a tocar la ↑ deja la naturaleza neutra. Los PS no se eligen.
  También está la lista clásica de naturalezas.
* **Barras**: la parte clara es la estadística base; la de color, la final a
  nivel 50 (verde si la naturaleza la sube, roja si la baja).
* **Modificadores**: Pañuelo Elegido (solo objetos que existen en los datos de
  Champions y que el motor modela), cambios de estadística −6…+6 y la forma
  Mega. Chaleco Asalto y Mineral Evolutivo no se ofrecen: no están en Champions.
  Al lado de la estadística final aparece la efectiva (→ 273).

### Objetivos

Añade uno o varios objetivos; la app busca el reparto de **menos puntos** que
los cumple todos a la vez (con tu naturaleza y modificadores actuales) y lo
aplica con **Aplicar reparto**. Se recalcula solo al cambiar algo.

* **Superar en velocidad**: rival = un Pokémon de la regulación o un miembro de
  Mis equipos; su Velocidad: mínima, neutra 0, neutra 32, máxima (32 +
  naturaleza), un número exacto o la del miembro. Pañuelo y Viento Afín de
  cualquiera de los dos; **Espacio Raro** = ser más lento. Resultado: puntos
  mínimos de Velocidad o «no alcanza» con lo que lo arreglaría (naturaleza,
  Pañuelo, Viento Afín). Hay que ser **estrictamente** más rápido (un empate no
  cuenta).
* **Aguantar un ataque**: atacante (especie y reparto: máximo, neutro, sin
  puntos o un miembro de Mis equipos), su movimiento, dobles/varios objetivos,
  clima, Intimidación (Ataque −1), Refuerzo y crítico. Exige aguantar **siempre
  (16/16)** o 15 de 16 tiradas. El solucionador prueba todas las combinaciones
  PS × Defensa (o PS × Def. Esp.) con la calculadora de daño y se queda con la
  que gasta menos puntos: «12 PS + 20 Def (32 puntos)».
* **Debilitar a un rival**: rival, movimiento tuyo, KO de un golpe o en 2
  golpes **garantizado** (con cualquier tirada); puntos mínimos de Ataque/At. Esp.
* Con varios objetivos, si no caben en 66 la app dice cuál es imposible aunque
  pongas 32 puntos y, si el problema es el conjunto, cuáles lo impiden (quitando
  cualquiera de ellos sí cabe).

Los objetivos se **guardan con el miembro** en Mis equipos.

### Acciones

**Guardar en Mis equipos** (añade o actualiza el miembro del que vienes),
**Usar en la calculadora de daño**, **Comparar A/B** (fija el reparto actual
como A, cambia puntos o naturaleza y mira las dos columnas con la diferencia) y
**Copiar formato Showdown**.

## Calculadora de daño

![Calculadora de daño con el nombre y la descripción de los objetos](../screenshots/v2.3.5/04_damage_calculator.png)

Atacante y defensor (con todo su set: especie, Mega, naturaleza, puntos,
habilidad, objeto), movimiento, y el combate: **dobles o individuales**,
clima, campo, **Reflejo / Pantalla de Luz / Velo Aurora**, **crítico**, ataque
**a varios objetivos** (dobles), **Refuerzo**, cambios de estadística, estado
(quemado, paralizado…) y PS actuales.

El resultado: rango de daño (y % de los PS), las 16 tiradas,
**probabilidad de KO** (OHKO, 2HKO… con su %), golpes del movimiento y el texto
habitual para compartir; por ejemplo, en dobles, Terremoto a los dos rivales
(los números son los puntos, `+`/`-` la naturaleza):

```
32 Atk Life Orb Garchomp Earthquake vs. 32 HP / 0 Def Incineroar: 179-213 (88.6 - 105.4%) -- 37.5% chance to OHKO
```

Se llega también con **Usar en la calculadora de daño** (desde la de
estadísticas o desde un miembro de un equipo) y con **Calcular daño** en el
menú ⋮ del editor de un Pokémon del Arca.

Es exacta: reproduce el simulador de **Pokémon Showdown** con el mod de
Champions, y los tests comparan las 16 tiradas de 317 casos (bordes y al azar)
calculados por el propio Showdown: todas coinciden. Lo que **no** se tiene en
cuenta (algunas habilidades y objetos, movimientos cuyo daño depende de turnos
anteriores, curaciones en el KO…) se avisa debajo del resultado con
«No se tiene en cuenta: …»; la lista completa está en
[Mecánicas de Champions](../champions-mecanicas.md#daño).

## Mis equipos

![Equipo con objeto, habilidad, naturaleza y movimientos con su tipo](../screenshots/v2.3.5/01_team_list.png)

![Editor de miembro: descripción del objeto, tope de puntos y sets sugeridos](../screenshots/v2.3.5/02_member_editor.png)

Equipos de hasta 6 Pokémon: crear, renombrar, duplicar y borrar. Cada
miembro: especie (de la regulación vigente), apodo, naturaleza, puntos (con las
estadísticas finales), 4 movimientos (solo los que aprende en Champions),
objeto, habilidad y Mega. Se comprueban las reglas del formato (cláusula de
especie y de objeto, tamaño del equipo). Si la regulación cambia y un miembro
deja de estar permitido, **se marca, no se borra**.

**Sets sugeridos**: bajo cada miembro (y con **Cargar set sugerido** en la
calculadora de estadísticas) hay una fila de botones, uno por set, con su
papel («Cañón de cristal», «Apoyo Sorpresa»…) y su uso. Un toque lo aplica
(con **Deshacer**); una pulsación larga enseña el set completo. Son los más
comunes de la regulación vigente según las estadísticas de uso de Smogon o, si
aún no las hay, los equipos de torneo de Limitless (estos no traen reparto de
puntos: se conservan los tuyos). Lo que el Pokémon no pueda usar en Champions
se omite y se avisa, y los puntos respetan el tope de 32 por estadística y 66
en total. Más en [datos-top.md](../datos-top.md).

**Dónde se guardan**: en tu Arca, en la carpeta **`Competitive/Teams/`**
(un `.json` legible por equipo, con el nombre del equipo), así que viajan con
la copia de seguridad, se sincronizan con la nube igual que el resto y se
mueven con el Arca si cambias de carpeta. Esa carpeta no son partidas: el Arca
no la indexa ni la cuenta como archivos sin reconocer. Nunca se envían a
ningún sitio. Si aún no has elegido carpeta del Arca, la pantalla lo explica y
lleva a elegirla.

Para pasar un equipo a mano: **Texto de Showdown** (copiar) y **Exportar
.json**; en el otro dispositivo, **Importar → Pegar de Showdown** o
**Importar un .json** (siempre como equipo nuevo, sin pisar ninguno). Los
miembros se pueden añadir nuevos, **de mis Pokémon** o **pegados de
Showdown**.

### Cobertura y debilidades

En un equipo, el botón de la cuadrícula (⊞) de la cabecera abre su análisis:

* **Defensa por tipo**: los 18 tipos × los miembros, con el daño que recibe
  cada uno (×4, ×2, ½, ¼ o 0), con color. Un asterisco `*` marca las casillas
  que cambia una habilidad que los datos de Champions modelan (por ejemplo
  Levitación frente a Tierra, o Absorbe Agua frente a Agua); la Mega usa su
  propia habilidad. A la derecha, cuántos miembros son débiles y cuántos
  resisten (o son inmunes) a cada tipo.
* **Cobertura ofensiva**: los tipos que los movimientos de ataque del equipo
  golpean supereficaz (contra un solo tipo), con qué movimiento y de quién, y
  los que no cubre ninguno. Los movimientos de estado y de daño fijo no cuentan.

## Orden de velocidad

Lista de los Pokémon de la regulación vigente (y sus Megas permitidas) de más
rápido a más lento a nivel 50, con tres referencias que salen de la
calculadora de estadísticas de Champions: **Mín** (0 puntos y naturaleza que
baja la Velocidad), **Neutra** (32 puntos, naturaleza neutra) y **Máx** (32
puntos y naturaleza que la sube). Pulsa una fila, busca una especie o elige un
miembro **de mis equipos** (con su Velocidad real) para ver quién **se mueve
antes que él** y a quién **se adelanta**, frente a la referencia que elijas.

* **Pañuelo Elegido** (×1,5), **Viento Afín** (×2) y **parálisis** (×½) se
  aplican al Pokémon elegido (no a la lista). No se modelan habilidades de
  velocidad ni el clima.
* **Espacio Raro** invierte el orden de la lista y de la comparación.

## Showdown

Pega un equipo de Showdown para ver, con la regulación vigente, qué Pokémon
valen y si el equipo cumple las cláusulas; o exporta el equipo de una partida
del Arca como texto. Importar Showdown **a una partida** sigue dentro de la
partida (botón **Importar de Showdown** de su sección Pokémon).

## Top

![Top con el uso en torneos de la regulación nueva (Limitless)](../screenshots/v2.3.5/05_top_tournaments.png)

Tres pestañas, **solo con la regulación vigente** (si cambia, hasta que haya
datos nuevos verás «Aún no hay datos»):

* **Pokémon**: los 50 más usados con sus habilidades, objetos, movimientos y
  repartos de puntos más comunes (con naturaleza). Cada uno tiene
  **Usar en la calculadora de daño**, **Abrir en la calculadora de
  estadísticas** y **Copiar a Mis equipos** (el set más común).
  Si Smogon aún no ha publicado la regulación (el primer mes), los
  porcentajes se calculan con los torneos de Limitless («Uso en torneos de
  M-D (Limitless VGC), N torneos · M equipos · actualizado …»), con
  naturalezas en vez de repartos de puntos; al principio cambian rápido. Si
  aún no hay torneos suficientes verás «M-D acaba de empezar».
* **Equipos**: 20 equipos de Top 8 de los torneos de los últimos 30 días (de
  50 jugadores o más), ordenados por puesto, con sus 6 sets e **Importar a Mis
  equipos**.
* **Ganadores**: los últimos torneos con sus 1.º, 2.º y Top 4, con evento,
  fecha, puesto y los 6 sets. También se importan a Mis equipos.

Los equipos de torneo traen naturaleza, objeto, habilidad y movimientos, pero
**no el reparto de puntos** (los jugadores no lo publican): al importar quedan
a 0 y se ajustan en la calculadora. Los nombres vienen de la fuente, en
inglés; los que no existen en Champions se omiten al importar.

Los datos se descargan de este repositorio como mucho una vez cada 24 h (un
GET anónimo, sin identificadores) y se guardan; sin conexión se usa la última
copia. Cada pestaña dice de dónde salen («Datos: Smogon usage stats, 2026-10»,
«Torneo: …, fecha»). Fuentes y condiciones: [datos del Top](../datos-top.md).

## TCG (JCC Pokémon)

Elige **TCG** en el selector de arriba. Dos pestañas, siempre con el
formato **Estándar** vigente:

* **Top**: los mazos más jugados de los torneos recientes. Cada fila lleva su
  posición, los Pokémon del mazo, el nombre, cuántos mazos hubo, su **% de
  victorias** (victorias ÷ victorias + derrotas + empates) y su **% de uso**
  con una barra (mazos con ese arquetipo ÷ todos los mazos). Arriba se ve el
  formato, cuántos torneos, el rango de fechas, el total de mazos y la
  fuente (Limitless; las cartas, de TCGdex). **Ver todos** muestra el resto.
  Tocar un mazo abre su **mejor lista reciente** (la de mejor puesto), si la hay.
* **Ganadores**: los torneos recientes con el mazo que ganó, los jugadores, la
  fecha y el récord; tocar uno abre la lista ganadora.

La lista muestra el resultado (puesto, récord, fecha), si es **legal en
Estándar** y cuántas cartas son, y las cartas por **Pokémon / Entrenador /
Energía** con su imagen y el número de copias. **Tocar una carta** la abre en
grande con sus datos (ataques, texto…). **Copiar lista** deja la lista en el
portapapeles en el formato de texto que importa **Pokémon TCG Live** (nombres
en inglés, código de set y número).

En la carta en grande, los tipos de energía se ven como **símbolos** (en el coste
de los ataques, la debilidad, la resistencia, el coste de retirada, el tipo de la
carta y dentro del texto), como en la carta impresa, y los lectores de pantalla
dicen el nombre del tipo. También indica la **fase** (Básico, Fase 1, Fase 2) y
«Evoluciona de», y si una energía es **Básica** o **Especial**; si no se ha
podido confirmar la fase de una carta, no se muestra.

Las cartas salen en **español** si tu app está en español y TCGdex la tiene en
español; si no, en inglés (nunca otro idioma). Los nombres de los mazos se dejan
como vienen (en inglés). Las **imágenes se descargan al verlas** y se guardan en
la caché de la app (máximo 200 MB); sin conexión verás «Sin conexión» con
**Reintentar** en lugar de la carta. Las Energías Básicas recientes no tienen
imagen propia en TCGdex: se muestra la de otra impresión de la misma energía
(y la carta en grande lo dice).

Los datos (torneos de al menos 50 jugadores de los últimos 7 días, sin reglas
especiales) se regeneran cada día y la app los descarga como mucho cada 24 h;
sin conexión usa la última copia (o la que lleva la app). Criterios y fuentes:
[datos de cartas](../datos-tcg.md). Las cartas son © Nintendo / Creatures /
GAME FREAK / The Pokémon Company.
