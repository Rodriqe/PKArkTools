# Herramientas de juego: huevos, RNG, QR, Nuzlocke y eventos

Cinco herramientas que trabajan sobre una partida abierta. Salvo que se diga lo
contrario, **no escriben nada hasta que guardas**: pasan por el borrador de la
partida (se pueden deshacer) y se guardan como una **copia nueva en el Arca**;
el original nunca se toca. Todo Pokémon que crean o cambian se comprueba con el
validador de legalidad (y, en las pruebas, con PKHeX: 0 inválidos).

<p>
  <img src="../screenshots/es/v28-1-guarderia.png" width="180" alt="Guardería y huevos">
  <img src="../screenshots/es/v28-2-rng.png" width="180" alt="RNG: naturaleza y PID">
  <img src="../screenshots/es/v28-3-qr.png" width="180" alt="Compartir un equipo por QR">
  <img src="../screenshots/es/v28-4-nuzlocke.png" width="180" alt="Nuzlocke">
  <img src="../screenshots/es/v28-5-eventos.png" width="180" alt="Eventos del mundo">
</p>

## Guardería y huevos

*Herramientas de la partida → Guardería y huevos* (Gen 3 a 9, menos Let's Go,
Leyendas Arceus y Z-A).

1. Elige **dos Pokémon de la partida** como padres. La app te dice si pueden criar
   (mismo grupo huevo, macho y hembra o un Ditto, sin grupo *Desconocido*) y, si
   no, por qué.
2. **Generar huevo** construye la cría con las reglas de herencia de ese juego:
   la **naturaleza** de la Piedra Eterna, **3 IVs heredados** (5 con el Lazo
   Destino desde Gen 4, y un stat fijo con los objetos Poder), la **Ball** de la
   madre (Gen 6+), la **habilidad** de la madre (Gen 5+) y **un movimiento huevo**
   (del macho en Gen 3–5; de cualquiera desde Gen 6). El huevo sale de un
   **encuentro de huevo real** del juego, así que es legal.
3. **Poner huevo en el equipo** (o en la primera caja libre) lo deja sin
   eclosionar; **Eclosionar ahora** deja el Pokémon ya nacido.

Límites: los bebés de incienso (Azurill, Munchlax, Happiny…) piden que un padre
lleve su incienso (Gen 3–7); Phione/Manaphy no se generan; y solo se hereda **un**
movimiento huevo (con más, PKHeX exige una cadena de crianza que no se puede
comprobar). Los padres se eligen de la partida: no se lee la guardería del save.

## RNG: naturaleza y PID

*Editor de un Pokémon de Gen 3 o 4 → RNG.* Enseña el **PID**, el **método** del
generador (1, 2 o 4) y la **semilla** de la que salió, y los IVs. Para **cambiar la
naturaleza conservando el variocolor** busca otro PID **real del mismo método**
con el mismo variocolor, género y habilidad. Las naturalezas que no se pueden salen
tachadas, con el motivo.

- Un Pokémon que salió de un **huevo** no sigue ningún método: el PID es libre y
  los IVs **no cambian**.
- Con un método (salvajes y fijos de Gen 3; fijos y regalos de Gen 4), los IVs salen
  de las tiradas que siguen al PID, así que **cambian** (se elige la semilla con los
  IVs más parecidos). La pantalla enseña los de antes y los de después.
- Los **salvajes de Gen 4** quedan fuera: PKHeX comprueba que el fotograma encaje
  con la ranura y el nivel del encuentro y eso no se puede reproducir.

## Equipos por QR

En *Competitivo → Mis equipos*, el menú de un equipo tiene **Compartir por QR** y la
barra tiene **Escanear un QR**. El QR lleva el **texto de Showdown** del equipo (los
largos van comprimidos con el prefijo `PKARK1:`).

- **Android e iOS**: escanea con la cámara (se pide el permiso solo al abrir el
  escáner).
- **Escritorio**: no hay cámara; se elige una **imagen** con el código.
- Al escanear, el equipo se guarda en **Mis equipos**; y en *Crear desde un set* hay
  una pestaña **QR** que lo pasa directamente al constructor de sets.

## Nuzlocke y dónde atrapar

*Herramientas de la partida → Nuzlocke y dónde atrapar.*

- **Encuentros**: lee la partida (Gen 3 a 7) y enseña el **primer Pokémon capturado
  en cada lugar** según su lugar de encuentro, y los lugares **sin encuentro todavía**.
  Eliges una **caja de caídos**: lo que está en ella cuenta como caído. Esa elección se
  guarda en `Nuzlocke/` del Arca (un archivo pequeño por partida, sin datos personales
  en el nombre). La partida no se modifica.
- **Dónde atrapar**: busca una especie y enseña las rutas, el tipo de encuentro
  (salvaje, fijo, regalo, intercambio, incursión) y los niveles en ese juego, de las
  mismas tablas que usa el legalizador. Si la especie no sale sola, dice de qué
  preevolución se captura. El detalle de hierba, surf o caña todavía no está en las
  tablas.

## Eventos del mundo

*Herramientas de la partida → Eventos del mundo.* Cada acción cambia flags y
constantes con el nombre que les da PKHeX; si el save no las tiene con ese nombre, la
acción no se ofrece. Nada de esto crea Pokémon.

- **Reloj interno** (Rubí/Zafiro/Esmeralda): si la pila del cartucho se agotó,
  activa el reinicio del reloj del juego (la flag y la constante «Reset RTC»); después,
  en el juego, se mantiene Arriba + Select + B en la pantalla de título.
- **Legendarios errantes** (Gen 4: Diamante/Perla, Platino, HeartGold/SoulSilver):
  especie, nivel, PS, PID y si ya vaga. Solo lectura; el mapa se enseña como número.
- **Encuentros fijos que se pueden repetir** (Esmeralda y Rojo Fuego/Verde Hoja): vuelven
  a aparecer en el mapa (Kyogre, Groudon, Rayquaza, Regirock, Lugia, Ho-Oh, las aves
  legendarias, Mewtwo, los Snorlax…) borrando la flag de «no aparecer».
- **Eventos oficiales**: Ticket Eón (Rubí/Zafiro/Esmeralda), Ticket Aurora y Místico
  (Esmeralda, Rojo Fuego/Verde Hoja) y GS Ball (Cristal): el objeto llega a las Llaves y
  el juego lo da por recibido.

No se ofrecen (no hay una fuente fiable del formato): los errantes de Gen 3, los
encuentros fijos de Gen 4 y de Rubí/Zafiro, y el Mapa Marino.
