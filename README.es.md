<p align="center">
  <img src="apps/pkarktools/assets/branding/logo_256.png" width="160" alt="Logo de PKArkTools">
</p>

<h1 align="center">PKArkTools</h1>

<p align="center">
  <b>El Arca de tus partidas guardadas: copias versionadas, lector y editor para todas las generaciones, en todos tus dispositivos.</b>
</p>

<p align="center">
  <a href="https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools.apk"><img src="https://img.shields.io/badge/Android-APK-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Descargar para Android (APK)"></a>
  <a href="https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools-windows-setup.exe"><img src="https://img.shields.io/badge/Windows-instalador-0078D4?style=for-the-badge&logo=windows&logoColor=white" alt="Descargar para Windows (instalador)"></a>
  <a href="https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools-macos.dmg"><img src="https://img.shields.io/badge/macOS-DMG-111111?style=for-the-badge&logo=apple&logoColor=white" alt="Descargar para macOS (DMG)"></a>
  <a href="https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools-linux-x64.tar.gz"><img src="https://img.shields.io/badge/Linux-tar.gz-FCC624?style=for-the-badge&logo=linux&logoColor=black" alt="Descargar para Linux (tar.gz)"></a>
  <a href="docs/usuario/instalar.md#iphone-y-ipad-con-altstore"><img src="https://img.shields.io/badge/iPhone%20%2F%20iPad-AltStore-0A84FF?style=for-the-badge&logo=apple&logoColor=white" alt="Instalar en iPhone / iPad con AltStore (.ipa)"></a>
</p>

<p align="center">
  <b>⬇ <a href="https://rodriqe.github.io/PKArkTools/">Página de descargas</a></b> (detecta tu dispositivo) · <a href="https://github.com/Rodriqe/PKArkTools/releases">Todos los releases</a> · <a href="docs/usuario/instalar.md#iphone-y-ipad-con-altstore">Guía para iPhone / iPad</a> · <a href="#instalar">Notas de instalación</a>
</p>

<p align="center">
  <a href="docs/media/pkarktools-demo.mp4"><img src="docs/media/pkarktools-demo.webp" width="600" alt="Vista previa animada: el Arca, las cajas, la Dex, la Dex viviente, las cintas y las herramientas competitivas"></a><br>
  <sub>▶ <a href="docs/media/pkarktools-demo.mp4">Ver la demostración completa (52 s, MP4, interfaz en inglés)</a> · <a href="#demostración">qué muestra</a></sub>
</p>

<p align="center">
  <a href="https://github.com/Rodriqe/PKArkTools/actions/workflows/ci.yml"><img src="https://github.com/Rodriqe/PKArkTools/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/licencia-GPL--3.0-blue.svg" alt="Licencia: GPL-3.0"></a>
  <img src="https://img.shields.io/badge/plataformas-Android%20%7C%20iOS%20%7C%20macOS%20%7C%20Windows%20%7C%20Linux-lightgrey" alt="Plataformas">
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter" alt="Flutter 3.47"></a>
</p>

<p align="center">
  <a href="README.md">English</a> · <b>Español</b>
</p>

> [!IMPORTANT]
> **Descargo de responsabilidad.** PKArkTools es un **proyecto de fans** no
> oficial y sin ánimo de lucro. **PKArkTools no está afiliado a Nintendo, The
> Pokémon Company ni Game Freak**, ni respaldado o patrocinado por ellos ni por
> Creatures Inc. Pokémon y
> los nombres relacionados son marcas de sus respectivos dueños. Ni la app ni
> este repositorio incluyen **ROMs, BIOS, claves de consola ni sprites** (los
> iconos se descargan opcionalmente bajo demanda, ver
> [Iconos](docs/usuario/iconos.md)). Úsalo **solo con tus propios saves**, de
> juegos que tengas.

<p align="center">
  <img src="docs/screenshots/v2/mac_02_arca_colores.png" width="100%" alt="El Arca en macOS">
</p>

## Qué es

Cada save que importas entra en **el Arca**: una carpeta que eliges **tú**,
donde cada copia se guarda **inmutable y versionada**, junto a un `.json`
legible con su juego, entrenador, fecha y SHA-256. El archivo original no se
toca nunca. Desde ahí ves el historial de cada partida, comparas copias, lees
y editas todo lo que hay dentro de un save y exportas un archivo verificado de
vuelta a tu consola o emulador.

Sin cuentas, sin servidores, sin telemetría: pon el Arca en iCloud Drive,
Google Drive, OneDrive, Dropbox o Syncthing y todos tus dispositivos la
comparten.

## Novedades de la 2.6

- **Combate › TCG**: Combate tiene ahora un selector **Champions / TCG** (Champions es Combate de siempre). **TCG** muestra el Juego de Cartas Coleccionables Pokémon en el formato Estándar vigente: el **Top** de mazos más jugados de los torneos recientes con su porcentaje de victorias y de uso, los **Ganadores** de cada torneo, la lista completa de cada mazo con sus cartas, cualquier carta en grande con sus ataques, su texto y los símbolos de energía reales, y **Copiar lista** para importarla en Pokémon TCG Live. Se actualiza cada día con Limitless y TCGdex. [Guía](docs/usuario/competitivo.md#tcg-jcc-pokémon) · [datos y fuentes](docs/datos-tcg.md).

| Top de mazos | Lista de un mazo |
|---|---|
| <img src="docs/screenshots/es/v29-1-tcg-top.png" alt="Combate › TCG: los mazos más jugados con su porcentaje de victorias y de uso"> | <img src="docs/screenshots/es/v29-2-tcg-mazo.png" alt="La lista de un mazo: cartas de Pokémon, Entrenador y Energía con sus copias"> |

## Novedades de la 2.5

- **Uso diario**: selecciona varios Pokémon a la vez (pulsación larga, o Mayús/Cmd/Ctrl + clic) para moverlos, duplicarlos, enviarlos a otra partida, exportarlos a Showdown, ordenarlos, liberarlos o evolucionarlos; evoluciones por intercambio, atajos de la mochila y medallas. [Guía](docs/usuario/editor.md).
- **Legalizar en un toque**: arregla un Pokémon con un encuentro real del juego de la partida, muestra el *antes / después* y guarda una copia nueva; **Crear desde un set de Showdown** arma un Pokémon legal desde el texto pegado. [Guía](docs/usuario/legalizar.md).
- **Tu colección**: un Banco de Pokémon con cajas con nombre sin límite, variantes vinculadas, una Living Dex con lo que ya tienes y el Salón de la Fama, desde el botón **Colección** de la cabecera del Arca. [Guía](docs/usuario/coleccion.md).
- **Herramientas de juego**: Guardería y huevos, RNG, equipos por QR, Nuzlocke y *Dónde atrapar*, y eventos del mundo. [Guía](docs/usuario/herramientas-juego.md).
- Una app más fluida: animación de arranque, navegación con fundidos y deslizamientos y ninguna pantalla vacía.

<p align="center"><img src="docs/screenshots/es/v25-arca-header.png" width="100%" alt="El Arca con la cabecera nueva: Colección, PokéWalker e Importar"></p>

| Edición en lote | Legalizar (antes / después) | Crear desde un set |
|---|---|---|
| <img src="docs/screenshots/es/v25-1-seleccion.png" alt="Edición en lote: cuatro Pokémon elegidos, con la barra de acciones"> | <img src="docs/screenshots/es/v26-2-antes-despues.png" alt="Legalizar: lo que se mantiene y lo que cambia, antes de guardar"> | <img src="docs/screenshots/es/v26-4-set.png" alt="Crear desde un set de Showdown, con comprobación legal"> |

| Banco | Guardería y huevos | Nuzlocke |
|---|---|---|
| <img src="docs/screenshots/es/v27-1-banco.png" alt="Banco: cajas con nombre dentro del Arca"> | <img src="docs/screenshots/es/v28-1-guarderia.png" alt="Guardería: un huevo legal a partir de dos padres"> | <img src="docs/screenshots/es/v28-4-nuzlocke.png" alt="Nuzlocke: encuentros y caja de caídos"> |

## Novedades de la 2.4

- **PokéWalker (HeartGold / SoulSilver)**: el Pokéwalker en tu teléfono. Elige una partida HGSS del Arca, un Pokémon y una ruta, camina, gasta los vatios en el Poké Radar y la búsqueda de objetos, y al volver se escribe una **copia nueva** de la partida con el Pokémon actualizado, las capturas y los objetos. Se abre desde el botón **PokéWalker** de la cabecera del Arca. [Guía](docs/usuario/paseo.md).

<p align="center"><img src="docs/screenshots/v2.4/01_arca_header_pokewalker.png" width="100%" alt="El Arca con el botón PokéWalker en la cabecera"></p>

| Nuevo paseo (solo HGSS) | Paseo en curso | Resumen del paseo |
|---|---|---|
| <img src="docs/screenshots/v2.4/phone_01_new_walk.png" alt="Nuevo paseo con el aviso de HeartGold/SoulSilver"> | <img src="docs/screenshots/v2.4/phone_02_walk.png" alt="Paseo con pasos, vatios y capturas"> | <img src="docs/screenshots/v2.4/phone_03_summary.png" alt="Resumen: Pokémon, capturas y objetos"> |

## Novedades de la 2.3

- **Competitivo › Top**: los 50 Pokémon más usados y 20 equipos del Top 8 de la regulación vigente (estadísticas de Smogon, Limitless VGC), actualizados a diario; envía cualquiera a la calculadora de daño, la de estadísticas o *Mis equipos*.
- **Calculadora de estadísticas**: deslizadores 0–32 por estadística (muescas hápticas en el móvil), número de puntos editable y objetivos de reparto (superar, sobrevivir, KO).
- **Chips de símbolo de origen** en el editor, **Living Dex en Colosseum y XD** e insignias de evento / oscuro / variocolor más claras en las cajas.
- **2.3.1–2.3.5**: las filas de equipo muestran objeto, habilidad, naturaleza y movimientos con su tipo; el editor de miembro añade la descripción del objeto, el aviso de tope *Puntos 66/66 · 0 libres* y los botones de rol de **Sets sugeridos** (según uso en torneos o Smogon); los selectores de objeto y las fichas de la calculadora de daño muestran la descripción; el Top usa el uso en torneos (Limitless) al inicio de una regulación nueva; la forma Battle Bond de Greninja tiene su icono en la Dex.
- **2.3.6–2.3.7**: iconos correctos para formas regionales y especiales (de Hisui, de Alola, Megas…), iconos de megapiedras en los selectores de objeto y la habilidad de la Mega como *Base → Mega (Mega)* en la lista del equipo y el editor.

| Top | Deslizadores y objetivos | Cobertura del equipo |
|---|---|---|
| <img src="docs/screenshots/v2.3/01_top.png" alt="Top"> | <img src="docs/screenshots/v2.3/02_stats_sliders_targets.png" alt="Stat calculator"> | <img src="docs/screenshots/v2.3/04_team_coverage.png" alt="Coverage"> |
| **Orden de velocidad** | **Seguimiento de cintas** | **Búsqueda global** |
| <img src="docs/screenshots/v2.3/05_speed_order.png" alt="Speed order"> | <img src="docs/screenshots/v2.3/06_ribbon_tracking.png" alt="Ribbon tracking"> | <img src="docs/screenshots/v2.3/08_global_search.png" alt="Global search"> |
| **Ruta** | **Dex combinada** | **Chips de origen** |
| <img src="docs/screenshots/v2.3/07_ribbon_route.png" alt="Route"> | <img src="docs/screenshots/v2.3/09_dex_all_saves.png" alt="Combined Dex"> | <img src="docs/screenshots/v2.3/12_editor_origin_chips.png" alt="Origin chips"> |
| **Marcas en cajas** | **Living Dex en Colosseum** | **En el móvil** |
| <img src="docs/screenshots/v2.3/10_box_marks_shiny.png" alt="Box marks"> | <img src="docs/screenshots/v2.3/13_living_dex_colosseum.png" alt="Living Dex Colosseum"> | <img src="docs/screenshots/v2.3/phone_02_stats_sliders.png" alt="Phone stats"> <img src="docs/screenshots/v2.3/phone_01_top.png" alt="Phone top"> |


| Equipo | Editor de miembro | Calculadora de daño con objetos |
|---|---|---|
| <img src="docs/screenshots/v2.3.5/01_team_list.png" alt="Team list with items and typed moves"> | <img src="docs/screenshots/v2.3.5/02_member_editor.png" alt="Member editor: item description, points cap and suggested sets"> | <img src="docs/screenshots/v2.3.5/04_damage_calculator.png" alt="Damage calculator with item names and descriptions"> |
| **Top por torneos** | **Greninja Battle Bond** | **Móvil: equipo, editor, selector de objeto** |
| <img src="docs/screenshots/v2.3.5/05_top_tournaments.png" alt="Top: usage in M-D tournaments (Limitless)"> | <img src="docs/screenshots/v2.3.5/06_dex_greninja_bond.png" alt="Dex: Greninja with its Battle Bond form"> | <img src="docs/screenshots/v2.3.5/phone_01_team_list.png" width="32%" alt="Phone team list"> <img src="docs/screenshots/v2.3.5/phone_02_member_editor.png" width="32%" alt="Phone member editor"> <img src="docs/screenshots/v2.3.5/phone_03_item_picker.png" width="32%" alt="Phone item picker"> |

## Novedades de la 2.2

- **Seguimiento de cintas**: Ribbon Hunter → *Mi seguimiento* sigue tus propios Pokémon entre partidas y transferencias, con cuadrícula de cintas, ruta por los juegos y la siguiente cinta que conseguir.
- **Competitivo**: cobertura y debilidades del equipo, y orden de velocidad (nivel 50, Pañuelo Elegido, Viento Afín, Espacio Raro).
- **Arca**: búsqueda global en todas las partidas (especie, variocolor, nivel, objeto, cinta, juego, evento, oscuro) y Pokédex combinada «Todas mis partidas».
- Los **Pokémon de evento** se marcan en verde cuando coincide una distribución real; la marca de oscuro ahora es una llama negra; descripciones de habilidades en español.

## Novedades de la 2.1: Competitivo (Pokémon Champions)

<p align="center">
  <img src="docs/screenshots/v2.1/04_damage_calculator.png" width="100%" alt="Calculadora de daño: Cometa Draco de Garchomp contra Incineroar, con las 16 tiradas y la probabilidad de KO">
</p>

**Una pestaña Competitivo para Pokémon Champions**, siempre con la
regulación vigente (se actualiza sola; sin selector). La **calculadora de
daño** da el rango de daño, las 16 tiradas, la **probabilidad de KO** y el
texto habitual, en dobles o individuales con clima, campo, pantallas,
críticos, ataques a varios objetivos, Refuerzo, cambios de estadística y
estado; está portada del mod de Champions de Pokémon Showdown y coincide con
él **tirada a tirada** en 317 casos de referencia. La **calculadora de
estadísticas** usa las reglas de Champions (nivel 50, puntos de estadística,
Megas) y carga un Pokémon de tus partidas o un set de Showdown. **Mis
equipos** guarda tus equipos en tu Arca, en `Competitive/Teams/`,
comprobados con las reglas del formato, y los exporta a Showdown o `.json`.
La pantalla de **formato oficial** también está aquí.
[Guía de Competitivo](docs/usuario/competitivo.md).

| Competitivo | Estadísticas de Champions | Mis equipos |
|---|---|---|
| <img src="docs/screenshots/v2.1/01_competitive.png" alt="Pestaña Competitivo"> | <img src="docs/screenshots/v2.1/03_champions_stats.png" alt="Calculadora de estadísticas de Champions con puntos"> | <img src="docs/screenshots/v2.1/05_my_teams.png" alt="Mis equipos guardados en el Arca"> |

También en la 2.1: los **Pokémon oscuros** de Colosseum y XD llevan una
marca morada en el equipo y las cajas
([captura](docs/screenshots/v2.1/06_shadow_mark.png)), cada release incluye
un **`.ipa` para AltStore**, los datos de Champions salen de las **fuentes
oficiales** del juego y la calculadora de stats clásica sale del editor. En
el teléfono, **Actividad** pasa a un botón de la cabecera del Arca.

## Novedades de la 2.0

<p align="center">
  <img src="docs/screenshots/v2.0/07_transfer.png" width="100%" alt="Transferir Pokémon de Ultrasol a Escarlata, con el aviso de HOME y la opción de llevarlo a Alola">
</p>

**Transferir Pokémon entre partidas.** Un «HOME local»: mueve (por defecto) o
copia Pokémon de una partida del Arca a otra, aunque sean de generaciones
distintas, con las reglas reales de la Cápsula del Tiempo, Pal Park, Poké
Transfer, Poké Transporter, Pokémon Bank y Pokémon HOME, y una vista previa de
qué cambia y de la legalidad en el destino (cada salto se valida contra
PKHeX). La app solo puede garantizar la continuidad **hasta Alola** (Gen 7): a
partir de ahí, el rastreador de HOME lo genera la app, no los servidores de
HOME, así que recomendamos no subir esos Pokémon a HOME. La ruta recomendada a
Switch: transferir con la app hasta Sol/Luna o Ultrasol/Ultraluna (**Llevar hasta
Alola y continuar con Banco/HOME**) y seguir con Pokémon Bank → Pokémon HOME
oficiales. Un **detector de clones de HOME** (Ajustes) encuentra Pokémon que
comparten rastreador. [Guía de transferencias](docs/usuario/transferir.md).

| Eventos | Crear desde un evento | Living Dex |
|---|---|---|
| <img src="docs/screenshots/v2.0/01_events_explorer.png" alt="Explorador de eventos del Regalo Misterioso"> | <img src="docs/screenshots/v2.0/02_create_from_event.png" alt="Crear a Zeraora desde su regalo de HOME"> | <img src="docs/screenshots/v2.0/06_living_dex_summary.png" alt="Resumen de la Living Dex: lo que no se generó y por qué"> |

**Eventos del Regalo Misterioso y Living Dex.** Toda la base de eventos de
PKHeX (2922 regalos, Gen 3 a 9) con filtros por juego, generación, año, región,
idioma, variocolor y distribución; crea cualquier Pokémon de evento en una
partida compatible con tus datos de entrenador (0 inválidos de 5830 en PKHeX)
y recibe tarjetas WC6/WC7 en la bandeja del juego. **Generar Living Dex en la
partida actual**: normal o variocolor, un Pokémon legal de cada especie y forma
de un encuentro real de esa versión, con tu OT/ID, aviso antes de sobrescribir
las cajas y un resumen de las formas que quedan fuera y por qué (0 inválidos de
16938 en PKHeX). Los Pokémon de evento y de la Living Dex sobreviven a las
transferencias. [Eventos](docs/usuario/eventos.md) ·
[Living Dex](docs/usuario/living-dex.md).

| Formato oficial | Tarjeta para compartir |
|---|---|
| <img src="docs/screenshots/v2.0/08_official_format.png" alt="Formato oficial: regulación de Pokémon Champions"> | <img src="docs/screenshots/v2.0/11_share_card.png" alt="Tarjeta para compartir"> |

**Herramientas.** Importa y exporta texto de **Pokémon Showdown**, **ordenar cajas** (Pokédex,
tipo, generación, living dex, nivel, variocolor) con vista previa y un solo
deshacer y una **tarjeta para compartir**.
[Guía de herramientas](docs/usuario/herramientas.md).

**Pokémon oscuros** en Colosseum y XD: créalos como los capturaría el juego
(PID/IV del RNG de GameCube respetando los bloqueos del equipo), cambia el
medidor del corazón, purifícalos o revierte la purificación. Las builds de
**macOS** van firmadas con Developer ID y notarizadas por Apple.

## Novedad de la 1.1: Ribbon Hunter

<p align="center">
  <img src="docs/screenshots/ribbons/03_guide_bulbasaur.png" width="100%" alt="Ribbon Hunter: ruta de Bulbasaur de Rojo Fuego/Verde Hoja a Escarlata/Púrpura">
</p>

Una **guía de cintas para cada especie**: eliges cualquier Pokémon (especie y
forma) y ves **todas las cintas que puede ganar un mismo ejemplar**, juego a
juego, desde su origen más antiguo posible (Pokémon XD y Colosseum incluidos)
hasta Escarlata/Púrpura (la ruta para convertirlo en **Ribbon Master**): cómo
conseguir cada una en una línea, su requisito,
cuándo transferir (el Parque Compi, el Banco y HOME son de ida), cuándo
aparece una forma regional, qué no se puede conseguir hoy (eventos, servicios
en línea cerrados) y qué marcas puede llevar. Un **ranking por niveles** agrupa las
especies según el máximo de cintas que pueden ganar (al entrar en un nivel se
ven todas), tus ejemplares
muestran lo que les falta y la guía se copia como texto para foros o se guarda
como imagen. La ruta de cada especie y forma está comprobada con el verificador
de cintas de PKHeX: **0 contradicciones** en 1333 especies y formas.
[Guía de Ribbon Hunter](docs/usuario/ribbon-hunter.md).

## Novedad de la 1.1: juegos de GameCube, Nintendo 64 y Wii

<p align="center">
  <img src="docs/screenshots/gamecube/03_xd_shadow_pokemon.png" width="100%" alt="Pokémon XD: un Pokémon oscuro con su id oscuro y medidor de corazón">
</p>

**Pokémon Colosseum** y **Pokémon XD: Tempestad Oscura** (`.gci` de Dolphin o
imágenes completas de Memory Card) se leen y se escriben con sus Pokémon
oscuros (id oscuro, medidor de corazón, *Marcar como purificado* con la Cinta
Nacional), Strategy Memo y bolsa. Se suman los juegos de almacenamiento:
**Pokémon Stadium** y **Stadium 2** (N64), **Pokémon Box: Rubí y Zafiro**
(GameCube), **Pokémon Battle Revolution** y **My Pokémon Ranch** (Wii). Cada
ejemplar aparece en la Dex y en «Tus ejemplares» de Ribbon Hunter: un
purificado ya cuenta su Cinta Nacional. Cómo exportar cada save:
[guía de importación](docs/usuario/importar.md); límites conocidos:
[formatos](docs/formatos.md#limitaciones-conocidas).

## Novedad de la 1.0: la Dex

<p align="center">
  <img src="docs/screenshots/dex/02_species_charizard.png" width="100%" alt="Dex: Charizard con sus Megaevoluciones y Gigamax desbloqueadas">
</p>

Una **Pokédex global de todas tus partidas**: las 1025 especies se llenan con
todo lo registrado o capturado en cualquier juego del Arca (silueta, vista,
capturada, ✦ variocolor). Cada especie tiene una ficha de datos objetivos
(tipos, estadísticas base, habilidades, género, métodos de evolución, formas,
juegos), dónde la has visto o capturado y **cada ejemplar que tienes**, a un
toque de su caja. Las **Megaevoluciones, Gigamax, Regresión primigenia y Ultra
Necrozma** se desbloquean —normal y variocolor por separado— solo con un
ejemplar que las habilite en un juego donde existen (un Charizard variocolor
con factor Gigamax en Espada desbloquea Charizard Gigamax variocolor).
Progreso por generación, región y juego, filtros, buscador y **living dex**
opcional. Se indexa en segundo plano y se cachea: abre al instante.
[Guía de la Dex](docs/usuario/dex.md).

## Funcionalidades

**Arca y copias versionadas**
* Una carpeta por partida con la **última versión a la vista**, con el nombre
  que espera el juego (`main`, `SaveData.bin`, `Pokémon Esmeralda.sav`…) y
  lista para copiar, más un `historial/` de copias inmutables
  (`fecha_hora_hash.sav`), sin duplicados (SHA-256) y verificadas en cada
  lectura.
* **Carpetas por juego** opcionales que hacen de bandeja de entrada: deja un
  save en `PKArkTools/<Juego>/` y se archiva solo con su entrenador.
* Historial por partida con origen (archivo, carpeta, editor, ejemplo), notas
  y marca de «más reciente»; restaurar o exportar cualquier copia; actividad.
* **Comparar copias**: qué cambió entre dos copias — entrenador, Pokémon que
  entraron, salieron, cambiaron (campo a campo) o se movieron, inventario y
  Pokédex.
* Exportar / restaurar el Arca completa como **zip** con manifiesto.

**Tu carpeta, multi-dispositivo**
* El Arca vive en la carpeta que eliges (o en la carpeta local de la app), con
  acceso persistente en todas las plataformas (bookmarks en Apple, Storage
  Access Framework en Android).
* Varios dispositivos pueden escribir en la misma carpeta sincronizada:
  nombres únicos, detección de copias en conflicto y archivos de la nube aún
  no descargados, índice reconstruible en cualquier momento (**Reindexar**) y
  adopción de saves copiados a mano.

**Importar desde cualquier sitio**
* Archivos sueltos o carpetas enteras (importación en bloque con resumen
  previo): emuladores de GB/GBA/DS (`.sav`/`.srm` crudos, `.dsv` de DeSmuME,
  pies RTC), emuladores de Switch (Yuzu/Eden/Sudachi/Citron, Ryujinx) y sus
  ports de Android, Dolphin (`.gci` e imágenes de Memory Card de
  Colosseum/XD), volcados de cartucho y copias de **Checkpoint / JKSM**
  ([guía de importación](docs/usuario/importar.md)).
* Detección por contenido (tamaño, estructura, checksums), nunca por la
  extensión; ROMs, claves y otros archivos se ignoran sin abrirse.

**Lectura de todas las generaciones**
* Todos los juegos principales de Rojo/Azul a Leyendas Z-A: entrenador,
  equipo, cajas, tiempo de juego, dinero, medallas y estado de los checksums.
* GameCube, N64 y Wii: Colosseum y XD (Pokémon oscuros, Strategy Memo),
  Stadium 1/2, Box: Rubí y Zafiro, Battle Revolution y My Pokémon Ranch.

**Editor**
* Borrador con deshacer/rehacer; no se escribe nada hasta **Guardar en el
  Arca** (copia nueva) o **Exportar** (se relee y verifica antes de escribir).
* **Pokémon**: especie y forma, apodo, nivel/EXP, naturaleza (y menta),
  habilidad, objeto, movimientos y PP, IVs/EVs (AVs, GVs) con presets,
  variocolor (PID/EC regenerados), género, amistad, Ball, OT/TID/SID, idioma y
  teratipo; estadísticas en vivo.
* **Cajas** con arrastrar y soltar, **entrenador**, **inventario**,
  **Pokédex** (visto / capturado / género / variocolor / formas), **eventos**
  con nombre, **cintas y marcas**, **origen** (juego, lugar, fecha, OT).
* Pokémon sueltos `.pk1` … `.pk9`, `.pb7`, `.pb8`, `.pa8`, `.pa9`.
* **Edición diaria y legalizar**: selección múltiple en las cajas (mover, duplicar, enviar a otra partida, liberar, evolucionar), **Legalizar** con pantalla de antes/después y **Crear desde un set de Showdown**.

**Eventos, Living Dex y transferencias**
* Explorador de eventos del Regalo Misterioso y **crear desde un evento**;
  importar y exportar tarjetas; recibir tarjetas WC6/WC7 en la bandeja del juego.
* **Living Dex** en la partida actual (normal o variocolor).
* **Transferir Pokémon** entre partidas de cualquier generación (mover o
  copiar), con vista previa de legalidad y detector de clones de HOME.

**Herramientas**
* Importar/exportar Pokémon Showdown, ordenar cajas y tarjeta para compartir.
* Pestaña **Competitivo** de Pokémon Champions: formato oficial, calculadora
  de estadísticas con puntos, calculadora de daño (exacta frente a Showdown) y
  equipos guardados en el Arca.
* **Combate › TCG**: el Juego de Cartas Coleccionables Pokémon en el formato
  Estándar vigente: mazos más jugados y ganadores de torneos, la lista de cada
  mazo con sus cartas, detalle de carta en grande y **Copiar lista** para
  Pokémon TCG Live.
* Pokémon oscuros de Colosseum y XD.
* **Tu colección**: Banco de Pokémon, variantes vinculadas, Living Dex con lo que tienes y Salón de la Fama; **herramientas de juego**: Guardería y huevos, RNG, equipos por QR, Nuzlocke y eventos del mundo.

**Legalidad**
* Avisos portados de las reglas y tablas de encuentros de PKHeX.Core
  (movimientos, estadísticas, habilidades, Balls, variocolor bloqueado, lugar
  y nivel de encuentro), con explicación e «Intentar corregir».

**Saves dañados**
* Diagnóstico de checksums por bloque y **reparar checksums** al exportar
  ([guía](docs/usuario/reparar-checksums.md)).

**Aspecto**
* **Iconos** de especies, objetos, Balls y cintas **descargados bajo demanda**
  (opcional, en caché, reanudable): el único acceso a red de la app.
* Tarjetas con **colores por versión** (las parejas en diagonal), temas claro
  y oscuro, español e inglés.

## Juegos soportados

| Juegos | Plataforma | Lectura | Escritura | Extra |
|---|---|:-:|:-:|---|
| Rojo / Azul / Amarillo (int. y JP) | Game Boy | ✅ | ✅ | Pokédex, mochila + PC, eventos en crudo, `.pk1` |
| Oro / Plata / Cristal (int., JP y coreano) | Game Boy Color | ✅ | ✅ | Pokédex, eventos con nombre, `.pk2` |
| Rubí / Zafiro, Esmeralda, Rojo Fuego / Verde Hoja | GBA | ✅ | ✅ | Pokédex, eventos, cintas, encuentros salvajes, `.pk3` |
| Colosseum, XD: Tempestad Oscura | GameCube | ✅ | ✅ | Pokémon oscuros, Strategy Memo, bolsa, encuentros, `.gci` / Memory Card, `.ck3`/`.xk3` |
| Stadium, Stadium 2 | Nintendo 64 | ✅ | ✅ | cajas, equipos registrados (solo lectura), `.pk1`/`.sk2` |
| Box: Rubí y Zafiro | GameCube | ✅ | ✅ | 1500 huecos, `.gci` / Memory Card |
| Battle Revolution, My Pokémon Ranch | Wii | ✅ | ✅ | equipo y cajas (BR), cajas del rancho, `.bk4`/`.rk4` |
| Diamante / Perla, Platino, Oro HeartGold / Plata SoulSilver | DS | ✅ | ✅ | Pokédex + género, eventos, cintas, legalidad de encuentros completa, `.pk4` |
| Negro / Blanco, Negro 2 / Blanco 2 | DS | ✅ | ✅ | Pokédex + género/variocolor, eventos, cintas, encuentros, `.pk5` |
| X / Y, Rubí Omega / Zafiro Alfa | 3DS | ✅ | ✅ | Pokédex con formas, eventos, cintas, encuentros, `.pk6` |
| Sol / Luna, Ultrasol / Ultraluna | 3DS | ✅ | ✅ + MemeCrypto | Pokédex, eventos, cintas, encuentros, `.pk7` |
| Let's Go, Pikachu! / Eevee! | Switch | ✅ | ✅ + AVs | Pokédex, eventos, `.pb7` |
| Espada / Escudo | Switch | ✅ | ✅ | Pokédex de Galar y DLC, bloques con nombre, cintas y marcas, `.pk8` |
| Diamante Brillante / Perla Reluciente | Switch | ✅ | ✅ | Pokédex con formas, eventos, cintas, `.pb8` |
| Leyendas Pokémon: Arceus | Switch | ✅ | ✅ + GVs | Pokédex de Hisui por forma, bloques con nombre, `.pa8` |
| Escarlata / Púrpura | Switch | ✅ | ✅ + teratipo | Pokédex de Paldea, Kitakami y Arándano, `.pk9` |
| Leyendas Pokémon: Z-A | Switch | ✅ | ✅ | Pokédex de Luminalia e Hiperespacio, `.pa9` |

Novedades de la 2.0 por juego: **Living Dex** en todos los juegos principales
de Rojo/Azul a Leyendas: Z-A; **crear desde un evento** en Gen 3–9 (Let's Go,
Leyendas: Arceus y Z-A incluidos); **transferir** entre todos por las rutas
reales (Colosseum/XD solo envían Pokémon purificados; Z-A solo recibe);
**Pokémon oscuros** en Colosseum y XD.

Detalles, contenedores y limitaciones: [docs/formatos.md](docs/formatos.md).

## Demostración

[**Ver el vídeo de demostración**](docs/media/pkarktools-demo.mp4) (52 s,
1080p, sin audio, interfaz en inglés), generado offscreen con partidas de
ejemplo sintéticas: el Arca con un color por versión y una partida abierta,
cajas con marcas de variocolor, evento y Pokémon Oscuro, el editor con las
etiquetas de origen, la búsqueda global y la Dex combinada, la Dex viviente
(con Colosseum/XD), el seguimiento de cintas con su ruta, las herramientas
competitivas (Top 50, tarjetas de equipo, calculadora de estadísticas,
calculadora de daño y Mis equipos con cobertura) y la tarjeta final. La vista
previa animada de arriba es el vídeo entero, acelerado.

El vídeo se genera con `test/intro_video_test.dart` y
`tool/make_intro_video.sh` (ver
[Desarrollo](docs/desarrollo.md#vídeo-de-demostración)).

## Capturas

| Escritorio | | |
|---|---|---|
| <img src="docs/screenshots/ribbons/02_ranking.png" alt="Ranking por niveles de Ribbon Hunter"> | <img src="docs/screenshots/ribbons/04_guide_alolan_raichu.png" alt="Ribbon Hunter: Raichu de Alola"> | <img src="docs/screenshots/ribbons/06_guide_shadow_origin.png" alt="Ribbon Hunter: origen Pokémon oscuro"> |
| <img src="docs/screenshots/gamecube/02_xd_save.png" alt="Partida de Pokémon XD"> | <img src="docs/screenshots/gamecube/06_ribbon_hunter_purified.png" alt="Ribbon Hunter: ejemplar purificado de Colosseum con la Cinta Nacional"> | <img src="docs/screenshots/storage/06_battle_revolution.png" alt="Pokémon Battle Revolution"> |
| <img src="docs/screenshots/dex/01_grid.png" alt="Cuadrícula de la Dex"> | <img src="docs/screenshots/dex/03_locked_forms.png" alt="Dex: formas especiales bloqueadas"> | <img src="docs/screenshots/dex/05_progress.png" alt="Progreso de la Dex"> |
| <img src="docs/screenshots/v2/mac_03_arca_colores_pareja.png" alt="Arca con colores por versión"> | <img src="docs/screenshots/v2/mac_04_cajas_iconos.png" alt="Cajas"> | <img src="docs/screenshots/v2/mac_05_ficha_iconos.png" alt="Editor de Pokémon"> |
| <img src="docs/screenshots/v2/mac_07_cintas.png" alt="Cintas"> | <img src="docs/screenshots/20_legalidad_detallada.png" alt="Legalidad"> | <img src="docs/screenshots/22_comparar_copias.png" alt="Comparar copias"> |
| <img src="docs/screenshots/24_pokedex_switch.png" alt="Pokédex"> | <img src="docs/screenshots/21_importacion_masiva.png" alt="Importación en bloque"> | <img src="docs/screenshots/v2/mac_01_onboarding_logo.png" alt="Elige tu carpeta"> |
| <img src="docs/screenshots/v2/mac_09_arca_filtros.png" alt="Filtros del Arca"> | <img src="docs/screenshots/android/v2_09_filtros_hoja.png" alt="Android: hoja de filtros"> | <img src="docs/screenshots/ios/v2_pro_10_arca_filtrada.png" alt="iPhone: Arca filtrada"> |

| iPhone | | | Android | | |
|---|---|---|---|---|---|
| <img src="docs/screenshots/ios/v2_pro_02_arca_colores.png" alt="iPhone: Arca"> | <img src="docs/screenshots/ios/v2_pro_05_ficha_iconos.png" alt="iPhone: Pokémon"> | <img src="docs/screenshots/ios/v2_pro_06_origen.png" alt="iPhone: origen"> | <img src="docs/screenshots/android/v2_02_arca_colores.png" alt="Android: Arca"> | <img src="docs/screenshots/android/v2_04_cajas_iconos.png" alt="Android: cajas"> | <img src="docs/screenshots/android/v2_07_cintas.png" alt="Android: cintas"> |

| Android 2.0 | | | | | |
|---|---|---|---|---|---|
| <img src="docs/screenshots/android/v2.0_03_living_dex_button.png" alt="Android: living dex button"> | <img src="docs/screenshots/android/v2.0_06_living_dex_summary.png" alt="Android: living dex summary"> | <img src="docs/screenshots/android/v2.0_07_transfer.png" alt="Android: transfer"> | <img src="docs/screenshots/android/v2.0_02_create_from_event.png" alt="Android: create from event"> | <img src="docs/screenshots/android/v2.0_09_stat_calculator.png" alt="Android: stat calculator"> | <img src="docs/screenshots/android/v2.0_11_share_card.png" alt="Android: share card"> |

| Icono de la app | |
|---|---|
| <img src="docs/screenshots/v2/mac_00_icono.png" width="160" alt="Icono en macOS"> | <img src="docs/screenshots/android/v2_09_lanzador.png" width="160" alt="Lanzador de Android"> |

Todas las capturas usan saves sintéticos.

## Instalar

Lo más rápido: la [página de descargas](https://rodriqe.github.io/PKArkTools/)
elige el archivo adecuado para tu dispositivo. O usa los enlaces directos de
abajo, que siempre apuntan al
[último release](https://github.com/Rodriqe/PKArkTools/releases/latest)
([todos los releases](https://github.com/Rodriqe/PKArkTools/releases),
[CHANGELOG](CHANGELOG.es.md)).

| Plataforma | Descarga | Cómo |
|---|---|---|
| Android | [`PKArkTools.apk`](https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools.apk) | Ábrelo en el teléfono y permite instalar desde ese origen cuando Android lo pida. |
| macOS | [`PKArkTools-macos.dmg`](https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools-macos.dmg) | Ábrelo y arrastra PKArkTools a Aplicaciones. Está firmada y notarizada por Apple, así que se abre con doble clic (si alguna build saliera sin notarizar, las notas del release lo dicen: entonces, la primera vez, **clic derecho → Abrir**). El actualizador de la app usa [`PKArkTools-macos.zip`](https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools-macos.zip). |
| iPhone / iPad | [`PKArkTools-ios.ipa`](https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools-ios.ipa) | Se instala con AltStore y tu propio Apple ID (él lo firma; con un Apple ID gratuito hay que refrescarlo cada 7 días). Paso a paso: [docs/usuario/instalar.md](docs/usuario/instalar.md#iphone-y-ipad-con-altstore). Si eres desarrollador, también puedes compilarla desde el código con Xcode (abajo). |
| Windows | [`PKArkTools-windows-setup.exe`](https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools-windows-setup.exe) (instalador) o [`PKArkTools-windows-x64.zip`](https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools-windows-x64.zip) (portátil) | Descomprime el portátil y abre `PKArkTools.exe`. No está firmado: si SmartScreen avisa, pulsa **Más información → Ejecutar de todas formas**. |
| Linux | [`PKArkTools-linux-x64.tar.gz`](https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools-linux-x64.tar.gz) | Extráelo y ejecuta `PKArkTools/pkarktools` (GTK 3; el selector de carpetas necesita `zenity` o `kdialog`). |

Cada release conserva además los archivos con versión (`PKArkTools-vX.Y.Z.apk`, …); los enlaces
de arriba son copias con nombre fijo que nunca caducan.

Una vez instalada, la app busca versiones nuevas sola (**Ajustes › Acerca de**) y en
Android las instala tras comprobar la firma del APK.

> Las builds de Windows y Linux solo se generan y comprueban en la CI: todavía
> nadie las ha probado en un PC real. Se agradecen los avisos en
> [Issues](https://github.com/Rodriqe/PKArkTools/issues).

## Compilar

Requiere Flutter estable (3.47+):

```bash
git clone https://github.com/Rodriqe/PKArkTools.git
cd PKArkTools
flutter pub get
tool/ci.sh                          # análisis, tests y enlaces de la documentación
cd apps/pkarktools
flutter run                         # o: flutter build apk | macos | ios | windows | linux
```

El repositorio es un workspace de Dart: `packages/pkcore` (núcleo en Dart
puro: detección, lectura, escritura, legalidad) y `apps/pkarktools` (app
Flutter). Ver [Arquitectura](docs/arquitectura.md) y
[Desarrollo](docs/desarrollo.md).

## Tus datos

Los saves no salen de tu dispositivo ni de tu carpeta; el archivo original no
se modifica nunca; cada copia y exportación se verifica (SHA-256 / relectura);
nada se sobrescribe. La app solo hace descargas simples, nunca sube nada: los
iconos (opcional), la comprobación de actualizaciones en GitHub Releases, los datos
de Formato oficial, Top, TCG y eventos publicados en este repositorio y las
imágenes de las cartas al abrir una carta. Lee [Seguridad de datos y privacidad](docs/seguridad-datos.md).

## Documentación

Toda la documentación está en [`docs/`](docs/README.md):
[guía de usuario](docs/usuario/README.md) ·
[Dex](docs/usuario/dex.md) ·
[Transferir](docs/usuario/transferir.md) ·
[Ribbon Hunter](docs/usuario/ribbon-hunter.md) ·
[Competitivo y TCG](docs/usuario/competitivo.md) ·
[formatos soportados](docs/formatos.md) ·
[seguridad de datos](docs/seguridad-datos.md) ·
[arquitectura](docs/arquitectura.md) ·
[desarrollo](docs/desarrollo.md) ·
[publicación en tiendas](docs/publicacion.md) ·
[licencias](docs/licencias.md) ·
[CHANGELOG](CHANGELOG.es.md).

## Contribuir

Se agradecen issues y pull requests. Lee [CONTRIBUTING.md](CONTRIBUTING.md#español),
el [Código de conducta](CODE_OF_CONDUCT.md) y, para vulnerabilidades,
[SECURITY.md](SECURITY.md). Nunca adjuntes ROMs, claves ni saves de otras
personas.

## Créditos

* [**PKHeX**](https://github.com/kwsch/PKHeX), de Kaphotics y colaboradores
  (GPL-3.0): formatos de save, cifrado, checksums, reglas de legalidad y datos
  de juego portados de PKHeX.Core; los iconos opcionales se descargan del
  repositorio de PKHeX.
* [**PokeAPI**](https://github.com/PokeAPI/pokeapi) (BSD-3-Clause): nombres de
  especies, tipos, tablas de experiencia y cadenas evolutivas.
* Fuentes **Manrope** y **Bricolage Grotesque** (SIL OFL 1.1).
* Lista completa en [`NOTICE`](NOTICE) y [docs/licencias.md](docs/licencias.md).

## Licencia

[GPL-3.0](LICENSE). Pokémon © Nintendo, Creatures Inc., GAME FREAK inc.;
este proyecto no está afiliado a ellos.
