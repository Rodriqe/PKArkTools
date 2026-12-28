# Changelog

Todos los cambios relevantes del proyecto. El formato sigue
[Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y las versiones
[SemVer](https://semver.org/lang/es/). La primera versión publicada es
PKArkTools 0.1.0 (`0.1.0+1` en `apps/pkarktools/pubspec.yaml`); las secciones
que la siguen son los hitos internos de desarrollo que llevaron a ella.

Esta es la traducción al español de [CHANGELOG.md](CHANGELOG.md) (en inglés),
que es el que usan las notas de los Releases; se actualizan a la par.

## [Unreleased]

### Añadido

- **Combate › TCG**: un selector **Champions / TCG** (recuerda tu última elección; *Champions* es lo de siempre: Pokémon Champions) con el Pokémon TCG (cartas físicas / TCG Live) en el formato **Estándar** vigente. **Top** lista los mazos más jugados de los torneos recientes con los sprites reales de sus Pokémon, nº de mazos, **% de victorias** (victorias ÷ victorias + derrotas + empates) y **% de uso** con barra, bajo una cabecera con el formato, nº de torneos, rango de fechas, total de mazos y fuente; **Ver todos** muestra el resto y tocar un mazo abre su mejor lista reciente. **Ganadores** lista los torneos recientes con el mazo ganador, los jugadores, la fecha y el récord. Una lista muestra el resultado, si es legal en Estándar, el total de cartas y las cartas por Pokémon / Entrenador / Energía con su imagen y nº de copias; tocar una carta la abre en grande con sus datos (ataques, texto) y **Copiar lista** la deja en el portapapeles en el formato de texto que importa Pokémon TCG Live (nombres en inglés, código de set y número).
- Los nombres y textos de las cartas siguen el idioma de la app (español si TCGdex tiene la carta en español, inglés si no; nunca otro idioma). Las imágenes de las cartas se descargan al verlas y se guardan en una caché con límite de tamaño (200 MB), nunca van dentro de la app; sin conexión se ve un estado claro de *Sin conexión* con *Reintentar*. Las Energías Básicas de los sets más nuevos no tienen imagen en TCGdex, así que se muestra la de otra impresión de la misma Energía Básica (la carta en grande lo avisa).
- Detalle de cartas: los tipos de energía se dibujan como los **símbolos de energía** reales (costes de ataque, debilidad, resistencia, coste de retirada, tipo de la carta y dentro del texto de las reglas) con etiqueta de accesibilidad, legibles en claro/oscuro y con texto grande. Los diez símbolos son **trazados vectoriales de las cartas impresas** (el símbolo grande de las energías básicas; el de la esquina para Dragón e Incoloro), medidos contra ellas (solape 0,97-0,99 en los ocho grandes), no dibujos a mano. El número de carta muestra los dígitos impresos (**086/088**, no 086/88; las promos Black Star llevan solo el número). La fase (**Básico / Fase 1 / Fase 2**, *Evoluciona de*) y **Energía Básica / Especial** se comprueban con la línea evolutiva y la carta impresa (TCGdex marcaba como básicas algunas Energías Especiales y como Básicas algunas evoluciones); lo que no se puede confirmar no se muestra. Los textos de cartas en español que TCGdex dejaba con palabras de tipo en inglés («Energía Psychic Telepática», «Pokémon Dragon») ahora muestran el símbolo del tipo o la palabra de tipo oficial en español.
- Datos: `data/tcg/meta.json`, regenerado cada día por `tool/gen_tcg_meta.py` (workflow `tcg-meta.yml`) con la API pública de Limitless (torneos de Estándar de 50 o más jugadores de los últimos 7 días, sin reglas especiales; respeta sus límites de peticiones) y TCGdex (cartas e imágenes); la app lo descarga como mucho cada 24 h y lleva una copia integrada para uso sin conexión; no se publican nombres ni usuarios de jugadores. Criterios y fuentes: `docs/datos-tcg.md`. Ajustes › Acerca de acredita a **Limitless** y **TCGdex**.

## [2.5.1] — 2026-12-09

Arreglo de la calculadora de daño y descargas más fáciles.

### Corregido

- **Calculadora de daño**: el Chaleco Asalto ahora multiplica por 1,5 la Def. Esp. del defensor (se ignoraba y los
  ataques especiales contra él hacían un 50 % de más). Ahora coincide con Showdown. Pruebas nuevas de ataques en área en Dobles (×0,75, el
  interruptor «golpea a ambos» y Individuales sin reducción).
- **Calculadora de daño, todos los objetos**: se han revisado los 178 objetos del pool de Champions contra el simulador
  de Showdown. La Cinta Elegida y las Gafas Elegidas (×1,5 Ataque / Atq. Esp.) se ignoraban sin avisar y ahora se
  aplican. También se añaden las semillas de terreno (+1 Def / Def. Esp. con su terreno, y se gastan), la Gema Normal
  (×1,3 y se gasta), la Bola de Hierro (mitad de Velocidad, que cuenta en Giro Bola / Bola Voltio, y daño neutro de
  Tierra a un defensor Volador, como en Showdown), Zoquete (el portador ignora su objeto) y Nerviosismo (el
  defensor no puede comer su baya de resistencia). La Predicción de Castform ahora cambia su tipo con el clima. La Baya
  Aranja se une a la Baya Zidra, Restos, Banda/Cinta Focus y Metrónomo en el aviso de «no se tiene en cuenta». Pruebas
  nuevas comparan las 16 tiradas con el simulador para cada objeto que cambia el daño, en el atacante y en el defensor,
  con un movimiento físico y uno especial (424 casos, 100 %).
- **Calculadora de daño, Fuerza Bruta y Velocidad**: Fuerza Bruta ahora también potencia Disparo Eléctrico y Menú
  Completo (×1,3), como en Showdown. Giro Bola y Bola Voltio ahora usan la Velocidad final real de los dos Pokémon:
  Clorofila, Nado Rápido, Ímpetu Arena, Quitanieves, Surf Surge, Pies Rápidos, Liberación (cuando su objeto se ha
  gastado), Pañuelo Elegido, Bola de Hierro, Viento Afín (interruptores nuevos «Viento Afín ×2» para el atacante y el
  defensor) y parálisis (se aplica la última y redondea hacia abajo). Las pruebas comparan las 16 tiradas con el
  simulador en estos casos y en un barrido de 30 000 casos de todas las habilidades modeladas.
- **Calculadora de daño, Paleosíntesis, Carga Cuark e Inicio Lento**: dejan de avisarse como «no se tiene en cuenta».
  Paleosíntesis (Sol) y Carga Cuark (Campo Eléctrico) suben ×1,3 la estadística más alta (×1,5 la Velocidad) como en
  Showdown, con un interruptor nuevo «Energía Potenciadora» por Pokémon para cuando se ha usado el objeto; Inicio Lento
  reduce a la mitad Ataque y Velocidad, con el interruptor «Inicio Lento activo» (activado por defecto). Los Votos
  Fuego/Planta/Agua no existen en Champions, así que el pantano y el mar de fuego no pueden darse. Las pruebas comparan
  las 16 tiradas con el simulador, y un barrido de 33 000 casos de todas las habilidades y 5 600 de objetos no muestra
  diferencias.

### Descargas

- **Página de descargas** en <https://rodriqe.github.io/PKArkTools/> (inglés y español): detecta el dispositivo, muestra
  la última versión y su fecha, y sigue funcionando con los enlaces estables si la API de GitHub no responde. Sin
  rastreadores.
- **Nombres de descarga fijos**: cada release lleva además `PKArkTools.apk`, `PKArkTools-macos.dmg`,
  `PKArkTools-macos.zip`, `PKArkTools-windows-setup.exe`, `PKArkTools-windows-x64.zip`, `PKArkTools-linux-x64.tar.gz` y
  `PKArkTools-ios.ipa`, así que `…/releases/latest/download/<nombre>` nunca caduca. Los archivos con versión se
  mantienen y el actualizador de la app sigue prefiriéndolos.
- Botones de descarga fijados al principio de los dos README.

## [2.5.0] — 2026-12-08

Edición diaria, legalizar en un toque, tu propia colección, herramientas de juego y una app más fluida.

### Uso diario

- **Selección múltiple** en cajas y equipo: pulsación larga para empezar (Mayús/Cmd/Ctrl + clic en escritorio) y tocar o
  arrastrar para añadir. Una barra inferior ofrece *Mover a caja*, *Duplicar*, *A otra partida*, *Exportar Showdown*,
  *Ordenar* (los elegidos entre sus propios huecos), *Liberar* (pide confirmar; un solo paso de deshacer hasta guardar) y
  *Evolucionar los que puedan*. Los huecos solo reciben un aro dorado y una marca ✓. En táctil la pulsación larga ahora
  empieza la selección en vez de arrastrar un Pokémon (usa *Mover a caja*).
- **Enviar varios Pokémon a otra partida**: vista previa por Pokémon con etiqueta **Legal**, mover o copiar y dos saves
  nuevos (los originales no se tocan). Cada resultado se valida con el comprobador de legalidad y los ilegales se
  rechazan; al mover, el objeto que la conversión quita (p. ej. en HOME) vuelve a la mochila del save de origen (si no
  cabe, ese Pokémon no se mueve); en Gen 1/2 el intercambio evoluciona lo que evoluciona por intercambio, como en los
  juegos.
- **Evolución por intercambio**: Kadabra → Alakazam, Onix + Revestimiento Metálico → Steelix y las demás por intercambio o
  intercambio con objeto (Slowpoke, Poliwhirl, Scyther, Seadra, Porygon/2, Electabuzz, Magmar, Rhydon, Dusclops, Clamperl,
  Feebas + Escama Bella, Boldore, Gurdurr, Spritzee, Swirlix, Phantump, Pumpkaboo…) desde el menú del editor, un botón de
  herramientas o la barra de selección. Solo se ofrece si el juego tiene la especie evolucionada y el objeto existe en él;
  el objeto se consume, nivel, ataques y entrenador original no cambian y la Pokédex registra la especie nueva.
  Karrablast/Shelmet (evolución por pareja) no se ofrecen; tampoco en Let's Go, Leyendas Arceus ni Leyendas Z-A.
- **Mochila**: *Rellenar este bolsillo* (sube al máximo del bolsillo lo que ya tienes) y kits (*Kit de curación*,
  *Poké Balls*, *Todas las MT*) que solo usan objetos que existen en ese juego y respetan los límites de cada bolsillo;
  los objetos clave (y las MO, fósiles y similares en el bolsillo mixto de Gen 1) nunca se tocan.
- **Medallas**: cada medalla de gimnasio se activa o quita en la pestaña Entrenador con los iconos reales — Kanto
  (R/A/Am, RFVH), Johto (O/P/C, HGSS), Hoenn (R/Z/E, RO/ZA), Sinnoh (D/P/Pt, DBPR), Teselia (N/B, N2/B2) y Kalos (X/Y); las
  de Kanto en Oro/Plata/Cristal y HeartGold/SoulSilver como segundo grupo plegado. Solo cambian los flags de medalla. No
  disponible (el formato no tiene un campo de medallas conocido): Sol/Luna, Let's Go, Espada/Escudo, Leyendas,
  Escarlata/Púrpura. Los iconos vienen de PokeAPI/sprites (commit fijo, descarga bajo demanda como los demás iconos; nada
  se empaqueta).
- **Pokédex de la partida**: *Marcar todo como visto* y *Marcar todo como capturado* (especies de ese juego, con géneros y
  formas donde el juego los guarda; se conservan lo capturado y el variocolor), en las pestañas Entrenador y Pokédex.
- Verificado con PKHeX: 0 inválidos de 448 evoluciones por intercambio y 1.782 Pokémon transferidos en lote entre saves
  de ejemplo de Gen 1–9 (`tool/check_v25_pkhex.sh`).
- Corregido: los nombres de Gen 5 con ♂/♀ (p. ej. Nidoran) que escribían las transferencias ahora los reconoce PKHeX; al
  transferir muchos Pokémon a la vez se respeta el orden elegido; el campo de cantidad de la mochila ya no corta tres
  cifras.

### Legalizar

- **Legalizar en un toque**: un botón *Legalizar* bajo el resumen de legalidad del editor de Pokémon (solo con avisos
  graves). Busca encuentros reales del juego de la partida —salvajes, fijos, regalos, huevos y, como último recurso,
  eventos reales del Regalo Misterioso— y cambia solo lo necesario (lugar y nivel de encuentro, Ball, juego de origen,
  PID/constante de cifrado/IV según el método de la generación, fechas, movimientos recordables). Lo que elegiste
  (especie/forma, variocolor, naturaleza, ataques, objeto, EVs, mote, habilidad) se conserva, y el variocolor y la
  naturaleza sobreviven al PID nuevo. Pantalla de antes y después (etiquetas *Se mantiene*, *Cambia* con lo anterior
  tachado, resultado del validador) y **Aplicar y guardar copia** (un snapshot nuevo del Arca; el original no se toca).
  Cuando hay que cambiar algo que elegiste, nunca lo hace en silencio: explica el motivo y ofrece 2–3 alternativas ya
  comprobadas (cambiar un ataque, quitar el variocolor, cambiar la naturaleza…) y *Dejarlo como está*.
- **Crear desde un set de Showdown**: pega texto de Showdown o elige un miembro de *Competitivo → Equipos*; arma un Pokémon
  legal para el juego de la partida (nivel del set, entrenador de la partida, un encuentro real con su origen y la
  comprobación de legalidad) y lo deja en el primer hueco libre de las cajas; un set imposible recibe el motivo en
  palabras llanas y la opción legal más cercana. La lógica sigue el Auto Legality Mod (MIT, con crédito en
  `docs/licencias.md`) reescrita en Dart sobre los datos de encuentros de PKHeX. Juegos principales de Gen 1–9;
  Colosseum/XD y los de solo cajas quedan fuera.
- Verificado con PKHeX en saves de ejemplo de todas las generaciones: 0 inválidos de más de 32 000 Pokémon legalizados,
  alternativas y creados (`tool/check_v26_pkhex.sh`).

### Tu colección

Un «HOME» propio dentro del Arca, desde el botón *Tu colección* de la cabecera del Arca.

- **Banco de Pokémon**: cajas sin límite y con nombre (`Arca/Bank/<id>.json`, un archivo por caja para que los conflictos
  de la nube sean pequeños; formato versionado y documentado en `docs/formatos.md`). Mover o copiar entre el Banco y
  cualquier partida con la selección múltiple, sus reglas de transferencia y el validador de legalidad, añadiendo antes
  de quitar para no perder nada.
- **Variantes vinculadas**: el mismo Pokémon (por PID/EC + OT/TID) en varias partidas y en el Banco se muestra una vez con
  sus versiones. *Actualizar las demás versiones* da vista previa y pasa nivel/EXP, EVs, cintas y estadísticas de
  concurso de Gen 3/4, solo donde el resultado sigue siendo legal y nunca hacia una generación anterior si lo dejaría
  ilegal.
- **Living Dex con lo que tienes**: un plan que mueve solo tus Pokémon reales del Banco y de otras partidas a una partida
  de destino, con la evolución por intercambio donde hace falta y los que faltan en una lista; nada se escribe hasta que
  confirmes.
- **Salón de la Fama**: línea de tiempo de solo lectura (partidas de Gen 3 y Gen 6) con sprites, fecha y entrenador.
- Las partidas solo cambian como un snapshot nuevo del Arca. Verificado con PKHeX: 0 inválidos de 3 500 Pokémon en idas y
  vueltas del Banco, sincronizaciones de variantes y movimientos de la Living Dex (`tool/check_v27_pkhex.sh`).

### Herramientas de juego

Sobre la partida abierta.

- **Guardería y huevos**: eliges dos Pokémon y obtienes un huevo legal con las reglas de herencia del juego —naturaleza de
  la Piedra Eterna, 3 o 5 IVs heredados con Lazo Destino / objetos Poder, Ball y habilidad de la madre, un movimiento
  huevo— de un encuentro de huevo real; ponlo en el equipo o eclosiónalo ya (Gen 3–9 salvo Let's Go, Leyendas Arceus y
  Z-A).
- **RNG**: PID, método y semilla de un Pokémon de Gen 3/4, y *cambiar la naturaleza conservando el variocolor* buscando
  otro PID real del mismo método; las naturalezas tachadas dicen por qué; los huevos conservan sus IVs y los de método
  reciben la semilla de IVs más parecidos; los salvajes de Gen 4 quedan fuera porque PKHeX comprueba el fotograma del
  encuentro.
- **Equipos por QR**: *Compartir por QR* en Mis equipos, escanear con la cámara en Android/iOS o desde una imagen en
  escritorio, y una pestaña **QR** en *Crear desde un set*; los equipos largos van comprimidos.
- **Nuzlocke**: el primer Pokémon capturado en cada lugar según su lugar de encuentro y una caja de caídos que eliges,
  guardada en `Nuzlocke/`, con **Dónde atrapar** (rutas, tipo de encuentro y niveles de cada especie por juego).
- **Eventos del mundo**: el reinicio del reloj de Rubí/Zafiro/Esmeralda, los errantes de Gen 4 en solo lectura, los
  encuentros fijos repetibles de Esmeralda y Rojo Fuego/Verde Hoja, y los Tickets Eón, Aurora y Místico y la GS Ball como
  eventos oficiales, siempre con el nombre de PKHeX y solo en una copia nueva del Arca.
- Verificado con PKHeX: 0 inválidos de 956 huevos, Pokémon eclosionados y cambios de naturaleza
  (`tool/check_v28_pkhex.sh`). Paquetes nuevos: `qr`, `mobile_scanner`, `zxing2`, `image` (ver `docs/licencias.md`); las
  compilaciones de Android e iOS piden la cámara solo al abrir el escáner.

### App más fluida

- **Animación de inicio**: al abrir la app en frío el logo aparece creciendo, un brillo recorre el metal, los cristales
  destellan en celeste, aparece el nombre y el logo viaja a su sitio en la cabecera del Arca mientras las partidas entran
  una tras otra (unos 1,2 s; se salta tocando y no hay nada con «reducir movimiento» del sistema; la app sigue cargando
  debajo y el fondo es el color del splash nativo, sin parpadeo).
- **Navegación más suave**: fundido encadenado entre secciones (barra inferior y barra lateral de escritorio),
  deslizamiento de eje compartido al abrir pantallas (iOS conserva el deslizamiento del sistema y su gesto de volver),
  deslizamiento horizontal entre cajas, el icono del Pokémon volando de su hueco a la cabecera del editor, y entrada
  escalonada en las listas del Arca, las cajas y la Pokédex. Duraciones y curvas salen de un solo sitio (tokens de
  movimiento de Material 3).
- Las cajas recuerdan los huecos, los recuentos y los avisos de legalidad de cada caja en vez de recalcularlos en cada
  reconstrucción; los iconos de las cajas vecinas se precargan y la Pokédex muestra un esqueleto mientras se calienta, así
  que no hay pantallas vacías.

## [2.4.0] — 2026-12-07

PokéWalker para HeartGold/SoulSilver.

### Añadido

- PokéWalker (paseos): el Pokéwalker de HeartGold/SoulSilver dentro de la app. Eliges una
  partida de HGSS del Arca, un Pokémon y una ruta; caminas con el teléfono
  (`stepCount` de HealthKit en iPhone/iPad, el contador de pasos en Android; el
  escritorio puede ver, seguir y entregar un paseo pero no cuenta pasos); gastas
  vatios (1 W cada 20 pasos) en el Pokéradar (10 W, 4 matas y el combate de 4
  PS) y en la búsqueda de objetos (3 W, 6 matas, 2 intentos, pistas
  cerca/lejos); al volver se guarda una **copia nueva** en el Arca (la original
  y sus copias no se tocan) con la EXP, el nivel y la amistad del Pokémon que
  paseó actualizados (1 EXP por paso hasta el siguiente nivel, sin aprender
  movimientos), hasta 3 capturas en los primeros huecos libres del PC (se ve la
  caja) y hasta 3 objetos en su bolsillo, más los vatios y los pasos totales en
  los campos que usa HGSS y las rutas recién desbloqueadas. Si las cajas o un
  bolsillo están llenos no se escribe nada y se explica el motivo. Rutas,
  especies, niveles, géneros, movimientos especiales, pasos de desbloqueo,
  tablas de objetos y pesos son los del Pokéwalker original (`encounter_walker4`
  de PKHeX y los datos de Altissimo1; `tool/gen_pokewalker_data.py`). Los
  Pokémon capturados se generan como los del juego (Poké Ball, lugar
  Pokéwalker, OT/TID/SID de la partida, PID de Pokéwalker nunca variocolor, PS
  con semilla de la hora) y la prueba con el oráculo PKHeX da 0 inválidos (27
  rutas × 6 ranuras × 3 entrenadores y los Pokémon que vuelven del paseo). Los
  paseos se guardan en `Pokewalker/` del Arca (JSON legible, se sincroniza como
  Competitive/; nunca se borra; solo lectura en carpetas de red). Entradas: un
  botón «PokéWalker» con texto arriba a la derecha de la cabecera del Arca en
  todas las plataformas (no es una sección de la barra lateral) y un botón
  «PokéWalker» en las herramientas de las copias de HGSS; la sección avisa desde
  arriba de que solo funciona con partidas de HeartGold y SoulSilver. Los permisos son solo lectura de pasos, y se piden al empezar el
  primer paseo; negarlos no afecta al resto de la app. Pendiente: avisos
  opcionales y los eventos aleatorios del aparato físico. Ver
  [docs/usuario/paseo.md](docs/usuario/paseo.md).
- La legalidad de pkcore conoce ahora el Pokéwalker (lugar 233 y movimientos de
  la ruta): lo capturado ya no muestra avisos de encuentro.

## [2.3.7] — 2026-12-04

### Añadido

- Competitivo: ahora se ve la habilidad de la Megaevolución. Las habilidades
  cambian al megaevolucionar (Salamence: Intimidación → Piel Celeste) y la app
  solo enseñaba la base. El editor de miembros y los demás campos de habilidad
  muestran «✦ Al megaevolucionar: <habilidad>» con su descripción cuando el
  Pokémon lleva su megapiedra o hay una Mega elegida (X/Y, Z: la elegida); la
  lista del equipo, las filas, sets y equipos del Top, el tooltip de sets
  sugeridos y la tarjeta de daño muestran «Intimidación → Piel Celeste (Mega)».
  La calculadora de daño ya usaba la habilidad de la Mega; ahora lo comprueban
  los tests, y que cada Mega tenga la suya con nombre y descripción en español
  e inglés.

### Corregido

- Competitivo: los avisos de legalidad y validación enseñan el nombre
  localizado del movimiento, objeto o habilidad en vez del id de Showdown («No
  puede aprender return» ahora dice «Retribución»), también con la megapiedra,
  la cláusula de objeto y la lista «no considerado» de la calculadora de daño.
- Competitivo: iconos de Pokémon equivocados en formas regionales y especiales.
  Nombres de torneo como «Hisuian Typhlosion», «Alolan Ninetales», «Eternal
  Flower Floette» o «Tatsugiri Droopy Form» no se reconocían y salían con
  iniciales o con la forma base (filas y equipos del Top, Mis equipos,
  calculadoras, sets sugeridos); Vivillon salía con el patrón Polo Hielo en vez
  del Fantasía de Champions. Un test comprueba cada entrada de la Reg M-D, cada
  Mega y cada nombre de los datos meta contra el icono propio de la forma.

## [2.3.6] — 2026-12-02

### Cambiado
- Champions: los datos de combate integrados se actualizan con el último mod `champions` de Showdown (3d2b7c4).

### Corregido
- Champions: un objeto vacío ya no muestra una descripción ajena (salía la de la Venusaurita) en el editor de miembros, la calculadora de daño y el Top.
- Editor de miembros de Champions: las filas de stats (etiqueta, Base, slider, caja de puntos y stat final) quedan juntas en una sola fila de ancho máximo 760 px alineada a la izquierda con los campos de arriba, con fondo alterno/hover sutil y resaltado de la fila que se arrastra o edita.
- Iconos: 43 objetos de Champions no tenían icono — Greninjita y otras 38 Megapiedras nuevas de Leyendas Z-A (Clefablita … Glimmoranita, Raichunita X/Y, Absolita Z, Garchompita Z, Lucarionita Z), además de la Hierba Espejo y la Pluma Hada — porque los iconos de PKHeX acaban en el objeto 1606. Ahora usan el icono de objeto de Showdown (se descarga bajo demanda como el resto). Mega-Meowstic (macho y hembra) también mostraba el icono de Meowstic normal; ahora tiene el suyo.

### Añadido
- Competitivo: la lista de objetos del editor de equipos muestra el icono de cada objeto. Un test nuevo comprueba que cada uno de los 178 objetos de Champions y cada forma Mega tienen su propio icono.

## [2.3.5] — 2026-12-02

### Añadido
- Competitivo: **sets sugeridos**. En Mis equipos, bajo cada miembro, una fila de botones — uno por set — con el papel del set («Cañón de cristal», «Apoyo Sorpresa», «Atacante Pañuelo Elección», «Activa Espacio Raro», «Barrido con mejoras», «Apoyo resistente», «Tanque / pivote»; si dos sets tienen el mismo papel se distinguen por objeto, movimiento o naturaleza) y debajo su % de uso. Un toque lo aplica (con Deshacer; respeta los topes de 32/66 puntos y lo permitido en la regulación, y lo que el Pokémon no pueda usar en Champions se omite y se avisa); una pulsación larga o pasar el ratón enseña el set completo, y la fuente y la muestra («En el 34% de los equipos de torneo M-D · Limitless VGC») están en la cabecera de la sección. La calculadora de estadísticas tiene un botón «Cargar set sugerido». Si aún no hay datos de la regulación, una nota lo dice. Los sets los calcula `tool/gen_champions_meta.py` en una sección nueva `sets` de `meta.json` para todos los Pokémon con datos suficientes (≥ 10 equipos de torneo; ≥ 1% de uso en Smogon), solo a partir de estadísticas de uso — nunca se copia el texto de análisis de Smogon: con datos de Smogon, los repartos más comunes sobre el objeto, la habilidad y los movimientos más usados; si no (ahora, Reg M-D), las combinaciones completas que más se repiten en las listas de equipos de Limitless, o lo más común de cada campo si ninguna se repite. Las listas de torneo no traen reparto de puntos, así que aplicar un set así conserva los puntos actuales.
- Competitivo: las filas de miembros del editor de equipos muestran ahora también el objeto (con su icono si hay), la habilidad, la naturaleza y los 4 movimientos como chips «Nombre [Tipo]» bajo las estadísticas finales, con salto de línea en pantallas estrechas; el icono ya muestra la forma Mega.
- Competitivo: cada objeto equipado muestra ahora qué hace — en el selector de objetos (segunda línea por objeto), bajo el campo de objeto del editor de equipos y de las calculadoras de daño y de estadísticas, y en las listas de uso del Top. Texto en inglés de Showdown (MIT, dentro de los datos de combate descargables); en español, los textos oficiales de los juegos vía PokeAPI (BSD-3-Clause, `tool/gen_item_es.py`). Las megapiedras usan la plantilla «Permite que X megaevolucione en combate.» si no hay texto.

### Corregido
- Competitivo: la tarjeta plegada de Pokémon de la calculadora de daño muestra ahora el nombre y la descripción del objeto equipado.
- Competitivo: los límites de puntos de estadística (32 por estadística y 66 en total) se aplican ahora en el modelo para todas las vías de entrada — el editor de miembros y la calculadora de daño (valores escritos y deslizadores), la importación de Showdown/texto, los archivos de equipo, los sets del Top y los Pokémon de partida. Lo que sobra se recorta con un aviso y se muestran los puntos que quedan.

## [2.3.4] — 2026-12-02

### Corregido
- **Reg M-D: la Megaevolución de Floette** (Floette-Mega) no se podía elegir en Competitivo (daño, estadísticas, Mis equipos): sus datos apuntaban a una forma de Floette que no existe en Champions. Ahora apunta a Floette (Flor Eterna), la única que existe. Una comprobación nueva pasa cada Pokémon y Mega de la regulación vigente por los datos de los selectores (estadísticas base, tipos, habilidades, movimientos, objetos y piedras Mega, icono, nombres en español e inglés).

- **Greninja Vínculo (Battle Bond) ya no se ofrece en Competitivo.** Showdown veta `Greninja-Bond` en la Reg M-D (esa forma hoy no existe en Champions) aunque la lista oficial de elegibles la incluya, así que ya no sale en los calculadores de daño y estadísticas, Mis equipos ni la importación del Top, y no cuenta como permitida para tus Pokémon. Un equipo o set de Showdown que la contenga se carga como Greninja normal.
- **Pokédex: Greninja Vínculo (Fuerte Afecto) tiene su propio icono** (el de Greninja-Ash, como en Pokémon HOME) en lugar del de Greninja normal.

### Añadido
- **Los datos de combate también se descargan.** Igual que la lista de la regulación, las estadísticas, tipos, habilidades, movimientos que aprende cada especie/Mega y los objetos se regeneran cada día desde el mod Champions de Pokémon Showdown, se descargan (un único GET anónimo, como mucho cada 24 horas), se guardan en local y se usan si son más recientes que los de la app; sin conexión o ante cualquier problema se usan los integrados. Una regulación nueva ya no necesita una versión nueva de la app, salvo que añada una especie/forma que la app aún no sepa asociar a un número de Pokédex.

## [2.3.3] — 2026-12-01

### Corregido
- **Seguridad: el Arca nunca retira archivos cuando una carpeta no se puede leer completa.** Si el listado de una carpeta sale vacío, incompleto (una subcarpeta no se pudo leer) o con archivos aún en iCloud, o si dos listados seguidos no coinciden, PKArkTools no retira ni mueve nada y conserva el índice del Arca tal cual («no lo veo» no es «no existe»).
- **Seguridad: el Arca nunca borra tus archivos.** Lo que aparta (duplicados, copias de conflicto, saves recogidos de una carpeta de juego, una partida eliminada, un equipo renombrado o eliminado, copias del diseño anterior) se mueve a la carpeta `_cuarentena` del Arca, con una nota; la copia se comprueba por su SHA-256 y debe aparecer en un listado nuevo antes de retirar el original, y si algo falla el original se queda donde estaba. Las carpetas nunca se borran.
- **Cambiar la carpeta del Arca solo copia.** La carpeta anterior nunca se toca: cuando hayas comprobado la nueva, puedes borrarla tú. (Antes, «Mover» retiraba las copias antiguas tras comprobarlas, y elegir otra vez el mismo Arca podía vaciarla.)
- **Una carpeta de red (NAS) ya no puede ser el Arca.** Sigue sirviendo para importar saves. Un Arca que una versión anterior dejó en un NAS se abre en solo lectura (no se escribe, cambia, mueve ni borra nada allí) con un aviso que ofrece «Copiar a una carpeta nueva».
- Ya no quedan atrás los archivos de comprobación `.pkarktools-acceso-*.tmp` (los antiguos de un Arca local se retiran; en un NAS ni se crean).

## [2.3.2] — 2026-12-01

### Corregido
- **Recursos de red en iOS (SMB)**: iOS no permite a las apps leer el contenido de carpetas de servidores de red montados desde Archivos (limitación de la plataforma, FB8902970), así que escanear una carpeta así no encontraba nada. «Importar carpeta» lo avisa ahora («Mueve la carpeta a iCloud Drive o a En mi iPad, o importa directamente los archivos») y también Ajustes → Cambiar carpeta. Los registros de la consola del dispositivo son ahora una línea por carpeta (el detalle por método solo en las carpetas que salen vacías).
- **iPad/iPhone: «Importar carpeta» no encontraba saves dentro de subcarpetas.** La carpeta se elegía con un selector genérico que no conserva el acceso con alcance de seguridad de iOS, y una subcarpeta ilegible abortaba todo el escaneo. Ahora se usa el selector nativo de Archivos (el acceso se mantiene mientras la app está abierta), cada subcarpeta se lee por separado (una ilegible se omite y se avisa: «N carpetas no se pudieron leer») y los archivos que solo están en iCloud Drive (marcadores `.nombre.sav.icloud`) se piden para descarga, se esperan hasta 20 s y se importan; los que sigan pendientes se avisan («N archivos están en iCloud y aún no se han descargado»).
- **iPad/iPhone: las carpetas se listan y leen ahora de forma nativa (coordinada, compatible con File Provider)** tanto en «Importar carpeta» como en la carpeta del Arca; una subcarpeta ilegible ya no aborta el listado, y tras escanear se muestra una sección copiable «Detalles del escaneo» (también en la consola del dispositivo con el prefijo `PKARK-SCAN`) con cada carpeta visitada y cada error.

## [2.3.1] — 2026-12-01

### Añadido
- **Uso del Top desde torneos mientras Smogon no publica**: con una regulación recién estrenada (p. ej. M-D desde el 2026-12-02) Smogon publica un mes solo cuando acaba, así que la pestaña Pokémon se calcula ahora con los torneos de Limitless VGC de la regulación (porcentaje de equipos que llevan cada Pokémon, contado una vez por equipo, con sus habilidades, objetos, movimientos y naturalezas más comunes; 50 primeros; mínimo 3 torneos terminados y 50 equipos, si no queda vacío). La pestaña indica de dónde salen las cifras («Uso en torneos de M-D (Limitless VGC), N torneos · M equipos · actualizado <fecha>») y que al principio de una regulación cambian rápido. En cuanto Smogon publica el formato se vuelven a usar sus estadísticas, solas.

### Corregido
- El Top nunca enseña datos de otra regulación: el generador diario escribe un documento vacío cuando cambia la regulación y aún no hay datos (en vez de conservar el viejo) y la app ignora cualquier uso, equipo o evento cuya regulación no coincida con la vigente, y muestra «M-D acaba de empezar; el uso aparece cuando se jueguen torneos». El esquema de `meta.json` es 2 cuando el uso sale de torneos (1 en el resto); las apps anteriores siguen funcionando con los ficheros de esquema 1.

## [2.3.0] — 2026-11-29

### Añadido
- **Deslizadores en la calculadora de estadísticas** (Competitivo → Estadísticas): cada estadística tiene un deslizador de 0 a 32 puntos bajo su barra que se detiene en lo que permiten los puntos que quedan (nunca más de 66 en total ni de 32 por estadística). Toca el número para escribirlo (se valida). En el móvil el deslizador da un toque háptico suave al pasar por 0, 16 y 32. Los botones +/−, los repartos y los objetivos siguen igual.
- Sección **Top** en Competitivo (solo la regulación vigente): los 50 Pokémon más usados (habilidades, objetos, movimientos y repartos de puntos con naturaleza; estadísticas de uso de Smogon) con *Usar en la calculadora de daño*, *Abrir en la calculadora de estadísticas* y *Copiar a Mis equipos*; 20 equipos de Top 8 y los equipos ganadores (1.º, 2.º y Top 4) de los últimos torneos (Limitless VGC) con *Importar a Mis equipos*. Los datos salen de `data/champions/meta.json`, que regenera cada día una GitHub Action y la app descarga como mucho cada 24 h (GET anónimo, con caché y «aún no hay datos»). Fuentes y condiciones: `docs/datos-top.md`.
- **Iconos en Top**: cada Pokémon del Top muestra su icono (con su Mega si procede); las tarjetas de Equipos y Ganadores muestran el equipo completo con seis iconos (nombre con pulsación larga) y el botón *Importar a Mis equipos* visible en cada una. Los emoji de los nombres de torneo (🍋, ❤️) ya se ven: la app lleva Noto Emoji (monocromo, SIL OFL) como fuente de respaldo.

## [2.2.1] — 2026-11-29

### Corregido
- El seguimiento de cintas elegía el Pokémon equivocado en partidas de Gen 1–2 (no tienen PID/EC ni SID, así que todos los Pokémon del mismo entrenador compartían clave y se seguía el primero, p. ej. Chikorita, en vez del Cyndaquil elegido). La clave ahora incluye DVs y familia evolutiva, los gemelos idénticos de una partida se distinguen y los Gen 1–2 ya seguidos se migran solos (esquema 2). Límite: un Pokémon de Gen 1/2 pasado a Gen 7 por Consola Virtual/Banco recibe un PID nuevo y no se reconoce como el mismo.
- Living Dex en Let's Go: la fecha de recepción coincide ya con la de encuentro (conservaba la del día en que se generó la tabla y PKHeX la daba por fecha inválida).

### Añadido
- **Símbolos de origen en la cabecera del editor**: un chip azulado junto a los de tipo, Shiny y Pokémon oscuro muestra el símbolo regional con icono propio y el juego de origen (p. ej. «Símbolo de Game Boy · Pokémon Cristal (Consola Virtual)», «Símbolo GO · Pokémon GO», «Símbolo de Galar · Pokémon Espada»), con explicación en el tooltip / pulsación larga. Pentágono, Alola, Game Boy (Consola Virtual), GO, Let's Go, Galar, Sinnoh, Hisui, Paldea y Luminalia, decididos por el juego de origen y el formato del Pokémon como la marca de origen de PKHeX; los de Gen 3–5 y GameCube no tienen. Los símbolos de Let's Go y Game Boy no salen en su propio juego, y Sinnoh/Hisui/Paldea salen como Galar dentro de Espada/Escudo. Los de Espada/Escudo con la marca de versión de combate llevan además un chip aparte «Listo para combatir». No hay símbolo de Game Boy Advance: PKHeX no distingue los Pokémon de Rojo Fuego/Verde Hoja de Switch de los de GBA.
- **Living Dex en Pokémon Colosseum y XD**: llena las cajas (Colosseum 90 huecos, XD 240; el resumen dice cuántos no cupieron) en orden de la Pokédex nacional hasta los 386 de Gen 3. Cada especie usa el encuentro propio del juego si lo hay (Poké Spot y regalos estáticos de XD, con PID/IV de GameCube y variocolor donde se permite), un Pokémon oscuro ya purificado (normal, nunca variocolor) o un origen GBA legal (Esmeralda; si no, Rubí/Zafiro o Rojo Fuego/Verde Hoja) guardado como CK3/XK3 como si se hubiera intercambiado, con tu entrenador. Todo el plan (normal y variocolor) pasa PKHeX con 0 inválidos; `tool/check_living_dex_pkhex.sh` cubre ya los dos juegos.

- Las marcas de evento, Pokémon oscuro y variocolor en los huecos de caja y las tarjetas del equipo son ahora tres insignias redondas del mismo tamaño en esquinas distintas (variocolor: arriba a la izquierda, con los destellos dorados de siempre; evento: arriba a la derecha, un regalo verde; oscuro: abajo a la derecha, con llama negra centrada sobre morado), cada una centrada en la esquina redondeada de la tesela para no tapar el sprite, siempre completas; los huecos de evento y oscuro llevan un borde de 2 dp en la arista de la propia tesela de color, con un resplandor suave hacia fuera. El punto de legalidad pasa abajo a la izquierda.

- La etiqueta flotante «Especie» (y las demás) del editor de miembros de Competitivo ya no se corta por arriba.
- Competitivo muestra ahora la información completa de los movimientos (selector, tarjetas de miembro y calculadora de daño): prioridad (resaltada si no es 0, p. ej. +1 en Puño bala), precisión, PP, contacto, objetivo y una descripción del efecto en una línea (en español de PokeAPI, en inglés de Showdown), con el detalle en un tooltip.

## [2.2.0] — 2026-11-29

### Añadido
- Ribbon Hunter → **Mi seguimiento**: sigue las cintas de tus propios Pokémon. Cada tarjeta muestra dónde está ahora, una barra de progreso («N de M cintas posibles») y la siguiente cinta con dónde conseguirla. Añade Pokémon de tus saves (selector con búsqueda o el botón «Seguir sus cintas» en los ejemplares de una guía). El detalle tiene la pestaña **Cuadrícula** (tiene / falta / imposible con el motivo) y la pestaña **Ruta** (juegos del más antiguo al más nuevo, «está aquí», juegos ya pasados, cintas por juego y cómo seguir).
- El mismo Pokémon se reconoce tras las transferencias (constante de cifrado/PID + TID/SID): el seguimiento continúa cuando pasa a otro save del Arca. Si no está en ningún save, se marca «no encontrado» y se conserva.
- La lista se guarda en el Arca, en `RibbonHunter/Tracking/` (un JSON con `schemaVersion`); el escáner y las comprobaciones de salud ignoran esa carpeta y viaja con el Arca al moverla.
- Competitivo › Mis equipos › equipo: **cobertura y debilidades** (botón ⊞): 18 tipos × miembros con el multiplicador de daño (×4, ×2, ½, ¼, 0) incluidas las habilidades que lo cambian (Levitación, Absorbe Agua…), totales de debilidades/resistencias por tipo y los tipos que los movimientos de ataque del equipo golpean supereficaz.
- Competitivo › **Orden de velocidad**: los Pokémon de la regulación vigente por Velocidad a nivel 50 (mín., neutra y máx. con 32 puntos y naturaleza +) con la calculadora de estadísticas de Champions; al elegir un Pokémon o un miembro de tu equipo, quién se mueve antes y a quién se adelanta; Pañuelo Elegido, Viento Afín, parálisis y Espacio Raro.
- Descripciones de habilidades en **español** (textos oficiales de los juegos de PokeAPI, BSD-3-Clause, generadas con `tool/gen_ability_es.py` e incrustadas en pkcore); en inglés si no hay traducción.
- Arca: búsqueda global sobre la copia más reciente de cada partida: especie/forma, variocolor, rango de nivel, objeto equipado, cinta, juego/generación, evento y oscuro; los resultados muestran sprite, partida y caja/hueco, y al tocar uno se abre el Pokémon en su partida.
- Dex: tarjeta «Todas mis partidas» con los totales de todas las partidas del Arca (especies, formas, variocolor, las que faltan) junto a los filtros de generación/región y variocolor que ya había.
- Los Pokémon de evento se marcan solos en todos los juegos (borde y halo verde esmeralda con insignia de regalo arriba a la derecha en cajas y equipo, etiqueta «Evento: nombre de la carta» en la cabecera del editor y la carta oficial que coincide con enlace al explorador de eventos), solo si coincide una distribución real con encuentro fatídico. Convive con la marca de oscuro y la de variocolor.
- Competitivo › **Calculadora de estadísticas** renovada: cabecera con sprite, tipos, total de base y percentil de Velocidad en la regulación; contador de puntos («X / 66 · quedan Y») con −/+ y botón de máximo y presets Atacante rápido / Tanque / Equilibrado / Reiniciar; naturaleza elegida en la propia tabla de estadísticas (toque = ↑ verde, otro = ↓ rojo) o en la lista clásica; barras con la base (clara) y la estadística final a nivel 50 (de color); Pañuelo Elegido, cambios de estadística −6…+6 y Mega.
- **Objetivos** de la calculadora de estadísticas (combinables y guardados con el miembro en Mis equipos): superar en velocidad a un rival (mín. / neutra 0 / neutra 32 / máx. / número exacto, Pañuelo y Viento Afín de cualquiera de los dos, Espacio Raro), aguantar un ataque (siempre 16/16 o 15/16; prueba todas las combinaciones PS × Def/Def. Esp. con el motor de daño y muestra «X PS + Y Def (Z puntos)») y debilitar a un rival (KO de un golpe o en 2, mínimo de Ataque/At. Esp.). Con varios objetivos busca un reparto dentro de 66 puntos o dice cuál no se puede cumplir. Además: guardar en Mis equipos, usar en la calculadora de daño, comparar dos repartos A/B y copiar en formato Showdown.

### Cambiado
- La marca de Pokémon oscuro ahora es una llama negra centrada en la insignia morada (y en el chip del editor); el halo morado, el texto y el medidor de corazón no cambian.
- La caché de escaneo de la Dex pasa al formato 4 (clave estable de seguimiento, oscuro y evento por Pokémon); se recalcula una vez en segundo plano desde las copias del Arca, nunca se tocan los archivos de partida.

## [2.1.2] — 2026-11-29

### Corregido
- Editor de equipos de Competitivo: nombres, movimientos, objetos, habilidades y naturalezas ya no se cortan (los campos usan todo el ancho en móvil y se ajustan en varias líneas).
- El selector de Pokémon del equipo ya no repite el nombre: muestra los chips de tipo.

### Añadido
- Calculadora de daño de Competitivo rediseñada (solo la interfaz, mismo motor): tarjetas de Atacante y Defensor con sprite, tipos y un resumen que abre el editor, carga desde Mis equipos / Mis Pokémon, selector de movimiento grande con categoría/tipo/potencia, sección plegable «Campo y condiciones» (clima, terreno, pantallas, crítico, estado, PS, cambios de estadísticas con botones) y el resultado al final con una barra de PS que muestra el rango de daño, más una barra de resumen abajo en el móvil.
- Competitivo: las habilidades muestran su descripción (en la lista y en el detalle del miembro; en inglés, Showdown no trae texto en español).
- Competitivo: los movimientos muestran categoría (Físico / Especial / Estado), tipo y potencia en el selector y en la ficha del miembro.

## [2.1.1] — 2026-11-25

### Corregido

- **El menú lateral ahora se desplaza en pantallas bajas**, así que Ajustes
  (con su botón de actualizar) siempre se puede alcanzar, por ejemplo en
  teléfonos y consolas portátiles en horizontal como la AYN Odin3. El logo
  conserva su tamaño y queda fijo arriba; una barra de desplazamiento y un
  degradado sutil indican que hay más abajo, y la sección elegida se lleva a
  la vista. Cuando todo cabe, el menú se ve exactamente igual que antes.

## [2.1.0] — 2026-11-25

PKArkTools 2.1.0 añade la pestaña **Competitivo** de Pokémon Champions: el
formato oficial, una **calculadora de estadísticas de Champions** (puntos de
estadística, nivel 50, Megas), una **calculadora de daño** validada tirada a
tirada frente a Pokémon Showdown y **Mis equipos**, guardados en tu Arca en
`Competitive/Teams/`. Además marca los **Pokémon oscuros** en Colosseum y XD,
incluye un **`.ipa` para AltStore** en cada release y lee los datos de
Champions de las **fuentes oficiales** del juego. La calculadora de stats
clásica sale del editor y, en el teléfono, **Actividad** pasa a la cabecera
del Arca.

### Añadido

- **Pestaña Competitivo (Pokémon Champions)**: nueva entrada de la navegación
  (🏆 *Competitivo*; *Combate* en la barra del teléfono) con todo lo del
  formato competitivo oficial, siempre con la regulación vigente (sin
  selector; una línea dice cuándo termina y cuál es la siguiente). Ver
  [docs/usuario/competitivo.md](docs/usuario/competitivo.md).
  - Se mueven aquí la pantalla de **Formato oficial** y **Showdown**
    (comprobar un equipo pegado con la regulación vigente y exportar el equipo
    de una partida); los atajos de siempre (botón *Formato oficial* de una
    partida, 🏆 de la Dex) llevan aquí.
  - **Calculadora de estadísticas de Champions**: nivel 50, IVs al máximo y
    **puntos de estadística** (0–32 por estadística, 66 en total),
    naturalezas y Megas, con las especies de la regulación vigente; cargar de
    tus Pokémon del Arca (los EVs pasan a los puntos que dan la misma
    estadística a nivel 50) o pegar de Showdown. Fórmulas del mod champions de
    Pokémon Showdown; 400 casos de referencia calculados por Showdown
    coinciden exactamente ([docs/champions-mecanicas.md](docs/champions-mecanicas.md)).
  - **Calculadora de daño** (nueva): atacante contra defensor,
    dobles/individuales, clima, campo, pantallas, crítico, ataque a varios
    objetivos, Refuerzo, cambios de estadística, estado y PS; muestra el rango
    de daño y % de PS, las 16 tiradas, la **probabilidad de KO** (OHKO,
    2HKO… con %), los golpes y el texto habitual. Portada del código de daño de
    Showdown con el mod champions: 317 casos de referencia (bordes y al azar)
    generados con el simulador de Showdown coinciden tirada a tirada. Lo que no
    modela se indica bajo el resultado. Se llega desde la calculadora de
    estadísticas, un miembro de un equipo y el menú del editor de un Pokémon
    (*Calcular daño*).
  - **Mis equipos**: equipos de hasta 6 con el set completo de Champions,
    comprobados con las reglas del formato; un miembro que deja de estar
    permitido al cambiar la regulación se marca, no se borra. Se guardan **en
    tu Arca**, en `Competitive/Teams/` (un JSON legible por equipo, escrituras
    atómicas y comprobadas), así que tienen copia de seguridad, se sincronizan
    con el resto y se mueven con el Arca; el Arca nunca trata esa carpeta como
    partidas. Exportar e importar como texto de Showdown o `.json`.

- **Marca de Pokémon oscuro (Colosseum y XD)**: en los saves de Colosseum y
  XD, los Pokémon oscuros muestran un halo morado suave y una pequeña insignia
  con un corazón roto en las cajas y el equipo; al mantenerla pulsada o pasar
  el ratón se ve una explicación breve. La cabecera del editor muestra el chip
  **Pokémon oscuro** y el progreso de la purificación (cuánto se ha abierto el
  corazón y lo que queda del medidor); un purificado no lleva marca (el editor
  dice **Purificado**). En los demás juegos no hay marca. Solo se muestra: el
  save no cambia.
- **iPhone / iPad con AltStore**: cada release incluye ahora
  `PKArkTools-vX.Y.Z-ios-unsigned.ipa`, generado por la CI (job `ios-ipa`)
  sin firma ni secretos; AltStore (o SideStore) lo firma con tu propio Apple
  ID al instalarlo. Ver [docs/usuario/instalar.md](docs/usuario/instalar.md#iphone-y-ipad-con-altstore)
  (compilarlo tú mismo en Xcode queda como opción para desarrolladores).

### Cambiado

- Barra de navegación del teléfono: **Actividad** pasa a un botón 🕘 en la
  cabecera del Arca para que las cinco entradas (con *Combate*) quepan a 320
  puntos; la barra lateral del escritorio no cambia.
- **Formato oficial desde las fuentes oficiales**: la Action diaria
  `champions-data.yml` genera ahora `data/champions/champions.json` a partir
  de las noticias del propio juego (páginas de cada regulación con fechas y
  horas exactas en UTC) y de la lista oficial *Eligible Pokémon*
  (`tool/champions_official.py`, `tool/fetch_champions_official.py`);
  Pokémon Showdown queda para Flat Rules y Megas, para comprobar (las
  diferencias son avisos en el log) y como lista de reserva solo mientras la
  oficial no esté publicada. La Reg M-C muestra sus fechas oficiales (9 sept –
  2 dic 2026, sin aviso de «sin confirmar») y «Siguiente: VGC 2026 Reg M-D
  (desde el 2 dic 2026)»; la Action se ejecuta a las 02:30 UTC, así que M-D
  pasa a ser la vigente sola el 2026-12-02. Solo se escriben la regulación
  vigente y la siguiente. Mismo esquema v1: PKArkTools 2.0 lo recibe sin
  actualizar la app. Con la lista oficial, Meowstic hembra pasa a ser
  elegible y ya no salen las formas de combate de Castform/Aegislash. Se
  elimina `tool/champions_regulations.json` (fechas a mano).

### Eliminado

- Se quita la calculadora de stats clásica del editor (columnas Nv. 50 / Nv.
  100, IVs a partir de stats y Poder Oculto); usa **Competitivo →
  Estadísticas**. El editor sigue editando IVs y EVs y mostrando las
  estadísticas al nivel actual.

## [2.0.0] — 2026-11-25

PKArkTools 2.0.0 reúne cuatro grandes novedades: **eventos del Regalo
Misterioso y Living Dex**, **transferir Pokémon entre partidas** (un «HOME
local» validado con PKHeX), **herramientas** (Showdown, calculadora, ordenar
cajas, formato oficial y tarjeta para compartir) y **Pokémon oscuros** de
Colosseum y XD. La app de macOS llega firmada y notarizada.

### Eventos y Living Dex

- **Eventos (Regalo Misterioso).** Toda la base de eventos de PKHeX (2922
  regalos de Pokémon, de Gen 3 a Gen 9: WC3/PCNY/PCJP, PCD/PGT, PGF, WC6, WC7,
  WB7, WC8, WB8, WA8, WC9, WA9), regenerada con `tool/gen_event_data.sh` y con
  carga perezosa.
  - **Explorador de eventos** (Dex → Eventos y desde la ficha de cada
    especie): búsqueda por especie, título de tarjeta, OT o nº de tarjeta y
    filtros por juego, generación, año, región, idioma, variocolor y tipo de
    distribución; la ficha muestra todos los datos fijos (OT/ID, movimientos,
    recordables, Ball, objeto, IV fijos, naturaleza, cintas, fechas) y permite
    exportar la tarjeta.
  - **Crear desde un evento** (hueco vacío → «Desde un evento») en cualquier
    partida compatible: se respetan los datos fijos y se aplican OT, ID, género
    e idioma de quien lo recibe como hace el juego, con variantes PID/IV que
    PKHeX da por válidas (métodos RNG de Gen 3/4, PID variocolor y con
    correlación de ID de Gen 5, semillas de Z-A). `tool/check_events_pkhex.sh`
    comprueba con PKHeX todos los eventos creables con dos entrenadores: 0
    inválidos de 5830.
  - **Importar tarjetas de evento** (.pgt, .pcd/.wc4, .pgf, .wc6/.wc6full,
    .wc7/.wc7full, .wb7, .wc8, .wb8, .wa8, .wc9, .wa9) y recibirlas en un hueco.
  - **La base de eventos se actualiza sola.** Una GitHub Action diaria
    (`events-data.yml`) clona el último commit de PKHeX en el runner, regenera
    `data/events/events.json`, lo valida con `check_events_pkhex.sh` (un solo
    evento inválido, o una bajada de más del 10 %, hace fallar el job sin
    commit) y solo hace commit si cambian los eventos. PKHeX rellena las
    plantillas al azar, así que los eventos sin cambios conservan su entrada
    anterior. El explorador lo descarga como mucho cada 24 h, o con **Buscar
    eventos nuevos**, con un GET anónimo. Guarda el archivo y, si falla, usa
    la copia guardada o la integrada. La pantalla muestra «N eventos ·
    actualizados el <fecha> · PKHeX <commit>» y marca los eventos nuevos desde
    la última vez. Datos actuales: PKHeX a5311f9 (2026-11-22), 0 inválidos de
    5830.
  - **Recibir tarjetas en la bandeja del Regalo Misterioso del juego** (X/Y,
    Rubí Omega/Zafiro Alfa, Sol/Luna, Ultrasol/Ultraluna): al importar una
    tarjeta WC6/WC7 se ofrece dejarla como tarjeta recibida para recogerla en
    el juego con el repartidor, como en la distribución original (comprobado
    con el oráculo PKHeX, comando `gifts`). Gen 4/5 guardan las tarjetas
    cifradas con el resto del bloque y Let's Go/Switch no guardan tarjetas
    pendientes: ahí se sigue recibiendo creando el Pokémon en un hueco.
  - **Dex y Ribbon Hunter**: los legendarios/míticos que ningún juego da sin
    un evento se marcan «Solo por evento · distribución terminada»; las
    cintas de evento cuentan como de origen y figuran como no obtenibles hoy.
  - **Legalidad**: reconoce los Pokémon que vienen de un evento (OT/ID, Ball,
    lugar y nivel fijos): sus movimientos especiales, objeto y Ball ya no dan
    avisos y no se aplican las tablas de encuentros.
- **Generador de Living Dex.** «Generar Living Dex en la partida actual» en la
  ficha de la partida llena las cajas con un Pokémon de cada especie y forma
  que admite el juego (con formas regionales y cosméticas que se guardan en
  caja; sin formas de combate, fusiones ni dominantes/nobles), en orden de la
  Pokédex nacional, normal o variocolor, con el OT, ID, género e idioma del
  save. Cada uno sale de un encuentro real de esa versión (huevo eclosionado,
  estático o salvaje, evolucionado al nivel mínimo legal) elegido por PKHeX
  (`tool/gen_living_dex_data.sh`, comando `livingdex` del oráculo), o de un
  evento oficial para los míticos/legendarios que solo existieron así.
  Variocolor solo donde el juego lo permite. Avisa de que se sobrescriben las
  cajas (la versión anterior queda en el historial del Arca) y de lo que no
  cabe. `tool/check_living_dex_pkhex.sh` comprueba la Living Dex completa,
  normal y variocolor, de 16 juegos leída del save: 0 inválidos de 16938.
  Incluye los cortes de Furfrou donde se guardan en caja (Sol/Luna, USUL; en
  X/Y y ROZA vuelven a la forma base al dejarlos en la caja, así que se genera
  la base), 18 dibujos de Vivillon (Elegante y Poké Ball son de evento),
  Meowstic hembra en Gen 6–7, las 28 letras de Unown en DBPR y sus
  evoluciones por intercambio (con el entrenador del intercambio como último
  entrenador). Al guardar, un resumen lista todo lo que no se generó agrupado
  por motivo (forma de combate, fusión/dominante, vuelve a la base en la caja,
  solo por evento, necesita otra región, sin encuentro en esta versión,
  variocolor imposible, no cupo). Límites: los encuentros con semilla
  (algunos salvajes de Gen 3–4, símbolos de Espada/Escudo, Z-A) quedan
  normales si se pide variocolor; los míticos de Let's Go no se incluyen.

### Transferencias

- **Transferir Pokémon…** (encima del equipo, o ⋮ en la ficha): mueve (por
  defecto) o copia uno o varios Pokémon a otra partida del Arca, aunque sea
  de otra generación. Eliges la partida y el hueco de destino, revisas la
  vista previa (ruta de formatos, movimientos, Ball, objeto, cintas, nombre,
  habilidad, nivel y legalidad en el destino) y confirmas. Las dos partidas
  se guardan como copias nuevas; las originales siguen en el historial.
- `PkTransfer` en pkcore, portado de `EntityConverter` de PKHeX: Cápsula del
  Tiempo (Gen 1 ↔ 2), Consola Virtual → Gen 7, Pal Park, Poké Transfer, Poké
  Transporter, Pokémon Bank y Pokémon HOME entre Gen 7, Let's Go y los juegos
  de Switch. Solo rutas reales: hacia adelante (en ambos sentidos entre los
  de Switch), sin huevos entre formatos, sin Pokémon oscuros sin purificar,
  especie y forma deben existir en el destino, Spinda/Nincada no salen de BDSP.
- Rastreador de HOME: generado localmente (no nulo, único, se conserva en
  saltos posteriores). Un aviso destacado, que se acepta una vez por
  dispositivo, explica que la app solo garantiza la continuidad hasta Alola y
  recomienda no subir esos Pokémon a HOME; la opción «Llevar hasta Alola y
  continuar con Banco/HOME» y una guía paso a paso ofrecen la ruta oficial.
  Copiar un Pokémon con rastreador pide confirmación expresa (sería un clon);
  `HomeTrackerClones` detecta rastreadores repetidos.
- Validación: cada salto de generación se comprueba con el oráculo PKHeX
  (`tool/transfer_oracle.sh`, orígenes sintéticos legales generados con las
  plantillas de encuentro de PKHeX); todos los Pokémon convertidos son legales
  en PKHeX y los saves hacen round-trip con checksums válidos.
- **Detector de clones de HOME** (Ajustes → Clones de HOME): busca en la
  última copia de cada partida del Arca los Pokémon que comparten rastreador de
  HOME (copias del mismo Pokémon) y dice en qué partida y caja está cada uno.
- Espada/Escudo: el entrenador que recibe un Pokémon pasa a ser su último
  entrenador con el recuerdo de intercambio que espera PKHeX (sin el aviso
  «Fishy» MemoryMissingHT), también entre dos partidas de juegos de Switch.
- Poké Transfer quita los pañuelos de concurso (no salieron en Gen 5) y en
  Switch los símbolos ♂/♀ del nombre se guardan como Unicode (Nidoran).
- Los Pokémon de evento y los de la Living Dex sobreviven a una transferencia:
  `packages/pkcore/test/integration_test.dart` crea eventos y Living Dex,
  los transfiere y los relee del save de destino; con el oráculo PKHeX, 0
  inválidos de 429. La Living Dex queda en orden de Pokédex (ordenar cajas no
  mueve nada) y el formato oficial la evalúa sin avisos de legalidad.

### Herramientas

- **Pokémon Showdown**: importa uno o varios sets (especie y forma, apodo,
  género, objeto, habilidad, nivel, variocolor, naturaleza, EVs/IVs,
  movimientos, teratipo, felicidad, Gigamax, tipo del Poder Oculto) al equipo
  o a las cajas de la partida abierta, avisando de todo lo que el juego no
  permite y de los avisos graves de legalidad; los datos de origen que
  Showdown no trae se rellenan con las correcciones seguras del comprobador.
  Exporta el equipo o un Pokémon como texto de Showdown (copiar o menú de
  compartir del sistema).
- **Calculadora de stats e IVs** en el editor: estadísticas finales a nivel 50
  y 100, rangos de IVs a partir de las estadísticas que ves en el juego (con
  *Aplicar IVs* si son exactos) y tipo y potencia del Poder Oculto (Gen 2–7).
- **Ordenar cajas** por número de Pokédex, tipo, generación, living dex (cada
  especie en su hueco, repetidos detrás del último número), nivel o
  variocolor primero; todas las cajas o un rango, con vista previa y un solo
  paso de deshacer.
- **Formato oficial**: la regulación vigente de Pokémon Champions (VGC 2026
  Reg M-C) con sus reglas, listas de permitidos y prohibidos con buscador,
  marca de Megaevolución y qué Pokémon de tus partidas son elegibles y por qué
  no lo son los demás. Lista de especies generada desde el mod `champions` de
  Pokémon Showdown (`tool/gen_champions_data.py`, versionada con commit y
  fecha); la app indica las fechas sin confirmar y que falta la lista de
  objetos.
- **El formato oficial se actualiza solo**: una GitHub Action diaria
  (`champions-data.yml`) regenera `data/champions/champions.json` desde
  Showdown, lo valida y solo hace commit si cambian los datos. Al abrir la
  pantalla (como mucho cada 12 h, o con **Buscar actualizaciones**), la app lo
  descarga con un GET anónimo y lo guarda. Sin conexión, usa la copia guardada
  o la que lleva la app. La pantalla muestra la fecha de actualización y el
  commit de Showdown, cuándo termina la regulación y cuál es la siguiente (o
  «aún sin anunciar»). Si los datos tienen un esquema más nuevo, se ignoran y
  se sugiere actualizar la app. Las fechas de cada regulación (M-A, M-B, M-C,
  sin confirmar) están en `tool/champions_regulations.json` con su fuente.
  Comprobado frente a «Implement Champions National Dex» (#12488) de
  Showdown: la lista sigue siendo la de VGC Reg M-C.
- **Tarjeta para compartir**: una imagen de un Pokémon (logo de la app, icono,
  nombre y forma, nivel, tipos, variocolor, naturaleza, habilidad, objeto,
  teratipo, origen, cintas, IVs/EVs y movimientos), en PNG o por el menú de
  compartir del sistema.
- Guías: `herramientas.md`, `formato-oficial.md` e
  `instalar.md` (con iPhone/iPad mediante AltStore y el refresco cada 7 días).

### Pokémon oscuros

- **Crear Pokémon oscuros en Colosseum y XD.** Un hueco vacío ofrece
  «Pokémon oscuro»: eliges uno de los encuentros oscuros del juego (PKHeX
  `Encounters3ColoShadow` / `Encounters3XD`, sin los de e-Reader japoneses) y
  se crea como lo capturaría el juego —especie, nivel, movimientos, lugar,
  Ball, tu OT/ID, origen Colosseum/XD, marca de encuentro fatídico en XD, id
  oscuro y medidor de corazón lleno—, oscuro o ya purificado con la Cinta
  Nacional. El PID y los IV salen del RNG de GameCube con semillas que
  respetan los bloqueos del equipo del entrenador, así que PKHeX los acepta.
  El editor también convierte cualquier Pokémon de esos juegos en oscuro,
  cambia su encuentro oscuro, ajusta el medidor y lo purifica o lo vuelve
  oscuro, con confirmación. En XD se rellena la entrada de la tabla de oscuros
  (especie, capturado, medidor) y el Strategy Memo anota la especie.
- Avisos de legalidad de Pokémon oscuros: id oscuro que no existe en el
  juego, especie que nunca es oscura en ese juego, PID/IV que no salen del
  generador CXD y oscuro variocolor en XD.

### macOS firmada y notarizada

- **La app de macOS ahora está firmada y notarizada.** El release se firma con
  Developer ID y *hardened runtime* y Apple lo notariza, así que se abre con
  doble clic (sin clic derecho → Abrir). También viene como
  `PKArkTools-vX.Y.Z-macos.dmg`; el `-macos.zip` que usa el actualizador de la
  app se mantiene.

### Otros cambios

- El logo de la barra lateral es mucho más grande (96 px en el rail
  extendido, 72 px en el compacto) con el nombre debajo.
- Ajustes → Acerca de dice que PKArkTools no está afiliado a Nintendo, The
  Pokémon Company ni Game Freak.
- En inglés la app dice «Ark» en todos los textos (antes quedaba «Arca» en
  algunos).
- Todos los textos de las herramientas están en los `.arb` (español/inglés).
- Ritmo de crecimiento de Dipplin, Poltchageist y Sinistcha según los datos
  del juego (el nivel de las formas Artesanas de la Living Dex de Escarlata y
  Púrpura salía por debajo del de encuentro).
- La vista previa de una transferencia da la legalidad en el idioma de la app.
- Los Pokémon de evento de Let's Go reciben la fecha de recepción igual a la
  de encuentro, como espera PKHeX (fallaba al crearlos otro día).
- El checksum de los Pokémon de Let's Go (PB7) cubre los 0xE8 bytes que usa PKHeX.
- Se retiró por completo el soporte de emuladores que se preparó para esta
  versión (vincular carpetas, «Abrir en…», lanzador): la app sigue leyendo y
  exportando los saves de emuladores como siempre.

### Limitaciones conocidas

- La Living Dex deja en normal los encuentros con semilla correlacionada
  cuando se pide variocolor (algunos salvajes de Gen 3–4, símbolos de
  Espada/Escudo, Z-A); los singulares de Let's Go no se incluyen.
- Gen 4/5 guardan las tarjetas cifradas con el resto del bloque y Let's Go y
  los juegos de Switch no tienen bandeja de tarjetas pendientes: allí el regalo
  se recibe creando el Pokémon en un hueco.
- El rastreador de HOME lo genera la app, no los servidores de HOME: la
  continuidad solo está garantizada hasta Alola; no subas a HOME los Pokémon
  transferidos así.
- Las builds de Windows y Linux solo las comprueba el CI; para iPhone/iPad no
  hay build descargable.

## [1.1.0] — 2026-11-24

PKArkTools 1.1.0 trae dos grandes novedades: **Ribbon Hunter**, una guía de
cintas por especie validada contra PKHeX (rutas, ranking por niveles, exportar
la guía y tus propios ejemplares), y seis juegos nuevos de GameCube,
Nintendo 64 y Wii: **Pokémon Colosseum**, **Pokémon XD: Tempestad Oscura**,
**Pokémon Stadium** y **Stadium 2**, **Pokémon Box: Rubí y Zafiro**,
**Pokémon Battle Revolution** y **My Pokémon Ranch**.

### Añadido — Ribbon Hunter
- Pestaña **Ribbon Hunter**: una guía de cintas por especie, no por ejemplar.
  Eliges cualquier especie y forma y ves todas las cintas que puede ganar un
  ejemplar, juego a juego de Gen 3 a Gen 9 (la ruta para convertirlo en Ribbon
  Master), con cómo conseguir cada una, su requisito, el origen recomendado (el
  más antiguo posible) y el máximo que se puede conseguir hoy.
- Grafo de transferencias solo hacia adelante con ids de juego estables:
  Colosseum y XD (por intercambio con Rubí/Zafiro/Esmeralda y Rojo Fuego/Verde
  Hoja), Parque Compi, Pokétransfer, Poké Transporter/Banco, Consola Virtual →
  Gen 7, HOME y Let's Go/GO de ida a HOME. Los avisos dicen cuándo transferir,
  cuándo existe por primera vez una forma regional y cuándo un juego solo admite
  la preevolución.
- La Cinta Nacional (purificar un Pokémon oscuro) y la Cinta Tierra (Monte
  Batalla) cuentan como cintas de juego de Colosseum/XD; los Pokémon oscuros son
  orígenes válidos.
- Sección «No disponibles hoy» (cintas de evento y la Torre Batalla Wi-Fi
  cerrada), marcas aparte (las que se ganan ya capturado en Escarlata/Púrpura y
  una marca de encuentro si se captura en Espada/Escudo o Escarlata/Púrpura) y
  los Recuerdos de Concurso/Combate de Gen 3–4.
- **Ranking por niveles**: las especies y formas se agrupan por el máximo de
  cintas que pueden ganar («87 cintas · 33 especies y formas», «86 cintas · 107
  especies y formas»…), con todos los niveles, iconos de muestra y el origen
  común destacado («Pokémon oscuro en Colosseum / XD»). Al entrar en un nivel
  se ve la lista completa, filtrable y en orden de Dex, y cada especie abre su
  guía.
- «Tus ejemplares de esta especie»: las cintas de cada uno y las que aún puede
  ganar desde su juego actual. El índice de la Dex guarda ahora las cintas de
  cada ejemplar (se reconstruye una vez).
- Compartir una guía como texto para foros o guardarla como imagen.
- Botón «Guía Ribbon Hunter» en la ficha de cada especie de la Dex.
- Verificado contra PKHeX: el oráculo construye cada especie/forma desde su
  mejor origen, la transfiere hacia adelante y le aplica todas las cintas
  válidas; las rutas de la app coinciden con 0 contradicciones en 1333 especies
  y formas (`tool/gen_ribbon_master_data.sh`, tabla de test versionada).

### Añadido — Juegos de GameCube, Nintendo 64 y Wii
- **Juegos de almacenamiento y estadio**: Pokémon Stadium y Stadium 2
  (Nintendo 64; internacional, japonés y el Pocket Monsters Stadium original,
  también volcados con el orden de bytes invertido), Pokémon Box: Rubí y
  Zafiro (`.gci`, Memory Card o datos sin cabecera de GameCube), Pokémon
  Battle Revolution y My Pokémon Ranch (Wii, archivos de la NAND de Dolphin).
  Detección por contenido, lectura completa, escritura con sus sumas (sumas
  por caja, sumas por bloque del Box, mitades cifradas con Genius Sonority y
  contadores de bits de Battle Revolution, SHA-1, contador y marcador de fin
  del Rancho), round-trip byte a byte y contenedor original conservado (orden
  de bytes, los otros perfiles de Battle Revolution). Los equipos registrados
  de Stadium se ven en solo lectura; los huecos del Rancho por encima de la
  capacidad de su nivel están bloqueados.
- Pokémon sueltos `.sk2`, `.bk4` y `.rk4`; los BK4 se editan como PK4 sin pérdidas.
- Arca: plataformas Nintendo 64 y Wii, colores de los cinco juegos, nombres de
  archivo principal (`PbrSaveData`, `pokemonranch.bin`, la extensión original
  de N64) y LEEME de las carpetas de juego con cómo sacar cada save; los
  juegos de solo cajas no muestran una sección de equipo vacía.
- **Pokémon Colosseum y Pokémon XD: Tempestad Oscura (GameCube).** Se leen y
  escriben saves en `.gci` (exportados con Dolphin o de su carpeta GCI),
  imágenes completas de Memory Card (`.raw`, `.gcp`, `.mci`) y datos sin
  cabecera, detectando por contenido el código de juego (`GC6x`/`GXXx`) y la
  región (USA, Europa, Japón). Se leen entrenador, equipo, cajas, bolsa
  (incluidos los discos y colonias de XD), Strategy Memo y **Pokémon
  oscuros** (id oscuro, medidor de corazón, capturado y purificado); al
  escribir se rehace el cifrado en cadena con SHA-1 (Colosseum) o el de
  Genius Sonority (XD) y todas las sumas, se verifica la exportación y se
  conserva el contenedor: la cabecera del `.gci`, o la tarjeta con solo los
  bloques del save reescritos (siguiendo la tabla de bloques, sin tocar el
  directorio). Un save sin cambios se escribe idéntico byte a byte.
- Importar y exportar Pokémon sueltos `.ck3`/`.xk3`; un `.pk3` de un save de
  GBA se puede colocar en Colosseum/XD y se convierte con la región del save.
- Editor de Pokémon: sección **Pokémon oscuro** con el estado, el id oscuro y
  el medidor de corazón, y *Marcar como purificado* con confirmación, que
  añade también la Cinta Nacional.
- Arca: carpetas de juego de Colosseum y XD con un LEEME que explica qué
  exportar de Dolphin, colores de versión para los dos juegos y archivo
  principal con el nombre original del `.gci`/`.raw`. Una Memory Card con los
  dos juegos se importa como un `.gci` por juego.
- Legalidad de origen Colosseum/XD: Pokémon oscuros, iniciales, regalos,
  intercambios y Poké Spots de las tablas de PKHeX (con nombres de lugares),
  id oscuro contra la especie, rango del medidor de corazón, la Cinta
  Nacional justo en los oscuros purificados, la marca de encuentro fatídico
  de XD y que un Pokémon oscuro no salga del juego sin purificar. Un Pokémon
  purificado de XD que se mueve a un save de GBA recibe las mismas marcas
  que en un intercambio en el juego.
- Oráculo PKHeX: comando `write`, imágenes de Memory Card y campos oscuros en
  el volcado; `tool/gen_gc_data.py` y `packages/pkcore/tool/write_synthetic.dart`.

### Limitaciones conocidas
- Colosseum/XD: no se comprueba la correlación PID/IV del generador de
  números aleatorios (bloqueos de equipo de los Pokémon oscuros); una Memory
  Card con los dos juegos se importa como dos `.gci` (el `.raw` editado solo
  se reescribe si tiene un único save de Pokémon); no se edita el Purificador
  de XD ni la guardería.
- No se editan los equipos registrados de Stadium, el buzón de Stadium 2, los
  perfiles 2–4 de Battle Revolution (se conservan intactos), sus pases de
  combate y vestuario, ni los Mii y juguetes del Rancho. Las cajas de Stadium
  son listas compactas: al vaciar un hueco los siguientes avanzan. Los huecos
  del Rancho por encima de la capacidad de su nivel están bloqueados.
- Stadium, Stadium 2, Box y el Rancho no tienen entrenador propio; en el Arca
  aparecen como «STADIUM», «STADIUM 2», «BOX» o el dueño del rancho.
- Ribbon Hunter es una guía por especie: las cintas de evento y la Torre
  Batalla Wi-Fi cerrada se listan como no disponibles hoy, y las rutas son las
  que PKHeX acepta, no todos los caminos posibles.

### Corregido
- La marca de encuentro fatídico de los Pokémon de Gen 3 (PK3) ahora se lee y
  se puede cambiar; antes siempre se leía desactivada.

## [1.0.4] — 2026-11-24

### Corregido
- Dex: una forma especial con la variante variocolor desbloqueada muestra el
  icono variocolor también cuando la normal está desbloqueada. En la 1.0.3 la
  tarjeta volvía al icono normal salvo que solo estuviera desbloqueada la
  variocolor, así que un Charizard Gigamax (o cualquier Mega, Primigenio,
  Ultra o Gigamax) con las dos variantes se veía sin variocolor. Afectaba a
  las 134 formas especiales cuando tenían las dos variantes; los archivos de
  iconos, el índice y la caché ya eran correctos.

### Cambiado
- Tarjetas de formas especiales: cada pastilla (Normal, Variocolor) muestra
  el icono de su variante al desbloquearse, y una insignia ✦ marca la tarjeta
  dibujada en variocolor. Si a una forma le faltara el variocolor en la
  fuente, la variante variocolor usaría el icono normal con la insignia ✦ en
  vez de pasar por normal sin avisar.
- Los tests recorren las 134 formas especiales × {normal, variocolor}: iconos
  distintos, en el índice, en «Descargar todos» / «Reparar iconos» y con su
  propio archivo en la caché.
- Capturas nuevas: Charizard Gigamax normal y variocolor lado a lado y Mega
  Charizard X variocolor (escritorio y Android); la guía de iconos lista las
  formas cuyo variocolor oficial apenas cambia respecto al normal.

## [1.0.3] — 2026-11-24

### Añadido
- Las formas especiales tienen icono propio: las 34 Gigamax (una por forma
  en Toxtricity y Urshifu), las 49 Megas de Leyendas Z-A y Mega Dimensión,
  además de las Megas de Gen 6/7, Kyogre/Groudon primigenios y Ultra
  Necrozma, cada una con su variocolor. Salen de otras carpetas del mismo
  commit fijado de `smogon/sprites` (volcado de iconos de caja de HOME,
  iconos de Pokémon Champions y renders de HOME) y siguen descargándose bajo
  demanda. Los tipos de Silvally y las formas Teracristal y Astral de
  Terapagos también tienen el suyo.
- Dex: las tarjetas de formas especiales (y sus siluetas bloqueadas) usan el
  icono de la forma y muestran el variocolor cuando está desbloqueado; en
  «Tus ejemplares», un Pokémon con el factor Gigamax se ve Gigamax. Una forma
  sin icono mantiene el de la especie con una insignia G / MEGA / P / ULTRA.

### Cambiado
- «Descargar todos los iconos» pasa a ~22 MB (~2400 archivos); «Reparar
  iconos» cubre los nuevos. La guía de iconos lista las fuentes y las formas
  sin icono en ninguna fuente fiable (modos de Koraidon/Miraidon, Pichu
  picoreja).
- Capturas de la Dex (escritorio, teléfono, Android e iOS) con los iconos
  nuevos.

## [1.0.2] — 2026-11-23

### Cambiado
- Capturas y demo renovadas: todas las imágenes de los README y de `docs/`
  muestran ya la 1.0 (pestaña Dex, iconos HOME grandes, logo nuevo, versión
  actual e historial plegado en el Arca, NAS y actualizaciones), y el vídeo de
  demostración y su vista previa del README incluyen la Dex con una forma
  Gigamax desbloqueada.

### Corregido
- Desborde de la tarjeta de partida: con el equipo completo, la tarjeta del
  Arca se desbordaba ~4 px en una ventana de 1000×700; ahora los iconos del
  equipo se reducen para caber en tarjetas estrechas.

## [1.0.1] — 2026-11-23

### Cambiado
- Nuevo icono de la app: logo más grande sobre el fondo oscuro de la app. En
  todas las plataformas (icono adaptativo, antiguo y redondo de Android, iOS,
  macOS, Windows y Linux) el logo completo ocupa ~84 % del icono sobre el
  azul noche de la app (`#151927`), sin sombra; en Android es tan grande como
  permite la zona segura de 66 dp, así que ni el círculo ni el squircle lo
  recortan.
- Logo más grande dentro de la app: ahora se recorta a su contenido y se ve
  mayor en la barra lateral (48 px de alto), en la bienvenida (128 px en
  teléfono, 160 px en escritorio) y en Ajustes › Acerca de (88 px).

## [1.0.0] — 2026-11-23

**PKArkTools 1.0: el Arca oficial.** Esta versión añade la **Dex**, una
Pokédex global de todas las partidas del Arca, y cierra la serie 0.1.x.
Respecto a 0.1.x, la 1.0 reúne en una app para Android, iOS, macOS, Windows y
Linux: un Arca de copias inmutables y versionadas en la carpeta que elijas
(varios dispositivos, carpetas de juego como bandeja de entrada, reindexar,
zip); importar desde archivos, carpetas, emuladores y Checkpoint/JKSM; lectura
**y edición** de todas las generaciones, de Rojo/Azul a Escarlata/Púrpura y
Leyendas Z-A (Pokémon, cajas, entrenador, inventario, Pokédex, eventos,
cintas, origen); legalidad con correcciones seguras; detección de saves
dañados y reparación de checksums; formas regionales y alternativas con sus
propios datos; actualizaciones desde la app; y ahora la Dex.

### Añadido
- **Pestaña Dex** (junto a Arca, Actividad y Ajustes): las 1025 especies de la
  Nacional llenas con **todas las partidas**: silueta (sin registrar),
  atenuada (vista), a color (capturada) e insignia ✦ si tienes un variocolor.
- **Progreso**: capturados, vistos, variocolor y formas desbloqueadas, con
  desglose por generación/región y por juego (especies del juego frente a las
  registradas en tus partidas de ese juego).
- **Ficha de especie** solo con datos objetivos (sin textos de la Pokédex ni
  arte oficial): tipos, estadísticas base, habilidades (incluida la oculta),
  ratio de género, la familia evolutiva con sus métodos (de los árboles de
  evolución de PKHeX), formas coleccionables con sus tipos y estadísticas,
  juegos donde aparece, **tus registros** (en qué partidas está vista o
  capturada) y **tus ejemplares** (juego, entrenador, apodo, nivel, variocolor,
  forma, factor Gigamax y hueco), cada uno abre su partida **en su caja con el
  Pokémon resaltado**.
- **Formas especiales desbloqueables**, normal y variocolor por separado, desde
  una tabla de reglas (`SpecialForms`) verificada contra PKHeX: Megas por juego
  (X/Y, ROZA, Sol/Luna, Ultrasol/Ultraluna, Let's Go y Leyendas Z-A, con las
  nuevas de Z-A y Mega Dimensión), Kyogre/Groudon primigenios, Ultra Necrozma
  (Necrozma fusionado en USUL) y Gigamax (un ejemplar con el factor Gigamax del
  PK8 en Espada/Escudo; una por forma en Urshifu y Toxtricity). La piedra u
  orbe en la mochila de esa partida se muestra como indicador. Las bloqueadas
  son siluetas que explican cómo desbloquearlas; Eternamax nunca se
  desbloquea. Reglas: [guía de la Dex](docs/usuario/dex.md).
- **Filtros y búsqueda**: capturados, faltantes, solo vistos, variocolor,
  formas por desbloquear, tipo, generación/región y juego; búsqueda por nombre
  (español o inglés, sin acentos) o número; orden por número o nombre.
- **Living dex** (ajustes de la Dex): una especie cuenta como capturada solo si
  tienes un ejemplar en equipo o cajas, para ver lo que de verdad te falta.

### Rendimiento
- El índice de la Dex se calcula **en segundo plano** al reindexar el Arca o
  importar, una vez por copia (por SHA-256), y se cachea en el índice local
  (drift, esquema 5, `dex_scans`) de forma incremental. Abrir la pestaña solo
  cruza la caché: 50 partidas sintéticas (1500 ejemplares) se construyen,
  agregan y filtran en unos 10 ms; escanear esas 50 partidas lleva unos 0,3 s,
  una sola vez.

### Corregido
- **♂/♀ y otros símbolos ya no salen como un cuadro** (Nidoran♂/♀, el
  selector de género, objetos con ★, atajos con ⌘, ⚠): la app incluye
  subconjuntos de Noto Sans Symbols y Noto Sans Symbols 2 (SIL OFL 1.1) como
  fuente de respaldo, así que se ven igual en Android, iOS, macOS, Windows,
  Linux y en las capturas. Un test comprueba que cada carácter de los nombres
  de especies, formas, movimientos, habilidades, objetos, lugares, cintas y
  eventos (es/en) tiene glifo. El lugar de relleno «－－－» de Gen 5+ ahora se
  muestra como «un lugar desconocido».

### Desarrollo
- pkcore: `GlobalDex`, `SaveDexScan`, `SpecialForms`, `DexForms` y
  `Evolutions`; el oráculo PKHeX vuelca la tabla de Mega/Primigenio/Ultra/
  Gigamax y los árboles de evolución (`tool/gen_dex_tables.sh`).
- Tests de las reglas de desbloqueo (Gigamax con factor en EspEsc, normal y
  variocolor; Megas por juego con piedra; Z-A; nada fuera de juegos válidos;
  huevos), cruce de varias partidas, living dex, filtros, rendimiento y diseño
  en 320×568, 360×800, 430×932 y escritorio.

## [0.1.5] — 2026-11-23

Las formas regionales y alternativas usan sus propios datos en vez de los de
la especie base: Decidueye de Hisui es Planta/Lucha, no Planta/Fantasma. Es
la primera versión que la app puede instalar con su propio botón **Buscar
actualizaciones**.

### Corregido
- **Tipos, estadísticas base y habilidades de las formas** (Alola, Galar,
  Hisui, Paldea, Tauros de Paldea, Rotom, Oricorio, Lycanroc, Urshifu,
  Calyrex, Necrozma, Kyurem, Deoxys, Giratina, Shaymin, los genios, Meloetta,
  Hoopa, Zygarde, Ogerpon, Basculegion, Wormadam, Castform, megas en Let's Go
  y Z-A…): los chips de tipo del equipo, las cajas, la ficha, el editor, la
  Pokédex, la comparación y las tarjetas de partida, las estadísticas
  calculadas y las habilidades salen ahora de los datos de la forma **en el
  juego del save**, incluidos los tipos que cambiaron entre generaciones
  (Gardevoir o Snubbull no son Hada en Gen 3).
- **Legalidad por forma**: los movimientos aprendibles siguen la cadena
  evolutiva de la forma (Sandslash de Alola aprende lo de Sandshrew de Alola),
  los encuentros tienen que coincidir en forma (un Growlithe de Hisui no sale
  de un encuentro de Growlithe de Kanto), las habilidades se comprueban con las
  de la forma y se avisa de una forma que no existe en el juego (Decidueye
  normal en Leyendas Arceus).
- La lista de especies ya no ofrece entradas de formas como especies en
  algunos juegos (p. ej. las «especies» 494+ en Diamante/Perla), y las especies
  que solo existen como forma regional (Growlithe en Leyendas Arceus) están
  disponibles.
- Los Pokémon nuevos reciben el learnset, las habilidades y el género de la
  forma y, en Escarlata y Púrpura, el teratipo del primer tipo de la forma
  (Ogerpon: el de su máscara).

### Añadido
- **Nombres de forma**: «Decidueye (Hisui)», «Rotom (Lavado)», «Tauros
  (Paldea Ardiente)» en la ficha, el equipo, las cajas, los avisos de
  legalidad y la comparación. El selector **Forma** del editor muestra por
  nombre las formas que existen en el juego y al cambiarla actualiza tipos,
  estadísticas, habilidad, género y (Ogerpon) teratipo. La Pokédex nombra las
  formas vistas y muestra cada entrada con su forma.
- Las tarjetas de partida recuerdan las formas del equipo (las entradas
  anteriores muestran la forma base hasta reindexar).

### Desarrollo
- `SpeciesForms` en pkcore: tipos, estadísticas base, habilidades, género,
  presencia, nombres y preevoluciones por (especie, forma, juego).
- El oráculo PKHeX tiene un comando `forms`; `tool/gen_form_data.sh` genera
  los nombres de forma y una tabla versionada de **11 888** combinaciones
  (juego, especie, forma) de todos los juegos de Gen 3–9, que
  `form_data_pkhex_test.dart` compara con pkcore: tipos, estadísticas base,
  habilidades, género, presencia y preevolución, 0 diferencias.

## [0.1.4] — 2026-11-23

PKArkTools puede buscar versiones nuevas y actualizarse: en Android descarga
el APK, comprueba que está firmado con el mismo certificado que la app
instalada y abre el instalador del sistema; en escritorio descarga el archivo
del release donde elijas; en iOS abre la página del release.

### Añadido
- **Buscar actualizaciones** en Ajustes › Acerca de, con la versión
  instalada, y **Buscar actualizaciones automáticamente** (activada por
  defecto): al abrir, como mucho una vez cada 24 horas. La única conexión nueva
  es `api.github.com/repos/Rodriqe/PKArkTools/releases/latest`, sin token y
  con el ETag guardado (una respuesta sin cambios es un 304 y no cuenta para el
  límite de GitHub). La búsqueda automática falla en silencio; el botón explica
  por qué no se pudo comprobar (sin red, límite de GitHub).
- **Aviso de versión nueva**: una tarjeta discreta arriba de Ajustes y un punto
  en el icono de Ajustes, «PKArkTools 0.1.x disponible». Abre una hoja con las
  novedades del release y **Actualizar** y **Omitir esta versión**.
- **Android**: descarga el APK con progreso y cancelable, comprueba su tamaño
  y que su nombre de paquete y sus certificados de firma (SHA-256) coinciden
  con los de la app instalada antes de entregarlo al instalador del sistema;
  si no, no instala nada y lo explica. La primera vez lleva a «Instalar apps
  desconocidas» con una explicación. El APK se borra tras instalar o al
  cancelar. Permiso nuevo: `REQUEST_INSTALL_PACKAGES`.
- **macOS, Windows y Linux**: descarga el zip, el instalador o el tar.gz del
  release con un diálogo «Guardar» que empieza en Descargas y explica el paso
  manual; **Abrir la página del release** está siempre. **iOS** abre la página
  del release.
- Las descargas solo siguen enlaces HTTPS a este repositorio en los dominios
  de GitHub, redirecciones incluidas. Ver
  [Primeros pasos › Actualizar la app](docs/usuario/primeros-pasos.md#7-actualizar-la-app)
  y [Seguridad de datos](docs/seguridad-datos.md).

## [0.1.3] — 2026-11-23

El Arca puede estar en una carpeta de red (NAS): en un Mac con un recurso SMB
(también AFP/NFS/WebDAV) y en Android con un proveedor de documentos SMB. La
app detecta el recurso, avisa claramente cuando no está montado en vez de
tratarlo como un Arca vacía, sondea los cambios de otros dispositivos mientras
está abierta, reintenta los errores pasajeros de red y trata los nombres con
acentos tal como los devuelve SMB en macOS. Probado en un NAS SMB real desde un
Mac; **Android sobre SMB/SAF aún no se ha probado en un dispositivo**.

### Añadido
- **Arca en una carpeta de red (NAS)** en macOS (SMB, también AFP/NFS/WebDAV)
  y Android (SAF con un proveedor de documentos SMB). La carpeta se detecta
  como de red (tabla de montajes con `getfsstat`, sin bloquearse nunca en un
  servidor que no responde) y Ajustes muestra «Carpeta de red (NAS) ·
  NAS/Recurso» con un icono de red. Ver
  [Primeros pasos › En un NAS](docs/usuario/primeros-pasos.md#en-un-nas-carpeta-de-red).
- Pantalla **«Carpeta de red no disponible»** con **Reintentar** y **Elegir
  otra** cuando el recurso no está montado; se reintenta sola al volver a la
  app.
- Las carpetas de red se reindexan cada 60 s mientras la app está en primer
  plano (FSEvents no ve los cambios de otros equipos en SMB), sin solaparse y
  espaciándose si la red va lenta.
- Diálogo de progreso («Importando N de M») en las importaciones grandes.

### Corregido
- Ajustes › Acerca de mostraba la versión 0.1.0 en vez de la instalada.
- Los nombres de carpeta que macOS devuelve descompuestos (NFD) en volúmenes
  SMB/AFP («Pokémon») ya no hacen que cada reindexado quite y vuelva a añadir
  todas las copias y reescriba los archivos principales.
- En recursos SMB de macOS, un archivo con acentos («Pokémon») se encuentra
  aunque el recurso solo responda a su forma descompuesta (visto en un NAS real
  tras listar una carpeta): ya no se da por desaparecido y volver a crearlo ya
  no puede reemplazar la copia existente.
- La app nunca escribe en un recurso desmontado: detecta la carpeta local
  `/Volumes/<recurso>` que puede quedar en su lugar y nunca crea la carpeta
  raíz.
- Elegir una carpeta que ya contiene `PKArkTools/` (o la propia carpeta
  `PKArkTools`, aunque no tenga README) nunca anida otra `PKArkTools/`.

### Cambiado
- Carpetas de red: los errores pasajeros (EAGAIN, ETIMEDOUT, ESTALE, un ENOENT
  momentáneo…) se reintentan con espera creciente y cada operación tiene un
  tiempo máximo; reemplazar un archivo principal aparta el anterior y
  renombra si el servidor no reemplaza al renombrar.
- Los archivos de sistema del NAS y del SO (`._*` AppleDouble, `.DS_Store`,
  `@eaDir`, `#recycle`, `@Recycle`, `.snapshot`, `$RECYCLE.BIN`,
  `Thumbs.db`…) se ignoran y esas carpetas ni se recorren; el listado consulta
  los archivos en paralelo.
- Las carpetas existentes se reutilizan sin distinguir mayúsculas (SMB no las
  distingue), también en Android.

## [0.1.2] — 2026-11-23

Los problemas de la carpeta del Arca se pliegan en una línea en Ajustes y se
pueden arreglar o ignorar desde ahí. Las Arcas creadas con el nombre anterior de
la app se vuelven a leer bien.

### Añadido
- **Problemas del Arca en Ajustes, plegados en una línea**: «3 problemas en
  el Arca» con un icono de gravedad, plegado por defecto. Desplegado, se
  agrupan por tipo con su recuento, una explicación corta en lenguaje claro y
  la ruta relativa de cada archivo. La pestaña Arca muestra como mucho un
  aviso de una línea que lleva a Ajustes; sin problemas, solo un check
  discreto. Ver [El Arca › Problemas del Arca](docs/usuario/arca.md#problemas-del-arca).
- **Arreglar** por archivo, por grupo o **Arreglar todo** (con confirmación
  propia, progreso y resultado «2 arreglados, 1 en cuarentena»): regenera un
  `.json` dañado o que falta desde su save, reconstruye el archivo principal
  y `ultima.json` desde el historial, adopta saves sueltos y copias de
  conflicto de la nube, retira las copias cuyo contenido exacto ya está en el
  historial y guarda como copia nueva un principal cambiado a mano. Nada se
  borra: lo irreparable se mueve a `PKArkTools/_cuarentena/` con una nota,
  tras comprobarlo por su SHA-256.
- **Copias duplicadas en el historial** (mismo SHA-256 en la misma carpeta
  de entrenador, por ejemplo tras importar una carpeta que contenía el
  Arca): Arreglar conserva la más antigua y mueve las demás, con su `.json`,
  a `PKArkTools/_cuarentena/duplicados/` con una nota. Las restauraciones no
  cuentan: repiten contenido a propósito.
- **Ignorar** por archivo o por grupo: se oculta del resumen hasta que el
  archivo cambie (ruta + tamaño + fecha) y se guarda solo en los ajustes de
  este dispositivo; **Mostrar ignorados (N)** los lista para deshacerlo.

### Corregido
- Arcas creadas cuando la app aún tenía su nombre anterior: todos sus `.json`
  (esquema `<nombre anterior>-snapshot`) salían como dañados y el paso a
  `historial/` fallaba en cada reindexado. Ahora se leen como propios y se
  reescriben con el esquema actual al migrar.
- Importar una carpeta que contiene el propio Arca (por ejemplo `ROMs/Saves`)
  ya no reimporta cada copia del historial como copia nueva con la fecha de
  hoy.
- Las copias de conflicto de la nube de copias del historial (`… (1).sav`)
  se ignoraban en silencio; ahora se listan para retirarlas o adoptarlas. Una
  copia cuyo SHA-256 no coincide al leerla ahora se avisa al reindexar.

### Cambiado
- Ajustes ya no muestra las listas largas y siempre desplegadas de problemas,
  bandeja de entrada, principales cambiados a mano y saves sueltos: están en
  el resumen plegado.

## [0.1.1] — 2026-11-23

La carpeta del Arca deja a la vista la última versión de cada partida con el
nombre que usa el juego, con las copias en `historial/`; las carpetas de 0.1.0
se migran solas. Iconos de Pokémon HOME para las 1025 especies, más grandes.

### Añadido
- **Última versión a la vista**: cada carpeta de entrenador del Arca tiene el
  archivo de la última versión con el nombre que usa el juego (`main` en
  Switch y 3DS, `SaveData.bin` en DBPR, `savedata.bin` en Let's Go,
  `<Juego>.sav`/`.dsv`/`.srm`… en GB, GBA y DS), un `ultima.json` derivado y
  las copias inmutables en `historial/`. El historial es la fuente de verdad:
  el principal se escribe de forma atómica (también por SAF) y se regenera
  desde él. Ver [El Arca › La carpeta por dentro](docs/usuario/arca.md#la-carpeta-por-dentro).
- **Principal cambiado a mano**: se detecta al reindexar (SHA-256 fuera del
  historial), nunca se pisa ni se borra y se ofrece **Guardar como nueva
  copia**.
- **Ficha de la partida**: «Versión actual · fecha» destacada con
  **Exportar** (con el nombre del juego) y **Abrir carpeta**; el historial
  queda plegado debajo. Ajustes del Arca explica la estructura.
- **Carpetas por juego (opcional)**: tras elegir la carpeta se pregunta una
  vez si crearlas (todos, elegir o ahora no); también en **Ajustes › Crear
  carpetas de juegos**, con selector por generación, plataforma o los juegos
  que ya tienes. Cada una lleva un `LEEME.txt` con qué save dejar.
- **Bandeja de entrada**: un save suelto en `PKArkTools/<Juego>/` se valida, se
  guarda como copia nueva de su entrenador (pasa a ser la última versión) y se
  retira tras verificar el hash; lo ilegible o de otro juego se queda con
  aviso y **Mover a <juego>**.
- **Demo video**: vídeo de demostración de 40 s
  ([`docs/media/pkarktools-demo.mp4`](docs/media/pkarktools-demo.mp4)) con
  vista previa animada al principio del README. Se graba en el emulador
  Android headless con partidas sintéticas
  (`integration_test/demo_video_test.dart`, `tool/record_demo_video.sh`) y se
  monta con ffmpeg (`tool/make_demo_video.sh`), también en versiones vertical
  y cuadrada en español para redes.
- **Iconos de Gen 9 y Leyendas Z-A**: los Pokémon usan ahora los iconos de
  caja de Pokémon HOME del repositorio de sprites de Smogon / Pokémon Showdown
  (`smogon/sprites`, commit fijo): las **1025 especies** y 330 formas
  (regionales, Paldea, Ogerpon, Urshifu, Alcremie, Vivillon…) con un mapeo
  explícito especie-forma → archivo. Antes, de la 906 en adelante salían
  iniciales. Objetos, Balls, tipos y cintas siguen saliendo de PKHeX.

### Cambiado
- **Iconos más grandes**: la escala de cada grupo se calcula a partir del
  contenido no transparente de todo el set (percentil 92) para que llene el
  88 % del hueco, igual para todos los iconos del grupo, sin recortes ni
  deformación; antes se escalaba el lienzo entero y el Pokémon ocupaba ~40 %.
  Arte de píxeles con escala entera o vecino más próximo. Ver
  [antes/después](docs/screenshots/iconos_antes_despues.png).
- Variocolor: la nueva fuente no tiene iconos variocolor, así que se mantiene
  la insignia y el borde dorado.
- «Descargar todos los iconos» pasa a ~16 MB (2168 archivos); la caché de la
  versión anterior se borra sola. Ajustes › Acerca de indica ambas fuentes.
- **Restaurar** crea una entrada nueva «Restaurada» en el historial y
  actualiza la última versión (el historial nunca se reescribe); escribir
  también en el archivo original es una opción del mismo diálogo.
- **Migración automática** de las carpetas de 0.1.0: las copias sueltas
  `fecha_hash.*` pasan a `historial/` verificando cada SHA-256 antes de retirar
  la original; idempotente y segura ante cortes. El `README.txt` de la raíz se
  actualiza.
- Las copias de conflicto de la nube del archivo principal (`main (1)`,
  `conflicted copy`) se retiran si su contenido ya está en el historial.
- Índice local (drift) a esquema 4: sin la restricción única
  `(partida, sha256)`.

### Limitaciones conocidas
- Formas sin icono propio en HOME (megas nuevas de Leyendas Z-A, Teraforma de
  Terapagos, tipos de Silvally, modos de Koraidon/Miraidon…) usan el icono de
  la especie.
- Sin iconos variocolor: el Pokémon variocolor se marca con el borde dorado y
  la insignia ✦.
- Las de 0.1.0 siguen vigentes (Leyendas Z-A y Crear Pokémon, Windows/Linux
  validados solo en la CI, iPhone/iPad compilando desde el código).

## [0.1.0] — 2026-11-23

Primera versión publicada. Descargas en
[Releases](https://github.com/Rodriqe/PKArkTools/releases/tag/v0.1.0): APK de
Android, app de macOS (zip sin notarizar), Windows (instalador y zip
portátil, sin firmar) y Linux (tar.gz); iPhone/iPad compilando desde el
código. Las builds de Windows y Linux solo se han validado compilándolas en la
CI.

### Lo que incluye
- **Arca** de copias inmutables y verificadas (SHA-256) en la carpeta que
  elijas, multi-dispositivo mediante la nube, con historial, notas, comparar,
  restaurar, exportar y zip completo; filtros, orden y búsqueda.
- **Importar** archivos o carpetas enteras: emuladores de GB/GBA/DS y Switch
  (y sus ports de Android), volcados de cartucho y Checkpoint/JKSM; detección
  por contenido.
- **Lectura** de todos los juegos principales de Rojo/Azul a Leyendas Z-A.
- **Editor** con borrador y deshacer: Pokémon, cajas, entrenador, inventario,
  Pokédex, eventos, cintas y origen; Pokémon sueltos `.pk1`…`.pa9`.
- **Legalidad** con las reglas y tablas de encuentros de PKHeX y correcciones
  seguras; diagnóstico y reparación de checksums.
- Iconos bajo demanda, colores por versión, temas claro y oscuro, español e
  inglés. Android, iOS/iPadOS, macOS, Windows y Linux.

### Añadido
- Releases desde la CI: en cada tag `v*`, APK de Android (firmado con el
  keystore de los secretos de GitHub o, si no hay, con la clave debug), zip de
  macOS, instalador y zip de Windows y tar.gz de Linux, en un borrador de
  Release con las notas de este CHANGELOG (`tool/release_notes.py`). Windows
  y Linux también se compilan en cada push y pull request.
- Filtros en la pestaña Arca, combinables y con recuento por opción:
  generación, consola, origen (emulador, port Android/iOS, Checkpoint/JKSM,
  cartucho), juego con su color de versión, estado (daño, legalidad, editadas,
  varias copias) y fecha de la última copia; orden por reciente, entrenador,
  juego, horas o copias. Hoja inferior en el teléfono, panel lateral en
  escritorio, chips quitables, estado vacío y selección recordada por
  dispositivo.
- Preparación como código abierto: `CONTRIBUTING.md` (es/en),
  `CODE_OF_CONDUCT.md`, `SECURITY.md`, plantillas de issues y PR, y
  `.github/workflows/ci.yml` (análisis y tests en Ubuntu; en tags `v*`, APK
  release y app de macOS como borrador de Release). README en inglés (`README.md`) y español
  (`README.es.md`) con logo, funcionalidades, juegos, capturas y descargo de
  responsabilidad.
- Documentación completa en `docs/`: guía de usuario, formatos soportados,
  arquitectura, desarrollo, seguridad de datos, licencias y auditoría de
  publicación en tiendas.
- `tool/check_links.py`: verificación de enlaces, anclas e imágenes de los
  `.md` (en `tool/ci.sh`).
- Privacy Manifest de iOS (`PrivacyInfo.xcprivacy`), `CFBundleLocalizations`
  (es, en) en iOS y macOS y `NSPhotoLibraryUsageDescription`.

### Corregido
- Leyendas Z-A: los Pokémon creados con «Crear Pokémon» llevan versión,
  nivel, fecha y lugar de encuentro y nivel de obediencia válidos (antes
  `DateCalendarInvalidMet` y `TransferObedienceLevel` en PKHeX), con avisos y
  corrección para los ya guardados; los huecos vacíos del equipo no se
  reescriben; el tiempo de juego se lee y escribe (antes 0:00:00); mensaje
  claro si el save es de una revisión desconocida.
- Iconos: lo descargado se valida (PNG completo y del tamaño del índice), la
  escritura es atómica, los fallos transitorios tienen una segunda pasada y
  Ajustes muestra cuántos faltan con un botón **Reparar iconos**. Antes podían
  quedar iconos vacíos o truncados sin aviso.
- Iconos con proporciones coherentes: cada sprite se pinta con su lienzo
  original a la escala de su grupo (Pokémon, objetos, Balls, tipos, cintas),
  sin recortar ni estirar; antes un Joltik salía tan grande como un Wailord.
- Leyendas Z-A: los Pokémon creados o editados (nivel, especie, forma o
  movimientos) llevan las flags de movimientos «plus» que tocan por su nivel y
  learnset, como PKHeX (sin `PlusMoveSufficientLevelMissing`), y se quitan las
  imposibles. Nuevo aviso de legalidad con corrección para los ya guardados.
- Android release sin permiso `INTERNET`: los iconos no se descargaban en las
  builds de tienda.
- Sandbox de macOS sin `network.client`: los iconos no se descargaban en la app
  firmada.
- `flutter build appbundle` terminaba en error con rutas con espacios
  (`apkanalyzer`); `tool/android_setup.sh` ahora lo parchea.

### Limitaciones conocidas
- Leyendas Z-A: un Pokémon hecho con **Crear Pokémon** puede no casar con las
  tablas de encuentros de PKHeX (`EncInvalid`) aunque el resto de sus datos
  sean válidos; la app no inventa un encuentro concreto.
- Windows y Linux solo se han validado compilándolos en la CI: nadie los ha
  probado todavía en un PC real.
- iPhone/iPad: sin distribución (ni App Store ni TestFlight); hay que
  compilar la app desde el código con Xcode.

## Cintas, iconos, origen, colores y logo — 2026-11-22
### Añadido
- Cintas y marcas de Gen 3–9 en el editor (grupos, filtro, dar/quitar todas,
  cinta mostrada) con avisos de legalidad al estilo de `RibbonVerifier`.
- Iconos (sprites) bajo demanda desde los recursos de PKHeX en GitHub (commit
  fijo) con caché, límites, reintentos y respaldo sin conexión; Ajustes ›
  Iconos.
- Sección Origen: juego, lugar, nivel y fecha de encuentro, huevo, traspasos y
  Ball, con selectores válidos por juego.
- Colores oficiales por versión en el Arca (un color o la pareja en diagonal);
  versión deducida o fijada a mano.
- Logo nuevo en todas las plataformas, splash nativo y `tool/gen_branding.py`.
- Capturas de escritorio offscreen con `flutter test` (nunca se abre una
  ventana).
### Corregido
- Insignia de variocolor dentro de los límites del avatar.

## Pulido móvil — 2026-11-22
### Añadido
- Diseño de teléfono: pestañas en píldora, filtros como chips, cajas con
  flechas y deslizar, hojas inferiores, editor a pantalla completa, FAB que se
  contrae; tests sin desbordes en 320×568, 360×800 y 430×932 al 100 % y 130 %.
- Capturas de iPhone SE, iPhone 16 Pro y Android.
### Corregido
- Checksums de Sol/Luna y Ultrasol/Ultraluna: firma MemeCrypto del bloque 36.

## Android — 2026-11-22
### Añadido
- Entorno Android dentro del proyecto (`tool/android_setup.sh`,
  `tool/android_env.sh`), compilación opcional en `tool/ci.sh`.
- Prueba de humo en emulador headless (`tool/android_smoke.sh`): selector SAF
  real, permiso persistente, guardado y reindexado por SAF.

## El Arca en una carpeta — 2026-11-22
### Añadido
- El Arca vive en una carpeta elegida por el usuario (save + `.json` por
  copia), multi-dispositivo mediante la nube, índice drift reconstruible,
  reindexado incremental, saves sueltos adoptables y tolerancia a conflictos
  de nube.
- Permisos persistentes: bookmarks en iOS/macOS, SAF en Android.
- Migración del Arca interna anterior y cambio de carpeta con verificación.

## Validación con saves reales — 2026-11-22
### Añadido
- Oráculo diferencial con PKHeX (`tools/pkhex_oracle`,
  `tool/compare_with_pkhex.sh`).
- Pruebas opcionales con saves reales en `.ref/real-saves/`.
### Corregido
- Lectura y legalidad alineadas con PKHeX en saves reales de SoulSilver y
  Espada; legalidad Gen 3/4 sin falsos positivos; huecos vacíos de Gen 4+
  como el juego.

## Fase 4: Pokédex, eventos y legalidad completas — 2026-11-22
### Añadido
- Pokédex de Gen 6–9 con Pokédex regionales, formas, género y variocolor.
- Eventos con nombre en X/Y, ORAS, SM, USUM, Let's Go y DBPR.
- Legalidad de encuentros contra las tablas de PKHeX (Gen 3–9).
- Balls por juego (Hisui incluidas).
- Robustez: exportación verificada, saves dañados en solo lectura, tests de
  mutación de los 22 formatos.

## Fase 3: Pokédex, eventos, legalidad de orígenes y Arca masiva — 2026-11-22
### Añadido
- Pokédex (Gen 1–5) y editor de eventos (Gen 1–5, Gen 8–9).
- Legalidad de orígenes con correcciones seguras.
- Importación en bloque con resumen, Arca en zip con manifiesto y comparación
  de copias.

## Fase 2: escritura y editor — 2026-11-22
### Añadido
- Escritura de saves Gen 1–9 y entidad `Pkm` (PK1–PK9, PB7, PB8, PA8, PA9).
- Editor con borrador y deshacer: Pokémon, cajas, entrenador e inventario;
  legalidad básica.
- Inventario de Leyendas Arceus y Z-A; Oro/Plata coreano.

## Fase 1: el Arca — 2026-11-22
### Añadido
- `pkcore`: detección y lectura de saves Gen 1–9 con SwishCrypto.
- App Flutter: Arca de saves con importación, detalle e historial; SAF en
  Android; CI local.

## Inicio — 2026-11-21
- Commit inicial.
