# Tu colección: Banco, variantes, Living Dex y Salón de la Fama

*Tu colección* es un «HOME» propio dentro del Arca. Se abre con el botón **Tu
colección** de la cabecera del Arca y reúne cuatro herramientas. En todas, **las
partidas solo cambian con una copia nueva en el Arca** (la original sigue en el
historial) y nada se escribe fuera de la carpeta del Arca.

<p>
  <img src="../screenshots/es/v27-1-banco.png" width="200" alt="Banco con sus cajas con nombre">
  <img src="../screenshots/es/v27-2-variantes.png" width="200" alt="Variantes vinculadas del mismo Pokémon">
  <img src="../screenshots/es/v27-3-livingdex.png" width="200" alt="Living Dex con lo que tienes">
  <img src="../screenshots/es/v27-4-salon.png" width="200" alt="Salón de la Fama">
</p>

## Banco de Pokémon

- Cajas **sin límite y con nombre** (30 huecos cada una), guardadas en
  `Arca/Bank/<id>.json`: un archivo por caja (unos 10 KB), con el formato
  documentado en [Formatos](../formatos.md#banco-de-pokémon). Al sincronizar con la
  nube, dos dispositivos que tocan cajas distintas no chocan.
- Cada Pokémon se guarda **tal como era en su juego** (`.pk4`, `.pk7`, `.pk9`…); el
  Banco no convierte nada al entrar.
- **Traer de una partida**: eliges la partida, los Pokémon (o llegas desde la
  *selección múltiple* de una caja con **Banco**), la caja del Banco y si quieres
  **mover** o **copiar**. Mover crea una copia nueva de la partida sin esos
  Pokémon; copiar la deja intacta.
- **Sacar a una partida**: se usan las mismas reglas de [transferencia](transferir.md) y
  el mismo validador de legalidad que la transferencia en lote. En la vista previa
  ves, Pokémon a Pokémon, adónde irá o por qué no puede ir (ilegal, objeto que se
  perdería, sin sitio, no existe en ese juego…).
- Se escribe primero lo que **añade** y después lo que **quita**: si algo falla a
  medias, un Pokémon queda repetido, nunca perdido. Una caja eliminada se aparta
  a `_cuarentena/eliminados/`. En una carpeta de red el Banco es de solo lectura.

## Variantes vinculadas

El mismo Pokémon (mismo PID o constante de cifrado + entrenador original + TID/SID)
que está en varias partidas y en el Banco se muestra **una sola vez, con sus
versiones**. **Actualizar las demás versiones** pasa lo que ganó la más avanzada:
nivel y experiencia, EVs, cintas y estadísticas de concurso (Gen 3/4), con vista
previa. Solo se aplica si el resultado sigue siendo legal, y **nunca hacia una
generación anterior** si lo dejaría ilegal. Gen 1 y 2 no tienen PID y no se
vinculan.

## Living Dex con lo que tienes

Elige una partida de destino y la caja inicial: la app propone un plan que
**mueve solo Pokémon reales tuyos** (del Banco y de otras partidas) a las cajas de
destino en orden de Pokédex, usa la **evolución por intercambio** de la 2.5 donde
hace falta y **lista los que faltan** (o los que no caben). No genera ninguno y
no escribe nada hasta que **Revisar y aplicar** y confirmes; entonces se crean
copias nuevas del destino y de cada origen que cambia.

## Salón de la Fama

Línea de tiempo **de solo lectura** con los equipos campeones de todas tus
partidas, con sus sprites, fecha y entrenador. Se lee de Gen 3 (Rubí/Zafiro/
Esmeralda y Rojo Fuego/Verde Hoja: sin fecha) y de Gen 6 (X/Y y Rubí Omega/Zafiro
Alfa: con fecha y entrenador). Gen 4, 5, 7, 8 y 9 no se leen: no hay una fuente
fiable de su formato.
