// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'PKArkTools';

  @override
  String get navArca => 'Arca';

  @override
  String get navActivity => 'Actividad';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get arcaTitle => 'Tu Arca';

  @override
  String arcaSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partidas a salvo',
      one: '1 partida a salvo',
      zero: 'Aún no hay partidas',
    );
    return '$_temp0';
  }

  @override
  String get importAction => 'Importar';

  @override
  String get importFile => 'Importar archivo';

  @override
  String get importFolder => 'Importar carpeta';

  @override
  String get importSheetTitle => 'Añadir al Arca';

  @override
  String get importFileDesc =>
      'Saves de cartucho o exportados: .sav, .srm, .dsv, main…';

  @override
  String get importFolderDesc =>
      'Carpetas de Checkpoint, JKSM o de emuladores de Switch. Se buscan saves dentro.';

  @override
  String get emptyTitle => 'Tu Arca está vacía';

  @override
  String get emptyBody =>
      'Importa un save para guardar una copia segura con su historial. Nada sale de este dispositivo.';

  @override
  String get loadDemo => 'Probar con partidas de ejemplo';

  @override
  String demoLoaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se añadieron $count partidas de ejemplo',
      one: 'Se añadió 1 partida de ejemplo',
    );
    return '$_temp0';
  }

  @override
  String hoursShort(int hours) {
    return '$hours h';
  }

  @override
  String get playTime => 'Tiempo de juego';

  @override
  String get trainerId => 'ID';

  @override
  String get secretId => 'ID secreta';

  @override
  String get inBoxes => 'En cajas';

  @override
  String get copies => 'Copias';

  @override
  String lastCopy(String date) {
    return 'Última copia: $date';
  }

  @override
  String get team => 'Equipo';

  @override
  String get boxes => 'Cajas';

  @override
  String get history => 'Historial';

  @override
  String get emptyTeam => 'Sin Pokémon en el equipo';

  @override
  String get notSupportedStorage =>
      'Este juego todavía no muestra equipo ni cajas; llegará en una próxima fase. El entrenador y el historial ya funcionan.';

  @override
  String get shiny => 'Variocolor';

  @override
  String get egg => 'Huevo';

  @override
  String level(int level) {
    return 'Nv. $level';
  }

  @override
  String get export => 'Exportar';

  @override
  String get restore => 'Restaurar';

  @override
  String get viewing => 'En pantalla';

  @override
  String get view => 'Ver';

  @override
  String get latest => 'Más reciente';

  @override
  String exportDone(String path) {
    return 'Exportado a $path';
  }

  @override
  String exportFailed(String error) {
    return 'No se pudo exportar: $error';
  }

  @override
  String get restoreTitle => '¿Restaurar esta copia?';

  @override
  String restoreBody(String path) {
    return 'Se reemplazará el archivo original:\n$path\n\nAntes, el Arca guardará una copia del archivo actual para que puedas volver atrás.';
  }

  @override
  String get cancel => 'Cancelar';

  @override
  String get restoreDone => 'Copia restaurada en su ubicación original';

  @override
  String restoreFailed(String error) {
    return 'No se pudo restaurar: $error';
  }

  @override
  String get restoreUnavailable =>
      'Esta copia no tiene un archivo original accesible. Usa Exportar para guardarla donde quieras.';

  @override
  String get importResultTitle => 'Importación terminada';

  @override
  String importAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copias nuevas',
      one: '1 copia nueva',
    );
    return '$_temp0';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ya estaban en el Arca',
      one: '1 ya estaba en el Arca',
    );
    return '$_temp0';
  }

  @override
  String importFailedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos no reconocidos',
      one: '1 archivo no reconocido',
    );
    return '$_temp0';
  }

  @override
  String get done => 'Listo';

  @override
  String get openSave => 'Abrir partida';

  @override
  String folderScanning(int count) {
    return 'Buscando saves… $count archivos revisados';
  }

  @override
  String folderFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saves encontrados',
      one: '1 save encontrado',
      zero: 'No se encontraron saves',
    );
    return '$_temp0';
  }

  @override
  String get folderNoneHint =>
      'Revisa que la carpeta tenga archivos de save (no ROMs). En emuladores de Switch elige la carpeta nand/user/save.';

  @override
  String importSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar $count saves',
      one: 'Importar 1 save',
    );
    return '$_temp0';
  }

  @override
  String get deleteSave => 'Eliminar del Arca';

  @override
  String get deleteTitle => '¿Eliminar esta partida del Arca?';

  @override
  String deleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Sus $count copias guardadas se moverán a la carpeta _cuarentena del Arca.',
      one: 'Su copia guardada se moverá a la carpeta _cuarentena del Arca.',
    );
    return '$_temp0 No se borra nada.';
  }

  @override
  String get delete => 'Eliminar';

  @override
  String get checksumValid => 'Checksum correcto';

  @override
  String get activityEmpty =>
      'Aquí verás cada copia que entre al Arca, en orden.';

  @override
  String get theme => 'Tema';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Sistema';

  @override
  String get about => 'Acerca de';

  @override
  String get aboutBody =>
      'PKArkTools guarda copias versionadas de tus partidas de Pokémon de todas las generaciones. Es software libre (GPL-3.0) y porta lógica de PKHeX.Core. No incluye ROMs, claves ni contenido de los juegos.';

  @override
  String get licenses => 'Licencias de código abierto';

  @override
  String get sampleData => 'Datos de ejemplo';

  @override
  String get sampleDataDesc =>
      'Añade partidas sintéticas para explorar la app.';

  @override
  String get originFile => 'Archivo';

  @override
  String get originFolder => 'Carpeta';

  @override
  String get originSaf => 'Carpeta del emulador';

  @override
  String get originDemo => 'Ejemplo';

  @override
  String get originRestore => 'Respaldo antes de restaurar';

  @override
  String genLabel(int gen) {
    return 'Gen $gen';
  }

  @override
  String get boxEmpty => 'Caja vacía';

  @override
  String loadError(String error) {
    return 'No se pudo leer esta copia: $error';
  }

  @override
  String get moreActions => 'Más acciones';

  @override
  String pokemonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pokémon',
      one: '1 Pokémon',
    );
    return '$_temp0';
  }

  @override
  String snapshotOf(String date) {
    return 'Copia del $date';
  }

  @override
  String get searchHint => 'Buscar por entrenador o juego';

  @override
  String noResults(String query) {
    return 'Nada coincide con «$query»';
  }

  @override
  String get ability => 'Habilidad';

  @override
  String get addItem => 'Añadir objeto';

  @override
  String get addToSlot => 'Añadir al hueco';

  @override
  String get addToTeam => 'Añadir al equipo';

  @override
  String andMore(int count) {
    return '…y $count cambios más';
  }

  @override
  String get applyChanges => 'Aplicar cambios';

  @override
  String get avs => 'Valores de despertar (AV)';

  @override
  String get ball => 'Poké Ball';

  @override
  String get baseTotal => 'Total base';

  @override
  String get boxFull => 'Esa caja está llena';

  @override
  String get boxesFull => 'Todas las cajas están llenas';

  @override
  String get changeNote => 'Descripción de los cambios';

  @override
  String get changesStayInDraft =>
      'Los cambios van al borrador; el archivo original no se toca.';

  @override
  String get clonePokemon => 'Clonar en la primera caja libre';

  @override
  String clonedTo(String slot) {
    return 'Clon colocado en $slot';
  }

  @override
  String get createPokemon => 'Crear Pokémon';

  @override
  String get createPokemonDesc =>
      'Con tu nombre de entrenador, tu ID y movimientos de su nivel';

  @override
  String get deletePokemon => 'Borrar del save';

  @override
  String get discard => 'Descartar';

  @override
  String get discardDraftBody =>
      'Se perderán todas las ediciones que no hayas guardado en el Arca.';

  @override
  String get discardDraftTitle => '¿Descartar los cambios?';

  @override
  String get discardPokemonBody =>
      'Los cambios de este Pokémon no se aplicarán al borrador.';

  @override
  String get discardPokemonTitle => '¿Salir sin aplicar?';

  @override
  String get dragHint =>
      'Arrastra un Pokémon para moverlo o intercambiarlo; suéltalo en el nombre de una caja para enviarlo allí. Pulsación larga o Mayús/Cmd + clic para elegir varios.';

  @override
  String get dragHintGb =>
      'En Game Boy las cajas son listas: al mover o borrar, los Pokémon se reordenan sin huecos.';

  @override
  String get dragHintTouch =>
      'Mantén pulsado un Pokémon para elegirlo y toca o arrastra para añadir más: la barra de abajo los mueve de caja, los duplica, los envía a otra partida y más.';

  @override
  String get dvs => 'DVs (valores determinantes)';

  @override
  String editBoxName(int box, String name) {
    return 'Caja $box renombrada a «$name»';
  }

  @override
  String editClear(String species, String slot) {
    return '$species borrado de $slot';
  }

  @override
  String get editInventory => 'Inventario actualizado';

  @override
  String editMove(String from, String to) {
    return 'Movido de $from a $to';
  }

  @override
  String get editPokemon => 'Editar Pokémon';

  @override
  String editSet(String species, String slot) {
    return '$species en $slot';
  }

  @override
  String get editTrainer => 'Datos del entrenador actualizados';

  @override
  String get editedSuffix => 'editado';

  @override
  String evTotal(int total, int max) {
    return '$total / $max';
  }

  @override
  String get evs => 'EVs (puntos de esfuerzo)';

  @override
  String get experience => 'Experiencia';

  @override
  String get exportFile => 'Exportar archivo';

  @override
  String exportPokemon(String ext) {
    return 'Exportar como .$ext';
  }

  @override
  String exportReady(String path) {
    return 'Archivo listo para el juego en $path';
  }

  @override
  String get female => 'Chica';

  @override
  String get form => 'Forma';

  @override
  String get formBase => 'Normal';

  @override
  String formN(int n) {
    return 'Forma $n';
  }

  @override
  String get friendship => 'Amistad';

  @override
  String get gender => 'Género';

  @override
  String get gvs => 'Niveles de esfuerzo (GV)';

  @override
  String get heldItem => 'Objeto equipado';

  @override
  String get hiddenAbility => 'oculta';

  @override
  String get hours => 'Horas';

  @override
  String get hpDerived => 'El DV de PS se deriva del resto';

  @override
  String get importInvalidPokemon =>
      'El archivo no contiene un Pokémon válido (checksum incorrecto).';

  @override
  String importPokemon(String ext) {
    return 'Importar .$ext';
  }

  @override
  String get importPokemonDesc => 'Un Pokémon exportado de este mismo formato';

  @override
  String importWrongFormat(String got, String want) {
    return 'Un .$got no es compatible con este juego; necesita .$want.';
  }

  @override
  String importedPokemon(String species) {
    return '$species importado al borrador';
  }

  @override
  String get inventoryApplied => 'Inventario aplicado al borrador';

  @override
  String get inventoryUnsupported =>
      'El inventario de este juego todavía no se puede editar.';

  @override
  String get itemWrongPouch => 'Este objeto no suele ir en este bolsillo';

  @override
  String get ivs => 'IVs (valores individuales)';

  @override
  String get keepEditing => 'Seguir editando';

  @override
  String leaveDraftBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hay $count cambios sin guardar en el Arca.',
      one: 'Hay 1 cambio sin guardar en el Arca.',
    );
    return '$_temp0 Si sales, se descartan.';
  }

  @override
  String get leaveDraftTitle => '¿Salir sin guardar?';

  @override
  String get legalityClean => 'Sin avisos de legalidad básicos.';

  @override
  String get legalityHint => 'Son solo avisos: puedes guardar igualmente.';

  @override
  String legalityTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avisos',
      one: '1 aviso',
    );
    return '$_temp0';
  }

  @override
  String get legendBase => 'Base';

  @override
  String get levelLabel => 'Nivel';

  @override
  String get male => 'Chico';

  @override
  String get maxPpUps => 'Más PP al máximo';

  @override
  String get mint => 'Menta (naturaleza de stats)';

  @override
  String get minutes => 'Minutos';

  @override
  String get money => 'Dinero';

  @override
  String moneyMax(int max) {
    return 'Máximo $max';
  }

  @override
  String moveN(int n) {
    return 'Movimiento $n';
  }

  @override
  String get nature => 'Naturaleza';

  @override
  String get neutral => 'neutra';

  @override
  String get newPokemon => 'Nuevo Pokémon';

  @override
  String get nickname => 'Apodo';

  @override
  String get no => 'No';

  @override
  String get noChanges => 'Sin cambios: el borrador coincide con esta copia';

  @override
  String get noMatches => 'Sin resultados';

  @override
  String get none => 'Ninguno';

  @override
  String get originEdit => 'Edición';

  @override
  String get otGender => 'Género del entrenador';

  @override
  String get otName => 'Entrenador original';

  @override
  String get pokemon => 'Pokémon';

  @override
  String get pouchBalls => 'Poké Balls';

  @override
  String get pouchBattle => 'Combate';

  @override
  String get pouchBerries => 'Bayas';

  @override
  String get pouchCandy => 'Caramelos y materiales';

  @override
  String get pouchEmpty =>
      'Este bolsillo está vacío. Añade objetos con el buscador.';

  @override
  String get pouchFull => 'Bolsillo lleno';

  @override
  String get pouchIngredients => 'Ingredientes';

  @override
  String get pouchItems => 'Objetos';

  @override
  String get pouchKey => 'Objetos clave';

  @override
  String get pouchMail => 'Cartas';

  @override
  String get pouchMedicine => 'Botiquín';

  @override
  String get pouchPc => 'PC';

  @override
  String get pouchTms => 'MT y MO';

  @override
  String get pouchTreasure => 'Tesoros';

  @override
  String pouchUsage(int used, int capacity) {
    return '$used / $capacity';
  }

  @override
  String get pouchZ => 'Cristales Z / mejoras';

  @override
  String get ppUps => 'Más PP';

  @override
  String get presetClear => 'Limpiar';

  @override
  String get presetMaxAvs => 'Todos a 200';

  @override
  String get presetMaxGvs => 'Todos a 10';

  @override
  String get presetMaxStatExp => 'Todo al máximo';

  @override
  String get presetPerfectIvs => 'IVs perfectos';

  @override
  String get presetPhysWall => 'Muro físico';

  @override
  String get presetPhysical => 'Atacante físico';

  @override
  String get presetSpecWall => 'Muro especial';

  @override
  String get presetSpecial => 'Atacante especial';

  @override
  String get presetZeroAttack => '0 en Ataque';

  @override
  String get presetZeroSpeed => '0 en Velocidad';

  @override
  String get redo => 'Rehacer';

  @override
  String get removeItem => 'Quitar';

  @override
  String get restorePp => 'Rellenar PP';

  @override
  String get revert => 'Revertir';

  @override
  String get saveDraftBody =>
      'Se crea una copia nueva en el Arca con estos cambios. La copia actual y el archivo original quedan intactos.';

  @override
  String get saveDraftTitle => 'Guardar en el Arca';

  @override
  String saveFailed(String error) {
    return 'No se pudo guardar: $error';
  }

  @override
  String get saveToArca => 'Guardar en el Arca';

  @override
  String get savedToArca => 'Guardado como copia nueva en el Arca';

  @override
  String get seconds => 'Segundos';

  @override
  String get sectionIdentity => 'Identidad';

  @override
  String get sectionInventory => 'Inventario';

  @override
  String get sectionMoves => 'Movimientos';

  @override
  String get sectionPokemon => 'Pokémon';

  @override
  String get sectionStats => 'Estadísticas';

  @override
  String get sectionTrainer => 'Entrenador original';

  @override
  String get sectionTrainerTab => 'Entrenador';

  @override
  String get sectionTraits => 'Nivel y rasgos';

  @override
  String get shinySquare => 'Cuadrado';

  @override
  String get shinyStar => 'Estrella';

  @override
  String slotBox(String box, int n) {
    return '$box, hueco $n';
  }

  @override
  String slotParty(int n) {
    return 'Equipo, hueco $n';
  }

  @override
  String get special => 'Especial';

  @override
  String get species => 'Especie';

  @override
  String get statExp => 'Stat exp';

  @override
  String statsAtLevel(int level) {
    return 'Estadísticas a nivel $level';
  }

  @override
  String get teraOriginal => 'Teratipo original';

  @override
  String get teraType => 'Teratipo';

  @override
  String get trainerApplied => 'Datos del entrenador aplicados al borrador';

  @override
  String get trainerGender => 'Personaje';

  @override
  String get trainerIdLong => 'ID de entrenador (16 bits)';

  @override
  String get trainerIdNote =>
      'Cambiar el ID no cambia el de tus Pokémon: los que capturaste dejarían de ser \"tuyos\".';

  @override
  String get trainerName => 'Nombre';

  @override
  String get trainerNotEditable =>
      'Los datos del entrenador de este save no se pueden editar.';

  @override
  String get undo => 'Deshacer';

  @override
  String unsavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios sin guardar',
      one: '1 cambio sin guardar',
    );
    return '$_temp0';
  }

  @override
  String get useSpeciesName => 'Usar el nombre de la especie';

  @override
  String visibleId(String id) {
    return 'En el juego: $id';
  }

  @override
  String get pouchMega => 'Megapiedras';

  @override
  String get pouchRecipes => 'Recetas';

  @override
  String get pouchSatchel => 'Bolsa';

  @override
  String get pouchStorage => 'Almacén';

  @override
  String get sectionPokedex => 'Pokédex';

  @override
  String get sectionEvents => 'Eventos';

  @override
  String get legalityAreaOrigin => 'Origen y encuentro';

  @override
  String get legalityAreaMoves => 'Movimientos';

  @override
  String get legalityAreaStats => 'Estadísticas';

  @override
  String get legalityAreaMisc => 'Otros datos';

  @override
  String get legalityFix => 'Intentar corregir';

  @override
  String legalityFixAll(int n) {
    return 'Corregir lo seguro ($n)';
  }

  @override
  String get legalityManual => 'Sin corrección automática: revísalo a mano.';

  @override
  String get legalityScope =>
      'Se comprueban reglas de origen, ball, habilidad, variocolor y aprendizaje, y el encuentro (lugar, nivel y especie) contra las tablas de PKHeX. Incluye las incursiones Dinamax de Espada/Escudo; eventos y teraincursiones aún no se verifican.';

  @override
  String get legalityFixedSnack =>
      'Corrección aplicada. Revisa el resultado antes de guardar.';

  @override
  String get dexSeen => 'Vistos';

  @override
  String get dexCaught => 'Capturados';

  @override
  String get dexShiny => 'Variocolor vistos';

  @override
  String get dexFilterAll => 'Todas';

  @override
  String get dexFilterMissing => 'Por capturar';

  @override
  String get dexFilterSeen => 'Solo vistas';

  @override
  String get dexFilterCaught => 'Capturadas';

  @override
  String get dexSearch => 'Buscar por nombre o número';

  @override
  String get dexComplete => 'Completar';

  @override
  String get dexCompleteShiny => 'Completar con variocolor';

  @override
  String get dexClear => 'Limpiar';

  @override
  String get dexConfirmCompleteTitle => '¿Completar la Pokédex?';

  @override
  String dexConfirmCompleteBody(int n) {
    return 'Las $n especies quedarán vistas y capturadas. Algunos juegos dan premios o activan eventos al completarla, así que cambia tu progreso. Puedes deshacerlo antes de guardar.';
  }

  @override
  String get dexConfirmClearTitle => '¿Limpiar la Pokédex?';

  @override
  String get dexConfirmClearBody =>
      'Se borrarán todos los registros de vistos y capturados. Puedes deshacerlo antes de guardar.';

  @override
  String get dexUnsupported =>
      'La Pokédex de este juego todavía no se puede editar.';

  @override
  String get dexNoMatch => 'Ninguna especie coincide con el filtro.';

  @override
  String get dexToggleSeen => 'Visto';

  @override
  String get dexToggleCaught => 'Capturado';

  @override
  String get dexToggleShiny => 'Variocolor';

  @override
  String get eventsWarningTitle => 'Cambiar eventos puede romper la partida';

  @override
  String get eventsWarningBody =>
      'Flags y constantes controlan la historia, los objetos recogidos y los combates. Un valor equivocado puede bloquear el avance o hacer desaparecer personajes. Cambia solo lo que entiendas: el original queda a salvo en el Arca.';

  @override
  String eventsFlags(int n) {
    return 'Flags ($n)';
  }

  @override
  String eventsWork(int n) {
    return 'Constantes ($n)';
  }

  @override
  String get eventsNamed => 'Con nombre';

  @override
  String get eventsRaw => 'Lista completa';

  @override
  String get eventsSearch => 'Buscar especie, tarjeta, OT o nº de tarjeta';

  @override
  String get eventsUnsupported =>
      'Este juego todavía no tiene editor de eventos.';

  @override
  String get eventsNoMatch => 'Nada coincide con la búsqueda.';

  @override
  String get eventsUnnamed => 'Sin nombre conocido';

  @override
  String get eventsNoNames =>
      'Para este juego no hay tabla de nombres fiable: se muestra la lista cruda.';

  @override
  String eventsShowing(int n, String shown) {
    return 'Mostrando $shown de $n';
  }

  @override
  String get bulkTitle => 'Importación en bloque';

  @override
  String bulkDetected(int n) {
    return 'Detectados ($n)';
  }

  @override
  String bulkDuplicates(int n) {
    return 'Ya en el Arca ($n)';
  }

  @override
  String bulkRepeated(int n) {
    return 'Repetidos en la selección ($n)';
  }

  @override
  String bulkUnrecognized(int n) {
    return 'No reconocidos ($n)';
  }

  @override
  String bulkIgnored(int n) {
    return '$n archivos ignorados por tamaño o tipo (ROMs, claves, imágenes…).';
  }

  @override
  String bulkCloudPending(int n) {
    return '$n archivos están en iCloud y aún no se han descargado. Ábrelos en la app Archivos (o pulsa Descargar ahora) e importa de nuevo.';
  }

  @override
  String bulkUnreadable(int n) {
    return '$n carpetas no se pudieron leer y se omitieron.';
  }

  @override
  String get networkShareIos =>
      'iOS no permite a las apps leer carpetas de servidores de red (SMB). Mueve la carpeta a iCloud Drive o a En mi iPad, o importa directamente los archivos de save.';

  @override
  String get bulkDetails => 'Detalles del escaneo';

  @override
  String get bulkDetailsCopy => 'Copiar detalles';

  @override
  String get bulkDetailsCopied => 'Detalles copiados';

  @override
  String bulkImportNew(int n) {
    return 'Importar $n nuevos';
  }

  @override
  String get bulkNothingNew => 'No hay nada nuevo que importar.';

  @override
  String bulkSubfolders(int n) {
    return '$n archivos revisados en la carpeta y sus subcarpetas.';
  }

  @override
  String get archiveExport => 'Exportar el Arca (zip)';

  @override
  String get archiveExportDesc =>
      'Todas las copias con su estructura por juego y un manifiesto JSON.';

  @override
  String get archiveRestore => 'Restaurar desde zip';

  @override
  String get archiveRestoreDesc =>
      'Recupera un zip exportado: añade lo que falte y salta los duplicados.';

  @override
  String archiveExported(int n) {
    return 'Arca exportada: $n copias.';
  }

  @override
  String get archiveEmpty => 'El Arca está vacía: no hay nada que exportar.';

  @override
  String get archiveInvalid =>
      'Ese zip no es una exportación del Arca (falta manifest.json).';

  @override
  String get compareAction => 'Comparar con…';

  @override
  String get compareTitle => 'Comparar copias';

  @override
  String get compareBefore => 'Antes';

  @override
  String get compareAfter => 'Después';

  @override
  String get comparePick => 'Elige la otra copia';

  @override
  String get compareTrainer => 'Entrenador';

  @override
  String get compareParty => 'Equipo';

  @override
  String get compareBoxes => 'Cajas';

  @override
  String get compareInventory => 'Inventario';

  @override
  String get comparePokedex => 'Pokédex';

  @override
  String get compareAdded => 'Entró';

  @override
  String get compareRemoved => 'Salió';

  @override
  String get compareChanged => 'Cambió';

  @override
  String get compareMoved => 'Se movió';

  @override
  String get compareIdentical => 'Las dos copias tienen el mismo contenido.';

  @override
  String compareSummary(int n) {
    return '$n diferencias';
  }

  @override
  String compareDexGained(int n) {
    return '$n especies nuevas en la Pokédex';
  }

  @override
  String compareDexLost(int n) {
    return '$n especies quitadas de la Pokédex';
  }

  @override
  String get compareSwap => 'Intercambiar';

  @override
  String get fieldName => 'Nombre';

  @override
  String get fieldTid => 'ID';

  @override
  String get fieldSid => 'ID secreto';

  @override
  String get fieldMoney => 'Dinero';

  @override
  String get fieldPlayTime => 'Tiempo de juego';

  @override
  String get fieldGender => 'Género';

  @override
  String get fieldSpecies => 'Especie';

  @override
  String get fieldForm => 'Forma';

  @override
  String get fieldNickname => 'Mote';

  @override
  String get fieldLevel => 'Nivel';

  @override
  String get fieldExp => 'Experiencia';

  @override
  String get fieldMoves => 'Movimientos';

  @override
  String get fieldItem => 'Objeto';

  @override
  String get fieldAbility => 'Habilidad';

  @override
  String get fieldNature => 'Naturaleza';

  @override
  String get fieldIvs => 'IVs';

  @override
  String get fieldEvs => 'EVs';

  @override
  String get fieldShiny => 'Variocolor';

  @override
  String get fieldBall => 'Ball';

  @override
  String get fieldFriendship => 'Amistad';

  @override
  String get showMore => 'Mostrar más';

  @override
  String get editPokedex => 'Pokédex actualizada';

  @override
  String get editEvents => 'Eventos modificados';

  @override
  String get dexRegionAll => 'Todas';

  @override
  String get dexRegionNational => 'Nacional';

  @override
  String get dexRegion_galar => 'Galar';

  @override
  String get dexRegion_armor => 'Isla de la Armadura';

  @override
  String get dexRegion_crown => 'Corona Nieve';

  @override
  String get dexRegion_hisui => 'Hisui';

  @override
  String get dexRegion_paldea => 'Paldea';

  @override
  String get dexRegion_kitakami => 'Kitakami';

  @override
  String get dexRegion_blueberry => 'Arándano';

  @override
  String get dexRegion_lumiose => 'Luminalia';

  @override
  String get dexRegion_hyperspace => 'Hiperespacio';

  @override
  String get dexDetailHint =>
      'Mantén pulsada una especie (o clic derecho) para editar géneros y formas.';

  @override
  String get dexDetailTitle => 'Registro de la Pokédex';

  @override
  String get dexDetailSeen => 'Visto';

  @override
  String get dexDetailCaught => 'Capturado';

  @override
  String get dexDetailShiny => 'Visto variocolor';

  @override
  String get dexDetailGenders => 'Géneros vistos';

  @override
  String get dexDetailMale => 'Macho';

  @override
  String get dexDetailFemale => 'Hembra';

  @override
  String get dexDetailGenderless => 'Sin género';

  @override
  String get dexDetailForms => 'Formas vistas';

  @override
  String dexDetailForm(String form) {
    return 'Forma $form';
  }

  @override
  String get dexDetailFormBase => 'Base';

  @override
  String get dexDetailFormUnavailable => 'No está en este juego';

  @override
  String get dexResearch => 'Investigación';

  @override
  String get dexResearchNote =>
      'El nivel de investigación se calcula a partir de las tareas del juego; aquí solo se muestra. Completar la Pokédex no lo modifica.';

  @override
  String get dexDetailApply => 'Aplicar';

  @override
  String dexRegionalNumber(String number, String region) {
    return '$region n.º $number';
  }

  @override
  String exportVerified(String path) {
    return 'Exportado y verificado (checksums y contenido releídos): $path';
  }

  @override
  String exportVerifyFailed(String detail) {
    return 'No se exportó: al releer el archivo generado no coincidía con el borrador ($detail). Tu save original no se ha tocado.';
  }

  @override
  String get legalityAreaEncounter =>
      'Encuentro según las tablas del juego (lugar, nivel y especie)';

  @override
  String get originAdopted => 'Adoptado de la carpeta';

  @override
  String get originMigrated => 'Migrado del Arca anterior';

  @override
  String get onbEyebrow => 'Bienvenido a PKArkTools';

  @override
  String get onbTitle => 'Tu Arca, en tu carpeta';

  @override
  String get onbBody =>
      'Elige una carpeta y todas tus copias vivirán ahí. Si la carpeta está en una nube que sincroniza, tus dispositivos compartirán el Arca sin hacer nada más.';

  @override
  String get onbSuggestICloud =>
      'Sugerencia: crea una carpeta en iCloud Drive y tendrás el mismo Arca en el iPhone, el iPad y el Mac.';

  @override
  String get onbSuggestDocuments =>
      'Sugerencia: una carpeta en Documentos, o dentro de Google Drive, OneDrive, Dropbox o Syncthing para compartirla entre dispositivos.';

  @override
  String get onbChoose => 'Elegir carpeta';

  @override
  String get onbUseLocal => 'Usar carpeta local de la app';

  @override
  String get onbLater => 'Puedes cambiarla cuando quieras en Ajustes.';

  @override
  String get onbPointNoAccount => 'Sin cuentas ni inicio de sesión';

  @override
  String get onbPointReadable =>
      'Archivos legibles: Juego / Entrenador / fecha';

  @override
  String get onbPointSafe => 'Nada se sobrescribe nunca';

  @override
  String onbLegacy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Tus $count copias actuales se copiarán a la carpeta elegida y se comprobarán una a una.',
      one: 'Tu copia actual se copiará a la carpeta elegida y se comprobará.',
    );
    return '$_temp0';
  }

  @override
  String get folderPreparing => 'Preparando el Arca…';

  @override
  String folderProgress(int done, int total) {
    return 'Copiando y verificando $done de $total';
  }

  @override
  String migrationFailures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copias no se pudieron migrar.',
      one: '1 copia no se pudo migrar.',
    );
    return '$_temp0 El Arca anterior se conserva intacta para no perder nada.';
  }

  @override
  String folderPickFailed(String error) {
    return 'No se pudo usar esa carpeta: $error';
  }

  @override
  String get accessLostTitle => 'No podemos abrir tu Arca';

  @override
  String get accessLostBody =>
      'La app perdió el permiso sobre la carpeta o ya no está disponible (unidad desconectada, carpeta movida o permiso revocado). Tus copias siguen en la carpeta: vuelve a elegirla para continuar.';

  @override
  String get accessRetry => 'Reintentar';

  @override
  String get accessChooseAgain => 'Volver a elegir la carpeta';

  @override
  String get folderSection => 'Carpeta del Arca';

  @override
  String get folderSectionDesc =>
      'Todas las copias viven en esta carpeta. La base de datos de la app es solo un índice de este dispositivo y se reconstruye desde aquí.';

  @override
  String folderSynced(String provider) {
    return 'Sincronizada con $provider';
  }

  @override
  String get folderLocalOnly => 'Solo en este dispositivo';

  @override
  String get folderAppLocal => 'Carpeta local de la app';

  @override
  String get folderReindex => 'Reindexar';

  @override
  String get folderChange => 'Cambiar carpeta…';

  @override
  String get folderChangeTitle => '¿Copiar el Arca a esta carpeta?';

  @override
  String get folderChangeBody =>
      'Las copias se copiarán a la carpeta nueva y se comprobará cada una por su SHA-256. La carpeta anterior nunca se toca: cuando hayas comprobado la nueva, puedes borrarla tú.';

  @override
  String get folderCopy => 'Copiar';

  @override
  String get folderOldKept => 'La carpeta anterior se ha quedado tal cual.';

  @override
  String get arcaNetworkReadOnly =>
      'Esta Arca está en una carpeta de red (NAS) y es de solo lectura: PKArkTools nunca escribe, cambia, mueve ni borra nada allí.';

  @override
  String get arcaNetworkNotAllowed =>
      'Las carpetas de red (NAS) sirven para importar saves, pero no como Arca. Elige iCloud Drive, una carpeta local o una carpeta sincronizada en la nube.';

  @override
  String get networkArkReadOnly =>
      'Esta Arca está en una carpeta de red (NAS). Una carpeta de red ya no puede ser el Arca: se abre en solo lectura y no se escribe nada en ella. Cópiala a una carpeta nueva (iCloud Drive, una carpeta local o una carpeta sincronizada en la nube); el NAS no se toca.';

  @override
  String get networkArkCopy => 'Copiar a una carpeta nueva';

  @override
  String folderChangeDone(int copied, int skipped) {
    return 'Arca en la carpeta nueva: $copied copiadas, $skipped ya estaban.';
  }

  @override
  String folderLeftBehind(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos sueltos se quedaron en la carpeta anterior.',
      one: '1 archivo suelto se quedó en la carpeta anterior.',
    );
    return '$_temp0';
  }

  @override
  String get reindexNever => 'Aún no se ha revisado la carpeta en esta sesión.';

  @override
  String reindexLast(String time) {
    return 'Última revisión: $time';
  }

  @override
  String reindexResult(int added, int removed, int dups) {
    return 'Reindexado: $added nuevas, $removed quitadas, $dups duplicadas.';
  }

  @override
  String get statBackups => 'copias';

  @override
  String get statIssues => 'problemas';

  @override
  String ignoredFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count archivos omitidos (temporales, parciales o copias de conflicto de la nube).',
      one:
          '1 archivo omitido (temporal, parcial o copia de conflicto de la nube).',
    );
    return '$_temp0';
  }

  @override
  String get snapshotDamaged =>
      'Esta copia está dañada en la carpeta del Arca.';

  @override
  String get dexSearchShort => 'Nombre o número';

  @override
  String get dexDetailHintTouch =>
      'Mantén pulsada una especie para editar géneros y formas.';

  @override
  String get dexFilterLabel => 'Filtrar Pokédex';

  @override
  String get onbSuggestGoogleDrive =>
      'Sugerencia: elige una carpeta dentro de Google Drive para compartir el Arca con tus otros dispositivos, o en Documentos para tenerla solo en este teléfono.';

  @override
  String get onbSuggestOneDrive =>
      'Sugerencia: crea una carpeta en OneDrive y tendrás el mismo Arca en todos tus PC.';

  @override
  String get onbSuggestSyncthing =>
      'Sugerencia: una carpeta sincronizada con Syncthing te da el mismo Arca en todos tus equipos, sin cuentas.';

  @override
  String get boxPrevious => 'Caja anterior';

  @override
  String get boxNext => 'Caja siguiente';

  @override
  String get pouchSwipeHint =>
      'Desliza un objeto hacia la izquierda para quitarlo.';

  @override
  String get cardNoParty => 'Sin equipo en esta copia';

  @override
  String get checksumMinor => 'Verificación: aviso leve';

  @override
  String get checksumMajor => 'Datos dañados';

  @override
  String get damageMinorTitle =>
      'Se lee entero, pero una verificación no coincide';

  @override
  String get damageMajorTitle => 'Parte de este save no se puede leer';

  @override
  String get damagePartWhole =>
      'Las sumas de verificación del archivo no coinciden con sus datos.';

  @override
  String get damagePartTrainer =>
      'El bloque del entrenador no coincide con su verificación.';

  @override
  String get damagePartParty =>
      'El bloque del equipo no coincide con su verificación.';

  @override
  String get damagePartBoxes =>
      'El bloque de cajas no coincide con su verificación.';

  @override
  String get damagePartOther =>
      'Un bloque de otros datos de la partida (objetos, Pokédex, eventos…) no coincide con su verificación.';

  @override
  String get damagePartSignature =>
      'La firma digital del save no corresponde a sus datos.';

  @override
  String get damagePartFileHash =>
      'El hash de verificación del archivo completo no coincide.';

  @override
  String get damagePartUnreadable =>
      'Hay datos que no se pueden leer (Pokémon o valores imposibles).';

  @override
  String get damageMinorMeaning =>
      'Todos los datos se leen bien y puedes verlos. Se abrió en solo lectura porque el juego comprueba estas verificaciones: con una que no coincide, podría no cargar el save o darlo por dañado.';

  @override
  String get damageMajorMeaning =>
      'Lo que ves puede estar incompleto o ser incorrecto. Se abrió en solo lectura: no es seguro editarlo.';

  @override
  String get damageWhy =>
      'Suele pasar cuando el archivo se copió a medias, cuando es un save de otra versión o formato, o cuando otra herramienta lo editó sin recalcular sus verificaciones.';

  @override
  String get damageMinorTodo =>
      'Si el juego carga este save sin problemas, usa «Reparar checksums y exportar» para obtener una copia con las verificaciones recalculadas (la copia del Arca no se toca). Si no, vuelve a copiar el save desde la consola o el emulador.';

  @override
  String get damageMajorTodo =>
      'Vuelve a copiar el save original desde la consola o el emulador e impórtalo de nuevo. Puedes exportar esta copia tal cual con «Exportar».';

  @override
  String get damageRepairExport => 'Reparar checksums y exportar';

  @override
  String get damageTechnical => 'Detalle técnico';

  @override
  String get repairedSuffix => 'reparado';

  @override
  String exportRepaired(String path) {
    return 'Copia reparada, verificada y exportada: $path';
  }

  @override
  String get versionPickMenu => 'Fijar versión del juego…';

  @override
  String get versionPickTitle => 'Versión del juego';

  @override
  String get versionPickBody =>
      'El save no indica qué cartucho es. Elige uno para el color y el título; se guarda en el .json de cada copia.';

  @override
  String get versionUnspecified => 'Sin especificar (pareja)';

  @override
  String versionFromSave(String name) {
    return 'Este save ya indica la versión: $name.';
  }

  @override
  String get spritesSection => 'Iconos';

  @override
  String get spritesSectionDesc =>
      'Los sprites de Pokémon, objetos, Balls, tipos y cintas no vienen con la app: se descargan la primera vez que se ven y se guardan en la caché de la app (nunca en la carpeta del Arca). Sin conexión se muestran las iniciales.';

  @override
  String spritesCacheSize(int count, String size, String total) {
    return 'En caché: $size · descarga completa: $total ($count iconos)';
  }

  @override
  String spritesDownloadAll(String size) {
    return 'Descargar todos los iconos ($size)';
  }

  @override
  String get spritesClear => 'Borrar caché de iconos';

  @override
  String spritesProgress(int done, int total) {
    return '$done de $total iconos';
  }

  @override
  String get spritesDone => 'Todos los iconos están descargados.';

  @override
  String spritesFailed(int count) {
    return 'No se pudieron descargar $count iconos; vuelve a intentarlo con conexión.';
  }

  @override
  String get spritesCancelled => 'Descarga cancelada.';

  @override
  String spritesProgressBytes(
    int done,
    int total,
    String size,
    String totalSize,
  ) {
    return '$done de $total iconos · $size de $totalSize';
  }

  @override
  String get spritesOffline =>
      'Sin conexión a Internet: no se pudo contactar con GitHub. Lo ya descargado se conserva; vuelve a intentarlo con conexión.';

  @override
  String get spritesCleared => 'Caché de iconos borrada.';

  @override
  String spritesCredits(String pokemonCommit, String pkhexCommit) {
    return 'Iconos de Pokémon: iconos de caja de Pokémon HOME del repositorio de sprites de Smogon / Pokémon Showdown (github.com/smogon/sprites, commit $pokemonCommit); Gigamax, Megas nuevas y formas especiales variocolor salen del mismo commit (iconos y renders de HOME, iconos de Pokémon Champions). Objetos, Balls, tipos y cintas: recursos de PKHeX (github.com/kwsch/PKHeX, commit $pkhexCommit). Se descargan bajo demanda, nunca se incluyen. Los sprites son © Nintendo / Game Freak / The Pokémon Company.';
  }

  @override
  String get sectionOrigin => 'Origen';

  @override
  String get sectionRibbons => 'Cintas y marcas';

  @override
  String get originGame => 'Juego de origen';

  @override
  String get originPlace => 'Lugar de captura';

  @override
  String get originHatchPlace => 'Lugar de eclosión';

  @override
  String get originLevel => 'Nivel de encuentro';

  @override
  String get originDate => 'Fecha';

  @override
  String get originEggDate => 'Huevo recibido';

  @override
  String get originEncounterHere => 'aparece aquí';

  @override
  String get originShowAll => 'Mostrar todos los lugares del juego';

  @override
  String get originOnlyValid => 'Solo lugares donde aparece';

  @override
  String get originFateful => 'Encuentro fatídico (evento)';

  @override
  String originEggReceived(String date, String place) {
    return 'Huevo recibido en $place el $date';
  }

  @override
  String originHatched(String date, String place) {
    return 'Eclosionó en $place el $date';
  }

  @override
  String originMet(String date, int nLevel, String place) {
    return 'Capturado en $place, nivel $nLevel, $date';
  }

  @override
  String get originNoDate => 'sin fecha (Gen 3)';

  @override
  String originTrainer(String name, String tid) {
    return 'Entrenador original: $name (ID $tid)';
  }

  @override
  String originHomeTracker(String tracker) {
    return 'Pasó por Pokémon HOME (rastreador $tracker)';
  }

  @override
  String get originNotInGame =>
      'Esta especie no aparece en las tablas de encuentros de su juego de origen (¿evento, intercambio o huevo?).';

  @override
  String originValidPlaces(String places) {
    return 'El lugar o el nivel no cuadran con su juego. Lugares válidos: $places';
  }

  @override
  String get transferPalPark => 'Parque Compi';

  @override
  String get transferPokeTransfer => 'Pokétransfer';

  @override
  String get transferTransporter => 'Poké Transporter / Banco';

  @override
  String get transferVirtualConsole => 'Consola Virtual → Poké Transporter';

  @override
  String get transferBank => 'Pokémon Banco';

  @override
  String get ribbonsContest => 'Concursos';

  @override
  String get ribbonsBattle => 'Batalla';

  @override
  String get ribbonsCommemorative => 'Conmemorativas';

  @override
  String get ribbonsEvent => 'Eventos';

  @override
  String get ribbonsMarks => 'Marcas';

  @override
  String ribbonsOwned(int count, int nTotal) {
    return '$count de $nTotal';
  }

  @override
  String get ribbonsOnlyOwned => 'Solo las que tiene';

  @override
  String get ribbonsGiveAll => 'Dar todas las válidas';

  @override
  String get ribbonsRemoveAll => 'Quitar todas';

  @override
  String ribbonsGiven(int count) {
    return '$count cintas añadidas.';
  }

  @override
  String get ribbonsNone => 'No tiene cintas ni marcas.';

  @override
  String get ribbonHas => 'La tiene';

  @override
  String get ribbonAffixed => 'Cinta mostrada';

  @override
  String get ribbonAffixedHint => 'Se muestra junto a su nombre (título).';

  @override
  String ribbonAffixedNow(String name) {
    return 'Muestra: $name';
  }

  @override
  String get ribbonEventOnly => 'Solo se repartió en eventos.';

  @override
  String get ribbonEncounterMark =>
      'Marca de encuentro: la pone el juego al capturarlo.';

  @override
  String get ribbonObtainable =>
      'Se puede conseguir en los juegos por los que pudo pasar.';

  @override
  String get ribbonNotObtainable =>
      'No se puede conseguir en los juegos por los que pudo pasar.';

  @override
  String get originDateUnknown => 'sin fecha';

  @override
  String get filtersAction => 'Filtros';

  @override
  String get filtersTitle => 'Filtros';

  @override
  String get filtersClear => 'Limpiar';

  @override
  String get filtersClearAll => 'Limpiar filtros';

  @override
  String filtersShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count partidas',
      one: 'Ver 1 partida',
      zero: 'Ninguna partida',
    );
    return '$_temp0';
  }

  @override
  String filtersResults(int count, int nTotal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partidas de $nTotal',
      one: '1 partida de $nTotal',
    );
    return '$_temp0';
  }

  @override
  String get filtersNoMatchTitle => 'Ninguna partida coincide';

  @override
  String get filtersNoMatchBody =>
      'Prueba a quitar algún filtro o cambia la búsqueda.';

  @override
  String filtersRemove(String label) {
    return 'Quitar filtro $label';
  }

  @override
  String get sortLabel => 'Ordenar';

  @override
  String get sortRecent => 'Más reciente';

  @override
  String get sortTrainer => 'Entrenador';

  @override
  String get sortGame => 'Juego / generación';

  @override
  String get sortPlayTime => 'Horas de juego';

  @override
  String get sortCopies => 'Número de copias';

  @override
  String get filterGeneration => 'Generación';

  @override
  String filterGenShort(int gen) {
    return 'Gen $gen';
  }

  @override
  String get filterPlatform => 'Consola';

  @override
  String get filterSource => 'Origen';

  @override
  String get sourceEmulator => 'Emulador';

  @override
  String get sourceMobile => 'Port Android/iOS';

  @override
  String get sourceCheckpoint => 'Checkpoint/JKSM';

  @override
  String get sourceCartridge => 'Cartucho';

  @override
  String get sourceOther => 'Otro / desconocido';

  @override
  String get filterGame => 'Juego';

  @override
  String get filterStatus => 'Estado';

  @override
  String get statusDamaged => 'Con avisos de daño';

  @override
  String get statusLegality => 'Con avisos de legalidad';

  @override
  String get statusEdited => 'Editadas por mí';

  @override
  String get statusMultiple => 'Con varias copias';

  @override
  String legalityScanning(int done, int nTotal) {
    return 'Revisando legalidad… $done de $nTotal';
  }

  @override
  String get filterDate => 'Última copia';

  @override
  String get datePresetWeek => 'Última semana';

  @override
  String get datePresetMonth => 'Último mes';

  @override
  String get datePresetYear => 'Último año';

  @override
  String get dateCustom => 'Elegir fechas…';

  @override
  String dateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String spritesOnDisk(int nTotal, int nValid) {
    return 'Guardados y válidos: $nValid de $nTotal iconos.';
  }

  @override
  String spritesMissing(int count) {
    return 'Faltan $count iconos o están dañados (vacíos o cortados): «Reparar iconos» descarga solo esos.';
  }

  @override
  String spritesRepair(int count) {
    return 'Reparar iconos ($count)';
  }

  @override
  String spritesIncomplete(int count) {
    return 'La descarga terminó, pero faltan $count iconos. Pulsa «Reparar iconos» con conexión.';
  }

  @override
  String get originRestored => 'Restaurada';

  @override
  String currentVersionTitle(String date) {
    return 'Versión actual · $date';
  }

  @override
  String mainFileLabel(String name) {
    return 'En la carpeta como «$name», lista para copiar al juego o al emulador.';
  }

  @override
  String get openFolder => 'Abrir carpeta';

  @override
  String get openFolderTitle => 'Carpeta de la partida';

  @override
  String openFolderBody(String path, String root) {
    return 'Dentro de la carpeta del Arca ($root):\n\n$path';
  }

  @override
  String get copyPath => 'Copiar ruta';

  @override
  String get pathCopied => 'Ruta copiada';

  @override
  String historyCount(int count) {
    return 'Historial ($count)';
  }

  @override
  String get historyFoldedHint =>
      'Todas las copias, de la más reciente a la más antigua. Nunca se modifican.';

  @override
  String get mainModifiedTitle => 'El archivo principal cambió fuera de la app';

  @override
  String mainModifiedBody(String name) {
    return '«$name» no coincide con ninguna copia del historial (¿copiaste encima un save nuevo?). Guárdalo como copia nueva para conservarlo; nunca se borra.';
  }

  @override
  String get saveAsNewCopy => 'Guardar como nueva copia';

  @override
  String savedAsNewCopy(String name) {
    return 'Guardado en el historial: $name';
  }

  @override
  String get restoreAsCurrentTitle => '¿Restaurar como versión actual?';

  @override
  String restoreAsCurrentBody(String name) {
    return 'Se creará una entrada nueva en el historial con esta copia y el archivo principal («$name») pasará a ser esta versión. Ninguna copia del historial se modifica.';
  }

  @override
  String get restoreAlsoSource => 'Restaurar y escribir en el original';

  @override
  String get restoredAsCurrent => 'Copia restaurada como versión actual';

  @override
  String restoredNote(String date) {
    return 'Restaurada desde la copia del $date';
  }

  @override
  String get arcaLayoutTitle => 'Cómo se organiza la carpeta';

  @override
  String get arcaLayoutDesc =>
      'Cada partida tiene su carpeta con la última versión, con el nombre que usa el juego (main, SaveData.bin, Esmeralda.sav…), lista para copiar al juego o al emulador. Debajo, historial/ guarda todas las copias sin modificarlas nunca. La última versión es una copia derivada: se regenera siempre desde el historial, así que nada se pierde aunque la borres o la cambies.';

  @override
  String historyMigrated(int count) {
    return 'Carpeta actualizada: $count copias movidas a historial/';
  }

  @override
  String get originInbox => 'Bandeja de entrada';

  @override
  String get gameFoldersQuestion =>
      '¿Quieres crear las carpetas de tus juegos?';

  @override
  String get gameFoldersQuestionBody =>
      'Así sabrás dónde dejar cada save: PKArkTools lo recoge solo y lo guarda con su historial.';

  @override
  String get gameFoldersAll => 'Sí, todos los juegos';

  @override
  String get gameFoldersChoose => 'Elegir juegos…';

  @override
  String get gameFoldersNotNow => 'Ahora no';

  @override
  String get gameFoldersCreate => 'Crear carpetas de juegos';

  @override
  String get gameFoldersCreateDesc =>
      'Una carpeta por juego con un LEEME que dice qué save dejar. Lo que dejes ahí se recoge solo.';

  @override
  String get gameFoldersPickerTitle => 'Carpetas de juegos';

  @override
  String get gameFoldersPickAll => 'Todos';

  @override
  String get gameFoldersPickNone => 'Ninguno';

  @override
  String get gameFoldersPickOwned => 'Los que tengo';

  @override
  String gameFoldersGeneration(int n) {
    return 'Generación $n';
  }

  @override
  String get gameFoldersExists => 'ya existe';

  @override
  String gameFoldersConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Crear $count carpetas',
      one: 'Crear 1 carpeta',
    );
    return '$_temp0';
  }

  @override
  String gameFoldersDone(String created, String existing) {
    return 'Carpetas creadas: $created (ya existían: $existing)';
  }

  @override
  String inboxAdoptedToast(String files) {
    return 'Recogido de la bandeja: $files';
  }

  @override
  String inboxProblemsToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saves de la bandeja necesitan tu atención',
      one: '1 save de la bandeja necesita tu atención',
    );
    return '$_temp0';
  }

  @override
  String get inboxSee => 'Ver';

  @override
  String get problemsNone => 'Arca sin problemas';

  @override
  String problemsSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n problemas en el Arca',
      one: '1 problema en el Arca',
    );
    return '$_temp0';
  }

  @override
  String problemsErrors(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n errores',
      one: '1 error',
    );
    return '$_temp0';
  }

  @override
  String problemsWarnings(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n avisos',
      one: '1 aviso',
    );
    return '$_temp0';
  }

  @override
  String get problemsFixAll => 'Arreglar todo';

  @override
  String get problemsFix => 'Arreglar';

  @override
  String get problemsIgnore => 'Ignorar';

  @override
  String problemsFixGroup(int n) {
    return 'Arreglar ($n)';
  }

  @override
  String problemsIgnoreGroup(int n) {
    return 'Ignorar ($n)';
  }

  @override
  String problemsShowIgnored(int n) {
    return 'Mostrar ignorados ($n)';
  }

  @override
  String get problemsHideIgnored => 'Ocultar ignorados';

  @override
  String get problemsUnignore => 'Dejar de ignorar';

  @override
  String get problemsIgnoredHint =>
      'No vuelven a avisar mientras el archivo no cambie. Se guardan solo en este dispositivo.';

  @override
  String problemsMore(int n) {
    return 'y $n más';
  }

  @override
  String problemsConfirmTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '¿Arreglar $n problemas?',
      one: '¿Arreglar 1 problema?',
    );
    return '$_temp0';
  }

  @override
  String get problemsConfirmBody =>
      'Los .json se regeneran desde sus saves, los saves sueltos se adoptan y las copias que ya están en el historial se retiran. Nada se borra: lo que no se pueda reparar se mueve a PKArkTools/_cuarentena/ con una nota.';

  @override
  String problemsFixing(int nDone, int nTotal) {
    return 'Arreglando $nDone de $nTotal…';
  }

  @override
  String problemsResultFixed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n arreglados',
      one: '1 arreglado',
    );
    return '$_temp0';
  }

  @override
  String problemsResultQuarantined(int n) {
    return '$n en cuarentena';
  }

  @override
  String problemsResultFailed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sin arreglar',
      one: '1 sin arreglar',
    );
    return '$_temp0';
  }

  @override
  String get problemsSeeSettings => 'Ver en Ajustes';

  @override
  String get problemCorruptSidecar => '.json dañado';

  @override
  String get problemCorruptSidecarDesc =>
      'No se puede leer. Arreglar lo regenera releyendo su save.';

  @override
  String get problemMissingSidecar => 'Save sin su .json';

  @override
  String get problemMissingSidecarDesc =>
      'Puede estar sincronizándose. Arreglar crea el .json desde el save.';

  @override
  String get problemMissingSave => '.json sin su save';

  @override
  String get problemMissingSaveDesc =>
      'Puede estar sincronizándose. Arreglar aparta el .json a la cuarentena.';

  @override
  String get problemContentMismatch => 'El save no coincide con su .json';

  @override
  String get problemContentMismatchDesc =>
      'Se cambió por fuera. Arreglar guarda su contenido como copia nueva y aparta la pareja antigua.';

  @override
  String get problemUnreadable => 'No se pudo leer';

  @override
  String get problemUnreadableDesc =>
      'Permiso o archivo bloqueado. Arreglar lo vuelve a leer y regenera el .json.';

  @override
  String get problemMainFailed => 'Última versión sin actualizar';

  @override
  String get problemMainFailedDesc =>
      'No se pudo escribir el archivo principal o ultima.json. Arreglar los reconstruye desde el historial.';

  @override
  String get problemInboxUnreadable => 'Bandeja: no es un save legible';

  @override
  String get problemInboxUnreadableDesc =>
      'Arreglar lo aparta a la cuarentena.';

  @override
  String get problemInboxWrongGame => 'Bandeja: save de otro juego';

  @override
  String get problemInboxWrongGameDesc =>
      'Arreglar lo guarda en la partida de su juego.';

  @override
  String get problemModifiedMain => 'Última versión cambiada a mano';

  @override
  String get problemModifiedMainDesc =>
      'Su contenido no está en el historial. Arreglar lo guarda como copia nueva; el archivo se queda.';

  @override
  String get problemConflictCopy => 'Copia de conflicto de la nube';

  @override
  String get problemConflictCopyDesc =>
      'Si su contenido ya está en el historial, Arreglar la retira; si no, la adopta.';

  @override
  String get problemLooseSave => 'Save suelto';

  @override
  String get problemLooseSaveDesc =>
      'Copiado a mano fuera de su sitio. Arreglar detecta su juego y lo guarda en el historial.';

  @override
  String get problemDuplicateCopy => 'Copias duplicadas en el historial';

  @override
  String get problemDuplicateCopyDesc =>
      'Mismo contenido (SHA-256) que una copia más antigua de la misma partida. Arreglar conserva la más antigua y aparta las demás, con su .json, a _cuarentena/duplicados/.';

  @override
  String problemDuplicateOf(String name) {
    return 'Igual que $name, que se conserva';
  }

  @override
  String folderNetwork(String name) {
    return 'Carpeta de red (NAS) · $name';
  }

  @override
  String get folderNetworkHint =>
      'En una carpeta de red los cambios de otros dispositivos se buscan cada minuto mientras la app está abierta y al volver a ella.';

  @override
  String get networkLostTitle => 'Carpeta de red no disponible';

  @override
  String networkLostBody(String name) {
    return 'Tu Arca está en una carpeta de red ($name) que ahora no está montada o no responde. Conéctate al NAS (en el Mac: Finder → Ir → Conectarse al servidor) y pulsa Reintentar. Mientras tanto no se crea, mueve ni borra nada.';
  }

  @override
  String get accessChooseOther => 'Elegir otra';

  @override
  String importProgress(String done, String total) {
    return 'Importando $done de $total…';
  }

  @override
  String get updateCheck => 'Buscar actualizaciones';

  @override
  String get updateChecking => 'Buscando…';

  @override
  String updateCurrent(String version) {
    return 'Versión $version';
  }

  @override
  String updateUpToDate(String version) {
    return 'Tienes la última versión ($version).';
  }

  @override
  String get updateAutoCheck => 'Buscar actualizaciones automáticamente';

  @override
  String get updateAutoCheckDesc =>
      'Al abrir la app, como mucho una vez al día. Solo consulta a GitHub; no se envía nada tuyo.';

  @override
  String updateBannerTitle(String version) {
    return 'PKArkTools $version disponible';
  }

  @override
  String get updateBannerBody =>
      'Mira las novedades y actualiza cuando quieras.';

  @override
  String get updateNotes => 'Novedades';

  @override
  String get updateNow => 'Actualizar';

  @override
  String get updateDownload => 'Descargar';

  @override
  String get updateSkip => 'Omitir esta versión';

  @override
  String get updateLater => 'Ahora no';

  @override
  String updateSkipped(String version) {
    return 'No volverás a ver el aviso de la $version.';
  }

  @override
  String get updateOpenPage => 'Abrir la página del release';

  @override
  String updateDownloading(String done, String total) {
    return 'Descargando $done de $total…';
  }

  @override
  String get updateVerifying => 'Comprobando la firma del APK…';

  @override
  String get updateCancel => 'Cancelar';

  @override
  String get updateInstalling =>
      'Confirma la instalación en la ventana de Android. La app se cerrará y se abrirá ya actualizada, con tus copias y ajustes.';

  @override
  String get updateAndroidHint =>
      'Se descarga el APK de GitHub, se comprueba que está firmado con la misma clave que esta app y Android te pide confirmar. Tus copias, ajustes y la carpeta del Arca se conservan.';

  @override
  String get updateDesktopHint =>
      'Se descarga el archivo del release; luego lo instalas tú. Tus copias y ajustes se conservan.';

  @override
  String get updateIosHint =>
      'En iPhone y iPad no se puede instalar desde la app: se abre la página del release.';

  @override
  String get updatePermissionTitle => 'Permitir instalar la actualización';

  @override
  String get updatePermissionBody =>
      'Android solo deja que PKArkTools instale su propia actualización si se lo permites una vez. En la pantalla que se abre, activa «Permitir de esta fuente», vuelve aquí y pulsa otra vez «Actualizar».';

  @override
  String get updatePermissionOpen => 'Abrir ajustes';

  @override
  String updateSaved(String path) {
    return 'Guardado en $path';
  }

  @override
  String get updateShowFolder => 'Mostrar en la carpeta';

  @override
  String get updateStepsMacos =>
      'Cierra PKArkTools, descomprime el zip y arrastra PKArkTools.app a Aplicaciones sustituyendo la anterior. Ábrela de nuevo.';

  @override
  String get updateStepsWindows =>
      'Cierra PKArkTools y ejecuta el instalador: actualiza la versión instalada.';

  @override
  String get updateStepsLinux =>
      'Cierra PKArkTools, descomprime el tar.gz y sustituye la carpeta anterior por la nueva.';

  @override
  String get updateErrorNetwork =>
      'No se pudo conectar con GitHub. Revisa la conexión e inténtalo de nuevo.';

  @override
  String get updateErrorRate =>
      'GitHub limita las consultas que puede hacer cada conexión y la tuya ya las ha gastado. No es un fallo de la app. Inténtalo dentro de un rato o abre la página de descargas.';

  @override
  String updateErrorRateAt(String time) {
    return 'GitHub limita las consultas que puede hacer cada conexión y la tuya ya las ha gastado. No es un fallo de la app. Podrás reintentarlo a las $time o abrir la página de descargas.';
  }

  @override
  String get updateOpenDownloads => 'Abrir la página de descargas';

  @override
  String get updateFromWeb =>
      'El límite de consultas de GitHub ha impedido leer los datos del release, así que la app no puede descargar ni comprobar el archivo. Abre la página del release para descargarlo.';

  @override
  String updateErrorGeneric(String code) {
    return 'No se pudo actualizar ($code).';
  }

  @override
  String get updateErrorSize =>
      'La descarga llegó incompleta o con otro tamaño. Inténtalo de nuevo.';

  @override
  String get updateErrorAborted => 'Actualización cancelada.';

  @override
  String get updateErrorSignature =>
      'No se ha instalado: el APK descargado no está firmado con el mismo certificado que esta app. Descárgalo solo desde la página oficial del release.';

  @override
  String get updateErrorUntrusted =>
      'El enlace de descarga no es del repositorio de PKArkTools en GitHub: no se descarga.';

  @override
  String get updateErrorConflict =>
      'Android no puede instalar esta versión encima de la tuya: está firmada con otra clave. Exporta tu Arca antes de desinstalar e instalar la nueva.';

  @override
  String get updateErrorStorage =>
      'No se pudo guardar la descarga (¿falta espacio?).';

  @override
  String get updateErrorPermission =>
      'Falta el permiso para instalar apps de esta fuente.';

  @override
  String get updateNoAsset => 'Este release no tiene descarga para tu sistema.';

  @override
  String get updateRetry => 'Reintentar';

  @override
  String get navDex => 'Dex';

  @override
  String dexSubtitle(String caught, String saves, String total) {
    return '$caught de $total capturados · $saves partidas';
  }

  @override
  String dexSubtitleLiving(String caught, String saves, String total) {
    return '$caught de $total en tus cajas · $saves partidas';
  }

  @override
  String get dexEmptyTitle => 'Tu Dex está vacía';

  @override
  String get dexEmptyBody =>
      'Importa partidas al Arca: la Dex se llena con lo que tengas registrado o capturado en cualquiera de ellas.';

  @override
  String get dexStatCaught => 'Capturados';

  @override
  String get dexStatSeen => 'Vistos';

  @override
  String get dexStatShiny => 'Variocolor';

  @override
  String get dexStatForms => 'Formas';

  @override
  String get dexStatOwned => 'En cajas';

  @override
  String get dexSearchHint => 'Buscar por nombre o número';

  @override
  String get dexFilterSeenOnly => 'Solo vistos';

  @override
  String get dexFilterShiny => 'Variocolor';

  @override
  String get dexFilterLockedForms => 'Formas por desbloquear';

  @override
  String get dexFilterType => 'Tipo';

  @override
  String get dexFilterGeneration => 'Generación';

  @override
  String get dexFilterGame => 'Juego';

  @override
  String get dexAnyType => 'Cualquier tipo';

  @override
  String get dexAnyGeneration => 'Todas las generaciones';

  @override
  String get dexAnyGame => 'Todos los juegos';

  @override
  String get dexSortNumber => 'Por número';

  @override
  String get dexSortName => 'Por nombre';

  @override
  String dexResults(int count) {
    return '$count especies';
  }

  @override
  String get dexNoResults => 'Ninguna especie coincide con los filtros.';

  @override
  String dexGenRegion(String gen, String region) {
    return 'Gen. $gen · $region';
  }

  @override
  String get dexProgress => 'Progreso';

  @override
  String get dexByGeneration => 'Por generación y región';

  @override
  String get dexByGame => 'Por juego';

  @override
  String dexGameLine(String available, String caught, int count, String seen) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partidas',
      one: '1 partida',
    );
    return '$caught capturados · $seen vistos de $available · $_temp0';
  }

  @override
  String get dexSettings => 'Ajustes de la Dex';

  @override
  String get dexLivingTitle => 'Living dex';

  @override
  String get dexLivingBody =>
      'Cuenta como capturada solo una especie que tengas en cajas o equipo en alguna partida, no solo registrada en su Pokédex. Así ves qué te falta de verdad.';

  @override
  String get dexLivingBadge => 'Living dex';

  @override
  String get dexStatusCaught => 'Capturado';

  @override
  String get dexStatusSeen => 'Visto';

  @override
  String get dexStatusUnknown => 'No registrado';

  @override
  String get dexStatusOwned => 'En tus cajas';

  @override
  String get dexBaseStats => 'Estadísticas base';

  @override
  String get dexStatTotal => 'Total';

  @override
  String get dexAbilities => 'Habilidades';

  @override
  String get dexHiddenAbility => 'oculta';

  @override
  String get dexGender => 'Género';

  @override
  String get dexGenderless => 'Sin género';

  @override
  String dexGenderRatio(String female, String male) {
    return '$male % machos · $female % hembras';
  }

  @override
  String get dexEvolution => 'Evolución';

  @override
  String get dexNoEvolution => 'No evoluciona.';

  @override
  String get dexForms => 'Formas';

  @override
  String get dexSpecialForms => 'Formas especiales';

  @override
  String get dexSpecialFormsHint =>
      'Megaevoluciones, Gigamax y otras formas de combate. Se desbloquean con un ejemplar que las habilite en un juego donde existen; la variocolor, con uno variocolor.';

  @override
  String get dexGames => 'Juegos donde está';

  @override
  String get dexRecords => 'Tus registros';

  @override
  String get dexRecordsEmpty => 'Ninguna partida la tiene registrada.';

  @override
  String get dexSpecimens => 'Tus ejemplares';

  @override
  String get dexSpecimensEmpty => 'No tienes ninguno en equipos ni cajas.';

  @override
  String dexInParty(String slot) {
    return 'Equipo, posición $slot';
  }

  @override
  String dexInBox(String box, String slot) {
    return 'Caja $box, hueco $slot';
  }

  @override
  String get dexOpenInBox => 'Ver en su caja';

  @override
  String get dexNormal => 'Normal';

  @override
  String get dexShinyVariant => 'Variocolor';

  @override
  String dexUnlockedBy(String game, String trainer) {
    return '$trainer · $game';
  }

  @override
  String get dexLocked => 'Bloqueada';

  @override
  String dexHowMega(String games, String species) {
    return 'Ten un $species en $games.';
  }

  @override
  String dexHowMegaForm(String form, String games, String species) {
    return 'Ten un $species ($form) en $games.';
  }

  @override
  String dexHowGmax(String species) {
    return 'Ten un $species con factor Gigamax en Espada/Escudo.';
  }

  @override
  String get dexHowUltra =>
      'Ten un Necrozma fusionado (Melena Crepuscular o Alas del Alba) en Ultrasol/Ultraluna.';

  @override
  String get dexHowShiny => 'La variocolor necesita un ejemplar variocolor.';

  @override
  String dexItemInBag(String item, String where) {
    return '$item en la mochila: $where';
  }

  @override
  String dexItemMissing(String item) {
    return '$item: no está en la mochila de esas partidas';
  }

  @override
  String get dexGigantamax => 'Gigamax';

  @override
  String get dexFormOwned => 'Tienes esta forma';

  @override
  String get dexFormMissing => 'Sin ejemplar';

  @override
  String dexEvoLevel(String level) {
    return 'Nivel $level';
  }

  @override
  String get dexEvoLevelUp => 'Subir de nivel';

  @override
  String get dexEvoFriendship => 'Amistad alta';

  @override
  String get dexEvoFriendshipDay => 'Amistad alta, de día';

  @override
  String get dexEvoFriendshipNight => 'Amistad alta, de noche';

  @override
  String get dexEvoTrade => 'Intercambio';

  @override
  String dexEvoTradeItem(String item) {
    return 'Intercambio con $item';
  }

  @override
  String dexEvoTradeWith(String species) {
    return 'Intercambio por $species';
  }

  @override
  String dexEvoItemMale(String item) {
    return '$item (♂)';
  }

  @override
  String dexEvoItemFemale(String item) {
    return '$item (♀)';
  }

  @override
  String dexEvoLevelMale(String level) {
    return '$level (♂)';
  }

  @override
  String dexEvoLevelFemale(String level) {
    return '$level (♀)';
  }

  @override
  String dexEvoDay(String level) {
    return '$level, de día';
  }

  @override
  String dexEvoNight(String level) {
    return '$level, de noche';
  }

  @override
  String dexEvoDusk(String level) {
    return '$level, al atardecer';
  }

  @override
  String dexEvoHeldDay(String item) {
    return 'Subir de nivel con $item, de día';
  }

  @override
  String dexEvoHeldNight(String item) {
    return 'Subir de nivel con $item, de noche';
  }

  @override
  String dexEvoKnowMove(String move) {
    return 'Subir de nivel sabiendo $move';
  }

  @override
  String dexEvoMoveType(String type) {
    return 'Subir de nivel con un movimiento de tipo $type';
  }

  @override
  String dexEvoTeammate(String species) {
    return 'Subir de nivel con $species en el equipo';
  }

  @override
  String get dexEvoLocation => 'Subir de nivel en un lugar concreto';

  @override
  String dexEvoStats(String level) {
    return '$level, según Ataque y Defensa';
  }

  @override
  String dexEvoRandom(String level) {
    return '$level (al azar)';
  }

  @override
  String get dexEvoOther => 'Método especial';

  @override
  String get dexPrev => 'Anterior';

  @override
  String get dexNext => 'Siguiente';

  @override
  String dexFormsCount(int count) {
    return '$count formas';
  }

  @override
  String dexLockedCount(int count) {
    return '$count por desbloquear';
  }

  @override
  String dexShinyCount(int count) {
    return '$count variocolor';
  }

  @override
  String get dexAllSpecies => 'Todos';

  @override
  String get dexMissingSpecies => 'Faltantes';

  @override
  String get dexCaughtSpecies => 'Capturados';

  @override
  String get sectionShadow => 'Pokémon oscuro';

  @override
  String get shadowStateShadow => 'Oscuro: corazón cerrado';

  @override
  String get shadowStatePurified => 'Purificado';

  @override
  String shadowIdLabel(String id) {
    return 'Id oscuro $id';
  }

  @override
  String get shadowGauge => 'Medidor de corazón';

  @override
  String shadowGaugeHint(String max) {
    return 'Restante, de 0 a $max. A 0 se puede purificar en el juego.';
  }

  @override
  String get shadowGaugeUnknown =>
      'Restante (el máximo de este id no está en las tablas).';

  @override
  String get shadowPurify => 'Marcar como purificado…';

  @override
  String get shadowPurifyTitle => '¿Marcar como purificado?';

  @override
  String get shadowPurifyBody =>
      'En el juego, purificar abre el corazón en la Cámara de Purificación o el Altar: da la Cinta Nacional, la experiencia acumulada y a veces movimientos nuevos. Aquí solo se cambia el estado y se añade la Cinta Nacional; la experiencia y los movimientos no cambian. Un Pokémon oscuro no puede salir de Colosseum/XD sin purificarse.';

  @override
  String get shadowPurifyConfirm => 'Purificar';

  @override
  String get shadowRevert => 'Volver a oscuro…';

  @override
  String get shadowRevertTitle => '¿Volver a hacerlo oscuro?';

  @override
  String get shadowRevertBody =>
      'Un Pokémon purificado no vuelve a ser oscuro en el juego. Solo tiene sentido para deshacer un cambio: se cierra el corazón con el medidor al máximo y se quita la Cinta Nacional.';

  @override
  String get shadowRevertConfirm => 'Volver a oscuro';

  @override
  String get shadowCannotLeaveNote =>
      'No se puede llevar a otro juego hasta purificarlo.';

  @override
  String get shadowPurifiedNote =>
      'Fue oscuro; al purificarlo recibió la Cinta Nacional.';

  @override
  String get navRibbonHunter => 'Ribbon Hunter';

  @override
  String get navRibbonsShort => 'Cintas';

  @override
  String get rmSubtitle =>
      'Elige cualquier Pokémon y mira todas las cintas que puede ganar un mismo ejemplar, de la generación más antigua a la más nueva.';

  @override
  String get rmSearchHint => 'Busca una especie o forma (nombre o número)';

  @override
  String get rmRanking => 'Ranking por niveles';

  @override
  String get rmRankingShort => 'Ranking';

  @override
  String get rmRankingSubtitle =>
      'Especies y formas agrupadas por el máximo de cintas que pueden ganar jugando hoy. Entra en un nivel para ver todas las de ese nivel.';

  @override
  String get rmSeeRanking => 'Ver el ranking';

  @override
  String rmTierCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n especies y formas',
      one: '1 especie o forma',
    );
    return '$_temp0';
  }

  @override
  String rmTierPos(int n) {
    return 'Nivel $n';
  }

  @override
  String rmTierOriginAll(String kind, String games) {
    return 'Origen común: $kind en $games';
  }

  @override
  String rmTierOriginMost(String kind, String games, int n, int total) {
    return 'Origen más común: $kind en $games ($n de $total)';
  }

  @override
  String get rmTierFilterHint => 'Filtrar este nivel (nombre o número)';

  @override
  String rmTierOfRanking(int n, int count, String species) {
    return 'Nivel $n de $count del ranking · $species';
  }

  @override
  String get rmTierNotFound => 'Ese nivel no existe.';

  @override
  String rmRibbons(int n) {
    return '$n cintas';
  }

  @override
  String get rmMaxToday => 'Máximo hoy';

  @override
  String get rmOrigin => 'Origen recomendado';

  @override
  String rmGen(String gen) {
    return 'Gen $gen';
  }

  @override
  String get rmTimeline =>
      'Ruta para convertirlo en Ribbon Master, juego a juego';

  @override
  String get rmTransferOnly =>
      'Aquí no se gana ninguna cinta nueva: es un paso de la transferencia.';

  @override
  String rmAlsoHere(String list) {
    return 'También aquí: $list';
  }

  @override
  String get rmUnavailable => 'No disponibles hoy';

  @override
  String get rmUnavailableBody =>
      'Cintas de evento (vienen del origen; la distribución terminó) y de servicios en línea cerrados. No suman al máximo.';

  @override
  String get rmClosedOnline => 'Servicio cerrado';

  @override
  String get rmEventOnly => 'De origen en eventos (distribución terminada)';

  @override
  String get rmOnline => 'En línea';

  @override
  String get rmMarks => 'Marcas';

  @override
  String rmMarksPost(String list) {
    return 'Ya capturado, puede ganar en Escarlata/Púrpura: $list.';
  }

  @override
  String rmMarksCapture(String games, int n) {
    return 'Si lo capturas en $games puede llevar además una marca de encuentro ($n posibles, como mucho una por ejemplar).';
  }

  @override
  String get rmMarksNote =>
      'Las marcas no suman al total: solo se ponen al capturarlo.';

  @override
  String rmMemory(String battle, String contest, int n) {
    return 'Al pasar a Gen 6 sus cintas de concurso ($contest) y de combate ($battle) de Gen 3 y 4 se convierten en los Recuerdos de Concurso y de Combate: en el juego final verás $n cintas.';
  }

  @override
  String get rmYourSpecimens => 'Tus ejemplares de esta especie';

  @override
  String rmSpecimenLine(int have, int missing) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other: '$have cintas',
      one: '1 cinta',
    );
    String _temp1 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: 'le faltan $missing que aún puede ganar',
      one: 'le falta 1 que aún puede ganar',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String rmSpecimenComplete(int have) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other: '$have cintas',
      one: '1 cinta',
    );
    return '$_temp0 · nada pendiente desde su juego';
  }

  @override
  String get rmSpecimensEmpty => 'No hay ejemplares de esta forma en tu Arca.';

  @override
  String rmMissingTitle(int n) {
    return 'Le faltan ($n)';
  }

  @override
  String get rmShare => 'Compartir guía';

  @override
  String get rmCopyText => 'Copiar texto para foros';

  @override
  String get rmCopied => 'Guía copiada al portapapeles';

  @override
  String get rmSaveImage => 'Guardar como imagen';

  @override
  String rmImageSaved(String path) {
    return 'Imagen guardada: $path';
  }

  @override
  String get rmOpenGuide => 'Guía Ribbon Hunter';

  @override
  String get rmKindEgg => 'huevo';

  @override
  String get rmKindWild => 'salvaje';

  @override
  String get rmKindStatic => 'encuentro fijo';

  @override
  String get rmKindGift => 'regalo';

  @override
  String get rmKindTrade => 'intercambio';

  @override
  String get rmKindShadow => 'Pokémon oscuro';

  @override
  String get rmKindRaid => 'incursión';

  @override
  String get rmKindGo => 'Pokémon GO';

  @override
  String get rmKindEvent => 'evento (distribución terminada)';

  @override
  String get rmNoGuide => 'No hay guía para esta forma.';

  @override
  String rmResults(int n) {
    return '$n resultados';
  }

  @override
  String get rmHowTitle => 'Cómo se calcula';

  @override
  String get rmHowBody =>
      'Se elige el origen que permite más cintas (el más antiguo posible), se recorre el grafo de transferencias solo hacia adelante y se suman las cintas que se pueden ganar hoy jugando, sin conexión o en línea. Cada cinta cuenta una vez, en el primer juego donde se puede ganar. Las reglas y la disponibilidad de cada especie y forma están comprobadas contra PKHeX.';

  @override
  String get rmOriginEvent =>
      'Esta especie solo tiene origen en eventos o repartos, con la distribución terminada: las cintas de evento cuentan como de origen y no se pueden conseguir hoy.';

  @override
  String rmStepCount(int n) {
    return '+$n';
  }

  @override
  String rmFormsLabel(String list) {
    return 'Puede estar como: $list';
  }

  @override
  String get rmMemoryTitle => 'Recuerdos de Gen 3 y 4';

  @override
  String rmContestG3(int n) {
    return 'Concursos de Hoenn ($n)';
  }

  @override
  String rmContestG4(int n) {
    return 'Superconcursos de Sinnoh ($n)';
  }

  @override
  String get rmContestOrderG3 =>
      'Cada categoría se gana en orden: Normal → Alto → Avanzado → Experto. Cualquier especie puede participar.';

  @override
  String get rmContestOrderG4 =>
      'Cada categoría se gana en orden: Normal → Difícil → Superior → Experto (Ciudad Corazón). Todas las especies menos Ditto y Unown.';

  @override
  String get shadowCreate => 'Pokémon oscuro';

  @override
  String get shadowCreateDesc =>
      'Uno de los Pokémon oscuros que se capturan en este juego, tal como lo daría el juego.';

  @override
  String get shadowPickTitle => 'Elige un Pokémon oscuro';

  @override
  String get shadowPickSearch => 'Buscar especie o lugar';

  @override
  String shadowPickEntry(String id, String level, String place) {
    return 'Nv. $level · id oscuro $id · $place';
  }

  @override
  String get shadowPickEmpty => 'Ningún Pokémon oscuro coincide.';

  @override
  String get shadowPickShadow => 'Oscuro';

  @override
  String get shadowPickPurified => 'Purificado';

  @override
  String get shadowPickCreate => 'Crear';

  @override
  String get shadowPickHint =>
      'Especie, nivel, movimientos, lugar, Ball, id oscuro y medidor de corazón como en el juego; PID e IV generados respetando los bloqueos del equipo del entrenador.';

  @override
  String get shadowMoveNoteColo =>
      'Mientras es oscuro usa Ataque Oscuro: el juego lo pone por el id oscuro, no se guarda en el Pokémon.';

  @override
  String get shadowMoveNoteXd =>
      'Mientras es oscuro usa sus movimientos oscuros: el juego los pone por el id oscuro, no se guardan en el Pokémon.';

  @override
  String get shadowMakeShadow => 'Hacer Pokémon oscuro…';

  @override
  String get shadowMakeShadowHint =>
      'Sustitúyelo por uno de los Pokémon oscuros de este juego.';

  @override
  String get shadowChangeEncounter => 'Cambiar de Pokémon oscuro…';

  @override
  String get shadowApplyTitle => '¿Sustituir por este Pokémon oscuro?';

  @override
  String get shadowApplyBody =>
      'Se cambian especie, nivel, movimientos, PID, IV, lugar, Ball y estado oscuro por los del encuentro, como lo capturaría el juego. El apodo y los demás cambios de este Pokémon se pierden.';

  @override
  String get shadowApplyConfirm => 'Sustituir';

  @override
  String get yesLabel => 'Sí';

  @override
  String get eventsTitle => 'Eventos (Regalo Misterioso)';

  @override
  String get eventsPickTitle => 'Crear desde un evento';

  @override
  String eventsSubtitle(int count) {
    return '$count distribuciones oficiales de la base de PKHeX, de Gen 3 a Gen 9. Todas han terminado: puedes consultar sus datos, exportar la tarjeta y recrearlas en una partida compatible.';
  }

  @override
  String get eventsFilterGen => 'Generación';

  @override
  String get eventsFilterGame => 'Juego';

  @override
  String get eventsFilterYear => 'Año';

  @override
  String get eventsFilterRegion => 'Región';

  @override
  String get eventsFilterLanguage => 'Idioma';

  @override
  String get eventsFilterShiny => 'Variocolor';

  @override
  String get eventsFilterType => 'Distribución';

  @override
  String get eventsAll => 'Todos';

  @override
  String get eventsShinyYes => 'Variocolor o puede serlo';

  @override
  String get eventsShinyNo => 'No variocolor';

  @override
  String get eventsRegionJapan => 'Japón';

  @override
  String get eventsRegionInternational =>
      'Occidente (inglés, francés, italiano, alemán, español)';

  @override
  String get eventsRegionKorea => 'Corea';

  @override
  String get eventsRegionChina => 'China y Taiwán';

  @override
  String get eventsTypeCard => 'Tarjeta de Regalo Misterioso';

  @override
  String get eventsTypeHome => 'Pokémon HOME';

  @override
  String get eventsTypeGen3 => 'Evento de Gen 3 (cartucho, e-Reader, tiendas)';

  @override
  String get eventsTypePokemonCenter => 'Pokémon Center (Gen 3)';

  @override
  String get eventsEmpty => 'Ningún evento con estos filtros.';

  @override
  String eventsCount(int count) {
    return '$count eventos';
  }

  @override
  String eventsEntry(String games, int nGen, int nLevel) {
    return 'Gen $nGen · Nv. $nLevel · $games';
  }

  @override
  String eventsManyLanguages(int count) {
    return '$count idiomas';
  }

  @override
  String eventsCardNo(int nId) {
    return 'Tarjeta nº $nId';
  }

  @override
  String get eventsEnded => 'Distribución terminada';

  @override
  String get eventsDetailCard => 'Tarjeta';

  @override
  String get eventsDetailMethod => 'Método PID/IV';

  @override
  String get eventsDetailGames => 'Juegos';

  @override
  String get eventsDetailDate => 'Fecha';

  @override
  String eventsDetailWindow(String end, String start) {
    return 'Del $start al $end';
  }

  @override
  String eventsDetailWindowOpen(String start) {
    return 'Desde el $start';
  }

  @override
  String get eventsDetailShiny => 'Variocolor';

  @override
  String get eventsDetailEgg => 'Huevo';

  @override
  String get eventsDetailLevel => 'Nivel';

  @override
  String get eventsDetailOt => 'Entrenador original';

  @override
  String get eventsDetailOtRecipient => 'El de quien lo recibe';

  @override
  String get eventsDetailId => 'ID';

  @override
  String get eventsDetailBall => 'Poké Ball';

  @override
  String get eventsDetailLocation => 'Lugar de encuentro';

  @override
  String get eventsDetailMoves => 'Movimientos';

  @override
  String get eventsDetailRelearn => 'Recordables';

  @override
  String get eventsDetailItem => 'Objeto';

  @override
  String get eventsDetailNature => 'Naturaleza';

  @override
  String get eventsDetailIvs => 'IV';

  @override
  String get eventsDetailRandom => 'Al azar';

  @override
  String get eventsDetailRibbons => 'Cintas y marcas';

  @override
  String get eventsDetailFateful => 'Encuentro fatídico';

  @override
  String get eventsShinyNever => 'Nunca';

  @override
  String get eventsShinyRandom => 'Puede serlo (PID al azar)';

  @override
  String get eventsShinyAlways => 'Siempre';

  @override
  String get eventsShinyStar => 'Siempre (estrella)';

  @override
  String get eventsShinySquare => 'Siempre (cuadrado)';

  @override
  String get eventsShinyFixed => 'PID fijo de la tarjeta';

  @override
  String eventsNotCreatable(String reason) {
    return 'PKHeX no puede generar este evento de forma legal ($reason): solo se puede consultar.';
  }

  @override
  String get eventsGen3Rng =>
      'Su PID variocolor sale del RNG de Gen 3 con el ID de quien lo recibe: no se puede recrear.';

  @override
  String get eventsLanguagePick => 'Idioma del Pokémon';

  @override
  String get eventsCreateShiny => 'Crear variocolor';

  @override
  String eventsOtherGame(String games) {
    return 'Se repartió para $games: se creará con ese juego de origen (como si llegara por intercambio).';
  }

  @override
  String get eventsCreateHere => 'Crear en esta partida';

  @override
  String eventsExportCard(String ext) {
    return 'Exportar tarjeta (.$ext)';
  }

  @override
  String get createFromEvent => 'Desde un evento';

  @override
  String get createFromEventDesc =>
      'Un regalo oficial (Regalo Misterioso) con sus datos fijos: OT, ID, movimientos, cintas';

  @override
  String get importEventCard => 'Importar tarjeta de evento';

  @override
  String get importEventCardDesc =>
      'Archivo .pgt, .pcd, .wc4, .pgf, .wc6, .wc7, .wb7, .wc8, .wb8, .wa8, .wc9 o .wa9';

  @override
  String get eventCardUnknown =>
      'No reconozco esta tarjeta: no está en la base de eventos de PKHeX.';

  @override
  String eventCardWrongGame(String games) {
    return 'Esta tarjeta es de $games: no se puede recibir en esta partida.';
  }

  @override
  String eventCreated(String name) {
    return 'Evento creado: $name';
  }

  @override
  String get dexEventsButton => 'Eventos';

  @override
  String dexSpeciesEvents(int count) {
    return '$count eventos oficiales (distribución terminada)';
  }

  @override
  String get livingDexButton => 'Generar Living Dex en la partida actual';

  @override
  String get livingDexButtonDesc =>
      'Un Pokémon legal de cada especie y forma que el juego admite, en orden de Pokédex, con tus datos de entrenador';

  @override
  String get livingDexKindTitle => '¿Living Dex normal o variocolor?';

  @override
  String get livingDexNormal => 'Normal';

  @override
  String get livingDexNormalDesc => 'Ningún Pokémon variocolor';

  @override
  String get livingDexShiny => 'Variocolor';

  @override
  String get livingDexShinyDesc =>
      'Variocolor donde el juego lo permite; los bloqueados quedan normales';

  @override
  String get livingDexConfirmTitle => '¿Sobrescribir las cajas?';

  @override
  String livingDexConfirmBody(String game, int n, int nBoxes, int nCurrent) {
    return 'Se sobrescribirán las $nBoxes cajas de esta partida ($nCurrent Pokémon guardados ahora); el equipo no se toca. La versión anterior queda en el historial del Arca y puedes volver a ella.\n\nSe crearán $n Pokémon de $game, cada uno de un encuentro real del juego (huevo, estático o salvaje) o de un evento oficial para los míticos y legendarios que solo existieron así, con tu nombre, ID, género e idioma.';
  }

  @override
  String livingDexNoFit(String last, int n, int nSlots) {
    return 'No caben todos: hay $nSlots huecos y la Living Dex tiene $n. Se llenarán las cajas hasta donde quepan (hasta $last).';
  }

  @override
  String livingDexShinyNote(int n) {
    return '$n quedarán normales (variocolor imposible: el juego o el encuentro no lo permite).';
  }

  @override
  String livingDexExcludedNote(int n) {
    return 'No se incluyen las formas que solo existen en combate (megas, Gigamax, primigenias, Castform con clima, Cherrim soleado, Darmanitan Daruma, Aegislash filo, Meloetta danza, Mimikyu destapado, Wishiwashi banco…), las fusiones (Kyurem, Necrozma, Calyrex) ni los Pokémon dominantes. Tampoco las especies sin encuentro propio en esta versión ($n: solo por intercambio, HOME u otra versión).';
  }

  @override
  String get livingDexGenerate => 'Generar y guardar';

  @override
  String get livingDexWorking => 'Generando la Living Dex…';

  @override
  String livingDexDone(int n, int nShiny) {
    return 'Living Dex guardada en el Arca: $n Pokémon ($nShiny variocolor).';
  }

  @override
  String livingDexDoneLeft(int n) {
    return 'No cupieron $n; puedes generarlos en otra partida.';
  }

  @override
  String livingDexNote(String kind, int n) {
    return 'Living Dex $kind ($n Pokémon)';
  }

  @override
  String get livingDexKindNormal => 'normal';

  @override
  String get livingDexKindShiny => 'variocolor';

  @override
  String get livingDexUnsupported =>
      'La Living Dex no está disponible en este juego.';

  @override
  String get livingDexReadOnly =>
      'Esta partida está dañada y se abrió en solo lectura.';

  @override
  String get dexEventOnlyEnded => 'Solo por evento · distribución terminada';

  @override
  String get dexEventOnlyEndedDesc =>
      'Esta especie solo se obtuvo en eventos o repartos oficiales que ya terminaron; su origen es el evento.';

  @override
  String get giftTrayTitle => '¿Cómo quieres recibir la tarjeta?';

  @override
  String get giftTrayInGame => 'En la bandeja del juego';

  @override
  String get giftTrayInGameDesc =>
      'Queda como tarjeta recibida y la recoges en el juego con el repartidor, como en la distribución original';

  @override
  String get giftTrayInSlot => 'Crear el Pokémon en este hueco';

  @override
  String get giftTrayInSlotDesc =>
      'Con los datos que el juego aplica al recibirlo';

  @override
  String giftTrayDone(String title) {
    return 'Tarjeta «$title» en la bandeja del juego: recógela con el repartidor.';
  }

  @override
  String editGiftCard(String title) {
    return 'Tarjeta de Regalo Misterioso: $title';
  }

  @override
  String get livingDexSummaryTitle => 'Living Dex guardada';

  @override
  String get livingDexSummaryNone => 'Se generó todo lo que admite el juego.';

  @override
  String get livingDexSummaryMissing =>
      'Lo que no se generó (o quedó normal), por motivo:';

  @override
  String get ldReasonBattleOnly => 'Formas que solo existen en combate';

  @override
  String get ldReasonFused => 'Fusiones, dominantes y nobles';

  @override
  String get ldReasonBoxReverts => 'Vuelven a su forma base en la caja';

  @override
  String get ldReasonEventOnly => 'Solo por evento (distribución terminada)';

  @override
  String get ldReasonNeedsRegion => 'Necesitan la región de otra consola';

  @override
  String get ldReasonNotObtainable =>
      'Sin encuentro propio en esta versión (otra versión, intercambio o HOME)';

  @override
  String get ldReasonShinyImpossible =>
      'Variocolor imposible: quedaron normales';

  @override
  String get ldReasonDoesNotFit => 'No cupieron en las cajas';

  @override
  String get transferTo => 'Transferir a otra partida…';

  @override
  String get transferPokemonMenu => 'Transferir Pokémon…';

  @override
  String get transferTitle => 'Transferir Pokémon';

  @override
  String get transferIntro =>
      'Lleva Pokémon a otra partida del Arca, aunque sea de otra generación, con las reglas de Pal Park, Poké Transfer, Poké Transporter, Banco y HOME. Las dos partidas se guardan como copias nuevas; las anteriores siguen en el historial.';

  @override
  String get transferStepPokemon => 'Pokémon';

  @override
  String transferSelectedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n seleccionados',
      one: '1 seleccionado',
      zero: 'Ninguno seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get transferSelectAll => 'Todos';

  @override
  String get transferSelectNone => 'Ninguno';

  @override
  String get transferStepDestination => 'Partida de destino';

  @override
  String get transferNoDestinations =>
      'No hay otra partida en el Arca a la que transferir.';

  @override
  String get transferStepWhere => 'Dónde dejarlos';

  @override
  String get transferFirstFree => 'Primer hueco libre';

  @override
  String transferFromBox(String box) {
    return 'Desde $box';
  }

  @override
  String get transferStepPreview => 'Vista previa';

  @override
  String get transferStepMode => 'Modo';

  @override
  String get transferModeMove => 'Mover';

  @override
  String get transferModeCopy => 'Copiar';

  @override
  String get transferModeMoveDesc =>
      'Se quita de la partida de origen, como en HOME.';

  @override
  String get transferModeCopyDesc => 'El original se queda donde está.';

  @override
  String get transferCloneWarning =>
      'Algún Pokémon tiene rastreador de HOME: la copia tendría el mismo y PKHeX (y HOME) la verían como un clon del original.';

  @override
  String get transferCloneConfirm => 'Copiar igualmente como clon';

  @override
  String transferConfirm(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Transferir $n Pokémon',
      one: 'Transferir 1 Pokémon',
    );
    return '$_temp0';
  }

  @override
  String transferDone(String game, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Pokémon transferidos a $game.',
      one: '1 Pokémon transferido a $game.',
    );
    return '$_temp0';
  }

  @override
  String transferNoteTo(String game, int n) {
    return 'Recibidos $n Pokémon de $game';
  }

  @override
  String transferNoteFrom(String game, int n) {
    return 'Enviados $n Pokémon a $game';
  }

  @override
  String get transferDirty =>
      'Guarda o descarta los cambios de esta partida antes de transferir.';

  @override
  String transferRoute(String route) {
    return 'Ruta: $route';
  }

  @override
  String transferGoesTo(String slot) {
    return 'Irá a $slot';
  }

  @override
  String get transferNoChanges => 'Sin cambios relevantes.';

  @override
  String transferChangeMoves(String after, String before) {
    return 'Movimientos: $before → $after';
  }

  @override
  String transferChangeBall(String after, String before) {
    return 'Ball: $before → $after';
  }

  @override
  String transferChangeItemRemoved(String item) {
    return 'Se retira el objeto: $item';
  }

  @override
  String transferChangeItem(String after, String before) {
    return 'Objeto: $before → $after';
  }

  @override
  String transferChangeRibbonsKept(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Conserva $n cintas',
      one: 'Conserva 1 cinta',
    );
    return '$_temp0';
  }

  @override
  String transferChangeRibbonsLost(String list) {
    return 'Cintas que no existen en el destino: $list';
  }

  @override
  String transferChangeNickname(String after, String before) {
    return 'Nombre: $before → $after';
  }

  @override
  String transferChangeAbility(String after, String before) {
    return 'Habilidad: $before → $after';
  }

  @override
  String transferChangeLevel(String after, String before) {
    return 'Nivel: $before → $after';
  }

  @override
  String get transferChangeForm => 'Cambia de forma';

  @override
  String get transferChangeIvs =>
      'IV nuevos: la Consola Virtual da 3 IV perfectos (5 a Mew y Celebi)';

  @override
  String get transferChangeNature => 'Cambia la naturaleza';

  @override
  String get transferBlockBackwards =>
      'No puede volver a una generación anterior.';

  @override
  String get transferBlockNoRoute =>
      'No hay forma oficial de llevarlo a ese juego.';

  @override
  String get transferBlockShadow =>
      'Es un Pokémon oscuro: primero hay que purificarlo en Colosseum o XD.';

  @override
  String get transferBlockEgg =>
      'Los huevos solo se intercambian entre juegos de la misma generación.';

  @override
  String get transferBlockSpecies =>
      'Esta especie no existe en el juego de destino.';

  @override
  String get transferBlockForm => 'Esta forma no puede ir a ese juego.';

  @override
  String get transferBlockBdsp =>
      'Spinda y Nincada no pueden entrar ni salir de Diamante Brillante y Perla Reluciente.';

  @override
  String get transferBlockLetsGo =>
      'A Let\'s Go solo vuelven Pokémon que salieron de Let\'s Go.';

  @override
  String get transferBlockGbLanguage =>
      'Las partidas japonesas y las internacionales de Game Boy no pueden intercambiar.';

  @override
  String get transferBlockGen1 =>
      'La especie, sus movimientos u objeto no existen en Gen 1.';

  @override
  String get transferBlockUnsupported =>
      'Colosseum y XD no reciben Pokémon de otros juegos aquí.';

  @override
  String get transferSkipNoSpace => 'No queda sitio en las cajas del destino.';

  @override
  String get transferSkipLocked => 'Está en un hueco bloqueado.';

  @override
  String get transferSkipLastInParty =>
      'Es el último del equipo: el equipo no puede quedarse vacío.';

  @override
  String get transferHomeTitle => 'Este traspaso pasa por Pokémon HOME';

  @override
  String get transferHomeBody =>
      'La app solo puede garantizar la continuidad hasta Alola (Gen 7: Sol/Luna, Ultrasol/Ultraluna y Pokémon Bank). Para llegar a un juego de Switch, el Pokémon necesita un rastreador de HOME: lo genera la app en tu dispositivo, no los servidores de HOME. PKHeX lo da por válido, pero no podemos garantizar cómo lo trataría el HOME real: te recomendamos no subir a HOME los Pokémon transferidos así.';

  @override
  String get transferHomeAck => 'Entiendo';

  @override
  String get transferAlolaButton =>
      'Llevar hasta Alola y continuar con Banco/HOME';

  @override
  String get transferAlolaRecommended =>
      'Recomendado: llévalo con la app hasta un juego de Alola y desde ahí usa Pokémon Bank y HOME oficiales, para que HOME le asigne su propio rastreador.';

  @override
  String get transferAlolaNone =>
      'Para eso necesitas una partida de Sol/Luna o Ultrasol/Ultraluna en el Arca.';

  @override
  String get transferAlolaPick => 'Elige la partida de Alola';

  @override
  String get transferGuideButton => 'Cómo seguir con Banco y HOME';

  @override
  String get transferGuideTitle => 'De Alola a Switch con Banco y HOME';

  @override
  String get transferGuideBody =>
      '1. Exporta la partida de Alola desde el Arca y ponla en tu 3DS.\n2. En la 3DS, abre Pokémon Bank y deposita el Pokémon (Poké Transporter solo hace falta para Gen 5 y la Consola Virtual).\n3. En Pokémon HOME (móvil o Switch), usa «Pokémon Bank» para pasar la caja de Bank a HOME.\n4. En la Switch, abre HOME y lleva el Pokémon a Espada/Escudo, Diamante Brillante/Perla Reluciente, Leyendas Arceus, Escarlata/Púrpura o Leyendas Z-A.\n\nPokémon Bank solo funciona en una 3DS que ya lo tenga instalado: la eShop de 3DS cerró en 2023. Let\'s Go no usa Bank: va a HOME directamente desde su propio juego.';

  @override
  String get transferLegality => 'Legalidad en el destino';

  @override
  String get transferNothingReady =>
      'Ninguno de los Pokémon elegidos se puede transferir a esa partida.';

  @override
  String transferFailed(String error) {
    return 'No se pudo transferir: $error';
  }

  @override
  String get toolsDexNumber => 'Nº de Pokédex';

  @override
  String get toolsType => 'Tipo';

  @override
  String get toolsGeneration => 'Generación';

  @override
  String get toolsLivingDexEachSpeciesIn =>
      'Living dex (cada especie en su hueco)';

  @override
  String get toolsLevel => 'Nivel';

  @override
  String get toolsShinyFirst => 'Variocolor primero';

  @override
  String get toolsSortBoxes => 'Ordenar cajas';

  @override
  String get toolsOrderBy => 'Criterio';

  @override
  String get toolsScope => 'Alcance';

  @override
  String get toolsAllBoxes => 'Todas las cajas';

  @override
  String get toolsFrom => 'De';

  @override
  String get toolsTo => 'a';

  @override
  String get toolsAlreadySortedNothingToMove =>
      'Ya está ordenado: no hay nada que mover.';

  @override
  String toolsSlotsChangeYouCanUndo(Object moved) {
    return 'Cambian $moved huecos. Podrás deshacerlo.';
  }

  @override
  String toolsDuplicatesGoAfterTheLast(Object overflow) {
    return '$overflow repetidos van detrás del último número.';
  }

  @override
  String get toolsApplyOrder => 'Aplicar orden';

  @override
  String get toolsOfficialFormat => 'Formato oficial';

  @override
  String get toolsRegulation => 'Regulación';

  @override
  String get toolsYourPokemon => 'Tus Pokémon';

  @override
  String get toolsSearchPokemon => 'Buscar Pokémon';

  @override
  String toolsDatesNotConfirmedByAn(Object datesSource) {
    return 'Fechas sin confirmar en una fuente oficial ($datesSource).';
  }

  @override
  String get toolsRules => 'Reglas';

  @override
  String get toolsViewSource => 'Ver la fuente';

  @override
  String toolsAllowed(Object allowedCount) {
    return 'Permitidos ($allowedCount)';
  }

  @override
  String toolsBannedRestrictedLegendariesAndMythicals(Object bannedCount) {
    return 'Prohibidos: legendarios restringidos y singulares ($bannedCount)';
  }

  @override
  String toolsDoubleBattlesVGCTeamOf(
    Object teamSize,
    Object bringDoubles,
    Object bringSingles,
  ) {
    return 'Combates dobles (VGC): equipo de $teamSize, se eligen $bringDoubles. Individuales: se eligen $bringSingles.';
  }

  @override
  String toolsLevelHigherLevelPokemon(Object level) {
    return 'Nivel $level: los Pokémon de más nivel se ajustan a $level.';
  }

  @override
  String get toolsSpeciesClauseNoRepeatedSpecies =>
      'Cláusula de especie: no se puede repetir especie.';

  @override
  String toolsItemClauseEachItemAt(Object itemClause) {
    return 'Cláusula de objeto: cada objeto como mucho $itemClause vez.';
  }

  @override
  String get toolsRestrictedLegendariesAndMythicalsAre =>
      'Prohibidos los legendarios restringidos y los singulares.';

  @override
  String toolsMegaEvolutionAvailableForSpecies(Object megaSpeciesCount) {
    return 'Megaevolución disponible para $megaSpeciesCount especies.';
  }

  @override
  String get toolsOpenTeamSheets =>
      'Hojas de equipo abiertas (Open Team Sheets).';

  @override
  String get toolsAllowedItemsTheSourceHas =>
      'Objetos permitidos: la fuente no da una lista completa; consúltala en el juego.';

  @override
  String toolsOfPokemonInYour(
    Object eligible,
    Object allCount,
    Object formatName,
  ) {
    return '$eligible de $allCount Pokémon de tus partidas son elegibles para $formatName.';
  }

  @override
  String get toolsToUseThemTheyMust =>
      'Para usarlos hay que llevarlos a Pokémon Champions a través de Pokémon HOME.';

  @override
  String get toolsEligibleOnly => 'Solo elegibles';

  @override
  String get toolsThereAreNoPokemon => 'No hay Pokémon en el Arca.';

  @override
  String get toolsHasAMegaEvolution => 'Tiene Megaevolución';

  @override
  String toolsPokemonAddedToThe(Object added) {
    return '$added Pokémon añadidos al borrador.';
  }

  @override
  String get toolsBoxesSorted => 'Cajas ordenadas.';

  @override
  String get toolsUndo => 'Deshacer';

  @override
  String get toolsImportFromShowdown => 'Importar de Showdown';

  @override
  String get toolsTeamToShowdown => 'Equipo a Showdown';

  @override
  String get toolsPasteOneOrMorePok =>
      'Pega uno o varios Pokémon en formato de Pokémon Showdown (nombres en inglés).';

  @override
  String get toolsAnalyze => 'Analizar';

  @override
  String get toolsParty => 'Equipo';

  @override
  String get toolsBoxes => 'Cajas';

  @override
  String get toolsNoPokemonFoundIn =>
      'No se encontró ningún Pokémon en el texto.';

  @override
  String toolsOnlyRoomForOf(Object room, Object okCount) {
    return 'Solo hay sitio para $room de $okCount.';
  }

  @override
  String toolsAddToTheSave(Object count) {
    return 'Añadir $count al save';
  }

  @override
  String get toolsNoWarnings => 'Sin avisos.';

  @override
  String get toolsShowdownText => 'Texto de Showdown';

  @override
  String get toolsNoPokemon => '(sin Pokémon)';

  @override
  String get toolsCopy => 'Copiar';

  @override
  String get toolsShare => 'Compartir';

  @override
  String get toolsShareCard => 'Tarjeta para compartir';

  @override
  String get toolsSavedTo => 'Guardada en';

  @override
  String get toolsSavePNG => 'Guardar PNG';

  @override
  String get toolsNoShareMenuOnThis =>
      'No hay menú de compartir en este sistema: usa «Guardar PNG».';

  @override
  String get toolsShiny => 'Variocolor';

  @override
  String get toolsNature => 'Naturaleza';

  @override
  String get toolsAbility => 'Habilidad';

  @override
  String get toolsItem => 'Objeto';

  @override
  String get toolsTeraType => 'Teratipo';

  @override
  String get toolsStellar => 'Astral';

  @override
  String get toolsOrigin => 'Origen';

  @override
  String get toolsRibbons => 'Cintas';

  @override
  String get toolsMoves => 'Movimientos';

  @override
  String get toolsMadeWithPKArkTools => 'Hecho con PKArkTools';

  @override
  String get toolsCopiedToClipboard => 'Copiado al portapapeles';

  @override
  String toolsBoxesSortedNote(int count) {
    return 'Cajas ordenadas ($count huecos)';
  }

  @override
  String get clonesSection => 'Clones de HOME';

  @override
  String get clonesSectionDesc =>
      'Cada Pokémon que pasa por HOME recibe un rastreador único. Si dos Pokémon de tus partidas tienen el mismo, son copias del mismo Pokémon: HOME puede rechazarlos o marcarlos.';

  @override
  String get clonesCheck => 'Buscar clones en el Arca';

  @override
  String get clonesNone =>
      'No hay clones: ningún rastreador de HOME se repite.';

  @override
  String clonesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pokémon están repetidos',
      one: '1 Pokémon está repetido',
    );
    return '$_temp0 (mismo rastreador de HOME).';
  }

  @override
  String get clonesRecheck => 'Volver a buscar';

  @override
  String clonesTracker(String tracker, int count) {
    return 'Rastreador $tracker · $count copias';
  }

  @override
  String get aboutNotAffiliated =>
      'PKArkTools no está afiliado a Nintendo, The Pokémon Company ni Game Freak. Pokémon y los nombres de sus personajes son marcas registradas de sus respectivos dueños.';

  @override
  String toolsChampionsUpdatedOn(String commit, String date) {
    return 'Actualizado el $date · fuente: Showdown $commit';
  }

  @override
  String toolsChampionsEndsNext(String date, String next) {
    return 'Termina el $date. Siguiente: $next.';
  }

  @override
  String toolsChampionsNextFrom(String date, String name) {
    return '$name (desde el $date)';
  }

  @override
  String get toolsChampionsNextNotAnnounced => 'aún sin anunciar';

  @override
  String get toolsChampionsUpToDate => 'Los datos del formato ya están al día.';

  @override
  String toolsChampionsUpdated(String name) {
    return 'Datos del formato actualizados: $name.';
  }

  @override
  String get toolsChampionsCheckFailed =>
      'No se pudo comprobar (¿sin conexión?): se usan los datos guardados.';

  @override
  String get toolsChampionsFutureSchema =>
      'Hay datos más nuevos del formato que esta versión no sabe leer: actualiza PKArkTools.';

  @override
  String eventsDataStatus(String commit, int count, String date) {
    return '$count eventos · actualizados el $date · PKHeX $commit';
  }

  @override
  String get eventsCheckNew => 'Buscar eventos nuevos';

  @override
  String get eventsUpToDate => 'La base de eventos ya está al día.';

  @override
  String eventsUpdatedTo(int count) {
    return 'Base de eventos actualizada: $count eventos.';
  }

  @override
  String get eventsCheckFailed =>
      'No se pudo comprobar (¿sin conexión?): se usa la base guardada.';

  @override
  String get eventsFutureSchema =>
      'Hay una base de eventos más nueva que esta versión no sabe leer: actualiza PKArkTools.';

  @override
  String get eventsNew => 'Nuevo';

  @override
  String eventsNewCount(int count) {
    return '$count nuevos desde la última vez';
  }

  @override
  String get shadowMarkChip => 'Pokémon oscuro';

  @override
  String get shadowMarkTooltip =>
      'Pokémon oscuro: tiene el corazón cerrado. Hay que purificarlo en Colosseum o XD antes de llevarlo a otro juego.';

  @override
  String get shadowPurifiedTooltip =>
      'Fue un Pokémon oscuro y ya está purificado: puede ir a otros juegos.';

  @override
  String shadowHeartProgress(String max, String percent, String value) {
    return 'Corazón abierto: $percent % (medidor $value / $max)';
  }

  @override
  String shadowHeartUnknown(String value) {
    return 'Medidor de corazón: $value';
  }

  @override
  String get navCompetitive => 'Competitivo';

  @override
  String get navCompetitiveShort => 'Combate';

  @override
  String compSubtitle(String formatName) {
    return 'Pokémon Champions · $formatName';
  }

  @override
  String compRegulationUntil(String code, String date, String next) {
    return 'Regulación $code · hasta el $date · siguiente: $next';
  }

  @override
  String compRegulationEnded(String code, String date) {
    return 'La regulación $code terminó el $date: buscando los datos de la nueva…';
  }

  @override
  String get compFormatDesc =>
      'Regulación vigente, reglas, Pokémon permitidos y cuáles de tus partidas valen.';

  @override
  String get compStatsTitle => 'Calculadora de estadísticas';

  @override
  String get compStatsDesc =>
      'Estadísticas finales con las reglas de Champions (nivel 50, puntos de estadística).';

  @override
  String get compDamageTitle => 'Calculadora de daño';

  @override
  String get compDamageDesc =>
      'Rango de daño, probabilidad de KO y texto para compartir.';

  @override
  String get compTeamsTitle => 'Mis equipos';

  @override
  String get compTeamsDesc =>
      'Equipos guardados en tu Arca (Competitive/Teams/), con validación de la regulación.';

  @override
  String get compShowdownTitle => 'Showdown';

  @override
  String get compShowdownDesc =>
      'Comprueba un equipo pegado de Showdown o exporta el de una partida.';

  @override
  String get compShowdownCheck => 'Comprobar';

  @override
  String compShowdownPasteHint(String formatName) {
    return 'Pega un equipo de Pokémon Showdown (nombres en inglés) para ver si vale en $formatName.';
  }

  @override
  String get compShowdownAllowed => 'Permitido';

  @override
  String compShowdownLevel(String cap, String level) {
    return 'Nivel $level: se ajusta a $cap.';
  }

  @override
  String get compShowdownExportTitle => 'Exportar el equipo de una partida';

  @override
  String get compShowdownImportHint =>
      'Para importar a una partida, ábrela en el Arca y usa «Importar de Showdown».';

  @override
  String get compTeamOk => 'El equipo cumple las reglas del formato.';

  @override
  String get compSpecies => 'Especie';

  @override
  String get compSoon => 'Próximamente';

  @override
  String get compNoMega => 'Sin Mega';

  @override
  String get compStatPoints => 'Puntos (SP)';

  @override
  String compSpTotal(int max, int used) {
    return 'Puntos: $used / $max';
  }

  @override
  String compChampionsRules(int perStat, int total) {
    return 'Champions: nivel 50, IVs al máximo y puntos de estadística en lugar de EVs (hasta $perStat por estadística, $total en total).';
  }

  @override
  String get compLoadFromArk => 'Cargar de mis Pokémon';

  @override
  String get compPasteShowdown => 'Pegar de Showdown';

  @override
  String get compFromArkNote =>
      'Se pasa a las reglas de Champions: los EVs se convierten en los puntos que dan la misma estadística a nivel 50 (no es la conversión oficial de HOME).';

  @override
  String get compAttacker => 'Atacante';

  @override
  String get compDefender => 'Defensor';

  @override
  String get compLoadFromTeams => 'Mis equipos';

  @override
  String get compLoadFromArkShort => 'Mis Pokémon';

  @override
  String get compNoTeamsToLoad =>
      'Aún no tienes equipos guardados con Pokémon.';

  @override
  String get compField => 'Campo y condiciones';

  @override
  String get compStages => 'Cambios de estadísticas';

  @override
  String compSpShort(int n) {
    return 'Pts $n';
  }

  @override
  String get compSwap => 'Intercambiar';

  @override
  String get compStatus => 'Estado';

  @override
  String get compStatusNone => 'Ninguno';

  @override
  String get compStatusBurn => 'Quemado';

  @override
  String get compStatusPar => 'Paralizado';

  @override
  String get compStatusPoison => 'Envenenado';

  @override
  String get compStatusSleep => 'Dormido';

  @override
  String get compHp => 'PS';

  @override
  String get compMove => 'Movimiento';

  @override
  String get compDoubles => 'Dobles';

  @override
  String get compSingles => 'Individuales';

  @override
  String get compWeather => 'Clima';

  @override
  String get compTerrain => 'Campo';

  @override
  String get compNone => 'Ninguno';

  @override
  String get compSun => 'Sol';

  @override
  String get compRain => 'Lluvia';

  @override
  String get compSand => 'Tormenta de arena';

  @override
  String get compSnow => 'Nieve';

  @override
  String get compElectricTerrain => 'Eléctrico';

  @override
  String get compGrassyTerrain => 'De Hierba';

  @override
  String get compPsychicTerrain => 'Psíquico';

  @override
  String get compMistyTerrain => 'De Niebla';

  @override
  String get compCrit => 'Crítico';

  @override
  String get compSpread => 'A varios objetivos';

  @override
  String get compHelpingHand => 'Refuerzo';

  @override
  String get compReflect => 'Reflejo';

  @override
  String get compLightScreen => 'Pantalla de Luz';

  @override
  String get compAuroraVeil => 'Velo Aurora';

  @override
  String get compPickMove => 'Elige un movimiento.';

  @override
  String get compNoEffect => 'No le afecta';

  @override
  String get compNoKo => 'Sin KO';

  @override
  String compKoGuaranteed(String ko) {
    return '$ko asegurado';
  }

  @override
  String compKoChance(String chance, String ko) {
    return '$chance % de $ko';
  }

  @override
  String compDamageRange(int hp, int max, int min) {
    return '$min–$max de $hp PS';
  }

  @override
  String compHits(int count) {
    return '$count golpes';
  }

  @override
  String get compHitsVariable => '2–5 golpes (35/35/15/15 %)';

  @override
  String get compRolls => 'Tiradas';

  @override
  String compNotConsidered(String what) {
    return 'No se tiene en cuenta: $what.';
  }

  @override
  String get compDamageLimits =>
      'Mecánicas de Pokémon Showdown (mod Champions). El KO no cuenta curaciones, Banda Focus ni daño residual.';

  @override
  String get compUseInDamage => 'Usar en la calculadora de daño';

  @override
  String get compCalcDamage => 'Calcular daño';

  @override
  String get compImport => 'Importar';

  @override
  String get compImportJson => 'Importar un .json';

  @override
  String get compExportJson => 'Exportar .json';

  @override
  String get compNewTeam => 'Nuevo equipo';

  @override
  String compTeamsWhere(String dir) {
    return 'Se guardan en tu Arca, en $dir/ (con la copia de seguridad del resto). Nunca se envían a ningún sitio.';
  }

  @override
  String get compNoTeams => 'Todavía no hay equipos.';

  @override
  String compMembersNotAllowed(int count) {
    return '$count ya no se permiten en la regulación vigente';
  }

  @override
  String compMemberNotAllowed(String code) {
    return 'No permitido en la regulación $code';
  }

  @override
  String compCopyOf(String name) {
    return '$name (copia)';
  }

  @override
  String compDeleteTeam(String name) {
    return '¿Borrar «$name»?';
  }

  @override
  String get compRename => 'Renombrar';

  @override
  String get compDuplicate => 'Duplicar';

  @override
  String get compTeamUnreadable => 'No se puede leer: no se toca.';

  @override
  String get compTeamsNoFolder =>
      'Los equipos se guardan en la carpeta del Arca y todavía no hay ninguna elegida. Elígela en Ajustes.';

  @override
  String get compChooseFolder => 'Elegir carpeta';

  @override
  String get compTeamName => 'Nombre del equipo';

  @override
  String get compTeamSaved => 'Equipo guardado.';

  @override
  String get compTeamSaveFailed => 'No se pudo guardar:';

  @override
  String get compUnsavedTeam => 'Hay cambios sin guardar.';

  @override
  String get compDiscard => 'Descartar';

  @override
  String get compSave => 'Guardar';

  @override
  String get compRemoveMember => 'Quitar';

  @override
  String get compNewMember => 'Nuevo';

  @override
  String get compAddMember => 'Añadir Pokémon';

  @override
  String get rtEntryTitle => 'Mi seguimiento';

  @override
  String get rtEntrySub =>
      'Sigue las cintas de tus propios Pokémon, aunque cambien de partida.';

  @override
  String get rtTitle => 'Mi seguimiento de cintas';

  @override
  String get rtEmpty =>
      'Aún no sigues ningún Pokémon. Añade uno de tus saves y verás qué cinta le toca y dónde conseguirla.';

  @override
  String get rtAdd => 'Añadir de mis saves';

  @override
  String get rtPickTitle => 'Elige un Pokémon de tus saves';

  @override
  String get rtPickSearch => 'Buscar por nombre, apodo o entrenador';

  @override
  String get rtPickNone =>
      'No hay Pokémon con guía de cintas que puedas añadir.';

  @override
  String get rtTrack => 'Seguir';

  @override
  String get rtTrackIts => 'Seguir sus cintas';

  @override
  String get rtTracking => 'Siguiendo';

  @override
  String get rtStop => 'Dejar de seguir';

  @override
  String get rtStopped => 'Ya no sigues este Pokémon.';

  @override
  String get rtAdded => 'Ahora sigues este Pokémon.';

  @override
  String get rtSaveFailed => 'No se pudo guardar el seguimiento:';

  @override
  String get rtNoFolder =>
      'El seguimiento se guarda en la carpeta del Arca y aún no hay ninguna elegida. Elígela en Ajustes.';

  @override
  String rtWhere(String path) {
    return 'Se guarda en $path';
  }

  @override
  String rtNow(String game, String place) {
    return '$game · $place';
  }

  @override
  String rtProgress(int have, int possible, int percent) {
    return '$have de $possible cintas posibles · $percent %';
  }

  @override
  String rtNext(String ribbon) {
    return 'Siguiente: $ribbon';
  }

  @override
  String rtNextAt(String game) {
    return 'en $game';
  }

  @override
  String get rtDone => 'Ya tiene todas las cintas que aún puede ganar.';

  @override
  String get rtNotFound => 'No encontrado en tus saves';

  @override
  String get rtNotFoundHint =>
      'Sigue en tu lista; reaparecerá cuando vuelva a estar en alguno de tus saves.';

  @override
  String get rtTabGrid => 'Cuadrícula';

  @override
  String get rtTabRoute => 'Ruta';

  @override
  String rtGen(int n) {
    return 'Generación $n';
  }

  @override
  String get rtHas => 'Tiene';

  @override
  String get rtMissing => 'Le falta';

  @override
  String get rtImpossible => 'Imposible';

  @override
  String rtLegend(int have, int missing, int impossible) {
    return '$have tiene · $missing faltan · $impossible imposibles';
  }

  @override
  String get rtReasonEvent => 'Solo en eventos o repartos.';

  @override
  String get rtReasonClosed => 'Dependía de un servicio en línea ya cerrado.';

  @override
  String rtReasonUnreachable(String games) {
    return 'Solo en $games, adonde ya no puede ir.';
  }

  @override
  String get rtHere => 'Está aquí';

  @override
  String get rtPassed => 'Ya pasó';

  @override
  String rtEarnedHere(int have, int possible) {
    return '$have de $possible cintas aquí';
  }

  @override
  String rtThen(String link) {
    return 'Para seguir: $link';
  }

  @override
  String get rtLinkPalPark => 'Parque Compi (solo ida)';

  @override
  String get rtLinkPokeTransfer => 'Pokétransfer (solo ida)';

  @override
  String get rtLinkBank => 'Poké Transporter y Banco (solo ida)';

  @override
  String get rtLinkBankToHome => 'Del Banco a HOME (solo ida)';

  @override
  String get rtLinkVc => 'Poké Transporter desde Consola Virtual (solo ida)';

  @override
  String get rtLinkOneWayHome => 'Pokémon HOME (solo ida)';

  @override
  String get rtLinkHome => 'Pokémon HOME (ida y vuelta)';

  @override
  String get rtLinkTrade => 'Intercambio (ida y vuelta)';

  @override
  String get compCoverageTitle => 'Cobertura y debilidades';

  @override
  String get compCoverageEmpty =>
      'Añade Pokémon al equipo para ver su cobertura.';

  @override
  String get compCoverageDefense => 'Defensa por tipo';

  @override
  String compCoverageDefenseHelp(String reg) {
    return 'Daño que recibe cada miembro de cada tipo (regulación $reg); con las habilidades que lo cambian.';
  }

  @override
  String get compCoverageWeak => 'Déb.';

  @override
  String get compCoverageResist => 'Res.';

  @override
  String get compCoverageAbilityNote =>
      '* cambiado por la habilidad (o el objeto): mantén pulsado para verlo.';

  @override
  String get compCoverageOffense => 'Cobertura ofensiva';

  @override
  String get compCoverageOffenseHelp =>
      'Tipos que los movimientos de ataque del equipo golpean supereficaz (contra un solo tipo).';

  @override
  String get compCoverageNoMoves => 'Los miembros aún no tienen movimientos.';

  @override
  String get compCoverageAll => 'El equipo golpea supereficaz a los 18 tipos.';

  @override
  String compCoverageMissing(int n) {
    return 'Sin movimientos supereficaces contra $n tipos:';
  }

  @override
  String get compSpeedTitle => 'Orden de velocidad';

  @override
  String get compSpeedDesc =>
      'Quién se mueve antes a nivel 50: mínima, neutra y máxima, con Pañuelo Elegido, Viento Afín, Espacio Raro y parálisis.';

  @override
  String get compSpeedHelp =>
      'Nivel 50, regulación vigente. Mín: 0 puntos y naturaleza que baja la Velocidad. Neutra: 32 puntos y naturaleza neutra. Máx: 32 puntos y naturaleza que la sube.';

  @override
  String get compSpeedTrickRoom => 'Espacio Raro';

  @override
  String get compSpeedScarf => 'Pañuelo Elegido ×1,5';

  @override
  String get compSpeedTailwind => 'Viento Afín ×2';

  @override
  String get compSpeedParalysis => 'Parálisis ×½';

  @override
  String get compSpeedTogglesNote =>
      'Pañuelo, Viento Afín y parálisis se aplican al Pokémon elegido; Espacio Raro invierte el orden.';

  @override
  String get compSpeedPick => 'Compara un Pokémon';

  @override
  String get compSpeedFromTeam => 'De mis equipos';

  @override
  String get compSpeedClear => 'Quitar';

  @override
  String get compSpeedCompareWith => 'Compararlo con la velocidad…';

  @override
  String get compSpeedMin => 'Mín';

  @override
  String get compSpeedNeutral => 'Neutra';

  @override
  String get compSpeedMax => 'Máx';

  @override
  String get compSpeedSelMax => 'Máx: 32 puntos y naturaleza +Vel';

  @override
  String get compSpeedSelTeam => 'Velocidad real del miembro del equipo';

  @override
  String compSpeedBefore(int n) {
    return 'Se mueven antes que tú ($n)';
  }

  @override
  String compSpeedTie(int n) {
    return 'Empatan contigo ($n)';
  }

  @override
  String compSpeedAfter(int n) {
    return 'Te mueves antes que ellos ($n)';
  }

  @override
  String compSpeedListTitle(int n) {
    return 'De más rápido a más lento ($n)';
  }

  @override
  String compSpeedListTitleTr(int n) {
    return 'Con Espacio Raro: de más lento a más rápido ($n)';
  }

  @override
  String eventMarkTooltip(String name) {
    return 'Evento: $name';
  }

  @override
  String get gsTitle => 'Buscar en todas mis partidas';

  @override
  String get gsSpeciesHint => 'Especie o número';

  @override
  String get gsForm => 'Forma';

  @override
  String get gsAnyForm => 'Cualquier forma';

  @override
  String get gsEvent => 'Evento';

  @override
  String get gsShadow => 'Oscuro';

  @override
  String get gsLevelMin => 'Nivel desde';

  @override
  String get gsLevelMax => 'Nivel hasta';

  @override
  String get gsAnyItem => 'Cualquier objeto';

  @override
  String get gsRibbon => 'Cinta';

  @override
  String get gsAnyRibbon => 'Cualquier cinta';

  @override
  String gsResults(int count) {
    return '$count Pokémon';
  }

  @override
  String gsAllCount(int count) {
    return '$count Pokémon en tus partidas';
  }

  @override
  String gsMore(int count) {
    return '+$count más: afina la búsqueda';
  }

  @override
  String get gsNoSaves => 'Aún no hay partidas en el Arca.';

  @override
  String get dexCombinedTitle => 'Todas mis partidas';

  @override
  String dexCombinedBody(int count) {
    return 'Suma la copia más reciente de cada una de tus $count partidas.';
  }

  @override
  String get dexCombinedSpecies => 'Especies';

  @override
  String get dexCombinedForms => 'Formas';

  @override
  String get dexCombinedShowMissing => 'Ver las que faltan';

  @override
  String eventMatchesCard(String name) {
    return 'Coincide con la carta oficial: $name';
  }

  @override
  String get eventOpenExplorer => 'Abrir el explorador de eventos';

  @override
  String stBst(String n) {
    return 'Total de base: $n';
  }

  @override
  String stSpeedPct(String p) {
    return 'Más rápido que el $p % de la regulación';
  }

  @override
  String stCounter(String used, String max, String left) {
    return '$used / $max · quedan $left';
  }

  @override
  String get stPresetFast => 'Atacante rápido';

  @override
  String get stPresetTank => 'Tanque';

  @override
  String get stPresetBalanced => 'Equilibrado';

  @override
  String get stPresetReset => 'Reiniciar';

  @override
  String get stNatureHint =>
      'Toca una estadística para ↑ (verde) y otra para ↓ (rojo). Los PS no cambian.';

  @override
  String get stNatureClassic => 'Naturaleza (lista clásica)';

  @override
  String get stBarsLegend => 'Claro: base · Color: final a nivel 50';

  @override
  String get stModifiers => 'Modificadores';

  @override
  String get stScarf => 'Pañuelo Elegido';

  @override
  String get stVest => 'Chaleco Asalto';

  @override
  String get stEviolite => 'Mineral Evolutivo';

  @override
  String get stStages => 'Cambios de estadística';

  @override
  String get stTargets => 'Objetivos';

  @override
  String get stTargetsHelp =>
      'Combínalos: se busca el reparto con menos puntos que los cumple todos.';

  @override
  String get stAddTarget => 'Añadir objetivo';

  @override
  String get stOutspeed => 'Superar en velocidad';

  @override
  String get stSurvive => 'Aguantar un ataque';

  @override
  String get stKo => 'Debilitar a un rival';

  @override
  String get stRemove => 'Quitar';

  @override
  String get stRival => 'Rival';

  @override
  String get stAttacker => 'Atacante';

  @override
  String get stSpreadLabel => 'Reparto';

  @override
  String get stSpreadMax => 'Máximo (32 + naturaleza)';

  @override
  String get stSpreadNeutral => 'Neutro (32)';

  @override
  String get stSpreadNone => 'Sin puntos';

  @override
  String get stSpreadBuild => 'Set del equipo';

  @override
  String get stRefLabel => 'Velocidad del rival';

  @override
  String get stRefMin => 'Mínima';

  @override
  String get stRefNeutral0 => 'Neutra, 0 puntos';

  @override
  String get stRefNeutral32 => 'Neutra, 32 puntos';

  @override
  String get stRefMax => 'Máxima (32 + naturaleza)';

  @override
  String get stRefExact => 'Número exacto';

  @override
  String get stRefBuild => 'La del miembro del equipo';

  @override
  String get stExactSpeed => 'Velocidad exacta';

  @override
  String get stMyScarf => 'Mi Pañuelo';

  @override
  String get stMyTailwind => 'Mi Viento Afín';

  @override
  String get stRivalScarf => 'Su Pañuelo';

  @override
  String get stRivalTailwind => 'Su Viento Afín';

  @override
  String get stTrickRoom => 'Espacio Raro (ser más lento)';

  @override
  String get stIntimidate => 'Intimidación';

  @override
  String get stReq => 'Requisito';

  @override
  String get stAlways => 'Siempre (16/16)';

  @override
  String get stFifteen => '15 de 16';

  @override
  String get stOhko => 'KO de un golpe';

  @override
  String get stTwoHit => 'KO en 2 golpes';

  @override
  String get stPickFromTeams => 'Elegir de Mis equipos';

  @override
  String stOutspeedOk(String n, String mine, String rival) {
    return '$n puntos de Velocidad ($mine frente a $rival)';
  }

  @override
  String stTrickOk(String mine, String rival, String n) {
    return 'Más lento: $mine frente a $rival (hasta $n puntos de Velocidad)';
  }

  @override
  String stOutspeedNo(String mine, String rival) {
    return 'No alcanza: con 32 puntos llegas a $mine y el rival tiene $rival';
  }

  @override
  String stTrickNo(String mine, String rival) {
    return 'No eres más lento: con 0 puntos tienes $mine frente a $rival';
  }

  @override
  String stSuggest(String opts) {
    return 'Prueba con $opts';
  }

  @override
  String get stFixNature => 'naturaleza + Vel';

  @override
  String stFixPoints(String opts, String n) {
    return '$opts ($n puntos)';
  }

  @override
  String stSurviveOk(String hp, String def, String stat, String total) {
    return '$hp PS + $def $stat ($total puntos)';
  }

  @override
  String stSurviveNo(String stat, String min, String max) {
    return 'No alcanza: con 32 PS y 32 $stat recibes $min–$max %';
  }

  @override
  String stKoOk(String n, String stat) {
    return '$n puntos de $stat';
  }

  @override
  String stKoNo(String min, String max) {
    return 'No alcanza: con 32 puntos hace $min–$max %';
  }

  @override
  String get stNoMove => 'Elige un movimiento que haga daño.';

  @override
  String stAllMet(String total, String left) {
    return 'Todo se cumple con $total puntos (quedan $left).';
  }

  @override
  String stFail(String max) {
    return 'Ningún reparto cumple todo con $max puntos.';
  }

  @override
  String stImpossible(String names) {
    return 'No se puede cumplir ni con 32 puntos: $names';
  }

  @override
  String stConflict(String max, String names) {
    return 'Juntos necesitan más de $max puntos. Sin uno de estos sí caben: $names';
  }

  @override
  String get stApply => 'Aplicar reparto';

  @override
  String get stSaveTeam => 'Guardar en Mis equipos';

  @override
  String get stCompare => 'Comparar A/B';

  @override
  String get stCopyShowdown => 'Copiar formato Showdown';

  @override
  String stAddToTeam(String team) {
    return 'Añadir a $team';
  }

  @override
  String stUpdateIn(String name, String team) {
    return 'Actualizar a $name en $team';
  }

  @override
  String stTeamFull(String team) {
    return '$team (completo)';
  }

  @override
  String stSavedIn(String team) {
    return 'Guardado en $team';
  }

  @override
  String get stNoTeamFolder =>
      'Elige primero la carpeta del Arca para guardar equipos.';

  @override
  String get stCompareA => 'A (fijado)';

  @override
  String get stCompareB => 'B (ahora)';

  @override
  String get stCompareHint =>
      'Fija el reparto actual como A, cambia puntos o naturaleza y compáralos.';

  @override
  String get stPin => 'Fijar como A';

  @override
  String get stClose => 'Cerrar';

  @override
  String get originSymbolPentagon => 'Pentágono';

  @override
  String get originSymbolAlola => 'Símbolo de Alola';

  @override
  String get originSymbolGameBoy => 'Símbolo de Game Boy';

  @override
  String get originSymbolGo => 'Símbolo GO';

  @override
  String get originSymbolLetsGo => 'Símbolo de Let\'s Go';

  @override
  String get originSymbolGalar => 'Símbolo de Galar';

  @override
  String get originSymbolSinnoh => 'Símbolo de Sinnoh';

  @override
  String get originSymbolHisui => 'Símbolo de Hisui';

  @override
  String get originSymbolPaldea => 'Símbolo de Paldea';

  @override
  String get originSymbolLuminalia => 'Símbolo de Luminalia';

  @override
  String get originTipPentagon =>
      'Pentágono: el Pokémon se capturó o crió en Pokémon X/Y o Rubí Omega/Zafiro Alfa (6.ª generación).';

  @override
  String get originTipAlola =>
      'Símbolo de Alola: origen en Sol/Luna o Ultrasol/Ultraluna.';

  @override
  String get originTipGameBoy =>
      'Símbolo de Game Boy: viene de un juego de Game Boy de la Consola Virtual (Rojo, Verde, Azul, Amarillo, Oro, Plata o Cristal) y se transfirió a un juego posterior.';

  @override
  String get originTipGo => 'Símbolo GO: el Pokémon se capturó en Pokémon GO.';

  @override
  String get originTipLetsGo =>
      'Símbolo de Let\'s Go: origen en Let\'s Go, Pikachu! / Eevee!. Solo se ve tras transferirlo a otro juego, no dentro del propio Let\'s Go.';

  @override
  String get originTipGalar =>
      'Símbolo de Galar: origen en Espada/Escudo. En Espada/Escudo también se ve en Pokémon de Sinnoh, Hisui o Paldea mientras están ahí.';

  @override
  String get originTipSinnoh =>
      'Símbolo de Sinnoh: origen en Diamante Brillante / Perla Reluciente.';

  @override
  String get originTipHisui =>
      'Símbolo de Hisui: origen en Leyendas Pokémon: Arceus.';

  @override
  String get originTipPaldea =>
      'Símbolo de Paldea: origen en Escarlata/Púrpura.';

  @override
  String get originTipLuminalia =>
      'Símbolo de Luminalia: origen en Leyendas Pokémon: Z-A.';

  @override
  String originChipText(String symbol, String game) {
    return '$symbol · $game';
  }

  @override
  String originGameVc(String game) {
    return '$game (Consola Virtual)';
  }

  @override
  String get battleReadyChip => 'Listo para combatir';

  @override
  String get battleReadyTip =>
      'Listo para combatir: este Pokémon puede usarse en combates de Espada/Escudo (estrella de ocho puntas). No es un símbolo regional.';

  @override
  String get stSpEditTitle => 'Puntos de la estadística';

  @override
  String stSpRange(int nMax) {
    return 'Entre 0 y $nMax';
  }

  @override
  String get compTopTitle => 'Top (meta actual)';

  @override
  String get compTopDesc =>
      'Los 50 Pokémon más usados, los mejores equipos y los equipos ganadores de los últimos torneos de la regulación vigente.';

  @override
  String get topTabPokemon => 'Pokémon';

  @override
  String get topTabTeams => 'Equipos';

  @override
  String get topTabWinners => 'Ganadores';

  @override
  String topNoData(String reg) {
    return '$reg acaba de empezar: el uso aparece cuando se jueguen torneos. Los datos se descargan solos cuando están publicados.';
  }

  @override
  String topNoSection(String reg) {
    return 'Esta sección aún no tiene datos para $reg.';
  }

  @override
  String topAttrUsage(String month, String reg) {
    return 'Datos: Smogon usage stats, $month (VGC $reg, jugadores de 1630+)';
  }

  @override
  String topAttrTeams(String from, int nPlayers, String reg, String to) {
    return 'Datos: Limitless VGC, torneos de $reg del $from al $to (mínimo $nPlayers jugadores). Solo equipos con puesto de Top 8.';
  }

  @override
  String topAttrEvents(int nPlayers, String reg) {
    return 'Datos: Limitless VGC, últimos torneos de $reg (mínimo $nPlayers jugadores).';
  }

  @override
  String topTournament(String date, String name) {
    return 'Torneo: $name, $date';
  }

  @override
  String topPlayers(int nPlayers) {
    return '$nPlayers jugadores';
  }

  @override
  String get topPlace1 => '1.º';

  @override
  String get topPlace2 => '2.º';

  @override
  String get topPlaceTop4 => 'Top 4';

  @override
  String get topPlaceTop8 => 'Top 8';

  @override
  String get topSecAbilities => 'Habilidades';

  @override
  String get topSecItems => 'Objetos';

  @override
  String get topSecMoves => 'Movimientos';

  @override
  String get topSecSpreads => 'Repartos de puntos';

  @override
  String get topUseDamage => 'Usar en la calculadora de daño';

  @override
  String get topOpenStats => 'Abrir en la calculadora de estadísticas';

  @override
  String get topCopyTeam => 'Copiar a Mis equipos';

  @override
  String get topImportTeam => 'Importar a Mis equipos';

  @override
  String get topNoFolder =>
      'Elige primero una carpeta del Arca para guardar equipos.';

  @override
  String topSaved(String name) {
    return 'Guardado en Mis equipos: $name';
  }

  @override
  String topSetNotInChampions(int nSkipped) {
    return '$nSkipped sets no existen en Champions y se omiten.';
  }

  @override
  String topAttrUsageTournaments(
    String reg,
    int nTournaments,
    int nTeams,
    String date,
  ) {
    return 'Uso en torneos de $reg (Limitless VGC), $nTournaments torneos · $nTeams equipos · actualizado $date';
  }

  @override
  String get topUsageEarlyNote =>
      'Al principio de una regulación las cifras cambian rápido.';

  @override
  String get topSecNatures => 'Naturalezas';

  @override
  String get topSourceNote => 'Los nombres vienen de la fuente, en inglés.';

  @override
  String get compSpCapped =>
      'Puntos limitados a 32 por estadística y 66 en total.';

  @override
  String compSpLeft(int n) {
    return 'Quedan $n';
  }

  @override
  String get setsTitle => 'Sets sugeridos';

  @override
  String get setsLoad => 'Cargar set sugerido';

  @override
  String get setsApply => 'Aplicar';

  @override
  String setsUsedTournaments(String pct, String reg) {
    return 'En el $pct% de los equipos de torneo $reg · Limitless VGC';
  }

  @override
  String setsUsedSmogon(String pct, String reg, String month) {
    return '$pct% de uso en $reg · Smogon $month';
  }

  @override
  String setsShareTeams(int teams, String pct) {
    return '$teams equipos · $pct% de los que lo llevan';
  }

  @override
  String setsShareSpread(String pct) {
    return '$pct% de los usos tiene este reparto';
  }

  @override
  String get setsComposite =>
      'Lo más común de cada campo (ninguna combinación completa se repite)';

  @override
  String setsNoData(String reg) {
    return 'Aún no hay sets sugeridos para la regulación $reg: aparecerán en cuanto haya torneos o estadísticas de uso suficientes.';
  }

  @override
  String setsNoneForMon(String reg) {
    return 'Sin sets sugeridos para este Pokémon en $reg: muy pocos equipos lo llevan.';
  }

  @override
  String get setsApplied => 'Set aplicado.';

  @override
  String setsAppliedPartial(int n) {
    return 'Set aplicado, pero $n elementos no valen para este Pokémon en Champions y se omitieron.';
  }

  @override
  String get setsPointsKept =>
      'Este set no trae reparto de puntos: se conservan los actuales.';

  @override
  String get setsNotAllowed =>
      'Este Pokémon no está permitido en la regulación vigente.';

  @override
  String get setsPoints => 'Puntos';

  @override
  String get setsUndo => 'Deshacer';

  @override
  String setsUsagePct(String pct) {
    return '$pct%';
  }

  @override
  String get setsMostCommon => 'Lo más común';

  @override
  String get setsRoleScarf => 'Atacante Pañuelo Elección';

  @override
  String get setsRoleTrickRoom => 'Activa Espacio Raro';

  @override
  String get setsRoleFakeOut => 'Apoyo Sorpresa';

  @override
  String get setsRoleSetup => 'Barrido con mejoras';

  @override
  String get setsRoleGlass => 'Cañón de cristal';

  @override
  String get setsRoleBulky => 'Apoyo resistente';

  @override
  String get setsRoleTank => 'Tanque / pivote';

  @override
  String get setsRoleBalanced => 'Atacante equilibrado';

  @override
  String compMegaAbility(String name) {
    return '✦ Al megaevolucionar: $name';
  }

  @override
  String compAbilityToMega(String base, String mega) {
    return '$base → $mega (Mega)';
  }

  @override
  String compAbilityMegaOnly(String mega) {
    return '$mega (Mega)';
  }

  @override
  String get navPaseo => 'PokéWalker';

  @override
  String get pwTitle => 'PokéWalker';

  @override
  String get pwSubtitle =>
      'Lleva un Pokémon de tu HeartGold o SoulSilver de paseo, como con el Pokéwalker: caminas con el teléfono y al volver todo se guarda como una copia nueva.';

  @override
  String get pwNew => 'Nuevo paseo';

  @override
  String get pwActive => 'Paseos en curso';

  @override
  String get pwFinished => 'Paseos entregados';

  @override
  String get pwNoWalks =>
      'Aún no hay paseos. Empieza uno con una partida de HeartGold o SoulSilver del Arca.';

  @override
  String get pwNoHgss =>
      'No hay partidas de HeartGold ni SoulSilver en el Arca. Importa una para pasear.';

  @override
  String get pwDesktopNote =>
      'Este dispositivo no cuenta pasos. Aquí puedes ver, seguir y entregar un paseo; para caminar, empieza el paseo en tu iPhone o Android (el Arca lo sincroniza).';

  @override
  String get pwNetworkNote =>
      'El Arca está en una carpeta de red y es de solo lectura: no se puede empezar ni guardar un paseo.';

  @override
  String pwUnreadable(int n) {
    return '$n archivos de Pokewalker/ no se pudieron leer (no se tocan).';
  }

  @override
  String get pwSteps => 'PASOS';

  @override
  String get pwWatts => 'VATIOS';

  @override
  String pwNextWatt(int n) {
    return 'Próximo vatio en $n pasos';
  }

  @override
  String get pwRate => '20 pasos = 1 W';

  @override
  String get pwExp => 'EXP';

  @override
  String get pwCaptures => 'Capturas';

  @override
  String get pwItems => 'Objetos';

  @override
  String get pwRadar => 'Pokéradar · 10 W';

  @override
  String get pwDowse => 'Buscar objetos · 3 W';

  @override
  String get pwNeedWatts => 'Faltan vatios: camina un poco más.';

  @override
  String get pwCapturesFull => 'Ya llevas 3 capturas: es el máximo por paseo.';

  @override
  String get pwItemsFull => 'Ya llevas 3 objetos: es el máximo por paseo.';

  @override
  String pwStepsSource(String source) {
    return 'Los pasos vienen del podómetro del teléfono ($source) desde que empezó el paseo.';
  }

  @override
  String get pwSourceHealthKit => 'Salud en iPhone';

  @override
  String get pwSourceSensor => 'contador de pasos de Android';

  @override
  String get pwSourceNone => 'este dispositivo no cuenta pasos';

  @override
  String get pwBackground =>
      'La app no necesita estar abierta: al volver a ella suma los pasos que contó el teléfono.';

  @override
  String get pwReturn => 'Volver a la partida';

  @override
  String get pwSave => 'Partida';

  @override
  String get pwPokemon => 'Pokémon que sale a pasear';

  @override
  String get pwRoute => 'Ruta';

  @override
  String get pwStart => 'Empezar el paseo';

  @override
  String get pwSetupNote =>
      'Solo partidas de HGSS. El Pokémon sale de la copia del Arca; la partida original no se toca.';

  @override
  String get pwChoosePokemon => 'Elegir Pokémon';

  @override
  String get pwSearchPokemon => 'Buscar Pokémon';

  @override
  String get pwChangeCopy => 'Otra copia';

  @override
  String get pwChooseCopy => 'Elegir copia de la partida';

  @override
  String pwCopyOf(String date) {
    return 'Copia del $date';
  }

  @override
  String pwWattsSaved(String w) {
    return '$w vatios guardados';
  }

  @override
  String get pwRouteFree => 'Desde 0 W';

  @override
  String pwRouteWatts(String w) {
    return '$w W';
  }

  @override
  String pwRouteWattsDex(String w) {
    return '$w W + Pokédex Nacional';
  }

  @override
  String get pwRouteEvent => 'Solo por evento';

  @override
  String get pwRouteLocked => 'Bloqueada';

  @override
  String get pwWalkerBusy => 'Este Pokémon ya está de paseo.';

  @override
  String get pwNeedSave => 'Elige una partida.';

  @override
  String pwLoadFailed(String error) {
    return 'No se pudo leer la copia: $error';
  }

  @override
  String pwStartFailed(String error) {
    return 'No se pudo empezar el paseo: $error';
  }

  @override
  String get pwPermTitle => 'Contar tus pasos';

  @override
  String get pwPermBodyIos =>
      'Para que el paseo avance, PKArkTools necesita LEER tus pasos de la app Salud. Solo lee los pasos: no escribe en Salud ni envía nada a ningún sitio.';

  @override
  String get pwPermBodyAndroid =>
      'Para que el paseo avance, PKArkTools necesita LEER el contador de pasos del teléfono (permiso «Actividad física»). Solo lee los pasos: no necesita ninguna otra app ni envía nada a ningún sitio.';

  @override
  String get pwPermContinue => 'Continuar';

  @override
  String get pwPermNotNow => 'Ahora no';

  @override
  String get pwPermDenied =>
      'Sin permiso para leer pasos no se puede caminar. El resto de PKArkTools sigue igual. Puedes darlo en los ajustes del sistema (Permisos → Actividad física, o Salud → Pasos) y reintentar.';

  @override
  String get pwPermDeniedShort =>
      'Sin permiso para leer pasos: el paseo no avanza.';

  @override
  String get pwRetry => 'Reintentar';

  @override
  String get pwNoPedometer =>
      'Este dispositivo no tiene podómetro: no puede contar pasos.';

  @override
  String get pwNoStepsHintIos =>
      '¿No suben los pasos? Revisa Salud → Compartir → Apps → PKArkTools → Pasos.';

  @override
  String get pwNoStepsHintAndroid =>
      '¿No suben los pasos? Comprueba que PKArkTools tiene el permiso «Actividad física».';

  @override
  String get pwRadarTitle => 'Pokéradar';

  @override
  String get pwRadarHint => 'Un arbusto se movió. Toca el correcto.';

  @override
  String get pwRadarMissed =>
      'Tocaste otro arbusto: el Pokémon se asustó y huyó.';

  @override
  String pwWild(String name) {
    return '¡Un $name salvaje!';
  }

  @override
  String pwLevel(int n) {
    return 'Nv. $n';
  }

  @override
  String get pwActAttack => 'Atacar';

  @override
  String get pwActEvade => 'Esquivar';

  @override
  String get pwActCatch => 'Lanzar Poké Ball';

  @override
  String get pwHpWild => 'Salvaje';

  @override
  String get pwHpYou => 'Tu Pokémon';

  @override
  String pwCatchChance(String p) {
    return 'Probabilidad de captura ahora: $p %';
  }

  @override
  String pwEndCaught(String name) {
    return '¡Capturaste a $name!';
  }

  @override
  String get pwEndBrokeFree => 'El Pokémon salió de la Poké Ball y se fue.';

  @override
  String get pwEndFled => 'El Pokémon salvaje huyó.';

  @override
  String get pwEndWildFainted =>
      'El Pokémon salvaje se debilitó y no se pudo capturar.';

  @override
  String get pwEndWalkerFainted =>
      'Tu Pokémon se cansó y el combate terminó. Sigue de paseo.';

  @override
  String get pwRadarNote =>
      'Mismas especies, niveles y ataques especiales que la ruta del Pokéwalker original. Máximo 3 capturas por paseo.';

  @override
  String get pwBackToWalk => 'Volver al paseo';

  @override
  String get pwDowseTitle => 'Buscar objetos';

  @override
  String get pwDowseHint =>
      'Hay un objeto escondido en una de las 6 matas. Tienes 2 intentos.';

  @override
  String get pwNear => '¡Está cerca!';

  @override
  String get pwFar => 'Está lejos…';

  @override
  String pwFound(String name) {
    return '¡Encontraste $name!';
  }

  @override
  String get pwNotFound => 'No hubo suerte esta vez.';

  @override
  String get pwDowseNote =>
      '6 arbustos, 2 intentos y pistas «cerca / lejos». Máximo 3 objetos por paseo.';

  @override
  String get pwReturnTitle => 'Resumen del paseo';

  @override
  String pwLevelUp(String a, String b) {
    return 'Nv. $a → $b';
  }

  @override
  String pwExpGain(String x) {
    return '+$x EXP';
  }

  @override
  String pwFriendshipGain(int n) {
    return 'amistad +$n';
  }

  @override
  String pwNoLevelUp(String a) {
    return 'Nv. $a';
  }

  @override
  String pwToPc(String boxes) {
    return 'Al PC ($boxes)';
  }

  @override
  String pwBox(int n) {
    return 'Caja $n';
  }

  @override
  String get pwToBag => 'A la mochila';

  @override
  String get pwWattsForSave => 'Vatios para la partida';

  @override
  String get pwStepsTotal => 'Pasos del paseo';

  @override
  String get pwLegal => 'Legal';

  @override
  String get pwNotLegal => 'Revisar';

  @override
  String pwOriginWalker(String route) {
    return 'Origen: Pokéwalker · $route';
  }

  @override
  String pwNewRoutes(String names) {
    return 'Rutas nuevas desbloqueadas: $names';
  }

  @override
  String get pwSaveCopy => 'Guardar copia nueva en el Arca';

  @override
  String get pwSaveNote =>
      'Se crea una copia nueva de la partida con todo esto; la anterior queda en el historial. Luego la exportas a tu consola o emulador como siempre.';

  @override
  String get pwNewerCopy =>
      'La partida tiene copias más nuevas que la del inicio del paseo: se aplica sobre la última.';

  @override
  String get pwSaved => 'Copia nueva guardada en el Arca.';

  @override
  String pwSaveFailed(String error) {
    return 'No se pudo guardar la copia: $error';
  }

  @override
  String get pwOpenSave => 'Ver la partida';

  @override
  String get pwSaveMissing => 'La partida de este paseo ya no está en el Arca.';

  @override
  String get pwAlreadyReturned => 'Este paseo ya se entregó.';

  @override
  String get pwProblemNotHgss => 'La copia no es de HeartGold ni SoulSilver.';

  @override
  String get pwProblemReadOnly =>
      'La copia tiene datos dañados y está en solo lectura.';

  @override
  String get pwProblemOtherTrainer => 'La copia es de otro entrenador.';

  @override
  String get pwProblemWalkerMissing =>
      'El Pokémon que salió a pasear ya no está en la copia.';

  @override
  String get pwProblemNoBoxSpace =>
      'No hay huecos libres en las cajas del PC para las capturas. Haz sitio con el editor y vuelve a intentarlo.';

  @override
  String pwProblemNoPouch(String item) {
    return 'Este juego no tiene bolsillo para $item.';
  }

  @override
  String pwProblemPouchFull(String item, String pouch) {
    return 'La mochila no tiene sitio para $item (bolsillo $pouch). Haz sitio en el editor (Inventario) y vuelve a intentarlo.';
  }

  @override
  String get pwProblemAlreadyReturned => 'Este paseo ya se entregó.';

  @override
  String get pwInProgress => 'En curso';

  @override
  String get pwDelivered => 'Entregado';

  @override
  String pwWalkLine(String route, String steps, String watts) {
    return '$route · $steps pasos · $watts W';
  }

  @override
  String get pwOpenWalk => 'Abrir';

  @override
  String get pwWalkMissing => 'No se encontró este paseo.';

  @override
  String pwCaughtBy(String route) {
    return 'Capturado en $route';
  }

  @override
  String get pwFoundList => 'Objetos encontrados';

  @override
  String pwSaveError(String error) {
    return 'No se pudo guardar el paseo: $error';
  }

  @override
  String get pwOpenPaseo => 'PokéWalker';

  @override
  String get pwHgssOnly =>
      'Solo funciona con partidas de Pokémon HeartGold y SoulSilver.';

  @override
  String selCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n seleccionados',
      one: '1 seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get selClear => 'Cancelar la selección';

  @override
  String get selAddHint => 'Toca o arrastra para añadir más';

  @override
  String get selMoveToBox => 'Mover a caja';

  @override
  String get selDuplicate => 'Duplicar';

  @override
  String get selSendToSave => 'A otra partida';

  @override
  String get selShowdown => 'Exportar Showdown';

  @override
  String get selSort => 'Ordenar';

  @override
  String get selRelease => 'Liberar';

  @override
  String selEvolve(int n) {
    return 'Evolucionar los que puedan ($n)';
  }

  @override
  String get selMoveTitle => 'Mover a la caja…';

  @override
  String selBoxFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n libres',
      one: '1 libre',
      zero: '0 libres',
    );
    return '$_temp0';
  }

  @override
  String selMoved(String box, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Pokémon movidos a $box',
      one: '1 Pokémon movido a $box',
    );
    return '$_temp0';
  }

  @override
  String selDuplicated(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Pokémon duplicados',
      one: '1 Pokémon duplicado',
    );
    return '$_temp0';
  }

  @override
  String selReleaseTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '¿Liberar $n Pokémon?',
      one: '¿Liberar 1 Pokémon?',
    );
    return '$_temp0';
  }

  @override
  String get selReleaseBody =>
      'Se quitan de la partida. Puedes deshacerlo hasta que guardes los cambios; el archivo original no se toca.';

  @override
  String selReleased(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Pokémon liberados',
      one: '1 Pokémon liberado',
    );
    return '$_temp0';
  }

  @override
  String get selSortTitle => 'Ordenar los elegidos por…';

  @override
  String get selSortBoxOnly =>
      'Solo se pueden ordenar los Pokémon de las cajas.';

  @override
  String selSorted(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Pokémon ordenados',
      one: '1 Pokémon ordenado',
    );
    return '$_temp0';
  }

  @override
  String get selNoneEvolve =>
      'Ninguno de los elegidos puede evolucionar por intercambio.';

  @override
  String selEvolved(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Pokémon evolucionados',
      one: '1 Pokémon evolucionado',
    );
    return '$_temp0';
  }

  @override
  String get selHintStart =>
      'Mantén pulsado para elegir varios (en escritorio, Mayús/Cmd + clic)';

  @override
  String get editBadges => 'Medallas actualizadas';

  @override
  String editRelease(int n) {
    return 'Liberados: $n Pokémon';
  }

  @override
  String editMoveToBox(String box, int n) {
    return 'Movidos a $box: $n Pokémon';
  }

  @override
  String editDuplicate(int n) {
    return 'Duplicados: $n Pokémon';
  }

  @override
  String editSortSelection(int n) {
    return 'Ordenados: $n Pokémon';
  }

  @override
  String editEvolve(int n) {
    return 'Evolución por intercambio: $n Pokémon';
  }

  @override
  String get transferSkipIllegal =>
      'El resultado no pasa el validador de legalidad: no se transfiere.';

  @override
  String get transferSkipBagFull =>
      'Su objeto tiene que volver a la mochila de origen y no cabe.';

  @override
  String get transferLegalTag => 'Legal';

  @override
  String get transferIllegalTag => 'Ilegal';

  @override
  String transferChangeItemStays(String item) {
    return 'El objeto $item se queda en la mochila de origen';
  }

  @override
  String get bagShortcuts => 'Atajos';

  @override
  String get bagFill => 'Rellenar este bolsillo';

  @override
  String get bagKitHealing => 'Kit de curación';

  @override
  String get bagKitBalls => 'Poké Balls';

  @override
  String get bagKitTms => 'Todas las MT';

  @override
  String get bagShortcutsNote =>
      'Solo ofrece objetos que existen en este juego y respeta el máximo de cada bolsillo. Los objetos clave no se tocan. Los cambios se aplican con «Aplicar».';

  @override
  String get bagNothingToFill =>
      'No hay nada que subir: ya está al máximo o falta el objeto.';

  @override
  String bagFilled(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n objetos subidos al máximo',
      one: '1 objeto subido al máximo',
    );
    return '$_temp0';
  }

  @override
  String bagKitDone(int added, int raised) {
    return '$added añadidos, $raised subidos.';
  }

  @override
  String bagKitNoRoom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n no caben en el bolsillo.',
      one: '1 no cabe en el bolsillo.',
    );
    return '$_temp0';
  }

  @override
  String get regionKanto => 'Kanto';

  @override
  String get regionJohto => 'Johto';

  @override
  String get regionHoenn => 'Hoenn';

  @override
  String get regionSinnoh => 'Sinnoh';

  @override
  String get regionUnova => 'Teselia';

  @override
  String get regionKalos => 'Kalos';

  @override
  String badgesRegion(int n, String region, int total) {
    return 'Medallas de $region · $n/$total';
  }

  @override
  String get badgesShow => 'Mostrar';

  @override
  String get badgesHide => 'Ocultar';

  @override
  String get badgesAll => 'Todas';

  @override
  String get badgesNone => 'Ninguna';

  @override
  String get badgesNote =>
      'Tocar una medalla la pone o la quita. Solo cambia los flags de medalla: no cambia el resto de la historia (eventos, líderes vencidos).';

  @override
  String get dexOfSave => 'Pokédex de esta partida';

  @override
  String get dexMarkSeen => 'Marcar todo como visto';

  @override
  String get dexMarkCaught => 'Marcar todo como capturado';

  @override
  String get dexMarkSeenTitle => '¿Marcar todo como visto?';

  @override
  String get dexMarkCaughtTitle => '¿Marcar todo como capturado?';

  @override
  String dexMarkSeenBody(int n) {
    return 'Las $n especies de este juego pasan a vistas (con sus géneros y formas donde el juego los guarda). Lo capturado y el variocolor no cambian.';
  }

  @override
  String dexMarkCaughtBody(int n) {
    return 'Las $n especies de este juego pasan a capturadas y vistas (con sus géneros y formas donde el juego los guarda). No agrega Pokémon ni marca variocolor.';
  }

  @override
  String get dexMarkNote =>
      'Solo cambia las marcas de la Pokédex, no agrega Pokémon.';

  @override
  String get tradeEvoTitle => 'Evolución por intercambio';

  @override
  String get tradeEvoMenu => 'Evolución por intercambio…';

  @override
  String tradeEvoHolds(String item) {
    return 'Lleva $item';
  }

  @override
  String get tradeEvoNoItem => 'Sin objeto';

  @override
  String get tradeEvoNoItemShort => 'sin objeto';

  @override
  String get tradeEvoInParty => 'Equipo';

  @override
  String get tradeEvoPlain => 'Al intercambiarlo';

  @override
  String tradeEvoWithItem(String item) {
    return 'Al intercambiarlo con $item';
  }

  @override
  String tradeEvoConsumes(String item) {
    return 'Se consume el objeto ($item), como en el juego. Nivel, ataques y entrenador original no cambian.';
  }

  @override
  String get tradeEvoKeeps =>
      'Nivel, ataques y entrenador original no cambian.';

  @override
  String tradeEvoNeedsItem(String item, String species) {
    return 'Para evolucionar a $species tiene que llevar $item.';
  }

  @override
  String get tradeEvoCannot =>
      'Este Pokémon no puede evolucionar por intercambio en este juego.';

  @override
  String get tradeEvoOthers => 'Otros que pueden evolucionar';

  @override
  String get tradeEvoAction => 'Evolucionar';

  @override
  String tradeEvoButton(String species) {
    return 'Evolucionar a $species';
  }

  @override
  String tradeEvoDone(String species) {
    return 'Evoluciona a $species.';
  }

  @override
  String get tradeEvoNone =>
      'No hay ningún Pokémon que pueda evolucionar por intercambio ahora mismo.';

  @override
  String get tradeEvoFoot =>
      'El botón aparece solo cuando el Pokémon cumple lo que pide el juego (objeto y que el juego tenga la especie). Pasa por el validador antes de guardar y queda como copia nueva en el Arca. Karrablast y Shelmet evolucionan intercambiándose entre sí y no se ofrecen.';

  @override
  String get lzButton => 'Legalizar';

  @override
  String get lzDetails => 'Ver detalles';

  @override
  String get lzButtonHint =>
      'El botón solo aparece cuando hay problemas. Nada se guarda todavía.';

  @override
  String get lzTitle => 'Legalizar';

  @override
  String lzWorking(String game) {
    return 'Buscando un encuentro real de $game…';
  }

  @override
  String get lzKept => 'Se mantiene';

  @override
  String get lzChanges => 'Cambia';

  @override
  String get lzValid => 'Legal según el validador';

  @override
  String get lzValidAlt => 'Legal según el validador · ya comprobada';

  @override
  String get lzApply => 'Aplicar y guardar copia';

  @override
  String get lzApplyHint =>
      'Se guarda una copia nueva en el Arca; la partida original no se toca.';

  @override
  String get lzSavedCopy => 'Copia legalizada guardada en el Arca.';

  @override
  String get lzKeepAsIs => 'Dejarlo como está';

  @override
  String get lzKeepAsIsDesc => 'Sigue marcado como ilegal';

  @override
  String get lzCantTitle => 'No hay forma legal con todo lo que elegiste';

  @override
  String get lzOptions => 'Opciones';

  @override
  String get lzNever =>
      'Nunca cambia ataques, variocolor ni especie sin preguntarte.';

  @override
  String get lzAlready =>
      'Para el validador ya es legal: no hay nada que cambiar.';

  @override
  String get lzUnsupported =>
      'Este juego aún no se puede legalizar de forma fiable.';

  @override
  String get lzNoDifferences => 'Sin cambios visibles';

  @override
  String get lzBack => 'Volver a las opciones';

  @override
  String get lzSpecies => 'Especie';

  @override
  String get lzShiny => 'Variocolor';

  @override
  String get lzNature => 'Naturaleza';

  @override
  String get lzMoves => 'Ataques';

  @override
  String get lzItem => 'Objeto';

  @override
  String get lzEvs => 'EVs';

  @override
  String get lzIvs => 'IVs';

  @override
  String get lzNickname => 'Mote';

  @override
  String get lzAbility => 'Habilidad';

  @override
  String get lzGender => 'Género';

  @override
  String get lzFLocation => 'Lugar';

  @override
  String get lzFMetLevel => 'Nivel enc.';

  @override
  String get lzFLevel => 'Nivel';

  @override
  String get lzFBall => 'Poké Ball';

  @override
  String get lzFOrigin => 'Juego de origen';

  @override
  String get lzFPid => 'PID';

  @override
  String get lzFIvs => 'IVs';

  @override
  String get lzFEvs => 'EVs';

  @override
  String get lzFDate => 'Fecha';

  @override
  String get lzFRelearn => 'Recordables';

  @override
  String get lzFAbility => 'Habilidad';

  @override
  String get lzFNature => 'Naturaleza';

  @override
  String get lzFGender => 'Género';

  @override
  String get lzFShiny => 'Variocolor';

  @override
  String get lzFItem => 'Objeto';

  @override
  String get lzFMoves => 'Ataques';

  @override
  String get lzFOther => 'Otros';

  @override
  String get lzPidNewSame => 'nuevo, mismo variocolor y naturaleza';

  @override
  String get lzPidNewShiny => 'nuevo, mismo variocolor';

  @override
  String get lzPidNewNature => 'nuevo, misma naturaleza';

  @override
  String get lzPidNew => 'nuevo';

  @override
  String lzIvsSame(String ivs) {
    return '$ivs (sin cambios)';
  }

  @override
  String get lzRelearnAdjusted => 'ajustados al huevo';

  @override
  String lzWhyNotInGame(String game, String species) {
    return '$species no existe en $game.';
  }

  @override
  String lzWhyNoEncounter(String game, String species) {
    return '$species no tiene ningún encuentro real en $game que lo permita (solo llegó por eventos o traspasos que no se pueden reproducir).';
  }

  @override
  String lzWhyMoves(int count, String game, String moves) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$moves no se pueden tener',
      one: '$moves no se puede tener',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'los permite a la vez',
      one: 'lo permite',
    );
    return '$_temp0 en $game con lo demás que elegiste: ningún encuentro real de ese juego $_temp1.';
  }

  @override
  String lzWhyShiny(String game, String species) {
    return '$species no puede ser variocolor en ningún encuentro de $game con lo demás que elegiste.';
  }

  @override
  String lzWhyNature(String game, String species) {
    return 'Ningún encuentro de $game permite esa naturaleza en $species con lo demás que elegiste.';
  }

  @override
  String lzWhyAbility(String game, String species) {
    return 'Ningún encuentro de $game da esa habilidad a $species.';
  }

  @override
  String lzWhyGender(String game, String species) {
    return 'Ningún encuentro de $game da $species de ese género.';
  }

  @override
  String lzWhyItem(String game) {
    return 'Ese objeto no se puede llevar equipado en $game.';
  }

  @override
  String get lzWhyOther =>
      'No se encontró un encuentro real que lo deje legal sin cambiar lo que elegiste.';

  @override
  String get lzAltEgg => 'Que venga de un huevo';

  @override
  String get lzAltOther => 'Usar otro encuentro';

  @override
  String lzAltMoves(String inn, String out) {
    return 'Cambiar $out por $inn';
  }

  @override
  String lzAltMovesDrop(String out) {
    return 'Quitar $out';
  }

  @override
  String get lzAltShiny => 'Quitar el variocolor';

  @override
  String lzAltNature(String nature) {
    return 'Cambiar la naturaleza a $nature';
  }

  @override
  String lzAltAbility(String ability) {
    return 'Cambiar la habilidad a $ability';
  }

  @override
  String get lzAltGender => 'Cambiar el género';

  @override
  String get lzAltItem => 'Quitar el objeto';

  @override
  String lzAltCombo(String a, String b) {
    return '$a y $b';
  }

  @override
  String lzAltSub(String level, String place) {
    return 'Legal · lugar «$place», nivel $level';
  }

  @override
  String lzAltSubEgg(String place) {
    return 'Legal · $place';
  }

  @override
  String get lzAltSubGb => 'Legal · se mantiene lo demás';

  @override
  String lzOriginEgg(String place) {
    return '$place';
  }

  @override
  String lzOriginEvent(String place) {
    return 'Evento · $place';
  }

  @override
  String lzOriginWild(String place, String species) {
    return '$species en $place';
  }

  @override
  String get lzSrcEgg => 'Huevo';

  @override
  String get lzSrcWild => 'Salvaje';

  @override
  String get lzSrcStatic => 'Encuentro fijo';

  @override
  String get lzSrcEvent => 'Evento';

  @override
  String get lzSrcGift => 'Regalo';

  @override
  String get lzSrcTrade => 'Intercambio';

  @override
  String lzNoteSaved(String name) {
    return 'Legalizado: $name';
  }

  @override
  String get lzDetailsTitle => 'Qué falla ahora';

  @override
  String get csEntry => 'Crear desde un set de Showdown';

  @override
  String get csEntryDesc =>
      'Un Pokémon legal para este juego, con tu entrenador';

  @override
  String get csTitle => 'Nuevo desde set';

  @override
  String get csPaste => 'Pegar';

  @override
  String get csTeams => 'Mis equipos';

  @override
  String get csHint => 'Pega un set de Showdown (o varios)…';

  @override
  String get csHintBody =>
      'Arma un Pokémon legal para el juego de esta partida (nivel del set, entrenador de la partida) con un encuentro real. Nada se pone en la caja hasta que lo pidas.';

  @override
  String get csBuild => 'Construir';

  @override
  String csPlace(String box) {
    return 'Poner en $box';
  }

  @override
  String csPlaceMany(String box, int n) {
    return 'Poner $n Pokémon desde $box';
  }

  @override
  String get csNoRoom => 'No hay huecos libres en las cajas.';

  @override
  String csLegalIn(String game) {
    return 'Legal en $game';
  }

  @override
  String csNotLegal(String game) {
    return 'No es posible tal cual en $game';
  }

  @override
  String get csClosest => 'La opción legal más cercana';

  @override
  String get csPick => 'Elige cómo hacerlo legal';

  @override
  String get csSkip => 'No crear este';

  @override
  String get csNoTeams =>
      'Aún no tienes equipos. Créalos en Competitivo → Equipos.';

  @override
  String get csTeamEmpty => 'Equipo vacío';

  @override
  String csTeamMembers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n miembros',
      one: '1 miembro',
    );
    return '$_temp0';
  }

  @override
  String csPlaced(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Pokémon creados y puestos en las cajas.',
      one: '1 Pokémon creado y puesto en la caja.',
    );
    return '$_temp0';
  }

  @override
  String get csNothing => 'Escribe o pega un set para empezar.';

  @override
  String csLevelOrigin(String level, String origin) {
    return 'Nv. $level · $origin';
  }

  @override
  String get csReadOnly => 'Esta copia es de solo lectura.';

  @override
  String get csSource => 'Origen';

  @override
  String get editCreatedFromSet => 'Creado desde un set de Showdown';

  @override
  String get editLegalized => 'Legalizado';

  @override
  String get colTitle => 'Tu colección';

  @override
  String get colSubtitle =>
      'Banco, variantes, Living Dex y Salón de la Fama con todas tus partidas.';

  @override
  String get colEntry => 'Colección';

  @override
  String get colBank => 'Banco de Pokémon';

  @override
  String get colBankDesc =>
      'Cajas sin límite y con nombre, guardadas en el Arca.';

  @override
  String get colVariants => 'Variantes vinculadas';

  @override
  String get colVariantsDesc =>
      'El mismo Pokémon en varias partidas, sincronizado cuando tú lo pides.';

  @override
  String get colLivingDex => 'Living Dex con lo que tienes';

  @override
  String get colLivingDexDesc =>
      'Ordena una caja por Pokédex con tus Pokémon reales.';

  @override
  String get colHof => 'Salón de la Fama';

  @override
  String get colHofDesc =>
      'Todos tus equipos campeones, en una línea de tiempo.';

  @override
  String get bankTitle => 'Banco';

  @override
  String bankSubtitle(String boxes, int n) {
    return '$n Pokémon en $boxes cajas';
  }

  @override
  String get bankNoFolder => 'Elige una carpeta del Arca para usar el Banco.';

  @override
  String get bankNetworkNote =>
      'El Arca está en una carpeta de red de solo lectura: el Banco no se puede cambiar.';

  @override
  String get bankNewBox => 'Caja nueva';

  @override
  String get bankBoxName => 'Nombre de la caja';

  @override
  String bankDefaultBox(int n) {
    return 'Caja $n';
  }

  @override
  String get bankRename => 'Renombrar';

  @override
  String get bankDeleteBox => 'Eliminar caja vacía';

  @override
  String get bankDeleteOnlyEmpty => 'Solo se puede eliminar una caja vacía.';

  @override
  String get bankBoxDeleted =>
      'Caja eliminada (apartada en la cuarentena del Arca).';

  @override
  String get bankEmptyBox => 'Caja vacía. Trae Pokémon de una partida.';

  @override
  String get bankBringTitle => 'Llevar a / traer de';

  @override
  String get bankBring => 'Traer de una partida';

  @override
  String get bankSend => 'Sacar a una partida';

  @override
  String bankSelected(int n) {
    return '$n seleccionados';
  }

  @override
  String get bankFootnote =>
      'Cajas sin límite y con nombre, guardadas en Arca/Bank/. Al sacar un Pokémon a una partida se usan las mismas reglas de transferencia y legalidad que ya tiene la app. Las partidas solo cambian con una copia nueva.';

  @override
  String bankUnreadable(int n) {
    return '$n archivos del Banco no se pudieron leer y no se tocan.';
  }

  @override
  String bankNewer(int n) {
    return '$n cajas son de una versión más nueva de la app: no se muestran ni se tocan.';
  }

  @override
  String get bankPickSave => 'Elige la partida';

  @override
  String get bankPickPokemon => 'Elige los Pokémon';

  @override
  String get bankMoveMode => 'Mover (se quitan de la partida)';

  @override
  String get bankCopyMode => 'Copiar';

  @override
  String get bankPreview => 'Vista previa';

  @override
  String bankReady(int n) {
    return '$n listos';
  }

  @override
  String bankSkipped(int n) {
    return '$n no se pueden mover';
  }

  @override
  String bankToBank(int n) {
    return '$n Pokémon al Banco';
  }

  @override
  String bankFromBank(int n) {
    return '$n Pokémon del Banco';
  }

  @override
  String get bankConfirmIn => 'Llevar al Banco';

  @override
  String get bankConfirmOut => 'Sacar a la partida';

  @override
  String bankDoneIn(int n) {
    return '$n Pokémon en el Banco.';
  }

  @override
  String bankDoneOut(String game, int n) {
    return '$n Pokémon en $game.';
  }

  @override
  String bankFailed(String error) {
    return 'No se pudo completar: $error';
  }

  @override
  String bankNoteIn(int n) {
    return 'Pokémon llevados al Banco: $n';
  }

  @override
  String bankNoteOut(int n) {
    return 'Pokémon sacados del Banco: $n';
  }

  @override
  String get bankSkipLocked => 'hueco bloqueado';

  @override
  String get bankSkipLastParty => 'el último del equipo';

  @override
  String get bankSkipUnsupported => 'el Banco no lo guarda';

  @override
  String get bankSkipBlocked => 'no se puede llevar a este juego';

  @override
  String get bankSkipIllegal => 'no pasaría el validador de legalidad';

  @override
  String get bankSkipNoSpace => 'sin hueco en la partida';

  @override
  String get bankSkipItemLoss => 'perdería el objeto que lleva';

  @override
  String get bankAllowItemLoss => 'Permitir que pierdan su objeto';

  @override
  String get bankCloneWarn =>
      'Algunos ya tienen rastreador de HOME: copiarlos crea clones.';

  @override
  String get bankHomeWarn =>
      'La ruta pasa por HOME: el rastreador lo genera la app, no HOME.';

  @override
  String get bankSelectionAction => 'Banco';

  @override
  String get bankDestPickFirst => 'Elige la partida de destino';

  @override
  String get bankNoSaves => 'No hay partidas en el Arca.';

  @override
  String get bankReadOnlySave => 'Esta partida no admite cambios en sus cajas.';

  @override
  String get varTitle => 'Variantes vinculadas';

  @override
  String get varSubtitle =>
      'El mismo Pokémon (mismo PID/EC y entrenador original) en varias partidas o en el Banco.';

  @override
  String get varEmpty =>
      'No hay Pokémon repetidos entre tus partidas y el Banco.';

  @override
  String get varScanning => 'Buscando el mismo Pokémon en todas tus partidas…';

  @override
  String varSameIn(int n) {
    return 'Mismo Pokémon en $n lugares';
  }

  @override
  String get varVersions => 'Versiones';

  @override
  String varOrigin(String level) {
    return 'Nv. $level';
  }

  @override
  String get varUpToDate => 'Al día';

  @override
  String varMissing(String what) {
    return 'Le falta: $what';
  }

  @override
  String get varUpdateAll => 'Actualizar las demás versiones';

  @override
  String get varPreview => 'Vista previa de los cambios';

  @override
  String get varNothing =>
      'No hay nada que pasar: todas las versiones están al día.';

  @override
  String get varApply => 'Aplicar los cambios';

  @override
  String get varFieldLevel => 'Nivel';

  @override
  String get varFieldEvs => 'EVs';

  @override
  String get varFieldRibbons => 'Cintas';

  @override
  String get varFieldContest => 'Concurso';

  @override
  String get varSkipLegality => 'no se pasa: lo dejaría ilegal';

  @override
  String get varSkipFormat => 'no se pasa: este formato no lo guarda';

  @override
  String get varFoot =>
      'Lo que gana en una partida (experiencia, EVs, cintas, concursos de Gen 3/4) se pasa a sus otras versiones con vista previa. Solo si el resultado sigue siendo legal; nunca hacia una generación anterior si lo dejaría ilegal. Gen 1 y 2 no tienen PID y no se vinculan.';

  @override
  String varDone(int n) {
    return '$n versiones actualizadas.';
  }

  @override
  String varNote(int n) {
    return 'Variantes vinculadas: $n Pokémon actualizados';
  }

  @override
  String varInBank(String box) {
    return 'Banco · $box';
  }

  @override
  String get varLatestOnly => 'Se usa la última copia de cada partida.';

  @override
  String get oldTitle => 'Living Dex con lo que tienes';

  @override
  String get oldIntro =>
      'Ordena una caja por número de Pokédex con tus Pokémon reales del Banco y de otras partidas. No crea ninguno y no escribe nada hasta que confirmes.';

  @override
  String get oldPickTarget => 'Partida de destino';

  @override
  String get oldStartBox => 'Empezar en la caja';

  @override
  String get oldWorking => 'Buscando entre tus Pokémon…';

  @override
  String oldDexOf(String game, String total) {
    return '/ $total · Pokédex Nacional · $game';
  }

  @override
  String oldExcluded(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n especies que no se pueden conseguir',
      one: '1 especie que no se puede conseguir',
    );
    return 'No cuenta $_temp0 en este juego (eventos, versión contraria…).';
  }

  @override
  String get oldPlan => 'Plan propuesto';

  @override
  String oldFetch(int n) {
    return 'Traer $n Pokémon';
  }

  @override
  String oldFetchFrom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'desde el Banco y $n partidas',
      one: 'desde el Banco y 1 partida',
    );
    return '$_temp0';
  }

  @override
  String oldFetchFromSaves(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'desde $n partidas',
      one: 'desde 1 partida',
    );
    return '$_temp0';
  }

  @override
  String get oldFetchFromBank => 'desde el Banco';

  @override
  String oldEvolve(int n) {
    return 'Evolucionar $n por intercambio';
  }

  @override
  String get oldEvolveDesc => 'con la función de la 2.5';

  @override
  String oldMissing(int n) {
    return 'Faltan $n';
  }

  @override
  String get oldMissingDesc => 'no los tienes en ninguna partida';

  @override
  String oldKept(int n) {
    return '$n ya están en su sitio';
  }

  @override
  String oldRelocated(int n) {
    return 'Se apartan $n que estorban';
  }

  @override
  String get oldReview => 'Revisar y aplicar';

  @override
  String get oldFoot =>
      'Solo usa Pokémon reales tuyos; no genera ninguno. No escribe nada hasta que confirmes.';

  @override
  String get oldNothing =>
      'No hay nada que mover: no tienes más Pokémon de este Pokédex fuera del destino.';

  @override
  String get oldConfirmTitle => '¿Aplicar el plan?';

  @override
  String oldConfirmBody(String saves) {
    return 'Se escribirá una copia nueva de $saves partidas y del Banco. Los originales siguen en el historial.';
  }

  @override
  String oldDone(String game, int n) {
    return '$n Pokémon colocados en $game.';
  }

  @override
  String oldNote(int n) {
    return 'Living Dex con lo que tienes: $n Pokémon';
  }

  @override
  String get oldNoRoom => 'sin sitio en las cajas';

  @override
  String get oldCannotMove =>
      'lo tienes, pero no se puede llevar (generación o legalidad)';

  @override
  String get oldNotOwned => 'no lo tienes';

  @override
  String oldLosesItem(int n) {
    return '$n perderían su objeto al salir del Banco';
  }

  @override
  String get oldUnsupported => 'Este juego no tiene Living Dex.';

  @override
  String get oldCompact =>
      'Las cajas de Gen 1/2 no tienen huecos: se añaden en orden de Pokédex.';

  @override
  String get hofTitle => 'Salón de la Fama';

  @override
  String get hofSubtitle =>
      'Los equipos campeones de todas tus partidas. Solo lectura.';

  @override
  String get hofEmpty =>
      'Ninguna de tus partidas guarda un Salón de la Fama (todavía).';

  @override
  String get hofScanning => 'Leyendo el Salón de la Fama de tus partidas…';

  @override
  String hofTeam(int n) {
    return 'Campeonato $n';
  }

  @override
  String hofClears(int n) {
    return '$n.ª vez';
  }

  @override
  String get hofNoDate => 'Gen 3 no guarda la fecha';

  @override
  String hofOt(String name) {
    return 'OT $name';
  }

  @override
  String get hofSupported =>
      'Se lee de Gen 3 (Rubí/Zafiro/Esmeralda, Rojo Fuego/Verde Hoja) y Gen 6 (X/Y, Rubí Omega/Zafiro Alfa). Gen 4, 5, 7, 8 y 9 no se leen: no hay una fuente fiable del formato.';

  @override
  String hofMember(String level, String name) {
    return '$name · Nv. $level';
  }

  @override
  String get dayEntry => 'Guardería y huevos';

  @override
  String get dayTitle => 'Guardería';

  @override
  String get dayIntro =>
      'Elige dos Pokémon de esta partida: se genera un huevo legal con las reglas de herencia de este juego. Nada se guarda hasta que guardes la copia.';

  @override
  String dayParent(int n) {
    return 'Padre $n';
  }

  @override
  String get dayPick => 'Elegir un Pokémon';

  @override
  String get dayChange => 'Cambiar';

  @override
  String get dayMake => 'Generar huevo';

  @override
  String get dayMaking => 'Generando el huevo…';

  @override
  String dayEggOf(String name) {
    return 'Huevo de $name';
  }

  @override
  String get dayLegal => 'Legal';

  @override
  String dayChipNature(String name) {
    return 'Naturaleza $name';
  }

  @override
  String dayChipNatureEver(String name) {
    return '$name (Piedra Eterna)';
  }

  @override
  String dayChipIvs(int n) {
    return '$n IVs heredados';
  }

  @override
  String dayChipMove(String name) {
    return '$name (huevo)';
  }

  @override
  String get dayChipBall => 'Ball de la madre';

  @override
  String get dayChipAbility => 'Habilidad heredada';

  @override
  String get dayPutParty => 'Poner huevo en el equipo';

  @override
  String get dayPutBox => 'Poner huevo en una caja';

  @override
  String get dayHatch => 'Eclosionar ahora';

  @override
  String dayAdded(String what, String where) {
    return '$what añadido en $where. Guarda la copia desde la partida.';
  }

  @override
  String get dayWhatEgg => 'Huevo';

  @override
  String get dayWhatHatched => 'Pokémon eclosionado';

  @override
  String get dayNoRoom => 'No hay sitio en el equipo ni en las cajas.';

  @override
  String get dayBlockUnsupported =>
      'Este juego no tiene un generador de huevos fiable.';

  @override
  String get dayBlockInvalid =>
      'Uno de los dos no sirve como padre (un huevo o una especie que el juego no tiene).';

  @override
  String get dayBlockUndiscovered =>
      'Uno de los dos no puede criar (grupo huevo Desconocido).';

  @override
  String get dayBlockDitto => 'Dos Ditto no pueden tener un huevo.';

  @override
  String get dayBlockSameGender =>
      'Hace falta un macho y una hembra (o un Ditto).';

  @override
  String get dayBlockGenderless =>
      'Un Pokémon sin sexo solo cría con un Ditto.';

  @override
  String get dayBlockNoGroup => 'No comparten grupo huevo.';

  @override
  String get dayBlockSpecial =>
      'La cría de esa especie tiene reglas especiales que no se generan.';

  @override
  String dayBlockIncense(String baby) {
    return 'Hace falta que un padre lleve el incienso de la cría ($baby); sin él sale otra especie con reglas que no se comprueban.';
  }

  @override
  String get dayBlockNoEncounter =>
      'No hay un huevo de esa especie en este juego.';

  @override
  String get dayBlockInheritance =>
      'No se pudo conservar la naturaleza heredada y seguir siendo legal.';

  @override
  String get dayFoot =>
      'Gen 3 a 9 (menos Let\'s Go, Leyendas Arceus y Z-A). El huevo sale de un encuentro de huevo real del juego y se comprueba con el validador. Se hereda como máximo un movimiento huevo.';

  @override
  String get rngEntry => 'RNG';

  @override
  String get rngTitle => 'RNG: naturaleza y PID';

  @override
  String get rngPid => 'PID';

  @override
  String get rngMethod => 'Método';

  @override
  String get rngSeed => 'Semilla';

  @override
  String get rngIvs => 'IVs';

  @override
  String get rngM1 => 'Método 1';

  @override
  String get rngM2 => 'Método 2';

  @override
  String get rngM3 => 'Método 3';

  @override
  String get rngM4 => 'Método 4';

  @override
  String get rngMNone => 'Ninguno (no sale de una semilla)';

  @override
  String get rngMEgg => 'Huevo (el PID no sigue un método)';

  @override
  String get rngNature => 'Cambiar naturaleza';

  @override
  String rngApplyKeep(String name) {
    return 'Cambiar a $name, mantener ★';
  }

  @override
  String rngApply(String name) {
    return 'Cambiar a $name';
  }

  @override
  String get rngIvsKept => 'Los IVs no cambian.';

  @override
  String rngIvsChanged(String from, String to) {
    return 'Con otra semilla del mismo método los IVs cambian: $from → $to.';
  }

  @override
  String rngNote(String name, String pid) {
    return 'Naturaleza $name · PID $pid';
  }

  @override
  String get rngBlockGen => 'El RNG solo se trabaja en Gen 3 y 4.';

  @override
  String get rngBlockFixed =>
      'Su PID lo fija un evento o un huevo sin eclosionar.';

  @override
  String get rngBlockMethod =>
      'Su PID no sigue el método 1, 2 ni 4: no hay forma de conservar el método.';

  @override
  String get rngBlockNoFrame =>
      'No hay un PID real de ese método con esa naturaleza y el mismo variocolor, género y habilidad.';

  @override
  String get rngBlockIllegal => 'Quedaría con avisos de legalidad.';

  @override
  String get rngBlockSame => 'Es la que tiene ahora.';

  @override
  String get rngFoot =>
      'Busca otro PID real del mismo método (Gen 3 y 4) con el mismo variocolor, género y habilidad. Las opciones tachadas no tienen uno.';

  @override
  String get rngSearching => 'Buscando fotogramas del RNG…';

  @override
  String get qrShareTitle => 'Compartir equipo';

  @override
  String get qrShare => 'Compartir por QR';

  @override
  String qrTeamLine(int n) {
    return '$n Pokémon · sets de Showdown';
  }

  @override
  String get qrScan => 'Escanear un QR';

  @override
  String get qrFromImage => 'Elegir una imagen con el QR';

  @override
  String get qrScanTitle => 'Escanear un equipo';

  @override
  String get qrScanHint => 'Apunta la cámara al código QR de un equipo.';

  @override
  String get qrNoCamera =>
      'No hay cámara disponible aquí: elige una imagen que tenga el código.';

  @override
  String get qrNotTeam => 'Ese código no es un equipo de Showdown.';

  @override
  String get qrNoCode => 'No se encontró un código QR en esa imagen.';

  @override
  String get qrTooBig =>
      'El equipo es demasiado grande para un QR: usa «Texto de Showdown».';

  @override
  String qrFound(int n) {
    return 'Equipo con $n Pokémon';
  }

  @override
  String get qrSaveTeam => 'Guardar en Mis equipos';

  @override
  String get qrSaved => 'Equipo guardado en Mis equipos.';

  @override
  String get qrCreateHere => 'Crear en la partida';

  @override
  String get qrFoot =>
      'El QR lleva el texto de Showdown del equipo (los largos van comprimidos). Al escanearlo se guarda en Mis equipos o se crea en una partida con «Crear desde un set».';

  @override
  String get csQr => 'QR';

  @override
  String get csQrBody =>
      'Escanea el QR de un equipo (con la cámara o desde una imagen) y se pasa al cuadro de texto para construirlo.';

  @override
  String get nuzEntry => 'Nuzlocke y dónde atrapar';

  @override
  String get nuzTitle => 'Nuzlocke';

  @override
  String get nuzTabEnc => 'Encuentros';

  @override
  String get nuzTabCatch => 'Dónde atrapar';

  @override
  String get nuzIntro =>
      'Lee la partida: el primer Pokémon capturado en cada lugar, según su lugar de encuentro. Los que estén en la caja que elijas cuentan como caídos. Solo lee: no cambia la partida.';

  @override
  String get nuzFaintedBox => 'Caja de caídos';

  @override
  String get nuzNoBox => 'Ninguna';

  @override
  String nuzAlive(int n) {
    return '$n vivos';
  }

  @override
  String nuzDead(int n) {
    return '$n caídos';
  }

  @override
  String get nuzCaughtAlive => 'Capturado · vivo';

  @override
  String get nuzCaughtDead => 'Capturado · caído';

  @override
  String get nuzNone => 'Sin encuentro todavía';

  @override
  String nuzOpen(int n) {
    return 'Lugares sin encuentro ($n)';
  }

  @override
  String get nuzEmpty =>
      'Todavía no hay Pokémon capturados por ti en esta partida.';

  @override
  String get nuzUnsupported =>
      'El seguimiento del Nuzlocke usa el lugar de encuentro, que es fiable en Gen 3 a 7.';

  @override
  String get catchHint => 'Busca una especie';

  @override
  String get catchNone =>
      'No se encuentra de forma salvaje ni fija en este juego.';

  @override
  String catchVia(String name) {
    return 'Se captura como $name y se evoluciona.';
  }

  @override
  String catchLevel(int n) {
    return 'Nv. $n';
  }

  @override
  String catchLevels(String max, String min) {
    return 'Nv. $min–$max';
  }

  @override
  String get kindWild => 'Salvaje';

  @override
  String get kindStatic => 'Fijo';

  @override
  String get kindGift => 'Regalo';

  @override
  String get kindTrade => 'Intercambio';

  @override
  String get kindRaid => 'Incursión';

  @override
  String get catchFoot =>
      'Rutas, tipo de encuentro y niveles de las tablas que usa el legalizador. El detalle (hierba, surf, caña) todavía no está en las tablas.';

  @override
  String get wevEntry => 'Eventos del mundo';

  @override
  String get wevTitle => 'Eventos del mundo';

  @override
  String get wevIntro =>
      'Arregla el reloj, ve los legendarios errantes y vuelve a activar encuentros únicos. Todo se guarda como copia nueva; los Pokémon los genera el juego al jugar.';

  @override
  String get wevClock => 'Reloj interno';

  @override
  String get wevRoamers => 'Legendarios errantes';

  @override
  String wevRoamerLine(String level, String name) {
    return '$name · Nv. $level';
  }

  @override
  String wevRoamerInfo(String hp, String map, String pid) {
    return 'mapa $map · PS $hp · PID $pid';
  }

  @override
  String get wevRoamerOff => 'Aún no ha empezado a vagar';

  @override
  String get wevRoamerOn => 'Vagando';

  @override
  String get wevRoamersNone => 'No hay errantes en este save todavía.';

  @override
  String get wevStatic => 'Encuentros fijos que se pueden repetir';

  @override
  String get wevOfficial => 'Eventos oficiales';

  @override
  String get wevApply => 'Aplicar';

  @override
  String get wevDone => 'Aplicado';

  @override
  String wevApplied(String title) {
    return '$title: aplicado. Guarda la copia desde la partida.';
  }

  @override
  String wevFailed(String title) {
    return 'No se pudo aplicar «$title» en esta partida.';
  }

  @override
  String get wevNone =>
      'Esta partida no tiene eventos del mundo que se puedan aplicar de forma fiable.';

  @override
  String get wevFoot =>
      'Cada acción solo se ofrece si las flags de este save tienen el nombre que PKHeX les da. Los errantes de Gen 4 son de solo lectura (el mapa se muestra como número).';

  @override
  String get gtNotWritable =>
      'Esta copia es de solo lectura: se puede mirar, no cambiar.';

  @override
  String get rngBlockWild4 =>
      'Es un salvaje de Gen 4: PKHeX comprueba que el fotograma encaje con la ranura y el nivel del encuentro y eso no se puede reproducir. Los fijos y regalos de Gen 4 y todos los de Gen 3 sí.';

  @override
  String get wevAlready => 'Ya está así';

  @override
  String get compBoosterEnergy => 'Energía Potenciadora';

  @override
  String get compSlowStart => 'Inicio Lento activo';

  @override
  String get tcgModeChampions => 'Champions';

  @override
  String get tcgModeChampionsFull => 'Pokémon Champions';

  @override
  String get tcgModeTcg => 'TCG';

  @override
  String get tcgModeTcgFull => 'Pokémon TCG';

  @override
  String get tcgModeLabel => 'Tipo de combate';

  @override
  String get tcgTabTop => 'Top';

  @override
  String get tcgTabWinners => 'Ganadores';

  @override
  String tcgTournaments(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString torneos',
      one: '1 torneo',
    );
    return '$_temp0';
  }

  @override
  String tcgDecks(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString mazos',
      one: '1 mazo',
    );
    return '$_temp0';
  }

  @override
  String tcgPlayers(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString jugadores',
      one: '1 jugador',
    );
    return '$_temp0';
  }

  @override
  String tcgCards(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString cartas',
      one: '1 carta',
    );
    return '$_temp0';
  }

  @override
  String tcgHeaderLine(String tournaments, String range, String decks) {
    return 'Estándar · $tournaments, $range · $decks';
  }

  @override
  String tcgSourceLine(int minPlayers) {
    final intl.NumberFormat minPlayersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minPlayersString = minPlayersNumberFormat.format(minPlayers);

    return 'Fuente: Limitless · Cartas: TCGdex · Torneos de $minPlayersString jugadores o más';
  }

  @override
  String tcgUpdated(String date) {
    return 'Datos del $date';
  }

  @override
  String get tcgUpdateFailed =>
      'No se pudo actualizar: se muestran los últimos datos.';

  @override
  String tcgDeckStats(String decks, String win) {
    return '$decks · gana $win';
  }

  @override
  String get tcgNoList => 'Sin lista reciente';

  @override
  String get tcgViewAll => 'Ver todos';

  @override
  String get tcgViewLess => 'Ver menos';

  @override
  String get tcgWinnersIntro =>
      'Torneos recientes y el mazo que ganó cada uno.';

  @override
  String tcgWinnerMeta(String players, String date, String record) {
    return '$players · $date · récord $record';
  }

  @override
  String get tcgNoData =>
      'Aún no hay datos de mazos. Se descargan solos cuando hay conexión.';

  @override
  String get tcgDeckNotFound => 'Este mazo ya no está en los datos.';

  @override
  String tcgRecordFull(int wins, int losses, int ties) {
    final intl.NumberFormat winsNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String winsString = winsNumberFormat.format(wins);
    final intl.NumberFormat lossesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String lossesString = lossesNumberFormat.format(losses);
    final intl.NumberFormat tiesNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String tiesString = tiesNumberFormat.format(ties);

    String _temp0 = intl.Intl.pluralLogic(
      wins,
      locale: localeName,
      other: '$winsString ganadas',
      one: '1 ganada',
    );
    String _temp1 = intl.Intl.pluralLogic(
      losses,
      locale: localeName,
      other: '$lossesString perdidas',
      one: '1 perdida',
    );
    String _temp2 = intl.Intl.pluralLogic(
      ties,
      locale: localeName,
      other: '$tiesString empates',
      one: '1 empate',
    );
    return '$_temp0, $_temp1, $_temp2';
  }

  @override
  String tcgPlacingOf(String place, int players) {
    final intl.NumberFormat playersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String playersString = playersNumberFormat.format(players);

    return '$place de $playersString';
  }

  @override
  String tcgLegalStandard(String total) {
    return 'Legal en Estándar · $total';
  }

  @override
  String tcgNotLegal(String total) {
    return 'No legal en Estándar · $total';
  }

  @override
  String get tcgSectionPokemon => 'Pokémon';

  @override
  String get tcgSectionTrainer => 'Entrenador';

  @override
  String get tcgSectionEnergy => 'Energía';

  @override
  String get tcgCopyList => 'Copiar lista';

  @override
  String get tcgCopyHint =>
      'En el formato de texto que importa TCG Live (nombres en inglés).';

  @override
  String get tcgListCopied =>
      'Lista copiada: pégala en TCG Live (Importar mazo).';

  @override
  String tcgCardCopies(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString copias',
      one: '1 copia',
    );
    return '$_temp0';
  }

  @override
  String tcgCardLabel(String name, String copies) {
    return '$name, $copies';
  }

  @override
  String get tcgImageLoading => 'Cargando imagen';

  @override
  String get tcgImageOffline => 'Sin conexión';

  @override
  String get tcgImageMissing => 'Sin imagen';

  @override
  String get tcgImageRetry => 'Reintentar';

  @override
  String get tcgImageOtherPrint => 'Imagen de otra impresión de esta carta.';

  @override
  String get tcgImageOfflineHint =>
      'Las imágenes se descargan al verlas: sin conexión no se pueden mostrar.';

  @override
  String get tcgCardClose => 'Cerrar';

  @override
  String tcgHp(int hp) {
    final intl.NumberFormat hpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String hpString = hpNumberFormat.format(hp);

    return 'PS $hpString';
  }

  @override
  String get tcgAttacks => 'Ataques';

  @override
  String get tcgAbilities => 'Habilidades';

  @override
  String get tcgWeakness => 'Debilidad';

  @override
  String get tcgResistance => 'Resistencia';

  @override
  String get tcgRetreat => 'Coste de retirada';

  @override
  String tcgEvolvesFrom(String name) {
    return 'Evoluciona de $name';
  }

  @override
  String tcgSetNumber(String set, String number) {
    return '$set · $number';
  }

  @override
  String get tcgTypeGrass => 'Planta';

  @override
  String get tcgTypeFire => 'Fuego';

  @override
  String get tcgTypeWater => 'Agua';

  @override
  String get tcgTypeLightning => 'Rayo';

  @override
  String get tcgTypePsychic => 'Psíquico';

  @override
  String get tcgTypeFighting => 'Lucha';

  @override
  String get tcgTypeDarkness => 'Oscuro';

  @override
  String get tcgTypeMetal => 'Metálico';

  @override
  String get tcgTypeDragon => 'Dragón';

  @override
  String get tcgTypeColorless => 'Incoloro';

  @override
  String get tcgStageBasic => 'Básico';

  @override
  String get tcgStage1 => 'Fase 1';

  @override
  String get tcgStage2 => 'Fase 2';

  @override
  String get tcgEnergyBasic => 'Energía Básica';

  @override
  String get tcgEnergySpecial => 'Energía Especial';

  @override
  String tcgAttackCost(String types) {
    return 'Coste: $types';
  }

  @override
  String get tcgRetreatNone => 'Sin coste';

  @override
  String tcgRetreatCost(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Energías Incoloras',
      one: '1 Energía Incolora',
    );
    return '$_temp0';
  }

  @override
  String get tcgCredits =>
      'Torneos y mazos: Limitless (play.limitlesstcg.com), datos públicos de torneos de la comunidad. Cartas e imágenes: TCGdex (tcgdex.dev); las imágenes se descargan al verlas y se guardan en la caché del dispositivo, nunca se incluyen en la app. Las cartas son © Nintendo / Creatures / GAME FREAK / The Pokémon Company.';

  @override
  String tcgDeckSemantics(int rank, String name, String stats, String usage) {
    final intl.NumberFormat rankNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String rankString = rankNumberFormat.format(rank);

    return '$rankString. $name, $stats, uso $usage';
  }
}
