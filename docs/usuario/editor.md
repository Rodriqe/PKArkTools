# Editor

## Borrador, deshacer y guardar

Toda edición vive en un **borrador** con deshacer/rehacer (⌘Z / ⇧⌘Z en Mac,
Ctrl+Z / Ctrl+Shift+Z en Windows y Linux; botones en teléfono). Al terminar:

* **Guardar en el Arca** crea una copia nueva (origen = edición) con una nota
  de cambios. La copia anterior sigue en el historial.
* **Exportar** escribe el archivo listo para el juego o el emulador,
  conservando su contenedor; antes de entregarlo se relee y se verifica.

El archivo original nunca se modifica.

<img src="../screenshots/15_guardar_en_arca.png" width="480" alt="Guardar en el Arca">

## Pokémon

Especie y forma, apodo, nivel/EXP, naturaleza (y menta en Gen 8+), habilidad,
objeto, movimientos y PP, IVs/EVs (AVs en Let's Go, GVs en Leyendas Arceus) con
presets, variocolor (PID/EC regenerados según la generación), género, amistad,
Poké Ball, OT/TID/SID, idioma y teratipo (Escarlata/Púrpura). Los buscadores
tienen autocompletado y las estadísticas (al nivel actual) se calculan en
vivo. La calculadora de estadísticas está en
[Competitivo](competitivo.md#calculadora-de-estadísticas).

<p>
  <img src="../screenshots/10_editor_pokemon.png" width="420" alt="Editor de Pokémon">
  <img src="../screenshots/11_editor_estadisticas.png" width="420" alt="Estadísticas en vivo">
  <img src="../screenshots/17_editor_movil.png" width="150" alt="Editor en móvil">
</p>

Las **formas** regionales y alternativas tienen sus propios datos en cada
juego: Decidueye de Hisui es Planta/Lucha, con sus estadísticas y su habilidad
oculta (Intrépido). El selector **Forma** muestra por nombre las formas que
existen en el juego del save; al cambiarla se actualizan tipos, estadísticas,
habilidad (misma ranura), género y, en Ogerpon, el teratipo. El nombre de la
forma se ve en la ficha, el equipo, las cajas y los avisos («Decidueye (Hisui)»).

<p>
  <img src="../screenshots/35_forma_hisui.png" width="420" alt="Decidueye de Hisui en el editor">
  <img src="../screenshots/36_selector_forma.png" width="420" alt="Selector de forma">
</p>

Las Balls de cada juego son las que existían en él (las de Hisui con su nombre
propio); una Ball traída de otro juego se conserva.

## Cajas

* Toca un Pokémon para editarlo.
* **Arrastra** para mover o intercambiar, también entre equipo y cajas o
  soltando sobre el nombre de otra caja. En teléfono, flechas y deslizar para
  cambiar de caja.
* Clonar, borrar y renombrar cajas.
* **Importar .pkX** / **Exportar como .pkX**: Pokémon sueltos del formato del
  juego (un `.pk5` no entra en Espada/Escudo, por ejemplo).

<p>
  <img src="../screenshots/12_cajas_arrastrando.png" width="420" alt="Cajas arrastrando">
  <img src="../screenshots/v2/mac_04_cajas_iconos.png" width="420" alt="Cajas con iconos">
</p>

## Selección múltiple

**Mantén pulsado** un Pokémon (en escritorio, **Mayús, Cmd o Ctrl + clic**) para
empezar a elegir; después **toca** o **arrastra** sobre otros huecos del equipo y
de las cajas para añadirlos o quitarlos. Solo cambia el hueco: un aro dorado y
una marca ✓ (contornos, iconos e insignias son los de siempre). Abajo aparece la
barra de acciones:

| Acción | Qué hace |
|---|---|
| **Mover a caja** | Lleva todos a los primeros huecos libres de la caja que elijas (equipo o cajas). El equipo no puede quedarse vacío. |
| **Duplicar** | Una copia de cada uno en el primer hueco libre de las cajas (como «Clonar»). |
| **A otra partida** | Abre [Transferir](transferir.md) con la selección ya elegida. Solo desde la copia más reciente y sin cambios pendientes. |
| **Exportar Showdown** | El texto de Showdown de todos los elegidos. |
| **Ordenar** | Reparte los elegidos de las cajas entre los huecos que ocupan según número de Pokédex, tipo, generación, nivel o variocolor primero. |
| **Liberar** | Pide confirmación y los quita. Es **un solo paso de deshacer** hasta que guardes; el archivo original no se toca. |
| **Evolucionar los que puedan** | Evoluciona por intercambio los que cumplen lo que pide el juego (ver más abajo). |

En táctil, la pulsación larga empieza la selección (ya no arrastra un Pokémon:
usa **Mover a caja**); en escritorio se sigue arrastrando para mover. Mientras
hay selección no se arrastra, para poder elegir arrastrando.

<p>
  <img src="../screenshots/v25/v25-1-seleccion.png" width="200" alt="Selección múltiple en el teléfono">
  <img src="../screenshots/v25/v25-desktop-seleccion.png" width="520" alt="Selección múltiple en escritorio">
</p>

## Entrenador

Nombre, dinero, TID/SID, tiempo jugado y género donde el juego lo guarda.

### Medallas

Cada medalla de gimnasio se pone o quita tocándola, con su **icono real**.
Solo cambia el flag de la medalla: no toca eventos, líderes vencidos ni nada más.

| Juego | Medallas |
|---|---|
| Rojo/Azul, Amarillo | Kanto (byte de medallas) |
| Oro/Plata/Cristal | Johto y, plegadas, Kanto (2 bytes; en Oro/Plata/Cristal Mineral va antes que Tormenta en el campo, la app lo respeta) |
| Rubí/Zafiro/Esmeralda | Hoenn (flags de evento 0x807 / 0x867) |
| Rojo Fuego/Verde Hoja | Kanto (flags de evento 0x820) |
| Diamante/Perla/Platino | Sinnoh (byte del entrenador) |
| HeartGold/SoulSilver | Johto y, plegadas, Kanto (dos bytes del entrenador) |
| Negro/Blanco, Negro 2/Blanco 2 | Teselia (cada juego con sus ocho; Ponzoña y Ola solo en Negro 2/Blanco 2) |
| X/Y | Kalos |
| Rubí Omega/Zafiro Alfa | Hoenn |
| Diamante Brillante/Perla Reluciente | Sinnoh (flags de sistema 124–131) |

**No disponible:** Sol/Luna y Ultrasol/Ultraluna (pruebas, no medallas), Let's
Go, Espada/Escudo (Galar), Leyendas Arceus y Z-A, Escarlata/Púrpura (Paldea):
no se conoce un campo de medallas verificable en esos formatos y la app no se
inventa uno. Los nombres en español son los de WikiDex / los textos de los
juegos.

### Pokédex de la partida

Debajo de las medallas (y en la pestaña Pokédex): **Marcar todo como visto** y
**Marcar todo como capturado** (con confirmación). Solo cambian las marcas de
las especies que existen en ese juego, con sus géneros y formas donde el juego
los guarda; lo capturado y el variocolor que ya hubiera se conservan, y no se
agrega ningún Pokémon.

<img src="../screenshots/v25/v25-4-medallas.png" width="200" alt="Medallas y Pokédex de la partida">
Nombre, dinero, TID/SID, tiempo jugado y género donde el juego lo guarda.

<img src="../screenshots/13_entrenador.png" width="420" alt="Entrenador">

## Inventario

Bolsillos del juego con cantidades y, en Gen 1, también el PC. Los objetos
llevan su icono.

<img src="../screenshots/14_inventario.png" width="420" alt="Inventario">

### Atajos de la mochila

Encima de la lista de cada bolsillo:

* **Rellenar este bolsillo** sube al máximo del bolsillo la cantidad de los
  objetos que ya tienes (no añade objetos nuevos).
* **Kit de curación**, **Poké Balls** y **Todas las MT** añaden los objetos de
  ese kit y suben los que ya tienes: Pociones, Revivir, curas de estado y Éter;
  todas las Poké Balls corrientes (la Master Ball, de una en una); todas las MT
  (no las MO). Solo usan objetos que **existen en ese juego** y respetan el
  máximo por objeto y los huecos de cada bolsillo (lo que no cabe se avisa).
  Los kits que no tienen sentido no aparecen (en Gen 1 las MT comparten los 20
  huecos del bolsillo de objetos: no hay «Todas las MT»).
* **Los objetos clave no se tocan**: ni su bolsillo ni, en Gen 1 (que los mezcla
  con el resto), las MO, los fósiles, la Bici o las llaves.

Los cambios se aplican con **Aplicar cambios**, como el resto de la mochila.

<img src="../screenshots/v25/v25-3-mochila.png" width="200" alt="Atajos de la mochila">

## Pokédex

Visto/capturado por especie y, según el juego, género, variocolor y formas.
Filtros, búsqueda y Pokédex regionales con su numeración (Galar, Isla de la
Armadura, Corona Nieve, Paldea, Kitakami, Arándano, Hisui, Luminalia…).
Mantén pulsado (o clic derecho) para el detalle por especie. **Completar** y
**Limpiar** piden confirmación y respetan las especies y formas que existen en
el juego. En Leyendas Arceus el nivel de investigación es de solo lectura (el
juego lo calcula de las tareas).

<p>
  <img src="../screenshots/24_pokedex_switch.png" width="420" alt="Pokédex de Espada/Escudo">
  <img src="../screenshots/25_pokedex_detalle.png" width="420" alt="Detalle de la Pokédex">
</p>

## Evolución por intercambio

Evoluciona dentro de la partida los Pokémon que lo hacen por intercambio o por
intercambio con objeto: Kadabra → Alakazam, Machoke, Graveler, Haunter, Onix +
Revestimiento Metálico → Steelix, Slowpoke/Poliwhirl + Roca del Rey, Seadra +
Escama Dragón, Scyther + Revestimiento Metálico, Porygon + Mejora, Porygon2 +
Disco Extraño, Electabuzz + Electrizador, Magmar + Magmatizador, Rhydon +
Protector, Dusclops + Tela Terrible, Clamperl + Diente/Escama Marina, Feebas +
Escama Bella, Boldore, Gurdurr, Spritzee + Saquito, Swirlix + Nata Montada,
Phantump y Pumpkaboo.

* **Dónde**: en la ficha de un Pokémon (menú ⋮ → *Evolución por intercambio…*),
  en el botón *Evolución por intercambio* de las herramientas (lista de todos los
  que pueden) o con *Evolucionar los que puedan* en la selección múltiple.
* **Cuándo se ofrece**: solo si el juego tiene la especie evolucionada (y su
  forma) y, cuando hace falta objeto, ese objeto existe en el juego y el Pokémon
  lo lleva (si no, la pantalla dice qué le falta). Feebas + Escama Bella no se
  ofrece en Diamante Brillante/Perla Reluciente (el objeto no salió allí).
* **Qué cambia, como en el juego**: especie y forma (con sus tipos y
  estadísticas), la habilidad (misma ranura) y el apodo si era el de la especie
  anterior; el **objeto se consume**; la Pokédex registra la especie nueva como
  vista y capturada. **No cambian**: nivel, experiencia, ataques (no se añade
  ninguno), PID, IVs/EVs, Ball, origen ni entrenador original. Desde Gen 6 el
  Pokémon pasa a ser «de intercambio»: el último entrenador (HT) es quien lo
  recibe; si el Pokémon es del propio dueño del save, el compañero de
  intercambio se guarda como `PKArk`.
* **Excluidos**: Karrablast ↔ Shelmet (Escavalier y Accelgor evolucionan
  intercambiando *el par* a la vez; con un solo Pokémon no se puede hacer bien),
  y los juegos sin intercambio (Leyendas Arceus, Leyendas Z-A) o donde PKHeX
  exige datos que la app no tiene (Let's Go: altura, peso y PC por especie).
* **Legalidad**: el resultado pasa por el validador antes de guardar y queda como
  **copia nueva** en el Arca; comprobado con PKHeX (448 evoluciones, 0 inválidas,
  ver [Desarrollo](../desarrollo.md)).

<img src="../screenshots/v25/v25-5-evolucion.png" width="200" alt="Evolución por intercambio de Onix">

## Eventos

Flags y constantes del juego con búsqueda por nombre o número, filtro «con
nombre» y lista completa; desplegable cuando la constante tiene valores
conocidos. En Gen 8–9 cada flag es un bloque del save y se muestra con su
nombre si PKHeX lo documenta (si no, con su clave hexadecimal). En Gen 1 la
lista es cruda (no hay tabla fiable de nombres).

> **Aviso:** tocar eventos puede romper la partida. La app lo recuerda antes de
> abrir el editor de eventos. Exporta y prueba siempre en una copia.

<img src="../screenshots/27_eventos_gen7.png" width="480" alt="Eventos de Ultrasol">

## Cintas y marcas

Cintas de Gen 3–9 y marcas (Espada/Escudo, Escarlata/Púrpura, Leyendas Arceus
y Z-A) agrupadas en concursos, batalla, conmemorativas, eventos y marcas, con
icono, nombre y descripción. Filtro «solo las que tiene», **dar todas las
válidas**, **quitar todas** y **cinta mostrada** (Gen 8+). Ver los avisos
asociados en [Legalidad](legalidad.md).

<p>
  <img src="../screenshots/v2/mac_07_cintas.png" width="420" alt="Cintas en escritorio">
  <img src="../screenshots/android/v2_07_cintas.png" width="150" alt="Cintas en Android">
</p>

## Origen

Juego de origen con su color, lugar de captura con su nombre real, nivel y
fecha, huevo (lugar y fecha), entrenador original, traspasos (Parque Compi,
Pokétransfer, Poké Transporter/Banco, HOME) y Ball con su icono. Los selectores
ofrecen solo lugares donde aparece la especie y Balls de ese juego; un
desajuste se marca con los lugares válidos.

<p>
  <img src="../screenshots/v2/mac_06_origen.png" width="420" alt="Origen en escritorio">
  <img src="../screenshots/ios/v2_pro_06_origen.png" width="150" alt="Origen en iPhone">
</p>

## Pokémon oscuros (Colosseum y XD)

En los Pokémon que fueron oscuros aparece la sección **Pokémon oscuro**: su
estado (oscuro o purificado), el id oscuro y el **medidor de corazón**, que se
puede ajustar dentro del rango del juego. **Marcar como purificado** pide
confirmación: en el juego, purificar da la Cinta Nacional, la experiencia
acumulada y a veces movimientos; aquí solo cambia el estado y se añade la
Cinta Nacional. Un Pokémon oscuro no se puede mover a un save de GBA hasta
purificarlo; uno purificado de XD llega con la marca de encuentro fatídico,
como al intercambiarlo en el juego. Los Pokémon sueltos son `.ck3`
(Colosseum) y `.xk3` (XD).

### Marca de Pokémon oscuro

En los saves de Colosseum y XD, los Pokémon que **siguen siendo oscuros** se
reconocen de un vistazo:

* **Cajas y equipo**: un halo morado detrás del Pokémon y una pequeña
  insignia con un corazón roto. Mantén pulsada la insignia (o pasa el ratón
  por encima) para ver qué significa.
* **Cabecera del editor**: el chip **Pokémon oscuro** y el progreso de la
  purificación (cuánto se ha abierto el corazón y lo que queda del medidor).
* Un Pokémon **purificado** no lleva marca en las cajas ni en el equipo; en el
  editor la cabecera dice **Purificado**.

La marca solo se muestra en Colosseum y XD: si llevas un Pokémon purificado a
otro juego, allí no aparece. Es solo informativa; no cambia nada del save.

<p>
  <img src="../screenshots/gamecube/03_xd_shadow_pokemon.png" width="420" alt="Pokémon oscuro en XD">
  <img src="../screenshots/gamecube/05_colosseum_purified.png" width="420" alt="Pokémon purificado en Colosseum">
</p>

## Saves en solo lectura

Si el save tiene datos ilegibles o checksums rotos se abre en **solo lectura**
y el editor no está disponible; ver
[Saves dañados y reparar checksums](reparar-checksums.md).

Siguiente: [Legalidad y avisos](legalidad.md).
