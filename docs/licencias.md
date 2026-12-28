# Licencias

> Este documento describe hechos sobre el origen y la licencia del código y los
> recursos. No es asesoramiento legal.

## Licencia del proyecto

PKArkTools se distribuye bajo la **GNU General Public License v3.0**
([`LICENSE`](../LICENSE)). Los créditos detallados están en
[`NOTICE`](../NOTICE).

El motivo principal es que `packages/pkcore` **porta a Dart lógica de
PKHeX.Core**, que es GPL-3.0; un trabajo derivado de código GPL-3.0 debe
distribuirse también bajo GPL-3.0 (con su código fuente).

## Qué se portó de PKHeX.Core

[PKHeX](https://github.com/kwsch/PKHeX) — © Kaphotics y colaboradores, GPL-3.0.

| Área | Origen en PKHeX.Core | Dónde está en PKArkTools |
|---|---|---|
| Cifrado de saves de Switch | `SwishCrypto`, `SCBlock`, `SCXorShift32` | `packages/pkcore/lib/src/crypto/` |
| Firma de Sol/Luna/USUM | `MemeCrypto` | `packages/pkcore/lib/src/crypto/meme_crypto.dart` |
| Cifrado de entidades PK3–PK9 | `PokeCrypto` | `packages/pkcore/lib/src/crypto/pk_crypto.dart` |
| Detección y offsets | `SaveUtil`, `SAV1`–`SAV9` y sus bloques | `packages/pkcore/lib/src/detect/`, `formats/` |
| Checksums | `Checksums.cs` | `packages/pkcore/lib/src/util/checksums.dart` |
| Estructuras de Pokémon | `PK1`–`PK9`, `PB7`, `PB8`, `PA8`, `PA9` (campos, estadísticas, PID/EC) | `packages/pkcore/lib/src/pkm/` |
| Escritura de saves | `SAV1`–`SAV9` (bloques, bolsillos, entrenador) | `packages/pkcore/lib/src/edit/`, `write/` |
| Pokédex | `Zukan4`…`Zukan9a`, `PokedexSave8a`, `DexFormUtil` | `packages/pkcore/lib/src/edit/pokedex*.dart` |
| Eventos | `EventWork*`, `FlagWork8b`, nombres de bloque de `SaveBlockAccessor*` | `packages/pkcore/lib/src/edit/events.dart` |
| Legalidad | Ideas y tablas de `PKHeX.Core/Legality` (orígenes, Balls, habilidad oculta, variocolor bloqueado, encuentros, `RibbonVerifier`/`MarkRules` simplificados) | `packages/pkcore/lib/src/legal/` |
| Cadenas | `StringConverter*` (Gen 1–4 y coreano), `SpeciesConverter`, `ItemConverter` | `packages/pkcore/lib/src/strings/`, `data/` |
| Tablas generadas | `PKHeX.Core/Resources` (movimientos, objetos, habilidades, datos personales, learnsets, encuentros, lugares, cintas, etiquetas de eventos) | `packages/pkcore/lib/src/data/generated/` (con los scripts de `tool/`) |
| Nombres de iconos de objetos, Balls, tipos y cintas | `SpriteName` | `apps/pkarktools/lib/data/sprites/` |
| Huevos, RNG y eventos del mundo (2.8) | `EncounterEgg3`–`EncounterEgg9`, `EggStateLegality`, `EggHatchLegality`, `EggVerifier` (estado de huevo sin eclosionar), `PersonalInfo*` (grupos huevo y ciclos), `MethodFinder`/`LCRNG` (método del PID/IV), `Roamer4`, y las flags/constantes con nombre de `Resources/text/script` | `packages/pkcore/lib/src/breeding/`, `tools/rng_tool.dart`, `tools/world_events.dart`, `data/generated/egg_data.dart` (con `tool/gen_egg_data.py`) |
| Pokéwalker (Paseo) | `PokewalkerCourse4`, `EncounterStatic4Pokewalker`, `PokewalkerRNG` (PID, semillas), `encounter_walker4.pkl`, `SAV4HGSS` (vatios, pasos y rutas) | `packages/pkcore/lib/src/pokewalker/`, `data/generated/pokewalker_data.dart` (con `tool/gen_pokewalker_data.py`) |

## Auto Legality Mod (MIT)

El legalizador y el constructor de sets de `packages/pkcore/lib/src/legalizer/` siguen la lógica de
[Auto Legality Mod](https://github.com/architdate/PKHeX-Plugins) (PKHeX-Plugins) — © architdate y colaboradores,
licencia MIT, compatible con la GPL-3.0 de este proyecto: buscar un encuentro real del juego, ajustar solo lo necesario
y generar PID/IV según el método del encuentro (`GetRegenTemplate`, `SetEncounterTrainerInfo`, `LegalizationHelper`…).
Está **reescrita en Dart** sobre las tablas de encuentros de PKHeX (Living Dex); no se copió código C#. Aviso de la
licencia MIT de Auto Legality Mod: «Permission is hereby granted, free of charge, to any person obtaining a copy of
this software … The above copyright notice and this permission notice shall be included in all copies or substantial
portions of the Software.»

Además, `tools/pkhex_oracle/` es un pequeño programa .NET que **enlaza**
PKHeX.Core (clonado aparte en `.ref/PKHeX`, no incluido en el repositorio) solo
para comparar resultados en desarrollo. No forma parte de la app.

## Otros componentes

| Componente | Licencia | Uso |
|---|---|---|
| [PokeAPI](https://github.com/PokeAPI/pokeapi) | BSD-3-Clause | Nombres de especies (es/en/ja), tipos, tablas de experiencia y cadenas evolutivas, generados con `tool/gen_species_data.py` y `tool/gen_encounter_data.py`; y las descripciones de habilidades en español (textos de los juegos, `ability_flavor_text`), con `tool/gen_ability_es.py`, las de movimientos (`move_flavor_text`), con `tool/gen_move_es.py`, y las de objetos (`item_flavor_text`), con `tool/gen_item_es.py` (que anotan el commit y la fecha de PokeAPI) |
| Flutter y paquetes de Dart (riverpod, go_router, drift, file_picker, path_provider, archive, crypto…) | BSD-3-Clause / MIT | Dependencias de la app; sus licencias se muestran en **Ajustes › Acerca de › Licencias** (generado por Flutter) |
| [qr](https://pub.dev/packages/qr) (kevmoo) | BSD-3-Clause | Dibuja el código QR de un equipo (2.8, *Equipos por QR*) |
| [mobile_scanner](https://pub.dev/packages/mobile_scanner) (Julian Steenbakker) | BSD-3-Clause | Escanea el QR con la cámara en Android e iOS (2.8); usa ML Kit en Android y Vision en iOS, solo cuando abres el escáner |
| [zxing2](https://pub.dev/packages/zxing2) (zxing-dart, port de ZXing) | BSD-3-Clause (ZXing: Apache-2.0) | Lee un QR de una imagen en escritorio, donde no hay cámara (2.8) |
| [image](https://pub.dev/packages/image) (Brendan Duncan) | MIT | Decodifica la imagen del QR (PNG, JPG…) y dibuja los QR de las pruebas (2.8) |
| SQLite (vía `sqlite3`/`drift_flutter`) | Dominio público | Índice local |
| Fuentes Manrope y Bricolage Grotesque | SIL Open Font License 1.1 | `apps/pkarktools/assets/fonts/OFL-*.txt` |

## Cartas del JCC Pokémon (Combate → TCG)

Los datos de torneos y mazos son públicos y salen de la API de
[Limitless](https://play.limitlesstcg.com/) (sin clave, con atribución y
respetando sus límites; el generador `tool/gen_tcg_meta.py` hace las
peticiones, la app no). Los datos de las cartas y sus imágenes salen de
[TCGdex](https://tcgdex.dev/) (API abierta). Las cartas y su arte son **©
Nintendo / Creatures / GAME FREAK / The Pokémon Company**: las imágenes **no**
se empaquetan ni están en este repositorio; la app las descarga al verlas de
`assets.tcgdex.net` y las guarda en su caché (máximo 200 MB). El JSON del
repositorio solo contiene texto (nombres, ataques, efectos) y direcciones de
imagen, y ningún dato de jugadores. Ver [datos de cartas](datos-tcg.md).

Excepción: las **capturas de pantalla de la documentación** (`docs/screenshots/*/v29-2-tcg-mazo.png`, en
el README) enseñan la app tal como se ve, con las imágenes de cartas que muestra el detalle de un
mazo. Son capturas ilustrativas de la app, sin licencia propia: las cartas y su arte siguen siendo
de sus titulares (arriba) y no se ofrecen para otro uso.

**Símbolos de energía.** Los diez símbolos que se ven en los costes, la
debilidad y el texto de las cartas están **trazados en vectores a partir de las
cartas impresas** (método y medidas en
[datos de cartas](datos-tcg.md#símbolos-de-energía-origen-y-medida)); en el
repositorio solo hay las curvas (`tcg_symbol_paths.dart`), ninguna imagen de
carta. Antes de trazarlos se buscó un juego de símbolos con licencia compatible
y no existe uno fiel: el código de TCGdex es MIT pero no incluye iconos de tipo;
PokéDings y Essentiarum son tipografías de aficionados que reproducen los
símbolos oficiales (no son un permiso de The Pokémon Company); los iconos de game-icons.net (CC BY 3.0) son genéricos, no los de
la carta; Bulbapedia y PokeAPI sirven el arte de Nintendo. El diseño de los
símbolos es **© Nintendo / Creatures / GAME FREAK / The Pokémon Company** (como
el resto de la carta); se reproducen para identificar el tipo de energía, igual
que los sprites, y no se afirma ninguna licencia sobre ellos. La fase de cada
carta se comprueba con la línea evolutiva de [PokeAPI](https://github.com/PokeAPI/pokeapi)
(BSD-3-Clause).

## Sprites

Los sprites de Pokémon, objetos, Balls, tipos y cintas son **© Nintendo /
Game Freak / The Pokémon Company**. **No se empaquetan** con la app ni están en
este repositorio: la app los descarga bajo demanda de GitHub, cada fuente en un commit
fijo (índice en `apps/pkarktools/lib/data/sprites/sprite_manifest.g.dart`), y
los guarda en su caché:

* **Pokémon**: iconos de caja de Pokémon HOME del repositorio de sprites de
  Smogon / Pokémon Showdown ([smogon/sprites](https://github.com/smogon/sprites),
  carpeta `src/minisprites/pokemon/home`; para las formas especiales que no
  están ahí, archivos sueltos del mismo commit en
  `src/_uncategorized/canonical/home`, `src/champions` y `src/previews/gen9`).
  El código de ese repositorio es MIT; los sprites son de Nintendo / Game
  Freak / The Pokémon Company (solo se usan iconos y renders de los juegos
  —HOME y Pokémon Champions—, no los sprites hechos por la comunidad).
* **Objetos, Balls, tipos y cintas**: recursos de
  [PKHeX](https://github.com/kwsch/PKHeX) (`PKHeX.Drawing.*`).
* **Medallas de gimnasio** (2.5): [PokeAPI/sprites](https://github.com/PokeAPI/sprites),
  carpeta `sprites/badges`, commit `d7b009d97244ac1454f6ef44ed808ad5b9f8edab`. El
  repositorio no declara licencia (GitHub: «NOASSERTION») y sus imágenes son ©
  Nintendo / Game Freak / The Pokémon Company, como el resto: no se empaquetan, se
  descargan bajo demanda y solo se usan los archivos 1–50. Los archivos no llevan
  nombre, así que la correspondencia (`apps/pkarktools/lib/data/sprites/badge_icons.dart`)
  se comprobó **a la vista, una por una**, contra el orden de gimnasios de cada región y
  la vuelve a comprobar `test/badge_icons_test.dart`: Kanto 1–8 (Roca, Cascada, Trueno,
  Arcoíris, Alma, Pantano, Volcán, Tierra), Johto 9–16 (Céfiro, Colmena, Planicie, Niebla,
  Tormenta, Mineral, Glaciar, Dragón), Hoenn 17–24 (Piedra, Puño, Dinamo, Calor,
  Equilibrio, Pluma, Mente, Lluvia), Sinnoh 25–32 (Lignito, Bosque, Adoquín, Ciénaga,
  Reliquia, Mina, Carámbano, Faro), Teselia 33–42 (Trío, Base, Ponzoña, Élitro, Voltio,
  Temblor, Jet, Candelizo, Leyenda, Ola) y Kalos 43–50 (Insecto, Muro, Lid, Hoja, Voltaje,
  Hada, Psique, Iceberg). La carpeta tiene además otras imágenes (cristales Z de
  Alola, 61–69 sin identificar con certeza, y las ocho de Paldea, 70–77) que **no** se
  usan: Alola no tiene medallas, Galar no tiene archivos fiables y ni Galar ni Paldea
  tienen un campo de medallas verificable en el save. Los nombres en español son los
  de [WikiDex](https://www.wikidex.net/) y los textos de los juegos.

Ver [Iconos](usuario/iconos.md).

## Datos del Pokéwalker

Las rutas del Paseo (vatios para desbloquearlas, tipos ventajosos, pasos y pesos
de cada Pokémon y objeto) vienen de «Pokéwalker Information» de Altissimo1
([altissimo1.github.io](https://altissimo1.github.io/Main-Series/HGSS/pokewalker.html),
repositorio [Altissimo1/altissimo1.github.io](https://github.com/Altissimo1/altissimo1.github.io),
GPL-3.0, commit 2203b855), cruzadas con PKHeX (especies, niveles, género y
movimientos). Las reglas del combate del Pokéradar y de la captura se
documentan según «Pokéwalker Battle Mechanics» de The Cave of Dragonflies y
Bulbapedia; no se copia código ni texto. Ver [Paseo](usuario/paseo.md).

## Marcas

Pokémon y los nombres de personajes son marcas de Nintendo, Creatures Inc. y
GAME FREAK inc. Este proyecto no está afiliado a ellos y no distribuye ROMs,
claves, sprites ni otro contenido de los juegos. Los nombres de juegos,
especies, movimientos y objetos se usan para identificar los datos de los
saves.

## Logo

El logo (`apps/pkarktools/assets/branding/` y los iconos de la app de cada
plataforma) es **propiedad del autor del proyecto**; los derivados se generan
con `tool/gen_branding.py` desde el original (en `.ref/branding/`, fuera del
repositorio). El repositorio no indica hoy bajo qué licencia se puede
reutilizar el logo por separado; ver la nota correspondiente en
[Publicación](publicacion.md#licencia-gpl-3-y-tiendas).

## GPL-3.0 y las tiendas de apps

Hay un conflicto conocido y documentado públicamente entre la GPL y los
términos de uso de la App Store de Apple. Los hechos técnicos relevantes para
este proyecto están en [Publicación › Licencia GPL-3 y
tiendas](publicacion.md#licencia-gpl-3-y-tiendas).
