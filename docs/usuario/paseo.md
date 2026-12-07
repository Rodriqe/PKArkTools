# PokéWalker (Paseo): el Pokéwalker de HeartGold y SoulSilver

*English version: [paseo.en.md](paseo.en.md).*

**PokéWalker** (los paseos) es el Pokéwalker dentro de PKArkTools. **Solo funciona con partidas de Pokémon HeartGold y SoulSilver** (la pantalla lo recuerda arriba). Eliges una partida de
**HeartGold o SoulSilver** del Arca, un Pokémon y una ruta; caminas con el
teléfono; gastas los vatios en el **Pokéradar** y en la **búsqueda de objetos**;
y al volver se guarda una **copia nueva** de la partida con el Pokémon
actualizado, lo capturado y los objetos. Reglas, rutas, especies, niveles y
ataques son los del Pokéwalker original.


![PokéWalker: new walk, walk and summary](../screenshots/v2.4/phone_01_new_walk.png) ![](../screenshots/v2.4/phone_02_walk.png) ![](../screenshots/v2.4/phone_03_summary.png)

* **Dónde está:** no es una sección de la barra lateral. Se abre con el botón
  **🚶 PokéWalker**, arriba a la derecha de la cabecera del **Arca**, en todas
  las plataformas (teléfono, tableta y escritorio); y con el botón **PokéWalker**
  de las herramientas de una copia de HGSS, que empieza el paseo con esa copia.
* **No se conecta a un Pokéwalker físico**: usa infrarrojos y los teléfonos
  actuales no los tienen. Es un paseo equivalente, no una conexión con el aparato.
* En **Mac, Windows y Linux** no se cuentan pasos: allí puedes ver, seguir y
  entregar un paseo (por ejemplo, uno que empezaste en el teléfono; el Arca lo
  sincroniza). Para caminar, empieza el paseo en iPhone/iPad o Android.

## Cómo se usa

1. **Nuevo paseo.** Elige la **partida** (por defecto su última copia; «Otra
   copia» deja elegir una anterior), el **Pokémon** (del equipo o de las cajas)
   y la **ruta**. Las rutas bloqueadas salen atenuadas con lo que piden. Solo
   salen a pasear partidas de HGSS; el Pokémon se toma de la copia del Arca y
   **la partida original y sus copias nunca se modifican**.
2. **Permiso de pasos.** Solo la primera vez que empiezas un paseo, y solo para
   *leer* tus pasos (ver [Permisos](#permisos-y-privacidad)). Si lo niegas, no
   se crea ningún paseo, ves un mensaje claro con cómo darlo y puedes
   reintentar; el resto de la app sigue exactamente igual.
3. **Caminar.** La pantalla del paseo muestra una pantalla LCD con el Pokémon,
   los **pasos**, los **vatios** (1 W cada 20 pasos), cuánto falta para el
   siguiente vatio, la **EXP** que lleva (1 por paso, hasta el siguiente nivel),
   las capturas (máx. 3) y los objetos (máx. 3). La app no necesita estar
   abierta: al volver a ella suma los pasos que contó el teléfono.
4. **Pokéradar (10 W).** Aparecen 4 matas de hierba y una se mueve (con 1 a 3
   «!»). Tócala: aparece un Pokémon de la ruta. El combate es el del Pokéwalker:
   4 PS cada uno y tres acciones —**Atacar**, **Esquivar** y **Lanzar Poké
   Ball**—. Si tocas otra mata, el Pokémon se asusta y huye (los vatios ya están
   gastados).
5. **Buscar objetos (3 W).** 6 matas, un objeto escondido y 2 intentos; tras el
   primer fallo, la pista «cerca / lejos».
6. **Volver a la partida.** El resumen muestra el nivel, la EXP y la amistad del
   Pokémon, **dónde irán las capturas (Caja n)**, a qué bolsillo va cada objeto,
   los vatios que se suman y la legalidad de cada captura. **Guardar copia nueva
   en el Arca** escribe la copia por el camino normal del Arca (historial; la
   anterior queda). Después se exporta a la consola o al emulador como siempre.

Si algo no cabe, **no se escribe nada** y se explica por qué: no hay huecos
libres en las cajas del PC para las capturas, no hay sitio en el bolsillo de un
objeto, el Pokémon ya no está en la copia, la copia es de otro entrenador o está
dañada. Haz sitio con el [editor](editor.md) y vuelve a intentarlo.

## Reglas del Pokéwalker que se reproducen

| Regla | Valor |
|---|---|
| Vatios | 1 W cada 20 pasos (máx. 99 999 en la partida) |
| Pokéradar / búsqueda de objetos | 10 W / 3 W |
| EXP | 1 por paso hasta el siguiente nivel (lo que sobra se pierde: a lo sumo un nivel por paseo); sin aprender movimientos ni evolucionar |
| Amistad | +1 con 5 000 pasos o más, y la subida de nivel de Gen 4 (+5 / +3 / +2) si sube |
| Límites por paseo | 3 capturas y 3 objetos |
| Qué Pokémon salen | De cada grupo A/B/C (2 especies por grupo) el juego sortea 1 al empezar. Con el Pokéradar sale el grupo A si hay pasos suficientes y `rand < peso`; si no, el B con la misma condición; si no, el C (siempre) |
| Qué objetos salen | De los 10 de la ruta, en orden de más a menos pasos, con un `rand` nuevo por objeto (peso); el último siempre |
| Tipo ventajoso | Si el Pokémon que pasea tiene uno de los 3 tipos ventajosos de la ruta, los Pokémon piden un 25 % menos de pasos (los objetos no) |
| Combate del radar | 4 PS cada uno; el salvaje ataca/esquiva/huye según su ánimo (Inicio 45/35/20 %, Golpeado 40/30/30, Golpe crítico 50/40/10, Contraataque 60/30/10, Pausa 20/30/50) |
| Captura | Tres controles seguidos con 56 % (4 PS), 66 % (3), 79 % (2), 97 % (1): ≈17,6 %, 28,8 %, 49,3 % y 91,3 % |
| Desbloqueo de rutas | Por vatios (0, 0, 50, 200, 500, 1 000, 2 000, 3 000 y, con la Pokédex Nacional, 5 000 … 100 000 W) o por evento; se respetan las rutas que el save ya tiene desbloqueadas |

Rutas de **evento** (Beyond the Sea, Night Sky's Edge, Yellow Forest, Rally,
Sightseeing, Winner's Path y Amity Meadow) solo se pueden usar si el save ya las
tiene desbloqueadas. Los vatios se comparan **acumulados**: el mayor entre los
vatios del save y los que suman sus pasos totales (hay una ruta de 100 000 W y
el save no pasa de 99 999).

### Qué no hace (lo que queda)

* No hay los eventos aleatorios mientras caminas del aparato físico (objetos y
  Pokémon que «aparecen solos»): los objetos y los Pokémon vienen solo del
  Pokéradar y de la búsqueda de objetos.
* No conecta con un Pokéwalker real ni hace «aventuras conjuntas» entre dos.
* **Avisos** (notificaciones) opcionales cuando hay vatios o el paseo termina:
  **pendiente** para una versión posterior; no se envía ninguna notificación.
* Los idiomas francés, italiano, alemán y coreano de la partida generan lo
  capturado en inglés (solo hay nombres de especie en español, inglés y
  japonés); el Pokéwalker no ata lo capturado al idioma de la partida.

## Qué se guarda y dónde

* Cada paseo es un JSON legible en la carpeta **`Pokewalker/`** del Arca (no es
  una partida: el Arca no lo indexa como save). Lleva la identidad de la
  partida, el Pokémon (sus bytes completos), la ruta, la hora de inicio, los
  pasos, los vatios gastados, lo capturado y los objetos. Se sincroniza con el
  Arca como `Competitive/` y `RibbonHunter/`, así que puedes seguir y entregar
  un paseo desde otro dispositivo.
* Los paseos **nunca se borran**: uno entregado queda como historial. Las
  escrituras son atómicas y se comprueban releyéndolas.
* Si el Arca está en una **carpeta de red**, Paseo es de solo lectura (como todo
  el Arca): no se puede empezar ni guardar un paseo.
* La partida recibe: Pokémon del paseo actualizado en su hueco, capturas en los
  primeros huecos libres de las cajas, objetos en su bolsillo, **vatios y pasos
  totales** (los campos que usa el juego), rutas desbloqueadas, y los Pokémon
  capturados quedan registrados en la Pokédex.

## Lo capturado es legal

Los Pokémon capturados salen como los genera el juego al recibirlos del
Pokéwalker: **Poké Ball**, lugar de encuentro **Pokéwalker**, nivel y
movimientos de la ruta (con los especiales), amistad base, **OT, TID y SID de la
partida**, género fijo de la ruta, **PID que nunca es variocolor**
(`PokewalkerRNG.GetPID`) y PS de dos `rand()` de una semilla de la hora (sin
«Stroll»). El Pokémon que pasea conserva todo, con EXP/nivel/amistad
actualizados. Las pruebas (`packages/pkcore/test/pokewalker_oracle_test.dart`,
`tool/check_pokewalker_pkhex.sh`) pasan **todos** los Pokémon por el oráculo
PKHeX: 27 rutas × 6 ranuras × 3 entrenadores y 56 paseos con 84 capturas, **0
inválidos**.

## Permisos y privacidad

Solo se **leen** pasos. Nunca se escribe en Salud, no se piden otros permisos y
no se envía nada a ningún sitio. El permiso se pide solo al empezar el primer
paseo (con una explicación antes del aviso del sistema), nunca al abrir la app.

| Plataforma | Cómo se cuentan los pasos | Permiso |
|---|---|---|
| iPhone / iPad | **HealthKit**, lectura de `stepCount` desde el inicio del paseo (suma iPhone y Apple Watch sin duplicar) | «Salud» → Pasos (solo lectura). `NSHealthShareUsageDescription` en español e inglés y capacidad HealthKit. iOS no dice si negaste una lectura: si los pasos no suben, mira Salud → Compartir → Apps → PKArkTools |
| Android | **Contador de pasos del teléfono** (`TYPE_STEP_COUNTER`), que cuenta aunque la app esté cerrada; al volver se suma el aumento (si el teléfono se reinicia en mitad del paseo, se pierden solo los pasos entre la última lectura y el reinicio) | «Actividad física» (`ACTIVITY_RECOGNITION`, Android 10+) |
| Mac / Windows / Linux | No cuentan pasos | Ninguno |

**Por qué el contador y no Health Connect en Android**: no necesita instalar
otra app (en Android 13 y anteriores Health Connect es una app aparte), ni
cuenta, ni declaraciones de salud en la tienda; es un solo permiso, funciona sin
conexión y es el mismo dato que ve cualquier podómetro. Contra: un teléfono sin
podómetro no puede contar pasos (la app lo dice) y los pasos no se pueden
recuperar de antes de empezar el paseo.

## Fuentes de los datos

* **PKHeX.Core** (GPL-3.0): especies, niveles, género y movimientos de cada
  ranura de cada ruta (`encounter_walker4.pkl`, el mismo recurso con el que PKHeX
  valida lo capturado), nombres de las rutas, amistad base, y el PID, las
  semillas y los campos del save (`PokewalkerRNG`, `EncounterStatic4Pokewalker`,
  `SAV4HGSS`).
* **«Pokéwalker Information» de Altissimo1** (GPL-3.0, repositorio
  `Altissimo1/altissimo1.github.io`, commit 2203b855): vatios para desbloquear
  cada ruta, tipos ventajosos, y pasos y pesos de cada Pokémon y objeto.
* **«Pokéwalker Battle Mechanics» de The Cave of Dragonflies** (combate del
  Pokéradar y probabilidades de captura) y **Bulbapedia** (vatios, EXP, amistad
  y límites), como documentación de las reglas (no se copia código ni texto).

Las tablas se generan con `tool/gen_pokewalker_data.py` (cabecera con las
fuentes) a `packages/pkcore/lib/src/data/generated/pokewalker_data.dart`.
Ver también [Licencias](../licencias.md).
