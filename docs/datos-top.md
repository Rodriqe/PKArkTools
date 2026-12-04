# Datos del «Top» de Competitivo

`data/champions/meta.json` lo regenera `tool/gen_champions_meta.py` cada día
(`.github/workflows/champions-meta.yml`, 03:15 UTC, después de
`champions-data.yml`) y solo se sube a `main` si cambió. La app lo descarga
(como mucho cada 24 h; GET anónimo; ver `champions_meta.dart`).

Esquema (`schemaVersion` 1): `regulation` (código y nombre, el de
`champions.json`), `generatedAt`, y tres secciones que pueden ser `null`:
`usage` (fuente con URL y mes, 50 Pokémon con habilidades, objetos, movimientos
y repartos «naturaleza + 6 puntos»), `teams` (20 equipos de Top 8) y `events`
(últimos torneos con 1.º, 2.º y Top 4). Cada sección lleva su `source` (nombre,
URL, fechas, formato).

## Fuentes evaluadas

| Fuente | Qué da | Uso |
|---|---|---|
| **Smogon, estadísticas mensuales** (`smogon.com/stats/<AAAA-MM>/`) | Uso y detalle (habilidades, objetos, movimientos, repartos con naturaleza y puntos) de `gen9championsvgc2026reg<código>` (corte 1630). Archivos de texto públicos, sin API ni clave. No hay licencia escrita: son datos públicos de la comunidad, se usan con atribución y una petición al día. | **Sí**: Top de Pokémon. |
| **Limitless VGC** (`play.limitlesstcg.com/api`) | Torneos de VGC por formato (`M-C`…), clasificación y equipos (naturaleza, objeto, habilidad, movimientos; sin reparto de puntos). API pública **sin clave** según su guía de desarrolladores (límite 50 peticiones / 5 min; la clave solo se da a proyectos públicos con un uso legítimo). El script hace ≤ 25 peticiones al día separadas 7 s, sin cabeceras de usuario. | **Sí**: Top de equipos y ganadores. |
| Play! Pokémon (resultados oficiales) | Resultados sin API ni equipos descargables. | No: sin API ni condiciones que permitan automatizarlo; no se rasca la web. |
| Pikalytics, VGC Stats, etc. | Sin API pública / condiciones que lo permitan. | No. |

Limitless solo recoge torneos de la comunidad (en su mayoría en línea): los
equipos «ganadores» son los de esos torneos, no los de los eventos oficiales.

## Reglas del generador

* Smogon: formato `gen9champions` + nombre de la regulación sin símbolos
  (`VGC 2026 Reg M-C` → `gen9championsvgc2026regmc`); el mes más reciente de
  los tres últimos que lo tenga. Smogon publica un mes solo cuando acaba, así
  que con una regulación nueva no hay estadísticas durante ~un mes.
* **Uso desde torneos** (`usage.source.kind = "tournaments"`, esquema 2): si
  Smogon no tiene el formato vigente, el uso se calcula con Limitless: torneos
  de la regulación (`format` = código y fecha ≥ inicio de `champions.json`),
  terminados y de ≥ 16 jugadores (hasta 40, los más recientes). Uso = % de
  equipos que llevan el Pokémon (una vez por equipo); objetos, movimientos,
  habilidades y naturalezas = % entre los equipos que lo llevan (sin reparto de
  puntos). Mínimo 3 torneos y 50 equipos; por debajo, el uso queda vacío. La
  fuente guarda `from`/`to`, `tournaments` y `teams`. En cuanto Smogon publica
  el formato se usa Smogon (`kind = "smogon"`; sin `kind` = Smogon).
* **Sets sugeridos** (sección `sets`, para «Sets sugeridos» de Mis equipos y de
  la calculadora de estadísticas): 1–3 sets por Pokémon, solo con estadísticas
  de uso (nunca el texto de análisis de Smogon, que es de su autoría). Con
  Smogon: los 3 repartos más comunes (naturaleza y puntos) sobre el objeto, la
  habilidad y los 4 movimientos más usados, para los Pokémon con ≥ 1 % de uso.
  Con torneos (Limitless, mismos torneos que el uso): combinaciones completas
  (objeto + habilidad + naturaleza + 4 movimientos, sin importar el orden)
  repetidas en ≥ 2 equipos, las 3 más comunes; si ninguna se repite, un único
  set «compuesto» (`composite`) con lo más común de cada campo. Mínimo 10
  equipos por Pokémon (`minTeams`). Las listas de torneo no traen puntos, así
  que esos sets no llevan `sp`. Se prefiere Smogon cuando tiene el formato.
* **Nunca datos de otra regulación**: si cambia la regulación y no hay datos
  se escribe un documento vacío (no se conserva el anterior), y la app ignora
  cualquier sección cuya regulación no sea la vigente («M-D acaba de empezar:
  el uso aparece cuando se jueguen torneos»).
* Limitless: torneos con `format` igual al código de la regulación o, mientras
  Limitless no tenga ese formato (llega como `CUSTOM`, vacío o el de la
  anterior), con fecha ≥ inicio de la regulación y un nombre que la nombre
  («M-D», «Reg D», «RegMD»…; se rechazan los que nombran otra, «Reg MC»).
  Cada equipo debe ser legal con la lista de `champions.json` (si no, se
  descarta; y el torneo si la mayoría lo es). `source.used` de cada sección
  lista los torneos usados. De los últimos 30 días, ya terminados (todos con
  puesto) y de ≥ 32 jugadores (≥ 48 para «Equipos»).
* Un documento vacío vale mientras la regulación no haya tenido datos; nunca
  sustituye a uno de la misma regulación que sí los tenía. Falla sin escribir
  nada si algo
  es de otra regulación o si no pasa la validación (`--validate`). Una sección que hoy no se pudo
  bajar conserva la anterior si es de la misma regulación.
* Pruebas con copias reales recortadas: `tool/fixtures/champions_meta/` y
  `tool/test_gen_champions_meta.py`.
