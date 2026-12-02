# Primeros pasos

## 1. Elige la carpeta del Arca

En el primer arranque la app te pide **una carpeta**. Todas tus copias vivirán
ahí como archivos normales, legibles sin la app:

```
<carpeta elegida>/PKArkTools/
  README.txt                                   explica la estructura
  Pokémon Esmeralda/                           carpeta del juego (y bandeja de entrada)
    LEEME.txt                                  qué save dejar aquí (opcional)
    MAY (12345)/
      Pokémon Esmeralda.sav                    LA ÚLTIMA VERSIÓN, lista para el juego
      ultima.json                              qué copia del historial es la última
      historial/
        2026-11-20_183042_3fa9c2d1.sav         cada copia, byte a byte (inmutable)
        2026-11-20_183042_3fa9c2d1.sav.json    SHA-256, juego, entrenador, TID/SID,
                                               horas, origen, notas, dispositivo
```

En cada carpeta de entrenador, **el archivo de arriba es siempre la última
versión** con el nombre que espera el juego (`main` en Switch y 3DS,
`SaveData.bin` en Diamante Brillante / Perla Reluciente, `savedata.bin` en
Let's Go, `<Juego>.sav` / `.dsv` / `.srm`… en GB, GBA y DS): cópialo tal cual
al juego o al emulador. Todo lo anterior queda en `historial/`. Más detalles en
[El Arca › La carpeta por dentro](arca.md#la-carpeta-por-dentro).

<p>
  <img src="../screenshots/v2/mac_01_onboarding_logo.png" width="640" alt="Bienvenida en escritorio">
</p>

* **Elegir carpeta** abre el selector del sistema. En Android es el selector
  de carpetas del sistema (Storage Access Framework): navega hasta la carpeta,
  pulsa «Usar esta carpeta» y luego «Permitir». La app conserva el permiso
  aunque reinicies el teléfono.
* **Usar carpeta local de la app** guarda el Arca dentro de la app. En iOS esa
  carpeta se ve en la app Archivos («En mi iPhone › PKArkTools»).
* Puedes cambiarla cuando quieras en **Ajustes › Carpeta del Arca › Cambiar
  carpeta…**: la app **copia** todas las copias con una barra de progreso y
  comprueba cada una por SHA-256 en el destino. La carpeta anterior **nunca se
  toca**: cuando hayas comprobado la nueva, puedes borrarla tú.

<p>
  <img src="../screenshots/32_reindexado.png" width="380" alt="Ajustes: carpeta del Arca y reindexado">
  <img src="../screenshots/33_cambiar_carpeta.png" width="380" alt="Cambiar de carpeta: copiar">
</p>

## 2. Carpetas de tus juegos (opcional)

Justo después de elegir la carpeta, la app pregunta **«¿Quieres crear las
carpetas de tus juegos?»**, para que sepas dónde dejar cada save:

* **Sí, todos los juegos** crea `PKArkTools/<Juego>/` para todos los juegos
  soportados, cada una con un `LEEME.txt` corto que dice qué archivo dejar y
  con qué nombre suele venir (Switch: `main` de JKSM/Checkpoint o del
  emulador; 3DS: `main` de Checkpoint; DS: `.sav`/`.dsv`; GBA: `.sav`).
* **Elegir juegos…** abre un selector con casillas: todos, ninguno, los que ya
  tienes en el Arca, por plataforma o por generación.
* **Ahora no** no crea nada y no vuelve a preguntar. Puedes hacerlo cuando
  quieras en **Ajustes › Carpeta del Arca › Crear carpetas de juegos**.

<p>
  <img src="../screenshots/v2/mac_40_carpetas_juegos_pregunta.png" width="420" alt="Pregunta: crear las carpetas de los juegos">
  <img src="../screenshots/v2/mac_41_carpetas_juegos_selector.png" width="420" alt="Selector de carpetas de juegos">
</p>

Las carpetas de juego son también una **bandeja de entrada**: deja un save
suelto en `PKArkTools/<Juego>/` (sin renombrarlo) y al abrir la app se recoge
solo. Ver [El Arca › Bandeja de entrada](arca.md#bandeja-de-entrada).

## 3. Varios dispositivos

No hay cuentas ni inicio de sesión. Si la carpeta del Arca está en un servicio
que sincroniza (iCloud Drive, Google Drive, OneDrive, Dropbox, Syncthing…),
todos tus dispositivos comparten el mismo Arca:

* Cada copia del historial es un archivo con nombre único (fecha + hash) que
  **nunca se sobrescribe**, así que dos dispositivos no pueden pisarse. El
  archivo de la última versión se recalcula desde el historial: si dos
  dispositivos lo escriben a la vez, gana la copia más nueva y las «copias en
  conflicto» que deje la nube (`main (1)`…) se retiran solas si su contenido ya
  está en el historial.
* Al abrir la app y al volver a primer plano se revisa la carpeta
  (reindexado incremental). En escritorio, además, se vigilan los cambios.
  También puedes pulsar **Ajustes › Reindexar**.
* Si dos dispositivos importaron el mismo save, se muestra una sola vez.
* Los marcadores de archivos aún no descargados (`.icloud`), los temporales y
  las «copias en conflicto» de los servicios de nube se ignoran sin fallar.

Sugerencias por plataforma: Android → Google Drive o Documentos; iOS/macOS →
iCloud Drive; Windows → OneDrive; Linux → Syncthing.

### En un NAS (carpeta de red)

**Una carpeta de red (NAS por SMB/AFP/NFS/WebDAV, un proveedor SMB de Android
o un servidor de la app Archivos de iOS) no puede ser el Arca.** Sí sirve para
**importar** saves desde ella (Importar carpeta). Al elegir la carpeta del Arca,
la app rechaza las carpetas de red con este aviso: «Las carpetas de red (NAS)
sirven para importar saves, pero no como Arca. Elige iCloud Drive, una carpeta
local o una carpeta sincronizada en la nube».

Si una versión anterior dejó el Arca en un NAS, la app la abre **en solo
lectura**: puedes verla, pero no escribe, cambia, mueve ni borra nada allí (ni
siquiera archivos de comprobación). Un aviso ofrece **Copiar a una carpeta
nueva**: copia todo, verificado por SHA-256, a la carpeta que elijas y deja el
NAS exactamente como estaba. Si el NAS no está montado al abrir la app,
aparece **«Carpeta de red no disponible»** con **Reintentar** y **Elegir
otra**; la app nunca la trata como un Arca vacía.

## 4. Prueba con partidas de ejemplo

Con el Arca vacía (o desde Ajustes) pulsa **Probar con partidas de ejemplo**:
se crean saves sintéticos válidos de varias generaciones, sin datos reales ni
contenido con copyright. Es la forma más rápida de ver el editor.

<img src="../screenshots/09_arca_vacia.png" width="480" alt="Arca vacía con partidas de ejemplo">

## 5. Si se pierde el acceso a la carpeta

Si el sistema retira el permiso (bookmark caducado, permiso revocado en Ajustes
del sistema, unidad desconectada), la app muestra una pantalla para
**reintentar** o **elegir otra carpeta**. Tus copias siguen en la carpeta: no
se borra nada.

Si la carpeta está en un NAS que no está montado, la pantalla es **«Carpeta de
red no disponible»** (ver [En un NAS](#en-un-nas-carpeta-de-red)).

<img src="../screenshots/34_acceso_perdido.png" width="380" alt="Acceso perdido a la carpeta">

## 6. Versiones anteriores

Si usabas una versión con el Arca interna (SQLite + blobs en
`Documentos/PKArkTools/arca`), la app la copia a la carpeta elegida
conservando fechas, orígenes y notas. Solo si todas las copias se verifican,
la carpeta antigua se aparta a `.arca-anterior` (no se borra).

Si tu carpeta del Arca es de PKArkTools 0.1.0 (copias sueltas
`fecha_hash.sav` en la carpeta del entrenador), al abrirla la app las **mueve
solas a `historial/`** y genera el archivo de la última versión. Cada copia se
verifica por SHA-256 antes de retirar la original; si se corta a mitad, la
siguiente vez termina el trabajo sin duplicar ni perder nada.

## 7. Actualizar la app

Al abrir, PKArkTools mira **como mucho una vez al día** si hay una versión
nueva publicada en GitHub. Si la hay, aparece una tarjeta discreta
**«PKArkTools 0.1.x disponible»** arriba de **Ajustes** y un punto en el
icono de Ajustes. La tarjeta abre una hoja con las **novedades** del release
y los botones **Actualizar** y **Omitir esta versión** (no vuelve a avisar de
esa versión; sí de la siguiente).

En **Ajustes › Acerca de** ves la versión instalada, el botón **Buscar
actualizaciones** (consulta en ese momento y te dice si estás al día o por qué
no se pudo comprobar) y la opción **Buscar actualizaciones automáticamente**
(activada por defecto; desactívala si no quieres ninguna consulta al abrir).
Sin red, la búsqueda automática no muestra nada.

Ahí mismo se recuerda que **PKArkTools no está afiliado a Nintendo, The
Pokémon Company ni Game Freak**. La app no incluye ni enlaza ROMs, claves ni
firmware: usa solo tus propios saves.

<p>
  <img src="../screenshots/android/v2_47_update_notice.png" width="200" alt="Aviso de versión nueva en Ajustes (Android)">
  <img src="../screenshots/android/v2_48_update_sheet.png" width="200" alt="Novedades y botón Actualizar (Android)">
  <img src="../screenshots/v2/mac_46_update.png" width="420" alt="Hoja de actualización en macOS">
</p>

**Cómo se actualiza en cada sistema:**

- **Android**: **Actualizar** descarga el APK del release (con progreso; puedes
  cancelar), comprueba su tamaño y que **está firmado con el mismo certificado
  que la app instalada**, y abre el instalador del sistema: confirmas y la app
  se cierra y se abre ya actualizada, con tus copias, ajustes y la carpeta del
  Arca. La primera vez Android pide permitir **«Instalar apps desconocidas»**
  para PKArkTools: la app te lleva a esa pantalla; actívalo, vuelve y pulsa
  otra vez **Actualizar**. El APK descargado se borra al terminar o al
  cancelar.
- Si la firma **no coincide** (el archivo no es el oficial, o tienes instalada
  una versión de prueba firmada con otra clave), **no se instala** y la app lo
  explica. Para pasar de una versión de prueba a la oficial: deja tus copias en
  la carpeta del Arca (o exporta un zip), desinstala e instala la nueva.

  <p>
    <img src="../screenshots/android/v2_49_update_permission.png" width="200" alt="Permitir «Instalar apps desconocidas»">
    <img src="../screenshots/android/v2_51_update_signature_blocked.png" width="200" alt="Firma distinta: no se instala">
  </p>

- **macOS, Windows y Linux**: **Descargar** baja el archivo del release y te
  deja elegir dónde guardarlo (empieza en Descargas). Luego:
  - macOS: cierra PKArkTools, descomprime el zip y arrastra `PKArkTools.app` a
    Aplicaciones sustituyendo la anterior. La app está firmada y notarizada
    por Apple: se abre con doble clic. Desde la web del release también
    puedes bajar el `.dmg` y arrastrar la app a Aplicaciones.
  - Windows: cierra PKArkTools y ejecuta el instalador (`…-setup.exe`).
  - Linux: descomprime el `tar.gz` y sustituye la carpeta anterior.

  Tus copias y ajustes se conservan. **Abrir la página del release** lleva a
  GitHub si prefieres descargarlo desde el navegador.
- **iPhone y iPad**: no se puede instalar desde la app; **Actualizar** abre la
  página del release.

Siguiente: [Importar saves](importar.md).
