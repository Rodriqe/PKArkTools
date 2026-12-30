import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'PKArkTools'**
  String get appTitle;

  /// No description provided for @navArca.
  ///
  /// In es, this message translates to:
  /// **'Arca'**
  String get navArca;

  /// No description provided for @navActivity.
  ///
  /// In es, this message translates to:
  /// **'Actividad'**
  String get navActivity;

  /// No description provided for @navSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get navSettings;

  /// No description provided for @arcaTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu Arca'**
  String get arcaTitle;

  /// No description provided for @arcaSubtitle.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Aún no hay partidas} =1{1 partida a salvo} other{{count} partidas a salvo}}'**
  String arcaSubtitle(int count);

  /// No description provided for @importAction.
  ///
  /// In es, this message translates to:
  /// **'Importar'**
  String get importAction;

  /// No description provided for @importFile.
  ///
  /// In es, this message translates to:
  /// **'Importar archivo'**
  String get importFile;

  /// No description provided for @importFolder.
  ///
  /// In es, this message translates to:
  /// **'Importar carpeta'**
  String get importFolder;

  /// No description provided for @importSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Añadir al Arca'**
  String get importSheetTitle;

  /// No description provided for @importFileDesc.
  ///
  /// In es, this message translates to:
  /// **'Saves de cartucho o exportados: .sav, .srm, .dsv, main…'**
  String get importFileDesc;

  /// No description provided for @importFolderDesc.
  ///
  /// In es, this message translates to:
  /// **'Carpetas de Checkpoint, JKSM o de emuladores de Switch. Se buscan saves dentro.'**
  String get importFolderDesc;

  /// No description provided for @emptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu Arca está vacía'**
  String get emptyTitle;

  /// No description provided for @emptyBody.
  ///
  /// In es, this message translates to:
  /// **'Importa un save para guardar una copia segura con su historial. Nada sale de este dispositivo.'**
  String get emptyBody;

  /// No description provided for @loadDemo.
  ///
  /// In es, this message translates to:
  /// **'Probar con partidas de ejemplo'**
  String get loadDemo;

  /// No description provided for @demoLoaded.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Se añadió 1 partida de ejemplo} other{Se añadieron {count} partidas de ejemplo}}'**
  String demoLoaded(int count);

  /// No description provided for @hoursShort.
  ///
  /// In es, this message translates to:
  /// **'{hours} h'**
  String hoursShort(int hours);

  /// No description provided for @playTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo de juego'**
  String get playTime;

  /// No description provided for @trainerId.
  ///
  /// In es, this message translates to:
  /// **'ID'**
  String get trainerId;

  /// No description provided for @secretId.
  ///
  /// In es, this message translates to:
  /// **'ID secreta'**
  String get secretId;

  /// No description provided for @inBoxes.
  ///
  /// In es, this message translates to:
  /// **'En cajas'**
  String get inBoxes;

  /// No description provided for @copies.
  ///
  /// In es, this message translates to:
  /// **'Copias'**
  String get copies;

  /// No description provided for @lastCopy.
  ///
  /// In es, this message translates to:
  /// **'Última copia: {date}'**
  String lastCopy(String date);

  /// No description provided for @team.
  ///
  /// In es, this message translates to:
  /// **'Equipo'**
  String get team;

  /// No description provided for @boxes.
  ///
  /// In es, this message translates to:
  /// **'Cajas'**
  String get boxes;

  /// No description provided for @history.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get history;

  /// No description provided for @emptyTeam.
  ///
  /// In es, this message translates to:
  /// **'Sin Pokémon en el equipo'**
  String get emptyTeam;

  /// No description provided for @notSupportedStorage.
  ///
  /// In es, this message translates to:
  /// **'Este juego todavía no muestra equipo ni cajas; llegará en una próxima fase. El entrenador y el historial ya funcionan.'**
  String get notSupportedStorage;

  /// No description provided for @shiny.
  ///
  /// In es, this message translates to:
  /// **'Variocolor'**
  String get shiny;

  /// No description provided for @egg.
  ///
  /// In es, this message translates to:
  /// **'Huevo'**
  String get egg;

  /// No description provided for @level.
  ///
  /// In es, this message translates to:
  /// **'Nv. {level}'**
  String level(int level);

  /// No description provided for @export.
  ///
  /// In es, this message translates to:
  /// **'Exportar'**
  String get export;

  /// No description provided for @restore.
  ///
  /// In es, this message translates to:
  /// **'Restaurar'**
  String get restore;

  /// No description provided for @viewing.
  ///
  /// In es, this message translates to:
  /// **'En pantalla'**
  String get viewing;

  /// No description provided for @view.
  ///
  /// In es, this message translates to:
  /// **'Ver'**
  String get view;

  /// No description provided for @latest.
  ///
  /// In es, this message translates to:
  /// **'Más reciente'**
  String get latest;

  /// No description provided for @exportDone.
  ///
  /// In es, this message translates to:
  /// **'Exportado a {path}'**
  String exportDone(String path);

  /// No description provided for @exportFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo exportar: {error}'**
  String exportFailed(String error);

  /// No description provided for @restoreTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Restaurar esta copia?'**
  String get restoreTitle;

  /// No description provided for @restoreBody.
  ///
  /// In es, this message translates to:
  /// **'Se reemplazará el archivo original:\n{path}\n\nAntes, el Arca guardará una copia del archivo actual para que puedas volver atrás.'**
  String restoreBody(String path);

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @restoreDone.
  ///
  /// In es, this message translates to:
  /// **'Copia restaurada en su ubicación original'**
  String get restoreDone;

  /// No description provided for @restoreFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo restaurar: {error}'**
  String restoreFailed(String error);

  /// No description provided for @restoreUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Esta copia no tiene un archivo original accesible. Usa Exportar para guardarla donde quieras.'**
  String get restoreUnavailable;

  /// No description provided for @importResultTitle.
  ///
  /// In es, this message translates to:
  /// **'Importación terminada'**
  String get importResultTitle;

  /// No description provided for @importAdded.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 copia nueva} other{{count} copias nuevas}}'**
  String importAdded(int count);

  /// No description provided for @importDuplicates.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 ya estaba en el Arca} other{{count} ya estaban en el Arca}}'**
  String importDuplicates(int count);

  /// No description provided for @importFailedCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 archivo no reconocido} other{{count} archivos no reconocidos}}'**
  String importFailedCount(int count);

  /// No description provided for @done.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get done;

  /// No description provided for @openSave.
  ///
  /// In es, this message translates to:
  /// **'Abrir partida'**
  String get openSave;

  /// No description provided for @folderScanning.
  ///
  /// In es, this message translates to:
  /// **'Buscando saves… {count} archivos revisados'**
  String folderScanning(int count);

  /// No description provided for @folderFound.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{No se encontraron saves} =1{1 save encontrado} other{{count} saves encontrados}}'**
  String folderFound(int count);

  /// No description provided for @folderNoneHint.
  ///
  /// In es, this message translates to:
  /// **'Revisa que la carpeta tenga archivos de save (no ROMs). En emuladores de Switch elige la carpeta nand/user/save.'**
  String get folderNoneHint;

  /// No description provided for @importSelected.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Importar 1 save} other{Importar {count} saves}}'**
  String importSelected(int count);

  /// No description provided for @deleteSave.
  ///
  /// In es, this message translates to:
  /// **'Eliminar del Arca'**
  String get deleteSave;

  /// No description provided for @deleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar esta partida del Arca?'**
  String get deleteTitle;

  /// No description provided for @deleteBody.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Su copia guardada se moverá a la carpeta _cuarentena del Arca.} other{Sus {count} copias guardadas se moverán a la carpeta _cuarentena del Arca.}} No se borra nada.'**
  String deleteBody(int count);

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @checksumValid.
  ///
  /// In es, this message translates to:
  /// **'Checksum correcto'**
  String get checksumValid;

  /// No description provided for @activityEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás cada copia que entre al Arca, en orden.'**
  String get activityEmpty;

  /// No description provided for @theme.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get theme;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @language.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get languageSystem;

  /// No description provided for @about.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get about;

  /// No description provided for @aboutBody.
  ///
  /// In es, this message translates to:
  /// **'PKArkTools guarda copias versionadas de tus partidas de Pokémon de todas las generaciones. Es software libre (GPL-3.0) y porta lógica de PKHeX.Core. No incluye ROMs, claves ni contenido de los juegos.'**
  String get aboutBody;

  /// No description provided for @licenses.
  ///
  /// In es, this message translates to:
  /// **'Licencias de código abierto'**
  String get licenses;

  /// No description provided for @sampleData.
  ///
  /// In es, this message translates to:
  /// **'Datos de ejemplo'**
  String get sampleData;

  /// No description provided for @sampleDataDesc.
  ///
  /// In es, this message translates to:
  /// **'Añade partidas sintéticas para explorar la app.'**
  String get sampleDataDesc;

  /// No description provided for @originFile.
  ///
  /// In es, this message translates to:
  /// **'Archivo'**
  String get originFile;

  /// No description provided for @originFolder.
  ///
  /// In es, this message translates to:
  /// **'Carpeta'**
  String get originFolder;

  /// No description provided for @originSaf.
  ///
  /// In es, this message translates to:
  /// **'Carpeta del emulador'**
  String get originSaf;

  /// No description provided for @originDemo.
  ///
  /// In es, this message translates to:
  /// **'Ejemplo'**
  String get originDemo;

  /// No description provided for @originRestore.
  ///
  /// In es, this message translates to:
  /// **'Respaldo antes de restaurar'**
  String get originRestore;

  /// No description provided for @genLabel.
  ///
  /// In es, this message translates to:
  /// **'Gen {gen}'**
  String genLabel(int gen);

  /// No description provided for @boxEmpty.
  ///
  /// In es, this message translates to:
  /// **'Caja vacía'**
  String get boxEmpty;

  /// No description provided for @loadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer esta copia: {error}'**
  String loadError(String error);

  /// No description provided for @moreActions.
  ///
  /// In es, this message translates to:
  /// **'Más acciones'**
  String get moreActions;

  /// No description provided for @pokemonCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 Pokémon} other{{count} Pokémon}}'**
  String pokemonCount(int count);

  /// No description provided for @snapshotOf.
  ///
  /// In es, this message translates to:
  /// **'Copia del {date}'**
  String snapshotOf(String date);

  /// No description provided for @searchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por entrenador o juego'**
  String get searchHint;

  /// No description provided for @noResults.
  ///
  /// In es, this message translates to:
  /// **'Nada coincide con «{query}»'**
  String noResults(String query);

  /// No description provided for @ability.
  ///
  /// In es, this message translates to:
  /// **'Habilidad'**
  String get ability;

  /// No description provided for @addItem.
  ///
  /// In es, this message translates to:
  /// **'Añadir objeto'**
  String get addItem;

  /// No description provided for @addToSlot.
  ///
  /// In es, this message translates to:
  /// **'Añadir al hueco'**
  String get addToSlot;

  /// No description provided for @addToTeam.
  ///
  /// In es, this message translates to:
  /// **'Añadir al equipo'**
  String get addToTeam;

  /// No description provided for @andMore.
  ///
  /// In es, this message translates to:
  /// **'…y {count} cambios más'**
  String andMore(int count);

  /// No description provided for @applyChanges.
  ///
  /// In es, this message translates to:
  /// **'Aplicar cambios'**
  String get applyChanges;

  /// No description provided for @avs.
  ///
  /// In es, this message translates to:
  /// **'Valores de despertar (AV)'**
  String get avs;

  /// No description provided for @ball.
  ///
  /// In es, this message translates to:
  /// **'Poké Ball'**
  String get ball;

  /// No description provided for @baseTotal.
  ///
  /// In es, this message translates to:
  /// **'Total base'**
  String get baseTotal;

  /// No description provided for @boxFull.
  ///
  /// In es, this message translates to:
  /// **'Esa caja está llena'**
  String get boxFull;

  /// No description provided for @boxesFull.
  ///
  /// In es, this message translates to:
  /// **'Todas las cajas están llenas'**
  String get boxesFull;

  /// No description provided for @changeNote.
  ///
  /// In es, this message translates to:
  /// **'Descripción de los cambios'**
  String get changeNote;

  /// No description provided for @changesStayInDraft.
  ///
  /// In es, this message translates to:
  /// **'Los cambios van al borrador; el archivo original no se toca.'**
  String get changesStayInDraft;

  /// No description provided for @clonePokemon.
  ///
  /// In es, this message translates to:
  /// **'Clonar en la primera caja libre'**
  String get clonePokemon;

  /// No description provided for @clonedTo.
  ///
  /// In es, this message translates to:
  /// **'Clon colocado en {slot}'**
  String clonedTo(String slot);

  /// No description provided for @createPokemon.
  ///
  /// In es, this message translates to:
  /// **'Crear Pokémon'**
  String get createPokemon;

  /// No description provided for @createPokemonDesc.
  ///
  /// In es, this message translates to:
  /// **'Con tu nombre de entrenador, tu ID y movimientos de su nivel'**
  String get createPokemonDesc;

  /// No description provided for @deletePokemon.
  ///
  /// In es, this message translates to:
  /// **'Borrar del save'**
  String get deletePokemon;

  /// No description provided for @discard.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get discard;

  /// No description provided for @discardDraftBody.
  ///
  /// In es, this message translates to:
  /// **'Se perderán todas las ediciones que no hayas guardado en el Arca.'**
  String get discardDraftBody;

  /// No description provided for @discardDraftTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Descartar los cambios?'**
  String get discardDraftTitle;

  /// No description provided for @discardPokemonBody.
  ///
  /// In es, this message translates to:
  /// **'Los cambios de este Pokémon no se aplicarán al borrador.'**
  String get discardPokemonBody;

  /// No description provided for @discardPokemonTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Salir sin aplicar?'**
  String get discardPokemonTitle;

  /// No description provided for @dragHint.
  ///
  /// In es, this message translates to:
  /// **'Arrastra un Pokémon para moverlo o intercambiarlo; suéltalo en el nombre de una caja para enviarlo allí. Pulsación larga o Mayús/Cmd + clic para elegir varios.'**
  String get dragHint;

  /// No description provided for @dragHintGb.
  ///
  /// In es, this message translates to:
  /// **'En Game Boy las cajas son listas: al mover o borrar, los Pokémon se reordenan sin huecos.'**
  String get dragHintGb;

  /// No description provided for @dragHintTouch.
  ///
  /// In es, this message translates to:
  /// **'Mantén pulsado un Pokémon para elegirlo y toca o arrastra para añadir más: la barra de abajo los mueve de caja, los duplica, los envía a otra partida y más.'**
  String get dragHintTouch;

  /// No description provided for @dvs.
  ///
  /// In es, this message translates to:
  /// **'DVs (valores determinantes)'**
  String get dvs;

  /// No description provided for @editBoxName.
  ///
  /// In es, this message translates to:
  /// **'Caja {box} renombrada a «{name}»'**
  String editBoxName(int box, String name);

  /// No description provided for @editClear.
  ///
  /// In es, this message translates to:
  /// **'{species} borrado de {slot}'**
  String editClear(String species, String slot);

  /// No description provided for @editInventory.
  ///
  /// In es, this message translates to:
  /// **'Inventario actualizado'**
  String get editInventory;

  /// No description provided for @editMove.
  ///
  /// In es, this message translates to:
  /// **'Movido de {from} a {to}'**
  String editMove(String from, String to);

  /// No description provided for @editPokemon.
  ///
  /// In es, this message translates to:
  /// **'Editar Pokémon'**
  String get editPokemon;

  /// No description provided for @editSet.
  ///
  /// In es, this message translates to:
  /// **'{species} en {slot}'**
  String editSet(String species, String slot);

  /// No description provided for @editTrainer.
  ///
  /// In es, this message translates to:
  /// **'Datos del entrenador actualizados'**
  String get editTrainer;

  /// No description provided for @editedSuffix.
  ///
  /// In es, this message translates to:
  /// **'editado'**
  String get editedSuffix;

  /// No description provided for @evTotal.
  ///
  /// In es, this message translates to:
  /// **'{total} / {max}'**
  String evTotal(int total, int max);

  /// No description provided for @evs.
  ///
  /// In es, this message translates to:
  /// **'EVs (puntos de esfuerzo)'**
  String get evs;

  /// No description provided for @experience.
  ///
  /// In es, this message translates to:
  /// **'Experiencia'**
  String get experience;

  /// No description provided for @exportFile.
  ///
  /// In es, this message translates to:
  /// **'Exportar archivo'**
  String get exportFile;

  /// No description provided for @exportPokemon.
  ///
  /// In es, this message translates to:
  /// **'Exportar como .{ext}'**
  String exportPokemon(String ext);

  /// No description provided for @exportReady.
  ///
  /// In es, this message translates to:
  /// **'Archivo listo para el juego en {path}'**
  String exportReady(String path);

  /// No description provided for @female.
  ///
  /// In es, this message translates to:
  /// **'Chica'**
  String get female;

  /// No description provided for @form.
  ///
  /// In es, this message translates to:
  /// **'Forma'**
  String get form;

  /// No description provided for @formBase.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get formBase;

  /// No description provided for @formN.
  ///
  /// In es, this message translates to:
  /// **'Forma {n}'**
  String formN(int n);

  /// No description provided for @friendship.
  ///
  /// In es, this message translates to:
  /// **'Amistad'**
  String get friendship;

  /// No description provided for @gender.
  ///
  /// In es, this message translates to:
  /// **'Género'**
  String get gender;

  /// No description provided for @gvs.
  ///
  /// In es, this message translates to:
  /// **'Niveles de esfuerzo (GV)'**
  String get gvs;

  /// No description provided for @heldItem.
  ///
  /// In es, this message translates to:
  /// **'Objeto equipado'**
  String get heldItem;

  /// No description provided for @hiddenAbility.
  ///
  /// In es, this message translates to:
  /// **'oculta'**
  String get hiddenAbility;

  /// No description provided for @hours.
  ///
  /// In es, this message translates to:
  /// **'Horas'**
  String get hours;

  /// No description provided for @hpDerived.
  ///
  /// In es, this message translates to:
  /// **'El DV de PS se deriva del resto'**
  String get hpDerived;

  /// No description provided for @importInvalidPokemon.
  ///
  /// In es, this message translates to:
  /// **'El archivo no contiene un Pokémon válido (checksum incorrecto).'**
  String get importInvalidPokemon;

  /// No description provided for @importPokemon.
  ///
  /// In es, this message translates to:
  /// **'Importar .{ext}'**
  String importPokemon(String ext);

  /// No description provided for @importPokemonDesc.
  ///
  /// In es, this message translates to:
  /// **'Un Pokémon exportado de este mismo formato'**
  String get importPokemonDesc;

  /// No description provided for @importWrongFormat.
  ///
  /// In es, this message translates to:
  /// **'Un .{got} no es compatible con este juego; necesita .{want}.'**
  String importWrongFormat(String got, String want);

  /// No description provided for @importedPokemon.
  ///
  /// In es, this message translates to:
  /// **'{species} importado al borrador'**
  String importedPokemon(String species);

  /// No description provided for @inventoryApplied.
  ///
  /// In es, this message translates to:
  /// **'Inventario aplicado al borrador'**
  String get inventoryApplied;

  /// No description provided for @inventoryUnsupported.
  ///
  /// In es, this message translates to:
  /// **'El inventario de este juego todavía no se puede editar.'**
  String get inventoryUnsupported;

  /// No description provided for @itemWrongPouch.
  ///
  /// In es, this message translates to:
  /// **'Este objeto no suele ir en este bolsillo'**
  String get itemWrongPouch;

  /// No description provided for @ivs.
  ///
  /// In es, this message translates to:
  /// **'IVs (valores individuales)'**
  String get ivs;

  /// No description provided for @keepEditing.
  ///
  /// In es, this message translates to:
  /// **'Seguir editando'**
  String get keepEditing;

  /// No description provided for @leaveDraftBody.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Hay 1 cambio sin guardar en el Arca.} other{Hay {count} cambios sin guardar en el Arca.}} Si sales, se descartan.'**
  String leaveDraftBody(int count);

  /// No description provided for @leaveDraftTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Salir sin guardar?'**
  String get leaveDraftTitle;

  /// No description provided for @legalityClean.
  ///
  /// In es, this message translates to:
  /// **'Sin avisos de legalidad básicos.'**
  String get legalityClean;

  /// No description provided for @legalityHint.
  ///
  /// In es, this message translates to:
  /// **'Son solo avisos: puedes guardar igualmente.'**
  String get legalityHint;

  /// No description provided for @legalityTitle.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 aviso} other{{count} avisos}}'**
  String legalityTitle(int count);

  /// No description provided for @legendBase.
  ///
  /// In es, this message translates to:
  /// **'Base'**
  String get legendBase;

  /// No description provided for @levelLabel.
  ///
  /// In es, this message translates to:
  /// **'Nivel'**
  String get levelLabel;

  /// No description provided for @male.
  ///
  /// In es, this message translates to:
  /// **'Chico'**
  String get male;

  /// No description provided for @maxPpUps.
  ///
  /// In es, this message translates to:
  /// **'Más PP al máximo'**
  String get maxPpUps;

  /// No description provided for @mint.
  ///
  /// In es, this message translates to:
  /// **'Menta (naturaleza de stats)'**
  String get mint;

  /// No description provided for @minutes.
  ///
  /// In es, this message translates to:
  /// **'Minutos'**
  String get minutes;

  /// No description provided for @money.
  ///
  /// In es, this message translates to:
  /// **'Dinero'**
  String get money;

  /// No description provided for @moneyMax.
  ///
  /// In es, this message translates to:
  /// **'Máximo {max}'**
  String moneyMax(int max);

  /// No description provided for @moveN.
  ///
  /// In es, this message translates to:
  /// **'Movimiento {n}'**
  String moveN(int n);

  /// No description provided for @nature.
  ///
  /// In es, this message translates to:
  /// **'Naturaleza'**
  String get nature;

  /// No description provided for @neutral.
  ///
  /// In es, this message translates to:
  /// **'neutra'**
  String get neutral;

  /// No description provided for @newPokemon.
  ///
  /// In es, this message translates to:
  /// **'Nuevo Pokémon'**
  String get newPokemon;

  /// No description provided for @nickname.
  ///
  /// In es, this message translates to:
  /// **'Apodo'**
  String get nickname;

  /// No description provided for @no.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @noChanges.
  ///
  /// In es, this message translates to:
  /// **'Sin cambios: el borrador coincide con esta copia'**
  String get noChanges;

  /// No description provided for @noMatches.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get noMatches;

  /// No description provided for @none.
  ///
  /// In es, this message translates to:
  /// **'Ninguno'**
  String get none;

  /// No description provided for @originEdit.
  ///
  /// In es, this message translates to:
  /// **'Edición'**
  String get originEdit;

  /// No description provided for @otGender.
  ///
  /// In es, this message translates to:
  /// **'Género del entrenador'**
  String get otGender;

  /// No description provided for @otName.
  ///
  /// In es, this message translates to:
  /// **'Entrenador original'**
  String get otName;

  /// No description provided for @pokemon.
  ///
  /// In es, this message translates to:
  /// **'Pokémon'**
  String get pokemon;

  /// No description provided for @pouchBalls.
  ///
  /// In es, this message translates to:
  /// **'Poké Balls'**
  String get pouchBalls;

  /// No description provided for @pouchBattle.
  ///
  /// In es, this message translates to:
  /// **'Combate'**
  String get pouchBattle;

  /// No description provided for @pouchBerries.
  ///
  /// In es, this message translates to:
  /// **'Bayas'**
  String get pouchBerries;

  /// No description provided for @pouchCandy.
  ///
  /// In es, this message translates to:
  /// **'Caramelos y materiales'**
  String get pouchCandy;

  /// No description provided for @pouchEmpty.
  ///
  /// In es, this message translates to:
  /// **'Este bolsillo está vacío. Añade objetos con el buscador.'**
  String get pouchEmpty;

  /// No description provided for @pouchFull.
  ///
  /// In es, this message translates to:
  /// **'Bolsillo lleno'**
  String get pouchFull;

  /// No description provided for @pouchIngredients.
  ///
  /// In es, this message translates to:
  /// **'Ingredientes'**
  String get pouchIngredients;

  /// No description provided for @pouchItems.
  ///
  /// In es, this message translates to:
  /// **'Objetos'**
  String get pouchItems;

  /// No description provided for @pouchKey.
  ///
  /// In es, this message translates to:
  /// **'Objetos clave'**
  String get pouchKey;

  /// No description provided for @pouchMail.
  ///
  /// In es, this message translates to:
  /// **'Cartas'**
  String get pouchMail;

  /// No description provided for @pouchMedicine.
  ///
  /// In es, this message translates to:
  /// **'Botiquín'**
  String get pouchMedicine;

  /// No description provided for @pouchPc.
  ///
  /// In es, this message translates to:
  /// **'PC'**
  String get pouchPc;

  /// No description provided for @pouchTms.
  ///
  /// In es, this message translates to:
  /// **'MT y MO'**
  String get pouchTms;

  /// No description provided for @pouchTreasure.
  ///
  /// In es, this message translates to:
  /// **'Tesoros'**
  String get pouchTreasure;

  /// No description provided for @pouchUsage.
  ///
  /// In es, this message translates to:
  /// **'{used} / {capacity}'**
  String pouchUsage(int used, int capacity);

  /// No description provided for @pouchZ.
  ///
  /// In es, this message translates to:
  /// **'Cristales Z / mejoras'**
  String get pouchZ;

  /// No description provided for @ppUps.
  ///
  /// In es, this message translates to:
  /// **'Más PP'**
  String get ppUps;

  /// No description provided for @presetClear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar'**
  String get presetClear;

  /// No description provided for @presetMaxAvs.
  ///
  /// In es, this message translates to:
  /// **'Todos a 200'**
  String get presetMaxAvs;

  /// No description provided for @presetMaxGvs.
  ///
  /// In es, this message translates to:
  /// **'Todos a 10'**
  String get presetMaxGvs;

  /// No description provided for @presetMaxStatExp.
  ///
  /// In es, this message translates to:
  /// **'Todo al máximo'**
  String get presetMaxStatExp;

  /// No description provided for @presetPerfectIvs.
  ///
  /// In es, this message translates to:
  /// **'IVs perfectos'**
  String get presetPerfectIvs;

  /// No description provided for @presetPhysWall.
  ///
  /// In es, this message translates to:
  /// **'Muro físico'**
  String get presetPhysWall;

  /// No description provided for @presetPhysical.
  ///
  /// In es, this message translates to:
  /// **'Atacante físico'**
  String get presetPhysical;

  /// No description provided for @presetSpecWall.
  ///
  /// In es, this message translates to:
  /// **'Muro especial'**
  String get presetSpecWall;

  /// No description provided for @presetSpecial.
  ///
  /// In es, this message translates to:
  /// **'Atacante especial'**
  String get presetSpecial;

  /// No description provided for @presetZeroAttack.
  ///
  /// In es, this message translates to:
  /// **'0 en Ataque'**
  String get presetZeroAttack;

  /// No description provided for @presetZeroSpeed.
  ///
  /// In es, this message translates to:
  /// **'0 en Velocidad'**
  String get presetZeroSpeed;

  /// No description provided for @redo.
  ///
  /// In es, this message translates to:
  /// **'Rehacer'**
  String get redo;

  /// No description provided for @removeItem.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get removeItem;

  /// No description provided for @restorePp.
  ///
  /// In es, this message translates to:
  /// **'Rellenar PP'**
  String get restorePp;

  /// No description provided for @revert.
  ///
  /// In es, this message translates to:
  /// **'Revertir'**
  String get revert;

  /// No description provided for @saveDraftBody.
  ///
  /// In es, this message translates to:
  /// **'Se crea una copia nueva en el Arca con estos cambios. La copia actual y el archivo original quedan intactos.'**
  String get saveDraftBody;

  /// No description provided for @saveDraftTitle.
  ///
  /// In es, this message translates to:
  /// **'Guardar en el Arca'**
  String get saveDraftTitle;

  /// No description provided for @saveFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar: {error}'**
  String saveFailed(String error);

  /// No description provided for @saveToArca.
  ///
  /// In es, this message translates to:
  /// **'Guardar en el Arca'**
  String get saveToArca;

  /// No description provided for @savedToArca.
  ///
  /// In es, this message translates to:
  /// **'Guardado como copia nueva en el Arca'**
  String get savedToArca;

  /// No description provided for @seconds.
  ///
  /// In es, this message translates to:
  /// **'Segundos'**
  String get seconds;

  /// No description provided for @sectionIdentity.
  ///
  /// In es, this message translates to:
  /// **'Identidad'**
  String get sectionIdentity;

  /// No description provided for @sectionInventory.
  ///
  /// In es, this message translates to:
  /// **'Inventario'**
  String get sectionInventory;

  /// No description provided for @sectionMoves.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get sectionMoves;

  /// No description provided for @sectionPokemon.
  ///
  /// In es, this message translates to:
  /// **'Pokémon'**
  String get sectionPokemon;

  /// No description provided for @sectionStats.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas'**
  String get sectionStats;

  /// No description provided for @sectionTrainer.
  ///
  /// In es, this message translates to:
  /// **'Entrenador original'**
  String get sectionTrainer;

  /// No description provided for @sectionTrainerTab.
  ///
  /// In es, this message translates to:
  /// **'Entrenador'**
  String get sectionTrainerTab;

  /// No description provided for @sectionTraits.
  ///
  /// In es, this message translates to:
  /// **'Nivel y rasgos'**
  String get sectionTraits;

  /// No description provided for @shinySquare.
  ///
  /// In es, this message translates to:
  /// **'Cuadrado'**
  String get shinySquare;

  /// No description provided for @shinyStar.
  ///
  /// In es, this message translates to:
  /// **'Estrella'**
  String get shinyStar;

  /// No description provided for @slotBox.
  ///
  /// In es, this message translates to:
  /// **'{box}, hueco {n}'**
  String slotBox(String box, int n);

  /// No description provided for @slotParty.
  ///
  /// In es, this message translates to:
  /// **'Equipo, hueco {n}'**
  String slotParty(int n);

  /// No description provided for @special.
  ///
  /// In es, this message translates to:
  /// **'Especial'**
  String get special;

  /// No description provided for @species.
  ///
  /// In es, this message translates to:
  /// **'Especie'**
  String get species;

  /// No description provided for @statExp.
  ///
  /// In es, this message translates to:
  /// **'Stat exp'**
  String get statExp;

  /// No description provided for @statsAtLevel.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas a nivel {level}'**
  String statsAtLevel(int level);

  /// No description provided for @teraOriginal.
  ///
  /// In es, this message translates to:
  /// **'Teratipo original'**
  String get teraOriginal;

  /// No description provided for @teraType.
  ///
  /// In es, this message translates to:
  /// **'Teratipo'**
  String get teraType;

  /// No description provided for @trainerApplied.
  ///
  /// In es, this message translates to:
  /// **'Datos del entrenador aplicados al borrador'**
  String get trainerApplied;

  /// No description provided for @trainerGender.
  ///
  /// In es, this message translates to:
  /// **'Personaje'**
  String get trainerGender;

  /// No description provided for @trainerIdLong.
  ///
  /// In es, this message translates to:
  /// **'ID de entrenador (16 bits)'**
  String get trainerIdLong;

  /// No description provided for @trainerIdNote.
  ///
  /// In es, this message translates to:
  /// **'Cambiar el ID no cambia el de tus Pokémon: los que capturaste dejarían de ser \"tuyos\".'**
  String get trainerIdNote;

  /// No description provided for @trainerName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get trainerName;

  /// No description provided for @trainerNotEditable.
  ///
  /// In es, this message translates to:
  /// **'Los datos del entrenador de este save no se pueden editar.'**
  String get trainerNotEditable;

  /// No description provided for @undo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get undo;

  /// No description provided for @unsavedChanges.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 cambio sin guardar} other{{count} cambios sin guardar}}'**
  String unsavedChanges(int count);

  /// No description provided for @useSpeciesName.
  ///
  /// In es, this message translates to:
  /// **'Usar el nombre de la especie'**
  String get useSpeciesName;

  /// No description provided for @visibleId.
  ///
  /// In es, this message translates to:
  /// **'En el juego: {id}'**
  String visibleId(String id);

  /// No description provided for @pouchMega.
  ///
  /// In es, this message translates to:
  /// **'Megapiedras'**
  String get pouchMega;

  /// No description provided for @pouchRecipes.
  ///
  /// In es, this message translates to:
  /// **'Recetas'**
  String get pouchRecipes;

  /// No description provided for @pouchSatchel.
  ///
  /// In es, this message translates to:
  /// **'Bolsa'**
  String get pouchSatchel;

  /// No description provided for @pouchStorage.
  ///
  /// In es, this message translates to:
  /// **'Almacén'**
  String get pouchStorage;

  /// No description provided for @sectionPokedex.
  ///
  /// In es, this message translates to:
  /// **'Pokédex'**
  String get sectionPokedex;

  /// No description provided for @sectionEvents.
  ///
  /// In es, this message translates to:
  /// **'Eventos'**
  String get sectionEvents;

  /// No description provided for @legalityAreaOrigin.
  ///
  /// In es, this message translates to:
  /// **'Origen y encuentro'**
  String get legalityAreaOrigin;

  /// No description provided for @legalityAreaMoves.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get legalityAreaMoves;

  /// No description provided for @legalityAreaStats.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas'**
  String get legalityAreaStats;

  /// No description provided for @legalityAreaMisc.
  ///
  /// In es, this message translates to:
  /// **'Otros datos'**
  String get legalityAreaMisc;

  /// No description provided for @legalityFix.
  ///
  /// In es, this message translates to:
  /// **'Intentar corregir'**
  String get legalityFix;

  /// No description provided for @legalityFixAll.
  ///
  /// In es, this message translates to:
  /// **'Corregir lo seguro ({n})'**
  String legalityFixAll(int n);

  /// No description provided for @legalityManual.
  ///
  /// In es, this message translates to:
  /// **'Sin corrección automática: revísalo a mano.'**
  String get legalityManual;

  /// No description provided for @legalityScope.
  ///
  /// In es, this message translates to:
  /// **'Se comprueban reglas de origen, ball, habilidad, variocolor y aprendizaje, y el encuentro (lugar, nivel y especie) contra las tablas de PKHeX. Incluye las incursiones Dinamax de Espada/Escudo; eventos y teraincursiones aún no se verifican.'**
  String get legalityScope;

  /// No description provided for @legalityFixedSnack.
  ///
  /// In es, this message translates to:
  /// **'Corrección aplicada. Revisa el resultado antes de guardar.'**
  String get legalityFixedSnack;

  /// No description provided for @dexSeen.
  ///
  /// In es, this message translates to:
  /// **'Vistos'**
  String get dexSeen;

  /// No description provided for @dexCaught.
  ///
  /// In es, this message translates to:
  /// **'Capturados'**
  String get dexCaught;

  /// No description provided for @dexShiny.
  ///
  /// In es, this message translates to:
  /// **'Variocolor vistos'**
  String get dexShiny;

  /// No description provided for @dexFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get dexFilterAll;

  /// No description provided for @dexFilterMissing.
  ///
  /// In es, this message translates to:
  /// **'Por capturar'**
  String get dexFilterMissing;

  /// No description provided for @dexFilterSeen.
  ///
  /// In es, this message translates to:
  /// **'Solo vistas'**
  String get dexFilterSeen;

  /// No description provided for @dexFilterCaught.
  ///
  /// In es, this message translates to:
  /// **'Capturadas'**
  String get dexFilterCaught;

  /// No description provided for @dexSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre o número'**
  String get dexSearch;

  /// No description provided for @dexComplete.
  ///
  /// In es, this message translates to:
  /// **'Completar'**
  String get dexComplete;

  /// No description provided for @dexCompleteShiny.
  ///
  /// In es, this message translates to:
  /// **'Completar con variocolor'**
  String get dexCompleteShiny;

  /// No description provided for @dexClear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar'**
  String get dexClear;

  /// No description provided for @dexConfirmCompleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Completar la Pokédex?'**
  String get dexConfirmCompleteTitle;

  /// No description provided for @dexConfirmCompleteBody.
  ///
  /// In es, this message translates to:
  /// **'Las {n} especies quedarán vistas y capturadas. Algunos juegos dan premios o activan eventos al completarla, así que cambia tu progreso. Puedes deshacerlo antes de guardar.'**
  String dexConfirmCompleteBody(int n);

  /// No description provided for @dexConfirmClearTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Limpiar la Pokédex?'**
  String get dexConfirmClearTitle;

  /// No description provided for @dexConfirmClearBody.
  ///
  /// In es, this message translates to:
  /// **'Se borrarán todos los registros de vistos y capturados. Puedes deshacerlo antes de guardar.'**
  String get dexConfirmClearBody;

  /// No description provided for @dexUnsupported.
  ///
  /// In es, this message translates to:
  /// **'La Pokédex de este juego todavía no se puede editar.'**
  String get dexUnsupported;

  /// No description provided for @dexNoMatch.
  ///
  /// In es, this message translates to:
  /// **'Ninguna especie coincide con el filtro.'**
  String get dexNoMatch;

  /// No description provided for @dexToggleSeen.
  ///
  /// In es, this message translates to:
  /// **'Visto'**
  String get dexToggleSeen;

  /// No description provided for @dexToggleCaught.
  ///
  /// In es, this message translates to:
  /// **'Capturado'**
  String get dexToggleCaught;

  /// No description provided for @dexToggleShiny.
  ///
  /// In es, this message translates to:
  /// **'Variocolor'**
  String get dexToggleShiny;

  /// No description provided for @eventsWarningTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambiar eventos puede romper la partida'**
  String get eventsWarningTitle;

  /// No description provided for @eventsWarningBody.
  ///
  /// In es, this message translates to:
  /// **'Flags y constantes controlan la historia, los objetos recogidos y los combates. Un valor equivocado puede bloquear el avance o hacer desaparecer personajes. Cambia solo lo que entiendas: el original queda a salvo en el Arca.'**
  String get eventsWarningBody;

  /// No description provided for @eventsFlags.
  ///
  /// In es, this message translates to:
  /// **'Flags ({n})'**
  String eventsFlags(int n);

  /// No description provided for @eventsWork.
  ///
  /// In es, this message translates to:
  /// **'Constantes ({n})'**
  String eventsWork(int n);

  /// No description provided for @eventsNamed.
  ///
  /// In es, this message translates to:
  /// **'Con nombre'**
  String get eventsNamed;

  /// No description provided for @eventsRaw.
  ///
  /// In es, this message translates to:
  /// **'Lista completa'**
  String get eventsRaw;

  /// No description provided for @eventsSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar especie, tarjeta, OT o nº de tarjeta'**
  String get eventsSearch;

  /// No description provided for @eventsUnsupported.
  ///
  /// In es, this message translates to:
  /// **'Este juego todavía no tiene editor de eventos.'**
  String get eventsUnsupported;

  /// No description provided for @eventsNoMatch.
  ///
  /// In es, this message translates to:
  /// **'Nada coincide con la búsqueda.'**
  String get eventsNoMatch;

  /// No description provided for @eventsUnnamed.
  ///
  /// In es, this message translates to:
  /// **'Sin nombre conocido'**
  String get eventsUnnamed;

  /// No description provided for @eventsNoNames.
  ///
  /// In es, this message translates to:
  /// **'Para este juego no hay tabla de nombres fiable: se muestra la lista cruda.'**
  String get eventsNoNames;

  /// No description provided for @eventsShowing.
  ///
  /// In es, this message translates to:
  /// **'Mostrando {shown} de {n}'**
  String eventsShowing(int n, String shown);

  /// No description provided for @bulkTitle.
  ///
  /// In es, this message translates to:
  /// **'Importación en bloque'**
  String get bulkTitle;

  /// No description provided for @bulkDetected.
  ///
  /// In es, this message translates to:
  /// **'Detectados ({n})'**
  String bulkDetected(int n);

  /// No description provided for @bulkDuplicates.
  ///
  /// In es, this message translates to:
  /// **'Ya en el Arca ({n})'**
  String bulkDuplicates(int n);

  /// No description provided for @bulkRepeated.
  ///
  /// In es, this message translates to:
  /// **'Repetidos en la selección ({n})'**
  String bulkRepeated(int n);

  /// No description provided for @bulkUnrecognized.
  ///
  /// In es, this message translates to:
  /// **'No reconocidos ({n})'**
  String bulkUnrecognized(int n);

  /// No description provided for @bulkIgnored.
  ///
  /// In es, this message translates to:
  /// **'{n} archivos ignorados por tamaño o tipo (ROMs, claves, imágenes…).'**
  String bulkIgnored(int n);

  /// No description provided for @bulkCloudPending.
  ///
  /// In es, this message translates to:
  /// **'{n} archivos están en iCloud y aún no se han descargado. Ábrelos en la app Archivos (o pulsa Descargar ahora) e importa de nuevo.'**
  String bulkCloudPending(int n);

  /// No description provided for @bulkUnreadable.
  ///
  /// In es, this message translates to:
  /// **'{n} carpetas no se pudieron leer y se omitieron.'**
  String bulkUnreadable(int n);

  /// No description provided for @networkShareIos.
  ///
  /// In es, this message translates to:
  /// **'iOS no permite a las apps leer carpetas de servidores de red (SMB). Mueve la carpeta a iCloud Drive o a En mi iPad, o importa directamente los archivos de save.'**
  String get networkShareIos;

  /// No description provided for @bulkDetails.
  ///
  /// In es, this message translates to:
  /// **'Detalles del escaneo'**
  String get bulkDetails;

  /// No description provided for @bulkDetailsCopy.
  ///
  /// In es, this message translates to:
  /// **'Copiar detalles'**
  String get bulkDetailsCopy;

  /// No description provided for @bulkDetailsCopied.
  ///
  /// In es, this message translates to:
  /// **'Detalles copiados'**
  String get bulkDetailsCopied;

  /// No description provided for @bulkImportNew.
  ///
  /// In es, this message translates to:
  /// **'Importar {n} nuevos'**
  String bulkImportNew(int n);

  /// No description provided for @bulkNothingNew.
  ///
  /// In es, this message translates to:
  /// **'No hay nada nuevo que importar.'**
  String get bulkNothingNew;

  /// No description provided for @bulkSubfolders.
  ///
  /// In es, this message translates to:
  /// **'{n} archivos revisados en la carpeta y sus subcarpetas.'**
  String bulkSubfolders(int n);

  /// No description provided for @archiveExport.
  ///
  /// In es, this message translates to:
  /// **'Exportar el Arca (zip)'**
  String get archiveExport;

  /// No description provided for @archiveExportDesc.
  ///
  /// In es, this message translates to:
  /// **'Todas las copias con su estructura por juego y un manifiesto JSON.'**
  String get archiveExportDesc;

  /// No description provided for @archiveRestore.
  ///
  /// In es, this message translates to:
  /// **'Restaurar desde zip'**
  String get archiveRestore;

  /// No description provided for @archiveRestoreDesc.
  ///
  /// In es, this message translates to:
  /// **'Recupera un zip exportado: añade lo que falte y salta los duplicados.'**
  String get archiveRestoreDesc;

  /// No description provided for @archiveExported.
  ///
  /// In es, this message translates to:
  /// **'Arca exportada: {n} copias.'**
  String archiveExported(int n);

  /// No description provided for @archiveEmpty.
  ///
  /// In es, this message translates to:
  /// **'El Arca está vacía: no hay nada que exportar.'**
  String get archiveEmpty;

  /// No description provided for @archiveInvalid.
  ///
  /// In es, this message translates to:
  /// **'Ese zip no es una exportación del Arca (falta manifest.json).'**
  String get archiveInvalid;

  /// No description provided for @compareAction.
  ///
  /// In es, this message translates to:
  /// **'Comparar con…'**
  String get compareAction;

  /// No description provided for @compareTitle.
  ///
  /// In es, this message translates to:
  /// **'Comparar copias'**
  String get compareTitle;

  /// No description provided for @compareBefore.
  ///
  /// In es, this message translates to:
  /// **'Antes'**
  String get compareBefore;

  /// No description provided for @compareAfter.
  ///
  /// In es, this message translates to:
  /// **'Después'**
  String get compareAfter;

  /// No description provided for @comparePick.
  ///
  /// In es, this message translates to:
  /// **'Elige la otra copia'**
  String get comparePick;

  /// No description provided for @compareTrainer.
  ///
  /// In es, this message translates to:
  /// **'Entrenador'**
  String get compareTrainer;

  /// No description provided for @compareParty.
  ///
  /// In es, this message translates to:
  /// **'Equipo'**
  String get compareParty;

  /// No description provided for @compareBoxes.
  ///
  /// In es, this message translates to:
  /// **'Cajas'**
  String get compareBoxes;

  /// No description provided for @compareInventory.
  ///
  /// In es, this message translates to:
  /// **'Inventario'**
  String get compareInventory;

  /// No description provided for @comparePokedex.
  ///
  /// In es, this message translates to:
  /// **'Pokédex'**
  String get comparePokedex;

  /// No description provided for @compareAdded.
  ///
  /// In es, this message translates to:
  /// **'Entró'**
  String get compareAdded;

  /// No description provided for @compareRemoved.
  ///
  /// In es, this message translates to:
  /// **'Salió'**
  String get compareRemoved;

  /// No description provided for @compareChanged.
  ///
  /// In es, this message translates to:
  /// **'Cambió'**
  String get compareChanged;

  /// No description provided for @compareMoved.
  ///
  /// In es, this message translates to:
  /// **'Se movió'**
  String get compareMoved;

  /// No description provided for @compareIdentical.
  ///
  /// In es, this message translates to:
  /// **'Las dos copias tienen el mismo contenido.'**
  String get compareIdentical;

  /// No description provided for @compareSummary.
  ///
  /// In es, this message translates to:
  /// **'{n} diferencias'**
  String compareSummary(int n);

  /// No description provided for @compareDexGained.
  ///
  /// In es, this message translates to:
  /// **'{n} especies nuevas en la Pokédex'**
  String compareDexGained(int n);

  /// No description provided for @compareDexLost.
  ///
  /// In es, this message translates to:
  /// **'{n} especies quitadas de la Pokédex'**
  String compareDexLost(int n);

  /// No description provided for @compareSwap.
  ///
  /// In es, this message translates to:
  /// **'Intercambiar'**
  String get compareSwap;

  /// No description provided for @fieldName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get fieldName;

  /// No description provided for @fieldTid.
  ///
  /// In es, this message translates to:
  /// **'ID'**
  String get fieldTid;

  /// No description provided for @fieldSid.
  ///
  /// In es, this message translates to:
  /// **'ID secreto'**
  String get fieldSid;

  /// No description provided for @fieldMoney.
  ///
  /// In es, this message translates to:
  /// **'Dinero'**
  String get fieldMoney;

  /// No description provided for @fieldPlayTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo de juego'**
  String get fieldPlayTime;

  /// No description provided for @fieldGender.
  ///
  /// In es, this message translates to:
  /// **'Género'**
  String get fieldGender;

  /// No description provided for @fieldSpecies.
  ///
  /// In es, this message translates to:
  /// **'Especie'**
  String get fieldSpecies;

  /// No description provided for @fieldForm.
  ///
  /// In es, this message translates to:
  /// **'Forma'**
  String get fieldForm;

  /// No description provided for @fieldNickname.
  ///
  /// In es, this message translates to:
  /// **'Mote'**
  String get fieldNickname;

  /// No description provided for @fieldLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel'**
  String get fieldLevel;

  /// No description provided for @fieldExp.
  ///
  /// In es, this message translates to:
  /// **'Experiencia'**
  String get fieldExp;

  /// No description provided for @fieldMoves.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get fieldMoves;

  /// No description provided for @fieldItem.
  ///
  /// In es, this message translates to:
  /// **'Objeto'**
  String get fieldItem;

  /// No description provided for @fieldAbility.
  ///
  /// In es, this message translates to:
  /// **'Habilidad'**
  String get fieldAbility;

  /// No description provided for @fieldNature.
  ///
  /// In es, this message translates to:
  /// **'Naturaleza'**
  String get fieldNature;

  /// No description provided for @fieldIvs.
  ///
  /// In es, this message translates to:
  /// **'IVs'**
  String get fieldIvs;

  /// No description provided for @fieldEvs.
  ///
  /// In es, this message translates to:
  /// **'EVs'**
  String get fieldEvs;

  /// No description provided for @fieldShiny.
  ///
  /// In es, this message translates to:
  /// **'Variocolor'**
  String get fieldShiny;

  /// No description provided for @fieldBall.
  ///
  /// In es, this message translates to:
  /// **'Ball'**
  String get fieldBall;

  /// No description provided for @fieldFriendship.
  ///
  /// In es, this message translates to:
  /// **'Amistad'**
  String get fieldFriendship;

  /// No description provided for @showMore.
  ///
  /// In es, this message translates to:
  /// **'Mostrar más'**
  String get showMore;

  /// No description provided for @editPokedex.
  ///
  /// In es, this message translates to:
  /// **'Pokédex actualizada'**
  String get editPokedex;

  /// No description provided for @editEvents.
  ///
  /// In es, this message translates to:
  /// **'Eventos modificados'**
  String get editEvents;

  /// No description provided for @dexRegionAll.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get dexRegionAll;

  /// No description provided for @dexRegionNational.
  ///
  /// In es, this message translates to:
  /// **'Nacional'**
  String get dexRegionNational;

  /// No description provided for @dexRegion_galar.
  ///
  /// In es, this message translates to:
  /// **'Galar'**
  String get dexRegion_galar;

  /// No description provided for @dexRegion_armor.
  ///
  /// In es, this message translates to:
  /// **'Isla de la Armadura'**
  String get dexRegion_armor;

  /// No description provided for @dexRegion_crown.
  ///
  /// In es, this message translates to:
  /// **'Corona Nieve'**
  String get dexRegion_crown;

  /// No description provided for @dexRegion_hisui.
  ///
  /// In es, this message translates to:
  /// **'Hisui'**
  String get dexRegion_hisui;

  /// No description provided for @dexRegion_paldea.
  ///
  /// In es, this message translates to:
  /// **'Paldea'**
  String get dexRegion_paldea;

  /// No description provided for @dexRegion_kitakami.
  ///
  /// In es, this message translates to:
  /// **'Kitakami'**
  String get dexRegion_kitakami;

  /// No description provided for @dexRegion_blueberry.
  ///
  /// In es, this message translates to:
  /// **'Arándano'**
  String get dexRegion_blueberry;

  /// No description provided for @dexRegion_lumiose.
  ///
  /// In es, this message translates to:
  /// **'Luminalia'**
  String get dexRegion_lumiose;

  /// No description provided for @dexRegion_hyperspace.
  ///
  /// In es, this message translates to:
  /// **'Hiperespacio'**
  String get dexRegion_hyperspace;

  /// No description provided for @dexDetailHint.
  ///
  /// In es, this message translates to:
  /// **'Mantén pulsada una especie (o clic derecho) para editar géneros y formas.'**
  String get dexDetailHint;

  /// No description provided for @dexDetailTitle.
  ///
  /// In es, this message translates to:
  /// **'Registro de la Pokédex'**
  String get dexDetailTitle;

  /// No description provided for @dexDetailSeen.
  ///
  /// In es, this message translates to:
  /// **'Visto'**
  String get dexDetailSeen;

  /// No description provided for @dexDetailCaught.
  ///
  /// In es, this message translates to:
  /// **'Capturado'**
  String get dexDetailCaught;

  /// No description provided for @dexDetailShiny.
  ///
  /// In es, this message translates to:
  /// **'Visto variocolor'**
  String get dexDetailShiny;

  /// No description provided for @dexDetailGenders.
  ///
  /// In es, this message translates to:
  /// **'Géneros vistos'**
  String get dexDetailGenders;

  /// No description provided for @dexDetailMale.
  ///
  /// In es, this message translates to:
  /// **'Macho'**
  String get dexDetailMale;

  /// No description provided for @dexDetailFemale.
  ///
  /// In es, this message translates to:
  /// **'Hembra'**
  String get dexDetailFemale;

  /// No description provided for @dexDetailGenderless.
  ///
  /// In es, this message translates to:
  /// **'Sin género'**
  String get dexDetailGenderless;

  /// No description provided for @dexDetailForms.
  ///
  /// In es, this message translates to:
  /// **'Formas vistas'**
  String get dexDetailForms;

  /// No description provided for @dexDetailForm.
  ///
  /// In es, this message translates to:
  /// **'Forma {form}'**
  String dexDetailForm(String form);

  /// No description provided for @dexDetailFormBase.
  ///
  /// In es, this message translates to:
  /// **'Base'**
  String get dexDetailFormBase;

  /// No description provided for @dexDetailFormUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No está en este juego'**
  String get dexDetailFormUnavailable;

  /// No description provided for @dexResearch.
  ///
  /// In es, this message translates to:
  /// **'Investigación'**
  String get dexResearch;

  /// No description provided for @dexResearchNote.
  ///
  /// In es, this message translates to:
  /// **'El nivel de investigación se calcula a partir de las tareas del juego; aquí solo se muestra. Completar la Pokédex no lo modifica.'**
  String get dexResearchNote;

  /// No description provided for @dexDetailApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get dexDetailApply;

  /// No description provided for @dexRegionalNumber.
  ///
  /// In es, this message translates to:
  /// **'{region} n.º {number}'**
  String dexRegionalNumber(String number, String region);

  /// No description provided for @exportVerified.
  ///
  /// In es, this message translates to:
  /// **'Exportado y verificado (checksums y contenido releídos): {path}'**
  String exportVerified(String path);

  /// No description provided for @exportVerifyFailed.
  ///
  /// In es, this message translates to:
  /// **'No se exportó: al releer el archivo generado no coincidía con el borrador ({detail}). Tu save original no se ha tocado.'**
  String exportVerifyFailed(String detail);

  /// No description provided for @legalityAreaEncounter.
  ///
  /// In es, this message translates to:
  /// **'Encuentro según las tablas del juego (lugar, nivel y especie)'**
  String get legalityAreaEncounter;

  /// No description provided for @originAdopted.
  ///
  /// In es, this message translates to:
  /// **'Adoptado de la carpeta'**
  String get originAdopted;

  /// No description provided for @originMigrated.
  ///
  /// In es, this message translates to:
  /// **'Migrado del Arca anterior'**
  String get originMigrated;

  /// No description provided for @onbEyebrow.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido a PKArkTools'**
  String get onbEyebrow;

  /// No description provided for @onbTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu Arca, en tu carpeta'**
  String get onbTitle;

  /// No description provided for @onbBody.
  ///
  /// In es, this message translates to:
  /// **'Elige una carpeta y todas tus copias vivirán ahí. Si la carpeta está en una nube que sincroniza, tus dispositivos compartirán el Arca sin hacer nada más.'**
  String get onbBody;

  /// No description provided for @onbSuggestICloud.
  ///
  /// In es, this message translates to:
  /// **'Sugerencia: crea una carpeta en iCloud Drive y tendrás el mismo Arca en el iPhone, el iPad y el Mac.'**
  String get onbSuggestICloud;

  /// No description provided for @onbSuggestDocuments.
  ///
  /// In es, this message translates to:
  /// **'Sugerencia: una carpeta en Documentos, o dentro de Google Drive, OneDrive, Dropbox o Syncthing para compartirla entre dispositivos.'**
  String get onbSuggestDocuments;

  /// No description provided for @onbChoose.
  ///
  /// In es, this message translates to:
  /// **'Elegir carpeta'**
  String get onbChoose;

  /// No description provided for @onbUseLocal.
  ///
  /// In es, this message translates to:
  /// **'Usar carpeta local de la app'**
  String get onbUseLocal;

  /// No description provided for @onbLater.
  ///
  /// In es, this message translates to:
  /// **'Puedes cambiarla cuando quieras en Ajustes.'**
  String get onbLater;

  /// No description provided for @onbPointNoAccount.
  ///
  /// In es, this message translates to:
  /// **'Sin cuentas ni inicio de sesión'**
  String get onbPointNoAccount;

  /// No description provided for @onbPointReadable.
  ///
  /// In es, this message translates to:
  /// **'Archivos legibles: Juego / Entrenador / fecha'**
  String get onbPointReadable;

  /// No description provided for @onbPointSafe.
  ///
  /// In es, this message translates to:
  /// **'Nada se sobrescribe nunca'**
  String get onbPointSafe;

  /// No description provided for @onbLegacy.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Tu copia actual se copiará a la carpeta elegida y se comprobará.} other{Tus {count} copias actuales se copiarán a la carpeta elegida y se comprobarán una a una.}}'**
  String onbLegacy(int count);

  /// No description provided for @folderPreparing.
  ///
  /// In es, this message translates to:
  /// **'Preparando el Arca…'**
  String get folderPreparing;

  /// No description provided for @folderProgress.
  ///
  /// In es, this message translates to:
  /// **'Copiando y verificando {done} de {total}'**
  String folderProgress(int done, int total);

  /// No description provided for @migrationFailures.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 copia no se pudo migrar.} other{{count} copias no se pudieron migrar.}} El Arca anterior se conserva intacta para no perder nada.'**
  String migrationFailures(int count);

  /// No description provided for @folderPickFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo usar esa carpeta: {error}'**
  String folderPickFailed(String error);

  /// No description provided for @accessLostTitle.
  ///
  /// In es, this message translates to:
  /// **'No podemos abrir tu Arca'**
  String get accessLostTitle;

  /// No description provided for @accessLostBody.
  ///
  /// In es, this message translates to:
  /// **'La app perdió el permiso sobre la carpeta o ya no está disponible (unidad desconectada, carpeta movida o permiso revocado). Tus copias siguen en la carpeta: vuelve a elegirla para continuar.'**
  String get accessLostBody;

  /// No description provided for @accessRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get accessRetry;

  /// No description provided for @accessChooseAgain.
  ///
  /// In es, this message translates to:
  /// **'Volver a elegir la carpeta'**
  String get accessChooseAgain;

  /// No description provided for @folderSection.
  ///
  /// In es, this message translates to:
  /// **'Carpeta del Arca'**
  String get folderSection;

  /// No description provided for @folderSectionDesc.
  ///
  /// In es, this message translates to:
  /// **'Todas las copias viven en esta carpeta. La base de datos de la app es solo un índice de este dispositivo y se reconstruye desde aquí.'**
  String get folderSectionDesc;

  /// No description provided for @folderSynced.
  ///
  /// In es, this message translates to:
  /// **'Sincronizada con {provider}'**
  String folderSynced(String provider);

  /// No description provided for @folderLocalOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo en este dispositivo'**
  String get folderLocalOnly;

  /// No description provided for @folderAppLocal.
  ///
  /// In es, this message translates to:
  /// **'Carpeta local de la app'**
  String get folderAppLocal;

  /// No description provided for @folderReindex.
  ///
  /// In es, this message translates to:
  /// **'Reindexar'**
  String get folderReindex;

  /// No description provided for @folderChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar carpeta…'**
  String get folderChange;

  /// No description provided for @folderChangeTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Copiar el Arca a esta carpeta?'**
  String get folderChangeTitle;

  /// No description provided for @folderChangeBody.
  ///
  /// In es, this message translates to:
  /// **'Las copias se copiarán a la carpeta nueva y se comprobará cada una por su SHA-256. La carpeta anterior nunca se toca: cuando hayas comprobado la nueva, puedes borrarla tú.'**
  String get folderChangeBody;

  /// No description provided for @folderCopy.
  ///
  /// In es, this message translates to:
  /// **'Copiar'**
  String get folderCopy;

  /// No description provided for @folderOldKept.
  ///
  /// In es, this message translates to:
  /// **'La carpeta anterior se ha quedado tal cual.'**
  String get folderOldKept;

  /// No description provided for @arcaNetworkReadOnly.
  ///
  /// In es, this message translates to:
  /// **'Esta Arca está en una carpeta de red (NAS) y es de solo lectura: PKArkTools nunca escribe, cambia, mueve ni borra nada allí.'**
  String get arcaNetworkReadOnly;

  /// No description provided for @arcaNetworkNotAllowed.
  ///
  /// In es, this message translates to:
  /// **'Las carpetas de red (NAS) sirven para importar saves, pero no como Arca. Elige iCloud Drive, una carpeta local o una carpeta sincronizada en la nube.'**
  String get arcaNetworkNotAllowed;

  /// No description provided for @networkArkReadOnly.
  ///
  /// In es, this message translates to:
  /// **'Esta Arca está en una carpeta de red (NAS). Una carpeta de red ya no puede ser el Arca: se abre en solo lectura y no se escribe nada en ella. Cópiala a una carpeta nueva (iCloud Drive, una carpeta local o una carpeta sincronizada en la nube); el NAS no se toca.'**
  String get networkArkReadOnly;

  /// No description provided for @networkArkCopy.
  ///
  /// In es, this message translates to:
  /// **'Copiar a una carpeta nueva'**
  String get networkArkCopy;

  /// No description provided for @folderChangeDone.
  ///
  /// In es, this message translates to:
  /// **'Arca en la carpeta nueva: {copied} copiadas, {skipped} ya estaban.'**
  String folderChangeDone(int copied, int skipped);

  /// No description provided for @folderLeftBehind.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 archivo suelto se quedó en la carpeta anterior.} other{{count} archivos sueltos se quedaron en la carpeta anterior.}}'**
  String folderLeftBehind(int count);

  /// No description provided for @reindexNever.
  ///
  /// In es, this message translates to:
  /// **'Aún no se ha revisado la carpeta en esta sesión.'**
  String get reindexNever;

  /// No description provided for @reindexLast.
  ///
  /// In es, this message translates to:
  /// **'Última revisión: {time}'**
  String reindexLast(String time);

  /// No description provided for @reindexResult.
  ///
  /// In es, this message translates to:
  /// **'Reindexado: {added} nuevas, {removed} quitadas, {dups} duplicadas.'**
  String reindexResult(int added, int removed, int dups);

  /// No description provided for @statBackups.
  ///
  /// In es, this message translates to:
  /// **'copias'**
  String get statBackups;

  /// No description provided for @statIssues.
  ///
  /// In es, this message translates to:
  /// **'problemas'**
  String get statIssues;

  /// No description provided for @ignoredFiles.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 archivo omitido (temporal, parcial o copia de conflicto de la nube).} other{{count} archivos omitidos (temporales, parciales o copias de conflicto de la nube).}}'**
  String ignoredFiles(int count);

  /// No description provided for @snapshotDamaged.
  ///
  /// In es, this message translates to:
  /// **'Esta copia está dañada en la carpeta del Arca.'**
  String get snapshotDamaged;

  /// No description provided for @dexSearchShort.
  ///
  /// In es, this message translates to:
  /// **'Nombre o número'**
  String get dexSearchShort;

  /// No description provided for @dexDetailHintTouch.
  ///
  /// In es, this message translates to:
  /// **'Mantén pulsada una especie para editar géneros y formas.'**
  String get dexDetailHintTouch;

  /// No description provided for @dexFilterLabel.
  ///
  /// In es, this message translates to:
  /// **'Filtrar Pokédex'**
  String get dexFilterLabel;

  /// No description provided for @onbSuggestGoogleDrive.
  ///
  /// In es, this message translates to:
  /// **'Sugerencia: elige una carpeta dentro de Google Drive para compartir el Arca con tus otros dispositivos, o en Documentos para tenerla solo en este teléfono.'**
  String get onbSuggestGoogleDrive;

  /// No description provided for @onbSuggestOneDrive.
  ///
  /// In es, this message translates to:
  /// **'Sugerencia: crea una carpeta en OneDrive y tendrás el mismo Arca en todos tus PC.'**
  String get onbSuggestOneDrive;

  /// No description provided for @onbSuggestSyncthing.
  ///
  /// In es, this message translates to:
  /// **'Sugerencia: una carpeta sincronizada con Syncthing te da el mismo Arca en todos tus equipos, sin cuentas.'**
  String get onbSuggestSyncthing;

  /// No description provided for @boxPrevious.
  ///
  /// In es, this message translates to:
  /// **'Caja anterior'**
  String get boxPrevious;

  /// No description provided for @boxNext.
  ///
  /// In es, this message translates to:
  /// **'Caja siguiente'**
  String get boxNext;

  /// No description provided for @pouchSwipeHint.
  ///
  /// In es, this message translates to:
  /// **'Desliza un objeto hacia la izquierda para quitarlo.'**
  String get pouchSwipeHint;

  /// No description provided for @cardNoParty.
  ///
  /// In es, this message translates to:
  /// **'Sin equipo en esta copia'**
  String get cardNoParty;

  /// No description provided for @checksumMinor.
  ///
  /// In es, this message translates to:
  /// **'Verificación: aviso leve'**
  String get checksumMinor;

  /// No description provided for @checksumMajor.
  ///
  /// In es, this message translates to:
  /// **'Datos dañados'**
  String get checksumMajor;

  /// No description provided for @damageMinorTitle.
  ///
  /// In es, this message translates to:
  /// **'Se lee entero, pero una verificación no coincide'**
  String get damageMinorTitle;

  /// No description provided for @damageMajorTitle.
  ///
  /// In es, this message translates to:
  /// **'Parte de este save no se puede leer'**
  String get damageMajorTitle;

  /// No description provided for @damagePartWhole.
  ///
  /// In es, this message translates to:
  /// **'Las sumas de verificación del archivo no coinciden con sus datos.'**
  String get damagePartWhole;

  /// No description provided for @damagePartTrainer.
  ///
  /// In es, this message translates to:
  /// **'El bloque del entrenador no coincide con su verificación.'**
  String get damagePartTrainer;

  /// No description provided for @damagePartParty.
  ///
  /// In es, this message translates to:
  /// **'El bloque del equipo no coincide con su verificación.'**
  String get damagePartParty;

  /// No description provided for @damagePartBoxes.
  ///
  /// In es, this message translates to:
  /// **'El bloque de cajas no coincide con su verificación.'**
  String get damagePartBoxes;

  /// No description provided for @damagePartOther.
  ///
  /// In es, this message translates to:
  /// **'Un bloque de otros datos de la partida (objetos, Pokédex, eventos…) no coincide con su verificación.'**
  String get damagePartOther;

  /// No description provided for @damagePartSignature.
  ///
  /// In es, this message translates to:
  /// **'La firma digital del save no corresponde a sus datos.'**
  String get damagePartSignature;

  /// No description provided for @damagePartFileHash.
  ///
  /// In es, this message translates to:
  /// **'El hash de verificación del archivo completo no coincide.'**
  String get damagePartFileHash;

  /// No description provided for @damagePartUnreadable.
  ///
  /// In es, this message translates to:
  /// **'Hay datos que no se pueden leer (Pokémon o valores imposibles).'**
  String get damagePartUnreadable;

  /// No description provided for @damageMinorMeaning.
  ///
  /// In es, this message translates to:
  /// **'Todos los datos se leen bien y puedes verlos. Se abrió en solo lectura porque el juego comprueba estas verificaciones: con una que no coincide, podría no cargar el save o darlo por dañado.'**
  String get damageMinorMeaning;

  /// No description provided for @damageMajorMeaning.
  ///
  /// In es, this message translates to:
  /// **'Lo que ves puede estar incompleto o ser incorrecto. Se abrió en solo lectura: no es seguro editarlo.'**
  String get damageMajorMeaning;

  /// No description provided for @damageWhy.
  ///
  /// In es, this message translates to:
  /// **'Suele pasar cuando el archivo se copió a medias, cuando es un save de otra versión o formato, o cuando otra herramienta lo editó sin recalcular sus verificaciones.'**
  String get damageWhy;

  /// No description provided for @damageMinorTodo.
  ///
  /// In es, this message translates to:
  /// **'Si el juego carga este save sin problemas, usa «Reparar checksums y exportar» para obtener una copia con las verificaciones recalculadas (la copia del Arca no se toca). Si no, vuelve a copiar el save desde la consola o el emulador.'**
  String get damageMinorTodo;

  /// No description provided for @damageMajorTodo.
  ///
  /// In es, this message translates to:
  /// **'Vuelve a copiar el save original desde la consola o el emulador e impórtalo de nuevo. Puedes exportar esta copia tal cual con «Exportar».'**
  String get damageMajorTodo;

  /// No description provided for @damageRepairExport.
  ///
  /// In es, this message translates to:
  /// **'Reparar checksums y exportar'**
  String get damageRepairExport;

  /// No description provided for @damageTechnical.
  ///
  /// In es, this message translates to:
  /// **'Detalle técnico'**
  String get damageTechnical;

  /// No description provided for @repairedSuffix.
  ///
  /// In es, this message translates to:
  /// **'reparado'**
  String get repairedSuffix;

  /// No description provided for @exportRepaired.
  ///
  /// In es, this message translates to:
  /// **'Copia reparada, verificada y exportada: {path}'**
  String exportRepaired(String path);

  /// No description provided for @versionPickMenu.
  ///
  /// In es, this message translates to:
  /// **'Fijar versión del juego…'**
  String get versionPickMenu;

  /// No description provided for @versionPickTitle.
  ///
  /// In es, this message translates to:
  /// **'Versión del juego'**
  String get versionPickTitle;

  /// No description provided for @versionPickBody.
  ///
  /// In es, this message translates to:
  /// **'El save no indica qué cartucho es. Elige uno para el color y el título; se guarda en el .json de cada copia.'**
  String get versionPickBody;

  /// No description provided for @versionUnspecified.
  ///
  /// In es, this message translates to:
  /// **'Sin especificar (pareja)'**
  String get versionUnspecified;

  /// No description provided for @versionFromSave.
  ///
  /// In es, this message translates to:
  /// **'Este save ya indica la versión: {name}.'**
  String versionFromSave(String name);

  /// No description provided for @spritesSection.
  ///
  /// In es, this message translates to:
  /// **'Iconos'**
  String get spritesSection;

  /// No description provided for @spritesSectionDesc.
  ///
  /// In es, this message translates to:
  /// **'Los sprites de Pokémon, objetos, Balls, tipos y cintas no vienen con la app: se descargan la primera vez que se ven y se guardan en la caché de la app (nunca en la carpeta del Arca). Sin conexión se muestran las iniciales.'**
  String get spritesSectionDesc;

  /// No description provided for @spritesCacheSize.
  ///
  /// In es, this message translates to:
  /// **'En caché: {size} · descarga completa: {total} ({count} iconos)'**
  String spritesCacheSize(int count, String size, String total);

  /// No description provided for @spritesDownloadAll.
  ///
  /// In es, this message translates to:
  /// **'Descargar todos los iconos ({size})'**
  String spritesDownloadAll(String size);

  /// No description provided for @spritesClear.
  ///
  /// In es, this message translates to:
  /// **'Borrar caché de iconos'**
  String get spritesClear;

  /// No description provided for @spritesProgress.
  ///
  /// In es, this message translates to:
  /// **'{done} de {total} iconos'**
  String spritesProgress(int done, int total);

  /// No description provided for @spritesDone.
  ///
  /// In es, this message translates to:
  /// **'Todos los iconos están descargados.'**
  String get spritesDone;

  /// No description provided for @spritesFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron descargar {count} iconos; vuelve a intentarlo con conexión.'**
  String spritesFailed(int count);

  /// No description provided for @spritesCancelled.
  ///
  /// In es, this message translates to:
  /// **'Descarga cancelada.'**
  String get spritesCancelled;

  /// No description provided for @spritesProgressBytes.
  ///
  /// In es, this message translates to:
  /// **'{done} de {total} iconos · {size} de {totalSize}'**
  String spritesProgressBytes(
    int done,
    int total,
    String size,
    String totalSize,
  );

  /// No description provided for @spritesOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión a Internet: no se pudo contactar con GitHub. Lo ya descargado se conserva; vuelve a intentarlo con conexión.'**
  String get spritesOffline;

  /// No description provided for @spritesCleared.
  ///
  /// In es, this message translates to:
  /// **'Caché de iconos borrada.'**
  String get spritesCleared;

  /// No description provided for @spritesCredits.
  ///
  /// In es, this message translates to:
  /// **'Iconos de Pokémon: iconos de caja de Pokémon HOME del repositorio de sprites de Smogon / Pokémon Showdown (github.com/smogon/sprites, commit {pokemonCommit}); Gigamax, Megas nuevas y formas especiales variocolor salen del mismo commit (iconos y renders de HOME, iconos de Pokémon Champions). Objetos, Balls, tipos y cintas: recursos de PKHeX (github.com/kwsch/PKHeX, commit {pkhexCommit}). Se descargan bajo demanda, nunca se incluyen. Los sprites son © Nintendo / Game Freak / The Pokémon Company.'**
  String spritesCredits(String pokemonCommit, String pkhexCommit);

  /// No description provided for @sectionOrigin.
  ///
  /// In es, this message translates to:
  /// **'Origen'**
  String get sectionOrigin;

  /// No description provided for @sectionRibbons.
  ///
  /// In es, this message translates to:
  /// **'Cintas y marcas'**
  String get sectionRibbons;

  /// No description provided for @originGame.
  ///
  /// In es, this message translates to:
  /// **'Juego de origen'**
  String get originGame;

  /// No description provided for @originPlace.
  ///
  /// In es, this message translates to:
  /// **'Lugar de captura'**
  String get originPlace;

  /// No description provided for @originHatchPlace.
  ///
  /// In es, this message translates to:
  /// **'Lugar de eclosión'**
  String get originHatchPlace;

  /// No description provided for @originLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel de encuentro'**
  String get originLevel;

  /// No description provided for @originDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get originDate;

  /// No description provided for @originEggDate.
  ///
  /// In es, this message translates to:
  /// **'Huevo recibido'**
  String get originEggDate;

  /// No description provided for @originEncounterHere.
  ///
  /// In es, this message translates to:
  /// **'aparece aquí'**
  String get originEncounterHere;

  /// No description provided for @originShowAll.
  ///
  /// In es, this message translates to:
  /// **'Mostrar todos los lugares del juego'**
  String get originShowAll;

  /// No description provided for @originOnlyValid.
  ///
  /// In es, this message translates to:
  /// **'Solo lugares donde aparece'**
  String get originOnlyValid;

  /// No description provided for @originFateful.
  ///
  /// In es, this message translates to:
  /// **'Encuentro fatídico (evento)'**
  String get originFateful;

  /// No description provided for @originEggReceived.
  ///
  /// In es, this message translates to:
  /// **'Huevo recibido en {place} el {date}'**
  String originEggReceived(String date, String place);

  /// No description provided for @originHatched.
  ///
  /// In es, this message translates to:
  /// **'Eclosionó en {place} el {date}'**
  String originHatched(String date, String place);

  /// No description provided for @originMet.
  ///
  /// In es, this message translates to:
  /// **'Capturado en {place}, nivel {nLevel}, {date}'**
  String originMet(String date, int nLevel, String place);

  /// No description provided for @originNoDate.
  ///
  /// In es, this message translates to:
  /// **'sin fecha (Gen 3)'**
  String get originNoDate;

  /// No description provided for @originTrainer.
  ///
  /// In es, this message translates to:
  /// **'Entrenador original: {name} (ID {tid})'**
  String originTrainer(String name, String tid);

  /// No description provided for @originHomeTracker.
  ///
  /// In es, this message translates to:
  /// **'Pasó por Pokémon HOME (rastreador {tracker})'**
  String originHomeTracker(String tracker);

  /// No description provided for @originNotInGame.
  ///
  /// In es, this message translates to:
  /// **'Esta especie no aparece en las tablas de encuentros de su juego de origen (¿evento, intercambio o huevo?).'**
  String get originNotInGame;

  /// No description provided for @originValidPlaces.
  ///
  /// In es, this message translates to:
  /// **'El lugar o el nivel no cuadran con su juego. Lugares válidos: {places}'**
  String originValidPlaces(String places);

  /// No description provided for @transferPalPark.
  ///
  /// In es, this message translates to:
  /// **'Parque Compi'**
  String get transferPalPark;

  /// No description provided for @transferPokeTransfer.
  ///
  /// In es, this message translates to:
  /// **'Pokétransfer'**
  String get transferPokeTransfer;

  /// No description provided for @transferTransporter.
  ///
  /// In es, this message translates to:
  /// **'Poké Transporter / Banco'**
  String get transferTransporter;

  /// No description provided for @transferVirtualConsole.
  ///
  /// In es, this message translates to:
  /// **'Consola Virtual → Poké Transporter'**
  String get transferVirtualConsole;

  /// No description provided for @transferBank.
  ///
  /// In es, this message translates to:
  /// **'Pokémon Banco'**
  String get transferBank;

  /// No description provided for @ribbonsContest.
  ///
  /// In es, this message translates to:
  /// **'Concursos'**
  String get ribbonsContest;

  /// No description provided for @ribbonsBattle.
  ///
  /// In es, this message translates to:
  /// **'Batalla'**
  String get ribbonsBattle;

  /// No description provided for @ribbonsCommemorative.
  ///
  /// In es, this message translates to:
  /// **'Conmemorativas'**
  String get ribbonsCommemorative;

  /// No description provided for @ribbonsEvent.
  ///
  /// In es, this message translates to:
  /// **'Eventos'**
  String get ribbonsEvent;

  /// No description provided for @ribbonsMarks.
  ///
  /// In es, this message translates to:
  /// **'Marcas'**
  String get ribbonsMarks;

  /// No description provided for @ribbonsOwned.
  ///
  /// In es, this message translates to:
  /// **'{count} de {nTotal}'**
  String ribbonsOwned(int count, int nTotal);

  /// No description provided for @ribbonsOnlyOwned.
  ///
  /// In es, this message translates to:
  /// **'Solo las que tiene'**
  String get ribbonsOnlyOwned;

  /// No description provided for @ribbonsGiveAll.
  ///
  /// In es, this message translates to:
  /// **'Dar todas las válidas'**
  String get ribbonsGiveAll;

  /// No description provided for @ribbonsRemoveAll.
  ///
  /// In es, this message translates to:
  /// **'Quitar todas'**
  String get ribbonsRemoveAll;

  /// No description provided for @ribbonsGiven.
  ///
  /// In es, this message translates to:
  /// **'{count} cintas añadidas.'**
  String ribbonsGiven(int count);

  /// No description provided for @ribbonsNone.
  ///
  /// In es, this message translates to:
  /// **'No tiene cintas ni marcas.'**
  String get ribbonsNone;

  /// No description provided for @ribbonHas.
  ///
  /// In es, this message translates to:
  /// **'La tiene'**
  String get ribbonHas;

  /// No description provided for @ribbonAffixed.
  ///
  /// In es, this message translates to:
  /// **'Cinta mostrada'**
  String get ribbonAffixed;

  /// No description provided for @ribbonAffixedHint.
  ///
  /// In es, this message translates to:
  /// **'Se muestra junto a su nombre (título).'**
  String get ribbonAffixedHint;

  /// No description provided for @ribbonAffixedNow.
  ///
  /// In es, this message translates to:
  /// **'Muestra: {name}'**
  String ribbonAffixedNow(String name);

  /// No description provided for @ribbonEventOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo se repartió en eventos.'**
  String get ribbonEventOnly;

  /// No description provided for @ribbonEncounterMark.
  ///
  /// In es, this message translates to:
  /// **'Marca de encuentro: la pone el juego al capturarlo.'**
  String get ribbonEncounterMark;

  /// No description provided for @ribbonObtainable.
  ///
  /// In es, this message translates to:
  /// **'Se puede conseguir en los juegos por los que pudo pasar.'**
  String get ribbonObtainable;

  /// No description provided for @ribbonNotObtainable.
  ///
  /// In es, this message translates to:
  /// **'No se puede conseguir en los juegos por los que pudo pasar.'**
  String get ribbonNotObtainable;

  /// No description provided for @originDateUnknown.
  ///
  /// In es, this message translates to:
  /// **'sin fecha'**
  String get originDateUnknown;

  /// No description provided for @filtersAction.
  ///
  /// In es, this message translates to:
  /// **'Filtros'**
  String get filtersAction;

  /// No description provided for @filtersTitle.
  ///
  /// In es, this message translates to:
  /// **'Filtros'**
  String get filtersTitle;

  /// No description provided for @filtersClear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar'**
  String get filtersClear;

  /// No description provided for @filtersClearAll.
  ///
  /// In es, this message translates to:
  /// **'Limpiar filtros'**
  String get filtersClearAll;

  /// No description provided for @filtersShow.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Ninguna partida} =1{Ver 1 partida} other{Ver {count} partidas}}'**
  String filtersShow(int count);

  /// No description provided for @filtersResults.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 partida de {nTotal}} other{{count} partidas de {nTotal}}}'**
  String filtersResults(int count, int nTotal);

  /// No description provided for @filtersNoMatchTitle.
  ///
  /// In es, this message translates to:
  /// **'Ninguna partida coincide'**
  String get filtersNoMatchTitle;

  /// No description provided for @filtersNoMatchBody.
  ///
  /// In es, this message translates to:
  /// **'Prueba a quitar algún filtro o cambia la búsqueda.'**
  String get filtersNoMatchBody;

  /// No description provided for @filtersRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar filtro {label}'**
  String filtersRemove(String label);

  /// No description provided for @sortLabel.
  ///
  /// In es, this message translates to:
  /// **'Ordenar'**
  String get sortLabel;

  /// No description provided for @sortRecent.
  ///
  /// In es, this message translates to:
  /// **'Más reciente'**
  String get sortRecent;

  /// No description provided for @sortTrainer.
  ///
  /// In es, this message translates to:
  /// **'Entrenador'**
  String get sortTrainer;

  /// No description provided for @sortGame.
  ///
  /// In es, this message translates to:
  /// **'Juego / generación'**
  String get sortGame;

  /// No description provided for @sortPlayTime.
  ///
  /// In es, this message translates to:
  /// **'Horas de juego'**
  String get sortPlayTime;

  /// No description provided for @sortCopies.
  ///
  /// In es, this message translates to:
  /// **'Número de copias'**
  String get sortCopies;

  /// No description provided for @filterGeneration.
  ///
  /// In es, this message translates to:
  /// **'Generación'**
  String get filterGeneration;

  /// No description provided for @filterGenShort.
  ///
  /// In es, this message translates to:
  /// **'Gen {gen}'**
  String filterGenShort(int gen);

  /// No description provided for @filterPlatform.
  ///
  /// In es, this message translates to:
  /// **'Consola'**
  String get filterPlatform;

  /// No description provided for @filterSource.
  ///
  /// In es, this message translates to:
  /// **'Origen'**
  String get filterSource;

  /// No description provided for @sourceEmulator.
  ///
  /// In es, this message translates to:
  /// **'Emulador'**
  String get sourceEmulator;

  /// No description provided for @sourceMobile.
  ///
  /// In es, this message translates to:
  /// **'Port Android/iOS'**
  String get sourceMobile;

  /// No description provided for @sourceCheckpoint.
  ///
  /// In es, this message translates to:
  /// **'Checkpoint/JKSM'**
  String get sourceCheckpoint;

  /// No description provided for @sourceCartridge.
  ///
  /// In es, this message translates to:
  /// **'Cartucho'**
  String get sourceCartridge;

  /// No description provided for @sourceOther.
  ///
  /// In es, this message translates to:
  /// **'Otro / desconocido'**
  String get sourceOther;

  /// No description provided for @filterGame.
  ///
  /// In es, this message translates to:
  /// **'Juego'**
  String get filterGame;

  /// No description provided for @filterStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get filterStatus;

  /// No description provided for @statusDamaged.
  ///
  /// In es, this message translates to:
  /// **'Con avisos de daño'**
  String get statusDamaged;

  /// No description provided for @statusLegality.
  ///
  /// In es, this message translates to:
  /// **'Con avisos de legalidad'**
  String get statusLegality;

  /// No description provided for @statusEdited.
  ///
  /// In es, this message translates to:
  /// **'Editadas por mí'**
  String get statusEdited;

  /// No description provided for @statusMultiple.
  ///
  /// In es, this message translates to:
  /// **'Con varias copias'**
  String get statusMultiple;

  /// No description provided for @legalityScanning.
  ///
  /// In es, this message translates to:
  /// **'Revisando legalidad… {done} de {nTotal}'**
  String legalityScanning(int done, int nTotal);

  /// No description provided for @filterDate.
  ///
  /// In es, this message translates to:
  /// **'Última copia'**
  String get filterDate;

  /// No description provided for @datePresetWeek.
  ///
  /// In es, this message translates to:
  /// **'Última semana'**
  String get datePresetWeek;

  /// No description provided for @datePresetMonth.
  ///
  /// In es, this message translates to:
  /// **'Último mes'**
  String get datePresetMonth;

  /// No description provided for @datePresetYear.
  ///
  /// In es, this message translates to:
  /// **'Último año'**
  String get datePresetYear;

  /// No description provided for @dateCustom.
  ///
  /// In es, this message translates to:
  /// **'Elegir fechas…'**
  String get dateCustom;

  /// No description provided for @dateRange.
  ///
  /// In es, this message translates to:
  /// **'{from} – {to}'**
  String dateRange(String from, String to);

  /// No description provided for @spritesOnDisk.
  ///
  /// In es, this message translates to:
  /// **'Guardados y válidos: {nValid} de {nTotal} iconos.'**
  String spritesOnDisk(int nTotal, int nValid);

  /// No description provided for @spritesMissing.
  ///
  /// In es, this message translates to:
  /// **'Faltan {count} iconos o están dañados (vacíos o cortados): «Reparar iconos» descarga solo esos.'**
  String spritesMissing(int count);

  /// No description provided for @spritesRepair.
  ///
  /// In es, this message translates to:
  /// **'Reparar iconos ({count})'**
  String spritesRepair(int count);

  /// No description provided for @spritesIncomplete.
  ///
  /// In es, this message translates to:
  /// **'La descarga terminó, pero faltan {count} iconos. Pulsa «Reparar iconos» con conexión.'**
  String spritesIncomplete(int count);

  /// No description provided for @originRestored.
  ///
  /// In es, this message translates to:
  /// **'Restaurada'**
  String get originRestored;

  /// No description provided for @currentVersionTitle.
  ///
  /// In es, this message translates to:
  /// **'Versión actual · {date}'**
  String currentVersionTitle(String date);

  /// No description provided for @mainFileLabel.
  ///
  /// In es, this message translates to:
  /// **'En la carpeta como «{name}», lista para copiar al juego o al emulador.'**
  String mainFileLabel(String name);

  /// No description provided for @openFolder.
  ///
  /// In es, this message translates to:
  /// **'Abrir carpeta'**
  String get openFolder;

  /// No description provided for @openFolderTitle.
  ///
  /// In es, this message translates to:
  /// **'Carpeta de la partida'**
  String get openFolderTitle;

  /// No description provided for @openFolderBody.
  ///
  /// In es, this message translates to:
  /// **'Dentro de la carpeta del Arca ({root}):\n\n{path}'**
  String openFolderBody(String path, String root);

  /// No description provided for @copyPath.
  ///
  /// In es, this message translates to:
  /// **'Copiar ruta'**
  String get copyPath;

  /// No description provided for @pathCopied.
  ///
  /// In es, this message translates to:
  /// **'Ruta copiada'**
  String get pathCopied;

  /// No description provided for @historyCount.
  ///
  /// In es, this message translates to:
  /// **'Historial ({count})'**
  String historyCount(int count);

  /// No description provided for @historyFoldedHint.
  ///
  /// In es, this message translates to:
  /// **'Todas las copias, de la más reciente a la más antigua. Nunca se modifican.'**
  String get historyFoldedHint;

  /// No description provided for @mainModifiedTitle.
  ///
  /// In es, this message translates to:
  /// **'El archivo principal cambió fuera de la app'**
  String get mainModifiedTitle;

  /// No description provided for @mainModifiedBody.
  ///
  /// In es, this message translates to:
  /// **'«{name}» no coincide con ninguna copia del historial (¿copiaste encima un save nuevo?). Guárdalo como copia nueva para conservarlo; nunca se borra.'**
  String mainModifiedBody(String name);

  /// No description provided for @saveAsNewCopy.
  ///
  /// In es, this message translates to:
  /// **'Guardar como nueva copia'**
  String get saveAsNewCopy;

  /// No description provided for @savedAsNewCopy.
  ///
  /// In es, this message translates to:
  /// **'Guardado en el historial: {name}'**
  String savedAsNewCopy(String name);

  /// No description provided for @restoreAsCurrentTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Restaurar como versión actual?'**
  String get restoreAsCurrentTitle;

  /// No description provided for @restoreAsCurrentBody.
  ///
  /// In es, this message translates to:
  /// **'Se creará una entrada nueva en el historial con esta copia y el archivo principal («{name}») pasará a ser esta versión. Ninguna copia del historial se modifica.'**
  String restoreAsCurrentBody(String name);

  /// No description provided for @restoreAlsoSource.
  ///
  /// In es, this message translates to:
  /// **'Restaurar y escribir en el original'**
  String get restoreAlsoSource;

  /// No description provided for @restoredAsCurrent.
  ///
  /// In es, this message translates to:
  /// **'Copia restaurada como versión actual'**
  String get restoredAsCurrent;

  /// No description provided for @restoredNote.
  ///
  /// In es, this message translates to:
  /// **'Restaurada desde la copia del {date}'**
  String restoredNote(String date);

  /// No description provided for @arcaLayoutTitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo se organiza la carpeta'**
  String get arcaLayoutTitle;

  /// No description provided for @arcaLayoutDesc.
  ///
  /// In es, this message translates to:
  /// **'Cada partida tiene su carpeta con la última versión, con el nombre que usa el juego (main, SaveData.bin, Esmeralda.sav…), lista para copiar al juego o al emulador. Debajo, historial/ guarda todas las copias sin modificarlas nunca. La última versión es una copia derivada: se regenera siempre desde el historial, así que nada se pierde aunque la borres o la cambies.'**
  String get arcaLayoutDesc;

  /// No description provided for @historyMigrated.
  ///
  /// In es, this message translates to:
  /// **'Carpeta actualizada: {count} copias movidas a historial/'**
  String historyMigrated(int count);

  /// No description provided for @originInbox.
  ///
  /// In es, this message translates to:
  /// **'Bandeja de entrada'**
  String get originInbox;

  /// No description provided for @gameFoldersQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Quieres crear las carpetas de tus juegos?'**
  String get gameFoldersQuestion;

  /// No description provided for @gameFoldersQuestionBody.
  ///
  /// In es, this message translates to:
  /// **'Así sabrás dónde dejar cada save: PKArkTools lo recoge solo y lo guarda con su historial.'**
  String get gameFoldersQuestionBody;

  /// No description provided for @gameFoldersAll.
  ///
  /// In es, this message translates to:
  /// **'Sí, todos los juegos'**
  String get gameFoldersAll;

  /// No description provided for @gameFoldersChoose.
  ///
  /// In es, this message translates to:
  /// **'Elegir juegos…'**
  String get gameFoldersChoose;

  /// No description provided for @gameFoldersNotNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get gameFoldersNotNow;

  /// No description provided for @gameFoldersCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear carpetas de juegos'**
  String get gameFoldersCreate;

  /// No description provided for @gameFoldersCreateDesc.
  ///
  /// In es, this message translates to:
  /// **'Una carpeta por juego con un LEEME que dice qué save dejar. Lo que dejes ahí se recoge solo.'**
  String get gameFoldersCreateDesc;

  /// No description provided for @gameFoldersPickerTitle.
  ///
  /// In es, this message translates to:
  /// **'Carpetas de juegos'**
  String get gameFoldersPickerTitle;

  /// No description provided for @gameFoldersPickAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get gameFoldersPickAll;

  /// No description provided for @gameFoldersPickNone.
  ///
  /// In es, this message translates to:
  /// **'Ninguno'**
  String get gameFoldersPickNone;

  /// No description provided for @gameFoldersPickOwned.
  ///
  /// In es, this message translates to:
  /// **'Los que tengo'**
  String get gameFoldersPickOwned;

  /// No description provided for @gameFoldersGeneration.
  ///
  /// In es, this message translates to:
  /// **'Generación {n}'**
  String gameFoldersGeneration(int n);

  /// No description provided for @gameFoldersExists.
  ///
  /// In es, this message translates to:
  /// **'ya existe'**
  String get gameFoldersExists;

  /// No description provided for @gameFoldersConfirm.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Crear 1 carpeta} other{Crear {count} carpetas}}'**
  String gameFoldersConfirm(int count);

  /// No description provided for @gameFoldersDone.
  ///
  /// In es, this message translates to:
  /// **'Carpetas creadas: {created} (ya existían: {existing})'**
  String gameFoldersDone(String created, String existing);

  /// No description provided for @inboxAdoptedToast.
  ///
  /// In es, this message translates to:
  /// **'Recogido de la bandeja: {files}'**
  String inboxAdoptedToast(String files);

  /// No description provided for @inboxProblemsToast.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 save de la bandeja necesita tu atención} other{{count} saves de la bandeja necesitan tu atención}}'**
  String inboxProblemsToast(int count);

  /// No description provided for @inboxSee.
  ///
  /// In es, this message translates to:
  /// **'Ver'**
  String get inboxSee;

  /// No description provided for @problemsNone.
  ///
  /// In es, this message translates to:
  /// **'Arca sin problemas'**
  String get problemsNone;

  /// No description provided for @problemsSummary.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 problema en el Arca} other{{n} problemas en el Arca}}'**
  String problemsSummary(int n);

  /// No description provided for @problemsErrors.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 error} other{{n} errores}}'**
  String problemsErrors(int n);

  /// No description provided for @problemsWarnings.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 aviso} other{{n} avisos}}'**
  String problemsWarnings(int n);

  /// No description provided for @problemsFixAll.
  ///
  /// In es, this message translates to:
  /// **'Arreglar todo'**
  String get problemsFixAll;

  /// No description provided for @problemsFix.
  ///
  /// In es, this message translates to:
  /// **'Arreglar'**
  String get problemsFix;

  /// No description provided for @problemsIgnore.
  ///
  /// In es, this message translates to:
  /// **'Ignorar'**
  String get problemsIgnore;

  /// No description provided for @problemsFixGroup.
  ///
  /// In es, this message translates to:
  /// **'Arreglar ({n})'**
  String problemsFixGroup(int n);

  /// No description provided for @problemsIgnoreGroup.
  ///
  /// In es, this message translates to:
  /// **'Ignorar ({n})'**
  String problemsIgnoreGroup(int n);

  /// No description provided for @problemsShowIgnored.
  ///
  /// In es, this message translates to:
  /// **'Mostrar ignorados ({n})'**
  String problemsShowIgnored(int n);

  /// No description provided for @problemsHideIgnored.
  ///
  /// In es, this message translates to:
  /// **'Ocultar ignorados'**
  String get problemsHideIgnored;

  /// No description provided for @problemsUnignore.
  ///
  /// In es, this message translates to:
  /// **'Dejar de ignorar'**
  String get problemsUnignore;

  /// No description provided for @problemsIgnoredHint.
  ///
  /// In es, this message translates to:
  /// **'No vuelven a avisar mientras el archivo no cambie. Se guardan solo en este dispositivo.'**
  String get problemsIgnoredHint;

  /// No description provided for @problemsMore.
  ///
  /// In es, this message translates to:
  /// **'y {n} más'**
  String problemsMore(int n);

  /// No description provided for @problemsConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{¿Arreglar 1 problema?} other{¿Arreglar {n} problemas?}}'**
  String problemsConfirmTitle(int n);

  /// No description provided for @problemsConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Los .json se regeneran desde sus saves, los saves sueltos se adoptan y las copias que ya están en el historial se retiran. Nada se borra: lo que no se pueda reparar se mueve a PKArkTools/_cuarentena/ con una nota.'**
  String get problemsConfirmBody;

  /// No description provided for @problemsFixing.
  ///
  /// In es, this message translates to:
  /// **'Arreglando {nDone} de {nTotal}…'**
  String problemsFixing(int nDone, int nTotal);

  /// No description provided for @problemsResultFixed.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 arreglado} other{{n} arreglados}}'**
  String problemsResultFixed(int n);

  /// No description provided for @problemsResultQuarantined.
  ///
  /// In es, this message translates to:
  /// **'{n} en cuarentena'**
  String problemsResultQuarantined(int n);

  /// No description provided for @problemsResultFailed.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 sin arreglar} other{{n} sin arreglar}}'**
  String problemsResultFailed(int n);

  /// No description provided for @problemsSeeSettings.
  ///
  /// In es, this message translates to:
  /// **'Ver en Ajustes'**
  String get problemsSeeSettings;

  /// No description provided for @problemCorruptSidecar.
  ///
  /// In es, this message translates to:
  /// **'.json dañado'**
  String get problemCorruptSidecar;

  /// No description provided for @problemCorruptSidecarDesc.
  ///
  /// In es, this message translates to:
  /// **'No se puede leer. Arreglar lo regenera releyendo su save.'**
  String get problemCorruptSidecarDesc;

  /// No description provided for @problemMissingSidecar.
  ///
  /// In es, this message translates to:
  /// **'Save sin su .json'**
  String get problemMissingSidecar;

  /// No description provided for @problemMissingSidecarDesc.
  ///
  /// In es, this message translates to:
  /// **'Puede estar sincronizándose. Arreglar crea el .json desde el save.'**
  String get problemMissingSidecarDesc;

  /// No description provided for @problemMissingSave.
  ///
  /// In es, this message translates to:
  /// **'.json sin su save'**
  String get problemMissingSave;

  /// No description provided for @problemMissingSaveDesc.
  ///
  /// In es, this message translates to:
  /// **'Puede estar sincronizándose. Arreglar aparta el .json a la cuarentena.'**
  String get problemMissingSaveDesc;

  /// No description provided for @problemContentMismatch.
  ///
  /// In es, this message translates to:
  /// **'El save no coincide con su .json'**
  String get problemContentMismatch;

  /// No description provided for @problemContentMismatchDesc.
  ///
  /// In es, this message translates to:
  /// **'Se cambió por fuera. Arreglar guarda su contenido como copia nueva y aparta la pareja antigua.'**
  String get problemContentMismatchDesc;

  /// No description provided for @problemUnreadable.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer'**
  String get problemUnreadable;

  /// No description provided for @problemUnreadableDesc.
  ///
  /// In es, this message translates to:
  /// **'Permiso o archivo bloqueado. Arreglar lo vuelve a leer y regenera el .json.'**
  String get problemUnreadableDesc;

  /// No description provided for @problemMainFailed.
  ///
  /// In es, this message translates to:
  /// **'Última versión sin actualizar'**
  String get problemMainFailed;

  /// No description provided for @problemMainFailedDesc.
  ///
  /// In es, this message translates to:
  /// **'No se pudo escribir el archivo principal o ultima.json. Arreglar los reconstruye desde el historial.'**
  String get problemMainFailedDesc;

  /// No description provided for @problemInboxUnreadable.
  ///
  /// In es, this message translates to:
  /// **'Bandeja: no es un save legible'**
  String get problemInboxUnreadable;

  /// No description provided for @problemInboxUnreadableDesc.
  ///
  /// In es, this message translates to:
  /// **'Arreglar lo aparta a la cuarentena.'**
  String get problemInboxUnreadableDesc;

  /// No description provided for @problemInboxWrongGame.
  ///
  /// In es, this message translates to:
  /// **'Bandeja: save de otro juego'**
  String get problemInboxWrongGame;

  /// No description provided for @problemInboxWrongGameDesc.
  ///
  /// In es, this message translates to:
  /// **'Arreglar lo guarda en la partida de su juego.'**
  String get problemInboxWrongGameDesc;

  /// No description provided for @problemModifiedMain.
  ///
  /// In es, this message translates to:
  /// **'Última versión cambiada a mano'**
  String get problemModifiedMain;

  /// No description provided for @problemModifiedMainDesc.
  ///
  /// In es, this message translates to:
  /// **'Su contenido no está en el historial. Arreglar lo guarda como copia nueva; el archivo se queda.'**
  String get problemModifiedMainDesc;

  /// No description provided for @problemConflictCopy.
  ///
  /// In es, this message translates to:
  /// **'Copia de conflicto de la nube'**
  String get problemConflictCopy;

  /// No description provided for @problemConflictCopyDesc.
  ///
  /// In es, this message translates to:
  /// **'Si su contenido ya está en el historial, Arreglar la retira; si no, la adopta.'**
  String get problemConflictCopyDesc;

  /// No description provided for @problemLooseSave.
  ///
  /// In es, this message translates to:
  /// **'Save suelto'**
  String get problemLooseSave;

  /// No description provided for @problemLooseSaveDesc.
  ///
  /// In es, this message translates to:
  /// **'Copiado a mano fuera de su sitio. Arreglar detecta su juego y lo guarda en el historial.'**
  String get problemLooseSaveDesc;

  /// No description provided for @problemDuplicateCopy.
  ///
  /// In es, this message translates to:
  /// **'Copias duplicadas en el historial'**
  String get problemDuplicateCopy;

  /// No description provided for @problemDuplicateCopyDesc.
  ///
  /// In es, this message translates to:
  /// **'Mismo contenido (SHA-256) que una copia más antigua de la misma partida. Arreglar conserva la más antigua y aparta las demás, con su .json, a _cuarentena/duplicados/.'**
  String get problemDuplicateCopyDesc;

  /// No description provided for @problemDuplicateOf.
  ///
  /// In es, this message translates to:
  /// **'Igual que {name}, que se conserva'**
  String problemDuplicateOf(String name);

  /// No description provided for @folderNetwork.
  ///
  /// In es, this message translates to:
  /// **'Carpeta de red (NAS) · {name}'**
  String folderNetwork(String name);

  /// No description provided for @folderNetworkHint.
  ///
  /// In es, this message translates to:
  /// **'En una carpeta de red los cambios de otros dispositivos se buscan cada minuto mientras la app está abierta y al volver a ella.'**
  String get folderNetworkHint;

  /// No description provided for @networkLostTitle.
  ///
  /// In es, this message translates to:
  /// **'Carpeta de red no disponible'**
  String get networkLostTitle;

  /// No description provided for @networkLostBody.
  ///
  /// In es, this message translates to:
  /// **'Tu Arca está en una carpeta de red ({name}) que ahora no está montada o no responde. Conéctate al NAS (en el Mac: Finder → Ir → Conectarse al servidor) y pulsa Reintentar. Mientras tanto no se crea, mueve ni borra nada.'**
  String networkLostBody(String name);

  /// No description provided for @accessChooseOther.
  ///
  /// In es, this message translates to:
  /// **'Elegir otra'**
  String get accessChooseOther;

  /// No description provided for @importProgress.
  ///
  /// In es, this message translates to:
  /// **'Importando {done} de {total}…'**
  String importProgress(String done, String total);

  /// No description provided for @updateCheck.
  ///
  /// In es, this message translates to:
  /// **'Buscar actualizaciones'**
  String get updateCheck;

  /// No description provided for @updateChecking.
  ///
  /// In es, this message translates to:
  /// **'Buscando…'**
  String get updateChecking;

  /// No description provided for @updateCurrent.
  ///
  /// In es, this message translates to:
  /// **'Versión {version}'**
  String updateCurrent(String version);

  /// No description provided for @updateUpToDate.
  ///
  /// In es, this message translates to:
  /// **'Tienes la última versión ({version}).'**
  String updateUpToDate(String version);

  /// No description provided for @updateAutoCheck.
  ///
  /// In es, this message translates to:
  /// **'Buscar actualizaciones automáticamente'**
  String get updateAutoCheck;

  /// No description provided for @updateAutoCheckDesc.
  ///
  /// In es, this message translates to:
  /// **'Al abrir la app, como mucho una vez al día. Solo consulta a GitHub; no se envía nada tuyo.'**
  String get updateAutoCheckDesc;

  /// No description provided for @updateBannerTitle.
  ///
  /// In es, this message translates to:
  /// **'PKArkTools {version} disponible'**
  String updateBannerTitle(String version);

  /// No description provided for @updateBannerBody.
  ///
  /// In es, this message translates to:
  /// **'Mira las novedades y actualiza cuando quieras.'**
  String get updateBannerBody;

  /// No description provided for @updateNotes.
  ///
  /// In es, this message translates to:
  /// **'Novedades'**
  String get updateNotes;

  /// No description provided for @updateNow.
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get updateNow;

  /// No description provided for @updateDownload.
  ///
  /// In es, this message translates to:
  /// **'Descargar'**
  String get updateDownload;

  /// No description provided for @updateSkip.
  ///
  /// In es, this message translates to:
  /// **'Omitir esta versión'**
  String get updateSkip;

  /// No description provided for @updateLater.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get updateLater;

  /// No description provided for @updateSkipped.
  ///
  /// In es, this message translates to:
  /// **'No volverás a ver el aviso de la {version}.'**
  String updateSkipped(String version);

  /// No description provided for @updateOpenPage.
  ///
  /// In es, this message translates to:
  /// **'Abrir la página del release'**
  String get updateOpenPage;

  /// No description provided for @updateDownloading.
  ///
  /// In es, this message translates to:
  /// **'Descargando {done} de {total}…'**
  String updateDownloading(String done, String total);

  /// No description provided for @updateVerifying.
  ///
  /// In es, this message translates to:
  /// **'Comprobando la firma del APK…'**
  String get updateVerifying;

  /// No description provided for @updateCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get updateCancel;

  /// No description provided for @updateInstalling.
  ///
  /// In es, this message translates to:
  /// **'Confirma la instalación en la ventana de Android. La app se cerrará y se abrirá ya actualizada, con tus copias y ajustes.'**
  String get updateInstalling;

  /// No description provided for @updateAndroidHint.
  ///
  /// In es, this message translates to:
  /// **'Se descarga el APK de GitHub, se comprueba que está firmado con la misma clave que esta app y Android te pide confirmar. Tus copias, ajustes y la carpeta del Arca se conservan.'**
  String get updateAndroidHint;

  /// No description provided for @updateDesktopHint.
  ///
  /// In es, this message translates to:
  /// **'Se descarga el archivo del release; luego lo instalas tú. Tus copias y ajustes se conservan.'**
  String get updateDesktopHint;

  /// No description provided for @updateIosHint.
  ///
  /// In es, this message translates to:
  /// **'En iPhone y iPad no se puede instalar desde la app: se abre la página del release.'**
  String get updateIosHint;

  /// No description provided for @updatePermissionTitle.
  ///
  /// In es, this message translates to:
  /// **'Permitir instalar la actualización'**
  String get updatePermissionTitle;

  /// No description provided for @updatePermissionBody.
  ///
  /// In es, this message translates to:
  /// **'Android solo deja que PKArkTools instale su propia actualización si se lo permites una vez. En la pantalla que se abre, activa «Permitir de esta fuente», vuelve aquí y pulsa otra vez «Actualizar».'**
  String get updatePermissionBody;

  /// No description provided for @updatePermissionOpen.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes'**
  String get updatePermissionOpen;

  /// No description provided for @updateSaved.
  ///
  /// In es, this message translates to:
  /// **'Guardado en {path}'**
  String updateSaved(String path);

  /// No description provided for @updateShowFolder.
  ///
  /// In es, this message translates to:
  /// **'Mostrar en la carpeta'**
  String get updateShowFolder;

  /// No description provided for @updateStepsMacos.
  ///
  /// In es, this message translates to:
  /// **'Cierra PKArkTools, descomprime el zip y arrastra PKArkTools.app a Aplicaciones sustituyendo la anterior. Ábrela de nuevo.'**
  String get updateStepsMacos;

  /// No description provided for @updateStepsWindows.
  ///
  /// In es, this message translates to:
  /// **'Cierra PKArkTools y ejecuta el instalador: actualiza la versión instalada.'**
  String get updateStepsWindows;

  /// No description provided for @updateStepsLinux.
  ///
  /// In es, this message translates to:
  /// **'Cierra PKArkTools, descomprime el tar.gz y sustituye la carpeta anterior por la nueva.'**
  String get updateStepsLinux;

  /// No description provided for @updateErrorNetwork.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar con GitHub. Revisa la conexión e inténtalo de nuevo.'**
  String get updateErrorNetwork;

  /// No description provided for @updateErrorRate.
  ///
  /// In es, this message translates to:
  /// **'GitHub limita las consultas que puede hacer cada conexión y la tuya ya las ha gastado. No es un fallo de la app. Inténtalo dentro de un rato o abre la página de descargas.'**
  String get updateErrorRate;

  /// No description provided for @updateErrorRateAt.
  ///
  /// In es, this message translates to:
  /// **'GitHub limita las consultas que puede hacer cada conexión y la tuya ya las ha gastado. No es un fallo de la app. Podrás reintentarlo a las {time} o abrir la página de descargas.'**
  String updateErrorRateAt(String time);

  /// No description provided for @updateOpenDownloads.
  ///
  /// In es, this message translates to:
  /// **'Abrir la página de descargas'**
  String get updateOpenDownloads;

  /// No description provided for @updateFromWeb.
  ///
  /// In es, this message translates to:
  /// **'El límite de consultas de GitHub ha impedido leer los datos del release, así que la app no puede descargar ni comprobar el archivo. Abre la página del release para descargarlo.'**
  String get updateFromWeb;

  /// No description provided for @updateErrorGeneric.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar ({code}).'**
  String updateErrorGeneric(String code);

  /// No description provided for @updateErrorSize.
  ///
  /// In es, this message translates to:
  /// **'La descarga llegó incompleta o con otro tamaño. Inténtalo de nuevo.'**
  String get updateErrorSize;

  /// No description provided for @updateErrorAborted.
  ///
  /// In es, this message translates to:
  /// **'Actualización cancelada.'**
  String get updateErrorAborted;

  /// No description provided for @updateErrorSignature.
  ///
  /// In es, this message translates to:
  /// **'No se ha instalado: el APK descargado no está firmado con el mismo certificado que esta app. Descárgalo solo desde la página oficial del release.'**
  String get updateErrorSignature;

  /// No description provided for @updateErrorUntrusted.
  ///
  /// In es, this message translates to:
  /// **'El enlace de descarga no es del repositorio de PKArkTools en GitHub: no se descarga.'**
  String get updateErrorUntrusted;

  /// No description provided for @updateErrorConflict.
  ///
  /// In es, this message translates to:
  /// **'Android no puede instalar esta versión encima de la tuya: está firmada con otra clave. Exporta tu Arca antes de desinstalar e instalar la nueva.'**
  String get updateErrorConflict;

  /// No description provided for @updateErrorStorage.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar la descarga (¿falta espacio?).'**
  String get updateErrorStorage;

  /// No description provided for @updateErrorPermission.
  ///
  /// In es, this message translates to:
  /// **'Falta el permiso para instalar apps de esta fuente.'**
  String get updateErrorPermission;

  /// No description provided for @updateNoAsset.
  ///
  /// In es, this message translates to:
  /// **'Este release no tiene descarga para tu sistema.'**
  String get updateNoAsset;

  /// No description provided for @updateRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get updateRetry;

  /// No description provided for @navDex.
  ///
  /// In es, this message translates to:
  /// **'Dex'**
  String get navDex;

  /// No description provided for @dexSubtitle.
  ///
  /// In es, this message translates to:
  /// **'{caught} de {total} capturados · {saves} partidas'**
  String dexSubtitle(String caught, String saves, String total);

  /// No description provided for @dexSubtitleLiving.
  ///
  /// In es, this message translates to:
  /// **'{caught} de {total} en tus cajas · {saves} partidas'**
  String dexSubtitleLiving(String caught, String saves, String total);

  /// No description provided for @dexEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu Dex está vacía'**
  String get dexEmptyTitle;

  /// No description provided for @dexEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Importa partidas al Arca: la Dex se llena con lo que tengas registrado o capturado en cualquiera de ellas.'**
  String get dexEmptyBody;

  /// No description provided for @dexStatCaught.
  ///
  /// In es, this message translates to:
  /// **'Capturados'**
  String get dexStatCaught;

  /// No description provided for @dexStatSeen.
  ///
  /// In es, this message translates to:
  /// **'Vistos'**
  String get dexStatSeen;

  /// No description provided for @dexStatShiny.
  ///
  /// In es, this message translates to:
  /// **'Variocolor'**
  String get dexStatShiny;

  /// No description provided for @dexStatForms.
  ///
  /// In es, this message translates to:
  /// **'Formas'**
  String get dexStatForms;

  /// No description provided for @dexStatOwned.
  ///
  /// In es, this message translates to:
  /// **'En cajas'**
  String get dexStatOwned;

  /// No description provided for @dexSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre o número'**
  String get dexSearchHint;

  /// No description provided for @dexFilterSeenOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo vistos'**
  String get dexFilterSeenOnly;

  /// No description provided for @dexFilterShiny.
  ///
  /// In es, this message translates to:
  /// **'Variocolor'**
  String get dexFilterShiny;

  /// No description provided for @dexFilterLockedForms.
  ///
  /// In es, this message translates to:
  /// **'Formas por desbloquear'**
  String get dexFilterLockedForms;

  /// No description provided for @dexFilterType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get dexFilterType;

  /// No description provided for @dexFilterGeneration.
  ///
  /// In es, this message translates to:
  /// **'Generación'**
  String get dexFilterGeneration;

  /// No description provided for @dexFilterGame.
  ///
  /// In es, this message translates to:
  /// **'Juego'**
  String get dexFilterGame;

  /// No description provided for @dexAnyType.
  ///
  /// In es, this message translates to:
  /// **'Cualquier tipo'**
  String get dexAnyType;

  /// No description provided for @dexAnyGeneration.
  ///
  /// In es, this message translates to:
  /// **'Todas las generaciones'**
  String get dexAnyGeneration;

  /// No description provided for @dexAnyGame.
  ///
  /// In es, this message translates to:
  /// **'Todos los juegos'**
  String get dexAnyGame;

  /// No description provided for @dexSortNumber.
  ///
  /// In es, this message translates to:
  /// **'Por número'**
  String get dexSortNumber;

  /// No description provided for @dexSortName.
  ///
  /// In es, this message translates to:
  /// **'Por nombre'**
  String get dexSortName;

  /// No description provided for @dexResults.
  ///
  /// In es, this message translates to:
  /// **'{count} especies'**
  String dexResults(int count);

  /// No description provided for @dexNoResults.
  ///
  /// In es, this message translates to:
  /// **'Ninguna especie coincide con los filtros.'**
  String get dexNoResults;

  /// No description provided for @dexGenRegion.
  ///
  /// In es, this message translates to:
  /// **'Gen. {gen} · {region}'**
  String dexGenRegion(String gen, String region);

  /// No description provided for @dexProgress.
  ///
  /// In es, this message translates to:
  /// **'Progreso'**
  String get dexProgress;

  /// No description provided for @dexByGeneration.
  ///
  /// In es, this message translates to:
  /// **'Por generación y región'**
  String get dexByGeneration;

  /// No description provided for @dexByGame.
  ///
  /// In es, this message translates to:
  /// **'Por juego'**
  String get dexByGame;

  /// No description provided for @dexGameLine.
  ///
  /// In es, this message translates to:
  /// **'{caught} capturados · {seen} vistos de {available} · {count, plural, =1{1 partida} other{{count} partidas}}'**
  String dexGameLine(String available, String caught, int count, String seen);

  /// No description provided for @dexSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes de la Dex'**
  String get dexSettings;

  /// No description provided for @dexLivingTitle.
  ///
  /// In es, this message translates to:
  /// **'Living dex'**
  String get dexLivingTitle;

  /// No description provided for @dexLivingBody.
  ///
  /// In es, this message translates to:
  /// **'Cuenta como capturada solo una especie que tengas en cajas o equipo en alguna partida, no solo registrada en su Pokédex. Así ves qué te falta de verdad.'**
  String get dexLivingBody;

  /// No description provided for @dexLivingBadge.
  ///
  /// In es, this message translates to:
  /// **'Living dex'**
  String get dexLivingBadge;

  /// No description provided for @dexStatusCaught.
  ///
  /// In es, this message translates to:
  /// **'Capturado'**
  String get dexStatusCaught;

  /// No description provided for @dexStatusSeen.
  ///
  /// In es, this message translates to:
  /// **'Visto'**
  String get dexStatusSeen;

  /// No description provided for @dexStatusUnknown.
  ///
  /// In es, this message translates to:
  /// **'No registrado'**
  String get dexStatusUnknown;

  /// No description provided for @dexStatusOwned.
  ///
  /// In es, this message translates to:
  /// **'En tus cajas'**
  String get dexStatusOwned;

  /// No description provided for @dexBaseStats.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas base'**
  String get dexBaseStats;

  /// No description provided for @dexStatTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get dexStatTotal;

  /// No description provided for @dexAbilities.
  ///
  /// In es, this message translates to:
  /// **'Habilidades'**
  String get dexAbilities;

  /// No description provided for @dexHiddenAbility.
  ///
  /// In es, this message translates to:
  /// **'oculta'**
  String get dexHiddenAbility;

  /// No description provided for @dexGender.
  ///
  /// In es, this message translates to:
  /// **'Género'**
  String get dexGender;

  /// No description provided for @dexGenderless.
  ///
  /// In es, this message translates to:
  /// **'Sin género'**
  String get dexGenderless;

  /// No description provided for @dexGenderRatio.
  ///
  /// In es, this message translates to:
  /// **'{male} % machos · {female} % hembras'**
  String dexGenderRatio(String female, String male);

  /// No description provided for @dexEvolution.
  ///
  /// In es, this message translates to:
  /// **'Evolución'**
  String get dexEvolution;

  /// No description provided for @dexNoEvolution.
  ///
  /// In es, this message translates to:
  /// **'No evoluciona.'**
  String get dexNoEvolution;

  /// No description provided for @dexForms.
  ///
  /// In es, this message translates to:
  /// **'Formas'**
  String get dexForms;

  /// No description provided for @dexSpecialForms.
  ///
  /// In es, this message translates to:
  /// **'Formas especiales'**
  String get dexSpecialForms;

  /// No description provided for @dexSpecialFormsHint.
  ///
  /// In es, this message translates to:
  /// **'Megaevoluciones, Gigamax y otras formas de combate. Se desbloquean con un ejemplar que las habilite en un juego donde existen; la variocolor, con uno variocolor.'**
  String get dexSpecialFormsHint;

  /// No description provided for @dexGames.
  ///
  /// In es, this message translates to:
  /// **'Juegos donde está'**
  String get dexGames;

  /// No description provided for @dexRecords.
  ///
  /// In es, this message translates to:
  /// **'Tus registros'**
  String get dexRecords;

  /// No description provided for @dexRecordsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Ninguna partida la tiene registrada.'**
  String get dexRecordsEmpty;

  /// No description provided for @dexSpecimens.
  ///
  /// In es, this message translates to:
  /// **'Tus ejemplares'**
  String get dexSpecimens;

  /// No description provided for @dexSpecimensEmpty.
  ///
  /// In es, this message translates to:
  /// **'No tienes ninguno en equipos ni cajas.'**
  String get dexSpecimensEmpty;

  /// No description provided for @dexInParty.
  ///
  /// In es, this message translates to:
  /// **'Equipo, posición {slot}'**
  String dexInParty(String slot);

  /// No description provided for @dexInBox.
  ///
  /// In es, this message translates to:
  /// **'Caja {box}, hueco {slot}'**
  String dexInBox(String box, String slot);

  /// No description provided for @dexOpenInBox.
  ///
  /// In es, this message translates to:
  /// **'Ver en su caja'**
  String get dexOpenInBox;

  /// No description provided for @dexNormal.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get dexNormal;

  /// No description provided for @dexShinyVariant.
  ///
  /// In es, this message translates to:
  /// **'Variocolor'**
  String get dexShinyVariant;

  /// No description provided for @dexUnlockedBy.
  ///
  /// In es, this message translates to:
  /// **'{trainer} · {game}'**
  String dexUnlockedBy(String game, String trainer);

  /// No description provided for @dexLocked.
  ///
  /// In es, this message translates to:
  /// **'Bloqueada'**
  String get dexLocked;

  /// No description provided for @dexHowMega.
  ///
  /// In es, this message translates to:
  /// **'Ten un {species} en {games}.'**
  String dexHowMega(String games, String species);

  /// No description provided for @dexHowMegaForm.
  ///
  /// In es, this message translates to:
  /// **'Ten un {species} ({form}) en {games}.'**
  String dexHowMegaForm(String form, String games, String species);

  /// No description provided for @dexHowGmax.
  ///
  /// In es, this message translates to:
  /// **'Ten un {species} con factor Gigamax en Espada/Escudo.'**
  String dexHowGmax(String species);

  /// No description provided for @dexHowUltra.
  ///
  /// In es, this message translates to:
  /// **'Ten un Necrozma fusionado (Melena Crepuscular o Alas del Alba) en Ultrasol/Ultraluna.'**
  String get dexHowUltra;

  /// No description provided for @dexHowShiny.
  ///
  /// In es, this message translates to:
  /// **'La variocolor necesita un ejemplar variocolor.'**
  String get dexHowShiny;

  /// No description provided for @dexItemInBag.
  ///
  /// In es, this message translates to:
  /// **'{item} en la mochila: {where}'**
  String dexItemInBag(String item, String where);

  /// No description provided for @dexItemMissing.
  ///
  /// In es, this message translates to:
  /// **'{item}: no está en la mochila de esas partidas'**
  String dexItemMissing(String item);

  /// No description provided for @dexGigantamax.
  ///
  /// In es, this message translates to:
  /// **'Gigamax'**
  String get dexGigantamax;

  /// No description provided for @dexFormOwned.
  ///
  /// In es, this message translates to:
  /// **'Tienes esta forma'**
  String get dexFormOwned;

  /// No description provided for @dexFormMissing.
  ///
  /// In es, this message translates to:
  /// **'Sin ejemplar'**
  String get dexFormMissing;

  /// No description provided for @dexEvoLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel {level}'**
  String dexEvoLevel(String level);

  /// No description provided for @dexEvoLevelUp.
  ///
  /// In es, this message translates to:
  /// **'Subir de nivel'**
  String get dexEvoLevelUp;

  /// No description provided for @dexEvoFriendship.
  ///
  /// In es, this message translates to:
  /// **'Amistad alta'**
  String get dexEvoFriendship;

  /// No description provided for @dexEvoFriendshipDay.
  ///
  /// In es, this message translates to:
  /// **'Amistad alta, de día'**
  String get dexEvoFriendshipDay;

  /// No description provided for @dexEvoFriendshipNight.
  ///
  /// In es, this message translates to:
  /// **'Amistad alta, de noche'**
  String get dexEvoFriendshipNight;

  /// No description provided for @dexEvoTrade.
  ///
  /// In es, this message translates to:
  /// **'Intercambio'**
  String get dexEvoTrade;

  /// No description provided for @dexEvoTradeItem.
  ///
  /// In es, this message translates to:
  /// **'Intercambio con {item}'**
  String dexEvoTradeItem(String item);

  /// No description provided for @dexEvoTradeWith.
  ///
  /// In es, this message translates to:
  /// **'Intercambio por {species}'**
  String dexEvoTradeWith(String species);

  /// No description provided for @dexEvoItemMale.
  ///
  /// In es, this message translates to:
  /// **'{item} (♂)'**
  String dexEvoItemMale(String item);

  /// No description provided for @dexEvoItemFemale.
  ///
  /// In es, this message translates to:
  /// **'{item} (♀)'**
  String dexEvoItemFemale(String item);

  /// No description provided for @dexEvoLevelMale.
  ///
  /// In es, this message translates to:
  /// **'{level} (♂)'**
  String dexEvoLevelMale(String level);

  /// No description provided for @dexEvoLevelFemale.
  ///
  /// In es, this message translates to:
  /// **'{level} (♀)'**
  String dexEvoLevelFemale(String level);

  /// No description provided for @dexEvoDay.
  ///
  /// In es, this message translates to:
  /// **'{level}, de día'**
  String dexEvoDay(String level);

  /// No description provided for @dexEvoNight.
  ///
  /// In es, this message translates to:
  /// **'{level}, de noche'**
  String dexEvoNight(String level);

  /// No description provided for @dexEvoDusk.
  ///
  /// In es, this message translates to:
  /// **'{level}, al atardecer'**
  String dexEvoDusk(String level);

  /// No description provided for @dexEvoHeldDay.
  ///
  /// In es, this message translates to:
  /// **'Subir de nivel con {item}, de día'**
  String dexEvoHeldDay(String item);

  /// No description provided for @dexEvoHeldNight.
  ///
  /// In es, this message translates to:
  /// **'Subir de nivel con {item}, de noche'**
  String dexEvoHeldNight(String item);

  /// No description provided for @dexEvoKnowMove.
  ///
  /// In es, this message translates to:
  /// **'Subir de nivel sabiendo {move}'**
  String dexEvoKnowMove(String move);

  /// No description provided for @dexEvoMoveType.
  ///
  /// In es, this message translates to:
  /// **'Subir de nivel con un movimiento de tipo {type}'**
  String dexEvoMoveType(String type);

  /// No description provided for @dexEvoTeammate.
  ///
  /// In es, this message translates to:
  /// **'Subir de nivel con {species} en el equipo'**
  String dexEvoTeammate(String species);

  /// No description provided for @dexEvoLocation.
  ///
  /// In es, this message translates to:
  /// **'Subir de nivel en un lugar concreto'**
  String get dexEvoLocation;

  /// No description provided for @dexEvoStats.
  ///
  /// In es, this message translates to:
  /// **'{level}, según Ataque y Defensa'**
  String dexEvoStats(String level);

  /// No description provided for @dexEvoRandom.
  ///
  /// In es, this message translates to:
  /// **'{level} (al azar)'**
  String dexEvoRandom(String level);

  /// No description provided for @dexEvoOther.
  ///
  /// In es, this message translates to:
  /// **'Método especial'**
  String get dexEvoOther;

  /// No description provided for @dexPrev.
  ///
  /// In es, this message translates to:
  /// **'Anterior'**
  String get dexPrev;

  /// No description provided for @dexNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get dexNext;

  /// No description provided for @dexFormsCount.
  ///
  /// In es, this message translates to:
  /// **'{count} formas'**
  String dexFormsCount(int count);

  /// No description provided for @dexLockedCount.
  ///
  /// In es, this message translates to:
  /// **'{count} por desbloquear'**
  String dexLockedCount(int count);

  /// No description provided for @dexShinyCount.
  ///
  /// In es, this message translates to:
  /// **'{count} variocolor'**
  String dexShinyCount(int count);

  /// No description provided for @dexAllSpecies.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get dexAllSpecies;

  /// No description provided for @dexMissingSpecies.
  ///
  /// In es, this message translates to:
  /// **'Faltantes'**
  String get dexMissingSpecies;

  /// No description provided for @dexCaughtSpecies.
  ///
  /// In es, this message translates to:
  /// **'Capturados'**
  String get dexCaughtSpecies;

  /// No description provided for @sectionShadow.
  ///
  /// In es, this message translates to:
  /// **'Pokémon oscuro'**
  String get sectionShadow;

  /// No description provided for @shadowStateShadow.
  ///
  /// In es, this message translates to:
  /// **'Oscuro: corazón cerrado'**
  String get shadowStateShadow;

  /// No description provided for @shadowStatePurified.
  ///
  /// In es, this message translates to:
  /// **'Purificado'**
  String get shadowStatePurified;

  /// No description provided for @shadowIdLabel.
  ///
  /// In es, this message translates to:
  /// **'Id oscuro {id}'**
  String shadowIdLabel(String id);

  /// No description provided for @shadowGauge.
  ///
  /// In es, this message translates to:
  /// **'Medidor de corazón'**
  String get shadowGauge;

  /// No description provided for @shadowGaugeHint.
  ///
  /// In es, this message translates to:
  /// **'Restante, de 0 a {max}. A 0 se puede purificar en el juego.'**
  String shadowGaugeHint(String max);

  /// No description provided for @shadowGaugeUnknown.
  ///
  /// In es, this message translates to:
  /// **'Restante (el máximo de este id no está en las tablas).'**
  String get shadowGaugeUnknown;

  /// No description provided for @shadowPurify.
  ///
  /// In es, this message translates to:
  /// **'Marcar como purificado…'**
  String get shadowPurify;

  /// No description provided for @shadowPurifyTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Marcar como purificado?'**
  String get shadowPurifyTitle;

  /// No description provided for @shadowPurifyBody.
  ///
  /// In es, this message translates to:
  /// **'En el juego, purificar abre el corazón en la Cámara de Purificación o el Altar: da la Cinta Nacional, la experiencia acumulada y a veces movimientos nuevos. Aquí solo se cambia el estado y se añade la Cinta Nacional; la experiencia y los movimientos no cambian. Un Pokémon oscuro no puede salir de Colosseum/XD sin purificarse.'**
  String get shadowPurifyBody;

  /// No description provided for @shadowPurifyConfirm.
  ///
  /// In es, this message translates to:
  /// **'Purificar'**
  String get shadowPurifyConfirm;

  /// No description provided for @shadowRevert.
  ///
  /// In es, this message translates to:
  /// **'Volver a oscuro…'**
  String get shadowRevert;

  /// No description provided for @shadowRevertTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Volver a hacerlo oscuro?'**
  String get shadowRevertTitle;

  /// No description provided for @shadowRevertBody.
  ///
  /// In es, this message translates to:
  /// **'Un Pokémon purificado no vuelve a ser oscuro en el juego. Solo tiene sentido para deshacer un cambio: se cierra el corazón con el medidor al máximo y se quita la Cinta Nacional.'**
  String get shadowRevertBody;

  /// No description provided for @shadowRevertConfirm.
  ///
  /// In es, this message translates to:
  /// **'Volver a oscuro'**
  String get shadowRevertConfirm;

  /// No description provided for @shadowCannotLeaveNote.
  ///
  /// In es, this message translates to:
  /// **'No se puede llevar a otro juego hasta purificarlo.'**
  String get shadowCannotLeaveNote;

  /// No description provided for @shadowPurifiedNote.
  ///
  /// In es, this message translates to:
  /// **'Fue oscuro; al purificarlo recibió la Cinta Nacional.'**
  String get shadowPurifiedNote;

  /// No description provided for @navRibbonHunter.
  ///
  /// In es, this message translates to:
  /// **'Ribbon Hunter'**
  String get navRibbonHunter;

  /// No description provided for @navRibbonsShort.
  ///
  /// In es, this message translates to:
  /// **'Cintas'**
  String get navRibbonsShort;

  /// No description provided for @rmSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elige cualquier Pokémon y mira todas las cintas que puede ganar un mismo ejemplar, de la generación más antigua a la más nueva.'**
  String get rmSubtitle;

  /// No description provided for @rmSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Busca una especie o forma (nombre o número)'**
  String get rmSearchHint;

  /// No description provided for @rmRanking.
  ///
  /// In es, this message translates to:
  /// **'Ranking por niveles'**
  String get rmRanking;

  /// No description provided for @rmRankingShort.
  ///
  /// In es, this message translates to:
  /// **'Ranking'**
  String get rmRankingShort;

  /// No description provided for @rmRankingSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Especies y formas agrupadas por el máximo de cintas que pueden ganar jugando hoy. Entra en un nivel para ver todas las de ese nivel.'**
  String get rmRankingSubtitle;

  /// No description provided for @rmSeeRanking.
  ///
  /// In es, this message translates to:
  /// **'Ver el ranking'**
  String get rmSeeRanking;

  /// No description provided for @rmTierCount.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 especie o forma} other{{n} especies y formas}}'**
  String rmTierCount(int n);

  /// No description provided for @rmTierPos.
  ///
  /// In es, this message translates to:
  /// **'Nivel {n}'**
  String rmTierPos(int n);

  /// No description provided for @rmTierOriginAll.
  ///
  /// In es, this message translates to:
  /// **'Origen común: {kind} en {games}'**
  String rmTierOriginAll(String kind, String games);

  /// No description provided for @rmTierOriginMost.
  ///
  /// In es, this message translates to:
  /// **'Origen más común: {kind} en {games} ({n} de {total})'**
  String rmTierOriginMost(String kind, String games, int n, int total);

  /// No description provided for @rmTierFilterHint.
  ///
  /// In es, this message translates to:
  /// **'Filtrar este nivel (nombre o número)'**
  String get rmTierFilterHint;

  /// No description provided for @rmTierOfRanking.
  ///
  /// In es, this message translates to:
  /// **'Nivel {n} de {count} del ranking · {species}'**
  String rmTierOfRanking(int n, int count, String species);

  /// No description provided for @rmTierNotFound.
  ///
  /// In es, this message translates to:
  /// **'Ese nivel no existe.'**
  String get rmTierNotFound;

  /// No description provided for @rmRibbons.
  ///
  /// In es, this message translates to:
  /// **'{n} cintas'**
  String rmRibbons(int n);

  /// No description provided for @rmMaxToday.
  ///
  /// In es, this message translates to:
  /// **'Máximo hoy'**
  String get rmMaxToday;

  /// No description provided for @rmOrigin.
  ///
  /// In es, this message translates to:
  /// **'Origen recomendado'**
  String get rmOrigin;

  /// No description provided for @rmGen.
  ///
  /// In es, this message translates to:
  /// **'Gen {gen}'**
  String rmGen(String gen);

  /// No description provided for @rmTimeline.
  ///
  /// In es, this message translates to:
  /// **'Ruta para convertirlo en Ribbon Master, juego a juego'**
  String get rmTimeline;

  /// No description provided for @rmTransferOnly.
  ///
  /// In es, this message translates to:
  /// **'Aquí no se gana ninguna cinta nueva: es un paso de la transferencia.'**
  String get rmTransferOnly;

  /// No description provided for @rmAlsoHere.
  ///
  /// In es, this message translates to:
  /// **'También aquí: {list}'**
  String rmAlsoHere(String list);

  /// No description provided for @rmUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No disponibles hoy'**
  String get rmUnavailable;

  /// No description provided for @rmUnavailableBody.
  ///
  /// In es, this message translates to:
  /// **'Cintas de evento (vienen del origen; la distribución terminó) y de servicios en línea cerrados. No suman al máximo.'**
  String get rmUnavailableBody;

  /// No description provided for @rmClosedOnline.
  ///
  /// In es, this message translates to:
  /// **'Servicio cerrado'**
  String get rmClosedOnline;

  /// No description provided for @rmEventOnly.
  ///
  /// In es, this message translates to:
  /// **'De origen en eventos (distribución terminada)'**
  String get rmEventOnly;

  /// No description provided for @rmOnline.
  ///
  /// In es, this message translates to:
  /// **'En línea'**
  String get rmOnline;

  /// No description provided for @rmMarks.
  ///
  /// In es, this message translates to:
  /// **'Marcas'**
  String get rmMarks;

  /// No description provided for @rmMarksPost.
  ///
  /// In es, this message translates to:
  /// **'Ya capturado, puede ganar en Escarlata/Púrpura: {list}.'**
  String rmMarksPost(String list);

  /// No description provided for @rmMarksCapture.
  ///
  /// In es, this message translates to:
  /// **'Si lo capturas en {games} puede llevar además una marca de encuentro ({n} posibles, como mucho una por ejemplar).'**
  String rmMarksCapture(String games, int n);

  /// No description provided for @rmMarksNote.
  ///
  /// In es, this message translates to:
  /// **'Las marcas no suman al total: solo se ponen al capturarlo.'**
  String get rmMarksNote;

  /// No description provided for @rmMemory.
  ///
  /// In es, this message translates to:
  /// **'Al pasar a Gen 6 sus cintas de concurso ({contest}) y de combate ({battle}) de Gen 3 y 4 se convierten en los Recuerdos de Concurso y de Combate: en el juego final verás {n} cintas.'**
  String rmMemory(String battle, String contest, int n);

  /// No description provided for @rmYourSpecimens.
  ///
  /// In es, this message translates to:
  /// **'Tus ejemplares de esta especie'**
  String get rmYourSpecimens;

  /// No description provided for @rmSpecimenLine.
  ///
  /// In es, this message translates to:
  /// **'{have, plural, =1{1 cinta} other{{have} cintas}} · {missing, plural, =1{le falta 1 que aún puede ganar} other{le faltan {missing} que aún puede ganar}}'**
  String rmSpecimenLine(int have, int missing);

  /// No description provided for @rmSpecimenComplete.
  ///
  /// In es, this message translates to:
  /// **'{have, plural, =1{1 cinta} other{{have} cintas}} · nada pendiente desde su juego'**
  String rmSpecimenComplete(int have);

  /// No description provided for @rmSpecimensEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay ejemplares de esta forma en tu Arca.'**
  String get rmSpecimensEmpty;

  /// No description provided for @rmMissingTitle.
  ///
  /// In es, this message translates to:
  /// **'Le faltan ({n})'**
  String rmMissingTitle(int n);

  /// No description provided for @rmShare.
  ///
  /// In es, this message translates to:
  /// **'Compartir guía'**
  String get rmShare;

  /// No description provided for @rmCopyText.
  ///
  /// In es, this message translates to:
  /// **'Copiar texto para foros'**
  String get rmCopyText;

  /// No description provided for @rmCopied.
  ///
  /// In es, this message translates to:
  /// **'Guía copiada al portapapeles'**
  String get rmCopied;

  /// No description provided for @rmSaveImage.
  ///
  /// In es, this message translates to:
  /// **'Guardar como imagen'**
  String get rmSaveImage;

  /// No description provided for @rmImageSaved.
  ///
  /// In es, this message translates to:
  /// **'Imagen guardada: {path}'**
  String rmImageSaved(String path);

  /// No description provided for @rmOpenGuide.
  ///
  /// In es, this message translates to:
  /// **'Guía Ribbon Hunter'**
  String get rmOpenGuide;

  /// No description provided for @rmKindEgg.
  ///
  /// In es, this message translates to:
  /// **'huevo'**
  String get rmKindEgg;

  /// No description provided for @rmKindWild.
  ///
  /// In es, this message translates to:
  /// **'salvaje'**
  String get rmKindWild;

  /// No description provided for @rmKindStatic.
  ///
  /// In es, this message translates to:
  /// **'encuentro fijo'**
  String get rmKindStatic;

  /// No description provided for @rmKindGift.
  ///
  /// In es, this message translates to:
  /// **'regalo'**
  String get rmKindGift;

  /// No description provided for @rmKindTrade.
  ///
  /// In es, this message translates to:
  /// **'intercambio'**
  String get rmKindTrade;

  /// No description provided for @rmKindShadow.
  ///
  /// In es, this message translates to:
  /// **'Pokémon oscuro'**
  String get rmKindShadow;

  /// No description provided for @rmKindRaid.
  ///
  /// In es, this message translates to:
  /// **'incursión'**
  String get rmKindRaid;

  /// No description provided for @rmKindGo.
  ///
  /// In es, this message translates to:
  /// **'Pokémon GO'**
  String get rmKindGo;

  /// No description provided for @rmKindEvent.
  ///
  /// In es, this message translates to:
  /// **'evento (distribución terminada)'**
  String get rmKindEvent;

  /// No description provided for @rmNoGuide.
  ///
  /// In es, this message translates to:
  /// **'No hay guía para esta forma.'**
  String get rmNoGuide;

  /// No description provided for @rmResults.
  ///
  /// In es, this message translates to:
  /// **'{n} resultados'**
  String rmResults(int n);

  /// No description provided for @rmHowTitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo se calcula'**
  String get rmHowTitle;

  /// No description provided for @rmHowBody.
  ///
  /// In es, this message translates to:
  /// **'Se elige el origen que permite más cintas (el más antiguo posible), se recorre el grafo de transferencias solo hacia adelante y se suman las cintas que se pueden ganar hoy jugando, sin conexión o en línea. Cada cinta cuenta una vez, en el primer juego donde se puede ganar. Las reglas y la disponibilidad de cada especie y forma están comprobadas contra PKHeX.'**
  String get rmHowBody;

  /// No description provided for @rmOriginEvent.
  ///
  /// In es, this message translates to:
  /// **'Esta especie solo tiene origen en eventos o repartos, con la distribución terminada: las cintas de evento cuentan como de origen y no se pueden conseguir hoy.'**
  String get rmOriginEvent;

  /// No description provided for @rmStepCount.
  ///
  /// In es, this message translates to:
  /// **'+{n}'**
  String rmStepCount(int n);

  /// No description provided for @rmFormsLabel.
  ///
  /// In es, this message translates to:
  /// **'Puede estar como: {list}'**
  String rmFormsLabel(String list);

  /// No description provided for @rmMemoryTitle.
  ///
  /// In es, this message translates to:
  /// **'Recuerdos de Gen 3 y 4'**
  String get rmMemoryTitle;

  /// No description provided for @rmContestG3.
  ///
  /// In es, this message translates to:
  /// **'Concursos de Hoenn ({n})'**
  String rmContestG3(int n);

  /// No description provided for @rmContestG4.
  ///
  /// In es, this message translates to:
  /// **'Superconcursos de Sinnoh ({n})'**
  String rmContestG4(int n);

  /// No description provided for @rmContestOrderG3.
  ///
  /// In es, this message translates to:
  /// **'Cada categoría se gana en orden: Normal → Alto → Avanzado → Experto. Cualquier especie puede participar.'**
  String get rmContestOrderG3;

  /// No description provided for @rmContestOrderG4.
  ///
  /// In es, this message translates to:
  /// **'Cada categoría se gana en orden: Normal → Difícil → Superior → Experto (Ciudad Corazón). Todas las especies menos Ditto y Unown.'**
  String get rmContestOrderG4;

  /// No description provided for @shadowCreate.
  ///
  /// In es, this message translates to:
  /// **'Pokémon oscuro'**
  String get shadowCreate;

  /// No description provided for @shadowCreateDesc.
  ///
  /// In es, this message translates to:
  /// **'Uno de los Pokémon oscuros que se capturan en este juego, tal como lo daría el juego.'**
  String get shadowCreateDesc;

  /// No description provided for @shadowPickTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige un Pokémon oscuro'**
  String get shadowPickTitle;

  /// No description provided for @shadowPickSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar especie o lugar'**
  String get shadowPickSearch;

  /// No description provided for @shadowPickEntry.
  ///
  /// In es, this message translates to:
  /// **'Nv. {level} · id oscuro {id} · {place}'**
  String shadowPickEntry(String id, String level, String place);

  /// No description provided for @shadowPickEmpty.
  ///
  /// In es, this message translates to:
  /// **'Ningún Pokémon oscuro coincide.'**
  String get shadowPickEmpty;

  /// No description provided for @shadowPickShadow.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get shadowPickShadow;

  /// No description provided for @shadowPickPurified.
  ///
  /// In es, this message translates to:
  /// **'Purificado'**
  String get shadowPickPurified;

  /// No description provided for @shadowPickCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear'**
  String get shadowPickCreate;

  /// No description provided for @shadowPickHint.
  ///
  /// In es, this message translates to:
  /// **'Especie, nivel, movimientos, lugar, Ball, id oscuro y medidor de corazón como en el juego; PID e IV generados respetando los bloqueos del equipo del entrenador.'**
  String get shadowPickHint;

  /// No description provided for @shadowMoveNoteColo.
  ///
  /// In es, this message translates to:
  /// **'Mientras es oscuro usa Ataque Oscuro: el juego lo pone por el id oscuro, no se guarda en el Pokémon.'**
  String get shadowMoveNoteColo;

  /// No description provided for @shadowMoveNoteXd.
  ///
  /// In es, this message translates to:
  /// **'Mientras es oscuro usa sus movimientos oscuros: el juego los pone por el id oscuro, no se guardan en el Pokémon.'**
  String get shadowMoveNoteXd;

  /// No description provided for @shadowMakeShadow.
  ///
  /// In es, this message translates to:
  /// **'Hacer Pokémon oscuro…'**
  String get shadowMakeShadow;

  /// No description provided for @shadowMakeShadowHint.
  ///
  /// In es, this message translates to:
  /// **'Sustitúyelo por uno de los Pokémon oscuros de este juego.'**
  String get shadowMakeShadowHint;

  /// No description provided for @shadowChangeEncounter.
  ///
  /// In es, this message translates to:
  /// **'Cambiar de Pokémon oscuro…'**
  String get shadowChangeEncounter;

  /// No description provided for @shadowApplyTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Sustituir por este Pokémon oscuro?'**
  String get shadowApplyTitle;

  /// No description provided for @shadowApplyBody.
  ///
  /// In es, this message translates to:
  /// **'Se cambian especie, nivel, movimientos, PID, IV, lugar, Ball y estado oscuro por los del encuentro, como lo capturaría el juego. El apodo y los demás cambios de este Pokémon se pierden.'**
  String get shadowApplyBody;

  /// No description provided for @shadowApplyConfirm.
  ///
  /// In es, this message translates to:
  /// **'Sustituir'**
  String get shadowApplyConfirm;

  /// No description provided for @yesLabel.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get yesLabel;

  /// No description provided for @eventsTitle.
  ///
  /// In es, this message translates to:
  /// **'Eventos (Regalo Misterioso)'**
  String get eventsTitle;

  /// No description provided for @eventsPickTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear desde un evento'**
  String get eventsPickTitle;

  /// No description provided for @eventsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'{count} distribuciones oficiales de la base de PKHeX, de Gen 3 a Gen 9. Todas han terminado: puedes consultar sus datos, exportar la tarjeta y recrearlas en una partida compatible.'**
  String eventsSubtitle(int count);

  /// No description provided for @eventsFilterGen.
  ///
  /// In es, this message translates to:
  /// **'Generación'**
  String get eventsFilterGen;

  /// No description provided for @eventsFilterGame.
  ///
  /// In es, this message translates to:
  /// **'Juego'**
  String get eventsFilterGame;

  /// No description provided for @eventsFilterYear.
  ///
  /// In es, this message translates to:
  /// **'Año'**
  String get eventsFilterYear;

  /// No description provided for @eventsFilterRegion.
  ///
  /// In es, this message translates to:
  /// **'Región'**
  String get eventsFilterRegion;

  /// No description provided for @eventsFilterLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get eventsFilterLanguage;

  /// No description provided for @eventsFilterShiny.
  ///
  /// In es, this message translates to:
  /// **'Variocolor'**
  String get eventsFilterShiny;

  /// No description provided for @eventsFilterType.
  ///
  /// In es, this message translates to:
  /// **'Distribución'**
  String get eventsFilterType;

  /// No description provided for @eventsAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get eventsAll;

  /// No description provided for @eventsShinyYes.
  ///
  /// In es, this message translates to:
  /// **'Variocolor o puede serlo'**
  String get eventsShinyYes;

  /// No description provided for @eventsShinyNo.
  ///
  /// In es, this message translates to:
  /// **'No variocolor'**
  String get eventsShinyNo;

  /// No description provided for @eventsRegionJapan.
  ///
  /// In es, this message translates to:
  /// **'Japón'**
  String get eventsRegionJapan;

  /// No description provided for @eventsRegionInternational.
  ///
  /// In es, this message translates to:
  /// **'Occidente (inglés, francés, italiano, alemán, español)'**
  String get eventsRegionInternational;

  /// No description provided for @eventsRegionKorea.
  ///
  /// In es, this message translates to:
  /// **'Corea'**
  String get eventsRegionKorea;

  /// No description provided for @eventsRegionChina.
  ///
  /// In es, this message translates to:
  /// **'China y Taiwán'**
  String get eventsRegionChina;

  /// No description provided for @eventsTypeCard.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta de Regalo Misterioso'**
  String get eventsTypeCard;

  /// No description provided for @eventsTypeHome.
  ///
  /// In es, this message translates to:
  /// **'Pokémon HOME'**
  String get eventsTypeHome;

  /// No description provided for @eventsTypeGen3.
  ///
  /// In es, this message translates to:
  /// **'Evento de Gen 3 (cartucho, e-Reader, tiendas)'**
  String get eventsTypeGen3;

  /// No description provided for @eventsTypePokemonCenter.
  ///
  /// In es, this message translates to:
  /// **'Pokémon Center (Gen 3)'**
  String get eventsTypePokemonCenter;

  /// No description provided for @eventsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Ningún evento con estos filtros.'**
  String get eventsEmpty;

  /// No description provided for @eventsCount.
  ///
  /// In es, this message translates to:
  /// **'{count} eventos'**
  String eventsCount(int count);

  /// No description provided for @eventsEntry.
  ///
  /// In es, this message translates to:
  /// **'Gen {nGen} · Nv. {nLevel} · {games}'**
  String eventsEntry(String games, int nGen, int nLevel);

  /// No description provided for @eventsManyLanguages.
  ///
  /// In es, this message translates to:
  /// **'{count} idiomas'**
  String eventsManyLanguages(int count);

  /// No description provided for @eventsCardNo.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta nº {nId}'**
  String eventsCardNo(int nId);

  /// No description provided for @eventsEnded.
  ///
  /// In es, this message translates to:
  /// **'Distribución terminada'**
  String get eventsEnded;

  /// No description provided for @eventsDetailCard.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta'**
  String get eventsDetailCard;

  /// No description provided for @eventsDetailMethod.
  ///
  /// In es, this message translates to:
  /// **'Método PID/IV'**
  String get eventsDetailMethod;

  /// No description provided for @eventsDetailGames.
  ///
  /// In es, this message translates to:
  /// **'Juegos'**
  String get eventsDetailGames;

  /// No description provided for @eventsDetailDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get eventsDetailDate;

  /// No description provided for @eventsDetailWindow.
  ///
  /// In es, this message translates to:
  /// **'Del {start} al {end}'**
  String eventsDetailWindow(String end, String start);

  /// No description provided for @eventsDetailWindowOpen.
  ///
  /// In es, this message translates to:
  /// **'Desde el {start}'**
  String eventsDetailWindowOpen(String start);

  /// No description provided for @eventsDetailShiny.
  ///
  /// In es, this message translates to:
  /// **'Variocolor'**
  String get eventsDetailShiny;

  /// No description provided for @eventsDetailEgg.
  ///
  /// In es, this message translates to:
  /// **'Huevo'**
  String get eventsDetailEgg;

  /// No description provided for @eventsDetailLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel'**
  String get eventsDetailLevel;

  /// No description provided for @eventsDetailOt.
  ///
  /// In es, this message translates to:
  /// **'Entrenador original'**
  String get eventsDetailOt;

  /// No description provided for @eventsDetailOtRecipient.
  ///
  /// In es, this message translates to:
  /// **'El de quien lo recibe'**
  String get eventsDetailOtRecipient;

  /// No description provided for @eventsDetailId.
  ///
  /// In es, this message translates to:
  /// **'ID'**
  String get eventsDetailId;

  /// No description provided for @eventsDetailBall.
  ///
  /// In es, this message translates to:
  /// **'Poké Ball'**
  String get eventsDetailBall;

  /// No description provided for @eventsDetailLocation.
  ///
  /// In es, this message translates to:
  /// **'Lugar de encuentro'**
  String get eventsDetailLocation;

  /// No description provided for @eventsDetailMoves.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get eventsDetailMoves;

  /// No description provided for @eventsDetailRelearn.
  ///
  /// In es, this message translates to:
  /// **'Recordables'**
  String get eventsDetailRelearn;

  /// No description provided for @eventsDetailItem.
  ///
  /// In es, this message translates to:
  /// **'Objeto'**
  String get eventsDetailItem;

  /// No description provided for @eventsDetailNature.
  ///
  /// In es, this message translates to:
  /// **'Naturaleza'**
  String get eventsDetailNature;

  /// No description provided for @eventsDetailIvs.
  ///
  /// In es, this message translates to:
  /// **'IV'**
  String get eventsDetailIvs;

  /// No description provided for @eventsDetailRandom.
  ///
  /// In es, this message translates to:
  /// **'Al azar'**
  String get eventsDetailRandom;

  /// No description provided for @eventsDetailRibbons.
  ///
  /// In es, this message translates to:
  /// **'Cintas y marcas'**
  String get eventsDetailRibbons;

  /// No description provided for @eventsDetailFateful.
  ///
  /// In es, this message translates to:
  /// **'Encuentro fatídico'**
  String get eventsDetailFateful;

  /// No description provided for @eventsShinyNever.
  ///
  /// In es, this message translates to:
  /// **'Nunca'**
  String get eventsShinyNever;

  /// No description provided for @eventsShinyRandom.
  ///
  /// In es, this message translates to:
  /// **'Puede serlo (PID al azar)'**
  String get eventsShinyRandom;

  /// No description provided for @eventsShinyAlways.
  ///
  /// In es, this message translates to:
  /// **'Siempre'**
  String get eventsShinyAlways;

  /// No description provided for @eventsShinyStar.
  ///
  /// In es, this message translates to:
  /// **'Siempre (estrella)'**
  String get eventsShinyStar;

  /// No description provided for @eventsShinySquare.
  ///
  /// In es, this message translates to:
  /// **'Siempre (cuadrado)'**
  String get eventsShinySquare;

  /// No description provided for @eventsShinyFixed.
  ///
  /// In es, this message translates to:
  /// **'PID fijo de la tarjeta'**
  String get eventsShinyFixed;

  /// No description provided for @eventsNotCreatable.
  ///
  /// In es, this message translates to:
  /// **'PKHeX no puede generar este evento de forma legal ({reason}): solo se puede consultar.'**
  String eventsNotCreatable(String reason);

  /// No description provided for @eventsGen3Rng.
  ///
  /// In es, this message translates to:
  /// **'Su PID variocolor sale del RNG de Gen 3 con el ID de quien lo recibe: no se puede recrear.'**
  String get eventsGen3Rng;

  /// No description provided for @eventsLanguagePick.
  ///
  /// In es, this message translates to:
  /// **'Idioma del Pokémon'**
  String get eventsLanguagePick;

  /// No description provided for @eventsCreateShiny.
  ///
  /// In es, this message translates to:
  /// **'Crear variocolor'**
  String get eventsCreateShiny;

  /// No description provided for @eventsOtherGame.
  ///
  /// In es, this message translates to:
  /// **'Se repartió para {games}: se creará con ese juego de origen (como si llegara por intercambio).'**
  String eventsOtherGame(String games);

  /// No description provided for @eventsCreateHere.
  ///
  /// In es, this message translates to:
  /// **'Crear en esta partida'**
  String get eventsCreateHere;

  /// No description provided for @eventsExportCard.
  ///
  /// In es, this message translates to:
  /// **'Exportar tarjeta (.{ext})'**
  String eventsExportCard(String ext);

  /// No description provided for @createFromEvent.
  ///
  /// In es, this message translates to:
  /// **'Desde un evento'**
  String get createFromEvent;

  /// No description provided for @createFromEventDesc.
  ///
  /// In es, this message translates to:
  /// **'Un regalo oficial (Regalo Misterioso) con sus datos fijos: OT, ID, movimientos, cintas'**
  String get createFromEventDesc;

  /// No description provided for @importEventCard.
  ///
  /// In es, this message translates to:
  /// **'Importar tarjeta de evento'**
  String get importEventCard;

  /// No description provided for @importEventCardDesc.
  ///
  /// In es, this message translates to:
  /// **'Archivo .pgt, .pcd, .wc4, .pgf, .wc6, .wc7, .wb7, .wc8, .wb8, .wa8, .wc9 o .wa9'**
  String get importEventCardDesc;

  /// No description provided for @eventCardUnknown.
  ///
  /// In es, this message translates to:
  /// **'No reconozco esta tarjeta: no está en la base de eventos de PKHeX.'**
  String get eventCardUnknown;

  /// No description provided for @eventCardWrongGame.
  ///
  /// In es, this message translates to:
  /// **'Esta tarjeta es de {games}: no se puede recibir en esta partida.'**
  String eventCardWrongGame(String games);

  /// No description provided for @eventCreated.
  ///
  /// In es, this message translates to:
  /// **'Evento creado: {name}'**
  String eventCreated(String name);

  /// No description provided for @dexEventsButton.
  ///
  /// In es, this message translates to:
  /// **'Eventos'**
  String get dexEventsButton;

  /// No description provided for @dexSpeciesEvents.
  ///
  /// In es, this message translates to:
  /// **'{count} eventos oficiales (distribución terminada)'**
  String dexSpeciesEvents(int count);

  /// No description provided for @livingDexButton.
  ///
  /// In es, this message translates to:
  /// **'Generar Living Dex en la partida actual'**
  String get livingDexButton;

  /// No description provided for @livingDexButtonDesc.
  ///
  /// In es, this message translates to:
  /// **'Un Pokémon legal de cada especie y forma que el juego admite, en orden de Pokédex, con tus datos de entrenador'**
  String get livingDexButtonDesc;

  /// No description provided for @livingDexKindTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Living Dex normal o variocolor?'**
  String get livingDexKindTitle;

  /// No description provided for @livingDexNormal.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get livingDexNormal;

  /// No description provided for @livingDexNormalDesc.
  ///
  /// In es, this message translates to:
  /// **'Ningún Pokémon variocolor'**
  String get livingDexNormalDesc;

  /// No description provided for @livingDexShiny.
  ///
  /// In es, this message translates to:
  /// **'Variocolor'**
  String get livingDexShiny;

  /// No description provided for @livingDexShinyDesc.
  ///
  /// In es, this message translates to:
  /// **'Variocolor donde el juego lo permite; los bloqueados quedan normales'**
  String get livingDexShinyDesc;

  /// No description provided for @livingDexConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Sobrescribir las cajas?'**
  String get livingDexConfirmTitle;

  /// No description provided for @livingDexConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Se sobrescribirán las {nBoxes} cajas de esta partida ({nCurrent} Pokémon guardados ahora); el equipo no se toca. La versión anterior queda en el historial del Arca y puedes volver a ella.\n\nSe crearán {n} Pokémon de {game}, cada uno de un encuentro real del juego (huevo, estático o salvaje) o de un evento oficial para los míticos y legendarios que solo existieron así, con tu nombre, ID, género e idioma.'**
  String livingDexConfirmBody(String game, int n, int nBoxes, int nCurrent);

  /// No description provided for @livingDexNoFit.
  ///
  /// In es, this message translates to:
  /// **'No caben todos: hay {nSlots} huecos y la Living Dex tiene {n}. Se llenarán las cajas hasta donde quepan (hasta {last}).'**
  String livingDexNoFit(String last, int n, int nSlots);

  /// No description provided for @livingDexShinyNote.
  ///
  /// In es, this message translates to:
  /// **'{n} quedarán normales (variocolor imposible: el juego o el encuentro no lo permite).'**
  String livingDexShinyNote(int n);

  /// No description provided for @livingDexExcludedNote.
  ///
  /// In es, this message translates to:
  /// **'No se incluyen las formas que solo existen en combate (megas, Gigamax, primigenias, Castform con clima, Cherrim soleado, Darmanitan Daruma, Aegislash filo, Meloetta danza, Mimikyu destapado, Wishiwashi banco…), las fusiones (Kyurem, Necrozma, Calyrex) ni los Pokémon dominantes. Tampoco las especies sin encuentro propio en esta versión ({n}: solo por intercambio, HOME u otra versión).'**
  String livingDexExcludedNote(int n);

  /// No description provided for @livingDexGenerate.
  ///
  /// In es, this message translates to:
  /// **'Generar y guardar'**
  String get livingDexGenerate;

  /// No description provided for @livingDexWorking.
  ///
  /// In es, this message translates to:
  /// **'Generando la Living Dex…'**
  String get livingDexWorking;

  /// No description provided for @livingDexDone.
  ///
  /// In es, this message translates to:
  /// **'Living Dex guardada en el Arca: {n} Pokémon ({nShiny} variocolor).'**
  String livingDexDone(int n, int nShiny);

  /// No description provided for @livingDexDoneLeft.
  ///
  /// In es, this message translates to:
  /// **'No cupieron {n}; puedes generarlos en otra partida.'**
  String livingDexDoneLeft(int n);

  /// No description provided for @livingDexNote.
  ///
  /// In es, this message translates to:
  /// **'Living Dex {kind} ({n} Pokémon)'**
  String livingDexNote(String kind, int n);

  /// No description provided for @livingDexKindNormal.
  ///
  /// In es, this message translates to:
  /// **'normal'**
  String get livingDexKindNormal;

  /// No description provided for @livingDexKindShiny.
  ///
  /// In es, this message translates to:
  /// **'variocolor'**
  String get livingDexKindShiny;

  /// No description provided for @livingDexUnsupported.
  ///
  /// In es, this message translates to:
  /// **'La Living Dex no está disponible en este juego.'**
  String get livingDexUnsupported;

  /// No description provided for @livingDexReadOnly.
  ///
  /// In es, this message translates to:
  /// **'Esta partida está dañada y se abrió en solo lectura.'**
  String get livingDexReadOnly;

  /// No description provided for @dexEventOnlyEnded.
  ///
  /// In es, this message translates to:
  /// **'Solo por evento · distribución terminada'**
  String get dexEventOnlyEnded;

  /// No description provided for @dexEventOnlyEndedDesc.
  ///
  /// In es, this message translates to:
  /// **'Esta especie solo se obtuvo en eventos o repartos oficiales que ya terminaron; su origen es el evento.'**
  String get dexEventOnlyEndedDesc;

  /// No description provided for @giftTrayTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo quieres recibir la tarjeta?'**
  String get giftTrayTitle;

  /// No description provided for @giftTrayInGame.
  ///
  /// In es, this message translates to:
  /// **'En la bandeja del juego'**
  String get giftTrayInGame;

  /// No description provided for @giftTrayInGameDesc.
  ///
  /// In es, this message translates to:
  /// **'Queda como tarjeta recibida y la recoges en el juego con el repartidor, como en la distribución original'**
  String get giftTrayInGameDesc;

  /// No description provided for @giftTrayInSlot.
  ///
  /// In es, this message translates to:
  /// **'Crear el Pokémon en este hueco'**
  String get giftTrayInSlot;

  /// No description provided for @giftTrayInSlotDesc.
  ///
  /// In es, this message translates to:
  /// **'Con los datos que el juego aplica al recibirlo'**
  String get giftTrayInSlotDesc;

  /// No description provided for @giftTrayDone.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta «{title}» en la bandeja del juego: recógela con el repartidor.'**
  String giftTrayDone(String title);

  /// No description provided for @editGiftCard.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta de Regalo Misterioso: {title}'**
  String editGiftCard(String title);

  /// No description provided for @livingDexSummaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Living Dex guardada'**
  String get livingDexSummaryTitle;

  /// No description provided for @livingDexSummaryNone.
  ///
  /// In es, this message translates to:
  /// **'Se generó todo lo que admite el juego.'**
  String get livingDexSummaryNone;

  /// No description provided for @livingDexSummaryMissing.
  ///
  /// In es, this message translates to:
  /// **'Lo que no se generó (o quedó normal), por motivo:'**
  String get livingDexSummaryMissing;

  /// No description provided for @ldReasonBattleOnly.
  ///
  /// In es, this message translates to:
  /// **'Formas que solo existen en combate'**
  String get ldReasonBattleOnly;

  /// No description provided for @ldReasonFused.
  ///
  /// In es, this message translates to:
  /// **'Fusiones, dominantes y nobles'**
  String get ldReasonFused;

  /// No description provided for @ldReasonBoxReverts.
  ///
  /// In es, this message translates to:
  /// **'Vuelven a su forma base en la caja'**
  String get ldReasonBoxReverts;

  /// No description provided for @ldReasonEventOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo por evento (distribución terminada)'**
  String get ldReasonEventOnly;

  /// No description provided for @ldReasonNeedsRegion.
  ///
  /// In es, this message translates to:
  /// **'Necesitan la región de otra consola'**
  String get ldReasonNeedsRegion;

  /// No description provided for @ldReasonNotObtainable.
  ///
  /// In es, this message translates to:
  /// **'Sin encuentro propio en esta versión (otra versión, intercambio o HOME)'**
  String get ldReasonNotObtainable;

  /// No description provided for @ldReasonShinyImpossible.
  ///
  /// In es, this message translates to:
  /// **'Variocolor imposible: quedaron normales'**
  String get ldReasonShinyImpossible;

  /// No description provided for @ldReasonDoesNotFit.
  ///
  /// In es, this message translates to:
  /// **'No cupieron en las cajas'**
  String get ldReasonDoesNotFit;

  /// No description provided for @transferTo.
  ///
  /// In es, this message translates to:
  /// **'Transferir a otra partida…'**
  String get transferTo;

  /// No description provided for @transferPokemonMenu.
  ///
  /// In es, this message translates to:
  /// **'Transferir Pokémon…'**
  String get transferPokemonMenu;

  /// No description provided for @transferTitle.
  ///
  /// In es, this message translates to:
  /// **'Transferir Pokémon'**
  String get transferTitle;

  /// No description provided for @transferIntro.
  ///
  /// In es, this message translates to:
  /// **'Lleva Pokémon a otra partida del Arca, aunque sea de otra generación, con las reglas de Pal Park, Poké Transfer, Poké Transporter, Banco y HOME. Las dos partidas se guardan como copias nuevas; las anteriores siguen en el historial.'**
  String get transferIntro;

  /// No description provided for @transferStepPokemon.
  ///
  /// In es, this message translates to:
  /// **'Pokémon'**
  String get transferStepPokemon;

  /// No description provided for @transferSelectedCount.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{Ninguno seleccionado} =1{1 seleccionado} other{{n} seleccionados}}'**
  String transferSelectedCount(int n);

  /// No description provided for @transferSelectAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get transferSelectAll;

  /// No description provided for @transferSelectNone.
  ///
  /// In es, this message translates to:
  /// **'Ninguno'**
  String get transferSelectNone;

  /// No description provided for @transferStepDestination.
  ///
  /// In es, this message translates to:
  /// **'Partida de destino'**
  String get transferStepDestination;

  /// No description provided for @transferNoDestinations.
  ///
  /// In es, this message translates to:
  /// **'No hay otra partida en el Arca a la que transferir.'**
  String get transferNoDestinations;

  /// No description provided for @transferStepWhere.
  ///
  /// In es, this message translates to:
  /// **'Dónde dejarlos'**
  String get transferStepWhere;

  /// No description provided for @transferFirstFree.
  ///
  /// In es, this message translates to:
  /// **'Primer hueco libre'**
  String get transferFirstFree;

  /// No description provided for @transferFromBox.
  ///
  /// In es, this message translates to:
  /// **'Desde {box}'**
  String transferFromBox(String box);

  /// No description provided for @transferStepPreview.
  ///
  /// In es, this message translates to:
  /// **'Vista previa'**
  String get transferStepPreview;

  /// No description provided for @transferStepMode.
  ///
  /// In es, this message translates to:
  /// **'Modo'**
  String get transferStepMode;

  /// No description provided for @transferModeMove.
  ///
  /// In es, this message translates to:
  /// **'Mover'**
  String get transferModeMove;

  /// No description provided for @transferModeCopy.
  ///
  /// In es, this message translates to:
  /// **'Copiar'**
  String get transferModeCopy;

  /// No description provided for @transferModeMoveDesc.
  ///
  /// In es, this message translates to:
  /// **'Se quita de la partida de origen, como en HOME.'**
  String get transferModeMoveDesc;

  /// No description provided for @transferModeCopyDesc.
  ///
  /// In es, this message translates to:
  /// **'El original se queda donde está.'**
  String get transferModeCopyDesc;

  /// No description provided for @transferCloneWarning.
  ///
  /// In es, this message translates to:
  /// **'Algún Pokémon tiene rastreador de HOME: la copia tendría el mismo y PKHeX (y HOME) la verían como un clon del original.'**
  String get transferCloneWarning;

  /// No description provided for @transferCloneConfirm.
  ///
  /// In es, this message translates to:
  /// **'Copiar igualmente como clon'**
  String get transferCloneConfirm;

  /// No description provided for @transferConfirm.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Transferir 1 Pokémon} other{Transferir {n} Pokémon}}'**
  String transferConfirm(int n);

  /// No description provided for @transferDone.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 Pokémon transferido a {game}.} other{{n} Pokémon transferidos a {game}.}}'**
  String transferDone(String game, int n);

  /// No description provided for @transferNoteTo.
  ///
  /// In es, this message translates to:
  /// **'Recibidos {n} Pokémon de {game}'**
  String transferNoteTo(String game, int n);

  /// No description provided for @transferNoteFrom.
  ///
  /// In es, this message translates to:
  /// **'Enviados {n} Pokémon a {game}'**
  String transferNoteFrom(String game, int n);

  /// No description provided for @transferDirty.
  ///
  /// In es, this message translates to:
  /// **'Guarda o descarta los cambios de esta partida antes de transferir.'**
  String get transferDirty;

  /// No description provided for @transferRoute.
  ///
  /// In es, this message translates to:
  /// **'Ruta: {route}'**
  String transferRoute(String route);

  /// No description provided for @transferGoesTo.
  ///
  /// In es, this message translates to:
  /// **'Irá a {slot}'**
  String transferGoesTo(String slot);

  /// No description provided for @transferNoChanges.
  ///
  /// In es, this message translates to:
  /// **'Sin cambios relevantes.'**
  String get transferNoChanges;

  /// No description provided for @transferChangeMoves.
  ///
  /// In es, this message translates to:
  /// **'Movimientos: {before} → {after}'**
  String transferChangeMoves(String after, String before);

  /// No description provided for @transferChangeBall.
  ///
  /// In es, this message translates to:
  /// **'Ball: {before} → {after}'**
  String transferChangeBall(String after, String before);

  /// No description provided for @transferChangeItemRemoved.
  ///
  /// In es, this message translates to:
  /// **'Se retira el objeto: {item}'**
  String transferChangeItemRemoved(String item);

  /// No description provided for @transferChangeItem.
  ///
  /// In es, this message translates to:
  /// **'Objeto: {before} → {after}'**
  String transferChangeItem(String after, String before);

  /// No description provided for @transferChangeRibbonsKept.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Conserva 1 cinta} other{Conserva {n} cintas}}'**
  String transferChangeRibbonsKept(int n);

  /// No description provided for @transferChangeRibbonsLost.
  ///
  /// In es, this message translates to:
  /// **'Cintas que no existen en el destino: {list}'**
  String transferChangeRibbonsLost(String list);

  /// No description provided for @transferChangeNickname.
  ///
  /// In es, this message translates to:
  /// **'Nombre: {before} → {after}'**
  String transferChangeNickname(String after, String before);

  /// No description provided for @transferChangeAbility.
  ///
  /// In es, this message translates to:
  /// **'Habilidad: {before} → {after}'**
  String transferChangeAbility(String after, String before);

  /// No description provided for @transferChangeLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel: {before} → {after}'**
  String transferChangeLevel(String after, String before);

  /// No description provided for @transferChangeForm.
  ///
  /// In es, this message translates to:
  /// **'Cambia de forma'**
  String get transferChangeForm;

  /// No description provided for @transferChangeIvs.
  ///
  /// In es, this message translates to:
  /// **'IV nuevos: la Consola Virtual da 3 IV perfectos (5 a Mew y Celebi)'**
  String get transferChangeIvs;

  /// No description provided for @transferChangeNature.
  ///
  /// In es, this message translates to:
  /// **'Cambia la naturaleza'**
  String get transferChangeNature;

  /// No description provided for @transferBlockBackwards.
  ///
  /// In es, this message translates to:
  /// **'No puede volver a una generación anterior.'**
  String get transferBlockBackwards;

  /// No description provided for @transferBlockNoRoute.
  ///
  /// In es, this message translates to:
  /// **'No hay forma oficial de llevarlo a ese juego.'**
  String get transferBlockNoRoute;

  /// No description provided for @transferBlockShadow.
  ///
  /// In es, this message translates to:
  /// **'Es un Pokémon oscuro: primero hay que purificarlo en Colosseum o XD.'**
  String get transferBlockShadow;

  /// No description provided for @transferBlockEgg.
  ///
  /// In es, this message translates to:
  /// **'Los huevos solo se intercambian entre juegos de la misma generación.'**
  String get transferBlockEgg;

  /// No description provided for @transferBlockSpecies.
  ///
  /// In es, this message translates to:
  /// **'Esta especie no existe en el juego de destino.'**
  String get transferBlockSpecies;

  /// No description provided for @transferBlockForm.
  ///
  /// In es, this message translates to:
  /// **'Esta forma no puede ir a ese juego.'**
  String get transferBlockForm;

  /// No description provided for @transferBlockBdsp.
  ///
  /// In es, this message translates to:
  /// **'Spinda y Nincada no pueden entrar ni salir de Diamante Brillante y Perla Reluciente.'**
  String get transferBlockBdsp;

  /// No description provided for @transferBlockLetsGo.
  ///
  /// In es, this message translates to:
  /// **'A Let\'s Go solo vuelven Pokémon que salieron de Let\'s Go.'**
  String get transferBlockLetsGo;

  /// No description provided for @transferBlockGbLanguage.
  ///
  /// In es, this message translates to:
  /// **'Las partidas japonesas y las internacionales de Game Boy no pueden intercambiar.'**
  String get transferBlockGbLanguage;

  /// No description provided for @transferBlockGen1.
  ///
  /// In es, this message translates to:
  /// **'La especie, sus movimientos u objeto no existen en Gen 1.'**
  String get transferBlockGen1;

  /// No description provided for @transferBlockUnsupported.
  ///
  /// In es, this message translates to:
  /// **'Colosseum y XD no reciben Pokémon de otros juegos aquí.'**
  String get transferBlockUnsupported;

  /// No description provided for @transferSkipNoSpace.
  ///
  /// In es, this message translates to:
  /// **'No queda sitio en las cajas del destino.'**
  String get transferSkipNoSpace;

  /// No description provided for @transferSkipLocked.
  ///
  /// In es, this message translates to:
  /// **'Está en un hueco bloqueado.'**
  String get transferSkipLocked;

  /// No description provided for @transferSkipLastInParty.
  ///
  /// In es, this message translates to:
  /// **'Es el último del equipo: el equipo no puede quedarse vacío.'**
  String get transferSkipLastInParty;

  /// No description provided for @transferHomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Este traspaso pasa por Pokémon HOME'**
  String get transferHomeTitle;

  /// No description provided for @transferHomeBody.
  ///
  /// In es, this message translates to:
  /// **'La app solo puede garantizar la continuidad hasta Alola (Gen 7: Sol/Luna, Ultrasol/Ultraluna y Pokémon Bank). Para llegar a un juego de Switch, el Pokémon necesita un rastreador de HOME: lo genera la app en tu dispositivo, no los servidores de HOME. PKHeX lo da por válido, pero no podemos garantizar cómo lo trataría el HOME real: te recomendamos no subir a HOME los Pokémon transferidos así.'**
  String get transferHomeBody;

  /// No description provided for @transferHomeAck.
  ///
  /// In es, this message translates to:
  /// **'Entiendo'**
  String get transferHomeAck;

  /// No description provided for @transferAlolaButton.
  ///
  /// In es, this message translates to:
  /// **'Llevar hasta Alola y continuar con Banco/HOME'**
  String get transferAlolaButton;

  /// No description provided for @transferAlolaRecommended.
  ///
  /// In es, this message translates to:
  /// **'Recomendado: llévalo con la app hasta un juego de Alola y desde ahí usa Pokémon Bank y HOME oficiales, para que HOME le asigne su propio rastreador.'**
  String get transferAlolaRecommended;

  /// No description provided for @transferAlolaNone.
  ///
  /// In es, this message translates to:
  /// **'Para eso necesitas una partida de Sol/Luna o Ultrasol/Ultraluna en el Arca.'**
  String get transferAlolaNone;

  /// No description provided for @transferAlolaPick.
  ///
  /// In es, this message translates to:
  /// **'Elige la partida de Alola'**
  String get transferAlolaPick;

  /// No description provided for @transferGuideButton.
  ///
  /// In es, this message translates to:
  /// **'Cómo seguir con Banco y HOME'**
  String get transferGuideButton;

  /// No description provided for @transferGuideTitle.
  ///
  /// In es, this message translates to:
  /// **'De Alola a Switch con Banco y HOME'**
  String get transferGuideTitle;

  /// No description provided for @transferGuideBody.
  ///
  /// In es, this message translates to:
  /// **'1. Exporta la partida de Alola desde el Arca y ponla en tu 3DS.\n2. En la 3DS, abre Pokémon Bank y deposita el Pokémon (Poké Transporter solo hace falta para Gen 5 y la Consola Virtual).\n3. En Pokémon HOME (móvil o Switch), usa «Pokémon Bank» para pasar la caja de Bank a HOME.\n4. En la Switch, abre HOME y lleva el Pokémon a Espada/Escudo, Diamante Brillante/Perla Reluciente, Leyendas Arceus, Escarlata/Púrpura o Leyendas Z-A.\n\nPokémon Bank solo funciona en una 3DS que ya lo tenga instalado: la eShop de 3DS cerró en 2023. Let\'s Go no usa Bank: va a HOME directamente desde su propio juego.'**
  String get transferGuideBody;

  /// No description provided for @transferLegality.
  ///
  /// In es, this message translates to:
  /// **'Legalidad en el destino'**
  String get transferLegality;

  /// No description provided for @transferNothingReady.
  ///
  /// In es, this message translates to:
  /// **'Ninguno de los Pokémon elegidos se puede transferir a esa partida.'**
  String get transferNothingReady;

  /// No description provided for @transferFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo transferir: {error}'**
  String transferFailed(String error);

  /// No description provided for @toolsDexNumber.
  ///
  /// In es, this message translates to:
  /// **'Nº de Pokédex'**
  String get toolsDexNumber;

  /// No description provided for @toolsType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get toolsType;

  /// No description provided for @toolsGeneration.
  ///
  /// In es, this message translates to:
  /// **'Generación'**
  String get toolsGeneration;

  /// No description provided for @toolsLivingDexEachSpeciesIn.
  ///
  /// In es, this message translates to:
  /// **'Living dex (cada especie en su hueco)'**
  String get toolsLivingDexEachSpeciesIn;

  /// No description provided for @toolsLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel'**
  String get toolsLevel;

  /// No description provided for @toolsShinyFirst.
  ///
  /// In es, this message translates to:
  /// **'Variocolor primero'**
  String get toolsShinyFirst;

  /// No description provided for @toolsSortBoxes.
  ///
  /// In es, this message translates to:
  /// **'Ordenar cajas'**
  String get toolsSortBoxes;

  /// No description provided for @toolsOrderBy.
  ///
  /// In es, this message translates to:
  /// **'Criterio'**
  String get toolsOrderBy;

  /// No description provided for @toolsScope.
  ///
  /// In es, this message translates to:
  /// **'Alcance'**
  String get toolsScope;

  /// No description provided for @toolsAllBoxes.
  ///
  /// In es, this message translates to:
  /// **'Todas las cajas'**
  String get toolsAllBoxes;

  /// No description provided for @toolsFrom.
  ///
  /// In es, this message translates to:
  /// **'De'**
  String get toolsFrom;

  /// No description provided for @toolsTo.
  ///
  /// In es, this message translates to:
  /// **'a'**
  String get toolsTo;

  /// No description provided for @toolsAlreadySortedNothingToMove.
  ///
  /// In es, this message translates to:
  /// **'Ya está ordenado: no hay nada que mover.'**
  String get toolsAlreadySortedNothingToMove;

  /// No description provided for @toolsSlotsChangeYouCanUndo.
  ///
  /// In es, this message translates to:
  /// **'Cambian {moved} huecos. Podrás deshacerlo.'**
  String toolsSlotsChangeYouCanUndo(Object moved);

  /// No description provided for @toolsDuplicatesGoAfterTheLast.
  ///
  /// In es, this message translates to:
  /// **'{overflow} repetidos van detrás del último número.'**
  String toolsDuplicatesGoAfterTheLast(Object overflow);

  /// No description provided for @toolsApplyOrder.
  ///
  /// In es, this message translates to:
  /// **'Aplicar orden'**
  String get toolsApplyOrder;

  /// No description provided for @toolsOfficialFormat.
  ///
  /// In es, this message translates to:
  /// **'Formato oficial'**
  String get toolsOfficialFormat;

  /// No description provided for @toolsRegulation.
  ///
  /// In es, this message translates to:
  /// **'Regulación'**
  String get toolsRegulation;

  /// No description provided for @toolsYourPokemon.
  ///
  /// In es, this message translates to:
  /// **'Tus Pokémon'**
  String get toolsYourPokemon;

  /// No description provided for @toolsSearchPokemon.
  ///
  /// In es, this message translates to:
  /// **'Buscar Pokémon'**
  String get toolsSearchPokemon;

  /// No description provided for @toolsDatesNotConfirmedByAn.
  ///
  /// In es, this message translates to:
  /// **'Fechas sin confirmar en una fuente oficial ({datesSource}).'**
  String toolsDatesNotConfirmedByAn(Object datesSource);

  /// No description provided for @toolsRules.
  ///
  /// In es, this message translates to:
  /// **'Reglas'**
  String get toolsRules;

  /// No description provided for @toolsViewSource.
  ///
  /// In es, this message translates to:
  /// **'Ver la fuente'**
  String get toolsViewSource;

  /// No description provided for @toolsAllowed.
  ///
  /// In es, this message translates to:
  /// **'Permitidos ({allowedCount})'**
  String toolsAllowed(Object allowedCount);

  /// No description provided for @toolsBannedRestrictedLegendariesAndMythicals.
  ///
  /// In es, this message translates to:
  /// **'Prohibidos: legendarios restringidos y singulares ({bannedCount})'**
  String toolsBannedRestrictedLegendariesAndMythicals(Object bannedCount);

  /// No description provided for @toolsDoubleBattlesVGCTeamOf.
  ///
  /// In es, this message translates to:
  /// **'Combates dobles (VGC): equipo de {teamSize}, se eligen {bringDoubles}. Individuales: se eligen {bringSingles}.'**
  String toolsDoubleBattlesVGCTeamOf(
    Object teamSize,
    Object bringDoubles,
    Object bringSingles,
  );

  /// No description provided for @toolsLevelHigherLevelPokemon.
  ///
  /// In es, this message translates to:
  /// **'Nivel {level}: los Pokémon de más nivel se ajustan a {level}.'**
  String toolsLevelHigherLevelPokemon(Object level);

  /// No description provided for @toolsSpeciesClauseNoRepeatedSpecies.
  ///
  /// In es, this message translates to:
  /// **'Cláusula de especie: no se puede repetir especie.'**
  String get toolsSpeciesClauseNoRepeatedSpecies;

  /// No description provided for @toolsItemClauseEachItemAt.
  ///
  /// In es, this message translates to:
  /// **'Cláusula de objeto: cada objeto como mucho {itemClause} vez.'**
  String toolsItemClauseEachItemAt(Object itemClause);

  /// No description provided for @toolsRestrictedLegendariesAndMythicalsAre.
  ///
  /// In es, this message translates to:
  /// **'Prohibidos los legendarios restringidos y los singulares.'**
  String get toolsRestrictedLegendariesAndMythicalsAre;

  /// No description provided for @toolsMegaEvolutionAvailableForSpecies.
  ///
  /// In es, this message translates to:
  /// **'Megaevolución disponible para {megaSpeciesCount} especies.'**
  String toolsMegaEvolutionAvailableForSpecies(Object megaSpeciesCount);

  /// No description provided for @toolsOpenTeamSheets.
  ///
  /// In es, this message translates to:
  /// **'Hojas de equipo abiertas (Open Team Sheets).'**
  String get toolsOpenTeamSheets;

  /// No description provided for @toolsAllowedItemsTheSourceHas.
  ///
  /// In es, this message translates to:
  /// **'Objetos permitidos: la fuente no da una lista completa; consúltala en el juego.'**
  String get toolsAllowedItemsTheSourceHas;

  /// No description provided for @toolsOfPokemonInYour.
  ///
  /// In es, this message translates to:
  /// **'{eligible} de {allCount} Pokémon de tus partidas son elegibles para {formatName}.'**
  String toolsOfPokemonInYour(
    Object eligible,
    Object allCount,
    Object formatName,
  );

  /// No description provided for @toolsToUseThemTheyMust.
  ///
  /// In es, this message translates to:
  /// **'Para usarlos hay que llevarlos a Pokémon Champions a través de Pokémon HOME.'**
  String get toolsToUseThemTheyMust;

  /// No description provided for @toolsEligibleOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo elegibles'**
  String get toolsEligibleOnly;

  /// No description provided for @toolsThereAreNoPokemon.
  ///
  /// In es, this message translates to:
  /// **'No hay Pokémon en el Arca.'**
  String get toolsThereAreNoPokemon;

  /// No description provided for @toolsHasAMegaEvolution.
  ///
  /// In es, this message translates to:
  /// **'Tiene Megaevolución'**
  String get toolsHasAMegaEvolution;

  /// No description provided for @toolsPokemonAddedToThe.
  ///
  /// In es, this message translates to:
  /// **'{added} Pokémon añadidos al borrador.'**
  String toolsPokemonAddedToThe(Object added);

  /// No description provided for @toolsBoxesSorted.
  ///
  /// In es, this message translates to:
  /// **'Cajas ordenadas.'**
  String get toolsBoxesSorted;

  /// No description provided for @toolsUndo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get toolsUndo;

  /// No description provided for @toolsImportFromShowdown.
  ///
  /// In es, this message translates to:
  /// **'Importar de Showdown'**
  String get toolsImportFromShowdown;

  /// No description provided for @toolsTeamToShowdown.
  ///
  /// In es, this message translates to:
  /// **'Equipo a Showdown'**
  String get toolsTeamToShowdown;

  /// No description provided for @toolsPasteOneOrMorePok.
  ///
  /// In es, this message translates to:
  /// **'Pega uno o varios Pokémon en formato de Pokémon Showdown (nombres en inglés).'**
  String get toolsPasteOneOrMorePok;

  /// No description provided for @toolsAnalyze.
  ///
  /// In es, this message translates to:
  /// **'Analizar'**
  String get toolsAnalyze;

  /// No description provided for @toolsParty.
  ///
  /// In es, this message translates to:
  /// **'Equipo'**
  String get toolsParty;

  /// No description provided for @toolsBoxes.
  ///
  /// In es, this message translates to:
  /// **'Cajas'**
  String get toolsBoxes;

  /// No description provided for @toolsNoPokemonFoundIn.
  ///
  /// In es, this message translates to:
  /// **'No se encontró ningún Pokémon en el texto.'**
  String get toolsNoPokemonFoundIn;

  /// No description provided for @toolsOnlyRoomForOf.
  ///
  /// In es, this message translates to:
  /// **'Solo hay sitio para {room} de {okCount}.'**
  String toolsOnlyRoomForOf(Object room, Object okCount);

  /// No description provided for @toolsAddToTheSave.
  ///
  /// In es, this message translates to:
  /// **'Añadir {count} al save'**
  String toolsAddToTheSave(Object count);

  /// No description provided for @toolsNoWarnings.
  ///
  /// In es, this message translates to:
  /// **'Sin avisos.'**
  String get toolsNoWarnings;

  /// No description provided for @toolsShowdownText.
  ///
  /// In es, this message translates to:
  /// **'Texto de Showdown'**
  String get toolsShowdownText;

  /// No description provided for @toolsNoPokemon.
  ///
  /// In es, this message translates to:
  /// **'(sin Pokémon)'**
  String get toolsNoPokemon;

  /// No description provided for @toolsCopy.
  ///
  /// In es, this message translates to:
  /// **'Copiar'**
  String get toolsCopy;

  /// No description provided for @toolsShare.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get toolsShare;

  /// No description provided for @toolsShareCard.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta para compartir'**
  String get toolsShareCard;

  /// No description provided for @toolsSavedTo.
  ///
  /// In es, this message translates to:
  /// **'Guardada en'**
  String get toolsSavedTo;

  /// No description provided for @toolsSavePNG.
  ///
  /// In es, this message translates to:
  /// **'Guardar PNG'**
  String get toolsSavePNG;

  /// No description provided for @toolsNoShareMenuOnThis.
  ///
  /// In es, this message translates to:
  /// **'No hay menú de compartir en este sistema: usa «Guardar PNG».'**
  String get toolsNoShareMenuOnThis;

  /// No description provided for @toolsShiny.
  ///
  /// In es, this message translates to:
  /// **'Variocolor'**
  String get toolsShiny;

  /// No description provided for @toolsNature.
  ///
  /// In es, this message translates to:
  /// **'Naturaleza'**
  String get toolsNature;

  /// No description provided for @toolsAbility.
  ///
  /// In es, this message translates to:
  /// **'Habilidad'**
  String get toolsAbility;

  /// No description provided for @toolsItem.
  ///
  /// In es, this message translates to:
  /// **'Objeto'**
  String get toolsItem;

  /// No description provided for @toolsTeraType.
  ///
  /// In es, this message translates to:
  /// **'Teratipo'**
  String get toolsTeraType;

  /// No description provided for @toolsStellar.
  ///
  /// In es, this message translates to:
  /// **'Astral'**
  String get toolsStellar;

  /// No description provided for @toolsOrigin.
  ///
  /// In es, this message translates to:
  /// **'Origen'**
  String get toolsOrigin;

  /// No description provided for @toolsRibbons.
  ///
  /// In es, this message translates to:
  /// **'Cintas'**
  String get toolsRibbons;

  /// No description provided for @toolsMoves.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get toolsMoves;

  /// No description provided for @toolsMadeWithPKArkTools.
  ///
  /// In es, this message translates to:
  /// **'Hecho con PKArkTools'**
  String get toolsMadeWithPKArkTools;

  /// No description provided for @toolsCopiedToClipboard.
  ///
  /// In es, this message translates to:
  /// **'Copiado al portapapeles'**
  String get toolsCopiedToClipboard;

  /// No description provided for @toolsBoxesSortedNote.
  ///
  /// In es, this message translates to:
  /// **'Cajas ordenadas ({count} huecos)'**
  String toolsBoxesSortedNote(int count);

  /// No description provided for @clonesSection.
  ///
  /// In es, this message translates to:
  /// **'Clones de HOME'**
  String get clonesSection;

  /// No description provided for @clonesSectionDesc.
  ///
  /// In es, this message translates to:
  /// **'Cada Pokémon que pasa por HOME recibe un rastreador único. Si dos Pokémon de tus partidas tienen el mismo, son copias del mismo Pokémon: HOME puede rechazarlos o marcarlos.'**
  String get clonesSectionDesc;

  /// No description provided for @clonesCheck.
  ///
  /// In es, this message translates to:
  /// **'Buscar clones en el Arca'**
  String get clonesCheck;

  /// No description provided for @clonesNone.
  ///
  /// In es, this message translates to:
  /// **'No hay clones: ningún rastreador de HOME se repite.'**
  String get clonesNone;

  /// No description provided for @clonesFound.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 Pokémon está repetido} other{{count} Pokémon están repetidos}} (mismo rastreador de HOME).'**
  String clonesFound(int count);

  /// No description provided for @clonesRecheck.
  ///
  /// In es, this message translates to:
  /// **'Volver a buscar'**
  String get clonesRecheck;

  /// No description provided for @clonesTracker.
  ///
  /// In es, this message translates to:
  /// **'Rastreador {tracker} · {count} copias'**
  String clonesTracker(String tracker, int count);

  /// No description provided for @aboutNotAffiliated.
  ///
  /// In es, this message translates to:
  /// **'PKArkTools no está afiliado a Nintendo, The Pokémon Company ni Game Freak. Pokémon y los nombres de sus personajes son marcas registradas de sus respectivos dueños.'**
  String get aboutNotAffiliated;

  /// No description provided for @toolsChampionsUpdatedOn.
  ///
  /// In es, this message translates to:
  /// **'Actualizado el {date} · fuente: Showdown {commit}'**
  String toolsChampionsUpdatedOn(String commit, String date);

  /// No description provided for @toolsChampionsEndsNext.
  ///
  /// In es, this message translates to:
  /// **'Termina el {date}. Siguiente: {next}.'**
  String toolsChampionsEndsNext(String date, String next);

  /// No description provided for @toolsChampionsNextFrom.
  ///
  /// In es, this message translates to:
  /// **'{name} (desde el {date})'**
  String toolsChampionsNextFrom(String date, String name);

  /// No description provided for @toolsChampionsNextNotAnnounced.
  ///
  /// In es, this message translates to:
  /// **'aún sin anunciar'**
  String get toolsChampionsNextNotAnnounced;

  /// No description provided for @toolsChampionsUpToDate.
  ///
  /// In es, this message translates to:
  /// **'Los datos del formato ya están al día.'**
  String get toolsChampionsUpToDate;

  /// No description provided for @toolsChampionsUpdated.
  ///
  /// In es, this message translates to:
  /// **'Datos del formato actualizados: {name}.'**
  String toolsChampionsUpdated(String name);

  /// No description provided for @toolsChampionsCheckFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo comprobar (¿sin conexión?): se usan los datos guardados.'**
  String get toolsChampionsCheckFailed;

  /// No description provided for @toolsChampionsFutureSchema.
  ///
  /// In es, this message translates to:
  /// **'Hay datos más nuevos del formato que esta versión no sabe leer: actualiza PKArkTools.'**
  String get toolsChampionsFutureSchema;

  /// No description provided for @eventsDataStatus.
  ///
  /// In es, this message translates to:
  /// **'{count} eventos · actualizados el {date} · PKHeX {commit}'**
  String eventsDataStatus(String commit, int count, String date);

  /// No description provided for @eventsCheckNew.
  ///
  /// In es, this message translates to:
  /// **'Buscar eventos nuevos'**
  String get eventsCheckNew;

  /// No description provided for @eventsUpToDate.
  ///
  /// In es, this message translates to:
  /// **'La base de eventos ya está al día.'**
  String get eventsUpToDate;

  /// No description provided for @eventsUpdatedTo.
  ///
  /// In es, this message translates to:
  /// **'Base de eventos actualizada: {count} eventos.'**
  String eventsUpdatedTo(int count);

  /// No description provided for @eventsCheckFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo comprobar (¿sin conexión?): se usa la base guardada.'**
  String get eventsCheckFailed;

  /// No description provided for @eventsFutureSchema.
  ///
  /// In es, this message translates to:
  /// **'Hay una base de eventos más nueva que esta versión no sabe leer: actualiza PKArkTools.'**
  String get eventsFutureSchema;

  /// No description provided for @eventsNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo'**
  String get eventsNew;

  /// No description provided for @eventsNewCount.
  ///
  /// In es, this message translates to:
  /// **'{count} nuevos desde la última vez'**
  String eventsNewCount(int count);

  /// No description provided for @shadowMarkChip.
  ///
  /// In es, this message translates to:
  /// **'Pokémon oscuro'**
  String get shadowMarkChip;

  /// No description provided for @shadowMarkTooltip.
  ///
  /// In es, this message translates to:
  /// **'Pokémon oscuro: tiene el corazón cerrado. Hay que purificarlo en Colosseum o XD antes de llevarlo a otro juego.'**
  String get shadowMarkTooltip;

  /// No description provided for @shadowPurifiedTooltip.
  ///
  /// In es, this message translates to:
  /// **'Fue un Pokémon oscuro y ya está purificado: puede ir a otros juegos.'**
  String get shadowPurifiedTooltip;

  /// No description provided for @shadowHeartProgress.
  ///
  /// In es, this message translates to:
  /// **'Corazón abierto: {percent} % (medidor {value} / {max})'**
  String shadowHeartProgress(String max, String percent, String value);

  /// No description provided for @shadowHeartUnknown.
  ///
  /// In es, this message translates to:
  /// **'Medidor de corazón: {value}'**
  String shadowHeartUnknown(String value);

  /// No description provided for @navCompetitive.
  ///
  /// In es, this message translates to:
  /// **'Competitivo'**
  String get navCompetitive;

  /// No description provided for @navCompetitiveShort.
  ///
  /// In es, this message translates to:
  /// **'Combate'**
  String get navCompetitiveShort;

  /// No description provided for @compSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Pokémon Champions · {formatName}'**
  String compSubtitle(String formatName);

  /// No description provided for @compRegulationUntil.
  ///
  /// In es, this message translates to:
  /// **'Regulación {code} · hasta el {date} · siguiente: {next}'**
  String compRegulationUntil(String code, String date, String next);

  /// No description provided for @compRegulationEnded.
  ///
  /// In es, this message translates to:
  /// **'La regulación {code} terminó el {date}: buscando los datos de la nueva…'**
  String compRegulationEnded(String code, String date);

  /// No description provided for @compFormatDesc.
  ///
  /// In es, this message translates to:
  /// **'Regulación vigente, reglas, Pokémon permitidos y cuáles de tus partidas valen.'**
  String get compFormatDesc;

  /// No description provided for @compStatsTitle.
  ///
  /// In es, this message translates to:
  /// **'Calculadora de estadísticas'**
  String get compStatsTitle;

  /// No description provided for @compStatsDesc.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas finales con las reglas de Champions (nivel 50, puntos de estadística).'**
  String get compStatsDesc;

  /// No description provided for @compDamageTitle.
  ///
  /// In es, this message translates to:
  /// **'Calculadora de daño'**
  String get compDamageTitle;

  /// No description provided for @compDamageDesc.
  ///
  /// In es, this message translates to:
  /// **'Rango de daño, probabilidad de KO y texto para compartir.'**
  String get compDamageDesc;

  /// No description provided for @compTeamsTitle.
  ///
  /// In es, this message translates to:
  /// **'Mis equipos'**
  String get compTeamsTitle;

  /// No description provided for @compTeamsDesc.
  ///
  /// In es, this message translates to:
  /// **'Equipos guardados en tu Arca (Competitive/Teams/), con validación de la regulación.'**
  String get compTeamsDesc;

  /// No description provided for @compShowdownTitle.
  ///
  /// In es, this message translates to:
  /// **'Showdown'**
  String get compShowdownTitle;

  /// No description provided for @compShowdownDesc.
  ///
  /// In es, this message translates to:
  /// **'Comprueba un equipo pegado de Showdown o exporta el de una partida.'**
  String get compShowdownDesc;

  /// No description provided for @compShowdownCheck.
  ///
  /// In es, this message translates to:
  /// **'Comprobar'**
  String get compShowdownCheck;

  /// No description provided for @compShowdownPasteHint.
  ///
  /// In es, this message translates to:
  /// **'Pega un equipo de Pokémon Showdown (nombres en inglés) para ver si vale en {formatName}.'**
  String compShowdownPasteHint(String formatName);

  /// No description provided for @compShowdownAllowed.
  ///
  /// In es, this message translates to:
  /// **'Permitido'**
  String get compShowdownAllowed;

  /// No description provided for @compShowdownLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel {level}: se ajusta a {cap}.'**
  String compShowdownLevel(String cap, String level);

  /// No description provided for @compShowdownExportTitle.
  ///
  /// In es, this message translates to:
  /// **'Exportar el equipo de una partida'**
  String get compShowdownExportTitle;

  /// No description provided for @compShowdownImportHint.
  ///
  /// In es, this message translates to:
  /// **'Para importar a una partida, ábrela en el Arca y usa «Importar de Showdown».'**
  String get compShowdownImportHint;

  /// No description provided for @compTeamOk.
  ///
  /// In es, this message translates to:
  /// **'El equipo cumple las reglas del formato.'**
  String get compTeamOk;

  /// No description provided for @compSpecies.
  ///
  /// In es, this message translates to:
  /// **'Especie'**
  String get compSpecies;

  /// No description provided for @compSoon.
  ///
  /// In es, this message translates to:
  /// **'Próximamente'**
  String get compSoon;

  /// No description provided for @compNoMega.
  ///
  /// In es, this message translates to:
  /// **'Sin Mega'**
  String get compNoMega;

  /// No description provided for @compStatPoints.
  ///
  /// In es, this message translates to:
  /// **'Puntos (SP)'**
  String get compStatPoints;

  /// No description provided for @compSpTotal.
  ///
  /// In es, this message translates to:
  /// **'Puntos: {used} / {max}'**
  String compSpTotal(int max, int used);

  /// No description provided for @compChampionsRules.
  ///
  /// In es, this message translates to:
  /// **'Champions: nivel 50, IVs al máximo y puntos de estadística en lugar de EVs (hasta {perStat} por estadística, {total} en total).'**
  String compChampionsRules(int perStat, int total);

  /// No description provided for @compLoadFromArk.
  ///
  /// In es, this message translates to:
  /// **'Cargar de mis Pokémon'**
  String get compLoadFromArk;

  /// No description provided for @compPasteShowdown.
  ///
  /// In es, this message translates to:
  /// **'Pegar de Showdown'**
  String get compPasteShowdown;

  /// No description provided for @compFromArkNote.
  ///
  /// In es, this message translates to:
  /// **'Se pasa a las reglas de Champions: los EVs se convierten en los puntos que dan la misma estadística a nivel 50 (no es la conversión oficial de HOME).'**
  String get compFromArkNote;

  /// No description provided for @compAttacker.
  ///
  /// In es, this message translates to:
  /// **'Atacante'**
  String get compAttacker;

  /// No description provided for @compDefender.
  ///
  /// In es, this message translates to:
  /// **'Defensor'**
  String get compDefender;

  /// No description provided for @compLoadFromTeams.
  ///
  /// In es, this message translates to:
  /// **'Mis equipos'**
  String get compLoadFromTeams;

  /// No description provided for @compLoadFromArkShort.
  ///
  /// In es, this message translates to:
  /// **'Mis Pokémon'**
  String get compLoadFromArkShort;

  /// No description provided for @compNoTeamsToLoad.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes equipos guardados con Pokémon.'**
  String get compNoTeamsToLoad;

  /// No description provided for @compField.
  ///
  /// In es, this message translates to:
  /// **'Campo y condiciones'**
  String get compField;

  /// No description provided for @compStages.
  ///
  /// In es, this message translates to:
  /// **'Cambios de estadísticas'**
  String get compStages;

  /// No description provided for @compSpShort.
  ///
  /// In es, this message translates to:
  /// **'Pts {n}'**
  String compSpShort(int n);

  /// No description provided for @compSwap.
  ///
  /// In es, this message translates to:
  /// **'Intercambiar'**
  String get compSwap;

  /// No description provided for @compStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get compStatus;

  /// No description provided for @compStatusNone.
  ///
  /// In es, this message translates to:
  /// **'Ninguno'**
  String get compStatusNone;

  /// No description provided for @compStatusBurn.
  ///
  /// In es, this message translates to:
  /// **'Quemado'**
  String get compStatusBurn;

  /// No description provided for @compStatusPar.
  ///
  /// In es, this message translates to:
  /// **'Paralizado'**
  String get compStatusPar;

  /// No description provided for @compStatusPoison.
  ///
  /// In es, this message translates to:
  /// **'Envenenado'**
  String get compStatusPoison;

  /// No description provided for @compStatusSleep.
  ///
  /// In es, this message translates to:
  /// **'Dormido'**
  String get compStatusSleep;

  /// No description provided for @compHp.
  ///
  /// In es, this message translates to:
  /// **'PS'**
  String get compHp;

  /// No description provided for @compMove.
  ///
  /// In es, this message translates to:
  /// **'Movimiento'**
  String get compMove;

  /// No description provided for @compDoubles.
  ///
  /// In es, this message translates to:
  /// **'Dobles'**
  String get compDoubles;

  /// No description provided for @compSingles.
  ///
  /// In es, this message translates to:
  /// **'Individuales'**
  String get compSingles;

  /// No description provided for @compWeather.
  ///
  /// In es, this message translates to:
  /// **'Clima'**
  String get compWeather;

  /// No description provided for @compTerrain.
  ///
  /// In es, this message translates to:
  /// **'Campo'**
  String get compTerrain;

  /// No description provided for @compNone.
  ///
  /// In es, this message translates to:
  /// **'Ninguno'**
  String get compNone;

  /// No description provided for @compSun.
  ///
  /// In es, this message translates to:
  /// **'Sol'**
  String get compSun;

  /// No description provided for @compRain.
  ///
  /// In es, this message translates to:
  /// **'Lluvia'**
  String get compRain;

  /// No description provided for @compSand.
  ///
  /// In es, this message translates to:
  /// **'Tormenta de arena'**
  String get compSand;

  /// No description provided for @compSnow.
  ///
  /// In es, this message translates to:
  /// **'Nieve'**
  String get compSnow;

  /// No description provided for @compElectricTerrain.
  ///
  /// In es, this message translates to:
  /// **'Eléctrico'**
  String get compElectricTerrain;

  /// No description provided for @compGrassyTerrain.
  ///
  /// In es, this message translates to:
  /// **'De Hierba'**
  String get compGrassyTerrain;

  /// No description provided for @compPsychicTerrain.
  ///
  /// In es, this message translates to:
  /// **'Psíquico'**
  String get compPsychicTerrain;

  /// No description provided for @compMistyTerrain.
  ///
  /// In es, this message translates to:
  /// **'De Niebla'**
  String get compMistyTerrain;

  /// No description provided for @compCrit.
  ///
  /// In es, this message translates to:
  /// **'Crítico'**
  String get compCrit;

  /// No description provided for @compSpread.
  ///
  /// In es, this message translates to:
  /// **'A varios objetivos'**
  String get compSpread;

  /// No description provided for @compHelpingHand.
  ///
  /// In es, this message translates to:
  /// **'Refuerzo'**
  String get compHelpingHand;

  /// No description provided for @compReflect.
  ///
  /// In es, this message translates to:
  /// **'Reflejo'**
  String get compReflect;

  /// No description provided for @compLightScreen.
  ///
  /// In es, this message translates to:
  /// **'Pantalla de Luz'**
  String get compLightScreen;

  /// No description provided for @compAuroraVeil.
  ///
  /// In es, this message translates to:
  /// **'Velo Aurora'**
  String get compAuroraVeil;

  /// No description provided for @compPickMove.
  ///
  /// In es, this message translates to:
  /// **'Elige un movimiento.'**
  String get compPickMove;

  /// No description provided for @compNoEffect.
  ///
  /// In es, this message translates to:
  /// **'No le afecta'**
  String get compNoEffect;

  /// No description provided for @compNoKo.
  ///
  /// In es, this message translates to:
  /// **'Sin KO'**
  String get compNoKo;

  /// No description provided for @compKoGuaranteed.
  ///
  /// In es, this message translates to:
  /// **'{ko} asegurado'**
  String compKoGuaranteed(String ko);

  /// No description provided for @compKoChance.
  ///
  /// In es, this message translates to:
  /// **'{chance} % de {ko}'**
  String compKoChance(String chance, String ko);

  /// No description provided for @compDamageRange.
  ///
  /// In es, this message translates to:
  /// **'{min}–{max} de {hp} PS'**
  String compDamageRange(int hp, int max, int min);

  /// No description provided for @compHits.
  ///
  /// In es, this message translates to:
  /// **'{count} golpes'**
  String compHits(int count);

  /// No description provided for @compHitsVariable.
  ///
  /// In es, this message translates to:
  /// **'2–5 golpes (35/35/15/15 %)'**
  String get compHitsVariable;

  /// No description provided for @compRolls.
  ///
  /// In es, this message translates to:
  /// **'Tiradas'**
  String get compRolls;

  /// No description provided for @compNotConsidered.
  ///
  /// In es, this message translates to:
  /// **'No se tiene en cuenta: {what}.'**
  String compNotConsidered(String what);

  /// No description provided for @compDamageLimits.
  ///
  /// In es, this message translates to:
  /// **'Mecánicas de Pokémon Showdown (mod Champions). El KO no cuenta curaciones, Banda Focus ni daño residual.'**
  String get compDamageLimits;

  /// No description provided for @compUseInDamage.
  ///
  /// In es, this message translates to:
  /// **'Usar en la calculadora de daño'**
  String get compUseInDamage;

  /// No description provided for @compCalcDamage.
  ///
  /// In es, this message translates to:
  /// **'Calcular daño'**
  String get compCalcDamage;

  /// No description provided for @compImport.
  ///
  /// In es, this message translates to:
  /// **'Importar'**
  String get compImport;

  /// No description provided for @compImportJson.
  ///
  /// In es, this message translates to:
  /// **'Importar un .json'**
  String get compImportJson;

  /// No description provided for @compExportJson.
  ///
  /// In es, this message translates to:
  /// **'Exportar .json'**
  String get compExportJson;

  /// No description provided for @compNewTeam.
  ///
  /// In es, this message translates to:
  /// **'Nuevo equipo'**
  String get compNewTeam;

  /// No description provided for @compTeamsWhere.
  ///
  /// In es, this message translates to:
  /// **'Se guardan en tu Arca, en {dir}/ (con la copia de seguridad del resto). Nunca se envían a ningún sitio.'**
  String compTeamsWhere(String dir);

  /// No description provided for @compNoTeams.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay equipos.'**
  String get compNoTeams;

  /// No description provided for @compMembersNotAllowed.
  ///
  /// In es, this message translates to:
  /// **'{count} ya no se permiten en la regulación vigente'**
  String compMembersNotAllowed(int count);

  /// No description provided for @compMemberNotAllowed.
  ///
  /// In es, this message translates to:
  /// **'No permitido en la regulación {code}'**
  String compMemberNotAllowed(String code);

  /// No description provided for @compCopyOf.
  ///
  /// In es, this message translates to:
  /// **'{name} (copia)'**
  String compCopyOf(String name);

  /// No description provided for @compDeleteTeam.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar «{name}»?'**
  String compDeleteTeam(String name);

  /// No description provided for @compRename.
  ///
  /// In es, this message translates to:
  /// **'Renombrar'**
  String get compRename;

  /// No description provided for @compDuplicate.
  ///
  /// In es, this message translates to:
  /// **'Duplicar'**
  String get compDuplicate;

  /// No description provided for @compTeamUnreadable.
  ///
  /// In es, this message translates to:
  /// **'No se puede leer: no se toca.'**
  String get compTeamUnreadable;

  /// No description provided for @compTeamsNoFolder.
  ///
  /// In es, this message translates to:
  /// **'Los equipos se guardan en la carpeta del Arca y todavía no hay ninguna elegida. Elígela en Ajustes.'**
  String get compTeamsNoFolder;

  /// No description provided for @compChooseFolder.
  ///
  /// In es, this message translates to:
  /// **'Elegir carpeta'**
  String get compChooseFolder;

  /// No description provided for @compTeamName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del equipo'**
  String get compTeamName;

  /// No description provided for @compTeamSaved.
  ///
  /// In es, this message translates to:
  /// **'Equipo guardado.'**
  String get compTeamSaved;

  /// No description provided for @compTeamSaveFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar:'**
  String get compTeamSaveFailed;

  /// No description provided for @compUnsavedTeam.
  ///
  /// In es, this message translates to:
  /// **'Hay cambios sin guardar.'**
  String get compUnsavedTeam;

  /// No description provided for @compDiscard.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get compDiscard;

  /// No description provided for @compSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get compSave;

  /// No description provided for @compRemoveMember.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get compRemoveMember;

  /// No description provided for @compNewMember.
  ///
  /// In es, this message translates to:
  /// **'Nuevo'**
  String get compNewMember;

  /// No description provided for @compAddMember.
  ///
  /// In es, this message translates to:
  /// **'Añadir Pokémon'**
  String get compAddMember;

  /// No description provided for @rtEntryTitle.
  ///
  /// In es, this message translates to:
  /// **'Mi seguimiento'**
  String get rtEntryTitle;

  /// No description provided for @rtEntrySub.
  ///
  /// In es, this message translates to:
  /// **'Sigue las cintas de tus propios Pokémon, aunque cambien de partida.'**
  String get rtEntrySub;

  /// No description provided for @rtTitle.
  ///
  /// In es, this message translates to:
  /// **'Mi seguimiento de cintas'**
  String get rtTitle;

  /// No description provided for @rtEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no sigues ningún Pokémon. Añade uno de tus saves y verás qué cinta le toca y dónde conseguirla.'**
  String get rtEmpty;

  /// No description provided for @rtAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir de mis saves'**
  String get rtAdd;

  /// No description provided for @rtPickTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige un Pokémon de tus saves'**
  String get rtPickTitle;

  /// No description provided for @rtPickSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre, apodo o entrenador'**
  String get rtPickSearch;

  /// No description provided for @rtPickNone.
  ///
  /// In es, this message translates to:
  /// **'No hay Pokémon con guía de cintas que puedas añadir.'**
  String get rtPickNone;

  /// No description provided for @rtTrack.
  ///
  /// In es, this message translates to:
  /// **'Seguir'**
  String get rtTrack;

  /// No description provided for @rtTrackIts.
  ///
  /// In es, this message translates to:
  /// **'Seguir sus cintas'**
  String get rtTrackIts;

  /// No description provided for @rtTracking.
  ///
  /// In es, this message translates to:
  /// **'Siguiendo'**
  String get rtTracking;

  /// No description provided for @rtStop.
  ///
  /// In es, this message translates to:
  /// **'Dejar de seguir'**
  String get rtStop;

  /// No description provided for @rtStopped.
  ///
  /// In es, this message translates to:
  /// **'Ya no sigues este Pokémon.'**
  String get rtStopped;

  /// No description provided for @rtAdded.
  ///
  /// In es, this message translates to:
  /// **'Ahora sigues este Pokémon.'**
  String get rtAdded;

  /// No description provided for @rtSaveFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el seguimiento:'**
  String get rtSaveFailed;

  /// No description provided for @rtNoFolder.
  ///
  /// In es, this message translates to:
  /// **'El seguimiento se guarda en la carpeta del Arca y aún no hay ninguna elegida. Elígela en Ajustes.'**
  String get rtNoFolder;

  /// No description provided for @rtWhere.
  ///
  /// In es, this message translates to:
  /// **'Se guarda en {path}'**
  String rtWhere(String path);

  /// No description provided for @rtNow.
  ///
  /// In es, this message translates to:
  /// **'{game} · {place}'**
  String rtNow(String game, String place);

  /// No description provided for @rtProgress.
  ///
  /// In es, this message translates to:
  /// **'{have} de {possible} cintas posibles · {percent} %'**
  String rtProgress(int have, int possible, int percent);

  /// No description provided for @rtNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente: {ribbon}'**
  String rtNext(String ribbon);

  /// No description provided for @rtNextAt.
  ///
  /// In es, this message translates to:
  /// **'en {game}'**
  String rtNextAt(String game);

  /// No description provided for @rtDone.
  ///
  /// In es, this message translates to:
  /// **'Ya tiene todas las cintas que aún puede ganar.'**
  String get rtDone;

  /// No description provided for @rtNotFound.
  ///
  /// In es, this message translates to:
  /// **'No encontrado en tus saves'**
  String get rtNotFound;

  /// No description provided for @rtNotFoundHint.
  ///
  /// In es, this message translates to:
  /// **'Sigue en tu lista; reaparecerá cuando vuelva a estar en alguno de tus saves.'**
  String get rtNotFoundHint;

  /// No description provided for @rtTabGrid.
  ///
  /// In es, this message translates to:
  /// **'Cuadrícula'**
  String get rtTabGrid;

  /// No description provided for @rtTabRoute.
  ///
  /// In es, this message translates to:
  /// **'Ruta'**
  String get rtTabRoute;

  /// No description provided for @rtGen.
  ///
  /// In es, this message translates to:
  /// **'Generación {n}'**
  String rtGen(int n);

  /// No description provided for @rtHas.
  ///
  /// In es, this message translates to:
  /// **'Tiene'**
  String get rtHas;

  /// No description provided for @rtMissing.
  ///
  /// In es, this message translates to:
  /// **'Le falta'**
  String get rtMissing;

  /// No description provided for @rtImpossible.
  ///
  /// In es, this message translates to:
  /// **'Imposible'**
  String get rtImpossible;

  /// No description provided for @rtLegend.
  ///
  /// In es, this message translates to:
  /// **'{have} tiene · {missing} faltan · {impossible} imposibles'**
  String rtLegend(int have, int missing, int impossible);

  /// No description provided for @rtReasonEvent.
  ///
  /// In es, this message translates to:
  /// **'Solo en eventos o repartos.'**
  String get rtReasonEvent;

  /// No description provided for @rtReasonClosed.
  ///
  /// In es, this message translates to:
  /// **'Dependía de un servicio en línea ya cerrado.'**
  String get rtReasonClosed;

  /// No description provided for @rtReasonUnreachable.
  ///
  /// In es, this message translates to:
  /// **'Solo en {games}, adonde ya no puede ir.'**
  String rtReasonUnreachable(String games);

  /// No description provided for @rtHere.
  ///
  /// In es, this message translates to:
  /// **'Está aquí'**
  String get rtHere;

  /// No description provided for @rtPassed.
  ///
  /// In es, this message translates to:
  /// **'Ya pasó'**
  String get rtPassed;

  /// No description provided for @rtEarnedHere.
  ///
  /// In es, this message translates to:
  /// **'{have} de {possible} cintas aquí'**
  String rtEarnedHere(int have, int possible);

  /// No description provided for @rtThen.
  ///
  /// In es, this message translates to:
  /// **'Para seguir: {link}'**
  String rtThen(String link);

  /// No description provided for @rtLinkPalPark.
  ///
  /// In es, this message translates to:
  /// **'Parque Compi (solo ida)'**
  String get rtLinkPalPark;

  /// No description provided for @rtLinkPokeTransfer.
  ///
  /// In es, this message translates to:
  /// **'Pokétransfer (solo ida)'**
  String get rtLinkPokeTransfer;

  /// No description provided for @rtLinkBank.
  ///
  /// In es, this message translates to:
  /// **'Poké Transporter y Banco (solo ida)'**
  String get rtLinkBank;

  /// No description provided for @rtLinkBankToHome.
  ///
  /// In es, this message translates to:
  /// **'Del Banco a HOME (solo ida)'**
  String get rtLinkBankToHome;

  /// No description provided for @rtLinkVc.
  ///
  /// In es, this message translates to:
  /// **'Poké Transporter desde Consola Virtual (solo ida)'**
  String get rtLinkVc;

  /// No description provided for @rtLinkOneWayHome.
  ///
  /// In es, this message translates to:
  /// **'Pokémon HOME (solo ida)'**
  String get rtLinkOneWayHome;

  /// No description provided for @rtLinkHome.
  ///
  /// In es, this message translates to:
  /// **'Pokémon HOME (ida y vuelta)'**
  String get rtLinkHome;

  /// No description provided for @rtLinkTrade.
  ///
  /// In es, this message translates to:
  /// **'Intercambio (ida y vuelta)'**
  String get rtLinkTrade;

  /// No description provided for @compCoverageTitle.
  ///
  /// In es, this message translates to:
  /// **'Cobertura y debilidades'**
  String get compCoverageTitle;

  /// No description provided for @compCoverageEmpty.
  ///
  /// In es, this message translates to:
  /// **'Añade Pokémon al equipo para ver su cobertura.'**
  String get compCoverageEmpty;

  /// No description provided for @compCoverageDefense.
  ///
  /// In es, this message translates to:
  /// **'Defensa por tipo'**
  String get compCoverageDefense;

  /// No description provided for @compCoverageDefenseHelp.
  ///
  /// In es, this message translates to:
  /// **'Daño que recibe cada miembro de cada tipo (regulación {reg}); con las habilidades que lo cambian.'**
  String compCoverageDefenseHelp(String reg);

  /// No description provided for @compCoverageWeak.
  ///
  /// In es, this message translates to:
  /// **'Déb.'**
  String get compCoverageWeak;

  /// No description provided for @compCoverageResist.
  ///
  /// In es, this message translates to:
  /// **'Res.'**
  String get compCoverageResist;

  /// No description provided for @compCoverageAbilityNote.
  ///
  /// In es, this message translates to:
  /// **'* cambiado por la habilidad (o el objeto): mantén pulsado para verlo.'**
  String get compCoverageAbilityNote;

  /// No description provided for @compCoverageOffense.
  ///
  /// In es, this message translates to:
  /// **'Cobertura ofensiva'**
  String get compCoverageOffense;

  /// No description provided for @compCoverageOffenseHelp.
  ///
  /// In es, this message translates to:
  /// **'Tipos que los movimientos de ataque del equipo golpean supereficaz (contra un solo tipo).'**
  String get compCoverageOffenseHelp;

  /// No description provided for @compCoverageNoMoves.
  ///
  /// In es, this message translates to:
  /// **'Los miembros aún no tienen movimientos.'**
  String get compCoverageNoMoves;

  /// No description provided for @compCoverageAll.
  ///
  /// In es, this message translates to:
  /// **'El equipo golpea supereficaz a los 18 tipos.'**
  String get compCoverageAll;

  /// No description provided for @compCoverageMissing.
  ///
  /// In es, this message translates to:
  /// **'Sin movimientos supereficaces contra {n} tipos:'**
  String compCoverageMissing(int n);

  /// No description provided for @compSpeedTitle.
  ///
  /// In es, this message translates to:
  /// **'Orden de velocidad'**
  String get compSpeedTitle;

  /// No description provided for @compSpeedDesc.
  ///
  /// In es, this message translates to:
  /// **'Quién se mueve antes a nivel 50: mínima, neutra y máxima, con Pañuelo Elegido, Viento Afín, Espacio Raro y parálisis.'**
  String get compSpeedDesc;

  /// No description provided for @compSpeedHelp.
  ///
  /// In es, this message translates to:
  /// **'Nivel 50, regulación vigente. Mín: 0 puntos y naturaleza que baja la Velocidad. Neutra: 32 puntos y naturaleza neutra. Máx: 32 puntos y naturaleza que la sube.'**
  String get compSpeedHelp;

  /// No description provided for @compSpeedTrickRoom.
  ///
  /// In es, this message translates to:
  /// **'Espacio Raro'**
  String get compSpeedTrickRoom;

  /// No description provided for @compSpeedScarf.
  ///
  /// In es, this message translates to:
  /// **'Pañuelo Elegido ×1,5'**
  String get compSpeedScarf;

  /// No description provided for @compSpeedTailwind.
  ///
  /// In es, this message translates to:
  /// **'Viento Afín ×2'**
  String get compSpeedTailwind;

  /// No description provided for @compSpeedParalysis.
  ///
  /// In es, this message translates to:
  /// **'Parálisis ×½'**
  String get compSpeedParalysis;

  /// No description provided for @compSpeedTogglesNote.
  ///
  /// In es, this message translates to:
  /// **'Pañuelo, Viento Afín y parálisis se aplican al Pokémon elegido; Espacio Raro invierte el orden.'**
  String get compSpeedTogglesNote;

  /// No description provided for @compSpeedPick.
  ///
  /// In es, this message translates to:
  /// **'Compara un Pokémon'**
  String get compSpeedPick;

  /// No description provided for @compSpeedFromTeam.
  ///
  /// In es, this message translates to:
  /// **'De mis equipos'**
  String get compSpeedFromTeam;

  /// No description provided for @compSpeedClear.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get compSpeedClear;

  /// No description provided for @compSpeedCompareWith.
  ///
  /// In es, this message translates to:
  /// **'Compararlo con la velocidad…'**
  String get compSpeedCompareWith;

  /// No description provided for @compSpeedMin.
  ///
  /// In es, this message translates to:
  /// **'Mín'**
  String get compSpeedMin;

  /// No description provided for @compSpeedNeutral.
  ///
  /// In es, this message translates to:
  /// **'Neutra'**
  String get compSpeedNeutral;

  /// No description provided for @compSpeedMax.
  ///
  /// In es, this message translates to:
  /// **'Máx'**
  String get compSpeedMax;

  /// No description provided for @compSpeedSelMax.
  ///
  /// In es, this message translates to:
  /// **'Máx: 32 puntos y naturaleza +Vel'**
  String get compSpeedSelMax;

  /// No description provided for @compSpeedSelTeam.
  ///
  /// In es, this message translates to:
  /// **'Velocidad real del miembro del equipo'**
  String get compSpeedSelTeam;

  /// No description provided for @compSpeedBefore.
  ///
  /// In es, this message translates to:
  /// **'Se mueven antes que tú ({n})'**
  String compSpeedBefore(int n);

  /// No description provided for @compSpeedTie.
  ///
  /// In es, this message translates to:
  /// **'Empatan contigo ({n})'**
  String compSpeedTie(int n);

  /// No description provided for @compSpeedAfter.
  ///
  /// In es, this message translates to:
  /// **'Te mueves antes que ellos ({n})'**
  String compSpeedAfter(int n);

  /// No description provided for @compSpeedListTitle.
  ///
  /// In es, this message translates to:
  /// **'De más rápido a más lento ({n})'**
  String compSpeedListTitle(int n);

  /// No description provided for @compSpeedListTitleTr.
  ///
  /// In es, this message translates to:
  /// **'Con Espacio Raro: de más lento a más rápido ({n})'**
  String compSpeedListTitleTr(int n);

  /// No description provided for @eventMarkTooltip.
  ///
  /// In es, this message translates to:
  /// **'Evento: {name}'**
  String eventMarkTooltip(String name);

  /// No description provided for @gsTitle.
  ///
  /// In es, this message translates to:
  /// **'Buscar en todas mis partidas'**
  String get gsTitle;

  /// No description provided for @gsSpeciesHint.
  ///
  /// In es, this message translates to:
  /// **'Especie o número'**
  String get gsSpeciesHint;

  /// No description provided for @gsForm.
  ///
  /// In es, this message translates to:
  /// **'Forma'**
  String get gsForm;

  /// No description provided for @gsAnyForm.
  ///
  /// In es, this message translates to:
  /// **'Cualquier forma'**
  String get gsAnyForm;

  /// No description provided for @gsEvent.
  ///
  /// In es, this message translates to:
  /// **'Evento'**
  String get gsEvent;

  /// No description provided for @gsShadow.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get gsShadow;

  /// No description provided for @gsLevelMin.
  ///
  /// In es, this message translates to:
  /// **'Nivel desde'**
  String get gsLevelMin;

  /// No description provided for @gsLevelMax.
  ///
  /// In es, this message translates to:
  /// **'Nivel hasta'**
  String get gsLevelMax;

  /// No description provided for @gsAnyItem.
  ///
  /// In es, this message translates to:
  /// **'Cualquier objeto'**
  String get gsAnyItem;

  /// No description provided for @gsRibbon.
  ///
  /// In es, this message translates to:
  /// **'Cinta'**
  String get gsRibbon;

  /// No description provided for @gsAnyRibbon.
  ///
  /// In es, this message translates to:
  /// **'Cualquier cinta'**
  String get gsAnyRibbon;

  /// No description provided for @gsResults.
  ///
  /// In es, this message translates to:
  /// **'{count} Pokémon'**
  String gsResults(int count);

  /// No description provided for @gsAllCount.
  ///
  /// In es, this message translates to:
  /// **'{count} Pokémon en tus partidas'**
  String gsAllCount(int count);

  /// No description provided for @gsMore.
  ///
  /// In es, this message translates to:
  /// **'+{count} más: afina la búsqueda'**
  String gsMore(int count);

  /// No description provided for @gsNoSaves.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay partidas en el Arca.'**
  String get gsNoSaves;

  /// No description provided for @dexCombinedTitle.
  ///
  /// In es, this message translates to:
  /// **'Todas mis partidas'**
  String get dexCombinedTitle;

  /// No description provided for @dexCombinedBody.
  ///
  /// In es, this message translates to:
  /// **'Suma la copia más reciente de cada una de tus {count} partidas.'**
  String dexCombinedBody(int count);

  /// No description provided for @dexCombinedSpecies.
  ///
  /// In es, this message translates to:
  /// **'Especies'**
  String get dexCombinedSpecies;

  /// No description provided for @dexCombinedForms.
  ///
  /// In es, this message translates to:
  /// **'Formas'**
  String get dexCombinedForms;

  /// No description provided for @dexCombinedShowMissing.
  ///
  /// In es, this message translates to:
  /// **'Ver las que faltan'**
  String get dexCombinedShowMissing;

  /// No description provided for @eventMatchesCard.
  ///
  /// In es, this message translates to:
  /// **'Coincide con la carta oficial: {name}'**
  String eventMatchesCard(String name);

  /// No description provided for @eventOpenExplorer.
  ///
  /// In es, this message translates to:
  /// **'Abrir el explorador de eventos'**
  String get eventOpenExplorer;

  /// No description provided for @stBst.
  ///
  /// In es, this message translates to:
  /// **'Total de base: {n}'**
  String stBst(String n);

  /// No description provided for @stSpeedPct.
  ///
  /// In es, this message translates to:
  /// **'Más rápido que el {p} % de la regulación'**
  String stSpeedPct(String p);

  /// No description provided for @stCounter.
  ///
  /// In es, this message translates to:
  /// **'{used} / {max} · quedan {left}'**
  String stCounter(String used, String max, String left);

  /// No description provided for @stPresetFast.
  ///
  /// In es, this message translates to:
  /// **'Atacante rápido'**
  String get stPresetFast;

  /// No description provided for @stPresetTank.
  ///
  /// In es, this message translates to:
  /// **'Tanque'**
  String get stPresetTank;

  /// No description provided for @stPresetBalanced.
  ///
  /// In es, this message translates to:
  /// **'Equilibrado'**
  String get stPresetBalanced;

  /// No description provided for @stPresetReset.
  ///
  /// In es, this message translates to:
  /// **'Reiniciar'**
  String get stPresetReset;

  /// No description provided for @stNatureHint.
  ///
  /// In es, this message translates to:
  /// **'Toca una estadística para ↑ (verde) y otra para ↓ (rojo). Los PS no cambian.'**
  String get stNatureHint;

  /// No description provided for @stNatureClassic.
  ///
  /// In es, this message translates to:
  /// **'Naturaleza (lista clásica)'**
  String get stNatureClassic;

  /// No description provided for @stBarsLegend.
  ///
  /// In es, this message translates to:
  /// **'Claro: base · Color: final a nivel 50'**
  String get stBarsLegend;

  /// No description provided for @stModifiers.
  ///
  /// In es, this message translates to:
  /// **'Modificadores'**
  String get stModifiers;

  /// No description provided for @stScarf.
  ///
  /// In es, this message translates to:
  /// **'Pañuelo Elegido'**
  String get stScarf;

  /// No description provided for @stVest.
  ///
  /// In es, this message translates to:
  /// **'Chaleco Asalto'**
  String get stVest;

  /// No description provided for @stEviolite.
  ///
  /// In es, this message translates to:
  /// **'Mineral Evolutivo'**
  String get stEviolite;

  /// No description provided for @stStages.
  ///
  /// In es, this message translates to:
  /// **'Cambios de estadística'**
  String get stStages;

  /// No description provided for @stTargets.
  ///
  /// In es, this message translates to:
  /// **'Objetivos'**
  String get stTargets;

  /// No description provided for @stTargetsHelp.
  ///
  /// In es, this message translates to:
  /// **'Combínalos: se busca el reparto con menos puntos que los cumple todos.'**
  String get stTargetsHelp;

  /// No description provided for @stAddTarget.
  ///
  /// In es, this message translates to:
  /// **'Añadir objetivo'**
  String get stAddTarget;

  /// No description provided for @stOutspeed.
  ///
  /// In es, this message translates to:
  /// **'Superar en velocidad'**
  String get stOutspeed;

  /// No description provided for @stSurvive.
  ///
  /// In es, this message translates to:
  /// **'Aguantar un ataque'**
  String get stSurvive;

  /// No description provided for @stKo.
  ///
  /// In es, this message translates to:
  /// **'Debilitar a un rival'**
  String get stKo;

  /// No description provided for @stRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get stRemove;

  /// No description provided for @stRival.
  ///
  /// In es, this message translates to:
  /// **'Rival'**
  String get stRival;

  /// No description provided for @stAttacker.
  ///
  /// In es, this message translates to:
  /// **'Atacante'**
  String get stAttacker;

  /// No description provided for @stSpreadLabel.
  ///
  /// In es, this message translates to:
  /// **'Reparto'**
  String get stSpreadLabel;

  /// No description provided for @stSpreadMax.
  ///
  /// In es, this message translates to:
  /// **'Máximo (32 + naturaleza)'**
  String get stSpreadMax;

  /// No description provided for @stSpreadNeutral.
  ///
  /// In es, this message translates to:
  /// **'Neutro (32)'**
  String get stSpreadNeutral;

  /// No description provided for @stSpreadNone.
  ///
  /// In es, this message translates to:
  /// **'Sin puntos'**
  String get stSpreadNone;

  /// No description provided for @stSpreadBuild.
  ///
  /// In es, this message translates to:
  /// **'Set del equipo'**
  String get stSpreadBuild;

  /// No description provided for @stRefLabel.
  ///
  /// In es, this message translates to:
  /// **'Velocidad del rival'**
  String get stRefLabel;

  /// No description provided for @stRefMin.
  ///
  /// In es, this message translates to:
  /// **'Mínima'**
  String get stRefMin;

  /// No description provided for @stRefNeutral0.
  ///
  /// In es, this message translates to:
  /// **'Neutra, 0 puntos'**
  String get stRefNeutral0;

  /// No description provided for @stRefNeutral32.
  ///
  /// In es, this message translates to:
  /// **'Neutra, 32 puntos'**
  String get stRefNeutral32;

  /// No description provided for @stRefMax.
  ///
  /// In es, this message translates to:
  /// **'Máxima (32 + naturaleza)'**
  String get stRefMax;

  /// No description provided for @stRefExact.
  ///
  /// In es, this message translates to:
  /// **'Número exacto'**
  String get stRefExact;

  /// No description provided for @stRefBuild.
  ///
  /// In es, this message translates to:
  /// **'La del miembro del equipo'**
  String get stRefBuild;

  /// No description provided for @stExactSpeed.
  ///
  /// In es, this message translates to:
  /// **'Velocidad exacta'**
  String get stExactSpeed;

  /// No description provided for @stMyScarf.
  ///
  /// In es, this message translates to:
  /// **'Mi Pañuelo'**
  String get stMyScarf;

  /// No description provided for @stMyTailwind.
  ///
  /// In es, this message translates to:
  /// **'Mi Viento Afín'**
  String get stMyTailwind;

  /// No description provided for @stRivalScarf.
  ///
  /// In es, this message translates to:
  /// **'Su Pañuelo'**
  String get stRivalScarf;

  /// No description provided for @stRivalTailwind.
  ///
  /// In es, this message translates to:
  /// **'Su Viento Afín'**
  String get stRivalTailwind;

  /// No description provided for @stTrickRoom.
  ///
  /// In es, this message translates to:
  /// **'Espacio Raro (ser más lento)'**
  String get stTrickRoom;

  /// No description provided for @stIntimidate.
  ///
  /// In es, this message translates to:
  /// **'Intimidación'**
  String get stIntimidate;

  /// No description provided for @stReq.
  ///
  /// In es, this message translates to:
  /// **'Requisito'**
  String get stReq;

  /// No description provided for @stAlways.
  ///
  /// In es, this message translates to:
  /// **'Siempre (16/16)'**
  String get stAlways;

  /// No description provided for @stFifteen.
  ///
  /// In es, this message translates to:
  /// **'15 de 16'**
  String get stFifteen;

  /// No description provided for @stOhko.
  ///
  /// In es, this message translates to:
  /// **'KO de un golpe'**
  String get stOhko;

  /// No description provided for @stTwoHit.
  ///
  /// In es, this message translates to:
  /// **'KO en 2 golpes'**
  String get stTwoHit;

  /// No description provided for @stPickFromTeams.
  ///
  /// In es, this message translates to:
  /// **'Elegir de Mis equipos'**
  String get stPickFromTeams;

  /// No description provided for @stOutspeedOk.
  ///
  /// In es, this message translates to:
  /// **'{n} puntos de Velocidad ({mine} frente a {rival})'**
  String stOutspeedOk(String n, String mine, String rival);

  /// No description provided for @stTrickOk.
  ///
  /// In es, this message translates to:
  /// **'Más lento: {mine} frente a {rival} (hasta {n} puntos de Velocidad)'**
  String stTrickOk(String mine, String rival, String n);

  /// No description provided for @stOutspeedNo.
  ///
  /// In es, this message translates to:
  /// **'No alcanza: con 32 puntos llegas a {mine} y el rival tiene {rival}'**
  String stOutspeedNo(String mine, String rival);

  /// No description provided for @stTrickNo.
  ///
  /// In es, this message translates to:
  /// **'No eres más lento: con 0 puntos tienes {mine} frente a {rival}'**
  String stTrickNo(String mine, String rival);

  /// No description provided for @stSuggest.
  ///
  /// In es, this message translates to:
  /// **'Prueba con {opts}'**
  String stSuggest(String opts);

  /// No description provided for @stFixNature.
  ///
  /// In es, this message translates to:
  /// **'naturaleza + Vel'**
  String get stFixNature;

  /// No description provided for @stFixPoints.
  ///
  /// In es, this message translates to:
  /// **'{opts} ({n} puntos)'**
  String stFixPoints(String opts, String n);

  /// No description provided for @stSurviveOk.
  ///
  /// In es, this message translates to:
  /// **'{hp} PS + {def} {stat} ({total} puntos)'**
  String stSurviveOk(String hp, String def, String stat, String total);

  /// No description provided for @stSurviveNo.
  ///
  /// In es, this message translates to:
  /// **'No alcanza: con 32 PS y 32 {stat} recibes {min}–{max} %'**
  String stSurviveNo(String stat, String min, String max);

  /// No description provided for @stKoOk.
  ///
  /// In es, this message translates to:
  /// **'{n} puntos de {stat}'**
  String stKoOk(String n, String stat);

  /// No description provided for @stKoNo.
  ///
  /// In es, this message translates to:
  /// **'No alcanza: con 32 puntos hace {min}–{max} %'**
  String stKoNo(String min, String max);

  /// No description provided for @stNoMove.
  ///
  /// In es, this message translates to:
  /// **'Elige un movimiento que haga daño.'**
  String get stNoMove;

  /// No description provided for @stAllMet.
  ///
  /// In es, this message translates to:
  /// **'Todo se cumple con {total} puntos (quedan {left}).'**
  String stAllMet(String total, String left);

  /// No description provided for @stFail.
  ///
  /// In es, this message translates to:
  /// **'Ningún reparto cumple todo con {max} puntos.'**
  String stFail(String max);

  /// No description provided for @stImpossible.
  ///
  /// In es, this message translates to:
  /// **'No se puede cumplir ni con 32 puntos: {names}'**
  String stImpossible(String names);

  /// No description provided for @stConflict.
  ///
  /// In es, this message translates to:
  /// **'Juntos necesitan más de {max} puntos. Sin uno de estos sí caben: {names}'**
  String stConflict(String max, String names);

  /// No description provided for @stApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar reparto'**
  String get stApply;

  /// No description provided for @stSaveTeam.
  ///
  /// In es, this message translates to:
  /// **'Guardar en Mis equipos'**
  String get stSaveTeam;

  /// No description provided for @stCompare.
  ///
  /// In es, this message translates to:
  /// **'Comparar A/B'**
  String get stCompare;

  /// No description provided for @stCopyShowdown.
  ///
  /// In es, this message translates to:
  /// **'Copiar formato Showdown'**
  String get stCopyShowdown;

  /// No description provided for @stAddToTeam.
  ///
  /// In es, this message translates to:
  /// **'Añadir a {team}'**
  String stAddToTeam(String team);

  /// No description provided for @stUpdateIn.
  ///
  /// In es, this message translates to:
  /// **'Actualizar a {name} en {team}'**
  String stUpdateIn(String name, String team);

  /// No description provided for @stTeamFull.
  ///
  /// In es, this message translates to:
  /// **'{team} (completo)'**
  String stTeamFull(String team);

  /// No description provided for @stSavedIn.
  ///
  /// In es, this message translates to:
  /// **'Guardado en {team}'**
  String stSavedIn(String team);

  /// No description provided for @stNoTeamFolder.
  ///
  /// In es, this message translates to:
  /// **'Elige primero la carpeta del Arca para guardar equipos.'**
  String get stNoTeamFolder;

  /// No description provided for @stCompareA.
  ///
  /// In es, this message translates to:
  /// **'A (fijado)'**
  String get stCompareA;

  /// No description provided for @stCompareB.
  ///
  /// In es, this message translates to:
  /// **'B (ahora)'**
  String get stCompareB;

  /// No description provided for @stCompareHint.
  ///
  /// In es, this message translates to:
  /// **'Fija el reparto actual como A, cambia puntos o naturaleza y compáralos.'**
  String get stCompareHint;

  /// No description provided for @stPin.
  ///
  /// In es, this message translates to:
  /// **'Fijar como A'**
  String get stPin;

  /// No description provided for @stClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get stClose;

  /// No description provided for @originSymbolPentagon.
  ///
  /// In es, this message translates to:
  /// **'Pentágono'**
  String get originSymbolPentagon;

  /// No description provided for @originSymbolAlola.
  ///
  /// In es, this message translates to:
  /// **'Símbolo de Alola'**
  String get originSymbolAlola;

  /// No description provided for @originSymbolGameBoy.
  ///
  /// In es, this message translates to:
  /// **'Símbolo de Game Boy'**
  String get originSymbolGameBoy;

  /// No description provided for @originSymbolGo.
  ///
  /// In es, this message translates to:
  /// **'Símbolo GO'**
  String get originSymbolGo;

  /// No description provided for @originSymbolLetsGo.
  ///
  /// In es, this message translates to:
  /// **'Símbolo de Let\'s Go'**
  String get originSymbolLetsGo;

  /// No description provided for @originSymbolGalar.
  ///
  /// In es, this message translates to:
  /// **'Símbolo de Galar'**
  String get originSymbolGalar;

  /// No description provided for @originSymbolSinnoh.
  ///
  /// In es, this message translates to:
  /// **'Símbolo de Sinnoh'**
  String get originSymbolSinnoh;

  /// No description provided for @originSymbolHisui.
  ///
  /// In es, this message translates to:
  /// **'Símbolo de Hisui'**
  String get originSymbolHisui;

  /// No description provided for @originSymbolPaldea.
  ///
  /// In es, this message translates to:
  /// **'Símbolo de Paldea'**
  String get originSymbolPaldea;

  /// No description provided for @originSymbolLuminalia.
  ///
  /// In es, this message translates to:
  /// **'Símbolo de Luminalia'**
  String get originSymbolLuminalia;

  /// No description provided for @originTipPentagon.
  ///
  /// In es, this message translates to:
  /// **'Pentágono: el Pokémon se capturó o crió en Pokémon X/Y o Rubí Omega/Zafiro Alfa (6.ª generación).'**
  String get originTipPentagon;

  /// No description provided for @originTipAlola.
  ///
  /// In es, this message translates to:
  /// **'Símbolo de Alola: origen en Sol/Luna o Ultrasol/Ultraluna.'**
  String get originTipAlola;

  /// No description provided for @originTipGameBoy.
  ///
  /// In es, this message translates to:
  /// **'Símbolo de Game Boy: viene de un juego de Game Boy de la Consola Virtual (Rojo, Verde, Azul, Amarillo, Oro, Plata o Cristal) y se transfirió a un juego posterior.'**
  String get originTipGameBoy;

  /// No description provided for @originTipGo.
  ///
  /// In es, this message translates to:
  /// **'Símbolo GO: el Pokémon se capturó en Pokémon GO.'**
  String get originTipGo;

  /// No description provided for @originTipLetsGo.
  ///
  /// In es, this message translates to:
  /// **'Símbolo de Let\'s Go: origen en Let\'s Go, Pikachu! / Eevee!. Solo se ve tras transferirlo a otro juego, no dentro del propio Let\'s Go.'**
  String get originTipLetsGo;

  /// No description provided for @originTipGalar.
  ///
  /// In es, this message translates to:
  /// **'Símbolo de Galar: origen en Espada/Escudo. En Espada/Escudo también se ve en Pokémon de Sinnoh, Hisui o Paldea mientras están ahí.'**
  String get originTipGalar;

  /// No description provided for @originTipSinnoh.
  ///
  /// In es, this message translates to:
  /// **'Símbolo de Sinnoh: origen en Diamante Brillante / Perla Reluciente.'**
  String get originTipSinnoh;

  /// No description provided for @originTipHisui.
  ///
  /// In es, this message translates to:
  /// **'Símbolo de Hisui: origen en Leyendas Pokémon: Arceus.'**
  String get originTipHisui;

  /// No description provided for @originTipPaldea.
  ///
  /// In es, this message translates to:
  /// **'Símbolo de Paldea: origen en Escarlata/Púrpura.'**
  String get originTipPaldea;

  /// No description provided for @originTipLuminalia.
  ///
  /// In es, this message translates to:
  /// **'Símbolo de Luminalia: origen en Leyendas Pokémon: Z-A.'**
  String get originTipLuminalia;

  /// No description provided for @originChipText.
  ///
  /// In es, this message translates to:
  /// **'{symbol} · {game}'**
  String originChipText(String symbol, String game);

  /// No description provided for @originGameVc.
  ///
  /// In es, this message translates to:
  /// **'{game} (Consola Virtual)'**
  String originGameVc(String game);

  /// No description provided for @battleReadyChip.
  ///
  /// In es, this message translates to:
  /// **'Listo para combatir'**
  String get battleReadyChip;

  /// No description provided for @battleReadyTip.
  ///
  /// In es, this message translates to:
  /// **'Listo para combatir: este Pokémon puede usarse en combates de Espada/Escudo (estrella de ocho puntas). No es un símbolo regional.'**
  String get battleReadyTip;

  /// No description provided for @stSpEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Puntos de la estadística'**
  String get stSpEditTitle;

  /// No description provided for @stSpRange.
  ///
  /// In es, this message translates to:
  /// **'Entre 0 y {nMax}'**
  String stSpRange(int nMax);

  /// No description provided for @compTopTitle.
  ///
  /// In es, this message translates to:
  /// **'Top (meta actual)'**
  String get compTopTitle;

  /// No description provided for @compTopDesc.
  ///
  /// In es, this message translates to:
  /// **'Los 50 Pokémon más usados, los mejores equipos y los equipos ganadores de los últimos torneos de la regulación vigente.'**
  String get compTopDesc;

  /// No description provided for @topTabPokemon.
  ///
  /// In es, this message translates to:
  /// **'Pokémon'**
  String get topTabPokemon;

  /// No description provided for @topTabTeams.
  ///
  /// In es, this message translates to:
  /// **'Equipos'**
  String get topTabTeams;

  /// No description provided for @topTabWinners.
  ///
  /// In es, this message translates to:
  /// **'Ganadores'**
  String get topTabWinners;

  /// No description provided for @topNoData.
  ///
  /// In es, this message translates to:
  /// **'{reg} acaba de empezar: el uso aparece cuando se jueguen torneos. Los datos se descargan solos cuando están publicados.'**
  String topNoData(String reg);

  /// No description provided for @topNoSection.
  ///
  /// In es, this message translates to:
  /// **'Esta sección aún no tiene datos para {reg}.'**
  String topNoSection(String reg);

  /// No description provided for @topAttrUsage.
  ///
  /// In es, this message translates to:
  /// **'Datos: Smogon usage stats, {month} (VGC {reg}, jugadores de 1630+)'**
  String topAttrUsage(String month, String reg);

  /// No description provided for @topAttrTeams.
  ///
  /// In es, this message translates to:
  /// **'Datos: Limitless VGC, torneos de {reg} del {from} al {to} (mínimo {nPlayers} jugadores). Solo equipos con puesto de Top 8.'**
  String topAttrTeams(String from, int nPlayers, String reg, String to);

  /// No description provided for @topAttrEvents.
  ///
  /// In es, this message translates to:
  /// **'Datos: Limitless VGC, últimos torneos de {reg} (mínimo {nPlayers} jugadores).'**
  String topAttrEvents(int nPlayers, String reg);

  /// No description provided for @topTournament.
  ///
  /// In es, this message translates to:
  /// **'Torneo: {name}, {date}'**
  String topTournament(String date, String name);

  /// No description provided for @topPlayers.
  ///
  /// In es, this message translates to:
  /// **'{nPlayers} jugadores'**
  String topPlayers(int nPlayers);

  /// No description provided for @topPlace1.
  ///
  /// In es, this message translates to:
  /// **'1.º'**
  String get topPlace1;

  /// No description provided for @topPlace2.
  ///
  /// In es, this message translates to:
  /// **'2.º'**
  String get topPlace2;

  /// No description provided for @topPlaceTop4.
  ///
  /// In es, this message translates to:
  /// **'Top 4'**
  String get topPlaceTop4;

  /// No description provided for @topPlaceTop8.
  ///
  /// In es, this message translates to:
  /// **'Top 8'**
  String get topPlaceTop8;

  /// No description provided for @topSecAbilities.
  ///
  /// In es, this message translates to:
  /// **'Habilidades'**
  String get topSecAbilities;

  /// No description provided for @topSecItems.
  ///
  /// In es, this message translates to:
  /// **'Objetos'**
  String get topSecItems;

  /// No description provided for @topSecMoves.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get topSecMoves;

  /// No description provided for @topSecSpreads.
  ///
  /// In es, this message translates to:
  /// **'Repartos de puntos'**
  String get topSecSpreads;

  /// No description provided for @topUseDamage.
  ///
  /// In es, this message translates to:
  /// **'Usar en la calculadora de daño'**
  String get topUseDamage;

  /// No description provided for @topOpenStats.
  ///
  /// In es, this message translates to:
  /// **'Abrir en la calculadora de estadísticas'**
  String get topOpenStats;

  /// No description provided for @topCopyTeam.
  ///
  /// In es, this message translates to:
  /// **'Copiar a Mis equipos'**
  String get topCopyTeam;

  /// No description provided for @topImportTeam.
  ///
  /// In es, this message translates to:
  /// **'Importar a Mis equipos'**
  String get topImportTeam;

  /// No description provided for @topNoFolder.
  ///
  /// In es, this message translates to:
  /// **'Elige primero una carpeta del Arca para guardar equipos.'**
  String get topNoFolder;

  /// No description provided for @topSaved.
  ///
  /// In es, this message translates to:
  /// **'Guardado en Mis equipos: {name}'**
  String topSaved(String name);

  /// No description provided for @topSetNotInChampions.
  ///
  /// In es, this message translates to:
  /// **'{nSkipped} sets no existen en Champions y se omiten.'**
  String topSetNotInChampions(int nSkipped);

  /// No description provided for @topAttrUsageTournaments.
  ///
  /// In es, this message translates to:
  /// **'Uso en torneos de {reg} (Limitless VGC), {nTournaments} torneos · {nTeams} equipos · actualizado {date}'**
  String topAttrUsageTournaments(
    String reg,
    int nTournaments,
    int nTeams,
    String date,
  );

  /// No description provided for @topUsageEarlyNote.
  ///
  /// In es, this message translates to:
  /// **'Al principio de una regulación las cifras cambian rápido.'**
  String get topUsageEarlyNote;

  /// No description provided for @topSecNatures.
  ///
  /// In es, this message translates to:
  /// **'Naturalezas'**
  String get topSecNatures;

  /// No description provided for @topSourceNote.
  ///
  /// In es, this message translates to:
  /// **'Los nombres vienen de la fuente, en inglés.'**
  String get topSourceNote;

  /// No description provided for @compSpCapped.
  ///
  /// In es, this message translates to:
  /// **'Puntos limitados a 32 por estadística y 66 en total.'**
  String get compSpCapped;

  /// No description provided for @compSpLeft.
  ///
  /// In es, this message translates to:
  /// **'Quedan {n}'**
  String compSpLeft(int n);

  /// No description provided for @setsTitle.
  ///
  /// In es, this message translates to:
  /// **'Sets sugeridos'**
  String get setsTitle;

  /// No description provided for @setsLoad.
  ///
  /// In es, this message translates to:
  /// **'Cargar set sugerido'**
  String get setsLoad;

  /// No description provided for @setsApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get setsApply;

  /// No description provided for @setsUsedTournaments.
  ///
  /// In es, this message translates to:
  /// **'En el {pct}% de los equipos de torneo {reg} · Limitless VGC'**
  String setsUsedTournaments(String pct, String reg);

  /// No description provided for @setsUsedSmogon.
  ///
  /// In es, this message translates to:
  /// **'{pct}% de uso en {reg} · Smogon {month}'**
  String setsUsedSmogon(String pct, String reg, String month);

  /// No description provided for @setsShareTeams.
  ///
  /// In es, this message translates to:
  /// **'{teams} equipos · {pct}% de los que lo llevan'**
  String setsShareTeams(int teams, String pct);

  /// No description provided for @setsShareSpread.
  ///
  /// In es, this message translates to:
  /// **'{pct}% de los usos tiene este reparto'**
  String setsShareSpread(String pct);

  /// No description provided for @setsComposite.
  ///
  /// In es, this message translates to:
  /// **'Lo más común de cada campo (ninguna combinación completa se repite)'**
  String get setsComposite;

  /// No description provided for @setsNoData.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay sets sugeridos para la regulación {reg}: aparecerán en cuanto haya torneos o estadísticas de uso suficientes.'**
  String setsNoData(String reg);

  /// No description provided for @setsNoneForMon.
  ///
  /// In es, this message translates to:
  /// **'Sin sets sugeridos para este Pokémon en {reg}: muy pocos equipos lo llevan.'**
  String setsNoneForMon(String reg);

  /// No description provided for @setsApplied.
  ///
  /// In es, this message translates to:
  /// **'Set aplicado.'**
  String get setsApplied;

  /// No description provided for @setsAppliedPartial.
  ///
  /// In es, this message translates to:
  /// **'Set aplicado, pero {n} elementos no valen para este Pokémon en Champions y se omitieron.'**
  String setsAppliedPartial(int n);

  /// No description provided for @setsPointsKept.
  ///
  /// In es, this message translates to:
  /// **'Este set no trae reparto de puntos: se conservan los actuales.'**
  String get setsPointsKept;

  /// No description provided for @setsNotAllowed.
  ///
  /// In es, this message translates to:
  /// **'Este Pokémon no está permitido en la regulación vigente.'**
  String get setsNotAllowed;

  /// No description provided for @setsPoints.
  ///
  /// In es, this message translates to:
  /// **'Puntos'**
  String get setsPoints;

  /// No description provided for @setsUndo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get setsUndo;

  /// No description provided for @setsUsagePct.
  ///
  /// In es, this message translates to:
  /// **'{pct}%'**
  String setsUsagePct(String pct);

  /// No description provided for @setsMostCommon.
  ///
  /// In es, this message translates to:
  /// **'Lo más común'**
  String get setsMostCommon;

  /// No description provided for @setsRoleScarf.
  ///
  /// In es, this message translates to:
  /// **'Atacante Pañuelo Elección'**
  String get setsRoleScarf;

  /// No description provided for @setsRoleTrickRoom.
  ///
  /// In es, this message translates to:
  /// **'Activa Espacio Raro'**
  String get setsRoleTrickRoom;

  /// No description provided for @setsRoleFakeOut.
  ///
  /// In es, this message translates to:
  /// **'Apoyo Sorpresa'**
  String get setsRoleFakeOut;

  /// No description provided for @setsRoleSetup.
  ///
  /// In es, this message translates to:
  /// **'Barrido con mejoras'**
  String get setsRoleSetup;

  /// No description provided for @setsRoleGlass.
  ///
  /// In es, this message translates to:
  /// **'Cañón de cristal'**
  String get setsRoleGlass;

  /// No description provided for @setsRoleBulky.
  ///
  /// In es, this message translates to:
  /// **'Apoyo resistente'**
  String get setsRoleBulky;

  /// No description provided for @setsRoleTank.
  ///
  /// In es, this message translates to:
  /// **'Tanque / pivote'**
  String get setsRoleTank;

  /// No description provided for @setsRoleBalanced.
  ///
  /// In es, this message translates to:
  /// **'Atacante equilibrado'**
  String get setsRoleBalanced;

  /// No description provided for @compMegaAbility.
  ///
  /// In es, this message translates to:
  /// **'✦ Al megaevolucionar: {name}'**
  String compMegaAbility(String name);

  /// No description provided for @compAbilityToMega.
  ///
  /// In es, this message translates to:
  /// **'{base} → {mega} (Mega)'**
  String compAbilityToMega(String base, String mega);

  /// No description provided for @compAbilityMegaOnly.
  ///
  /// In es, this message translates to:
  /// **'{mega} (Mega)'**
  String compAbilityMegaOnly(String mega);

  /// No description provided for @navPaseo.
  ///
  /// In es, this message translates to:
  /// **'PokéWalker'**
  String get navPaseo;

  /// No description provided for @pwTitle.
  ///
  /// In es, this message translates to:
  /// **'PokéWalker'**
  String get pwTitle;

  /// No description provided for @pwSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Lleva un Pokémon de tu HeartGold o SoulSilver de paseo, como con el Pokéwalker: caminas con el teléfono y al volver todo se guarda como una copia nueva.'**
  String get pwSubtitle;

  /// No description provided for @pwNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo paseo'**
  String get pwNew;

  /// No description provided for @pwActive.
  ///
  /// In es, this message translates to:
  /// **'Paseos en curso'**
  String get pwActive;

  /// No description provided for @pwFinished.
  ///
  /// In es, this message translates to:
  /// **'Paseos entregados'**
  String get pwFinished;

  /// No description provided for @pwNoWalks.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay paseos. Empieza uno con una partida de HeartGold o SoulSilver del Arca.'**
  String get pwNoWalks;

  /// No description provided for @pwNoHgss.
  ///
  /// In es, this message translates to:
  /// **'No hay partidas de HeartGold ni SoulSilver en el Arca. Importa una para pasear.'**
  String get pwNoHgss;

  /// No description provided for @pwDesktopNote.
  ///
  /// In es, this message translates to:
  /// **'Este dispositivo no cuenta pasos. Aquí puedes ver, seguir y entregar un paseo; para caminar, empieza el paseo en tu iPhone o Android (el Arca lo sincroniza).'**
  String get pwDesktopNote;

  /// No description provided for @pwNetworkNote.
  ///
  /// In es, this message translates to:
  /// **'El Arca está en una carpeta de red y es de solo lectura: no se puede empezar ni guardar un paseo.'**
  String get pwNetworkNote;

  /// No description provided for @pwUnreadable.
  ///
  /// In es, this message translates to:
  /// **'{n} archivos de Pokewalker/ no se pudieron leer (no se tocan).'**
  String pwUnreadable(int n);

  /// No description provided for @pwSteps.
  ///
  /// In es, this message translates to:
  /// **'PASOS'**
  String get pwSteps;

  /// No description provided for @pwWatts.
  ///
  /// In es, this message translates to:
  /// **'VATIOS'**
  String get pwWatts;

  /// No description provided for @pwNextWatt.
  ///
  /// In es, this message translates to:
  /// **'Próximo vatio en {n} pasos'**
  String pwNextWatt(int n);

  /// No description provided for @pwRate.
  ///
  /// In es, this message translates to:
  /// **'20 pasos = 1 W'**
  String get pwRate;

  /// No description provided for @pwExp.
  ///
  /// In es, this message translates to:
  /// **'EXP'**
  String get pwExp;

  /// No description provided for @pwCaptures.
  ///
  /// In es, this message translates to:
  /// **'Capturas'**
  String get pwCaptures;

  /// No description provided for @pwItems.
  ///
  /// In es, this message translates to:
  /// **'Objetos'**
  String get pwItems;

  /// No description provided for @pwRadar.
  ///
  /// In es, this message translates to:
  /// **'Pokéradar · 10 W'**
  String get pwRadar;

  /// No description provided for @pwDowse.
  ///
  /// In es, this message translates to:
  /// **'Buscar objetos · 3 W'**
  String get pwDowse;

  /// No description provided for @pwNeedWatts.
  ///
  /// In es, this message translates to:
  /// **'Faltan vatios: camina un poco más.'**
  String get pwNeedWatts;

  /// No description provided for @pwCapturesFull.
  ///
  /// In es, this message translates to:
  /// **'Ya llevas 3 capturas: es el máximo por paseo.'**
  String get pwCapturesFull;

  /// No description provided for @pwItemsFull.
  ///
  /// In es, this message translates to:
  /// **'Ya llevas 3 objetos: es el máximo por paseo.'**
  String get pwItemsFull;

  /// No description provided for @pwStepsSource.
  ///
  /// In es, this message translates to:
  /// **'Los pasos vienen del podómetro del teléfono ({source}) desde que empezó el paseo.'**
  String pwStepsSource(String source);

  /// No description provided for @pwSourceHealthKit.
  ///
  /// In es, this message translates to:
  /// **'Salud en iPhone'**
  String get pwSourceHealthKit;

  /// No description provided for @pwSourceSensor.
  ///
  /// In es, this message translates to:
  /// **'contador de pasos de Android'**
  String get pwSourceSensor;

  /// No description provided for @pwSourceNone.
  ///
  /// In es, this message translates to:
  /// **'este dispositivo no cuenta pasos'**
  String get pwSourceNone;

  /// No description provided for @pwBackground.
  ///
  /// In es, this message translates to:
  /// **'La app no necesita estar abierta: al volver a ella suma los pasos que contó el teléfono.'**
  String get pwBackground;

  /// No description provided for @pwReturn.
  ///
  /// In es, this message translates to:
  /// **'Volver a la partida'**
  String get pwReturn;

  /// No description provided for @pwSave.
  ///
  /// In es, this message translates to:
  /// **'Partida'**
  String get pwSave;

  /// No description provided for @pwPokemon.
  ///
  /// In es, this message translates to:
  /// **'Pokémon que sale a pasear'**
  String get pwPokemon;

  /// No description provided for @pwRoute.
  ///
  /// In es, this message translates to:
  /// **'Ruta'**
  String get pwRoute;

  /// No description provided for @pwStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar el paseo'**
  String get pwStart;

  /// No description provided for @pwSetupNote.
  ///
  /// In es, this message translates to:
  /// **'Solo partidas de HGSS. El Pokémon sale de la copia del Arca; la partida original no se toca.'**
  String get pwSetupNote;

  /// No description provided for @pwChoosePokemon.
  ///
  /// In es, this message translates to:
  /// **'Elegir Pokémon'**
  String get pwChoosePokemon;

  /// No description provided for @pwSearchPokemon.
  ///
  /// In es, this message translates to:
  /// **'Buscar Pokémon'**
  String get pwSearchPokemon;

  /// No description provided for @pwChangeCopy.
  ///
  /// In es, this message translates to:
  /// **'Otra copia'**
  String get pwChangeCopy;

  /// No description provided for @pwChooseCopy.
  ///
  /// In es, this message translates to:
  /// **'Elegir copia de la partida'**
  String get pwChooseCopy;

  /// No description provided for @pwCopyOf.
  ///
  /// In es, this message translates to:
  /// **'Copia del {date}'**
  String pwCopyOf(String date);

  /// No description provided for @pwWattsSaved.
  ///
  /// In es, this message translates to:
  /// **'{w} vatios guardados'**
  String pwWattsSaved(String w);

  /// No description provided for @pwRouteFree.
  ///
  /// In es, this message translates to:
  /// **'Desde 0 W'**
  String get pwRouteFree;

  /// No description provided for @pwRouteWatts.
  ///
  /// In es, this message translates to:
  /// **'{w} W'**
  String pwRouteWatts(String w);

  /// No description provided for @pwRouteWattsDex.
  ///
  /// In es, this message translates to:
  /// **'{w} W + Pokédex Nacional'**
  String pwRouteWattsDex(String w);

  /// No description provided for @pwRouteEvent.
  ///
  /// In es, this message translates to:
  /// **'Solo por evento'**
  String get pwRouteEvent;

  /// No description provided for @pwRouteLocked.
  ///
  /// In es, this message translates to:
  /// **'Bloqueada'**
  String get pwRouteLocked;

  /// No description provided for @pwWalkerBusy.
  ///
  /// In es, this message translates to:
  /// **'Este Pokémon ya está de paseo.'**
  String get pwWalkerBusy;

  /// No description provided for @pwNeedSave.
  ///
  /// In es, this message translates to:
  /// **'Elige una partida.'**
  String get pwNeedSave;

  /// No description provided for @pwLoadFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer la copia: {error}'**
  String pwLoadFailed(String error);

  /// No description provided for @pwStartFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo empezar el paseo: {error}'**
  String pwStartFailed(String error);

  /// No description provided for @pwPermTitle.
  ///
  /// In es, this message translates to:
  /// **'Contar tus pasos'**
  String get pwPermTitle;

  /// No description provided for @pwPermBodyIos.
  ///
  /// In es, this message translates to:
  /// **'Para que el paseo avance, PKArkTools necesita LEER tus pasos de la app Salud. Solo lee los pasos: no escribe en Salud ni envía nada a ningún sitio.'**
  String get pwPermBodyIos;

  /// No description provided for @pwPermBodyAndroid.
  ///
  /// In es, this message translates to:
  /// **'Para que el paseo avance, PKArkTools necesita LEER el contador de pasos del teléfono (permiso «Actividad física»). Solo lee los pasos: no necesita ninguna otra app ni envía nada a ningún sitio.'**
  String get pwPermBodyAndroid;

  /// No description provided for @pwPermContinue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get pwPermContinue;

  /// No description provided for @pwPermNotNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get pwPermNotNow;

  /// No description provided for @pwPermDenied.
  ///
  /// In es, this message translates to:
  /// **'Sin permiso para leer pasos no se puede caminar. El resto de PKArkTools sigue igual. Puedes darlo en los ajustes del sistema (Permisos → Actividad física, o Salud → Pasos) y reintentar.'**
  String get pwPermDenied;

  /// No description provided for @pwPermDeniedShort.
  ///
  /// In es, this message translates to:
  /// **'Sin permiso para leer pasos: el paseo no avanza.'**
  String get pwPermDeniedShort;

  /// No description provided for @pwRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get pwRetry;

  /// No description provided for @pwNoPedometer.
  ///
  /// In es, this message translates to:
  /// **'Este dispositivo no tiene podómetro: no puede contar pasos.'**
  String get pwNoPedometer;

  /// No description provided for @pwNoStepsHintIos.
  ///
  /// In es, this message translates to:
  /// **'¿No suben los pasos? Revisa Salud → Compartir → Apps → PKArkTools → Pasos.'**
  String get pwNoStepsHintIos;

  /// No description provided for @pwNoStepsHintAndroid.
  ///
  /// In es, this message translates to:
  /// **'¿No suben los pasos? Comprueba que PKArkTools tiene el permiso «Actividad física».'**
  String get pwNoStepsHintAndroid;

  /// No description provided for @pwRadarTitle.
  ///
  /// In es, this message translates to:
  /// **'Pokéradar'**
  String get pwRadarTitle;

  /// No description provided for @pwRadarHint.
  ///
  /// In es, this message translates to:
  /// **'Un arbusto se movió. Toca el correcto.'**
  String get pwRadarHint;

  /// No description provided for @pwRadarMissed.
  ///
  /// In es, this message translates to:
  /// **'Tocaste otro arbusto: el Pokémon se asustó y huyó.'**
  String get pwRadarMissed;

  /// No description provided for @pwWild.
  ///
  /// In es, this message translates to:
  /// **'¡Un {name} salvaje!'**
  String pwWild(String name);

  /// No description provided for @pwLevel.
  ///
  /// In es, this message translates to:
  /// **'Nv. {n}'**
  String pwLevel(int n);

  /// No description provided for @pwActAttack.
  ///
  /// In es, this message translates to:
  /// **'Atacar'**
  String get pwActAttack;

  /// No description provided for @pwActEvade.
  ///
  /// In es, this message translates to:
  /// **'Esquivar'**
  String get pwActEvade;

  /// No description provided for @pwActCatch.
  ///
  /// In es, this message translates to:
  /// **'Lanzar Poké Ball'**
  String get pwActCatch;

  /// No description provided for @pwHpWild.
  ///
  /// In es, this message translates to:
  /// **'Salvaje'**
  String get pwHpWild;

  /// No description provided for @pwHpYou.
  ///
  /// In es, this message translates to:
  /// **'Tu Pokémon'**
  String get pwHpYou;

  /// No description provided for @pwCatchChance.
  ///
  /// In es, this message translates to:
  /// **'Probabilidad de captura ahora: {p} %'**
  String pwCatchChance(String p);

  /// No description provided for @pwEndCaught.
  ///
  /// In es, this message translates to:
  /// **'¡Capturaste a {name}!'**
  String pwEndCaught(String name);

  /// No description provided for @pwEndBrokeFree.
  ///
  /// In es, this message translates to:
  /// **'El Pokémon salió de la Poké Ball y se fue.'**
  String get pwEndBrokeFree;

  /// No description provided for @pwEndFled.
  ///
  /// In es, this message translates to:
  /// **'El Pokémon salvaje huyó.'**
  String get pwEndFled;

  /// No description provided for @pwEndWildFainted.
  ///
  /// In es, this message translates to:
  /// **'El Pokémon salvaje se debilitó y no se pudo capturar.'**
  String get pwEndWildFainted;

  /// No description provided for @pwEndWalkerFainted.
  ///
  /// In es, this message translates to:
  /// **'Tu Pokémon se cansó y el combate terminó. Sigue de paseo.'**
  String get pwEndWalkerFainted;

  /// No description provided for @pwRadarNote.
  ///
  /// In es, this message translates to:
  /// **'Mismas especies, niveles y ataques especiales que la ruta del Pokéwalker original. Máximo 3 capturas por paseo.'**
  String get pwRadarNote;

  /// No description provided for @pwBackToWalk.
  ///
  /// In es, this message translates to:
  /// **'Volver al paseo'**
  String get pwBackToWalk;

  /// No description provided for @pwDowseTitle.
  ///
  /// In es, this message translates to:
  /// **'Buscar objetos'**
  String get pwDowseTitle;

  /// No description provided for @pwDowseHint.
  ///
  /// In es, this message translates to:
  /// **'Hay un objeto escondido en una de las 6 matas. Tienes 2 intentos.'**
  String get pwDowseHint;

  /// No description provided for @pwNear.
  ///
  /// In es, this message translates to:
  /// **'¡Está cerca!'**
  String get pwNear;

  /// No description provided for @pwFar.
  ///
  /// In es, this message translates to:
  /// **'Está lejos…'**
  String get pwFar;

  /// No description provided for @pwFound.
  ///
  /// In es, this message translates to:
  /// **'¡Encontraste {name}!'**
  String pwFound(String name);

  /// No description provided for @pwNotFound.
  ///
  /// In es, this message translates to:
  /// **'No hubo suerte esta vez.'**
  String get pwNotFound;

  /// No description provided for @pwDowseNote.
  ///
  /// In es, this message translates to:
  /// **'6 arbustos, 2 intentos y pistas «cerca / lejos». Máximo 3 objetos por paseo.'**
  String get pwDowseNote;

  /// No description provided for @pwReturnTitle.
  ///
  /// In es, this message translates to:
  /// **'Resumen del paseo'**
  String get pwReturnTitle;

  /// No description provided for @pwLevelUp.
  ///
  /// In es, this message translates to:
  /// **'Nv. {a} → {b}'**
  String pwLevelUp(String a, String b);

  /// No description provided for @pwExpGain.
  ///
  /// In es, this message translates to:
  /// **'+{x} EXP'**
  String pwExpGain(String x);

  /// No description provided for @pwFriendshipGain.
  ///
  /// In es, this message translates to:
  /// **'amistad +{n}'**
  String pwFriendshipGain(int n);

  /// No description provided for @pwNoLevelUp.
  ///
  /// In es, this message translates to:
  /// **'Nv. {a}'**
  String pwNoLevelUp(String a);

  /// No description provided for @pwToPc.
  ///
  /// In es, this message translates to:
  /// **'Al PC ({boxes})'**
  String pwToPc(String boxes);

  /// No description provided for @pwBox.
  ///
  /// In es, this message translates to:
  /// **'Caja {n}'**
  String pwBox(int n);

  /// No description provided for @pwToBag.
  ///
  /// In es, this message translates to:
  /// **'A la mochila'**
  String get pwToBag;

  /// No description provided for @pwWattsForSave.
  ///
  /// In es, this message translates to:
  /// **'Vatios para la partida'**
  String get pwWattsForSave;

  /// No description provided for @pwStepsTotal.
  ///
  /// In es, this message translates to:
  /// **'Pasos del paseo'**
  String get pwStepsTotal;

  /// No description provided for @pwLegal.
  ///
  /// In es, this message translates to:
  /// **'Legal'**
  String get pwLegal;

  /// No description provided for @pwNotLegal.
  ///
  /// In es, this message translates to:
  /// **'Revisar'**
  String get pwNotLegal;

  /// No description provided for @pwOriginWalker.
  ///
  /// In es, this message translates to:
  /// **'Origen: Pokéwalker · {route}'**
  String pwOriginWalker(String route);

  /// No description provided for @pwNewRoutes.
  ///
  /// In es, this message translates to:
  /// **'Rutas nuevas desbloqueadas: {names}'**
  String pwNewRoutes(String names);

  /// No description provided for @pwSaveCopy.
  ///
  /// In es, this message translates to:
  /// **'Guardar copia nueva en el Arca'**
  String get pwSaveCopy;

  /// No description provided for @pwSaveNote.
  ///
  /// In es, this message translates to:
  /// **'Se crea una copia nueva de la partida con todo esto; la anterior queda en el historial. Luego la exportas a tu consola o emulador como siempre.'**
  String get pwSaveNote;

  /// No description provided for @pwNewerCopy.
  ///
  /// In es, this message translates to:
  /// **'La partida tiene copias más nuevas que la del inicio del paseo: se aplica sobre la última.'**
  String get pwNewerCopy;

  /// No description provided for @pwSaved.
  ///
  /// In es, this message translates to:
  /// **'Copia nueva guardada en el Arca.'**
  String get pwSaved;

  /// No description provided for @pwSaveFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar la copia: {error}'**
  String pwSaveFailed(String error);

  /// No description provided for @pwOpenSave.
  ///
  /// In es, this message translates to:
  /// **'Ver la partida'**
  String get pwOpenSave;

  /// No description provided for @pwSaveMissing.
  ///
  /// In es, this message translates to:
  /// **'La partida de este paseo ya no está en el Arca.'**
  String get pwSaveMissing;

  /// No description provided for @pwAlreadyReturned.
  ///
  /// In es, this message translates to:
  /// **'Este paseo ya se entregó.'**
  String get pwAlreadyReturned;

  /// No description provided for @pwProblemNotHgss.
  ///
  /// In es, this message translates to:
  /// **'La copia no es de HeartGold ni SoulSilver.'**
  String get pwProblemNotHgss;

  /// No description provided for @pwProblemReadOnly.
  ///
  /// In es, this message translates to:
  /// **'La copia tiene datos dañados y está en solo lectura.'**
  String get pwProblemReadOnly;

  /// No description provided for @pwProblemOtherTrainer.
  ///
  /// In es, this message translates to:
  /// **'La copia es de otro entrenador.'**
  String get pwProblemOtherTrainer;

  /// No description provided for @pwProblemWalkerMissing.
  ///
  /// In es, this message translates to:
  /// **'El Pokémon que salió a pasear ya no está en la copia.'**
  String get pwProblemWalkerMissing;

  /// No description provided for @pwProblemNoBoxSpace.
  ///
  /// In es, this message translates to:
  /// **'No hay huecos libres en las cajas del PC para las capturas. Haz sitio con el editor y vuelve a intentarlo.'**
  String get pwProblemNoBoxSpace;

  /// No description provided for @pwProblemNoPouch.
  ///
  /// In es, this message translates to:
  /// **'Este juego no tiene bolsillo para {item}.'**
  String pwProblemNoPouch(String item);

  /// No description provided for @pwProblemPouchFull.
  ///
  /// In es, this message translates to:
  /// **'La mochila no tiene sitio para {item} (bolsillo {pouch}). Haz sitio en el editor (Inventario) y vuelve a intentarlo.'**
  String pwProblemPouchFull(String item, String pouch);

  /// No description provided for @pwProblemAlreadyReturned.
  ///
  /// In es, this message translates to:
  /// **'Este paseo ya se entregó.'**
  String get pwProblemAlreadyReturned;

  /// No description provided for @pwInProgress.
  ///
  /// In es, this message translates to:
  /// **'En curso'**
  String get pwInProgress;

  /// No description provided for @pwDelivered.
  ///
  /// In es, this message translates to:
  /// **'Entregado'**
  String get pwDelivered;

  /// No description provided for @pwWalkLine.
  ///
  /// In es, this message translates to:
  /// **'{route} · {steps} pasos · {watts} W'**
  String pwWalkLine(String route, String steps, String watts);

  /// No description provided for @pwOpenWalk.
  ///
  /// In es, this message translates to:
  /// **'Abrir'**
  String get pwOpenWalk;

  /// No description provided for @pwWalkMissing.
  ///
  /// In es, this message translates to:
  /// **'No se encontró este paseo.'**
  String get pwWalkMissing;

  /// No description provided for @pwCaughtBy.
  ///
  /// In es, this message translates to:
  /// **'Capturado en {route}'**
  String pwCaughtBy(String route);

  /// No description provided for @pwFoundList.
  ///
  /// In es, this message translates to:
  /// **'Objetos encontrados'**
  String get pwFoundList;

  /// No description provided for @pwSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el paseo: {error}'**
  String pwSaveError(String error);

  /// No description provided for @pwOpenPaseo.
  ///
  /// In es, this message translates to:
  /// **'PokéWalker'**
  String get pwOpenPaseo;

  /// No description provided for @pwHgssOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo funciona con partidas de Pokémon HeartGold y SoulSilver.'**
  String get pwHgssOnly;

  /// No description provided for @selCount.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 seleccionado} other{{n} seleccionados}}'**
  String selCount(int n);

  /// No description provided for @selClear.
  ///
  /// In es, this message translates to:
  /// **'Cancelar la selección'**
  String get selClear;

  /// No description provided for @selAddHint.
  ///
  /// In es, this message translates to:
  /// **'Toca o arrastra para añadir más'**
  String get selAddHint;

  /// No description provided for @selMoveToBox.
  ///
  /// In es, this message translates to:
  /// **'Mover a caja'**
  String get selMoveToBox;

  /// No description provided for @selDuplicate.
  ///
  /// In es, this message translates to:
  /// **'Duplicar'**
  String get selDuplicate;

  /// No description provided for @selSendToSave.
  ///
  /// In es, this message translates to:
  /// **'A otra partida'**
  String get selSendToSave;

  /// No description provided for @selShowdown.
  ///
  /// In es, this message translates to:
  /// **'Exportar Showdown'**
  String get selShowdown;

  /// No description provided for @selSort.
  ///
  /// In es, this message translates to:
  /// **'Ordenar'**
  String get selSort;

  /// No description provided for @selRelease.
  ///
  /// In es, this message translates to:
  /// **'Liberar'**
  String get selRelease;

  /// No description provided for @selEvolve.
  ///
  /// In es, this message translates to:
  /// **'Evolucionar los que puedan ({n})'**
  String selEvolve(int n);

  /// No description provided for @selMoveTitle.
  ///
  /// In es, this message translates to:
  /// **'Mover a la caja…'**
  String get selMoveTitle;

  /// No description provided for @selBoxFree.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{0 libres} =1{1 libre} other{{n} libres}}'**
  String selBoxFree(int n);

  /// No description provided for @selMoved.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 Pokémon movido a {box}} other{{n} Pokémon movidos a {box}}}'**
  String selMoved(String box, int n);

  /// No description provided for @selDuplicated.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 Pokémon duplicado} other{{n} Pokémon duplicados}}'**
  String selDuplicated(int n);

  /// No description provided for @selReleaseTitle.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{¿Liberar 1 Pokémon?} other{¿Liberar {n} Pokémon?}}'**
  String selReleaseTitle(int n);

  /// No description provided for @selReleaseBody.
  ///
  /// In es, this message translates to:
  /// **'Se quitan de la partida. Puedes deshacerlo hasta que guardes los cambios; el archivo original no se toca.'**
  String get selReleaseBody;

  /// No description provided for @selReleased.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 Pokémon liberado} other{{n} Pokémon liberados}}'**
  String selReleased(int n);

  /// No description provided for @selSortTitle.
  ///
  /// In es, this message translates to:
  /// **'Ordenar los elegidos por…'**
  String get selSortTitle;

  /// No description provided for @selSortBoxOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo se pueden ordenar los Pokémon de las cajas.'**
  String get selSortBoxOnly;

  /// No description provided for @selSorted.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 Pokémon ordenado} other{{n} Pokémon ordenados}}'**
  String selSorted(int n);

  /// No description provided for @selNoneEvolve.
  ///
  /// In es, this message translates to:
  /// **'Ninguno de los elegidos puede evolucionar por intercambio.'**
  String get selNoneEvolve;

  /// No description provided for @selEvolved.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 Pokémon evolucionado} other{{n} Pokémon evolucionados}}'**
  String selEvolved(int n);

  /// No description provided for @selHintStart.
  ///
  /// In es, this message translates to:
  /// **'Mantén pulsado para elegir varios (en escritorio, Mayús/Cmd + clic)'**
  String get selHintStart;

  /// No description provided for @editBadges.
  ///
  /// In es, this message translates to:
  /// **'Medallas actualizadas'**
  String get editBadges;

  /// No description provided for @editRelease.
  ///
  /// In es, this message translates to:
  /// **'Liberados: {n} Pokémon'**
  String editRelease(int n);

  /// No description provided for @editMoveToBox.
  ///
  /// In es, this message translates to:
  /// **'Movidos a {box}: {n} Pokémon'**
  String editMoveToBox(String box, int n);

  /// No description provided for @editDuplicate.
  ///
  /// In es, this message translates to:
  /// **'Duplicados: {n} Pokémon'**
  String editDuplicate(int n);

  /// No description provided for @editSortSelection.
  ///
  /// In es, this message translates to:
  /// **'Ordenados: {n} Pokémon'**
  String editSortSelection(int n);

  /// No description provided for @editEvolve.
  ///
  /// In es, this message translates to:
  /// **'Evolución por intercambio: {n} Pokémon'**
  String editEvolve(int n);

  /// No description provided for @transferSkipIllegal.
  ///
  /// In es, this message translates to:
  /// **'El resultado no pasa el validador de legalidad: no se transfiere.'**
  String get transferSkipIllegal;

  /// No description provided for @transferSkipBagFull.
  ///
  /// In es, this message translates to:
  /// **'Su objeto tiene que volver a la mochila de origen y no cabe.'**
  String get transferSkipBagFull;

  /// No description provided for @transferLegalTag.
  ///
  /// In es, this message translates to:
  /// **'Legal'**
  String get transferLegalTag;

  /// No description provided for @transferIllegalTag.
  ///
  /// In es, this message translates to:
  /// **'Ilegal'**
  String get transferIllegalTag;

  /// No description provided for @transferChangeItemStays.
  ///
  /// In es, this message translates to:
  /// **'El objeto {item} se queda en la mochila de origen'**
  String transferChangeItemStays(String item);

  /// No description provided for @bagShortcuts.
  ///
  /// In es, this message translates to:
  /// **'Atajos'**
  String get bagShortcuts;

  /// No description provided for @bagFill.
  ///
  /// In es, this message translates to:
  /// **'Rellenar este bolsillo'**
  String get bagFill;

  /// No description provided for @bagKitHealing.
  ///
  /// In es, this message translates to:
  /// **'Kit de curación'**
  String get bagKitHealing;

  /// No description provided for @bagKitBalls.
  ///
  /// In es, this message translates to:
  /// **'Poké Balls'**
  String get bagKitBalls;

  /// No description provided for @bagKitTms.
  ///
  /// In es, this message translates to:
  /// **'Todas las MT'**
  String get bagKitTms;

  /// No description provided for @bagShortcutsNote.
  ///
  /// In es, this message translates to:
  /// **'Solo ofrece objetos que existen en este juego y respeta el máximo de cada bolsillo. Los objetos clave no se tocan. Los cambios se aplican con «Aplicar».'**
  String get bagShortcutsNote;

  /// No description provided for @bagNothingToFill.
  ///
  /// In es, this message translates to:
  /// **'No hay nada que subir: ya está al máximo o falta el objeto.'**
  String get bagNothingToFill;

  /// No description provided for @bagFilled.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 objeto subido al máximo} other{{n} objetos subidos al máximo}}'**
  String bagFilled(int n);

  /// No description provided for @bagKitDone.
  ///
  /// In es, this message translates to:
  /// **'{added} añadidos, {raised} subidos.'**
  String bagKitDone(int added, int raised);

  /// No description provided for @bagKitNoRoom.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 no cabe en el bolsillo.} other{{n} no caben en el bolsillo.}}'**
  String bagKitNoRoom(int n);

  /// No description provided for @regionKanto.
  ///
  /// In es, this message translates to:
  /// **'Kanto'**
  String get regionKanto;

  /// No description provided for @regionJohto.
  ///
  /// In es, this message translates to:
  /// **'Johto'**
  String get regionJohto;

  /// No description provided for @regionHoenn.
  ///
  /// In es, this message translates to:
  /// **'Hoenn'**
  String get regionHoenn;

  /// No description provided for @regionSinnoh.
  ///
  /// In es, this message translates to:
  /// **'Sinnoh'**
  String get regionSinnoh;

  /// No description provided for @regionUnova.
  ///
  /// In es, this message translates to:
  /// **'Teselia'**
  String get regionUnova;

  /// No description provided for @regionKalos.
  ///
  /// In es, this message translates to:
  /// **'Kalos'**
  String get regionKalos;

  /// No description provided for @badgesRegion.
  ///
  /// In es, this message translates to:
  /// **'Medallas de {region} · {n}/{total}'**
  String badgesRegion(int n, String region, int total);

  /// No description provided for @badgesShow.
  ///
  /// In es, this message translates to:
  /// **'Mostrar'**
  String get badgesShow;

  /// No description provided for @badgesHide.
  ///
  /// In es, this message translates to:
  /// **'Ocultar'**
  String get badgesHide;

  /// No description provided for @badgesAll.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get badgesAll;

  /// No description provided for @badgesNone.
  ///
  /// In es, this message translates to:
  /// **'Ninguna'**
  String get badgesNone;

  /// No description provided for @badgesNote.
  ///
  /// In es, this message translates to:
  /// **'Tocar una medalla la pone o la quita. Solo cambia los flags de medalla: no cambia el resto de la historia (eventos, líderes vencidos).'**
  String get badgesNote;

  /// No description provided for @dexOfSave.
  ///
  /// In es, this message translates to:
  /// **'Pokédex de esta partida'**
  String get dexOfSave;

  /// No description provided for @dexMarkSeen.
  ///
  /// In es, this message translates to:
  /// **'Marcar todo como visto'**
  String get dexMarkSeen;

  /// No description provided for @dexMarkCaught.
  ///
  /// In es, this message translates to:
  /// **'Marcar todo como capturado'**
  String get dexMarkCaught;

  /// No description provided for @dexMarkSeenTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Marcar todo como visto?'**
  String get dexMarkSeenTitle;

  /// No description provided for @dexMarkCaughtTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Marcar todo como capturado?'**
  String get dexMarkCaughtTitle;

  /// No description provided for @dexMarkSeenBody.
  ///
  /// In es, this message translates to:
  /// **'Las {n} especies de este juego pasan a vistas (con sus géneros y formas donde el juego los guarda). Lo capturado y el variocolor no cambian.'**
  String dexMarkSeenBody(int n);

  /// No description provided for @dexMarkCaughtBody.
  ///
  /// In es, this message translates to:
  /// **'Las {n} especies de este juego pasan a capturadas y vistas (con sus géneros y formas donde el juego los guarda). No agrega Pokémon ni marca variocolor.'**
  String dexMarkCaughtBody(int n);

  /// No description provided for @dexMarkNote.
  ///
  /// In es, this message translates to:
  /// **'Solo cambia las marcas de la Pokédex, no agrega Pokémon.'**
  String get dexMarkNote;

  /// No description provided for @tradeEvoTitle.
  ///
  /// In es, this message translates to:
  /// **'Evolución por intercambio'**
  String get tradeEvoTitle;

  /// No description provided for @tradeEvoMenu.
  ///
  /// In es, this message translates to:
  /// **'Evolución por intercambio…'**
  String get tradeEvoMenu;

  /// No description provided for @tradeEvoHolds.
  ///
  /// In es, this message translates to:
  /// **'Lleva {item}'**
  String tradeEvoHolds(String item);

  /// No description provided for @tradeEvoNoItem.
  ///
  /// In es, this message translates to:
  /// **'Sin objeto'**
  String get tradeEvoNoItem;

  /// No description provided for @tradeEvoNoItemShort.
  ///
  /// In es, this message translates to:
  /// **'sin objeto'**
  String get tradeEvoNoItemShort;

  /// No description provided for @tradeEvoInParty.
  ///
  /// In es, this message translates to:
  /// **'Equipo'**
  String get tradeEvoInParty;

  /// No description provided for @tradeEvoPlain.
  ///
  /// In es, this message translates to:
  /// **'Al intercambiarlo'**
  String get tradeEvoPlain;

  /// No description provided for @tradeEvoWithItem.
  ///
  /// In es, this message translates to:
  /// **'Al intercambiarlo con {item}'**
  String tradeEvoWithItem(String item);

  /// No description provided for @tradeEvoConsumes.
  ///
  /// In es, this message translates to:
  /// **'Se consume el objeto ({item}), como en el juego. Nivel, ataques y entrenador original no cambian.'**
  String tradeEvoConsumes(String item);

  /// No description provided for @tradeEvoKeeps.
  ///
  /// In es, this message translates to:
  /// **'Nivel, ataques y entrenador original no cambian.'**
  String get tradeEvoKeeps;

  /// No description provided for @tradeEvoNeedsItem.
  ///
  /// In es, this message translates to:
  /// **'Para evolucionar a {species} tiene que llevar {item}.'**
  String tradeEvoNeedsItem(String item, String species);

  /// No description provided for @tradeEvoCannot.
  ///
  /// In es, this message translates to:
  /// **'Este Pokémon no puede evolucionar por intercambio en este juego.'**
  String get tradeEvoCannot;

  /// No description provided for @tradeEvoOthers.
  ///
  /// In es, this message translates to:
  /// **'Otros que pueden evolucionar'**
  String get tradeEvoOthers;

  /// No description provided for @tradeEvoAction.
  ///
  /// In es, this message translates to:
  /// **'Evolucionar'**
  String get tradeEvoAction;

  /// No description provided for @tradeEvoButton.
  ///
  /// In es, this message translates to:
  /// **'Evolucionar a {species}'**
  String tradeEvoButton(String species);

  /// No description provided for @tradeEvoDone.
  ///
  /// In es, this message translates to:
  /// **'Evoluciona a {species}.'**
  String tradeEvoDone(String species);

  /// No description provided for @tradeEvoNone.
  ///
  /// In es, this message translates to:
  /// **'No hay ningún Pokémon que pueda evolucionar por intercambio ahora mismo.'**
  String get tradeEvoNone;

  /// No description provided for @tradeEvoFoot.
  ///
  /// In es, this message translates to:
  /// **'El botón aparece solo cuando el Pokémon cumple lo que pide el juego (objeto y que el juego tenga la especie). Pasa por el validador antes de guardar y queda como copia nueva en el Arca. Karrablast y Shelmet evolucionan intercambiándose entre sí y no se ofrecen.'**
  String get tradeEvoFoot;

  /// No description provided for @lzButton.
  ///
  /// In es, this message translates to:
  /// **'Legalizar'**
  String get lzButton;

  /// No description provided for @lzDetails.
  ///
  /// In es, this message translates to:
  /// **'Ver detalles'**
  String get lzDetails;

  /// No description provided for @lzButtonHint.
  ///
  /// In es, this message translates to:
  /// **'El botón solo aparece cuando hay problemas. Nada se guarda todavía.'**
  String get lzButtonHint;

  /// No description provided for @lzTitle.
  ///
  /// In es, this message translates to:
  /// **'Legalizar'**
  String get lzTitle;

  /// No description provided for @lzWorking.
  ///
  /// In es, this message translates to:
  /// **'Buscando un encuentro real de {game}…'**
  String lzWorking(String game);

  /// No description provided for @lzKept.
  ///
  /// In es, this message translates to:
  /// **'Se mantiene'**
  String get lzKept;

  /// No description provided for @lzChanges.
  ///
  /// In es, this message translates to:
  /// **'Cambia'**
  String get lzChanges;

  /// No description provided for @lzValid.
  ///
  /// In es, this message translates to:
  /// **'Legal según el validador'**
  String get lzValid;

  /// No description provided for @lzValidAlt.
  ///
  /// In es, this message translates to:
  /// **'Legal según el validador · ya comprobada'**
  String get lzValidAlt;

  /// No description provided for @lzApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar y guardar copia'**
  String get lzApply;

  /// No description provided for @lzApplyHint.
  ///
  /// In es, this message translates to:
  /// **'Se guarda una copia nueva en el Arca; la partida original no se toca.'**
  String get lzApplyHint;

  /// No description provided for @lzSavedCopy.
  ///
  /// In es, this message translates to:
  /// **'Copia legalizada guardada en el Arca.'**
  String get lzSavedCopy;

  /// No description provided for @lzKeepAsIs.
  ///
  /// In es, this message translates to:
  /// **'Dejarlo como está'**
  String get lzKeepAsIs;

  /// No description provided for @lzKeepAsIsDesc.
  ///
  /// In es, this message translates to:
  /// **'Sigue marcado como ilegal'**
  String get lzKeepAsIsDesc;

  /// No description provided for @lzCantTitle.
  ///
  /// In es, this message translates to:
  /// **'No hay forma legal con todo lo que elegiste'**
  String get lzCantTitle;

  /// No description provided for @lzOptions.
  ///
  /// In es, this message translates to:
  /// **'Opciones'**
  String get lzOptions;

  /// No description provided for @lzNever.
  ///
  /// In es, this message translates to:
  /// **'Nunca cambia ataques, variocolor ni especie sin preguntarte.'**
  String get lzNever;

  /// No description provided for @lzAlready.
  ///
  /// In es, this message translates to:
  /// **'Para el validador ya es legal: no hay nada que cambiar.'**
  String get lzAlready;

  /// No description provided for @lzUnsupported.
  ///
  /// In es, this message translates to:
  /// **'Este juego aún no se puede legalizar de forma fiable.'**
  String get lzUnsupported;

  /// No description provided for @lzNoDifferences.
  ///
  /// In es, this message translates to:
  /// **'Sin cambios visibles'**
  String get lzNoDifferences;

  /// No description provided for @lzBack.
  ///
  /// In es, this message translates to:
  /// **'Volver a las opciones'**
  String get lzBack;

  /// No description provided for @lzSpecies.
  ///
  /// In es, this message translates to:
  /// **'Especie'**
  String get lzSpecies;

  /// No description provided for @lzShiny.
  ///
  /// In es, this message translates to:
  /// **'Variocolor'**
  String get lzShiny;

  /// No description provided for @lzNature.
  ///
  /// In es, this message translates to:
  /// **'Naturaleza'**
  String get lzNature;

  /// No description provided for @lzMoves.
  ///
  /// In es, this message translates to:
  /// **'Ataques'**
  String get lzMoves;

  /// No description provided for @lzItem.
  ///
  /// In es, this message translates to:
  /// **'Objeto'**
  String get lzItem;

  /// No description provided for @lzEvs.
  ///
  /// In es, this message translates to:
  /// **'EVs'**
  String get lzEvs;

  /// No description provided for @lzIvs.
  ///
  /// In es, this message translates to:
  /// **'IVs'**
  String get lzIvs;

  /// No description provided for @lzNickname.
  ///
  /// In es, this message translates to:
  /// **'Mote'**
  String get lzNickname;

  /// No description provided for @lzAbility.
  ///
  /// In es, this message translates to:
  /// **'Habilidad'**
  String get lzAbility;

  /// No description provided for @lzGender.
  ///
  /// In es, this message translates to:
  /// **'Género'**
  String get lzGender;

  /// No description provided for @lzFLocation.
  ///
  /// In es, this message translates to:
  /// **'Lugar'**
  String get lzFLocation;

  /// No description provided for @lzFMetLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel enc.'**
  String get lzFMetLevel;

  /// No description provided for @lzFLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel'**
  String get lzFLevel;

  /// No description provided for @lzFBall.
  ///
  /// In es, this message translates to:
  /// **'Poké Ball'**
  String get lzFBall;

  /// No description provided for @lzFOrigin.
  ///
  /// In es, this message translates to:
  /// **'Juego de origen'**
  String get lzFOrigin;

  /// No description provided for @lzFPid.
  ///
  /// In es, this message translates to:
  /// **'PID'**
  String get lzFPid;

  /// No description provided for @lzFIvs.
  ///
  /// In es, this message translates to:
  /// **'IVs'**
  String get lzFIvs;

  /// No description provided for @lzFEvs.
  ///
  /// In es, this message translates to:
  /// **'EVs'**
  String get lzFEvs;

  /// No description provided for @lzFDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get lzFDate;

  /// No description provided for @lzFRelearn.
  ///
  /// In es, this message translates to:
  /// **'Recordables'**
  String get lzFRelearn;

  /// No description provided for @lzFAbility.
  ///
  /// In es, this message translates to:
  /// **'Habilidad'**
  String get lzFAbility;

  /// No description provided for @lzFNature.
  ///
  /// In es, this message translates to:
  /// **'Naturaleza'**
  String get lzFNature;

  /// No description provided for @lzFGender.
  ///
  /// In es, this message translates to:
  /// **'Género'**
  String get lzFGender;

  /// No description provided for @lzFShiny.
  ///
  /// In es, this message translates to:
  /// **'Variocolor'**
  String get lzFShiny;

  /// No description provided for @lzFItem.
  ///
  /// In es, this message translates to:
  /// **'Objeto'**
  String get lzFItem;

  /// No description provided for @lzFMoves.
  ///
  /// In es, this message translates to:
  /// **'Ataques'**
  String get lzFMoves;

  /// No description provided for @lzFOther.
  ///
  /// In es, this message translates to:
  /// **'Otros'**
  String get lzFOther;

  /// No description provided for @lzPidNewSame.
  ///
  /// In es, this message translates to:
  /// **'nuevo, mismo variocolor y naturaleza'**
  String get lzPidNewSame;

  /// No description provided for @lzPidNewShiny.
  ///
  /// In es, this message translates to:
  /// **'nuevo, mismo variocolor'**
  String get lzPidNewShiny;

  /// No description provided for @lzPidNewNature.
  ///
  /// In es, this message translates to:
  /// **'nuevo, misma naturaleza'**
  String get lzPidNewNature;

  /// No description provided for @lzPidNew.
  ///
  /// In es, this message translates to:
  /// **'nuevo'**
  String get lzPidNew;

  /// No description provided for @lzIvsSame.
  ///
  /// In es, this message translates to:
  /// **'{ivs} (sin cambios)'**
  String lzIvsSame(String ivs);

  /// No description provided for @lzRelearnAdjusted.
  ///
  /// In es, this message translates to:
  /// **'ajustados al huevo'**
  String get lzRelearnAdjusted;

  /// No description provided for @lzWhyNotInGame.
  ///
  /// In es, this message translates to:
  /// **'{species} no existe en {game}.'**
  String lzWhyNotInGame(String game, String species);

  /// No description provided for @lzWhyNoEncounter.
  ///
  /// In es, this message translates to:
  /// **'{species} no tiene ningún encuentro real en {game} que lo permita (solo llegó por eventos o traspasos que no se pueden reproducir).'**
  String lzWhyNoEncounter(String game, String species);

  /// No description provided for @lzWhyMoves.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{{moves} no se puede tener} other{{moves} no se pueden tener}} en {game} con lo demás que elegiste: ningún encuentro real de ese juego {count, plural, =1{lo permite} other{los permite a la vez}}.'**
  String lzWhyMoves(int count, String game, String moves);

  /// No description provided for @lzWhyShiny.
  ///
  /// In es, this message translates to:
  /// **'{species} no puede ser variocolor en ningún encuentro de {game} con lo demás que elegiste.'**
  String lzWhyShiny(String game, String species);

  /// No description provided for @lzWhyNature.
  ///
  /// In es, this message translates to:
  /// **'Ningún encuentro de {game} permite esa naturaleza en {species} con lo demás que elegiste.'**
  String lzWhyNature(String game, String species);

  /// No description provided for @lzWhyAbility.
  ///
  /// In es, this message translates to:
  /// **'Ningún encuentro de {game} da esa habilidad a {species}.'**
  String lzWhyAbility(String game, String species);

  /// No description provided for @lzWhyGender.
  ///
  /// In es, this message translates to:
  /// **'Ningún encuentro de {game} da {species} de ese género.'**
  String lzWhyGender(String game, String species);

  /// No description provided for @lzWhyItem.
  ///
  /// In es, this message translates to:
  /// **'Ese objeto no se puede llevar equipado en {game}.'**
  String lzWhyItem(String game);

  /// No description provided for @lzWhyOther.
  ///
  /// In es, this message translates to:
  /// **'No se encontró un encuentro real que lo deje legal sin cambiar lo que elegiste.'**
  String get lzWhyOther;

  /// No description provided for @lzAltEgg.
  ///
  /// In es, this message translates to:
  /// **'Que venga de un huevo'**
  String get lzAltEgg;

  /// No description provided for @lzAltOther.
  ///
  /// In es, this message translates to:
  /// **'Usar otro encuentro'**
  String get lzAltOther;

  /// No description provided for @lzAltMoves.
  ///
  /// In es, this message translates to:
  /// **'Cambiar {out} por {inn}'**
  String lzAltMoves(String inn, String out);

  /// No description provided for @lzAltMovesDrop.
  ///
  /// In es, this message translates to:
  /// **'Quitar {out}'**
  String lzAltMovesDrop(String out);

  /// No description provided for @lzAltShiny.
  ///
  /// In es, this message translates to:
  /// **'Quitar el variocolor'**
  String get lzAltShiny;

  /// No description provided for @lzAltNature.
  ///
  /// In es, this message translates to:
  /// **'Cambiar la naturaleza a {nature}'**
  String lzAltNature(String nature);

  /// No description provided for @lzAltAbility.
  ///
  /// In es, this message translates to:
  /// **'Cambiar la habilidad a {ability}'**
  String lzAltAbility(String ability);

  /// No description provided for @lzAltGender.
  ///
  /// In es, this message translates to:
  /// **'Cambiar el género'**
  String get lzAltGender;

  /// No description provided for @lzAltItem.
  ///
  /// In es, this message translates to:
  /// **'Quitar el objeto'**
  String get lzAltItem;

  /// No description provided for @lzAltCombo.
  ///
  /// In es, this message translates to:
  /// **'{a} y {b}'**
  String lzAltCombo(String a, String b);

  /// No description provided for @lzAltSub.
  ///
  /// In es, this message translates to:
  /// **'Legal · lugar «{place}», nivel {level}'**
  String lzAltSub(String level, String place);

  /// No description provided for @lzAltSubEgg.
  ///
  /// In es, this message translates to:
  /// **'Legal · {place}'**
  String lzAltSubEgg(String place);

  /// No description provided for @lzAltSubGb.
  ///
  /// In es, this message translates to:
  /// **'Legal · se mantiene lo demás'**
  String get lzAltSubGb;

  /// No description provided for @lzOriginEgg.
  ///
  /// In es, this message translates to:
  /// **'{place}'**
  String lzOriginEgg(String place);

  /// No description provided for @lzOriginEvent.
  ///
  /// In es, this message translates to:
  /// **'Evento · {place}'**
  String lzOriginEvent(String place);

  /// No description provided for @lzOriginWild.
  ///
  /// In es, this message translates to:
  /// **'{species} en {place}'**
  String lzOriginWild(String place, String species);

  /// No description provided for @lzSrcEgg.
  ///
  /// In es, this message translates to:
  /// **'Huevo'**
  String get lzSrcEgg;

  /// No description provided for @lzSrcWild.
  ///
  /// In es, this message translates to:
  /// **'Salvaje'**
  String get lzSrcWild;

  /// No description provided for @lzSrcStatic.
  ///
  /// In es, this message translates to:
  /// **'Encuentro fijo'**
  String get lzSrcStatic;

  /// No description provided for @lzSrcEvent.
  ///
  /// In es, this message translates to:
  /// **'Evento'**
  String get lzSrcEvent;

  /// No description provided for @lzSrcGift.
  ///
  /// In es, this message translates to:
  /// **'Regalo'**
  String get lzSrcGift;

  /// No description provided for @lzSrcTrade.
  ///
  /// In es, this message translates to:
  /// **'Intercambio'**
  String get lzSrcTrade;

  /// No description provided for @lzNoteSaved.
  ///
  /// In es, this message translates to:
  /// **'Legalizado: {name}'**
  String lzNoteSaved(String name);

  /// No description provided for @lzDetailsTitle.
  ///
  /// In es, this message translates to:
  /// **'Qué falla ahora'**
  String get lzDetailsTitle;

  /// No description provided for @csEntry.
  ///
  /// In es, this message translates to:
  /// **'Crear desde un set de Showdown'**
  String get csEntry;

  /// No description provided for @csEntryDesc.
  ///
  /// In es, this message translates to:
  /// **'Un Pokémon legal para este juego, con tu entrenador'**
  String get csEntryDesc;

  /// No description provided for @csTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo desde set'**
  String get csTitle;

  /// No description provided for @csPaste.
  ///
  /// In es, this message translates to:
  /// **'Pegar'**
  String get csPaste;

  /// No description provided for @csTeams.
  ///
  /// In es, this message translates to:
  /// **'Mis equipos'**
  String get csTeams;

  /// No description provided for @csHint.
  ///
  /// In es, this message translates to:
  /// **'Pega un set de Showdown (o varios)…'**
  String get csHint;

  /// No description provided for @csHintBody.
  ///
  /// In es, this message translates to:
  /// **'Arma un Pokémon legal para el juego de esta partida (nivel del set, entrenador de la partida) con un encuentro real. Nada se pone en la caja hasta que lo pidas.'**
  String get csHintBody;

  /// No description provided for @csBuild.
  ///
  /// In es, this message translates to:
  /// **'Construir'**
  String get csBuild;

  /// No description provided for @csPlace.
  ///
  /// In es, this message translates to:
  /// **'Poner en {box}'**
  String csPlace(String box);

  /// No description provided for @csPlaceMany.
  ///
  /// In es, this message translates to:
  /// **'Poner {n} Pokémon desde {box}'**
  String csPlaceMany(String box, int n);

  /// No description provided for @csNoRoom.
  ///
  /// In es, this message translates to:
  /// **'No hay huecos libres en las cajas.'**
  String get csNoRoom;

  /// No description provided for @csLegalIn.
  ///
  /// In es, this message translates to:
  /// **'Legal en {game}'**
  String csLegalIn(String game);

  /// No description provided for @csNotLegal.
  ///
  /// In es, this message translates to:
  /// **'No es posible tal cual en {game}'**
  String csNotLegal(String game);

  /// No description provided for @csClosest.
  ///
  /// In es, this message translates to:
  /// **'La opción legal más cercana'**
  String get csClosest;

  /// No description provided for @csPick.
  ///
  /// In es, this message translates to:
  /// **'Elige cómo hacerlo legal'**
  String get csPick;

  /// No description provided for @csSkip.
  ///
  /// In es, this message translates to:
  /// **'No crear este'**
  String get csSkip;

  /// No description provided for @csNoTeams.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes equipos. Créalos en Competitivo → Equipos.'**
  String get csNoTeams;

  /// No description provided for @csTeamEmpty.
  ///
  /// In es, this message translates to:
  /// **'Equipo vacío'**
  String get csTeamEmpty;

  /// No description provided for @csTeamMembers.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 miembro} other{{n} miembros}}'**
  String csTeamMembers(int n);

  /// No description provided for @csPlaced.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 Pokémon creado y puesto en la caja.} other{{n} Pokémon creados y puestos en las cajas.}}'**
  String csPlaced(int n);

  /// No description provided for @csNothing.
  ///
  /// In es, this message translates to:
  /// **'Escribe o pega un set para empezar.'**
  String get csNothing;

  /// No description provided for @csLevelOrigin.
  ///
  /// In es, this message translates to:
  /// **'Nv. {level} · {origin}'**
  String csLevelOrigin(String level, String origin);

  /// No description provided for @csReadOnly.
  ///
  /// In es, this message translates to:
  /// **'Esta copia es de solo lectura.'**
  String get csReadOnly;

  /// No description provided for @csSource.
  ///
  /// In es, this message translates to:
  /// **'Origen'**
  String get csSource;

  /// No description provided for @editCreatedFromSet.
  ///
  /// In es, this message translates to:
  /// **'Creado desde un set de Showdown'**
  String get editCreatedFromSet;

  /// No description provided for @editLegalized.
  ///
  /// In es, this message translates to:
  /// **'Legalizado'**
  String get editLegalized;

  /// No description provided for @colTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu colección'**
  String get colTitle;

  /// No description provided for @colSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Banco, variantes, Living Dex y Salón de la Fama con todas tus partidas.'**
  String get colSubtitle;

  /// No description provided for @colEntry.
  ///
  /// In es, this message translates to:
  /// **'Colección'**
  String get colEntry;

  /// No description provided for @colBank.
  ///
  /// In es, this message translates to:
  /// **'Banco de Pokémon'**
  String get colBank;

  /// No description provided for @colBankDesc.
  ///
  /// In es, this message translates to:
  /// **'Cajas sin límite y con nombre, guardadas en el Arca.'**
  String get colBankDesc;

  /// No description provided for @colVariants.
  ///
  /// In es, this message translates to:
  /// **'Variantes vinculadas'**
  String get colVariants;

  /// No description provided for @colVariantsDesc.
  ///
  /// In es, this message translates to:
  /// **'El mismo Pokémon en varias partidas, sincronizado cuando tú lo pides.'**
  String get colVariantsDesc;

  /// No description provided for @colLivingDex.
  ///
  /// In es, this message translates to:
  /// **'Living Dex con lo que tienes'**
  String get colLivingDex;

  /// No description provided for @colLivingDexDesc.
  ///
  /// In es, this message translates to:
  /// **'Ordena una caja por Pokédex con tus Pokémon reales.'**
  String get colLivingDexDesc;

  /// No description provided for @colHof.
  ///
  /// In es, this message translates to:
  /// **'Salón de la Fama'**
  String get colHof;

  /// No description provided for @colHofDesc.
  ///
  /// In es, this message translates to:
  /// **'Todos tus equipos campeones, en una línea de tiempo.'**
  String get colHofDesc;

  /// No description provided for @bankTitle.
  ///
  /// In es, this message translates to:
  /// **'Banco'**
  String get bankTitle;

  /// No description provided for @bankSubtitle.
  ///
  /// In es, this message translates to:
  /// **'{n} Pokémon en {boxes} cajas'**
  String bankSubtitle(String boxes, int n);

  /// No description provided for @bankNoFolder.
  ///
  /// In es, this message translates to:
  /// **'Elige una carpeta del Arca para usar el Banco.'**
  String get bankNoFolder;

  /// No description provided for @bankNetworkNote.
  ///
  /// In es, this message translates to:
  /// **'El Arca está en una carpeta de red de solo lectura: el Banco no se puede cambiar.'**
  String get bankNetworkNote;

  /// No description provided for @bankNewBox.
  ///
  /// In es, this message translates to:
  /// **'Caja nueva'**
  String get bankNewBox;

  /// No description provided for @bankBoxName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la caja'**
  String get bankBoxName;

  /// No description provided for @bankDefaultBox.
  ///
  /// In es, this message translates to:
  /// **'Caja {n}'**
  String bankDefaultBox(int n);

  /// No description provided for @bankRename.
  ///
  /// In es, this message translates to:
  /// **'Renombrar'**
  String get bankRename;

  /// No description provided for @bankDeleteBox.
  ///
  /// In es, this message translates to:
  /// **'Eliminar caja vacía'**
  String get bankDeleteBox;

  /// No description provided for @bankDeleteOnlyEmpty.
  ///
  /// In es, this message translates to:
  /// **'Solo se puede eliminar una caja vacía.'**
  String get bankDeleteOnlyEmpty;

  /// No description provided for @bankBoxDeleted.
  ///
  /// In es, this message translates to:
  /// **'Caja eliminada (apartada en la cuarentena del Arca).'**
  String get bankBoxDeleted;

  /// No description provided for @bankEmptyBox.
  ///
  /// In es, this message translates to:
  /// **'Caja vacía. Trae Pokémon de una partida.'**
  String get bankEmptyBox;

  /// No description provided for @bankBringTitle.
  ///
  /// In es, this message translates to:
  /// **'Llevar a / traer de'**
  String get bankBringTitle;

  /// No description provided for @bankBring.
  ///
  /// In es, this message translates to:
  /// **'Traer de una partida'**
  String get bankBring;

  /// No description provided for @bankSend.
  ///
  /// In es, this message translates to:
  /// **'Sacar a una partida'**
  String get bankSend;

  /// No description provided for @bankSelected.
  ///
  /// In es, this message translates to:
  /// **'{n} seleccionados'**
  String bankSelected(int n);

  /// No description provided for @bankFootnote.
  ///
  /// In es, this message translates to:
  /// **'Cajas sin límite y con nombre, guardadas en Arca/Bank/. Al sacar un Pokémon a una partida se usan las mismas reglas de transferencia y legalidad que ya tiene la app. Las partidas solo cambian con una copia nueva.'**
  String get bankFootnote;

  /// No description provided for @bankUnreadable.
  ///
  /// In es, this message translates to:
  /// **'{n} archivos del Banco no se pudieron leer y no se tocan.'**
  String bankUnreadable(int n);

  /// No description provided for @bankNewer.
  ///
  /// In es, this message translates to:
  /// **'{n} cajas son de una versión más nueva de la app: no se muestran ni se tocan.'**
  String bankNewer(int n);

  /// No description provided for @bankPickSave.
  ///
  /// In es, this message translates to:
  /// **'Elige la partida'**
  String get bankPickSave;

  /// No description provided for @bankPickPokemon.
  ///
  /// In es, this message translates to:
  /// **'Elige los Pokémon'**
  String get bankPickPokemon;

  /// No description provided for @bankMoveMode.
  ///
  /// In es, this message translates to:
  /// **'Mover (se quitan de la partida)'**
  String get bankMoveMode;

  /// No description provided for @bankCopyMode.
  ///
  /// In es, this message translates to:
  /// **'Copiar'**
  String get bankCopyMode;

  /// No description provided for @bankPreview.
  ///
  /// In es, this message translates to:
  /// **'Vista previa'**
  String get bankPreview;

  /// No description provided for @bankReady.
  ///
  /// In es, this message translates to:
  /// **'{n} listos'**
  String bankReady(int n);

  /// No description provided for @bankSkipped.
  ///
  /// In es, this message translates to:
  /// **'{n} no se pueden mover'**
  String bankSkipped(int n);

  /// No description provided for @bankToBank.
  ///
  /// In es, this message translates to:
  /// **'{n} Pokémon al Banco'**
  String bankToBank(int n);

  /// No description provided for @bankFromBank.
  ///
  /// In es, this message translates to:
  /// **'{n} Pokémon del Banco'**
  String bankFromBank(int n);

  /// No description provided for @bankConfirmIn.
  ///
  /// In es, this message translates to:
  /// **'Llevar al Banco'**
  String get bankConfirmIn;

  /// No description provided for @bankConfirmOut.
  ///
  /// In es, this message translates to:
  /// **'Sacar a la partida'**
  String get bankConfirmOut;

  /// No description provided for @bankDoneIn.
  ///
  /// In es, this message translates to:
  /// **'{n} Pokémon en el Banco.'**
  String bankDoneIn(int n);

  /// No description provided for @bankDoneOut.
  ///
  /// In es, this message translates to:
  /// **'{n} Pokémon en {game}.'**
  String bankDoneOut(String game, int n);

  /// No description provided for @bankFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar: {error}'**
  String bankFailed(String error);

  /// No description provided for @bankNoteIn.
  ///
  /// In es, this message translates to:
  /// **'Pokémon llevados al Banco: {n}'**
  String bankNoteIn(int n);

  /// No description provided for @bankNoteOut.
  ///
  /// In es, this message translates to:
  /// **'Pokémon sacados del Banco: {n}'**
  String bankNoteOut(int n);

  /// No description provided for @bankSkipLocked.
  ///
  /// In es, this message translates to:
  /// **'hueco bloqueado'**
  String get bankSkipLocked;

  /// No description provided for @bankSkipLastParty.
  ///
  /// In es, this message translates to:
  /// **'el último del equipo'**
  String get bankSkipLastParty;

  /// No description provided for @bankSkipUnsupported.
  ///
  /// In es, this message translates to:
  /// **'el Banco no lo guarda'**
  String get bankSkipUnsupported;

  /// No description provided for @bankSkipBlocked.
  ///
  /// In es, this message translates to:
  /// **'no se puede llevar a este juego'**
  String get bankSkipBlocked;

  /// No description provided for @bankSkipIllegal.
  ///
  /// In es, this message translates to:
  /// **'no pasaría el validador de legalidad'**
  String get bankSkipIllegal;

  /// No description provided for @bankSkipNoSpace.
  ///
  /// In es, this message translates to:
  /// **'sin hueco en la partida'**
  String get bankSkipNoSpace;

  /// No description provided for @bankSkipItemLoss.
  ///
  /// In es, this message translates to:
  /// **'perdería el objeto que lleva'**
  String get bankSkipItemLoss;

  /// No description provided for @bankAllowItemLoss.
  ///
  /// In es, this message translates to:
  /// **'Permitir que pierdan su objeto'**
  String get bankAllowItemLoss;

  /// No description provided for @bankCloneWarn.
  ///
  /// In es, this message translates to:
  /// **'Algunos ya tienen rastreador de HOME: copiarlos crea clones.'**
  String get bankCloneWarn;

  /// No description provided for @bankHomeWarn.
  ///
  /// In es, this message translates to:
  /// **'La ruta pasa por HOME: el rastreador lo genera la app, no HOME.'**
  String get bankHomeWarn;

  /// No description provided for @bankSelectionAction.
  ///
  /// In es, this message translates to:
  /// **'Banco'**
  String get bankSelectionAction;

  /// No description provided for @bankDestPickFirst.
  ///
  /// In es, this message translates to:
  /// **'Elige la partida de destino'**
  String get bankDestPickFirst;

  /// No description provided for @bankNoSaves.
  ///
  /// In es, this message translates to:
  /// **'No hay partidas en el Arca.'**
  String get bankNoSaves;

  /// No description provided for @bankReadOnlySave.
  ///
  /// In es, this message translates to:
  /// **'Esta partida no admite cambios en sus cajas.'**
  String get bankReadOnlySave;

  /// No description provided for @varTitle.
  ///
  /// In es, this message translates to:
  /// **'Variantes vinculadas'**
  String get varTitle;

  /// No description provided for @varSubtitle.
  ///
  /// In es, this message translates to:
  /// **'El mismo Pokémon (mismo PID/EC y entrenador original) en varias partidas o en el Banco.'**
  String get varSubtitle;

  /// No description provided for @varEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay Pokémon repetidos entre tus partidas y el Banco.'**
  String get varEmpty;

  /// No description provided for @varScanning.
  ///
  /// In es, this message translates to:
  /// **'Buscando el mismo Pokémon en todas tus partidas…'**
  String get varScanning;

  /// No description provided for @varSameIn.
  ///
  /// In es, this message translates to:
  /// **'Mismo Pokémon en {n} lugares'**
  String varSameIn(int n);

  /// No description provided for @varVersions.
  ///
  /// In es, this message translates to:
  /// **'Versiones'**
  String get varVersions;

  /// No description provided for @varOrigin.
  ///
  /// In es, this message translates to:
  /// **'Nv. {level}'**
  String varOrigin(String level);

  /// No description provided for @varUpToDate.
  ///
  /// In es, this message translates to:
  /// **'Al día'**
  String get varUpToDate;

  /// No description provided for @varMissing.
  ///
  /// In es, this message translates to:
  /// **'Le falta: {what}'**
  String varMissing(String what);

  /// No description provided for @varUpdateAll.
  ///
  /// In es, this message translates to:
  /// **'Actualizar las demás versiones'**
  String get varUpdateAll;

  /// No description provided for @varPreview.
  ///
  /// In es, this message translates to:
  /// **'Vista previa de los cambios'**
  String get varPreview;

  /// No description provided for @varNothing.
  ///
  /// In es, this message translates to:
  /// **'No hay nada que pasar: todas las versiones están al día.'**
  String get varNothing;

  /// No description provided for @varApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar los cambios'**
  String get varApply;

  /// No description provided for @varFieldLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel'**
  String get varFieldLevel;

  /// No description provided for @varFieldEvs.
  ///
  /// In es, this message translates to:
  /// **'EVs'**
  String get varFieldEvs;

  /// No description provided for @varFieldRibbons.
  ///
  /// In es, this message translates to:
  /// **'Cintas'**
  String get varFieldRibbons;

  /// No description provided for @varFieldContest.
  ///
  /// In es, this message translates to:
  /// **'Concurso'**
  String get varFieldContest;

  /// No description provided for @varSkipLegality.
  ///
  /// In es, this message translates to:
  /// **'no se pasa: lo dejaría ilegal'**
  String get varSkipLegality;

  /// No description provided for @varSkipFormat.
  ///
  /// In es, this message translates to:
  /// **'no se pasa: este formato no lo guarda'**
  String get varSkipFormat;

  /// No description provided for @varFoot.
  ///
  /// In es, this message translates to:
  /// **'Lo que gana en una partida (experiencia, EVs, cintas, concursos de Gen 3/4) se pasa a sus otras versiones con vista previa. Solo si el resultado sigue siendo legal; nunca hacia una generación anterior si lo dejaría ilegal. Gen 1 y 2 no tienen PID y no se vinculan.'**
  String get varFoot;

  /// No description provided for @varDone.
  ///
  /// In es, this message translates to:
  /// **'{n} versiones actualizadas.'**
  String varDone(int n);

  /// No description provided for @varNote.
  ///
  /// In es, this message translates to:
  /// **'Variantes vinculadas: {n} Pokémon actualizados'**
  String varNote(int n);

  /// No description provided for @varInBank.
  ///
  /// In es, this message translates to:
  /// **'Banco · {box}'**
  String varInBank(String box);

  /// No description provided for @varLatestOnly.
  ///
  /// In es, this message translates to:
  /// **'Se usa la última copia de cada partida.'**
  String get varLatestOnly;

  /// No description provided for @oldTitle.
  ///
  /// In es, this message translates to:
  /// **'Living Dex con lo que tienes'**
  String get oldTitle;

  /// No description provided for @oldIntro.
  ///
  /// In es, this message translates to:
  /// **'Ordena una caja por número de Pokédex con tus Pokémon reales del Banco y de otras partidas. No crea ninguno y no escribe nada hasta que confirmes.'**
  String get oldIntro;

  /// No description provided for @oldPickTarget.
  ///
  /// In es, this message translates to:
  /// **'Partida de destino'**
  String get oldPickTarget;

  /// No description provided for @oldStartBox.
  ///
  /// In es, this message translates to:
  /// **'Empezar en la caja'**
  String get oldStartBox;

  /// No description provided for @oldWorking.
  ///
  /// In es, this message translates to:
  /// **'Buscando entre tus Pokémon…'**
  String get oldWorking;

  /// No description provided for @oldDexOf.
  ///
  /// In es, this message translates to:
  /// **'/ {total} · Pokédex Nacional · {game}'**
  String oldDexOf(String game, String total);

  /// No description provided for @oldExcluded.
  ///
  /// In es, this message translates to:
  /// **'No cuenta {n, plural, =1{1 especie que no se puede conseguir} other{{n} especies que no se pueden conseguir}} en este juego (eventos, versión contraria…).'**
  String oldExcluded(int n);

  /// No description provided for @oldPlan.
  ///
  /// In es, this message translates to:
  /// **'Plan propuesto'**
  String get oldPlan;

  /// No description provided for @oldFetch.
  ///
  /// In es, this message translates to:
  /// **'Traer {n} Pokémon'**
  String oldFetch(int n);

  /// No description provided for @oldFetchFrom.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{desde el Banco y 1 partida} other{desde el Banco y {n} partidas}}'**
  String oldFetchFrom(int n);

  /// No description provided for @oldFetchFromSaves.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{desde 1 partida} other{desde {n} partidas}}'**
  String oldFetchFromSaves(int n);

  /// No description provided for @oldFetchFromBank.
  ///
  /// In es, this message translates to:
  /// **'desde el Banco'**
  String get oldFetchFromBank;

  /// No description provided for @oldEvolve.
  ///
  /// In es, this message translates to:
  /// **'Evolucionar {n} por intercambio'**
  String oldEvolve(int n);

  /// No description provided for @oldEvolveDesc.
  ///
  /// In es, this message translates to:
  /// **'con la función de la 2.5'**
  String get oldEvolveDesc;

  /// No description provided for @oldMissing.
  ///
  /// In es, this message translates to:
  /// **'Faltan {n}'**
  String oldMissing(int n);

  /// No description provided for @oldMissingDesc.
  ///
  /// In es, this message translates to:
  /// **'no los tienes en ninguna partida'**
  String get oldMissingDesc;

  /// No description provided for @oldKept.
  ///
  /// In es, this message translates to:
  /// **'{n} ya están en su sitio'**
  String oldKept(int n);

  /// No description provided for @oldRelocated.
  ///
  /// In es, this message translates to:
  /// **'Se apartan {n} que estorban'**
  String oldRelocated(int n);

  /// No description provided for @oldReview.
  ///
  /// In es, this message translates to:
  /// **'Revisar y aplicar'**
  String get oldReview;

  /// No description provided for @oldFoot.
  ///
  /// In es, this message translates to:
  /// **'Solo usa Pokémon reales tuyos; no genera ninguno. No escribe nada hasta que confirmes.'**
  String get oldFoot;

  /// No description provided for @oldNothing.
  ///
  /// In es, this message translates to:
  /// **'No hay nada que mover: no tienes más Pokémon de este Pokédex fuera del destino.'**
  String get oldNothing;

  /// No description provided for @oldConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Aplicar el plan?'**
  String get oldConfirmTitle;

  /// No description provided for @oldConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Se escribirá una copia nueva de {saves} partidas y del Banco. Los originales siguen en el historial.'**
  String oldConfirmBody(String saves);

  /// No description provided for @oldDone.
  ///
  /// In es, this message translates to:
  /// **'{n} Pokémon colocados en {game}.'**
  String oldDone(String game, int n);

  /// No description provided for @oldNote.
  ///
  /// In es, this message translates to:
  /// **'Living Dex con lo que tienes: {n} Pokémon'**
  String oldNote(int n);

  /// No description provided for @oldNoRoom.
  ///
  /// In es, this message translates to:
  /// **'sin sitio en las cajas'**
  String get oldNoRoom;

  /// No description provided for @oldCannotMove.
  ///
  /// In es, this message translates to:
  /// **'lo tienes, pero no se puede llevar (generación o legalidad)'**
  String get oldCannotMove;

  /// No description provided for @oldNotOwned.
  ///
  /// In es, this message translates to:
  /// **'no lo tienes'**
  String get oldNotOwned;

  /// No description provided for @oldLosesItem.
  ///
  /// In es, this message translates to:
  /// **'{n} perderían su objeto al salir del Banco'**
  String oldLosesItem(int n);

  /// No description provided for @oldUnsupported.
  ///
  /// In es, this message translates to:
  /// **'Este juego no tiene Living Dex.'**
  String get oldUnsupported;

  /// No description provided for @oldCompact.
  ///
  /// In es, this message translates to:
  /// **'Las cajas de Gen 1/2 no tienen huecos: se añaden en orden de Pokédex.'**
  String get oldCompact;

  /// No description provided for @hofTitle.
  ///
  /// In es, this message translates to:
  /// **'Salón de la Fama'**
  String get hofTitle;

  /// No description provided for @hofSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Los equipos campeones de todas tus partidas. Solo lectura.'**
  String get hofSubtitle;

  /// No description provided for @hofEmpty.
  ///
  /// In es, this message translates to:
  /// **'Ninguna de tus partidas guarda un Salón de la Fama (todavía).'**
  String get hofEmpty;

  /// No description provided for @hofScanning.
  ///
  /// In es, this message translates to:
  /// **'Leyendo el Salón de la Fama de tus partidas…'**
  String get hofScanning;

  /// No description provided for @hofTeam.
  ///
  /// In es, this message translates to:
  /// **'Campeonato {n}'**
  String hofTeam(int n);

  /// No description provided for @hofClears.
  ///
  /// In es, this message translates to:
  /// **'{n}.ª vez'**
  String hofClears(int n);

  /// No description provided for @hofNoDate.
  ///
  /// In es, this message translates to:
  /// **'Gen 3 no guarda la fecha'**
  String get hofNoDate;

  /// No description provided for @hofOt.
  ///
  /// In es, this message translates to:
  /// **'OT {name}'**
  String hofOt(String name);

  /// No description provided for @hofSupported.
  ///
  /// In es, this message translates to:
  /// **'Se lee de Gen 3 (Rubí/Zafiro/Esmeralda, Rojo Fuego/Verde Hoja) y Gen 6 (X/Y, Rubí Omega/Zafiro Alfa). Gen 4, 5, 7, 8 y 9 no se leen: no hay una fuente fiable del formato.'**
  String get hofSupported;

  /// No description provided for @hofMember.
  ///
  /// In es, this message translates to:
  /// **'{name} · Nv. {level}'**
  String hofMember(String level, String name);

  /// No description provided for @dayEntry.
  ///
  /// In es, this message translates to:
  /// **'Guardería y huevos'**
  String get dayEntry;

  /// No description provided for @dayTitle.
  ///
  /// In es, this message translates to:
  /// **'Guardería'**
  String get dayTitle;

  /// No description provided for @dayIntro.
  ///
  /// In es, this message translates to:
  /// **'Elige dos Pokémon de esta partida: se genera un huevo legal con las reglas de herencia de este juego. Nada se guarda hasta que guardes la copia.'**
  String get dayIntro;

  /// No description provided for @dayParent.
  ///
  /// In es, this message translates to:
  /// **'Padre {n}'**
  String dayParent(int n);

  /// No description provided for @dayPick.
  ///
  /// In es, this message translates to:
  /// **'Elegir un Pokémon'**
  String get dayPick;

  /// No description provided for @dayChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get dayChange;

  /// No description provided for @dayMake.
  ///
  /// In es, this message translates to:
  /// **'Generar huevo'**
  String get dayMake;

  /// No description provided for @dayMaking.
  ///
  /// In es, this message translates to:
  /// **'Generando el huevo…'**
  String get dayMaking;

  /// No description provided for @dayEggOf.
  ///
  /// In es, this message translates to:
  /// **'Huevo de {name}'**
  String dayEggOf(String name);

  /// No description provided for @dayLegal.
  ///
  /// In es, this message translates to:
  /// **'Legal'**
  String get dayLegal;

  /// No description provided for @dayChipNature.
  ///
  /// In es, this message translates to:
  /// **'Naturaleza {name}'**
  String dayChipNature(String name);

  /// No description provided for @dayChipNatureEver.
  ///
  /// In es, this message translates to:
  /// **'{name} (Piedra Eterna)'**
  String dayChipNatureEver(String name);

  /// No description provided for @dayChipIvs.
  ///
  /// In es, this message translates to:
  /// **'{n} IVs heredados'**
  String dayChipIvs(int n);

  /// No description provided for @dayChipMove.
  ///
  /// In es, this message translates to:
  /// **'{name} (huevo)'**
  String dayChipMove(String name);

  /// No description provided for @dayChipBall.
  ///
  /// In es, this message translates to:
  /// **'Ball de la madre'**
  String get dayChipBall;

  /// No description provided for @dayChipAbility.
  ///
  /// In es, this message translates to:
  /// **'Habilidad heredada'**
  String get dayChipAbility;

  /// No description provided for @dayPutParty.
  ///
  /// In es, this message translates to:
  /// **'Poner huevo en el equipo'**
  String get dayPutParty;

  /// No description provided for @dayPutBox.
  ///
  /// In es, this message translates to:
  /// **'Poner huevo en una caja'**
  String get dayPutBox;

  /// No description provided for @dayHatch.
  ///
  /// In es, this message translates to:
  /// **'Eclosionar ahora'**
  String get dayHatch;

  /// No description provided for @dayAdded.
  ///
  /// In es, this message translates to:
  /// **'{what} añadido en {where}. Guarda la copia desde la partida.'**
  String dayAdded(String what, String where);

  /// No description provided for @dayWhatEgg.
  ///
  /// In es, this message translates to:
  /// **'Huevo'**
  String get dayWhatEgg;

  /// No description provided for @dayWhatHatched.
  ///
  /// In es, this message translates to:
  /// **'Pokémon eclosionado'**
  String get dayWhatHatched;

  /// No description provided for @dayNoRoom.
  ///
  /// In es, this message translates to:
  /// **'No hay sitio en el equipo ni en las cajas.'**
  String get dayNoRoom;

  /// No description provided for @dayBlockUnsupported.
  ///
  /// In es, this message translates to:
  /// **'Este juego no tiene un generador de huevos fiable.'**
  String get dayBlockUnsupported;

  /// No description provided for @dayBlockInvalid.
  ///
  /// In es, this message translates to:
  /// **'Uno de los dos no sirve como padre (un huevo o una especie que el juego no tiene).'**
  String get dayBlockInvalid;

  /// No description provided for @dayBlockUndiscovered.
  ///
  /// In es, this message translates to:
  /// **'Uno de los dos no puede criar (grupo huevo Desconocido).'**
  String get dayBlockUndiscovered;

  /// No description provided for @dayBlockDitto.
  ///
  /// In es, this message translates to:
  /// **'Dos Ditto no pueden tener un huevo.'**
  String get dayBlockDitto;

  /// No description provided for @dayBlockSameGender.
  ///
  /// In es, this message translates to:
  /// **'Hace falta un macho y una hembra (o un Ditto).'**
  String get dayBlockSameGender;

  /// No description provided for @dayBlockGenderless.
  ///
  /// In es, this message translates to:
  /// **'Un Pokémon sin sexo solo cría con un Ditto.'**
  String get dayBlockGenderless;

  /// No description provided for @dayBlockNoGroup.
  ///
  /// In es, this message translates to:
  /// **'No comparten grupo huevo.'**
  String get dayBlockNoGroup;

  /// No description provided for @dayBlockSpecial.
  ///
  /// In es, this message translates to:
  /// **'La cría de esa especie tiene reglas especiales que no se generan.'**
  String get dayBlockSpecial;

  /// No description provided for @dayBlockIncense.
  ///
  /// In es, this message translates to:
  /// **'Hace falta que un padre lleve el incienso de la cría ({baby}); sin él sale otra especie con reglas que no se comprueban.'**
  String dayBlockIncense(String baby);

  /// No description provided for @dayBlockNoEncounter.
  ///
  /// In es, this message translates to:
  /// **'No hay un huevo de esa especie en este juego.'**
  String get dayBlockNoEncounter;

  /// No description provided for @dayBlockInheritance.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conservar la naturaleza heredada y seguir siendo legal.'**
  String get dayBlockInheritance;

  /// No description provided for @dayFoot.
  ///
  /// In es, this message translates to:
  /// **'Gen 3 a 9 (menos Let\'s Go, Leyendas Arceus y Z-A). El huevo sale de un encuentro de huevo real del juego y se comprueba con el validador. Se hereda como máximo un movimiento huevo.'**
  String get dayFoot;

  /// No description provided for @rngEntry.
  ///
  /// In es, this message translates to:
  /// **'RNG'**
  String get rngEntry;

  /// No description provided for @rngTitle.
  ///
  /// In es, this message translates to:
  /// **'RNG: naturaleza y PID'**
  String get rngTitle;

  /// No description provided for @rngPid.
  ///
  /// In es, this message translates to:
  /// **'PID'**
  String get rngPid;

  /// No description provided for @rngMethod.
  ///
  /// In es, this message translates to:
  /// **'Método'**
  String get rngMethod;

  /// No description provided for @rngSeed.
  ///
  /// In es, this message translates to:
  /// **'Semilla'**
  String get rngSeed;

  /// No description provided for @rngIvs.
  ///
  /// In es, this message translates to:
  /// **'IVs'**
  String get rngIvs;

  /// No description provided for @rngM1.
  ///
  /// In es, this message translates to:
  /// **'Método 1'**
  String get rngM1;

  /// No description provided for @rngM2.
  ///
  /// In es, this message translates to:
  /// **'Método 2'**
  String get rngM2;

  /// No description provided for @rngM3.
  ///
  /// In es, this message translates to:
  /// **'Método 3'**
  String get rngM3;

  /// No description provided for @rngM4.
  ///
  /// In es, this message translates to:
  /// **'Método 4'**
  String get rngM4;

  /// No description provided for @rngMNone.
  ///
  /// In es, this message translates to:
  /// **'Ninguno (no sale de una semilla)'**
  String get rngMNone;

  /// No description provided for @rngMEgg.
  ///
  /// In es, this message translates to:
  /// **'Huevo (el PID no sigue un método)'**
  String get rngMEgg;

  /// No description provided for @rngNature.
  ///
  /// In es, this message translates to:
  /// **'Cambiar naturaleza'**
  String get rngNature;

  /// No description provided for @rngApplyKeep.
  ///
  /// In es, this message translates to:
  /// **'Cambiar a {name}, mantener ★'**
  String rngApplyKeep(String name);

  /// No description provided for @rngApply.
  ///
  /// In es, this message translates to:
  /// **'Cambiar a {name}'**
  String rngApply(String name);

  /// No description provided for @rngIvsKept.
  ///
  /// In es, this message translates to:
  /// **'Los IVs no cambian.'**
  String get rngIvsKept;

  /// No description provided for @rngIvsChanged.
  ///
  /// In es, this message translates to:
  /// **'Con otra semilla del mismo método los IVs cambian: {from} → {to}.'**
  String rngIvsChanged(String from, String to);

  /// No description provided for @rngNote.
  ///
  /// In es, this message translates to:
  /// **'Naturaleza {name} · PID {pid}'**
  String rngNote(String name, String pid);

  /// No description provided for @rngBlockGen.
  ///
  /// In es, this message translates to:
  /// **'El RNG solo se trabaja en Gen 3 y 4.'**
  String get rngBlockGen;

  /// No description provided for @rngBlockFixed.
  ///
  /// In es, this message translates to:
  /// **'Su PID lo fija un evento o un huevo sin eclosionar.'**
  String get rngBlockFixed;

  /// No description provided for @rngBlockMethod.
  ///
  /// In es, this message translates to:
  /// **'Su PID no sigue el método 1, 2 ni 4: no hay forma de conservar el método.'**
  String get rngBlockMethod;

  /// No description provided for @rngBlockNoFrame.
  ///
  /// In es, this message translates to:
  /// **'No hay un PID real de ese método con esa naturaleza y el mismo variocolor, género y habilidad.'**
  String get rngBlockNoFrame;

  /// No description provided for @rngBlockIllegal.
  ///
  /// In es, this message translates to:
  /// **'Quedaría con avisos de legalidad.'**
  String get rngBlockIllegal;

  /// No description provided for @rngBlockSame.
  ///
  /// In es, this message translates to:
  /// **'Es la que tiene ahora.'**
  String get rngBlockSame;

  /// No description provided for @rngFoot.
  ///
  /// In es, this message translates to:
  /// **'Busca otro PID real del mismo método (Gen 3 y 4) con el mismo variocolor, género y habilidad. Las opciones tachadas no tienen uno.'**
  String get rngFoot;

  /// No description provided for @rngSearching.
  ///
  /// In es, this message translates to:
  /// **'Buscando fotogramas del RNG…'**
  String get rngSearching;

  /// No description provided for @qrShareTitle.
  ///
  /// In es, this message translates to:
  /// **'Compartir equipo'**
  String get qrShareTitle;

  /// No description provided for @qrShare.
  ///
  /// In es, this message translates to:
  /// **'Compartir por QR'**
  String get qrShare;

  /// No description provided for @qrTeamLine.
  ///
  /// In es, this message translates to:
  /// **'{n} Pokémon · sets de Showdown'**
  String qrTeamLine(int n);

  /// No description provided for @qrScan.
  ///
  /// In es, this message translates to:
  /// **'Escanear un QR'**
  String get qrScan;

  /// No description provided for @qrFromImage.
  ///
  /// In es, this message translates to:
  /// **'Elegir una imagen con el QR'**
  String get qrFromImage;

  /// No description provided for @qrScanTitle.
  ///
  /// In es, this message translates to:
  /// **'Escanear un equipo'**
  String get qrScanTitle;

  /// No description provided for @qrScanHint.
  ///
  /// In es, this message translates to:
  /// **'Apunta la cámara al código QR de un equipo.'**
  String get qrScanHint;

  /// No description provided for @qrNoCamera.
  ///
  /// In es, this message translates to:
  /// **'No hay cámara disponible aquí: elige una imagen que tenga el código.'**
  String get qrNoCamera;

  /// No description provided for @qrNotTeam.
  ///
  /// In es, this message translates to:
  /// **'Ese código no es un equipo de Showdown.'**
  String get qrNotTeam;

  /// No description provided for @qrNoCode.
  ///
  /// In es, this message translates to:
  /// **'No se encontró un código QR en esa imagen.'**
  String get qrNoCode;

  /// No description provided for @qrTooBig.
  ///
  /// In es, this message translates to:
  /// **'El equipo es demasiado grande para un QR: usa «Texto de Showdown».'**
  String get qrTooBig;

  /// No description provided for @qrFound.
  ///
  /// In es, this message translates to:
  /// **'Equipo con {n} Pokémon'**
  String qrFound(int n);

  /// No description provided for @qrSaveTeam.
  ///
  /// In es, this message translates to:
  /// **'Guardar en Mis equipos'**
  String get qrSaveTeam;

  /// No description provided for @qrSaved.
  ///
  /// In es, this message translates to:
  /// **'Equipo guardado en Mis equipos.'**
  String get qrSaved;

  /// No description provided for @qrCreateHere.
  ///
  /// In es, this message translates to:
  /// **'Crear en la partida'**
  String get qrCreateHere;

  /// No description provided for @qrFoot.
  ///
  /// In es, this message translates to:
  /// **'El QR lleva el texto de Showdown del equipo (los largos van comprimidos). Al escanearlo se guarda en Mis equipos o se crea en una partida con «Crear desde un set».'**
  String get qrFoot;

  /// No description provided for @csQr.
  ///
  /// In es, this message translates to:
  /// **'QR'**
  String get csQr;

  /// No description provided for @csQrBody.
  ///
  /// In es, this message translates to:
  /// **'Escanea el QR de un equipo (con la cámara o desde una imagen) y se pasa al cuadro de texto para construirlo.'**
  String get csQrBody;

  /// No description provided for @nuzEntry.
  ///
  /// In es, this message translates to:
  /// **'Nuzlocke y dónde atrapar'**
  String get nuzEntry;

  /// No description provided for @nuzTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuzlocke'**
  String get nuzTitle;

  /// No description provided for @nuzTabEnc.
  ///
  /// In es, this message translates to:
  /// **'Encuentros'**
  String get nuzTabEnc;

  /// No description provided for @nuzTabCatch.
  ///
  /// In es, this message translates to:
  /// **'Dónde atrapar'**
  String get nuzTabCatch;

  /// No description provided for @nuzIntro.
  ///
  /// In es, this message translates to:
  /// **'Lee la partida: el primer Pokémon capturado en cada lugar, según su lugar de encuentro. Los que estén en la caja que elijas cuentan como caídos. Solo lee: no cambia la partida.'**
  String get nuzIntro;

  /// No description provided for @nuzFaintedBox.
  ///
  /// In es, this message translates to:
  /// **'Caja de caídos'**
  String get nuzFaintedBox;

  /// No description provided for @nuzNoBox.
  ///
  /// In es, this message translates to:
  /// **'Ninguna'**
  String get nuzNoBox;

  /// No description provided for @nuzAlive.
  ///
  /// In es, this message translates to:
  /// **'{n} vivos'**
  String nuzAlive(int n);

  /// No description provided for @nuzDead.
  ///
  /// In es, this message translates to:
  /// **'{n} caídos'**
  String nuzDead(int n);

  /// No description provided for @nuzCaughtAlive.
  ///
  /// In es, this message translates to:
  /// **'Capturado · vivo'**
  String get nuzCaughtAlive;

  /// No description provided for @nuzCaughtDead.
  ///
  /// In es, this message translates to:
  /// **'Capturado · caído'**
  String get nuzCaughtDead;

  /// No description provided for @nuzNone.
  ///
  /// In es, this message translates to:
  /// **'Sin encuentro todavía'**
  String get nuzNone;

  /// No description provided for @nuzOpen.
  ///
  /// In es, this message translates to:
  /// **'Lugares sin encuentro ({n})'**
  String nuzOpen(int n);

  /// No description provided for @nuzEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay Pokémon capturados por ti en esta partida.'**
  String get nuzEmpty;

  /// No description provided for @nuzUnsupported.
  ///
  /// In es, this message translates to:
  /// **'El seguimiento del Nuzlocke usa el lugar de encuentro, que es fiable en Gen 3 a 7.'**
  String get nuzUnsupported;

  /// No description provided for @catchHint.
  ///
  /// In es, this message translates to:
  /// **'Busca una especie'**
  String get catchHint;

  /// No description provided for @catchNone.
  ///
  /// In es, this message translates to:
  /// **'No se encuentra de forma salvaje ni fija en este juego.'**
  String get catchNone;

  /// No description provided for @catchVia.
  ///
  /// In es, this message translates to:
  /// **'Se captura como {name} y se evoluciona.'**
  String catchVia(String name);

  /// No description provided for @catchLevel.
  ///
  /// In es, this message translates to:
  /// **'Nv. {n}'**
  String catchLevel(int n);

  /// No description provided for @catchLevels.
  ///
  /// In es, this message translates to:
  /// **'Nv. {min}–{max}'**
  String catchLevels(String max, String min);

  /// No description provided for @kindWild.
  ///
  /// In es, this message translates to:
  /// **'Salvaje'**
  String get kindWild;

  /// No description provided for @kindStatic.
  ///
  /// In es, this message translates to:
  /// **'Fijo'**
  String get kindStatic;

  /// No description provided for @kindGift.
  ///
  /// In es, this message translates to:
  /// **'Regalo'**
  String get kindGift;

  /// No description provided for @kindTrade.
  ///
  /// In es, this message translates to:
  /// **'Intercambio'**
  String get kindTrade;

  /// No description provided for @kindRaid.
  ///
  /// In es, this message translates to:
  /// **'Incursión'**
  String get kindRaid;

  /// No description provided for @catchFoot.
  ///
  /// In es, this message translates to:
  /// **'Rutas, tipo de encuentro y niveles de las tablas que usa el legalizador. El detalle (hierba, surf, caña) todavía no está en las tablas.'**
  String get catchFoot;

  /// No description provided for @wevEntry.
  ///
  /// In es, this message translates to:
  /// **'Eventos del mundo'**
  String get wevEntry;

  /// No description provided for @wevTitle.
  ///
  /// In es, this message translates to:
  /// **'Eventos del mundo'**
  String get wevTitle;

  /// No description provided for @wevIntro.
  ///
  /// In es, this message translates to:
  /// **'Arregla el reloj, ve los legendarios errantes y vuelve a activar encuentros únicos. Todo se guarda como copia nueva; los Pokémon los genera el juego al jugar.'**
  String get wevIntro;

  /// No description provided for @wevClock.
  ///
  /// In es, this message translates to:
  /// **'Reloj interno'**
  String get wevClock;

  /// No description provided for @wevRoamers.
  ///
  /// In es, this message translates to:
  /// **'Legendarios errantes'**
  String get wevRoamers;

  /// No description provided for @wevRoamerLine.
  ///
  /// In es, this message translates to:
  /// **'{name} · Nv. {level}'**
  String wevRoamerLine(String level, String name);

  /// No description provided for @wevRoamerInfo.
  ///
  /// In es, this message translates to:
  /// **'mapa {map} · PS {hp} · PID {pid}'**
  String wevRoamerInfo(String hp, String map, String pid);

  /// No description provided for @wevRoamerOff.
  ///
  /// In es, this message translates to:
  /// **'Aún no ha empezado a vagar'**
  String get wevRoamerOff;

  /// No description provided for @wevRoamerOn.
  ///
  /// In es, this message translates to:
  /// **'Vagando'**
  String get wevRoamerOn;

  /// No description provided for @wevRoamersNone.
  ///
  /// In es, this message translates to:
  /// **'No hay errantes en este save todavía.'**
  String get wevRoamersNone;

  /// No description provided for @wevStatic.
  ///
  /// In es, this message translates to:
  /// **'Encuentros fijos que se pueden repetir'**
  String get wevStatic;

  /// No description provided for @wevOfficial.
  ///
  /// In es, this message translates to:
  /// **'Eventos oficiales'**
  String get wevOfficial;

  /// No description provided for @wevApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get wevApply;

  /// No description provided for @wevDone.
  ///
  /// In es, this message translates to:
  /// **'Aplicado'**
  String get wevDone;

  /// No description provided for @wevApplied.
  ///
  /// In es, this message translates to:
  /// **'{title}: aplicado. Guarda la copia desde la partida.'**
  String wevApplied(String title);

  /// No description provided for @wevFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo aplicar «{title}» en esta partida.'**
  String wevFailed(String title);

  /// No description provided for @wevNone.
  ///
  /// In es, this message translates to:
  /// **'Esta partida no tiene eventos del mundo que se puedan aplicar de forma fiable.'**
  String get wevNone;

  /// No description provided for @wevFoot.
  ///
  /// In es, this message translates to:
  /// **'Cada acción solo se ofrece si las flags de este save tienen el nombre que PKHeX les da. Los errantes de Gen 4 son de solo lectura (el mapa se muestra como número).'**
  String get wevFoot;

  /// No description provided for @gtNotWritable.
  ///
  /// In es, this message translates to:
  /// **'Esta copia es de solo lectura: se puede mirar, no cambiar.'**
  String get gtNotWritable;

  /// No description provided for @rngBlockWild4.
  ///
  /// In es, this message translates to:
  /// **'Es un salvaje de Gen 4: PKHeX comprueba que el fotograma encaje con la ranura y el nivel del encuentro y eso no se puede reproducir. Los fijos y regalos de Gen 4 y todos los de Gen 3 sí.'**
  String get rngBlockWild4;

  /// No description provided for @wevAlready.
  ///
  /// In es, this message translates to:
  /// **'Ya está así'**
  String get wevAlready;

  /// No description provided for @compBoosterEnergy.
  ///
  /// In es, this message translates to:
  /// **'Energía Potenciadora'**
  String get compBoosterEnergy;

  /// No description provided for @compSlowStart.
  ///
  /// In es, this message translates to:
  /// **'Inicio Lento activo'**
  String get compSlowStart;

  /// No description provided for @tcgModeChampions.
  ///
  /// In es, this message translates to:
  /// **'Champions'**
  String get tcgModeChampions;

  /// No description provided for @tcgModeChampionsFull.
  ///
  /// In es, this message translates to:
  /// **'Pokémon Champions'**
  String get tcgModeChampionsFull;

  /// No description provided for @tcgModeTcg.
  ///
  /// In es, this message translates to:
  /// **'TCG'**
  String get tcgModeTcg;

  /// No description provided for @tcgModeTcgFull.
  ///
  /// In es, this message translates to:
  /// **'Pokémon TCG'**
  String get tcgModeTcgFull;

  /// No description provided for @tcgModeLabel.
  ///
  /// In es, this message translates to:
  /// **'Tipo de combate'**
  String get tcgModeLabel;

  /// No description provided for @tcgTabTop.
  ///
  /// In es, this message translates to:
  /// **'Top'**
  String get tcgTabTop;

  /// No description provided for @tcgTabWinners.
  ///
  /// In es, this message translates to:
  /// **'Ganadores'**
  String get tcgTabWinners;

  /// No description provided for @tcgTournaments.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 torneo} other{{count} torneos}}'**
  String tcgTournaments(int count);

  /// No description provided for @tcgDecks.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 mazo} other{{count} mazos}}'**
  String tcgDecks(int count);

  /// No description provided for @tcgPlayers.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 jugador} other{{count} jugadores}}'**
  String tcgPlayers(int count);

  /// No description provided for @tcgCards.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 carta} other{{count} cartas}}'**
  String tcgCards(int count);

  /// No description provided for @tcgHeaderLine.
  ///
  /// In es, this message translates to:
  /// **'Estándar · {tournaments}, {range} · {decks}'**
  String tcgHeaderLine(String tournaments, String range, String decks);

  /// No description provided for @tcgSourceLine.
  ///
  /// In es, this message translates to:
  /// **'Fuente: Limitless · Cartas: TCGdex · Torneos de {minPlayers} jugadores o más'**
  String tcgSourceLine(int minPlayers);

  /// No description provided for @tcgUpdated.
  ///
  /// In es, this message translates to:
  /// **'Datos del {date}'**
  String tcgUpdated(String date);

  /// No description provided for @tcgUpdateFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar: se muestran los últimos datos.'**
  String get tcgUpdateFailed;

  /// No description provided for @tcgDeckStats.
  ///
  /// In es, this message translates to:
  /// **'{decks} · gana {win}'**
  String tcgDeckStats(String decks, String win);

  /// No description provided for @tcgNoList.
  ///
  /// In es, this message translates to:
  /// **'Sin lista reciente'**
  String get tcgNoList;

  /// No description provided for @tcgViewAll.
  ///
  /// In es, this message translates to:
  /// **'Ver todos'**
  String get tcgViewAll;

  /// No description provided for @tcgViewLess.
  ///
  /// In es, this message translates to:
  /// **'Ver menos'**
  String get tcgViewLess;

  /// No description provided for @tcgWinnersIntro.
  ///
  /// In es, this message translates to:
  /// **'Torneos recientes y el mazo que ganó cada uno.'**
  String get tcgWinnersIntro;

  /// No description provided for @tcgWinnerMeta.
  ///
  /// In es, this message translates to:
  /// **'{players} · {date} · récord {record}'**
  String tcgWinnerMeta(String players, String date, String record);

  /// No description provided for @tcgNoData.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay datos de mazos. Se descargan solos cuando hay conexión.'**
  String get tcgNoData;

  /// No description provided for @tcgDeckNotFound.
  ///
  /// In es, this message translates to:
  /// **'Este mazo ya no está en los datos.'**
  String get tcgDeckNotFound;

  /// No description provided for @tcgRecordFull.
  ///
  /// In es, this message translates to:
  /// **'{wins, plural, =1{1 ganada} other{{wins} ganadas}}, {losses, plural, =1{1 perdida} other{{losses} perdidas}}, {ties, plural, =1{1 empate} other{{ties} empates}}'**
  String tcgRecordFull(int wins, int losses, int ties);

  /// No description provided for @tcgPlacingOf.
  ///
  /// In es, this message translates to:
  /// **'{place} de {players}'**
  String tcgPlacingOf(String place, int players);

  /// No description provided for @tcgLegalStandard.
  ///
  /// In es, this message translates to:
  /// **'Legal en Estándar · {total}'**
  String tcgLegalStandard(String total);

  /// No description provided for @tcgNotLegal.
  ///
  /// In es, this message translates to:
  /// **'No legal en Estándar · {total}'**
  String tcgNotLegal(String total);

  /// No description provided for @tcgSectionPokemon.
  ///
  /// In es, this message translates to:
  /// **'Pokémon'**
  String get tcgSectionPokemon;

  /// No description provided for @tcgSectionTrainer.
  ///
  /// In es, this message translates to:
  /// **'Entrenador'**
  String get tcgSectionTrainer;

  /// No description provided for @tcgSectionEnergy.
  ///
  /// In es, this message translates to:
  /// **'Energía'**
  String get tcgSectionEnergy;

  /// No description provided for @tcgCopyList.
  ///
  /// In es, this message translates to:
  /// **'Copiar lista'**
  String get tcgCopyList;

  /// No description provided for @tcgCopyHint.
  ///
  /// In es, this message translates to:
  /// **'En el formato de texto que importa TCG Live (nombres en inglés).'**
  String get tcgCopyHint;

  /// No description provided for @tcgListCopied.
  ///
  /// In es, this message translates to:
  /// **'Lista copiada: pégala en TCG Live (Importar mazo).'**
  String get tcgListCopied;

  /// No description provided for @tcgCardCopies.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 copia} other{{count} copias}}'**
  String tcgCardCopies(int count);

  /// No description provided for @tcgCardLabel.
  ///
  /// In es, this message translates to:
  /// **'{name}, {copies}'**
  String tcgCardLabel(String name, String copies);

  /// No description provided for @tcgImageLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando imagen'**
  String get tcgImageLoading;

  /// No description provided for @tcgImageOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión'**
  String get tcgImageOffline;

  /// No description provided for @tcgImageMissing.
  ///
  /// In es, this message translates to:
  /// **'Sin imagen'**
  String get tcgImageMissing;

  /// No description provided for @tcgImageRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get tcgImageRetry;

  /// No description provided for @tcgImageOtherPrint.
  ///
  /// In es, this message translates to:
  /// **'Imagen de otra impresión de esta carta.'**
  String get tcgImageOtherPrint;

  /// No description provided for @tcgImageOfflineHint.
  ///
  /// In es, this message translates to:
  /// **'Las imágenes se descargan al verlas: sin conexión no se pueden mostrar.'**
  String get tcgImageOfflineHint;

  /// No description provided for @tcgCardClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get tcgCardClose;

  /// No description provided for @tcgHp.
  ///
  /// In es, this message translates to:
  /// **'PS {hp}'**
  String tcgHp(int hp);

  /// No description provided for @tcgAttacks.
  ///
  /// In es, this message translates to:
  /// **'Ataques'**
  String get tcgAttacks;

  /// No description provided for @tcgAbilities.
  ///
  /// In es, this message translates to:
  /// **'Habilidades'**
  String get tcgAbilities;

  /// No description provided for @tcgWeakness.
  ///
  /// In es, this message translates to:
  /// **'Debilidad'**
  String get tcgWeakness;

  /// No description provided for @tcgResistance.
  ///
  /// In es, this message translates to:
  /// **'Resistencia'**
  String get tcgResistance;

  /// No description provided for @tcgRetreat.
  ///
  /// In es, this message translates to:
  /// **'Coste de retirada'**
  String get tcgRetreat;

  /// No description provided for @tcgEvolvesFrom.
  ///
  /// In es, this message translates to:
  /// **'Evoluciona de {name}'**
  String tcgEvolvesFrom(String name);

  /// No description provided for @tcgSetNumber.
  ///
  /// In es, this message translates to:
  /// **'{set} · {number}'**
  String tcgSetNumber(String set, String number);

  /// No description provided for @tcgTypeGrass.
  ///
  /// In es, this message translates to:
  /// **'Planta'**
  String get tcgTypeGrass;

  /// No description provided for @tcgTypeFire.
  ///
  /// In es, this message translates to:
  /// **'Fuego'**
  String get tcgTypeFire;

  /// No description provided for @tcgTypeWater.
  ///
  /// In es, this message translates to:
  /// **'Agua'**
  String get tcgTypeWater;

  /// No description provided for @tcgTypeLightning.
  ///
  /// In es, this message translates to:
  /// **'Rayo'**
  String get tcgTypeLightning;

  /// No description provided for @tcgTypePsychic.
  ///
  /// In es, this message translates to:
  /// **'Psíquico'**
  String get tcgTypePsychic;

  /// No description provided for @tcgTypeFighting.
  ///
  /// In es, this message translates to:
  /// **'Lucha'**
  String get tcgTypeFighting;

  /// No description provided for @tcgTypeDarkness.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get tcgTypeDarkness;

  /// No description provided for @tcgTypeMetal.
  ///
  /// In es, this message translates to:
  /// **'Metálico'**
  String get tcgTypeMetal;

  /// No description provided for @tcgTypeDragon.
  ///
  /// In es, this message translates to:
  /// **'Dragón'**
  String get tcgTypeDragon;

  /// No description provided for @tcgTypeColorless.
  ///
  /// In es, this message translates to:
  /// **'Incoloro'**
  String get tcgTypeColorless;

  /// No description provided for @tcgStageBasic.
  ///
  /// In es, this message translates to:
  /// **'Básico'**
  String get tcgStageBasic;

  /// No description provided for @tcgStage1.
  ///
  /// In es, this message translates to:
  /// **'Fase 1'**
  String get tcgStage1;

  /// No description provided for @tcgStage2.
  ///
  /// In es, this message translates to:
  /// **'Fase 2'**
  String get tcgStage2;

  /// No description provided for @tcgEnergyBasic.
  ///
  /// In es, this message translates to:
  /// **'Energía Básica'**
  String get tcgEnergyBasic;

  /// No description provided for @tcgEnergySpecial.
  ///
  /// In es, this message translates to:
  /// **'Energía Especial'**
  String get tcgEnergySpecial;

  /// No description provided for @tcgAttackCost.
  ///
  /// In es, this message translates to:
  /// **'Coste: {types}'**
  String tcgAttackCost(String types);

  /// No description provided for @tcgRetreatNone.
  ///
  /// In es, this message translates to:
  /// **'Sin coste'**
  String get tcgRetreatNone;

  /// No description provided for @tcgRetreatCost.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 Energía Incolora} other{{count} Energías Incoloras}}'**
  String tcgRetreatCost(int count);

  /// No description provided for @tcgCredits.
  ///
  /// In es, this message translates to:
  /// **'Torneos y mazos: Limitless (play.limitlesstcg.com), datos públicos de torneos de la comunidad. Cartas e imágenes: TCGdex (tcgdex.dev); las imágenes se descargan al verlas y se guardan en la caché del dispositivo, nunca se incluyen en la app. Las cartas son © Nintendo / Creatures / GAME FREAK / The Pokémon Company.'**
  String get tcgCredits;

  /// No description provided for @tcgDeckSemantics.
  ///
  /// In es, this message translates to:
  /// **'{rank}. {name}, {stats}, uso {usage}'**
  String tcgDeckSemantics(int rank, String name, String stats, String usage);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
