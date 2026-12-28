# Datos de «Combate → Cartas» (Top de mazos y mazos ganadores)

`data/tcg/meta.json` lo regenera `tool/gen_tcg_meta.py` cada día
(`.github/workflows/tcg-meta.yml`, 03:45 UTC) y solo se sube a `main` si
cambió (salvo la hora de generación). La app **no llama a Limitless ni a la API
de TCGdex**: descarga ese archivo del repositorio (como mucho cada 24 h; un GET
anónimo, sin cabeceras propias ni identificadores; ver `tcg_meta_update.dart`),
lo valida y lo guarda. La app lleva además una copia integrada
(`apps/pkarktools/assets/tcg/meta.json`) para el primer uso sin conexión: la
app usa la más reciente entre la integrada y la última descarga válida. La
copia integrada se actualiza a mano antes de cada versión
(`cp data/tcg/meta.json apps/pkarktools/assets/tcg/meta.json`); que se quede
vieja no importa, la descarga la sustituye.

El flujo de «Champions meta» (`docs/datos-top.md`) es el modelo: generador en
Python con tests sobre copias reales recortadas, workflow diario, validación,
y conservación del último JSON bueno si algo falla (el job termina con error y
sin commit).

## Fuentes

| Fuente | Qué da | Condiciones |
|---|---|---|
| **Limitless** (`play.limitlesstcg.com/api`) | Torneos de PTCG en formato `STANDARD` (`/tournaments?game=PTCG&format=STANDARD&limit=500`), sus detalles (`/details`: `specialRules`, `bannedCards`) y su clasificación (`/standings`: mazo, récord, puesto y lista). | API pública sin clave; límite de 50 peticiones cada 5 min (cabecera `ratelimit: "50-in-5min"; r=<restantes>; t=<s>`): el generador espera lo que indican las cabeceras (y ante un 429). Una ejecución hace ~65 peticiones (~10 min). Sin cabeceras de usuario. |
| **TCGdex** (`api.tcgdex.net/v2/{en,es}`, imágenes `assets.tcgdex.net`) | Datos de cada carta (nombre, ataques, texto…), legalidad en Estándar y la imagen. | API abierta, sin clave. Las imágenes **no** se guardan en el repo ni van en la app: se descargan al verlas. |

## Criterios del generador

* **Solo Estándar vigente**: `format = STANDARD` y la legalidad la comprueba
  TCGdex carta a carta (`legal.standard`; una carta con una reimpresión legal
  del mismo nombre vale). Un torneo cuya lista ganadora no es legal se
  descarta; una lista que no suma 60 cartas o tiene una carta no legal no se
  publica.
* **Torneos**: al menos **50 jugadores** (`MIN_PLAYERS`), de los **últimos 7
  días** (`WINDOW_DAYS`), terminados (hay un 1.º) y hasta **30** (los más
  recientes). El mínimo de 50 deja fuera los torneos pequeños (con pocas
  rondas, resultados poco representativos) y mantiene ~30 torneos a la semana,
  suficientes para que los mazos de cola tengan muestra. Mínimo 3 torneos; por
  debajo no se publica nada.
* **Reglas especiales**: se excluyen los torneos con `specialRules` o
  `bannedCards` en `/details` y los que tienen en el nombre indicios de reglas
  especiales («Dragapult-Free», «Banlist», «No ex», «Draft», «Sealed»,
  «Prerelease», «Rental», «Gauntlet»…; `SPECIAL_NAME` en el script).
* **Mazos**: el arquetipo que asigna Limitless (`deck.id`, nombre e iconos).
  Se publican los mazos con **≥ 3 jugadores** en la ventana (`MIN_DECK_COUNT`)
  salvo «other». «Nº de mazos» = jugadores con ese mazo; el total
  (`source.decks`) cuenta todos los jugadores de los torneos usados, también
  los de mazos pequeños y sin clasificar.
* **% de uso** = jugadores con ese mazo / total de jugadores (`source.decks`).
* **% de victorias** = victorias / (victorias + derrotas + empates), sumando
  los récords de todos sus jugadores (quien se retira cuenta solo las partidas
  que jugó).
* **Mejor lista reciente** de un mazo: entre sus listas válidas (60 cartas,
  legales), la de mejor puesto; a igualdad, la del torneo con más jugadores,
  luego la más reciente y luego la del mejor récord. Las listas sin puesto
  (no llegaron a la fase final) van después de las que lo tienen.
* **Ganadores**: cada torneo con su mazo ganador (1.º), su récord, jugadores,
  fecha y la lista, si es válida.
* **Privacidad**: el JSON **nunca** lleva nombres, usuarios ni países de
  jugadores (la validación lo comprueba; los tests también).

## Cartas y correspondencia con TCGdex

* El código de set de Limitless es el `abbreviation.official` del set en TCGdex
  (`MEG` → `me01`, `PRE` → `sv08.5`, `MEE` → `mee`…); se busca con
  `sets?abbreviation.official=eq:<código>` y el número se compara sin ceros a
  la izquierda (`54` = `054`; `me01-054`).
* El texto de TCG Live («Copiar lista») usa el código y número **tal como los da
  Limitless** (los de TCG Live) y el nombre en inglés de TCGdex.
* **Idioma**: cada carta lleva `en` (siempre) y `es` (si TCGdex la tiene en
  español; lo que le falte ya viene completado con el inglés). La app muestra
  el español si el idioma es español y existe, y si no, el inglés. Nunca otro
  idioma. Los nombres de mazo se dejan como vienen (inglés).
* **Limpieza de textos de TCGdex**: se quita el HTML de los textos de efecto
  (`<p>`, `<em>`, y los `<span class="energy-symbol" title="Fuego">` se
  sustituyen por su `title`) y no se guarda la rareza (TCGdex la deja en inglés
  en parte de las cartas en español: «Uncommon»).
* **Nombres en español mezclados con inglés (datos de TCGdex, sin corregir)**:
  el generador avisa de ellos («nombre español con palabras inglesas») pero no
  los traduce: no hay una fuente oficial fiable que lo confirme y no se
  inventan traducciones. Conocidos a 2026-12-28: CRI 84 «Energía Water
  Burbujeante», CRI 85 «Energía Metal Magnética», PBL 83 «Energía Darkness
  Sombría», PBL 84 «Energía Lightning Voltaica», POR 86 «Energía Grass
  Creciente», POR 87 «Energía Fighting Rocosa» y POR 88 «Energía Psychic
  Telepática». Si TCGdex los corrige, el siguiente día se actualizan solos.
* **Imágenes**: `en.image` / `es.image` son la base de TCGdex (la app añade
  `/low.webp` o `/high.webp`). El generador comprueba con un `HEAD` que cada
  imagen responde. Las **Energías Básicas** de MEE (y SVE) no tienen imagen en
  TCGdex (404 en es y en): se usa la **impresión más reciente con imagen de la
  misma Energía Básica** (mismo nombre, con o sin «Basic», y mismo tipo de
  energía), y la carta lleva `imageFrom` con el id de esa impresión (la carta
  en grande avisa «Imagen de otra impresión de esta carta»). El generador avisa
  por stderr de toda carta que se quede sin imagen (`carta sin imagen: …`) o
  sin datos (`carta sin TCGdex: …`); la app nunca pinta marcadores ni iniciales
  en su lugar (sin imagen: «Sin imagen»; sin conexión: «Sin conexión» con
  «Reintentar»).
* **Caché de imágenes** de la app: memoria + disco (`tcg_cards/` dentro de la
  caché de la app), máximo 200 MB (al pasarlo se borran las menos usadas).

## Esquema (`schemaVersion` 1)

`generatedAt`, `format`, `source` (Limitless y TCGdex con URL, `from`/`to`,
`tournaments`, `decks`, `minPlayers`, `windowDays`, `minDeckCount`), `decks`
(`id`, `name`, `icons`, `count`, `wins`, `losses`, `ties`, `list`),
`tournaments` (`id`, `name`, `date`, `players`, `url`, `winner`), `lists`
(`tournament`, `placing`, `players`, `date`, `record`, `cards`
`[set, número, copias, sección]`, `total`, `legal`) y `cards` (clave
«MEG 54»: `category`, `tcgdex`, `legal`, `en`, `es`, `number`, `imageFrom`).

## Sprites de los mazos

Los `icons` de Limitless (`kangaskhan-mega`, `charizard-mega-x`…) se traducen
(`tcg_sprites.dart`) a los iconos de Pokémon HOME que ya usa la app (se
descargan bajo demanda, ver `docs/licencias.md`). Lo que no es un Pokémon
(`substitute`) no pinta nada.

## Pruebas

`tool/test_gen_tcg_meta.py` con copias reales recortadas en
`tool/fixtures/tcg_meta/world.json` (Limitless y TCGdex, 2026-12-28; con los
jugadores anonimizados): criterios, reglas especiales, estadísticas
recalculadas aparte, mejor lista, privacidad, correspondencia de sets,
respaldo es→en, energías sin imagen, límite de peticiones y validación.
