// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PKArkTools';

  @override
  String get navArca => 'Ark';

  @override
  String get navActivity => 'Activity';

  @override
  String get navSettings => 'Settings';

  @override
  String get arcaTitle => 'Your Ark';

  @override
  String arcaSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saves kept safe',
      one: '1 save kept safe',
      zero: 'No saves yet',
    );
    return '$_temp0';
  }

  @override
  String get importAction => 'Import';

  @override
  String get importFile => 'Import file';

  @override
  String get importFolder => 'Import folder';

  @override
  String get importSheetTitle => 'Add to the Ark';

  @override
  String get importFileDesc =>
      'Cartridge or exported saves: .sav, .srm, .dsv, main…';

  @override
  String get importFolderDesc =>
      'Checkpoint, JKSM or Switch emulator folders. Saves inside are found for you.';

  @override
  String get emptyTitle => 'Your Ark is empty';

  @override
  String get emptyBody =>
      'Import a save to keep a safe copy with its history. Nothing leaves this device.';

  @override
  String get loadDemo => 'Try sample saves';

  @override
  String demoLoaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count sample saves',
      one: 'Added 1 sample save',
    );
    return '$_temp0';
  }

  @override
  String hoursShort(int hours) {
    return '$hours h';
  }

  @override
  String get playTime => 'Play time';

  @override
  String get trainerId => 'ID';

  @override
  String get secretId => 'Secret ID';

  @override
  String get inBoxes => 'In boxes';

  @override
  String get copies => 'Copies';

  @override
  String lastCopy(String date) {
    return 'Last copy: $date';
  }

  @override
  String get team => 'Team';

  @override
  String get boxes => 'Boxes';

  @override
  String get history => 'History';

  @override
  String get emptyTeam => 'No Pokémon in the team';

  @override
  String get notSupportedStorage =>
      'This game doesn\'t show team or boxes yet; it\'s coming in a later phase. Trainer info and history already work.';

  @override
  String get shiny => 'Shiny';

  @override
  String get egg => 'Egg';

  @override
  String level(int level) {
    return 'Lv. $level';
  }

  @override
  String get export => 'Export';

  @override
  String get restore => 'Restore';

  @override
  String get viewing => 'Showing';

  @override
  String get view => 'View';

  @override
  String get latest => 'Latest';

  @override
  String exportDone(String path) {
    return 'Exported to $path';
  }

  @override
  String exportFailed(String error) {
    return 'Couldn\'t export: $error';
  }

  @override
  String get restoreTitle => 'Restore this copy?';

  @override
  String restoreBody(String path) {
    return 'The original file will be replaced:\n$path\n\nFirst, the Ark keeps a copy of the current file so you can go back.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get restoreDone => 'Copy restored to its original location';

  @override
  String restoreFailed(String error) {
    return 'Couldn\'t restore: $error';
  }

  @override
  String get restoreUnavailable =>
      'This copy has no reachable original file. Use Export to save it wherever you like.';

  @override
  String get importResultTitle => 'Import finished';

  @override
  String importAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new copies',
      one: '1 new copy',
    );
    return '$_temp0';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count were already in the Ark',
      one: '1 was already in the Ark',
    );
    return '$_temp0';
  }

  @override
  String importFailedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files not recognized',
      one: '1 file not recognized',
    );
    return '$_temp0';
  }

  @override
  String get done => 'Done';

  @override
  String get openSave => 'Open save';

  @override
  String folderScanning(int count) {
    return 'Looking for saves… $count files checked';
  }

  @override
  String folderFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saves found',
      one: '1 save found',
      zero: 'No saves found',
    );
    return '$_temp0';
  }

  @override
  String get folderNoneHint =>
      'Check the folder holds save files (not ROMs). For Switch emulators pick the nand/user/save folder.';

  @override
  String importSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count saves',
      one: 'Import 1 save',
    );
    return '$_temp0';
  }

  @override
  String get deleteSave => 'Remove from the Ark';

  @override
  String get deleteTitle => 'Remove this save from the Ark?';

  @override
  String deleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Its $count stored copies will be moved to the _cuarentena folder of the Ark.',
      one:
          'Its stored copy will be moved to the _cuarentena folder of the Ark.',
    );
    return '$_temp0 Nothing is deleted.';
  }

  @override
  String get delete => 'Remove';

  @override
  String get checksumValid => 'Checksum OK';

  @override
  String get activityEmpty =>
      'Every copy that enters the Ark shows up here, in order.';

  @override
  String get theme => 'Theme';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get about => 'About';

  @override
  String get aboutBody =>
      'PKArkTools keeps versioned copies of your Pokémon saves from every generation. It\'s free software (GPL-3.0) and ports logic from PKHeX.Core. It ships no ROMs, keys or game content.';

  @override
  String get licenses => 'Open source licenses';

  @override
  String get sampleData => 'Sample data';

  @override
  String get sampleDataDesc => 'Add synthetic saves to explore the app.';

  @override
  String get originFile => 'File';

  @override
  String get originFolder => 'Folder';

  @override
  String get originSaf => 'Emulator folder';

  @override
  String get originDemo => 'Sample';

  @override
  String get originRestore => 'Backup before restore';

  @override
  String genLabel(int gen) {
    return 'Gen $gen';
  }

  @override
  String get boxEmpty => 'Empty box';

  @override
  String loadError(String error) {
    return 'Couldn\'t read this copy: $error';
  }

  @override
  String get moreActions => 'More actions';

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
    return 'Copy from $date';
  }

  @override
  String get searchHint => 'Search trainer or game';

  @override
  String noResults(String query) {
    return 'Nothing matches “$query”';
  }

  @override
  String get ability => 'Ability';

  @override
  String get addItem => 'Add item';

  @override
  String get addToSlot => 'Add to slot';

  @override
  String get addToTeam => 'Add to team';

  @override
  String andMore(int count) {
    return '…and $count more changes';
  }

  @override
  String get applyChanges => 'Apply changes';

  @override
  String get avs => 'Awakening values (AV)';

  @override
  String get ball => 'Poké Ball';

  @override
  String get baseTotal => 'Base total';

  @override
  String get boxFull => 'That box is full';

  @override
  String get boxesFull => 'All boxes are full';

  @override
  String get changeNote => 'Description of changes';

  @override
  String get changesStayInDraft =>
      'Changes go to the draft; the original file is never touched.';

  @override
  String get clonePokemon => 'Clone into the first free box slot';

  @override
  String clonedTo(String slot) {
    return 'Clone placed in $slot';
  }

  @override
  String get createPokemon => 'Create Pokémon';

  @override
  String get createPokemonDesc =>
      'With your trainer name, ID and level-appropriate moves';

  @override
  String get deletePokemon => 'Delete from save';

  @override
  String get discard => 'Discard';

  @override
  String get discardDraftBody =>
      'Every edit you have not saved to the Ark will be lost.';

  @override
  String get discardDraftTitle => 'Discard changes?';

  @override
  String get discardPokemonBody =>
      'Changes to this Pokémon will not be applied to the draft.';

  @override
  String get discardPokemonTitle => 'Leave without applying?';

  @override
  String get dragHint =>
      'Drag a Pokémon to move or swap it; drop it on a box name to send it there. Long-press or Shift/Cmd + click to pick several.';

  @override
  String get dragHintGb =>
      'On Game Boy, boxes are lists: moving or deleting re-packs them without gaps.';

  @override
  String get dragHintTouch =>
      'Long-press a Pokémon to pick it, then tap or drag to add more: the bar at the bottom moves them to a box, duplicates them, sends them to another save and more.';

  @override
  String get dvs => 'DVs (determinant values)';

  @override
  String editBoxName(int box, String name) {
    return 'Box $box renamed to “$name”';
  }

  @override
  String editClear(String species, String slot) {
    return '$species removed from $slot';
  }

  @override
  String get editInventory => 'Inventory updated';

  @override
  String editMove(String from, String to) {
    return 'Moved from $from to $to';
  }

  @override
  String get editPokemon => 'Edit Pokémon';

  @override
  String editSet(String species, String slot) {
    return '$species in $slot';
  }

  @override
  String get editTrainer => 'Trainer data updated';

  @override
  String get editedSuffix => 'edited';

  @override
  String evTotal(int total, int max) {
    return '$total / $max';
  }

  @override
  String get evs => 'EVs (effort values)';

  @override
  String get experience => 'Experience';

  @override
  String get exportFile => 'Export file';

  @override
  String exportPokemon(String ext) {
    return 'Export as .$ext';
  }

  @override
  String exportReady(String path) {
    return 'Game-ready file saved to $path';
  }

  @override
  String get female => 'Girl';

  @override
  String get form => 'Form';

  @override
  String get formBase => 'Default';

  @override
  String formN(int n) {
    return 'Form $n';
  }

  @override
  String get friendship => 'Friendship';

  @override
  String get gender => 'Gender';

  @override
  String get gvs => 'Effort levels (GV)';

  @override
  String get heldItem => 'Held item';

  @override
  String get hiddenAbility => 'hidden';

  @override
  String get hours => 'Hours';

  @override
  String get hpDerived => 'HP DV is derived from the others';

  @override
  String get importInvalidPokemon =>
      'The file does not contain a valid Pokémon (bad checksum).';

  @override
  String importPokemon(String ext) {
    return 'Import .$ext';
  }

  @override
  String get importPokemonDesc => 'A Pokémon exported in this same format';

  @override
  String importWrongFormat(String got, String want) {
    return 'A .$got file is not compatible with this game; it needs .$want.';
  }

  @override
  String importedPokemon(String species) {
    return '$species imported into the draft';
  }

  @override
  String get inventoryApplied => 'Inventory applied to the draft';

  @override
  String get inventoryUnsupported =>
      'This game\'s inventory cannot be edited yet.';

  @override
  String get itemWrongPouch =>
      'This item does not usually belong in this pouch';

  @override
  String get ivs => 'IVs (individual values)';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String leaveDraftBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'There are $count changes not saved to the Ark.',
      one: 'There is 1 change not saved to the Ark.',
    );
    return '$_temp0 Leaving discards them.';
  }

  @override
  String get leaveDraftTitle => 'Leave without saving?';

  @override
  String get legalityClean => 'No basic legality warnings.';

  @override
  String get legalityHint => 'These are only warnings: you can still save.';

  @override
  String legalityTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warnings',
      one: '1 warning',
    );
    return '$_temp0';
  }

  @override
  String get legendBase => 'Base';

  @override
  String get levelLabel => 'Level';

  @override
  String get male => 'Boy';

  @override
  String get maxPpUps => 'Max PP Ups';

  @override
  String get mint => 'Mint (stat nature)';

  @override
  String get minutes => 'Minutes';

  @override
  String get money => 'Money';

  @override
  String moneyMax(int max) {
    return 'Maximum $max';
  }

  @override
  String moveN(int n) {
    return 'Move $n';
  }

  @override
  String get nature => 'Nature';

  @override
  String get neutral => 'neutral';

  @override
  String get newPokemon => 'New Pokémon';

  @override
  String get nickname => 'Nickname';

  @override
  String get no => 'No';

  @override
  String get noChanges => 'No changes: the draft matches this copy';

  @override
  String get noMatches => 'No matches';

  @override
  String get none => 'None';

  @override
  String get originEdit => 'Edit';

  @override
  String get otGender => 'Trainer gender';

  @override
  String get otName => 'Original trainer';

  @override
  String get pokemon => 'Pokémon';

  @override
  String get pouchBalls => 'Poké Balls';

  @override
  String get pouchBattle => 'Battle items';

  @override
  String get pouchBerries => 'Berries';

  @override
  String get pouchCandy => 'Candy & materials';

  @override
  String get pouchEmpty =>
      'This pouch is empty. Add items with the search field.';

  @override
  String get pouchFull => 'Pouch full';

  @override
  String get pouchIngredients => 'Ingredients';

  @override
  String get pouchItems => 'Items';

  @override
  String get pouchKey => 'Key items';

  @override
  String get pouchMail => 'Mail';

  @override
  String get pouchMedicine => 'Medicine';

  @override
  String get pouchPc => 'PC';

  @override
  String get pouchTms => 'TMs & HMs';

  @override
  String get pouchTreasure => 'Treasures';

  @override
  String pouchUsage(int used, int capacity) {
    return '$used / $capacity';
  }

  @override
  String get pouchZ => 'Z-Crystals / power-ups';

  @override
  String get ppUps => 'PP Ups';

  @override
  String get presetClear => 'Clear';

  @override
  String get presetMaxAvs => 'All to 200';

  @override
  String get presetMaxGvs => 'All to 10';

  @override
  String get presetMaxStatExp => 'Max all';

  @override
  String get presetPerfectIvs => 'Perfect IVs';

  @override
  String get presetPhysWall => 'Physical wall';

  @override
  String get presetPhysical => 'Physical attacker';

  @override
  String get presetSpecWall => 'Special wall';

  @override
  String get presetSpecial => 'Special attacker';

  @override
  String get presetZeroAttack => '0 Attack';

  @override
  String get presetZeroSpeed => '0 Speed';

  @override
  String get redo => 'Redo';

  @override
  String get removeItem => 'Remove';

  @override
  String get restorePp => 'Restore PP';

  @override
  String get revert => 'Revert';

  @override
  String get saveDraftBody =>
      'A new copy with these changes is created in the Ark. The current copy and the original file stay untouched.';

  @override
  String get saveDraftTitle => 'Save to the Ark';

  @override
  String saveFailed(String error) {
    return 'Could not save: $error';
  }

  @override
  String get saveToArca => 'Save to the Ark';

  @override
  String get savedToArca => 'Saved as a new copy in the Ark';

  @override
  String get seconds => 'Seconds';

  @override
  String get sectionIdentity => 'Identity';

  @override
  String get sectionInventory => 'Inventory';

  @override
  String get sectionMoves => 'Moves';

  @override
  String get sectionPokemon => 'Pokémon';

  @override
  String get sectionStats => 'Stats';

  @override
  String get sectionTrainer => 'Original trainer';

  @override
  String get sectionTrainerTab => 'Trainer';

  @override
  String get sectionTraits => 'Level & traits';

  @override
  String get shinySquare => 'Square';

  @override
  String get shinyStar => 'Star';

  @override
  String slotBox(String box, int n) {
    return '$box, slot $n';
  }

  @override
  String slotParty(int n) {
    return 'Team, slot $n';
  }

  @override
  String get special => 'Special';

  @override
  String get species => 'Species';

  @override
  String get statExp => 'Stat exp';

  @override
  String statsAtLevel(int level) {
    return 'Stats at level $level';
  }

  @override
  String get teraOriginal => 'Original Tera Type';

  @override
  String get teraType => 'Tera Type';

  @override
  String get trainerApplied => 'Trainer data applied to the draft';

  @override
  String get trainerGender => 'Character';

  @override
  String get trainerIdLong => 'Trainer ID (16-bit)';

  @override
  String get trainerIdNote =>
      'Changing your ID does not update your Pokémon: the ones you caught would stop being \"yours\".';

  @override
  String get trainerName => 'Name';

  @override
  String get trainerNotEditable =>
      'This save\'s trainer data cannot be edited.';

  @override
  String get undo => 'Undo';

  @override
  String unsavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unsaved changes',
      one: '1 unsaved change',
    );
    return '$_temp0';
  }

  @override
  String get useSpeciesName => 'Use the species name';

  @override
  String visibleId(String id) {
    return 'In game: $id';
  }

  @override
  String get pouchMega => 'Mega Stones';

  @override
  String get pouchRecipes => 'Recipes';

  @override
  String get pouchSatchel => 'Satchel';

  @override
  String get pouchStorage => 'Storage';

  @override
  String get sectionPokedex => 'Pokédex';

  @override
  String get sectionEvents => 'Events';

  @override
  String get legalityAreaOrigin => 'Origin and encounter';

  @override
  String get legalityAreaMoves => 'Moves';

  @override
  String get legalityAreaStats => 'Stats';

  @override
  String get legalityAreaMisc => 'Other data';

  @override
  String get legalityFix => 'Try to fix';

  @override
  String legalityFixAll(int n) {
    return 'Fix safe issues ($n)';
  }

  @override
  String get legalityManual => 'No automatic fix: review it by hand.';

  @override
  String get legalityScope =>
      'Origin, ball, ability, shiny and learnset rules are checked, plus the encounter (location, level and species) against PKHeX\'s tables. Max Raids (Sword/Shield) are included; events and Tera Raids are not verified yet.';

  @override
  String get legalityFixedSnack =>
      'Fix applied. Review the result before saving.';

  @override
  String get dexSeen => 'Seen';

  @override
  String get dexCaught => 'Caught';

  @override
  String get dexShiny => 'Shiny seen';

  @override
  String get dexFilterAll => 'All';

  @override
  String get dexFilterMissing => 'Not caught';

  @override
  String get dexFilterSeen => 'Seen only';

  @override
  String get dexFilterCaught => 'Caught';

  @override
  String get dexSearch => 'Search by name or number';

  @override
  String get dexComplete => 'Complete';

  @override
  String get dexCompleteShiny => 'Complete with shinies';

  @override
  String get dexClear => 'Clear';

  @override
  String get dexConfirmCompleteTitle => 'Complete the Pokédex?';

  @override
  String dexConfirmCompleteBody(int n) {
    return 'All $n species will be marked as seen and caught. Some games give rewards or trigger events when it is complete, so this changes your progress. You can undo it before saving.';
  }

  @override
  String get dexConfirmClearTitle => 'Clear the Pokédex?';

  @override
  String get dexConfirmClearBody =>
      'Every seen and caught record will be erased. You can undo it before saving.';

  @override
  String get dexUnsupported => 'This game\'s Pokédex can\'t be edited yet.';

  @override
  String get dexNoMatch => 'No species match the filter.';

  @override
  String get dexToggleSeen => 'Seen';

  @override
  String get dexToggleCaught => 'Caught';

  @override
  String get dexToggleShiny => 'Shiny';

  @override
  String get eventsWarningTitle => 'Changing events can break your game';

  @override
  String get eventsWarningBody =>
      'Flags and constants drive the story, collected items and battles. A wrong value can block progress or make characters vanish. Only change what you understand: the original stays safe in the Ark.';

  @override
  String eventsFlags(int n) {
    return 'Flags ($n)';
  }

  @override
  String eventsWork(int n) {
    return 'Constants ($n)';
  }

  @override
  String get eventsNamed => 'Named';

  @override
  String get eventsRaw => 'Full list';

  @override
  String get eventsSearch => 'Search species, card, OT or card number';

  @override
  String get eventsUnsupported => 'This game has no event editor yet.';

  @override
  String get eventsNoMatch => 'Nothing matches the search.';

  @override
  String get eventsUnnamed => 'No known name';

  @override
  String get eventsNoNames =>
      'There is no reliable name table for this game: showing the raw list.';

  @override
  String eventsShowing(int n, String shown) {
    return 'Showing $shown of $n';
  }

  @override
  String get bulkTitle => 'Bulk import';

  @override
  String bulkDetected(int n) {
    return 'Detected ($n)';
  }

  @override
  String bulkDuplicates(int n) {
    return 'Already in the Ark ($n)';
  }

  @override
  String bulkRepeated(int n) {
    return 'Repeated in the selection ($n)';
  }

  @override
  String bulkUnrecognized(int n) {
    return 'Not recognized ($n)';
  }

  @override
  String bulkIgnored(int n) {
    return '$n files skipped by size or type (ROMs, keys, images…).';
  }

  @override
  String bulkCloudPending(int n) {
    return '$n files are in iCloud and not downloaded yet. Open them in the Files app (or tap Download Now) and import again.';
  }

  @override
  String bulkUnreadable(int n) {
    return '$n folders could not be read and were skipped.';
  }

  @override
  String get networkShareIos =>
      'iOS does not let apps read folders on network servers (SMB). Move the folder to iCloud Drive or On My iPad, or import the save files directly.';

  @override
  String get bulkDetails => 'Scan details';

  @override
  String get bulkDetailsCopy => 'Copy details';

  @override
  String get bulkDetailsCopied => 'Details copied';

  @override
  String bulkImportNew(int n) {
    return 'Import $n new';
  }

  @override
  String get bulkNothingNew => 'There is nothing new to import.';

  @override
  String bulkSubfolders(int n) {
    return '$n files checked in the folder and its subfolders.';
  }

  @override
  String get archiveExport => 'Export the Ark (zip)';

  @override
  String get archiveExportDesc =>
      'Every copy, organised by game, with a JSON manifest.';

  @override
  String get archiveRestore => 'Restore from zip';

  @override
  String get archiveRestoreDesc =>
      'Bring back an exported zip: adds what is missing and skips duplicates.';

  @override
  String archiveExported(int n) {
    return 'Ark exported: $n copies.';
  }

  @override
  String get archiveEmpty => 'The Ark is empty: nothing to export.';

  @override
  String get archiveInvalid =>
      'That zip is not an Ark export (manifest.json is missing).';

  @override
  String get compareAction => 'Compare with…';

  @override
  String get compareTitle => 'Compare copies';

  @override
  String get compareBefore => 'Before';

  @override
  String get compareAfter => 'After';

  @override
  String get comparePick => 'Choose the other copy';

  @override
  String get compareTrainer => 'Trainer';

  @override
  String get compareParty => 'Party';

  @override
  String get compareBoxes => 'Boxes';

  @override
  String get compareInventory => 'Inventory';

  @override
  String get comparePokedex => 'Pokédex';

  @override
  String get compareAdded => 'Joined';

  @override
  String get compareRemoved => 'Left';

  @override
  String get compareChanged => 'Changed';

  @override
  String get compareMoved => 'Moved';

  @override
  String get compareIdentical => 'Both copies have the same content.';

  @override
  String compareSummary(int n) {
    return '$n differences';
  }

  @override
  String compareDexGained(int n) {
    return '$n new Pokédex species';
  }

  @override
  String compareDexLost(int n) {
    return '$n Pokédex species removed';
  }

  @override
  String get compareSwap => 'Swap';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldTid => 'ID';

  @override
  String get fieldSid => 'Secret ID';

  @override
  String get fieldMoney => 'Money';

  @override
  String get fieldPlayTime => 'Play time';

  @override
  String get fieldGender => 'Gender';

  @override
  String get fieldSpecies => 'Species';

  @override
  String get fieldForm => 'Form';

  @override
  String get fieldNickname => 'Nickname';

  @override
  String get fieldLevel => 'Level';

  @override
  String get fieldExp => 'Experience';

  @override
  String get fieldMoves => 'Moves';

  @override
  String get fieldItem => 'Item';

  @override
  String get fieldAbility => 'Ability';

  @override
  String get fieldNature => 'Nature';

  @override
  String get fieldIvs => 'IVs';

  @override
  String get fieldEvs => 'EVs';

  @override
  String get fieldShiny => 'Shiny';

  @override
  String get fieldBall => 'Ball';

  @override
  String get fieldFriendship => 'Friendship';

  @override
  String get showMore => 'Show more';

  @override
  String get editPokedex => 'Pokédex updated';

  @override
  String get editEvents => 'Events changed';

  @override
  String get dexRegionAll => 'All';

  @override
  String get dexRegionNational => 'National';

  @override
  String get dexRegion_galar => 'Galar';

  @override
  String get dexRegion_armor => 'Isle of Armor';

  @override
  String get dexRegion_crown => 'Crown Tundra';

  @override
  String get dexRegion_hisui => 'Hisui';

  @override
  String get dexRegion_paldea => 'Paldea';

  @override
  String get dexRegion_kitakami => 'Kitakami';

  @override
  String get dexRegion_blueberry => 'Blueberry';

  @override
  String get dexRegion_lumiose => 'Lumiose';

  @override
  String get dexRegion_hyperspace => 'Hyperspace';

  @override
  String get dexDetailHint =>
      'Long-press a species (or right-click) to edit genders and forms.';

  @override
  String get dexDetailTitle => 'Pokédex entry';

  @override
  String get dexDetailSeen => 'Seen';

  @override
  String get dexDetailCaught => 'Caught';

  @override
  String get dexDetailShiny => 'Seen shiny';

  @override
  String get dexDetailGenders => 'Genders seen';

  @override
  String get dexDetailMale => 'Male';

  @override
  String get dexDetailFemale => 'Female';

  @override
  String get dexDetailGenderless => 'Genderless';

  @override
  String get dexDetailForms => 'Forms seen';

  @override
  String dexDetailForm(String form) {
    return 'Form $form';
  }

  @override
  String get dexDetailFormBase => 'Base';

  @override
  String get dexDetailFormUnavailable => 'Not in this game';

  @override
  String get dexResearch => 'Research';

  @override
  String get dexResearchNote =>
      'Research level is computed from the game\'s tasks; it is shown here read-only. Completing the Pokédex does not change it.';

  @override
  String get dexDetailApply => 'Apply';

  @override
  String dexRegionalNumber(String number, String region) {
    return '$region #$number';
  }

  @override
  String exportVerified(String path) {
    return 'Exported and verified (checksums and contents re-read): $path';
  }

  @override
  String exportVerifyFailed(String detail) {
    return 'Not exported: re-reading the generated file did not match the draft ($detail). Your original save is untouched.';
  }

  @override
  String get legalityAreaEncounter =>
      'Encounter vs. the game\'s tables (location, level and species)';

  @override
  String get originAdopted => 'Adopted from the folder';

  @override
  String get originMigrated => 'Migrated from the previous Ark';

  @override
  String get onbEyebrow => 'Welcome to PKArkTools';

  @override
  String get onbTitle => 'Your Ark, in your folder';

  @override
  String get onbBody =>
      'Pick a folder and all your backups will live there. If the folder is in a syncing cloud, your devices will share the Ark with nothing else to do.';

  @override
  String get onbSuggestICloud =>
      'Tip: create a folder in iCloud Drive and you will have the same Ark on your iPhone, iPad and Mac.';

  @override
  String get onbSuggestDocuments =>
      'Tip: a folder in Documents, or inside Google Drive, OneDrive, Dropbox or Syncthing to share it between devices.';

  @override
  String get onbChoose => 'Choose folder';

  @override
  String get onbUseLocal => 'Use the app\'s local folder';

  @override
  String get onbLater => 'You can change it any time in Settings.';

  @override
  String get onbPointNoAccount => 'No accounts, no sign-in';

  @override
  String get onbPointReadable => 'Readable files: Game / Trainer / date';

  @override
  String get onbPointSafe => 'Nothing is ever overwritten';

  @override
  String onbLegacy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Your $count current backups will be copied to the chosen folder and verified one by one.',
      one:
          'Your current backup will be copied to the chosen folder and verified.',
    );
    return '$_temp0';
  }

  @override
  String get folderPreparing => 'Preparing the Ark…';

  @override
  String folderProgress(int done, int total) {
    return 'Copying and verifying $done of $total';
  }

  @override
  String migrationFailures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count backups could not be migrated.',
      one: '1 backup could not be migrated.',
    );
    return '$_temp0 The previous Ark is kept untouched so nothing is lost.';
  }

  @override
  String folderPickFailed(String error) {
    return 'That folder could not be used: $error';
  }

  @override
  String get accessLostTitle => 'We can\'t open your Ark';

  @override
  String get accessLostBody =>
      'The app lost permission to the folder or it is no longer available (drive disconnected, folder moved or permission revoked). Your backups are still in the folder: choose it again to continue.';

  @override
  String get accessRetry => 'Retry';

  @override
  String get accessChooseAgain => 'Choose the folder again';

  @override
  String get folderSection => 'Ark folder';

  @override
  String get folderSectionDesc =>
      'All backups live in this folder. The app\'s database is only an index on this device and is rebuilt from here.';

  @override
  String folderSynced(String provider) {
    return 'Synced with $provider';
  }

  @override
  String get folderLocalOnly => 'Only on this device';

  @override
  String get folderAppLocal => 'App\'s local folder';

  @override
  String get folderReindex => 'Reindex';

  @override
  String get folderChange => 'Change folder…';

  @override
  String get folderChangeTitle => 'Copy the Ark to this folder?';

  @override
  String get folderChangeBody =>
      'Backups will be copied to the new folder and each one checked by its SHA-256. The previous folder is never changed: once you have checked the new one, you can delete it yourself.';

  @override
  String get folderCopy => 'Copy';

  @override
  String get folderOldKept => 'The previous folder was left untouched.';

  @override
  String get arcaNetworkReadOnly =>
      'This Ark is on a network folder (NAS) and is read-only: PKArkTools never writes, changes, moves or deletes anything there.';

  @override
  String get arcaNetworkNotAllowed =>
      'Network folders (NAS) can be used to import saves, but not as the Ark. Choose iCloud Drive, a local folder or a synced cloud folder.';

  @override
  String get networkArkReadOnly =>
      'This Ark is on a network folder (NAS). Network folders can no longer be the Ark: it is open read-only and nothing is written to it. Copy it to a new folder (iCloud Drive, a local folder or a synced cloud folder); the NAS is left untouched.';

  @override
  String get networkArkCopy => 'Copy to a new folder';

  @override
  String folderChangeDone(int copied, int skipped) {
    return 'Ark in the new folder: $copied copied, $skipped already there.';
  }

  @override
  String folderLeftBehind(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count loose files stayed in the previous folder.',
      one: '1 loose file stayed in the previous folder.',
    );
    return '$_temp0';
  }

  @override
  String get reindexNever =>
      'The folder has not been checked in this session yet.';

  @override
  String reindexLast(String time) {
    return 'Last check: $time';
  }

  @override
  String reindexResult(int added, int removed, int dups) {
    return 'Reindexed: $added new, $removed removed, $dups duplicates.';
  }

  @override
  String get statBackups => 'backups';

  @override
  String get statIssues => 'issues';

  @override
  String ignoredFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count files skipped (temporary, partial or cloud conflict copies).',
      one: '1 file skipped (temporary, partial or a cloud conflict copy).',
    );
    return '$_temp0';
  }

  @override
  String get snapshotDamaged => 'This backup is damaged in the Ark folder.';

  @override
  String get dexSearchShort => 'Name or number';

  @override
  String get dexDetailHintTouch =>
      'Long-press a species to edit genders and forms.';

  @override
  String get dexFilterLabel => 'Filter Pokédex';

  @override
  String get onbSuggestGoogleDrive =>
      'Tip: pick a folder inside Google Drive to share the Ark with your other devices, or in Documents to keep it on this phone only.';

  @override
  String get onbSuggestOneDrive =>
      'Tip: create a folder in OneDrive and you will have the same Ark on all your PCs.';

  @override
  String get onbSuggestSyncthing =>
      'Tip: a folder synced with Syncthing gives you the same Ark on all your machines, no accounts needed.';

  @override
  String get boxPrevious => 'Previous box';

  @override
  String get boxNext => 'Next box';

  @override
  String get pouchSwipeHint => 'Swipe an item to the left to remove it.';

  @override
  String get cardNoParty => 'No team in this backup';

  @override
  String get checksumMinor => 'Verification: minor issue';

  @override
  String get checksumMajor => 'Damaged data';

  @override
  String get damageMinorTitle =>
      'Fully readable, but a verification check doesn\'t match';

  @override
  String get damageMajorTitle => 'Part of this save can\'t be read';

  @override
  String get damagePartWhole => 'The file\'s checksums don\'t match its data.';

  @override
  String get damagePartTrainer =>
      'The trainer block doesn\'t match its checksum.';

  @override
  String get damagePartParty => 'The party block doesn\'t match its checksum.';

  @override
  String get damagePartBoxes => 'The box block doesn\'t match its checksum.';

  @override
  String get damagePartOther =>
      'A block of other game data (items, Pokédex, events…) doesn\'t match its checksum.';

  @override
  String get damagePartSignature =>
      'The save\'s digital signature doesn\'t match its data.';

  @override
  String get damagePartFileHash =>
      'The whole-file verification hash doesn\'t match.';

  @override
  String get damagePartUnreadable =>
      'Some data can\'t be read (Pokémon or impossible values).';

  @override
  String get damageMinorMeaning =>
      'All data reads fine and you can browse it. It was opened read-only because the game checks these values: with one that doesn\'t match, it might refuse to load the save or treat it as corrupted.';

  @override
  String get damageMajorMeaning =>
      'What you see may be incomplete or wrong. It was opened read-only: it isn\'t safe to edit.';

  @override
  String get damageWhy =>
      'This usually happens when the file was only partly copied, when it\'s a save from another version or format, or when another tool edited it without recalculating its checks.';

  @override
  String get damageMinorTodo =>
      'If the game loads this save fine, use “Repair checksums and export” to get a copy with the checks recalculated (the copy in the Ark isn\'t touched). Otherwise, copy the save again from the console or emulator.';

  @override
  String get damageMajorTodo =>
      'Copy the original save again from the console or emulator and import it again. You can export this copy as-is with “Export”.';

  @override
  String get damageRepairExport => 'Repair checksums and export';

  @override
  String get damageTechnical => 'Technical details';

  @override
  String get repairedSuffix => 'repaired';

  @override
  String exportRepaired(String path) {
    return 'Repaired copy verified and exported: $path';
  }

  @override
  String get versionPickMenu => 'Set game version…';

  @override
  String get versionPickTitle => 'Game version';

  @override
  String get versionPickBody =>
      'The save doesn\'t say which cartridge it is. Pick one for the color and title; it\'s stored in each copy\'s .json.';

  @override
  String get versionUnspecified => 'Unspecified (pair)';

  @override
  String versionFromSave(String name) {
    return 'This save already states its version: $name.';
  }

  @override
  String get spritesSection => 'Icons';

  @override
  String get spritesSectionDesc =>
      'Pokémon, item, Ball, type and ribbon sprites don\'t ship with the app: they\'re downloaded the first time they\'re shown and kept in the app\'s cache (never in the Ark folder). Offline, initials are shown instead.';

  @override
  String spritesCacheSize(int count, String size, String total) {
    return 'Cached: $size · full download: $total ($count icons)';
  }

  @override
  String spritesDownloadAll(String size) {
    return 'Download all icons ($size)';
  }

  @override
  String get spritesClear => 'Clear icon cache';

  @override
  String spritesProgress(int done, int total) {
    return '$done of $total icons';
  }

  @override
  String get spritesDone => 'All icons are downloaded.';

  @override
  String spritesFailed(int count) {
    return '$count icons couldn\'t be downloaded; try again when online.';
  }

  @override
  String get spritesCancelled => 'Download cancelled.';

  @override
  String spritesProgressBytes(
    int done,
    int total,
    String size,
    String totalSize,
  ) {
    return '$done of $total icons · $size of $totalSize';
  }

  @override
  String get spritesOffline =>
      'No Internet connection: GitHub couldn\'t be reached. What was already downloaded is kept; try again when online.';

  @override
  String get spritesCleared => 'Icon cache cleared.';

  @override
  String spritesCredits(String pokemonCommit, String pkhexCommit) {
    return 'Pokémon icons: Pokémon HOME box icons from the Smogon / Pokémon Showdown sprite repository (github.com/smogon/sprites, commit $pokemonCommit); Gigantamax, new Megas and the shiny special forms come from the same commit (HOME icons and renders, Pokémon Champions icons). Items, Balls, types and ribbons: PKHeX resources (github.com/kwsch/PKHeX, commit $pkhexCommit). Downloaded on demand, never bundled. Sprites are © Nintendo / Game Freak / The Pokémon Company.';
  }

  @override
  String get sectionOrigin => 'Origin';

  @override
  String get sectionRibbons => 'Ribbons and marks';

  @override
  String get originGame => 'Origin game';

  @override
  String get originPlace => 'Met location';

  @override
  String get originHatchPlace => 'Hatch location';

  @override
  String get originLevel => 'Met level';

  @override
  String get originDate => 'Date';

  @override
  String get originEggDate => 'Egg received';

  @override
  String get originEncounterHere => 'appears here';

  @override
  String get originShowAll => 'Show every place in the game';

  @override
  String get originOnlyValid => 'Only places where it appears';

  @override
  String get originFateful => 'Fateful encounter (event)';

  @override
  String originEggReceived(String date, String place) {
    return 'Egg received at $place on $date';
  }

  @override
  String originHatched(String date, String place) {
    return 'Hatched at $place on $date';
  }

  @override
  String originMet(String date, int nLevel, String place) {
    return 'Met at $place, level $nLevel, $date';
  }

  @override
  String get originNoDate => 'no date (Gen 3)';

  @override
  String originTrainer(String name, String tid) {
    return 'Original trainer: $name (ID $tid)';
  }

  @override
  String originHomeTracker(String tracker) {
    return 'Went through Pokémon HOME (tracker $tracker)';
  }

  @override
  String get originNotInGame =>
      'This species doesn\'t appear in its origin game\'s encounter tables (event, trade or egg?).';

  @override
  String originValidPlaces(String places) {
    return 'The place or level doesn\'t match its game. Valid places: $places';
  }

  @override
  String get transferPalPark => 'Pal Park';

  @override
  String get transferPokeTransfer => 'Poké Transfer';

  @override
  String get transferTransporter => 'Poké Transporter / Bank';

  @override
  String get transferVirtualConsole => 'Virtual Console → Poké Transporter';

  @override
  String get transferBank => 'Pokémon Bank';

  @override
  String get ribbonsContest => 'Contests';

  @override
  String get ribbonsBattle => 'Battle';

  @override
  String get ribbonsCommemorative => 'Commemorative';

  @override
  String get ribbonsEvent => 'Events';

  @override
  String get ribbonsMarks => 'Marks';

  @override
  String ribbonsOwned(int count, int nTotal) {
    return '$count of $nTotal';
  }

  @override
  String get ribbonsOnlyOwned => 'Only owned';

  @override
  String get ribbonsGiveAll => 'Give all valid';

  @override
  String get ribbonsRemoveAll => 'Remove all';

  @override
  String ribbonsGiven(int count) {
    return '$count ribbons added.';
  }

  @override
  String get ribbonsNone => 'No ribbons or marks.';

  @override
  String get ribbonHas => 'Has it';

  @override
  String get ribbonAffixed => 'Displayed ribbon';

  @override
  String get ribbonAffixedHint => 'Shown next to its name (title).';

  @override
  String ribbonAffixedNow(String name) {
    return 'Displaying: $name';
  }

  @override
  String get ribbonEventOnly => 'Only distributed at events.';

  @override
  String get ribbonEncounterMark =>
      'Encounter mark: given by the game on capture.';

  @override
  String get ribbonObtainable =>
      'Obtainable in the games it could have visited.';

  @override
  String get ribbonNotObtainable =>
      'Not obtainable in any game it could have visited.';

  @override
  String get originDateUnknown => 'no date';

  @override
  String get filtersAction => 'Filters';

  @override
  String get filtersTitle => 'Filters';

  @override
  String get filtersClear => 'Clear';

  @override
  String get filtersClearAll => 'Clear filters';

  @override
  String filtersShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count games',
      one: 'Show 1 game',
      zero: 'No games',
    );
    return '$_temp0';
  }

  @override
  String filtersResults(int count, int nTotal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games of $nTotal',
      one: '1 game of $nTotal',
    );
    return '$_temp0';
  }

  @override
  String get filtersNoMatchTitle => 'No games match';

  @override
  String get filtersNoMatchBody =>
      'Try removing a filter or changing the search.';

  @override
  String filtersRemove(String label) {
    return 'Remove filter $label';
  }

  @override
  String get sortLabel => 'Sort';

  @override
  String get sortRecent => 'Most recent';

  @override
  String get sortTrainer => 'Trainer';

  @override
  String get sortGame => 'Game / generation';

  @override
  String get sortPlayTime => 'Play time';

  @override
  String get sortCopies => 'Number of copies';

  @override
  String get filterGeneration => 'Generation';

  @override
  String filterGenShort(int gen) {
    return 'Gen $gen';
  }

  @override
  String get filterPlatform => 'Console';

  @override
  String get filterSource => 'Source';

  @override
  String get sourceEmulator => 'Emulator';

  @override
  String get sourceMobile => 'Android/iOS port';

  @override
  String get sourceCheckpoint => 'Checkpoint/JKSM';

  @override
  String get sourceCartridge => 'Cartridge';

  @override
  String get sourceOther => 'Other / unknown';

  @override
  String get filterGame => 'Game';

  @override
  String get filterStatus => 'Status';

  @override
  String get statusDamaged => 'With damage warnings';

  @override
  String get statusLegality => 'With legality warnings';

  @override
  String get statusEdited => 'Edited by me';

  @override
  String get statusMultiple => 'With several copies';

  @override
  String legalityScanning(int done, int nTotal) {
    return 'Checking legality… $done of $nTotal';
  }

  @override
  String get filterDate => 'Last backup';

  @override
  String get datePresetWeek => 'Last week';

  @override
  String get datePresetMonth => 'Last month';

  @override
  String get datePresetYear => 'Last year';

  @override
  String get dateCustom => 'Pick dates…';

  @override
  String dateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String spritesOnDisk(int nTotal, int nValid) {
    return 'Saved and valid: $nValid of $nTotal icons.';
  }

  @override
  String spritesMissing(int count) {
    return '$count icons are missing or damaged (empty or cut off): “Repair icons” downloads only those.';
  }

  @override
  String spritesRepair(int count) {
    return 'Repair icons ($count)';
  }

  @override
  String spritesIncomplete(int count) {
    return 'The download finished, but $count icons are missing. Tap “Repair icons” when online.';
  }

  @override
  String get originRestored => 'Restored';

  @override
  String currentVersionTitle(String date) {
    return 'Current version · $date';
  }

  @override
  String mainFileLabel(String name) {
    return 'In the folder as “$name”, ready to copy to the game or emulator.';
  }

  @override
  String get openFolder => 'Open folder';

  @override
  String get openFolderTitle => 'Save folder';

  @override
  String openFolderBody(String path, String root) {
    return 'Inside the Ark folder ($root):\n\n$path';
  }

  @override
  String get copyPath => 'Copy path';

  @override
  String get pathCopied => 'Path copied';

  @override
  String historyCount(int count) {
    return 'History ($count)';
  }

  @override
  String get historyFoldedHint =>
      'Every copy, newest first. They are never modified.';

  @override
  String get mainModifiedTitle => 'The main file changed outside the app';

  @override
  String mainModifiedBody(String name) {
    return '“$name” doesn\'t match any copy in the history (did you copy a new save over it?). Save it as a new copy to keep it; it is never deleted.';
  }

  @override
  String get saveAsNewCopy => 'Save as new copy';

  @override
  String savedAsNewCopy(String name) {
    return 'Saved to the history: $name';
  }

  @override
  String get restoreAsCurrentTitle => 'Restore as the current version?';

  @override
  String restoreAsCurrentBody(String name) {
    return 'A new history entry is created from this copy and the main file (“$name”) becomes this version. No copy in the history is modified.';
  }

  @override
  String get restoreAlsoSource => 'Restore and write to the original';

  @override
  String get restoredAsCurrent => 'Copy restored as the current version';

  @override
  String restoredNote(String date) {
    return 'Restored from the copy of $date';
  }

  @override
  String get arcaLayoutTitle => 'How the folder is organized';

  @override
  String get arcaLayoutDesc =>
      'Each save has its own folder with the latest version, named the way the game expects (main, SaveData.bin, Emerald.sav…), ready to copy to the game or emulator. Below it, historial/ keeps every copy and never modifies them. The latest version is derived: it is always rebuilt from the history, so nothing is lost even if you delete or change it.';

  @override
  String historyMigrated(int count) {
    return 'Folder updated: $count copies moved to historial/';
  }

  @override
  String get originInbox => 'Inbox';

  @override
  String get gameFoldersQuestion => 'Create folders for your games?';

  @override
  String get gameFoldersQuestionBody =>
      'So you know where to drop each save: PKArkTools picks it up and keeps it with its history.';

  @override
  String get gameFoldersAll => 'Yes, all games';

  @override
  String get gameFoldersChoose => 'Choose games…';

  @override
  String get gameFoldersNotNow => 'Not now';

  @override
  String get gameFoldersCreate => 'Create game folders';

  @override
  String get gameFoldersCreateDesc =>
      'One folder per game with a README saying which save to drop. Anything you drop there is picked up automatically.';

  @override
  String get gameFoldersPickerTitle => 'Game folders';

  @override
  String get gameFoldersPickAll => 'All';

  @override
  String get gameFoldersPickNone => 'None';

  @override
  String get gameFoldersPickOwned => 'The ones I have';

  @override
  String gameFoldersGeneration(int n) {
    return 'Generation $n';
  }

  @override
  String get gameFoldersExists => 'already exists';

  @override
  String gameFoldersConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Create $count folders',
      one: 'Create 1 folder',
    );
    return '$_temp0';
  }

  @override
  String gameFoldersDone(String created, String existing) {
    return 'Folders created: $created (already there: $existing)';
  }

  @override
  String inboxAdoptedToast(String files) {
    return 'Picked up from the inbox: $files';
  }

  @override
  String inboxProblemsToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inbox saves need your attention',
      one: '1 inbox save needs your attention',
    );
    return '$_temp0';
  }

  @override
  String get inboxSee => 'View';

  @override
  String get problemsNone => 'No problems in the Ark';

  @override
  String problemsSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n problems in the Ark',
      one: '1 problem in the Ark',
    );
    return '$_temp0';
  }

  @override
  String problemsErrors(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n errors',
      one: '1 error',
    );
    return '$_temp0';
  }

  @override
  String problemsWarnings(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n warnings',
      one: '1 warning',
    );
    return '$_temp0';
  }

  @override
  String get problemsFixAll => 'Fix all';

  @override
  String get problemsFix => 'Fix';

  @override
  String get problemsIgnore => 'Ignore';

  @override
  String problemsFixGroup(int n) {
    return 'Fix ($n)';
  }

  @override
  String problemsIgnoreGroup(int n) {
    return 'Ignore ($n)';
  }

  @override
  String problemsShowIgnored(int n) {
    return 'Show ignored ($n)';
  }

  @override
  String get problemsHideIgnored => 'Hide ignored';

  @override
  String get problemsUnignore => 'Stop ignoring';

  @override
  String get problemsIgnoredHint =>
      'They won\'t warn again unless the file changes. Saved on this device only.';

  @override
  String problemsMore(int n) {
    return 'and $n more';
  }

  @override
  String problemsConfirmTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Fix $n problems?',
      one: 'Fix 1 problem?',
    );
    return '$_temp0';
  }

  @override
  String get problemsConfirmBody =>
      'Each .json is rebuilt from its save, loose saves are adopted and copies already in the history are removed. Nothing is deleted: anything that can\'t be repaired is moved to PKArkTools/_cuarentena/ with a note.';

  @override
  String problemsFixing(int nDone, int nTotal) {
    return 'Fixing $nDone of $nTotal…';
  }

  @override
  String problemsResultFixed(int n) {
    return '$n fixed';
  }

  @override
  String problemsResultQuarantined(int n) {
    return '$n quarantined';
  }

  @override
  String problemsResultFailed(int n) {
    return '$n not fixed';
  }

  @override
  String get problemsSeeSettings => 'View in Settings';

  @override
  String get problemCorruptSidecar => 'Damaged .json';

  @override
  String get problemCorruptSidecarDesc =>
      'It can\'t be read. Fix rebuilds it by re-reading its save.';

  @override
  String get problemMissingSidecar => 'Save without its .json';

  @override
  String get problemMissingSidecarDesc =>
      'It may still be syncing. Fix creates the .json from the save.';

  @override
  String get problemMissingSave => '.json without its save';

  @override
  String get problemMissingSaveDesc =>
      'It may still be syncing. Fix moves the .json to quarantine.';

  @override
  String get problemContentMismatch => 'Save doesn\'t match its .json';

  @override
  String get problemContentMismatchDesc =>
      'It was changed outside the app. Fix saves its content as a new copy and sets the old pair aside.';

  @override
  String get problemUnreadable => 'Couldn\'t be read';

  @override
  String get problemUnreadableDesc =>
      'Permission or locked file. Fix reads it again and rebuilds the .json.';

  @override
  String get problemMainFailed => 'Latest version not updated';

  @override
  String get problemMainFailedDesc =>
      'The main file or ultima.json couldn\'t be written. Fix rebuilds them from the history.';

  @override
  String get problemInboxUnreadable => 'Inbox: not a readable save';

  @override
  String get problemInboxUnreadableDesc => 'Fix moves it to quarantine.';

  @override
  String get problemInboxWrongGame => 'Inbox: save from another game';

  @override
  String get problemInboxWrongGameDesc => 'Fix files it under its own game.';

  @override
  String get problemModifiedMain => 'Latest version changed by hand';

  @override
  String get problemModifiedMainDesc =>
      'Its content isn\'t in the history. Fix saves it as a new copy; the file stays.';

  @override
  String get problemConflictCopy => 'Cloud conflict copy';

  @override
  String get problemConflictCopyDesc =>
      'If its content is already in the history, Fix removes it; otherwise it adopts it.';

  @override
  String get problemLooseSave => 'Loose save';

  @override
  String get problemLooseSaveDesc =>
      'Copied by hand outside its place. Fix detects its game and files it in the history.';

  @override
  String get problemDuplicateCopy => 'Duplicate copies in the history';

  @override
  String get problemDuplicateCopyDesc =>
      'Same content (SHA-256) as an older copy of the same save. Fix keeps the oldest and moves the others, with their .json, to _cuarentena/duplicados/.';

  @override
  String problemDuplicateOf(String name) {
    return 'Same as $name, which is kept';
  }

  @override
  String folderNetwork(String name) {
    return 'Network folder (NAS) · $name';
  }

  @override
  String get folderNetworkHint =>
      'In a network folder, changes from other devices are checked every minute while the app is open and whenever you return to it.';

  @override
  String get networkLostTitle => 'Network folder unavailable';

  @override
  String networkLostBody(String name) {
    return 'Your Ark is in a network folder ($name) that isn\'t mounted or isn\'t responding right now. Connect to the NAS (on a Mac: Finder → Go → Connect to Server) and press Retry. Meanwhile nothing is created, moved or deleted.';
  }

  @override
  String get accessChooseOther => 'Choose another';

  @override
  String importProgress(String done, String total) {
    return 'Importing $done of $total…';
  }

  @override
  String get updateCheck => 'Check for updates';

  @override
  String get updateChecking => 'Checking…';

  @override
  String updateCurrent(String version) {
    return 'Version $version';
  }

  @override
  String updateUpToDate(String version) {
    return 'You have the latest version ($version).';
  }

  @override
  String get updateAutoCheck => 'Check for updates automatically';

  @override
  String get updateAutoCheckDesc =>
      'When the app opens, at most once a day. It only asks GitHub; nothing of yours is sent.';

  @override
  String updateBannerTitle(String version) {
    return 'PKArkTools $version available';
  }

  @override
  String get updateBannerBody => 'See what\'s new and update when you like.';

  @override
  String get updateNotes => 'What\'s new';

  @override
  String get updateNow => 'Update';

  @override
  String get updateDownload => 'Download';

  @override
  String get updateSkip => 'Skip this version';

  @override
  String get updateLater => 'Not now';

  @override
  String updateSkipped(String version) {
    return 'You won\'t be reminded about $version again.';
  }

  @override
  String get updateOpenPage => 'Open the release page';

  @override
  String updateDownloading(String done, String total) {
    return 'Downloading $done of $total…';
  }

  @override
  String get updateVerifying => 'Checking the APK signature…';

  @override
  String get updateCancel => 'Cancel';

  @override
  String get updateInstalling =>
      'Confirm the installation in the Android window. The app will close and reopen updated, with your copies and settings.';

  @override
  String get updateAndroidHint =>
      'The APK is downloaded from GitHub, checked to be signed with the same key as this app, and Android asks you to confirm. Your copies, settings and Ark folder are kept.';

  @override
  String get updateDesktopHint =>
      'The release file is downloaded; then you install it yourself. Your copies and settings are kept.';

  @override
  String get updateIosHint =>
      'On iPhone and iPad it can\'t be installed from the app: the release page opens.';

  @override
  String get updatePermissionTitle => 'Allow installing the update';

  @override
  String get updatePermissionBody =>
      'Android only lets PKArkTools install its own update if you allow it once. On the screen that opens, turn on \"Allow from this source\", come back and press \"Update\" again.';

  @override
  String get updatePermissionOpen => 'Open settings';

  @override
  String updateSaved(String path) {
    return 'Saved to $path';
  }

  @override
  String get updateShowFolder => 'Show in folder';

  @override
  String get updateStepsMacos =>
      'Quit PKArkTools, unzip the file and drag PKArkTools.app into Applications, replacing the old one. Then open it again.';

  @override
  String get updateStepsWindows =>
      'Close PKArkTools and run the installer: it updates the installed version.';

  @override
  String get updateStepsLinux =>
      'Close PKArkTools, extract the tar.gz and replace the old folder with the new one.';

  @override
  String get updateErrorNetwork =>
      'Couldn\'t reach GitHub. Check your connection and try again.';

  @override
  String get updateErrorRate =>
      'GitHub limits how many requests each connection can make, and yours has used them all up. It\'s not an app problem. Try again in a while, or open the downloads page.';

  @override
  String updateErrorRateAt(String time) {
    return 'GitHub limits how many requests each connection can make, and yours has used them all up. It\'s not an app problem. You can try again at $time, or open the downloads page.';
  }

  @override
  String get updateOpenDownloads => 'Open the downloads page';

  @override
  String get updateFromWeb =>
      'GitHub\'s request limit stopped the app from reading the release details, so it can\'t download or check the file itself. Open the release page to download it.';

  @override
  String updateErrorGeneric(String code) {
    return 'Couldn\'t update ($code).';
  }

  @override
  String get updateErrorSize =>
      'The download was incomplete or the wrong size. Try again.';

  @override
  String get updateErrorAborted => 'Update cancelled.';

  @override
  String get updateErrorSignature =>
      'Not installed: the downloaded APK isn\'t signed with the same certificate as this app. Only download it from the official release page.';

  @override
  String get updateErrorUntrusted =>
      'The download link isn\'t from the PKArkTools repository on GitHub: it won\'t be downloaded.';

  @override
  String get updateErrorConflict =>
      'Android can\'t install this version over yours: it\'s signed with a different key. Export your Ark before uninstalling and installing the new one.';

  @override
  String get updateErrorStorage =>
      'Couldn\'t save the download (out of space?).';

  @override
  String get updateErrorPermission =>
      'Permission to install apps from this source is missing.';

  @override
  String get updateNoAsset => 'This release has no download for your system.';

  @override
  String get updateRetry => 'Retry';

  @override
  String get navDex => 'Dex';

  @override
  String dexSubtitle(String caught, String saves, String total) {
    return '$caught of $total caught · $saves saves';
  }

  @override
  String dexSubtitleLiving(String caught, String saves, String total) {
    return '$caught of $total in your boxes · $saves saves';
  }

  @override
  String get dexEmptyTitle => 'Your Dex is empty';

  @override
  String get dexEmptyBody =>
      'Import saves into the Ark: the Dex fills in with everything registered or caught in any of them.';

  @override
  String get dexStatCaught => 'Caught';

  @override
  String get dexStatSeen => 'Seen';

  @override
  String get dexStatShiny => 'Shiny';

  @override
  String get dexStatForms => 'Forms';

  @override
  String get dexStatOwned => 'In boxes';

  @override
  String get dexSearchHint => 'Search by name or number';

  @override
  String get dexFilterSeenOnly => 'Seen only';

  @override
  String get dexFilterShiny => 'Shiny';

  @override
  String get dexFilterLockedForms => 'Forms to unlock';

  @override
  String get dexFilterType => 'Type';

  @override
  String get dexFilterGeneration => 'Generation';

  @override
  String get dexFilterGame => 'Game';

  @override
  String get dexAnyType => 'Any type';

  @override
  String get dexAnyGeneration => 'All generations';

  @override
  String get dexAnyGame => 'All games';

  @override
  String get dexSortNumber => 'By number';

  @override
  String get dexSortName => 'By name';

  @override
  String dexResults(int count) {
    return '$count species';
  }

  @override
  String get dexNoResults => 'No species match the filters.';

  @override
  String dexGenRegion(String gen, String region) {
    return 'Gen $gen · $region';
  }

  @override
  String get dexProgress => 'Progress';

  @override
  String get dexByGeneration => 'By generation and region';

  @override
  String get dexByGame => 'By game';

  @override
  String dexGameLine(String available, String caught, int count, String seen) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saves',
      one: '1 save',
    );
    return '$caught caught · $seen seen of $available · $_temp0';
  }

  @override
  String get dexSettings => 'Dex settings';

  @override
  String get dexLivingTitle => 'Living dex';

  @override
  String get dexLivingBody =>
      'Counts a species as caught only if you have one in a box or team in some save, not just registered in its Pokédex. Shows what you are really missing.';

  @override
  String get dexLivingBadge => 'Living dex';

  @override
  String get dexStatusCaught => 'Caught';

  @override
  String get dexStatusSeen => 'Seen';

  @override
  String get dexStatusUnknown => 'Not registered';

  @override
  String get dexStatusOwned => 'In your boxes';

  @override
  String get dexBaseStats => 'Base stats';

  @override
  String get dexStatTotal => 'Total';

  @override
  String get dexAbilities => 'Abilities';

  @override
  String get dexHiddenAbility => 'hidden';

  @override
  String get dexGender => 'Gender';

  @override
  String get dexGenderless => 'Genderless';

  @override
  String dexGenderRatio(String female, String male) {
    return '$male% male · $female% female';
  }

  @override
  String get dexEvolution => 'Evolution';

  @override
  String get dexNoEvolution => 'Does not evolve.';

  @override
  String get dexForms => 'Forms';

  @override
  String get dexSpecialForms => 'Special forms';

  @override
  String get dexSpecialFormsHint =>
      'Mega Evolutions, Gigantamax and other battle forms. Unlocked by a specimen that enables them in a game where they exist; the shiny one, by a shiny specimen.';

  @override
  String get dexGames => 'Games it appears in';

  @override
  String get dexRecords => 'Your records';

  @override
  String get dexRecordsEmpty => 'No save has it registered.';

  @override
  String get dexSpecimens => 'Your specimens';

  @override
  String get dexSpecimensEmpty => 'You have none in teams or boxes.';

  @override
  String dexInParty(String slot) {
    return 'Team, slot $slot';
  }

  @override
  String dexInBox(String box, String slot) {
    return 'Box $box, slot $slot';
  }

  @override
  String get dexOpenInBox => 'Show in its box';

  @override
  String get dexNormal => 'Normal';

  @override
  String get dexShinyVariant => 'Shiny';

  @override
  String dexUnlockedBy(String game, String trainer) {
    return '$trainer · $game';
  }

  @override
  String get dexLocked => 'Locked';

  @override
  String dexHowMega(String games, String species) {
    return 'Have a $species in $games.';
  }

  @override
  String dexHowMegaForm(String form, String games, String species) {
    return 'Have a $species ($form) in $games.';
  }

  @override
  String dexHowGmax(String species) {
    return 'Have a $species with the Gigantamax Factor in Sword/Shield.';
  }

  @override
  String get dexHowUltra =>
      'Have a fused Necrozma (Dusk Mane or Dawn Wings) in Ultra Sun/Ultra Moon.';

  @override
  String get dexHowShiny => 'The shiny one needs a shiny specimen.';

  @override
  String dexItemInBag(String item, String where) {
    return '$item in the bag: $where';
  }

  @override
  String dexItemMissing(String item) {
    return '$item: not in the bag of those saves';
  }

  @override
  String get dexGigantamax => 'Gigantamax';

  @override
  String get dexFormOwned => 'You have this form';

  @override
  String get dexFormMissing => 'No specimen';

  @override
  String dexEvoLevel(String level) {
    return 'Level $level';
  }

  @override
  String get dexEvoLevelUp => 'Level up';

  @override
  String get dexEvoFriendship => 'High friendship';

  @override
  String get dexEvoFriendshipDay => 'High friendship, daytime';

  @override
  String get dexEvoFriendshipNight => 'High friendship, nighttime';

  @override
  String get dexEvoTrade => 'Trade';

  @override
  String dexEvoTradeItem(String item) {
    return 'Trade holding $item';
  }

  @override
  String dexEvoTradeWith(String species) {
    return 'Trade for $species';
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
    return '$level, daytime';
  }

  @override
  String dexEvoNight(String level) {
    return '$level, nighttime';
  }

  @override
  String dexEvoDusk(String level) {
    return '$level, at dusk';
  }

  @override
  String dexEvoHeldDay(String item) {
    return 'Level up holding $item, daytime';
  }

  @override
  String dexEvoHeldNight(String item) {
    return 'Level up holding $item, nighttime';
  }

  @override
  String dexEvoKnowMove(String move) {
    return 'Level up knowing $move';
  }

  @override
  String dexEvoMoveType(String type) {
    return 'Level up knowing a $type-type move';
  }

  @override
  String dexEvoTeammate(String species) {
    return 'Level up with $species in the team';
  }

  @override
  String get dexEvoLocation => 'Level up at a special location';

  @override
  String dexEvoStats(String level) {
    return '$level, depending on Attack and Defense';
  }

  @override
  String dexEvoRandom(String level) {
    return '$level (random)';
  }

  @override
  String get dexEvoOther => 'Special method';

  @override
  String get dexPrev => 'Previous';

  @override
  String get dexNext => 'Next';

  @override
  String dexFormsCount(int count) {
    return '$count forms';
  }

  @override
  String dexLockedCount(int count) {
    return '$count to unlock';
  }

  @override
  String dexShinyCount(int count) {
    return '$count shiny';
  }

  @override
  String get dexAllSpecies => 'All';

  @override
  String get dexMissingSpecies => 'Missing';

  @override
  String get dexCaughtSpecies => 'Caught';

  @override
  String get sectionShadow => 'Shadow Pokémon';

  @override
  String get shadowStateShadow => 'Shadow: heart closed';

  @override
  String get shadowStatePurified => 'Purified';

  @override
  String shadowIdLabel(String id) {
    return 'Shadow ID $id';
  }

  @override
  String get shadowGauge => 'Heart gauge';

  @override
  String shadowGaugeHint(String max) {
    return 'Remaining, from 0 to $max. At 0 it can be purified in-game.';
  }

  @override
  String get shadowGaugeUnknown =>
      'Remaining (this ID\'s maximum is not in the tables).';

  @override
  String get shadowPurify => 'Mark as purified…';

  @override
  String get shadowPurifyTitle => 'Mark as purified?';

  @override
  String get shadowPurifyBody =>
      'In-game, purification opens the heart at the Purify Chamber or the Relic Stone: it grants the National Ribbon, the stored experience and sometimes new moves. Here only the state changes and the National Ribbon is added; experience and moves stay as they are. A Shadow Pokémon cannot leave Colosseum/XD until purified.';

  @override
  String get shadowPurifyConfirm => 'Purify';

  @override
  String get shadowRevert => 'Make Shadow again…';

  @override
  String get shadowRevertTitle => 'Make it Shadow again?';

  @override
  String get shadowRevertBody =>
      'A purified Pokémon never becomes Shadow again in-game. Only use it to undo a change: the heart closes with a full gauge and the National Ribbon is removed.';

  @override
  String get shadowRevertConfirm => 'Make Shadow';

  @override
  String get shadowCannotLeaveNote =>
      'It cannot be moved to another game until purified.';

  @override
  String get shadowPurifiedNote =>
      'It was Shadow; purification granted the National Ribbon.';

  @override
  String get navRibbonHunter => 'Ribbon Hunter';

  @override
  String get navRibbonsShort => 'Ribbons';

  @override
  String get rmSubtitle =>
      'Pick any Pokémon and see every ribbon a single specimen can earn, from the oldest generation to the newest.';

  @override
  String get rmSearchHint => 'Search a species or form (name or number)';

  @override
  String get rmRanking => 'Ranking by tiers';

  @override
  String get rmRankingShort => 'Ranking';

  @override
  String get rmRankingSubtitle =>
      'Species and forms grouped by the most ribbons they can earn by playing today. Open a tier to see every one in it.';

  @override
  String get rmSeeRanking => 'See the ranking';

  @override
  String rmTierCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n species & forms',
      one: '1 species or form',
    );
    return '$_temp0';
  }

  @override
  String rmTierPos(int n) {
    return 'Tier $n';
  }

  @override
  String rmTierOriginAll(String kind, String games) {
    return 'Common origin: $kind in $games';
  }

  @override
  String rmTierOriginMost(String kind, String games, int n, int total) {
    return 'Most common origin: $kind in $games ($n of $total)';
  }

  @override
  String get rmTierFilterHint => 'Filter this tier (name or number)';

  @override
  String rmTierOfRanking(int n, int count, String species) {
    return 'Tier $n of $count in the ranking · $species';
  }

  @override
  String get rmTierNotFound => 'That tier doesn\'t exist.';

  @override
  String rmRibbons(int n) {
    return '$n ribbons';
  }

  @override
  String get rmMaxToday => 'Max today';

  @override
  String get rmOrigin => 'Recommended origin';

  @override
  String rmGen(String gen) {
    return 'Gen $gen';
  }

  @override
  String get rmTimeline => 'Route to Ribbon Master, game by game';

  @override
  String get rmTransferOnly => 'No new ribbons here: it\'s a transfer step.';

  @override
  String rmAlsoHere(String list) {
    return 'Also here: $list';
  }

  @override
  String get rmUnavailable => 'Not available today';

  @override
  String get rmUnavailableBody =>
      'Event ribbons (they come from the origin; the distribution has ended) and closed online services. They do not add to the maximum.';

  @override
  String get rmClosedOnline => 'Closed service';

  @override
  String get rmEventOnly => 'From the origin event (distribution ended)';

  @override
  String get rmOnline => 'Online';

  @override
  String get rmMarks => 'Marks';

  @override
  String rmMarksPost(String list) {
    return 'Once caught, it can earn in Scarlet/Violet: $list.';
  }

  @override
  String rmMarksCapture(String games, int n) {
    return 'If you catch it in $games it can also carry one encounter mark ($n possible, at most one per specimen).';
  }

  @override
  String get rmMarksNote =>
      'Marks don\'t add to the total: they\'re only given on capture.';

  @override
  String rmMemory(String battle, String contest, int n) {
    return 'When it moves to Gen 6 its Gen 3–4 contest ($contest) and battle ($battle) ribbons become the Contest and Battle Memory ribbons: in the final game you\'ll see $n ribbons.';
  }

  @override
  String get rmYourSpecimens => 'Your specimens of this species';

  @override
  String rmSpecimenLine(int have, int missing) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other: '$have ribbons',
      one: '1 ribbon',
    );
    return '$_temp0 · $missing left that it can still earn';
  }

  @override
  String rmSpecimenComplete(int have) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other: '$have ribbons',
      one: '1 ribbon',
    );
    return '$_temp0 · nothing left from its game';
  }

  @override
  String get rmSpecimensEmpty =>
      'There are no specimens of this form in your Ark.';

  @override
  String rmMissingTitle(int n) {
    return 'Missing ($n)';
  }

  @override
  String get rmShare => 'Share guide';

  @override
  String get rmCopyText => 'Copy text for forums';

  @override
  String get rmCopied => 'Guide copied to the clipboard';

  @override
  String get rmSaveImage => 'Save as image';

  @override
  String rmImageSaved(String path) {
    return 'Image saved: $path';
  }

  @override
  String get rmOpenGuide => 'Ribbon Hunter guide';

  @override
  String get rmKindEgg => 'egg';

  @override
  String get rmKindWild => 'wild';

  @override
  String get rmKindStatic => 'static encounter';

  @override
  String get rmKindGift => 'gift';

  @override
  String get rmKindTrade => 'in-game trade';

  @override
  String get rmKindShadow => 'Shadow Pokémon';

  @override
  String get rmKindRaid => 'raid';

  @override
  String get rmKindGo => 'Pokémon GO';

  @override
  String get rmKindEvent => 'event (distribution ended)';

  @override
  String get rmNoGuide => 'There\'s no guide for this form.';

  @override
  String rmResults(int n) {
    return '$n results';
  }

  @override
  String get rmHowTitle => 'How it\'s calculated';

  @override
  String get rmHowBody =>
      'We pick the origin that allows the most ribbons (the oldest possible), walk the transfer graph forward only and add up the ribbons you can earn today by playing, offline or online. Each ribbon counts once, in the first game where it can be earned. The rules and each species/form\'s availability are checked against PKHeX.';

  @override
  String get rmOriginEvent =>
      'This species only originates from events or distributions, and they have ended: event ribbons count as origin ribbons and cannot be obtained today.';

  @override
  String rmStepCount(int n) {
    return '+$n';
  }

  @override
  String rmFormsLabel(String list) {
    return 'Can be: $list';
  }

  @override
  String get rmMemoryTitle => 'Gen 3–4 memories';

  @override
  String rmContestG3(int n) {
    return 'Hoenn contests ($n)';
  }

  @override
  String rmContestG4(int n) {
    return 'Sinnoh Super Contests ($n)';
  }

  @override
  String get rmContestOrderG3 =>
      'Each condition is won in order: Normal → Super → Hyper → Master. Any species can enter.';

  @override
  String get rmContestOrderG4 =>
      'Each condition is won in order: Normal → Great → Ultra → Master (Hearthome City). Any species except Ditto and Unown.';

  @override
  String get shadowCreate => 'Shadow Pokémon';

  @override
  String get shadowCreateDesc =>
      'One of the Shadow Pokémon snagged in this game, just as the game would give it.';

  @override
  String get shadowPickTitle => 'Choose a Shadow Pokémon';

  @override
  String get shadowPickSearch => 'Search species or place';

  @override
  String shadowPickEntry(String id, String level, String place) {
    return 'Lv. $level · Shadow ID $id · $place';
  }

  @override
  String get shadowPickEmpty => 'No Shadow Pokémon matches.';

  @override
  String get shadowPickShadow => 'Shadow';

  @override
  String get shadowPickPurified => 'Purified';

  @override
  String get shadowPickCreate => 'Create';

  @override
  String get shadowPickHint =>
      'Species, level, moves, place, Ball, Shadow ID and heart gauge as in the game; PID and IVs generated respecting the trainer\'s team locks.';

  @override
  String get shadowMoveNoteColo =>
      'While Shadow it uses Shadow Rush: the game adds it from the Shadow ID, it is not stored in the Pokémon.';

  @override
  String get shadowMoveNoteXd =>
      'While Shadow it uses its Shadow moves: the game adds them from the Shadow ID, they are not stored in the Pokémon.';

  @override
  String get shadowMakeShadow => 'Make it a Shadow Pokémon…';

  @override
  String get shadowMakeShadowHint =>
      'Replace it with one of this game\'s Shadow Pokémon.';

  @override
  String get shadowChangeEncounter => 'Change Shadow Pokémon…';

  @override
  String get shadowApplyTitle => 'Replace with this Shadow Pokémon?';

  @override
  String get shadowApplyBody =>
      'Species, level, moves, PID, IVs, place, Ball and Shadow state are replaced with the encounter\'s, as the game would snag it. This Pokémon\'s nickname and other changes are lost.';

  @override
  String get shadowApplyConfirm => 'Replace';

  @override
  String get yesLabel => 'Yes';

  @override
  String get eventsTitle => 'Events (Mystery Gift)';

  @override
  String get eventsPickTitle => 'Create from an event';

  @override
  String eventsSubtitle(int count) {
    return '$count official distributions from PKHeX\'s database, Gen 3 to Gen 9. All have ended: you can look up their data, export the card and recreate them in a compatible save.';
  }

  @override
  String get eventsFilterGen => 'Generation';

  @override
  String get eventsFilterGame => 'Game';

  @override
  String get eventsFilterYear => 'Year';

  @override
  String get eventsFilterRegion => 'Region';

  @override
  String get eventsFilterLanguage => 'Language';

  @override
  String get eventsFilterShiny => 'Shiny';

  @override
  String get eventsFilterType => 'Distribution';

  @override
  String get eventsAll => 'All';

  @override
  String get eventsShinyYes => 'Shiny or can be';

  @override
  String get eventsShinyNo => 'Not shiny';

  @override
  String get eventsRegionJapan => 'Japan';

  @override
  String get eventsRegionInternational =>
      'West (English, French, Italian, German, Spanish)';

  @override
  String get eventsRegionKorea => 'Korea';

  @override
  String get eventsRegionChina => 'China and Taiwan';

  @override
  String get eventsTypeCard => 'Mystery Gift card';

  @override
  String get eventsTypeHome => 'Pokémon HOME';

  @override
  String get eventsTypeGen3 => 'Gen 3 event (cartridge, e-Reader, stores)';

  @override
  String get eventsTypePokemonCenter => 'Pokémon Center (Gen 3)';

  @override
  String get eventsEmpty => 'No event matches these filters.';

  @override
  String eventsCount(int count) {
    return '$count events';
  }

  @override
  String eventsEntry(String games, int nGen, int nLevel) {
    return 'Gen $nGen · Lv. $nLevel · $games';
  }

  @override
  String eventsManyLanguages(int count) {
    return '$count languages';
  }

  @override
  String eventsCardNo(int nId) {
    return 'Card #$nId';
  }

  @override
  String get eventsEnded => 'Distribution ended';

  @override
  String get eventsDetailCard => 'Card';

  @override
  String get eventsDetailMethod => 'PID/IV method';

  @override
  String get eventsDetailGames => 'Games';

  @override
  String get eventsDetailDate => 'Date';

  @override
  String eventsDetailWindow(String end, String start) {
    return 'From $start to $end';
  }

  @override
  String eventsDetailWindowOpen(String start) {
    return 'Since $start';
  }

  @override
  String get eventsDetailShiny => 'Shiny';

  @override
  String get eventsDetailEgg => 'Egg';

  @override
  String get eventsDetailLevel => 'Level';

  @override
  String get eventsDetailOt => 'Original trainer';

  @override
  String get eventsDetailOtRecipient => 'The receiving trainer\'s';

  @override
  String get eventsDetailId => 'ID';

  @override
  String get eventsDetailBall => 'Poké Ball';

  @override
  String get eventsDetailLocation => 'Met location';

  @override
  String get eventsDetailMoves => 'Moves';

  @override
  String get eventsDetailRelearn => 'Relearn moves';

  @override
  String get eventsDetailItem => 'Held item';

  @override
  String get eventsDetailNature => 'Nature';

  @override
  String get eventsDetailIvs => 'IVs';

  @override
  String get eventsDetailRandom => 'Random';

  @override
  String get eventsDetailRibbons => 'Ribbons and marks';

  @override
  String get eventsDetailFateful => 'Fateful encounter';

  @override
  String get eventsShinyNever => 'Never';

  @override
  String get eventsShinyRandom => 'Can be (random PID)';

  @override
  String get eventsShinyAlways => 'Always';

  @override
  String get eventsShinyStar => 'Always (star)';

  @override
  String get eventsShinySquare => 'Always (square)';

  @override
  String get eventsShinyFixed => 'Card\'s fixed PID';

  @override
  String eventsNotCreatable(String reason) {
    return 'PKHeX cannot generate this event legally ($reason): it can only be looked up.';
  }

  @override
  String get eventsGen3Rng =>
      'Its shiny PID comes from the Gen 3 RNG with the receiving trainer\'s ID: it cannot be recreated.';

  @override
  String get eventsLanguagePick => 'Pokémon language';

  @override
  String get eventsCreateShiny => 'Create shiny';

  @override
  String eventsOtherGame(String games) {
    return 'It was distributed for $games: it will be created with that origin game (as if traded in).';
  }

  @override
  String get eventsCreateHere => 'Create in this save';

  @override
  String eventsExportCard(String ext) {
    return 'Export card (.$ext)';
  }

  @override
  String get createFromEvent => 'From an event';

  @override
  String get createFromEventDesc =>
      'An official gift (Mystery Gift) with its fixed data: OT, ID, moves, ribbons';

  @override
  String get importEventCard => 'Import event card';

  @override
  String get importEventCardDesc =>
      'A .pgt, .pcd, .wc4, .pgf, .wc6, .wc7, .wb7, .wc8, .wb8, .wa8, .wc9 or .wa9 file';

  @override
  String get eventCardUnknown =>
      'Unknown card: it is not in PKHeX\'s event database.';

  @override
  String eventCardWrongGame(String games) {
    return 'This card is for $games: it cannot be received in this save.';
  }

  @override
  String eventCreated(String name) {
    return 'Event created: $name';
  }

  @override
  String get dexEventsButton => 'Events';

  @override
  String dexSpeciesEvents(int count) {
    return '$count official events (distribution ended)';
  }

  @override
  String get livingDexButton => 'Generate a Living Dex in this save';

  @override
  String get livingDexButtonDesc =>
      'One legal Pokémon of every species and form the game supports, in Pokédex order, with your trainer data';

  @override
  String get livingDexKindTitle => 'Normal or shiny Living Dex?';

  @override
  String get livingDexNormal => 'Normal';

  @override
  String get livingDexNormalDesc => 'No shiny Pokémon';

  @override
  String get livingDexShiny => 'Shiny';

  @override
  String get livingDexShinyDesc =>
      'Shiny wherever the game allows it; locked ones stay normal';

  @override
  String get livingDexConfirmTitle => 'Overwrite the boxes?';

  @override
  String livingDexConfirmBody(String game, int n, int nBoxes, int nCurrent) {
    return 'The $nBoxes boxes of this save will be overwritten ($nCurrent Pokémon stored now); the party is not touched. The previous version stays in the Ark history and you can go back to it.\n\n$n Pokémon from $game will be created, each from a real encounter in the game (egg, static or wild) or from an official event for mythicals and legendaries that only existed that way, with your name, ID, gender and language.';
  }

  @override
  String livingDexNoFit(String last, int n, int nSlots) {
    return 'Not everything fits: there are $nSlots slots and the Living Dex has $n. The boxes will be filled as far as they go (up to $last).';
  }

  @override
  String livingDexShinyNote(int n) {
    return '$n will stay normal (shiny impossible: the game or the encounter does not allow it).';
  }

  @override
  String livingDexExcludedNote(int n) {
    return 'Battle-only forms (Megas, Gigantamax, Primal, weather Castform, Sunshine Cherrim, Zen Darmanitan, Blade Aegislash, Pirouette Meloetta, Busted Mimikyu, School Wishiwashi…), fusions (Kyurem, Necrozma, Calyrex) and Totem Pokémon are not included. Neither are species without an encounter of their own in this version ($n: only by trade, HOME or another version).';
  }

  @override
  String get livingDexGenerate => 'Generate and save';

  @override
  String get livingDexWorking => 'Generating the Living Dex…';

  @override
  String livingDexDone(int n, int nShiny) {
    return 'Living Dex saved to the Ark: $n Pokémon ($nShiny shiny).';
  }

  @override
  String livingDexDoneLeft(int n) {
    return '$n did not fit; you can generate them in another save.';
  }

  @override
  String livingDexNote(String kind, int n) {
    return '$kind Living Dex ($n Pokémon)';
  }

  @override
  String get livingDexKindNormal => 'Normal';

  @override
  String get livingDexKindShiny => 'Shiny';

  @override
  String get livingDexUnsupported =>
      'The Living Dex is not available for this game.';

  @override
  String get livingDexReadOnly =>
      'This save is damaged and was opened read-only.';

  @override
  String get dexEventOnlyEnded => 'Event only · distribution ended';

  @override
  String get dexEventOnlyEndedDesc =>
      'This species was only obtainable from official events or distributions that have ended; its origin is the event.';

  @override
  String get giftTrayTitle => 'How do you want to receive the card?';

  @override
  String get giftTrayInGame => 'In the game\'s Mystery Gift tray';

  @override
  String get giftTrayInGameDesc =>
      'It stays as a received card and you pick it up in the game from the delivery person, as in the original distribution';

  @override
  String get giftTrayInSlot => 'Create the Pokémon in this slot';

  @override
  String get giftTrayInSlotDesc =>
      'With the data the game applies when receiving it';

  @override
  String giftTrayDone(String title) {
    return 'Card “$title” is in the game\'s tray: pick it up from the delivery person.';
  }

  @override
  String editGiftCard(String title) {
    return 'Mystery Gift card: $title';
  }

  @override
  String get livingDexSummaryTitle => 'Living Dex saved';

  @override
  String get livingDexSummaryNone =>
      'Everything the game supports was generated.';

  @override
  String get livingDexSummaryMissing =>
      'What was not generated (or stayed normal), by reason:';

  @override
  String get ldReasonBattleOnly => 'Battle-only forms';

  @override
  String get ldReasonFused => 'Fusions, Totem and Noble Pokémon';

  @override
  String get ldReasonBoxReverts => 'Revert to their base form in the box';

  @override
  String get ldReasonEventOnly => 'Event only (distribution ended)';

  @override
  String get ldReasonNeedsRegion => 'Need another console region';

  @override
  String get ldReasonNotObtainable =>
      'No encounter of their own in this version (other version, trade or HOME)';

  @override
  String get ldReasonShinyImpossible => 'Shiny impossible: they stayed normal';

  @override
  String get ldReasonDoesNotFit => 'Did not fit in the boxes';

  @override
  String get transferTo => 'Transfer to another save…';

  @override
  String get transferPokemonMenu => 'Transfer Pokémon…';

  @override
  String get transferTitle => 'Transfer Pokémon';

  @override
  String get transferIntro =>
      'Take Pokémon to another save in the Ark, even from another generation, following the rules of Pal Park, Poké Transfer, Poké Transporter, Bank and HOME. Both saves are stored as new copies; the previous ones stay in the history.';

  @override
  String get transferStepPokemon => 'Pokémon';

  @override
  String transferSelectedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n selected',
      one: '1 selected',
      zero: 'None selected',
    );
    return '$_temp0';
  }

  @override
  String get transferSelectAll => 'All';

  @override
  String get transferSelectNone => 'None';

  @override
  String get transferStepDestination => 'Destination save';

  @override
  String get transferNoDestinations =>
      'There is no other save in the Ark to transfer to.';

  @override
  String get transferStepWhere => 'Where to put them';

  @override
  String get transferFirstFree => 'First free slot';

  @override
  String transferFromBox(String box) {
    return 'From $box';
  }

  @override
  String get transferStepPreview => 'Preview';

  @override
  String get transferStepMode => 'Mode';

  @override
  String get transferModeMove => 'Move';

  @override
  String get transferModeCopy => 'Copy';

  @override
  String get transferModeMoveDesc => 'It leaves the source save, as in HOME.';

  @override
  String get transferModeCopyDesc => 'The original stays where it is.';

  @override
  String get transferCloneWarning =>
      'Some Pokémon have a HOME tracker: the copy would share it, and PKHeX (and HOME) would see it as a clone of the original.';

  @override
  String get transferCloneConfirm => 'Copy anyway as a clone';

  @override
  String transferConfirm(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Transfer $n Pokémon',
      one: 'Transfer 1 Pokémon',
    );
    return '$_temp0';
  }

  @override
  String transferDone(String game, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Pokémon transferred to $game.',
      one: '1 Pokémon transferred to $game.',
    );
    return '$_temp0';
  }

  @override
  String transferNoteTo(String game, int n) {
    return 'Received $n Pokémon from $game';
  }

  @override
  String transferNoteFrom(String game, int n) {
    return 'Sent $n Pokémon to $game';
  }

  @override
  String get transferDirty =>
      'Save or discard this save\'s changes before transferring.';

  @override
  String transferRoute(String route) {
    return 'Route: $route';
  }

  @override
  String transferGoesTo(String slot) {
    return 'Goes to $slot';
  }

  @override
  String get transferNoChanges => 'No relevant changes.';

  @override
  String transferChangeMoves(String after, String before) {
    return 'Moves: $before → $after';
  }

  @override
  String transferChangeBall(String after, String before) {
    return 'Ball: $before → $after';
  }

  @override
  String transferChangeItemRemoved(String item) {
    return 'Held item removed: $item';
  }

  @override
  String transferChangeItem(String after, String before) {
    return 'Held item: $before → $after';
  }

  @override
  String transferChangeRibbonsKept(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Keeps $n ribbons',
      one: 'Keeps 1 ribbon',
    );
    return '$_temp0';
  }

  @override
  String transferChangeRibbonsLost(String list) {
    return 'Ribbons that don\'t exist at the destination: $list';
  }

  @override
  String transferChangeNickname(String after, String before) {
    return 'Name: $before → $after';
  }

  @override
  String transferChangeAbility(String after, String before) {
    return 'Ability: $before → $after';
  }

  @override
  String transferChangeLevel(String after, String before) {
    return 'Level: $before → $after';
  }

  @override
  String get transferChangeForm => 'Changes form';

  @override
  String get transferChangeIvs =>
      'New IVs: Virtual Console gives 3 perfect IVs (5 for Mew and Celebi)';

  @override
  String get transferChangeNature => 'Nature changes';

  @override
  String get transferBlockBackwards =>
      'It can\'t go back to an older generation.';

  @override
  String get transferBlockNoRoute =>
      'There\'s no official way to take it to that game.';

  @override
  String get transferBlockShadow =>
      'It\'s a Shadow Pokémon: purify it in Colosseum or XD first.';

  @override
  String get transferBlockEgg =>
      'Eggs can only be traded between games of the same generation.';

  @override
  String get transferBlockSpecies =>
      'This species doesn\'t exist in the destination game.';

  @override
  String get transferBlockForm => 'This form can\'t go to that game.';

  @override
  String get transferBlockBdsp =>
      'Spinda and Nincada can\'t enter or leave Brilliant Diamond and Shining Pearl.';

  @override
  String get transferBlockLetsGo =>
      'Only Pokémon that came from Let\'s Go can return to it.';

  @override
  String get transferBlockGbLanguage =>
      'Japanese and international Game Boy saves can\'t trade.';

  @override
  String get transferBlockGen1 =>
      'The species, its moves or item don\'t exist in Gen 1.';

  @override
  String get transferBlockUnsupported =>
      'Colosseum and XD can\'t receive Pokémon from other games here.';

  @override
  String get transferSkipNoSpace =>
      'There\'s no room left in the destination boxes.';

  @override
  String get transferSkipLocked => 'It\'s in a locked slot.';

  @override
  String get transferSkipLastInParty =>
      'It\'s the last one in the party: the party can\'t be empty.';

  @override
  String get transferHomeTitle => 'This transfer goes through Pokémon HOME';

  @override
  String get transferHomeBody =>
      'The app can only guarantee continuity up to Alola (Gen 7: Sun/Moon, Ultra Sun/Ultra Moon and Pokémon Bank). To reach a Switch game, the Pokémon needs a HOME tracker: the app generates it on your device, not HOME\'s servers. PKHeX accepts it, but we can\'t guarantee how the real HOME would treat it: we recommend not uploading Pokémon transferred this way to HOME.';

  @override
  String get transferHomeAck => 'I understand';

  @override
  String get transferAlolaButton =>
      'Take it to Alola and continue with Bank/HOME';

  @override
  String get transferAlolaRecommended =>
      'Recommended: take it with the app to an Alola game and continue from there with the official Pokémon Bank and HOME, so HOME assigns its own tracker.';

  @override
  String get transferAlolaNone =>
      'For that you need a Sun/Moon or Ultra Sun/Ultra Moon save in the Ark.';

  @override
  String get transferAlolaPick => 'Choose the Alola save';

  @override
  String get transferGuideButton => 'How to continue with Bank and HOME';

  @override
  String get transferGuideTitle => 'From Alola to Switch with Bank and HOME';

  @override
  String get transferGuideBody =>
      '1. Export the Alola save from the Ark and put it on your 3DS.\n2. On the 3DS, open Pokémon Bank and deposit the Pokémon (Poké Transporter is only needed for Gen 5 and Virtual Console).\n3. In Pokémon HOME (mobile or Switch), use “Pokémon Bank” to move the Bank box to HOME.\n4. On the Switch, open HOME and take the Pokémon to Sword/Shield, Brilliant Diamond/Shining Pearl, Legends: Arceus, Scarlet/Violet or Legends: Z-A.\n\nPokémon Bank only works on a 3DS that already has it installed: the 3DS eShop closed in 2023. Let\'s Go doesn\'t use Bank: it goes to HOME directly from its own game.';

  @override
  String get transferLegality => 'Legality at the destination';

  @override
  String get transferNothingReady =>
      'None of the selected Pokémon can be transferred to that save.';

  @override
  String transferFailed(String error) {
    return 'Couldn\'t transfer: $error';
  }

  @override
  String get toolsDexNumber => 'Dex number';

  @override
  String get toolsType => 'Type';

  @override
  String get toolsGeneration => 'Generation';

  @override
  String get toolsLivingDexEachSpeciesIn =>
      'Living dex (each species in its slot)';

  @override
  String get toolsLevel => 'Level';

  @override
  String get toolsShinyFirst => 'Shiny first';

  @override
  String get toolsSortBoxes => 'Sort boxes';

  @override
  String get toolsOrderBy => 'Order by';

  @override
  String get toolsScope => 'Scope';

  @override
  String get toolsAllBoxes => 'All boxes';

  @override
  String get toolsFrom => 'From';

  @override
  String get toolsTo => 'to';

  @override
  String get toolsAlreadySortedNothingToMove =>
      'Already sorted: nothing to move.';

  @override
  String toolsSlotsChangeYouCanUndo(Object moved) {
    return '$moved slots change. You can undo it.';
  }

  @override
  String toolsDuplicatesGoAfterTheLast(Object overflow) {
    return '$overflow duplicates go after the last number.';
  }

  @override
  String get toolsApplyOrder => 'Apply order';

  @override
  String get toolsOfficialFormat => 'Official format';

  @override
  String get toolsRegulation => 'Regulation';

  @override
  String get toolsYourPokemon => 'Your Pokémon';

  @override
  String get toolsSearchPokemon => 'Search Pokémon';

  @override
  String toolsDatesNotConfirmedByAn(Object datesSource) {
    return 'Dates not confirmed by an official source ($datesSource).';
  }

  @override
  String get toolsRules => 'Rules';

  @override
  String get toolsViewSource => 'View source';

  @override
  String toolsAllowed(Object allowedCount) {
    return 'Allowed ($allowedCount)';
  }

  @override
  String toolsBannedRestrictedLegendariesAndMythicals(Object bannedCount) {
    return 'Banned: restricted legendaries and mythicals ($bannedCount)';
  }

  @override
  String toolsDoubleBattlesVGCTeamOf(
    Object teamSize,
    Object bringDoubles,
    Object bringSingles,
  ) {
    return 'Double battles (VGC): team of $teamSize, bring $bringDoubles. Singles: bring $bringSingles.';
  }

  @override
  String toolsLevelHigherLevelPokemon(Object level) {
    return 'Level $level: higher-level Pokémon are scaled down to $level.';
  }

  @override
  String get toolsSpeciesClauseNoRepeatedSpecies =>
      'Species clause: no repeated species.';

  @override
  String toolsItemClauseEachItemAt(Object itemClause) {
    return 'Item clause: each item at most $itemClause time.';
  }

  @override
  String get toolsRestrictedLegendariesAndMythicalsAre =>
      'Restricted legendaries and mythicals are banned.';

  @override
  String toolsMegaEvolutionAvailableForSpecies(Object megaSpeciesCount) {
    return 'Mega Evolution available for $megaSpeciesCount species.';
  }

  @override
  String get toolsOpenTeamSheets => 'Open Team Sheets.';

  @override
  String get toolsAllowedItemsTheSourceHas =>
      'Allowed items: the source has no complete list; check it in the game.';

  @override
  String toolsOfPokemonInYour(
    Object eligible,
    Object allCount,
    Object formatName,
  ) {
    return '$eligible of $allCount Pokémon in your saves are eligible for $formatName.';
  }

  @override
  String get toolsToUseThemTheyMust =>
      'To use them they must reach Pokémon Champions through Pokémon HOME.';

  @override
  String get toolsEligibleOnly => 'Eligible only';

  @override
  String get toolsThereAreNoPokemon => 'There are no Pokémon in the Ark.';

  @override
  String get toolsHasAMegaEvolution => 'Has a Mega Evolution';

  @override
  String toolsPokemonAddedToThe(Object added) {
    return '$added Pokémon added to the draft.';
  }

  @override
  String get toolsBoxesSorted => 'Boxes sorted.';

  @override
  String get toolsUndo => 'Undo';

  @override
  String get toolsImportFromShowdown => 'Import from Showdown';

  @override
  String get toolsTeamToShowdown => 'Team to Showdown';

  @override
  String get toolsPasteOneOrMorePok =>
      'Paste one or more Pokémon in Pokémon Showdown format.';

  @override
  String get toolsAnalyze => 'Analyze';

  @override
  String get toolsParty => 'Party';

  @override
  String get toolsBoxes => 'Boxes';

  @override
  String get toolsNoPokemonFoundIn => 'No Pokémon found in the text.';

  @override
  String toolsOnlyRoomForOf(Object room, Object okCount) {
    return 'Only room for $room of $okCount.';
  }

  @override
  String toolsAddToTheSave(Object count) {
    return 'Add $count to the save';
  }

  @override
  String get toolsNoWarnings => 'No warnings.';

  @override
  String get toolsShowdownText => 'Showdown text';

  @override
  String get toolsNoPokemon => '(no Pokémon)';

  @override
  String get toolsCopy => 'Copy';

  @override
  String get toolsShare => 'Share';

  @override
  String get toolsShareCard => 'Share card';

  @override
  String get toolsSavedTo => 'Saved to';

  @override
  String get toolsSavePNG => 'Save PNG';

  @override
  String get toolsNoShareMenuOnThis =>
      'No share menu on this system: use “Save PNG”.';

  @override
  String get toolsShiny => 'Shiny';

  @override
  String get toolsNature => 'Nature';

  @override
  String get toolsAbility => 'Ability';

  @override
  String get toolsItem => 'Item';

  @override
  String get toolsTeraType => 'Tera Type';

  @override
  String get toolsStellar => 'Stellar';

  @override
  String get toolsOrigin => 'Origin';

  @override
  String get toolsRibbons => 'Ribbons';

  @override
  String get toolsMoves => 'Moves';

  @override
  String get toolsMadeWithPKArkTools => 'Made with PKArkTools';

  @override
  String get toolsCopiedToClipboard => 'Copied to clipboard';

  @override
  String toolsBoxesSortedNote(int count) {
    return 'Boxes sorted ($count slots)';
  }

  @override
  String get clonesSection => 'HOME clones';

  @override
  String get clonesSectionDesc =>
      'Every Pokémon that goes through HOME gets a unique tracker. If two Pokémon in your saves share one, they are copies of the same Pokémon: HOME may reject or flag them.';

  @override
  String get clonesCheck => 'Find clones in the Ark';

  @override
  String get clonesNone => 'No clones: no HOME tracker is repeated.';

  @override
  String clonesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pokémon are repeated',
      one: '1 Pokémon is repeated',
    );
    return '$_temp0 (same HOME tracker).';
  }

  @override
  String get clonesRecheck => 'Check again';

  @override
  String clonesTracker(String tracker, int count) {
    return 'Tracker $tracker · $count copies';
  }

  @override
  String get aboutNotAffiliated =>
      'PKArkTools is not affiliated with Nintendo, The Pokémon Company or Game Freak. Pokémon and Pokémon character names are trademarks of their respective owners.';

  @override
  String toolsChampionsUpdatedOn(String commit, String date) {
    return 'Updated on $date · source: Showdown $commit';
  }

  @override
  String toolsChampionsEndsNext(String date, String next) {
    return 'Ends on $date. Next: $next.';
  }

  @override
  String toolsChampionsNextFrom(String date, String name) {
    return '$name (from $date)';
  }

  @override
  String get toolsChampionsNextNotAnnounced => 'not announced yet';

  @override
  String get toolsChampionsUpToDate => 'The format data is up to date.';

  @override
  String toolsChampionsUpdated(String name) {
    return 'Format data updated: $name.';
  }

  @override
  String get toolsChampionsCheckFailed =>
      'Could not check (offline?): using the saved data.';

  @override
  String get toolsChampionsFutureSchema =>
      'There is newer format data that this version cannot read: update PKArkTools.';

  @override
  String eventsDataStatus(String commit, int count, String date) {
    return '$count events · updated on $date · PKHeX $commit';
  }

  @override
  String get eventsCheckNew => 'Check for new events';

  @override
  String get eventsUpToDate => 'The event database is up to date.';

  @override
  String eventsUpdatedTo(int count) {
    return 'Event database updated: $count events.';
  }

  @override
  String get eventsCheckFailed =>
      'Could not check (offline?): using the saved database.';

  @override
  String get eventsFutureSchema =>
      'There is a newer event database that this version cannot read: update PKArkTools.';

  @override
  String get eventsNew => 'New';

  @override
  String eventsNewCount(int count) {
    return '$count new since last time';
  }

  @override
  String get shadowMarkChip => 'Shadow Pokémon';

  @override
  String get shadowMarkTooltip =>
      'Shadow Pokémon: its heart is closed. It must be purified in Colosseum or XD before it can go to another game.';

  @override
  String get shadowPurifiedTooltip =>
      'It was a Shadow Pokémon and is now purified: it can go to other games.';

  @override
  String shadowHeartProgress(String max, String percent, String value) {
    return 'Heart opened: $percent% (gauge $value / $max)';
  }

  @override
  String shadowHeartUnknown(String value) {
    return 'Heart gauge: $value';
  }

  @override
  String get navCompetitive => 'Competitive';

  @override
  String get navCompetitiveShort => 'Battle';

  @override
  String compSubtitle(String formatName) {
    return 'Pokémon Champions · $formatName';
  }

  @override
  String compRegulationUntil(String code, String date, String next) {
    return 'Regulation $code · until $date · next: $next';
  }

  @override
  String compRegulationEnded(String code, String date) {
    return 'Regulation $code ended on $date: looking for the new one\'s data…';
  }

  @override
  String get compFormatDesc =>
      'Current regulation, rules, allowed Pokémon and which of yours are eligible.';

  @override
  String get compStatsTitle => 'Stat calculator';

  @override
  String get compStatsDesc =>
      'Final stats with Champions rules (level 50, Stat Points).';

  @override
  String get compDamageTitle => 'Damage calculator';

  @override
  String get compDamageDesc => 'Damage range, KO chance and a text to share.';

  @override
  String get compTeamsTitle => 'My teams';

  @override
  String get compTeamsDesc =>
      'Teams stored in your Ark (Competitive/Teams/), checked against the regulation.';

  @override
  String get compShowdownTitle => 'Showdown';

  @override
  String get compShowdownDesc =>
      'Check a team pasted from Showdown or export one from a save.';

  @override
  String get compShowdownCheck => 'Check';

  @override
  String compShowdownPasteHint(String formatName) {
    return 'Paste a Pokémon Showdown team (English names) to see whether it is valid in $formatName.';
  }

  @override
  String get compShowdownAllowed => 'Allowed';

  @override
  String compShowdownLevel(String cap, String level) {
    return 'Level $level: adjusted to $cap.';
  }

  @override
  String get compShowdownExportTitle => 'Export a save\'s party';

  @override
  String get compShowdownImportHint =>
      'To import into a save, open it in the Ark and use “Import from Showdown”.';

  @override
  String get compTeamOk => 'The team follows the format\'s rules.';

  @override
  String get compSpecies => 'Species';

  @override
  String get compSoon => 'Coming soon';

  @override
  String get compNoMega => 'No Mega';

  @override
  String get compStatPoints => 'Points (SP)';

  @override
  String compSpTotal(int max, int used) {
    return 'Points: $used / $max';
  }

  @override
  String compChampionsRules(int perStat, int total) {
    return 'Champions: level 50, maxed IVs and Stat Points instead of EVs (up to $perStat per stat, $total in total).';
  }

  @override
  String get compLoadFromArk => 'Load from my Pokémon';

  @override
  String get compPasteShowdown => 'Paste from Showdown';

  @override
  String get compFromArkNote =>
      'Converted to Champions rules: EVs become the points that give the same stat at level 50 (not HOME\'s official conversion).';

  @override
  String get compAttacker => 'Attacker';

  @override
  String get compDefender => 'Defender';

  @override
  String get compLoadFromTeams => 'My teams';

  @override
  String get compLoadFromArkShort => 'My Pokémon';

  @override
  String get compNoTeamsToLoad => 'You have no saved teams with Pokémon yet.';

  @override
  String get compField => 'Field and conditions';

  @override
  String get compStages => 'Stat stages';

  @override
  String compSpShort(int n) {
    return 'SP $n';
  }

  @override
  String get compSwap => 'Swap';

  @override
  String get compStatus => 'Status';

  @override
  String get compStatusNone => 'None';

  @override
  String get compStatusBurn => 'Burned';

  @override
  String get compStatusPar => 'Paralyzed';

  @override
  String get compStatusPoison => 'Poisoned';

  @override
  String get compStatusSleep => 'Asleep';

  @override
  String get compHp => 'HP';

  @override
  String get compMove => 'Move';

  @override
  String get compDoubles => 'Doubles';

  @override
  String get compSingles => 'Singles';

  @override
  String get compWeather => 'Weather';

  @override
  String get compTerrain => 'Terrain';

  @override
  String get compNone => 'None';

  @override
  String get compSun => 'Sun';

  @override
  String get compRain => 'Rain';

  @override
  String get compSand => 'Sandstorm';

  @override
  String get compSnow => 'Snow';

  @override
  String get compElectricTerrain => 'Electric';

  @override
  String get compGrassyTerrain => 'Grassy';

  @override
  String get compPsychicTerrain => 'Psychic';

  @override
  String get compMistyTerrain => 'Misty';

  @override
  String get compCrit => 'Critical hit';

  @override
  String get compSpread => 'Hits both foes';

  @override
  String get compHelpingHand => 'Helping Hand';

  @override
  String get compReflect => 'Reflect';

  @override
  String get compLightScreen => 'Light Screen';

  @override
  String get compAuroraVeil => 'Aurora Veil';

  @override
  String get compPickMove => 'Pick a move.';

  @override
  String get compNoEffect => 'No effect';

  @override
  String get compNoKo => 'No KO';

  @override
  String compKoGuaranteed(String ko) {
    return 'Guaranteed $ko';
  }

  @override
  String compKoChance(String chance, String ko) {
    return '$chance% chance to $ko';
  }

  @override
  String compDamageRange(int hp, int max, int min) {
    return '$min–$max of $hp HP';
  }

  @override
  String compHits(int count) {
    return '$count hits';
  }

  @override
  String get compHitsVariable => '2–5 hits (35/35/15/15%)';

  @override
  String get compRolls => 'Rolls';

  @override
  String compNotConsidered(String what) {
    return 'Not considered: $what.';
  }

  @override
  String get compDamageLimits =>
      'Pokémon Showdown mechanics (Champions mod). KO odds ignore healing, Focus Sash and residual damage.';

  @override
  String get compUseInDamage => 'Use in damage calc';

  @override
  String get compCalcDamage => 'Calculate damage';

  @override
  String get compImport => 'Import';

  @override
  String get compImportJson => 'Import a .json';

  @override
  String get compExportJson => 'Export .json';

  @override
  String get compNewTeam => 'New team';

  @override
  String compTeamsWhere(String dir) {
    return 'Stored in your Ark, in $dir/ (backed up with everything else). Never sent anywhere.';
  }

  @override
  String get compNoTeams => 'No teams yet.';

  @override
  String compMembersNotAllowed(int count) {
    return '$count no longer allowed in the current regulation';
  }

  @override
  String compMemberNotAllowed(String code) {
    return 'Not allowed in regulation $code';
  }

  @override
  String compCopyOf(String name) {
    return '$name (copy)';
  }

  @override
  String compDeleteTeam(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get compRename => 'Rename';

  @override
  String get compDuplicate => 'Duplicate';

  @override
  String get compTeamUnreadable => 'Can\'t be read: left untouched.';

  @override
  String get compTeamsNoFolder =>
      'Teams are stored in the Ark folder and none is chosen yet. Choose it in Settings.';

  @override
  String get compChooseFolder => 'Choose folder';

  @override
  String get compTeamName => 'Team name';

  @override
  String get compTeamSaved => 'Team saved.';

  @override
  String get compTeamSaveFailed => 'Couldn\'t save:';

  @override
  String get compUnsavedTeam => 'There are unsaved changes.';

  @override
  String get compDiscard => 'Discard';

  @override
  String get compSave => 'Save';

  @override
  String get compRemoveMember => 'Remove';

  @override
  String get compNewMember => 'New';

  @override
  String get compAddMember => 'Add Pokémon';

  @override
  String get rtEntryTitle => 'My tracking';

  @override
  String get rtEntrySub =>
      'Follow the ribbons of your own Pokémon, even as they move between saves.';

  @override
  String get rtTitle => 'My ribbon tracking';

  @override
  String get rtEmpty =>
      'You\'re not tracking any Pokémon yet. Add one from your saves to see which ribbon is next and where to get it.';

  @override
  String get rtAdd => 'Add from my saves';

  @override
  String get rtPickTitle => 'Pick a Pokémon from your saves';

  @override
  String get rtPickSearch => 'Search by name, nickname or trainer';

  @override
  String get rtPickNone =>
      'There are no Pokémon with a ribbon guide left to add.';

  @override
  String get rtTrack => 'Track';

  @override
  String get rtTrackIts => 'Track its ribbons';

  @override
  String get rtTracking => 'Tracking';

  @override
  String get rtStop => 'Stop tracking';

  @override
  String get rtStopped => 'You\'re no longer tracking this Pokémon.';

  @override
  String get rtAdded => 'You\'re now tracking this Pokémon.';

  @override
  String get rtSaveFailed => 'Couldn\'t save the tracking:';

  @override
  String get rtNoFolder =>
      'Tracking is stored in the Ark folder and none is chosen yet. Choose it in Settings.';

  @override
  String rtWhere(String path) {
    return 'Stored in $path';
  }

  @override
  String rtNow(String game, String place) {
    return '$game · $place';
  }

  @override
  String rtProgress(int have, int possible, int percent) {
    return '$have of $possible possible ribbons · $percent%';
  }

  @override
  String rtNext(String ribbon) {
    return 'Next: $ribbon';
  }

  @override
  String rtNextAt(String game) {
    return 'in $game';
  }

  @override
  String get rtDone => 'It already has every ribbon it can still earn.';

  @override
  String get rtNotFound => 'Not found in your saves';

  @override
  String get rtNotFoundHint =>
      'It stays on your list and will show up again when it\'s back in one of your saves.';

  @override
  String get rtTabGrid => 'Grid';

  @override
  String get rtTabRoute => 'Route';

  @override
  String rtGen(int n) {
    return 'Generation $n';
  }

  @override
  String get rtHas => 'Has';

  @override
  String get rtMissing => 'Missing';

  @override
  String get rtImpossible => 'Impossible';

  @override
  String rtLegend(int have, int missing, int impossible) {
    return '$have have · $missing missing · $impossible impossible';
  }

  @override
  String get rtReasonEvent => 'Event or distribution only.';

  @override
  String get rtReasonClosed => 'Needed an online service that has shut down.';

  @override
  String rtReasonUnreachable(String games) {
    return 'Only in $games, which it can no longer reach.';
  }

  @override
  String get rtHere => 'It\'s here';

  @override
  String get rtPassed => 'Passed';

  @override
  String rtEarnedHere(int have, int possible) {
    return '$have of $possible ribbons here';
  }

  @override
  String rtThen(String link) {
    return 'To move on: $link';
  }

  @override
  String get rtLinkPalPark => 'Pal Park (one way)';

  @override
  String get rtLinkPokeTransfer => 'Poké Transfer (one way)';

  @override
  String get rtLinkBank => 'Poké Transporter and Bank (one way)';

  @override
  String get rtLinkBankToHome => 'Bank to HOME (one way)';

  @override
  String get rtLinkVc => 'Poké Transporter from Virtual Console (one way)';

  @override
  String get rtLinkOneWayHome => 'Pokémon HOME (one way)';

  @override
  String get rtLinkHome => 'Pokémon HOME (both ways)';

  @override
  String get rtLinkTrade => 'Trade (both ways)';

  @override
  String get compCoverageTitle => 'Coverage and weaknesses';

  @override
  String get compCoverageEmpty =>
      'Add Pokémon to the team to see its coverage.';

  @override
  String get compCoverageDefense => 'Defense by type';

  @override
  String compCoverageDefenseHelp(String reg) {
    return 'Damage each member takes from each type (regulation $reg), including abilities that change it.';
  }

  @override
  String get compCoverageWeak => 'Weak';

  @override
  String get compCoverageResist => 'Res.';

  @override
  String get compCoverageAbilityNote =>
      '* changed by the ability (or item): long-press to see it.';

  @override
  String get compCoverageOffense => 'Offensive coverage';

  @override
  String get compCoverageOffenseHelp =>
      'Types the team\'s attacking moves hit super effectively (against a single type).';

  @override
  String get compCoverageNoMoves => 'The members have no moves yet.';

  @override
  String get compCoverageAll => 'The team hits all 18 types super effectively.';

  @override
  String compCoverageMissing(int n) {
    return 'No super effective move against $n types:';
  }

  @override
  String get compSpeedTitle => 'Speed order';

  @override
  String get compSpeedDesc =>
      'Who moves first at level 50: minimum, neutral and maximum, with Choice Scarf, Tailwind, Trick Room and paralysis.';

  @override
  String get compSpeedHelp =>
      'Level 50, current regulation. Min: 0 points and a Speed-lowering nature. Neutral: 32 points and a neutral nature. Max: 32 points and a Speed-raising nature.';

  @override
  String get compSpeedTrickRoom => 'Trick Room';

  @override
  String get compSpeedScarf => 'Choice Scarf ×1.5';

  @override
  String get compSpeedTailwind => 'Tailwind ×2';

  @override
  String get compSpeedParalysis => 'Paralysis ×½';

  @override
  String get compSpeedTogglesNote =>
      'Scarf, Tailwind and paralysis apply to the chosen Pokémon; Trick Room reverses the order.';

  @override
  String get compSpeedPick => 'Compare a Pokémon';

  @override
  String get compSpeedFromTeam => 'From my teams';

  @override
  String get compSpeedClear => 'Clear';

  @override
  String get compSpeedCompareWith => 'Compare against the speed…';

  @override
  String get compSpeedMin => 'Min';

  @override
  String get compSpeedNeutral => 'Neutral';

  @override
  String get compSpeedMax => 'Max';

  @override
  String get compSpeedSelMax => 'Max: 32 points and +Spe nature';

  @override
  String get compSpeedSelTeam => 'Actual Speed of the team member';

  @override
  String compSpeedBefore(int n) {
    return 'Move before you ($n)';
  }

  @override
  String compSpeedTie(int n) {
    return 'Tie with you ($n)';
  }

  @override
  String compSpeedAfter(int n) {
    return 'You move before them ($n)';
  }

  @override
  String compSpeedListTitle(int n) {
    return 'Fastest to slowest ($n)';
  }

  @override
  String compSpeedListTitleTr(int n) {
    return 'Under Trick Room: slowest to fastest ($n)';
  }

  @override
  String eventMarkTooltip(String name) {
    return 'Event: $name';
  }

  @override
  String get gsTitle => 'Search all my saves';

  @override
  String get gsSpeciesHint => 'Species or number';

  @override
  String get gsForm => 'Form';

  @override
  String get gsAnyForm => 'Any form';

  @override
  String get gsEvent => 'Event';

  @override
  String get gsShadow => 'Shadow';

  @override
  String get gsLevelMin => 'Level from';

  @override
  String get gsLevelMax => 'Level to';

  @override
  String get gsAnyItem => 'Any item';

  @override
  String get gsRibbon => 'Ribbon';

  @override
  String get gsAnyRibbon => 'Any ribbon';

  @override
  String gsResults(int count) {
    return '$count Pokémon';
  }

  @override
  String gsAllCount(int count) {
    return '$count Pokémon in your saves';
  }

  @override
  String gsMore(int count) {
    return '+$count more: narrow the search';
  }

  @override
  String get gsNoSaves => 'There are no saves in the Ark yet.';

  @override
  String get dexCombinedTitle => 'All my saves';

  @override
  String dexCombinedBody(int count) {
    return 'Adds up the latest copy of each of your $count saves.';
  }

  @override
  String get dexCombinedSpecies => 'Species';

  @override
  String get dexCombinedForms => 'Forms';

  @override
  String get dexCombinedShowMissing => 'Show missing';

  @override
  String eventMatchesCard(String name) {
    return 'Matches the official card: $name';
  }

  @override
  String get eventOpenExplorer => 'Open events explorer';

  @override
  String stBst(String n) {
    return 'Base stat total: $n';
  }

  @override
  String stSpeedPct(String p) {
    return 'Faster than $p% of the regulation';
  }

  @override
  String stCounter(String used, String max, String left) {
    return '$used / $max · $left left';
  }

  @override
  String get stPresetFast => 'Fast attacker';

  @override
  String get stPresetTank => 'Tank';

  @override
  String get stPresetBalanced => 'Balanced';

  @override
  String get stPresetReset => 'Reset';

  @override
  String get stNatureHint =>
      'Tap a stat for ↑ (green) and another for ↓ (red). HP can’t change.';

  @override
  String get stNatureClassic => 'Nature (classic list)';

  @override
  String get stBarsLegend => 'Light: base · Color: final at Lv. 50';

  @override
  String get stModifiers => 'Modifiers';

  @override
  String get stScarf => 'Choice Scarf';

  @override
  String get stVest => 'Assault Vest';

  @override
  String get stEviolite => 'Eviolite';

  @override
  String get stStages => 'Stat stages';

  @override
  String get stTargets => 'Targets';

  @override
  String get stTargetsHelp =>
      'Combine them: the cheapest spread that meets all of them is found.';

  @override
  String get stAddTarget => 'Add target';

  @override
  String get stOutspeed => 'Outspeed';

  @override
  String get stSurvive => 'Survive an attack';

  @override
  String get stKo => 'KO a rival';

  @override
  String get stRemove => 'Remove';

  @override
  String get stRival => 'Rival';

  @override
  String get stAttacker => 'Attacker';

  @override
  String get stSpreadLabel => 'Spread';

  @override
  String get stSpreadMax => 'Max (32 + nature)';

  @override
  String get stSpreadNeutral => 'Neutral (32)';

  @override
  String get stSpreadNone => 'No points';

  @override
  String get stSpreadBuild => 'Team set';

  @override
  String get stRefLabel => 'Rival speed';

  @override
  String get stRefMin => 'Minimum';

  @override
  String get stRefNeutral0 => 'Neutral, 0 points';

  @override
  String get stRefNeutral32 => 'Neutral, 32 points';

  @override
  String get stRefMax => 'Maximum (32 + nature)';

  @override
  String get stRefExact => 'Exact number';

  @override
  String get stRefBuild => 'The team member’s';

  @override
  String get stExactSpeed => 'Exact Speed';

  @override
  String get stMyScarf => 'My Scarf';

  @override
  String get stMyTailwind => 'My Tailwind';

  @override
  String get stRivalScarf => 'Their Scarf';

  @override
  String get stRivalTailwind => 'Their Tailwind';

  @override
  String get stTrickRoom => 'Trick Room (be slower)';

  @override
  String get stIntimidate => 'Intimidate';

  @override
  String get stReq => 'Requirement';

  @override
  String get stAlways => 'Always (16/16)';

  @override
  String get stFifteen => '15 of 16';

  @override
  String get stOhko => 'OHKO';

  @override
  String get stTwoHit => '2HKO';

  @override
  String get stPickFromTeams => 'Pick from My teams';

  @override
  String stOutspeedOk(String n, String mine, String rival) {
    return '$n Speed points ($mine vs $rival)';
  }

  @override
  String stTrickOk(String mine, String rival, String n) {
    return 'Slower: $mine vs $rival (up to $n Speed points)';
  }

  @override
  String stOutspeedNo(String mine, String rival) {
    return 'Not enough: 32 points reach $mine and the rival has $rival';
  }

  @override
  String stTrickNo(String mine, String rival) {
    return 'Not slower: with 0 points you have $mine vs $rival';
  }

  @override
  String stSuggest(String opts) {
    return 'Try $opts';
  }

  @override
  String get stFixNature => 'a + Speed nature';

  @override
  String stFixPoints(String opts, String n) {
    return '$opts ($n points)';
  }

  @override
  String stSurviveOk(String hp, String def, String stat, String total) {
    return '$hp HP + $def $stat ($total points)';
  }

  @override
  String stSurviveNo(String stat, String min, String max) {
    return 'Not enough: with 32 HP and 32 $stat it deals $min–$max%';
  }

  @override
  String stKoOk(String n, String stat) {
    return '$n $stat points';
  }

  @override
  String stKoNo(String min, String max) {
    return 'Not enough: with 32 points it deals $min–$max%';
  }

  @override
  String get stNoMove => 'Pick a damaging move.';

  @override
  String stAllMet(String total, String left) {
    return 'All met with $total points ($left left).';
  }

  @override
  String stFail(String max) {
    return 'No spread meets everything within $max points.';
  }

  @override
  String stImpossible(String names) {
    return 'Can’t be met even with 32 points: $names';
  }

  @override
  String stConflict(String max, String names) {
    return 'Together they need more than $max points. Without one of these they fit: $names';
  }

  @override
  String get stApply => 'Apply spread';

  @override
  String get stSaveTeam => 'Save in My teams';

  @override
  String get stCompare => 'Compare A/B';

  @override
  String get stCopyShowdown => 'Copy Showdown format';

  @override
  String stAddToTeam(String team) {
    return 'Add to $team';
  }

  @override
  String stUpdateIn(String name, String team) {
    return 'Update $name in $team';
  }

  @override
  String stTeamFull(String team) {
    return '$team (full)';
  }

  @override
  String stSavedIn(String team) {
    return 'Saved in $team';
  }

  @override
  String get stNoTeamFolder => 'Pick the Ark folder first to save teams.';

  @override
  String get stCompareA => 'A (pinned)';

  @override
  String get stCompareB => 'B (now)';

  @override
  String get stCompareHint =>
      'Pin the current spread as A, change points or nature and compare them.';

  @override
  String get stPin => 'Pin as A';

  @override
  String get stClose => 'Close';

  @override
  String get originSymbolPentagon => 'Pentagon';

  @override
  String get originSymbolAlola => 'Alola symbol';

  @override
  String get originSymbolGameBoy => 'Game Boy symbol';

  @override
  String get originSymbolGo => 'GO symbol';

  @override
  String get originSymbolLetsGo => 'Let\'s Go symbol';

  @override
  String get originSymbolGalar => 'Galar symbol';

  @override
  String get originSymbolSinnoh => 'Sinnoh symbol';

  @override
  String get originSymbolHisui => 'Hisui symbol';

  @override
  String get originSymbolPaldea => 'Paldea symbol';

  @override
  String get originSymbolLuminalia => 'Luminalia symbol';

  @override
  String get originTipPentagon =>
      'Pentagon: the Pokémon was caught or bred in Pokémon X/Y or Omega Ruby/Alpha Sapphire (Gen 6).';

  @override
  String get originTipAlola =>
      'Alola symbol: originates from Sun/Moon or Ultra Sun/Ultra Moon.';

  @override
  String get originTipGameBoy =>
      'Game Boy symbol: comes from a Virtual Console Game Boy game (Red, Green, Blue, Yellow, Gold, Silver or Crystal) and was transferred to a later game.';

  @override
  String get originTipGo => 'GO symbol: the Pokémon was caught in Pokémon GO.';

  @override
  String get originTipLetsGo =>
      'Let\'s Go symbol: originates from Let\'s Go, Pikachu! / Eevee!. Only shown after transferring it to another game, not inside Let\'s Go itself.';

  @override
  String get originTipGalar =>
      'Galar symbol: originates from Sword/Shield. Inside Sword/Shield it is also shown for Pokémon from Sinnoh, Hisui or Paldea while they are there.';

  @override
  String get originTipSinnoh =>
      'Sinnoh symbol: originates from Brilliant Diamond / Shining Pearl.';

  @override
  String get originTipHisui =>
      'Hisui symbol: originates from Pokémon Legends: Arceus.';

  @override
  String get originTipPaldea =>
      'Paldea symbol: originates from Scarlet/Violet.';

  @override
  String get originTipLuminalia =>
      'Luminalia symbol: originates from Pokémon Legends: Z-A.';

  @override
  String originChipText(String symbol, String game) {
    return '$symbol · $game';
  }

  @override
  String originGameVc(String game) {
    return '$game (Virtual Console)';
  }

  @override
  String get battleReadyChip => 'Battle-ready';

  @override
  String get battleReadyTip =>
      'Battle-ready: this Pokémon can be used in Sword/Shield battles (eight-pointed star). It is not a regional symbol.';

  @override
  String get stSpEditTitle => 'Stat points';

  @override
  String stSpRange(int nMax) {
    return 'Between 0 and $nMax';
  }

  @override
  String get compTopTitle => 'Top (current meta)';

  @override
  String get compTopDesc =>
      'The 50 most used Pokémon, the best teams and the winning teams of the latest events of the current regulation.';

  @override
  String get topTabPokemon => 'Pokémon';

  @override
  String get topTabTeams => 'Teams';

  @override
  String get topTabWinners => 'Winners';

  @override
  String topNoData(String reg) {
    return '$reg just started: usage appears once tournaments are played. Data downloads by itself once published.';
  }

  @override
  String topNoSection(String reg) {
    return 'This section has no data for $reg yet.';
  }

  @override
  String topAttrUsage(String month, String reg) {
    return 'Data: Smogon usage stats, $month (VGC $reg, 1630+ rated players)';
  }

  @override
  String topAttrTeams(String from, int nPlayers, String reg, String to) {
    return 'Data: Limitless VGC, $reg events from $from to $to (at least $nPlayers players). Top 8 teams only.';
  }

  @override
  String topAttrEvents(int nPlayers, String reg) {
    return 'Data: Limitless VGC, latest $reg events (at least $nPlayers players).';
  }

  @override
  String topTournament(String date, String name) {
    return 'Tournament: $name, $date';
  }

  @override
  String topPlayers(int nPlayers) {
    return '$nPlayers players';
  }

  @override
  String get topPlace1 => '1st';

  @override
  String get topPlace2 => '2nd';

  @override
  String get topPlaceTop4 => 'Top 4';

  @override
  String get topPlaceTop8 => 'Top 8';

  @override
  String get topSecAbilities => 'Abilities';

  @override
  String get topSecItems => 'Items';

  @override
  String get topSecMoves => 'Moves';

  @override
  String get topSecSpreads => 'Point spreads';

  @override
  String get topUseDamage => 'Use in the damage calc';

  @override
  String get topOpenStats => 'Open in the stat calc';

  @override
  String get topCopyTeam => 'Copy to My teams';

  @override
  String get topImportTeam => 'Import into My teams';

  @override
  String get topNoFolder => 'Choose an Ark folder first to save teams.';

  @override
  String topSaved(String name) {
    return 'Saved in My teams: $name';
  }

  @override
  String topSetNotInChampions(int nSkipped) {
    return '$nSkipped sets are not in Champions and were skipped.';
  }

  @override
  String topAttrUsageTournaments(
    String reg,
    int nTournaments,
    int nTeams,
    String date,
  ) {
    return 'Usage in $reg tournaments (Limitless VGC), $nTournaments tournaments · $nTeams teams · updated $date';
  }

  @override
  String get topUsageEarlyNote =>
      'Early in a regulation the numbers change quickly.';

  @override
  String get topSecNatures => 'Natures';

  @override
  String get topSourceNote => 'Names come from the source, in English.';

  @override
  String get compSpCapped => 'Points capped at 32 per stat and 66 in total.';

  @override
  String compSpLeft(int n) {
    return '$n left';
  }

  @override
  String get setsTitle => 'Suggested sets';

  @override
  String get setsLoad => 'Load suggested set';

  @override
  String get setsApply => 'Apply';

  @override
  String setsUsedTournaments(String pct, String reg) {
    return 'On $pct% of $reg tournament teams · Limitless VGC';
  }

  @override
  String setsUsedSmogon(String pct, String reg, String month) {
    return '$pct% usage in $reg · Smogon $month';
  }

  @override
  String setsShareTeams(int teams, String pct) {
    return '$teams teams · $pct% of those running it';
  }

  @override
  String setsShareSpread(String pct) {
    return '$pct% of uses have this spread';
  }

  @override
  String get setsComposite =>
      'Most common pick for each field (no full combination repeats)';

  @override
  String setsNoData(String reg) {
    return 'No suggested sets for regulation $reg yet: they will appear once there are enough tournaments or usage stats.';
  }

  @override
  String setsNoneForMon(String reg) {
    return 'No suggested sets for this Pokémon in $reg: too few teams run it.';
  }

  @override
  String get setsApplied => 'Set applied.';

  @override
  String setsAppliedPartial(int n) {
    return 'Set applied, but $n items are not valid for this Pokémon in Champions and were skipped.';
  }

  @override
  String get setsPointsKept =>
      'This set has no points spread: current points are kept.';

  @override
  String get setsNotAllowed =>
      'This Pokémon is not allowed in the current regulation.';

  @override
  String get setsPoints => 'Points';

  @override
  String get setsUndo => 'Undo';

  @override
  String setsUsagePct(String pct) {
    return '$pct%';
  }

  @override
  String get setsMostCommon => 'Most common';

  @override
  String get setsRoleScarf => 'Choice Scarf sweeper';

  @override
  String get setsRoleTrickRoom => 'Trick Room setter';

  @override
  String get setsRoleFakeOut => 'Fake Out support';

  @override
  String get setsRoleSetup => 'Setup sweeper';

  @override
  String get setsRoleGlass => 'Glass cannon';

  @override
  String get setsRoleBulky => 'Bulky support';

  @override
  String get setsRoleTank => 'Tank / pivot';

  @override
  String get setsRoleBalanced => 'All-round attacker';

  @override
  String compMegaAbility(String name) {
    return '✦ On Mega Evolution: $name';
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
      'Take a Pokémon from your HeartGold or SoulSilver out for a walk, like with the Pokéwalker: you walk with your phone and when you return everything is saved as a new copy.';

  @override
  String get pwNew => 'New walk';

  @override
  String get pwActive => 'Walks in progress';

  @override
  String get pwFinished => 'Delivered walks';

  @override
  String get pwNoWalks =>
      'No walks yet. Start one with a HeartGold or SoulSilver save from the Ark.';

  @override
  String get pwNoHgss =>
      'There are no HeartGold or SoulSilver saves in the Ark. Import one to go for a walk.';

  @override
  String get pwDesktopNote =>
      'This device does not count steps. Here you can view, follow and deliver a walk; to walk, start it on your iPhone or Android (the Ark syncs it).';

  @override
  String get pwNetworkNote =>
      'The Ark is on a network folder and is read-only: a walk cannot be started or saved.';

  @override
  String pwUnreadable(int n) {
    return '$n files in Pokewalker/ could not be read (they are left alone).';
  }

  @override
  String get pwSteps => 'STEPS';

  @override
  String get pwWatts => 'WATTS';

  @override
  String pwNextWatt(int n) {
    return 'Next watt in $n steps';
  }

  @override
  String get pwRate => '20 steps = 1 W';

  @override
  String get pwExp => 'EXP';

  @override
  String get pwCaptures => 'Captures';

  @override
  String get pwItems => 'Items';

  @override
  String get pwRadar => 'Poké Radar · 10 W';

  @override
  String get pwDowse => 'Find items · 3 W';

  @override
  String get pwNeedWatts => 'Not enough watts: walk a bit more.';

  @override
  String get pwCapturesFull =>
      'You already have 3 captures: that is the maximum per walk.';

  @override
  String get pwItemsFull =>
      'You already have 3 items: that is the maximum per walk.';

  @override
  String pwStepsSource(String source) {
    return 'Steps come from your phone\'s pedometer ($source) since the walk started.';
  }

  @override
  String get pwSourceHealthKit => 'Health on iPhone';

  @override
  String get pwSourceSensor => 'Android step counter';

  @override
  String get pwSourceNone => 'this device does not count steps';

  @override
  String get pwBackground =>
      'The app does not need to be open: when you come back it adds the steps your phone counted.';

  @override
  String get pwReturn => 'Return to the save';

  @override
  String get pwSave => 'Save';

  @override
  String get pwPokemon => 'Pokémon going for a walk';

  @override
  String get pwRoute => 'Route';

  @override
  String get pwStart => 'Start the walk';

  @override
  String get pwSetupNote =>
      'HGSS saves only. The Pokémon comes from the Ark copy; the original save is never touched.';

  @override
  String get pwChoosePokemon => 'Choose Pokémon';

  @override
  String get pwSearchPokemon => 'Search Pokémon';

  @override
  String get pwChangeCopy => 'Other copy';

  @override
  String get pwChooseCopy => 'Choose a copy of the save';

  @override
  String pwCopyOf(String date) {
    return 'Copy from $date';
  }

  @override
  String pwWattsSaved(String w) {
    return '$w watts saved';
  }

  @override
  String get pwRouteFree => 'From 0 W';

  @override
  String pwRouteWatts(String w) {
    return '$w W';
  }

  @override
  String pwRouteWattsDex(String w) {
    return '$w W + National Pokédex';
  }

  @override
  String get pwRouteEvent => 'Event only';

  @override
  String get pwRouteLocked => 'Locked';

  @override
  String get pwWalkerBusy => 'This Pokémon is already out on a walk.';

  @override
  String get pwNeedSave => 'Choose a save.';

  @override
  String pwLoadFailed(String error) {
    return 'The copy could not be read: $error';
  }

  @override
  String pwStartFailed(String error) {
    return 'The walk could not be started: $error';
  }

  @override
  String get pwPermTitle => 'Count your steps';

  @override
  String get pwPermBodyIos =>
      'For the walk to advance, PKArkTools needs to READ your steps from the Health app. It only reads steps: it never writes to Health or sends anything anywhere.';

  @override
  String get pwPermBodyAndroid =>
      'For the walk to advance, PKArkTools needs to READ the phone\'s step counter (the “Physical activity” permission). It only reads steps: it needs no other app and sends nothing anywhere.';

  @override
  String get pwPermContinue => 'Continue';

  @override
  String get pwPermNotNow => 'Not now';

  @override
  String get pwPermDenied =>
      'Without permission to read steps you cannot walk. The rest of PKArkTools works as before. You can grant it in the system settings (Permissions → Physical activity, or Health → Steps) and try again.';

  @override
  String get pwPermDeniedShort =>
      'No permission to read steps: the walk does not advance.';

  @override
  String get pwRetry => 'Try again';

  @override
  String get pwNoPedometer =>
      'This device has no pedometer: it cannot count steps.';

  @override
  String get pwNoStepsHintIos =>
      'Steps not going up? Check Health → Sharing → Apps → PKArkTools → Steps.';

  @override
  String get pwNoStepsHintAndroid =>
      'Steps not going up? Check that PKArkTools has the “Physical activity” permission.';

  @override
  String get pwRadarTitle => 'Poké Radar';

  @override
  String get pwRadarHint => 'A bush rustled. Tap the right one.';

  @override
  String get pwRadarMissed =>
      'You tapped another bush: the Pokémon got scared and ran away.';

  @override
  String pwWild(String name) {
    return 'A wild $name!';
  }

  @override
  String pwLevel(int n) {
    return 'Lv. $n';
  }

  @override
  String get pwActAttack => 'Attack';

  @override
  String get pwActEvade => 'Evade';

  @override
  String get pwActCatch => 'Throw Poké Ball';

  @override
  String get pwHpWild => 'Wild';

  @override
  String get pwHpYou => 'Your Pokémon';

  @override
  String pwCatchChance(String p) {
    return 'Catch chance now: $p %';
  }

  @override
  String pwEndCaught(String name) {
    return 'You caught $name!';
  }

  @override
  String get pwEndBrokeFree =>
      'The Pokémon broke out of the Poké Ball and left.';

  @override
  String get pwEndFled => 'The wild Pokémon ran away.';

  @override
  String get pwEndWildFainted =>
      'The wild Pokémon fainted and could not be caught.';

  @override
  String get pwEndWalkerFainted =>
      'Your Pokémon got tired and the battle ended. It keeps walking.';

  @override
  String get pwRadarNote =>
      'Same species, levels and special moves as the original Pokéwalker route. At most 3 captures per walk.';

  @override
  String get pwBackToWalk => 'Back to the walk';

  @override
  String get pwDowseTitle => 'Find items';

  @override
  String get pwDowseHint =>
      'An item is hidden in one of the 6 bushes. You have 2 tries.';

  @override
  String get pwNear => 'It\'s near!';

  @override
  String get pwFar => 'It\'s far away…';

  @override
  String pwFound(String name) {
    return 'You found $name!';
  }

  @override
  String get pwNotFound => 'No luck this time.';

  @override
  String get pwDowseNote =>
      '6 bushes, 2 tries and “near / far” hints. At most 3 items per walk.';

  @override
  String get pwReturnTitle => 'Walk summary';

  @override
  String pwLevelUp(String a, String b) {
    return 'Lv. $a → $b';
  }

  @override
  String pwExpGain(String x) {
    return '+$x EXP';
  }

  @override
  String pwFriendshipGain(int n) {
    return 'friendship +$n';
  }

  @override
  String pwNoLevelUp(String a) {
    return 'Lv. $a';
  }

  @override
  String pwToPc(String boxes) {
    return 'To the PC ($boxes)';
  }

  @override
  String pwBox(int n) {
    return 'Box $n';
  }

  @override
  String get pwToBag => 'To the bag';

  @override
  String get pwWattsForSave => 'Watts for the save';

  @override
  String get pwStepsTotal => 'Walk steps';

  @override
  String get pwLegal => 'Legal';

  @override
  String get pwNotLegal => 'Check';

  @override
  String pwOriginWalker(String route) {
    return 'Origin: Pokéwalker · $route';
  }

  @override
  String pwNewRoutes(String names) {
    return 'New routes unlocked: $names';
  }

  @override
  String get pwSaveCopy => 'Save a new copy in the Ark';

  @override
  String get pwSaveNote =>
      'A new copy of the save is created with all this; the previous one stays in the history. Then you export it to your console or emulator as usual.';

  @override
  String get pwNewerCopy =>
      'The save has newer copies than the one the walk started from: it is applied on top of the latest.';

  @override
  String get pwSaved => 'New copy saved in the Ark.';

  @override
  String pwSaveFailed(String error) {
    return 'The copy could not be saved: $error';
  }

  @override
  String get pwOpenSave => 'Open the save';

  @override
  String get pwSaveMissing => 'The save for this walk is no longer in the Ark.';

  @override
  String get pwAlreadyReturned => 'This walk was already delivered.';

  @override
  String get pwProblemNotHgss =>
      'The copy is not from HeartGold or SoulSilver.';

  @override
  String get pwProblemReadOnly => 'The copy has damaged data and is read-only.';

  @override
  String get pwProblemOtherTrainer => 'The copy belongs to another trainer.';

  @override
  String get pwProblemWalkerMissing =>
      'The Pokémon that went for a walk is no longer in the copy.';

  @override
  String get pwProblemNoBoxSpace =>
      'There are no free slots in the PC boxes for the captures. Make room with the editor and try again.';

  @override
  String pwProblemNoPouch(String item) {
    return 'This game has no pocket for $item.';
  }

  @override
  String pwProblemPouchFull(String item, String pouch) {
    return 'The bag has no room for $item ($pouch pocket). Make room in the editor (Inventory) and try again.';
  }

  @override
  String get pwProblemAlreadyReturned => 'This walk was already delivered.';

  @override
  String get pwInProgress => 'In progress';

  @override
  String get pwDelivered => 'Delivered';

  @override
  String pwWalkLine(String route, String steps, String watts) {
    return '$route · $steps steps · $watts W';
  }

  @override
  String get pwOpenWalk => 'Open';

  @override
  String get pwWalkMissing => 'This walk was not found.';

  @override
  String pwCaughtBy(String route) {
    return 'Caught in $route';
  }

  @override
  String get pwFoundList => 'Items found';

  @override
  String pwSaveError(String error) {
    return 'The walk could not be saved: $error';
  }

  @override
  String get pwOpenPaseo => 'PokéWalker';

  @override
  String get pwHgssOnly =>
      'It only works with Pokémon HeartGold and SoulSilver saves.';

  @override
  String selCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String get selClear => 'Clear selection';

  @override
  String get selAddHint => 'Tap or drag to add more';

  @override
  String get selMoveToBox => 'Move to box';

  @override
  String get selDuplicate => 'Duplicate';

  @override
  String get selSendToSave => 'To another save';

  @override
  String get selShowdown => 'Export Showdown';

  @override
  String get selSort => 'Sort';

  @override
  String get selRelease => 'Release';

  @override
  String selEvolve(int n) {
    return 'Evolve the ones that can ($n)';
  }

  @override
  String get selMoveTitle => 'Move to box…';

  @override
  String selBoxFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n free',
      one: '1 free',
      zero: '0 free',
    );
    return '$_temp0';
  }

  @override
  String selMoved(String box, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Pokémon moved to $box',
      one: '1 Pokémon moved to $box',
    );
    return '$_temp0';
  }

  @override
  String selDuplicated(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Pokémon duplicated',
      one: '1 Pokémon duplicated',
    );
    return '$_temp0';
  }

  @override
  String selReleaseTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Release $n Pokémon?',
      one: 'Release 1 Pokémon?',
    );
    return '$_temp0';
  }

  @override
  String get selReleaseBody =>
      'They are removed from the save. You can undo it until you save your changes; the original file is never touched.';

  @override
  String selReleased(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Pokémon released',
      one: '1 Pokémon released',
    );
    return '$_temp0';
  }

  @override
  String get selSortTitle => 'Sort the selected ones by…';

  @override
  String get selSortBoxOnly => 'Only Pokémon in the boxes can be sorted.';

  @override
  String selSorted(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Pokémon sorted',
      one: '1 Pokémon sorted',
    );
    return '$_temp0';
  }

  @override
  String get selNoneEvolve => 'None of the selected Pokémon can trade-evolve.';

  @override
  String selEvolved(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Pokémon evolved',
      one: '1 Pokémon evolved',
    );
    return '$_temp0';
  }

  @override
  String get selHintStart =>
      'Press and hold to pick several (on desktop, Shift/Cmd + click)';

  @override
  String get editBadges => 'Badges updated';

  @override
  String editRelease(int n) {
    return 'Released: $n Pokémon';
  }

  @override
  String editMoveToBox(String box, int n) {
    return 'Moved to $box: $n Pokémon';
  }

  @override
  String editDuplicate(int n) {
    return 'Duplicated: $n Pokémon';
  }

  @override
  String editSortSelection(int n) {
    return 'Sorted: $n Pokémon';
  }

  @override
  String editEvolve(int n) {
    return 'Trade evolution: $n Pokémon';
  }

  @override
  String get transferSkipIllegal =>
      'The result does not pass the legality checker: it is not transferred.';

  @override
  String get transferSkipBagFull =>
      'Its held item has to go back to the origin bag and there is no room.';

  @override
  String get transferLegalTag => 'Legal';

  @override
  String get transferIllegalTag => 'Illegal';

  @override
  String transferChangeItemStays(String item) {
    return 'The $item stays in the origin bag';
  }

  @override
  String get bagShortcuts => 'Shortcuts';

  @override
  String get bagFill => 'Fill this pouch';

  @override
  String get bagKitHealing => 'Healing kit';

  @override
  String get bagKitBalls => 'Poké Balls';

  @override
  String get bagKitTms => 'All TMs';

  @override
  String get bagShortcutsNote =>
      'Only offers items that exist in this game and respects each pouch\'s limits. Key items are never touched. Changes are applied with “Apply”.';

  @override
  String get bagNothingToFill =>
      'Nothing to raise: already at the maximum or the item is missing.';

  @override
  String bagFilled(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items raised to the maximum',
      one: '1 item raised to the maximum',
    );
    return '$_temp0';
  }

  @override
  String bagKitDone(int added, int raised) {
    return '$added added, $raised raised.';
  }

  @override
  String bagKitNoRoom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n do not fit in the pouch.',
      one: '1 does not fit in the pouch.',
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
  String get regionUnova => 'Unova';

  @override
  String get regionKalos => 'Kalos';

  @override
  String badgesRegion(int n, String region, int total) {
    return '$region badges · $n/$total';
  }

  @override
  String get badgesShow => 'Show';

  @override
  String get badgesHide => 'Hide';

  @override
  String get badgesAll => 'All';

  @override
  String get badgesNone => 'None';

  @override
  String get badgesNote =>
      'Tap a badge to set or clear it. Only the badge flags change: the rest of the story (events, defeated leaders) is untouched.';

  @override
  String get dexOfSave => 'This save\'s Pokédex';

  @override
  String get dexMarkSeen => 'Mark all as seen';

  @override
  String get dexMarkCaught => 'Mark all as caught';

  @override
  String get dexMarkSeenTitle => 'Mark everything as seen?';

  @override
  String get dexMarkCaughtTitle => 'Mark everything as caught?';

  @override
  String dexMarkSeenBody(int n) {
    return 'All $n species in this game become seen (with their genders and forms where the game stores them). What is caught and shiny marks do not change.';
  }

  @override
  String dexMarkCaughtBody(int n) {
    return 'All $n species in this game become caught and seen (with their genders and forms where the game stores them). It adds no Pokémon and marks no shinies.';
  }

  @override
  String get dexMarkNote =>
      'Only the Pokédex marks change; it does not add Pokémon.';

  @override
  String get tradeEvoTitle => 'Trade evolution';

  @override
  String get tradeEvoMenu => 'Trade evolution…';

  @override
  String tradeEvoHolds(String item) {
    return 'Holds $item';
  }

  @override
  String get tradeEvoNoItem => 'No held item';

  @override
  String get tradeEvoNoItemShort => 'no item';

  @override
  String get tradeEvoInParty => 'Party';

  @override
  String get tradeEvoPlain => 'When traded';

  @override
  String tradeEvoWithItem(String item) {
    return 'When traded holding $item';
  }

  @override
  String tradeEvoConsumes(String item) {
    return 'The held item ($item) is consumed, as in the game. Level, moves and original trainer do not change.';
  }

  @override
  String get tradeEvoKeeps =>
      'Level, moves and original trainer do not change.';

  @override
  String tradeEvoNeedsItem(String item, String species) {
    return 'To evolve into $species it has to hold $item.';
  }

  @override
  String get tradeEvoCannot => 'This Pokémon cannot trade-evolve in this game.';

  @override
  String get tradeEvoOthers => 'Others that can evolve';

  @override
  String get tradeEvoAction => 'Evolve';

  @override
  String tradeEvoButton(String species) {
    return 'Evolve into $species';
  }

  @override
  String tradeEvoDone(String species) {
    return 'Evolved into $species.';
  }

  @override
  String get tradeEvoNone => 'No Pokémon can trade-evolve right now.';

  @override
  String get tradeEvoFoot =>
      'The button only appears when the Pokémon meets what the game asks (held item, and the game having the species). It goes through the checker before saving and becomes a new copy in the Ark. Karrablast and Shelmet evolve by trading with each other and are not offered.';

  @override
  String get lzButton => 'Legalize';

  @override
  String get lzDetails => 'See details';

  @override
  String get lzButtonHint =>
      'The button only shows when there are problems. Nothing is saved yet.';

  @override
  String get lzTitle => 'Legalize';

  @override
  String lzWorking(String game) {
    return 'Looking for a real $game encounter…';
  }

  @override
  String get lzKept => 'Kept';

  @override
  String get lzChanges => 'Changes';

  @override
  String get lzValid => 'Legal according to the validator';

  @override
  String get lzValidAlt => 'Legal according to the validator · already checked';

  @override
  String get lzApply => 'Apply and save a copy';

  @override
  String get lzApplyHint =>
      'A new copy is saved in the Ark; the original save is not touched.';

  @override
  String get lzSavedCopy => 'Legalized copy saved in the Ark.';

  @override
  String get lzKeepAsIs => 'Leave it as it is';

  @override
  String get lzKeepAsIsDesc => 'Stays flagged as illegal';

  @override
  String get lzCantTitle => 'There is no legal way with everything you chose';

  @override
  String get lzOptions => 'Options';

  @override
  String get lzNever =>
      'It never changes moves, shininess or species without asking you.';

  @override
  String get lzAlready =>
      'The validator already finds it legal: nothing to change.';

  @override
  String get lzUnsupported => 'This game cannot be legalized reliably yet.';

  @override
  String get lzNoDifferences => 'No visible changes';

  @override
  String get lzBack => 'Back to the options';

  @override
  String get lzSpecies => 'Species';

  @override
  String get lzShiny => 'Shiny';

  @override
  String get lzNature => 'Nature';

  @override
  String get lzMoves => 'Moves';

  @override
  String get lzItem => 'Held item';

  @override
  String get lzEvs => 'EVs';

  @override
  String get lzIvs => 'IVs';

  @override
  String get lzNickname => 'Nickname';

  @override
  String get lzAbility => 'Ability';

  @override
  String get lzGender => 'Gender';

  @override
  String get lzFLocation => 'Place';

  @override
  String get lzFMetLevel => 'Met level';

  @override
  String get lzFLevel => 'Level';

  @override
  String get lzFBall => 'Poké Ball';

  @override
  String get lzFOrigin => 'Origin game';

  @override
  String get lzFPid => 'PID';

  @override
  String get lzFIvs => 'IVs';

  @override
  String get lzFEvs => 'EVs';

  @override
  String get lzFDate => 'Date';

  @override
  String get lzFRelearn => 'Relearn moves';

  @override
  String get lzFAbility => 'Ability';

  @override
  String get lzFNature => 'Nature';

  @override
  String get lzFGender => 'Gender';

  @override
  String get lzFShiny => 'Shiny';

  @override
  String get lzFItem => 'Held item';

  @override
  String get lzFMoves => 'Moves';

  @override
  String get lzFOther => 'Other';

  @override
  String get lzPidNewSame => 'new, same shininess and nature';

  @override
  String get lzPidNewShiny => 'new, same shininess';

  @override
  String get lzPidNewNature => 'new, same nature';

  @override
  String get lzPidNew => 'new';

  @override
  String lzIvsSame(String ivs) {
    return '$ivs (unchanged)';
  }

  @override
  String get lzRelearnAdjusted => 'adjusted to the egg';

  @override
  String lzWhyNotInGame(String game, String species) {
    return '$species does not exist in $game.';
  }

  @override
  String lzWhyNoEncounter(String game, String species) {
    return '$species has no real encounter in $game that allows it (it only came from events or transfers that cannot be reproduced).';
  }

  @override
  String lzWhyMoves(int count, String game, String moves) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$moves cannot be had',
      one: '$moves cannot be had',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'them at once',
      one: 'it',
    );
    return '$_temp0 in $game together with the rest of what you chose: no real encounter in that game allows $_temp1.';
  }

  @override
  String lzWhyShiny(String game, String species) {
    return '$species cannot be shiny in any $game encounter with the rest of what you chose.';
  }

  @override
  String lzWhyNature(String game, String species) {
    return 'No $game encounter allows that nature on $species with the rest of what you chose.';
  }

  @override
  String lzWhyAbility(String game, String species) {
    return 'No $game encounter gives that ability to $species.';
  }

  @override
  String lzWhyGender(String game, String species) {
    return 'No $game encounter gives $species with that gender.';
  }

  @override
  String lzWhyItem(String game) {
    return 'That item cannot be held in $game.';
  }

  @override
  String get lzWhyOther =>
      'No real encounter was found that makes it legal without changing what you chose.';

  @override
  String get lzAltEgg => 'Make it come from an egg';

  @override
  String get lzAltOther => 'Use another encounter';

  @override
  String lzAltMoves(String inn, String out) {
    return 'Replace $out with $inn';
  }

  @override
  String lzAltMovesDrop(String out) {
    return 'Remove $out';
  }

  @override
  String get lzAltShiny => 'Drop shininess';

  @override
  String lzAltNature(String nature) {
    return 'Change the nature to $nature';
  }

  @override
  String lzAltAbility(String ability) {
    return 'Change the ability to $ability';
  }

  @override
  String get lzAltGender => 'Change the gender';

  @override
  String get lzAltItem => 'Remove the held item';

  @override
  String lzAltCombo(String a, String b) {
    return '$a and $b';
  }

  @override
  String lzAltSub(String level, String place) {
    return 'Legal · place “$place”, level $level';
  }

  @override
  String lzAltSubEgg(String place) {
    return 'Legal · $place';
  }

  @override
  String get lzAltSubGb => 'Legal · everything else is kept';

  @override
  String lzOriginEgg(String place) {
    return '$place';
  }

  @override
  String lzOriginEvent(String place) {
    return 'Event · $place';
  }

  @override
  String lzOriginWild(String place, String species) {
    return '$species at $place';
  }

  @override
  String get lzSrcEgg => 'Egg';

  @override
  String get lzSrcWild => 'Wild';

  @override
  String get lzSrcStatic => 'Static encounter';

  @override
  String get lzSrcEvent => 'Event';

  @override
  String get lzSrcGift => 'Gift';

  @override
  String get lzSrcTrade => 'Trade';

  @override
  String lzNoteSaved(String name) {
    return 'Legalized: $name';
  }

  @override
  String get lzDetailsTitle => 'What is wrong now';

  @override
  String get csEntry => 'Create from a Showdown set';

  @override
  String get csEntryDesc => 'A legal Pokémon for this game, with your trainer';

  @override
  String get csTitle => 'New from set';

  @override
  String get csPaste => 'Paste';

  @override
  String get csTeams => 'My teams';

  @override
  String get csHint => 'Paste a Showdown set (or several)…';

  @override
  String get csHintBody =>
      'Builds a legal Pokémon for this save\'s game (set level, the save\'s trainer) from a real encounter. Nothing goes into the box until you ask.';

  @override
  String get csBuild => 'Build';

  @override
  String csPlace(String box) {
    return 'Put in $box';
  }

  @override
  String csPlaceMany(String box, int n) {
    return 'Put $n Pokémon starting at $box';
  }

  @override
  String get csNoRoom => 'There are no free box slots.';

  @override
  String csLegalIn(String game) {
    return 'Legal in $game';
  }

  @override
  String csNotLegal(String game) {
    return 'Not possible as written in $game';
  }

  @override
  String get csClosest => 'The closest legal option';

  @override
  String get csPick => 'Pick how to make it legal';

  @override
  String get csSkip => 'Do not create this one';

  @override
  String get csNoTeams =>
      'You have no teams yet. Create them in Competitive → Teams.';

  @override
  String get csTeamEmpty => 'Empty team';

  @override
  String csTeamMembers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String csPlaced(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Pokémon created and put in the boxes.',
      one: '1 Pokémon created and put in the box.',
    );
    return '$_temp0';
  }

  @override
  String get csNothing => 'Type or paste a set to start.';

  @override
  String csLevelOrigin(String level, String origin) {
    return 'Lv. $level · $origin';
  }

  @override
  String get csReadOnly => 'This copy is read-only.';

  @override
  String get csSource => 'Origin';

  @override
  String get editCreatedFromSet => 'Created from a Showdown set';

  @override
  String get editLegalized => 'Legalized';

  @override
  String get colTitle => 'Your collection';

  @override
  String get colSubtitle =>
      'Bank, linked variants, Living Dex and Hall of Fame across all your saves.';

  @override
  String get colEntry => 'Collection';

  @override
  String get colBank => 'Pokémon Bank';

  @override
  String get colBankDesc => 'Unlimited, named boxes stored in the Ark.';

  @override
  String get colVariants => 'Linked variants';

  @override
  String get colVariantsDesc =>
      'The same Pokémon across saves, kept in sync when you ask.';

  @override
  String get colLivingDex => 'Living Dex with what you have';

  @override
  String get colLivingDexDesc =>
      'Sort a box by Pokédex number with your real Pokémon.';

  @override
  String get colHof => 'Hall of Fame';

  @override
  String get colHofDesc => 'All your champion teams on one timeline.';

  @override
  String get bankTitle => 'Bank';

  @override
  String bankSubtitle(String boxes, int n) {
    return '$n Pokémon in $boxes boxes';
  }

  @override
  String get bankNoFolder => 'Pick an Ark folder to use the Bank.';

  @override
  String get bankNetworkNote =>
      'The Ark is in a read-only network folder: the Bank cannot be changed.';

  @override
  String get bankNewBox => 'New box';

  @override
  String get bankBoxName => 'Box name';

  @override
  String bankDefaultBox(int n) {
    return 'Box $n';
  }

  @override
  String get bankRename => 'Rename';

  @override
  String get bankDeleteBox => 'Delete empty box';

  @override
  String get bankDeleteOnlyEmpty => 'Only an empty box can be deleted.';

  @override
  String get bankBoxDeleted => 'Box deleted (set aside in the Ark quarantine).';

  @override
  String get bankEmptyBox => 'Empty box. Bring Pokémon from a save.';

  @override
  String get bankBringTitle => 'Take to / bring from';

  @override
  String get bankBring => 'Bring from a save';

  @override
  String get bankSend => 'Send to a save';

  @override
  String bankSelected(int n) {
    return '$n selected';
  }

  @override
  String get bankFootnote =>
      'Unlimited, named boxes stored in Ark/Bank/. Moving a Pokémon out to a save uses the same transfer and legality rules as the rest of the app. Saves only change as a new copy.';

  @override
  String bankUnreadable(int n) {
    return '$n Bank files could not be read and are left untouched.';
  }

  @override
  String bankNewer(int n) {
    return '$n boxes come from a newer app version: not shown and not touched.';
  }

  @override
  String get bankPickSave => 'Pick the save';

  @override
  String get bankPickPokemon => 'Pick the Pokémon';

  @override
  String get bankMoveMode => 'Move (removed from the save)';

  @override
  String get bankCopyMode => 'Copy';

  @override
  String get bankPreview => 'Preview';

  @override
  String bankReady(int n) {
    return '$n ready';
  }

  @override
  String bankSkipped(int n) {
    return '$n cannot be moved';
  }

  @override
  String bankToBank(int n) {
    return '$n Pokémon to the Bank';
  }

  @override
  String bankFromBank(int n) {
    return '$n Pokémon from the Bank';
  }

  @override
  String get bankConfirmIn => 'Move to the Bank';

  @override
  String get bankConfirmOut => 'Send to the save';

  @override
  String bankDoneIn(int n) {
    return '$n Pokémon in the Bank.';
  }

  @override
  String bankDoneOut(String game, int n) {
    return '$n Pokémon in $game.';
  }

  @override
  String bankFailed(String error) {
    return 'Could not complete: $error';
  }

  @override
  String bankNoteIn(int n) {
    return 'Pokémon moved to the Bank: $n';
  }

  @override
  String bankNoteOut(int n) {
    return 'Pokémon taken from the Bank: $n';
  }

  @override
  String get bankSkipLocked => 'locked slot';

  @override
  String get bankSkipLastParty => 'last in the party';

  @override
  String get bankSkipUnsupported => 'the Bank cannot hold it';

  @override
  String get bankSkipBlocked => 'cannot go to this game';

  @override
  String get bankSkipIllegal => 'would fail the legality validator';

  @override
  String get bankSkipNoSpace => 'no room in the save';

  @override
  String get bankSkipItemLoss => 'would lose its held item';

  @override
  String get bankAllowItemLoss => 'Allow them to lose their held item';

  @override
  String get bankCloneWarn =>
      'Some already have a HOME tracker: copying creates clones.';

  @override
  String get bankHomeWarn =>
      'This route goes through HOME: the tracker is made by the app, not by HOME.';

  @override
  String get bankSelectionAction => 'Bank';

  @override
  String get bankDestPickFirst => 'Pick the destination save';

  @override
  String get bankNoSaves => 'There are no saves in the Ark.';

  @override
  String get bankReadOnlySave =>
      'This save does not allow changes to its boxes.';

  @override
  String get varTitle => 'Linked variants';

  @override
  String get varSubtitle =>
      'The same Pokémon (same PID/EC and original trainer) across saves or the Bank.';

  @override
  String get varEmpty => 'No Pokémon appear in more than one save or the Bank.';

  @override
  String get varScanning =>
      'Looking for the same Pokémon across all your saves…';

  @override
  String varSameIn(int n) {
    return 'Same Pokémon in $n places';
  }

  @override
  String get varVersions => 'Versions';

  @override
  String varOrigin(String level) {
    return 'Lv. $level';
  }

  @override
  String get varUpToDate => 'Up to date';

  @override
  String varMissing(String what) {
    return 'Missing: $what';
  }

  @override
  String get varUpdateAll => 'Update the other versions';

  @override
  String get varPreview => 'Preview of the changes';

  @override
  String get varNothing => 'Nothing to pass on: all versions are up to date.';

  @override
  String get varApply => 'Apply changes';

  @override
  String get varFieldLevel => 'Level';

  @override
  String get varFieldEvs => 'EVs';

  @override
  String get varFieldRibbons => 'Ribbons';

  @override
  String get varFieldContest => 'Contest';

  @override
  String get varSkipLegality => 'not passed on: it would become illegal';

  @override
  String get varSkipFormat => 'not passed on: this format cannot hold it';

  @override
  String get varFoot =>
      'What a Pokémon gains in one save (experience, EVs, ribbons, Gen 3/4 contest stats) is passed to its other versions with a preview. Only when the result stays legal; never toward an older generation if that would make it illegal. Gen 1 and 2 have no PID and are not linked.';

  @override
  String varDone(int n) {
    return '$n versions updated.';
  }

  @override
  String varNote(int n) {
    return 'Linked variants: $n Pokémon updated';
  }

  @override
  String varInBank(String box) {
    return 'Bank · $box';
  }

  @override
  String get varLatestOnly => 'The latest copy of each save is used.';

  @override
  String get oldTitle => 'Living Dex with what you have';

  @override
  String get oldIntro =>
      'Sorts a box by Pokédex number using your real Pokémon from the Bank and other saves. It creates none and writes nothing until you confirm.';

  @override
  String get oldPickTarget => 'Target save';

  @override
  String get oldStartBox => 'Start at box';

  @override
  String get oldWorking => 'Searching your Pokémon…';

  @override
  String oldDexOf(String game, String total) {
    return '/ $total · National Pokédex · $game';
  }

  @override
  String oldExcluded(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n species that cannot be obtained',
      one: '1 species that cannot be obtained',
    );
    return 'Not counting $_temp0 in this game (events, other-version exclusives…).';
  }

  @override
  String get oldPlan => 'Proposed plan';

  @override
  String oldFetch(int n) {
    return 'Bring $n Pokémon';
  }

  @override
  String oldFetchFrom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'from the Bank and $n saves',
      one: 'from the Bank and 1 save',
    );
    return '$_temp0';
  }

  @override
  String oldFetchFromSaves(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'from $n saves',
      one: 'from 1 save',
    );
    return '$_temp0';
  }

  @override
  String get oldFetchFromBank => 'from the Bank';

  @override
  String oldEvolve(int n) {
    return 'Evolve $n by trade';
  }

  @override
  String get oldEvolveDesc => 'with the 2.5 feature';

  @override
  String oldMissing(int n) {
    return '$n missing';
  }

  @override
  String get oldMissingDesc => 'you don\'t have them in any save';

  @override
  String oldKept(int n) {
    return '$n already in place';
  }

  @override
  String oldRelocated(int n) {
    return '$n in the way are set aside';
  }

  @override
  String get oldReview => 'Review and apply';

  @override
  String get oldFoot =>
      'Only uses your real Pokémon; it generates none. Nothing is written until you confirm.';

  @override
  String get oldNothing =>
      'Nothing to move: you have no more Pokémon from this Pokédex outside the target.';

  @override
  String get oldConfirmTitle => 'Apply the plan?';

  @override
  String oldConfirmBody(String saves) {
    return 'A new copy of $saves saves and the Bank will be written. The originals stay in the history.';
  }

  @override
  String oldDone(String game, int n) {
    return '$n Pokémon placed in $game.';
  }

  @override
  String oldNote(int n) {
    return 'Living Dex with what you have: $n Pokémon';
  }

  @override
  String get oldNoRoom => 'no room in the boxes';

  @override
  String get oldCannotMove =>
      'you have it, but it cannot be moved (generation or legality)';

  @override
  String get oldNotOwned => 'you don\'t have it';

  @override
  String oldLosesItem(int n) {
    return '$n would lose their held item leaving the Bank';
  }

  @override
  String get oldUnsupported => 'This game has no Living Dex.';

  @override
  String get oldCompact =>
      'Gen 1/2 boxes have no gaps: they are appended in Pokédex order.';

  @override
  String get hofTitle => 'Hall of Fame';

  @override
  String get hofSubtitle => 'The champion teams of all your saves. Read-only.';

  @override
  String get hofEmpty => 'None of your saves has a Hall of Fame (yet).';

  @override
  String get hofScanning => 'Reading the Hall of Fame of your saves…';

  @override
  String hofTeam(int n) {
    return 'Championship $n';
  }

  @override
  String hofClears(int n) {
    return 'Clear #$n';
  }

  @override
  String get hofNoDate => 'Gen 3 does not store the date';

  @override
  String hofOt(String name) {
    return 'OT $name';
  }

  @override
  String get hofSupported =>
      'Read from Gen 3 (Ruby/Sapphire/Emerald, FireRed/LeafGreen) and Gen 6 (X/Y, Omega Ruby/Alpha Sapphire). Gen 4, 5, 7, 8 and 9 are not read: there is no reliable source for the format.';

  @override
  String hofMember(String level, String name) {
    return '$name · Lv. $level';
  }

  @override
  String get dayEntry => 'Day Care and eggs';

  @override
  String get dayTitle => 'Day Care';

  @override
  String get dayIntro =>
      'Pick two Pokémon from this save: a legal egg is made with this game\'s inheritance rules. Nothing is saved until you save the copy.';

  @override
  String dayParent(int n) {
    return 'Parent $n';
  }

  @override
  String get dayPick => 'Pick a Pokémon';

  @override
  String get dayChange => 'Change';

  @override
  String get dayMake => 'Make an egg';

  @override
  String get dayMaking => 'Making the egg…';

  @override
  String dayEggOf(String name) {
    return '$name Egg';
  }

  @override
  String get dayLegal => 'Legal';

  @override
  String dayChipNature(String name) {
    return '$name nature';
  }

  @override
  String dayChipNatureEver(String name) {
    return '$name (Everstone)';
  }

  @override
  String dayChipIvs(int n) {
    return '$n IVs inherited';
  }

  @override
  String dayChipMove(String name) {
    return '$name (egg)';
  }

  @override
  String get dayChipBall => 'Mother\'s Ball';

  @override
  String get dayChipAbility => 'Inherited ability';

  @override
  String get dayPutParty => 'Put the egg in the party';

  @override
  String get dayPutBox => 'Put the egg in a box';

  @override
  String get dayHatch => 'Hatch now';

  @override
  String dayAdded(String what, String where) {
    return '$what added in $where. Save the copy from the save screen.';
  }

  @override
  String get dayWhatEgg => 'Egg';

  @override
  String get dayWhatHatched => 'Hatched Pokémon';

  @override
  String get dayNoRoom => 'There is no room in the party or the boxes.';

  @override
  String get dayBlockUnsupported => 'This game has no reliable egg generator.';

  @override
  String get dayBlockInvalid =>
      'One of them cannot be a parent (an egg or a species the game does not have).';

  @override
  String get dayBlockUndiscovered =>
      'One of them cannot breed (Undiscovered egg group).';

  @override
  String get dayBlockDitto => 'Two Ditto cannot make an egg.';

  @override
  String get dayBlockSameGender => 'You need a male and a female (or a Ditto).';

  @override
  String get dayBlockGenderless =>
      'A genderless Pokémon only breeds with a Ditto.';

  @override
  String get dayBlockNoGroup => 'They share no egg group.';

  @override
  String get dayBlockSpecial =>
      'That species\' baby follows special rules that are not generated.';

  @override
  String dayBlockIncense(String baby) {
    return 'A parent must hold the baby\'s incense ($baby); without it another species hatches, with rules that are not checked.';
  }

  @override
  String get dayBlockNoEncounter =>
      'There is no egg of that species in this game.';

  @override
  String get dayBlockInheritance =>
      'The inherited nature could not be kept while staying legal.';

  @override
  String get dayFoot =>
      'Gen 3 to 9 (except Let\'s Go, Legends: Arceus and Z-A). The egg comes from a real egg encounter of the game and is checked by the validator. At most one egg move is inherited.';

  @override
  String get rngEntry => 'RNG';

  @override
  String get rngTitle => 'RNG: nature and PID';

  @override
  String get rngPid => 'PID';

  @override
  String get rngMethod => 'Method';

  @override
  String get rngSeed => 'Seed';

  @override
  String get rngIvs => 'IVs';

  @override
  String get rngM1 => 'Method 1';

  @override
  String get rngM2 => 'Method 2';

  @override
  String get rngM3 => 'Method 3';

  @override
  String get rngM4 => 'Method 4';

  @override
  String get rngMNone => 'None (not from a seed)';

  @override
  String get rngMEgg => 'Egg (the PID follows no method)';

  @override
  String get rngNature => 'Change nature';

  @override
  String rngApplyKeep(String name) {
    return 'Change to $name, keep ★';
  }

  @override
  String rngApply(String name) {
    return 'Change to $name';
  }

  @override
  String get rngIvsKept => 'The IVs do not change.';

  @override
  String rngIvsChanged(String from, String to) {
    return 'With another seed of the same method the IVs change: $from → $to.';
  }

  @override
  String rngNote(String name, String pid) {
    return '$name nature · PID $pid';
  }

  @override
  String get rngBlockGen => 'RNG is only handled in Gen 3 and 4.';

  @override
  String get rngBlockFixed =>
      'Its PID is fixed by an event or an unhatched egg.';

  @override
  String get rngBlockMethod =>
      'Its PID follows neither method 1, 2 nor 4: there is no way to keep the method.';

  @override
  String get rngBlockNoFrame =>
      'There is no real PID of that method with that nature and the same shininess, gender and ability.';

  @override
  String get rngBlockIllegal => 'It would end up with legality warnings.';

  @override
  String get rngBlockSame => 'It already has this one.';

  @override
  String get rngFoot =>
      'Looks for another real PID of the same method (Gen 3 and 4) with the same shininess, gender and ability. Struck-out options have none.';

  @override
  String get rngSearching => 'Searching RNG frames…';

  @override
  String get qrShareTitle => 'Share team';

  @override
  String get qrShare => 'Share as QR';

  @override
  String qrTeamLine(int n) {
    return '$n Pokémon · Showdown sets';
  }

  @override
  String get qrScan => 'Scan a QR';

  @override
  String get qrFromImage => 'Pick an image with the QR';

  @override
  String get qrScanTitle => 'Scan a team';

  @override
  String get qrScanHint => 'Point the camera at a team\'s QR code.';

  @override
  String get qrNoCamera =>
      'No camera is available here: pick an image that has the code.';

  @override
  String get qrNotTeam => 'That code is not a Showdown team.';

  @override
  String get qrNoCode => 'No QR code was found in that image.';

  @override
  String get qrTooBig =>
      'The team is too big for a QR: use \"Showdown text\" instead.';

  @override
  String qrFound(int n) {
    return 'Team with $n Pokémon';
  }

  @override
  String get qrSaveTeam => 'Save to My teams';

  @override
  String get qrSaved => 'Team saved to My teams.';

  @override
  String get qrCreateHere => 'Create in the save';

  @override
  String get qrFoot =>
      'The QR carries the team\'s Showdown text (long ones are compressed). Scanning it saves to My teams or creates it in a save with \"Create from a set\".';

  @override
  String get csQr => 'QR';

  @override
  String get csQrBody =>
      'Scan a team\'s QR (with the camera or from an image) and it goes into the text box to be built.';

  @override
  String get nuzEntry => 'Nuzlocke and where to catch';

  @override
  String get nuzTitle => 'Nuzlocke';

  @override
  String get nuzTabEnc => 'Encounters';

  @override
  String get nuzTabCatch => 'Where to catch';

  @override
  String get nuzIntro =>
      'Reads the save: the first Pokémon caught at each place, from its met location. Those in the box you choose count as fainted. Read-only: the save does not change.';

  @override
  String get nuzFaintedBox => 'Fainted box';

  @override
  String get nuzNoBox => 'None';

  @override
  String nuzAlive(int n) {
    return '$n alive';
  }

  @override
  String nuzDead(int n) {
    return '$n fainted';
  }

  @override
  String get nuzCaughtAlive => 'Caught · alive';

  @override
  String get nuzCaughtDead => 'Caught · fainted';

  @override
  String get nuzNone => 'No encounter yet';

  @override
  String nuzOpen(int n) {
    return 'Places with no encounter ($n)';
  }

  @override
  String get nuzEmpty => 'There are no Pokémon caught by you in this save yet.';

  @override
  String get nuzUnsupported =>
      'Nuzlocke tracking uses the met location, which is reliable in Gen 3 to 7.';

  @override
  String get catchHint => 'Search a species';

  @override
  String get catchNone =>
      'It cannot be found in the wild or as a fixed encounter in this game.';

  @override
  String catchVia(String name) {
    return 'Caught as $name and then evolved.';
  }

  @override
  String catchLevel(int n) {
    return 'Lv. $n';
  }

  @override
  String catchLevels(String max, String min) {
    return 'Lv. $min–$max';
  }

  @override
  String get kindWild => 'Wild';

  @override
  String get kindStatic => 'Static';

  @override
  String get kindGift => 'Gift';

  @override
  String get kindTrade => 'Trade';

  @override
  String get kindRaid => 'Raid';

  @override
  String get catchFoot =>
      'Routes, encounter type and levels from the tables the legalizer uses. Finer detail (grass, surf, rods) is not in the tables yet.';

  @override
  String get wevEntry => 'World events';

  @override
  String get wevTitle => 'World events';

  @override
  String get wevIntro =>
      'Fix the clock, see the roaming legendaries and re-enable one-time encounters. Everything is saved as a new copy; the game generates the Pokémon as you play.';

  @override
  String get wevClock => 'Internal clock';

  @override
  String get wevRoamers => 'Roaming legendaries';

  @override
  String wevRoamerLine(String level, String name) {
    return '$name · Lv. $level';
  }

  @override
  String wevRoamerInfo(String hp, String map, String pid) {
    return 'map $map · HP $hp · PID $pid';
  }

  @override
  String get wevRoamerOff => 'Not roaming yet';

  @override
  String get wevRoamerOn => 'Roaming';

  @override
  String get wevRoamersNone => 'There are no roamers in this save yet.';

  @override
  String get wevStatic => 'Fixed encounters you can repeat';

  @override
  String get wevOfficial => 'Official events';

  @override
  String get wevApply => 'Apply';

  @override
  String get wevDone => 'Applied';

  @override
  String wevApplied(String title) {
    return '$title: applied. Save the copy from the save screen.';
  }

  @override
  String wevFailed(String title) {
    return '\"$title\" could not be applied to this save.';
  }

  @override
  String get wevNone =>
      'This save has no world events that can be applied reliably.';

  @override
  String get wevFoot =>
      'Each action is only offered if this save\'s flags have the name PKHeX gives them. Gen 4 roamers are read-only (the map shows as a number).';

  @override
  String get gtNotWritable =>
      'This copy is read-only: you can look, not change.';

  @override
  String get rngBlockWild4 =>
      'It is a Gen 4 wild Pokémon: PKHeX checks that the frame fits the encounter\'s slot and level, which cannot be reproduced. Gen 4 static encounters and gifts, and all of Gen 3, can.';

  @override
  String get wevAlready => 'Already so';

  @override
  String get compBoosterEnergy => 'Booster Energy';

  @override
  String get compSlowStart => 'Slow Start active';

  @override
  String get tcgModeChampions => 'Champions';

  @override
  String get tcgModeChampionsFull => 'Pokémon Champions';

  @override
  String get tcgModeTcg => 'TCG';

  @override
  String get tcgModeTcgFull => 'Pokémon TCG';

  @override
  String get tcgModeLabel => 'Battle type';

  @override
  String get tcgTabTop => 'Top';

  @override
  String get tcgTabWinners => 'Winners';

  @override
  String tcgTournaments(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString tournaments',
      one: '1 tournament',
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
      other: '$countString decks',
      one: '1 deck',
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
      other: '$countString players',
      one: '1 player',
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
      other: '$countString cards',
      one: '1 card',
    );
    return '$_temp0';
  }

  @override
  String tcgHeaderLine(String tournaments, String range, String decks) {
    return 'Standard · $tournaments, $range · $decks';
  }

  @override
  String tcgSourceLine(int minPlayers) {
    final intl.NumberFormat minPlayersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minPlayersString = minPlayersNumberFormat.format(minPlayers);

    return 'Source: Limitless · Cards: TCGdex · Tournaments with $minPlayersString or more players';
  }

  @override
  String tcgUpdated(String date) {
    return 'Data from $date';
  }

  @override
  String get tcgUpdateFailed => 'Couldn\'t update: showing the latest data.';

  @override
  String tcgDeckStats(String decks, String win) {
    return '$decks · wins $win';
  }

  @override
  String get tcgNoList => 'No recent list';

  @override
  String get tcgViewAll => 'View all';

  @override
  String get tcgViewLess => 'Show fewer';

  @override
  String get tcgWinnersIntro =>
      'Recent tournaments and the deck that won each one.';

  @override
  String tcgWinnerMeta(String players, String date, String record) {
    return '$players · $date · record $record';
  }

  @override
  String get tcgNoData =>
      'No deck data yet. It downloads by itself when you are online.';

  @override
  String get tcgDeckNotFound => 'This deck is no longer in the data.';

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
      other: '$winsString wins',
      one: '1 win',
    );
    String _temp1 = intl.Intl.pluralLogic(
      losses,
      locale: localeName,
      other: '$lossesString losses',
      one: '1 loss',
    );
    String _temp2 = intl.Intl.pluralLogic(
      ties,
      locale: localeName,
      other: '$tiesString ties',
      one: '1 tie',
    );
    return '$_temp0, $_temp1, $_temp2';
  }

  @override
  String tcgPlacingOf(String place, int players) {
    final intl.NumberFormat playersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String playersString = playersNumberFormat.format(players);

    return '$place of $playersString';
  }

  @override
  String tcgLegalStandard(String total) {
    return 'Standard legal · $total';
  }

  @override
  String tcgNotLegal(String total) {
    return 'Not Standard legal · $total';
  }

  @override
  String get tcgSectionPokemon => 'Pokémon';

  @override
  String get tcgSectionTrainer => 'Trainer';

  @override
  String get tcgSectionEnergy => 'Energy';

  @override
  String get tcgCopyList => 'Copy list';

  @override
  String get tcgCopyHint =>
      'In the text format TCG Live imports (English names).';

  @override
  String get tcgListCopied =>
      'List copied: paste it in TCG Live (Import Deck).';

  @override
  String tcgCardCopies(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString copies',
      one: '1 copy',
    );
    return '$_temp0';
  }

  @override
  String tcgCardLabel(String name, String copies) {
    return '$name, $copies';
  }

  @override
  String get tcgImageLoading => 'Loading image';

  @override
  String get tcgImageOffline => 'Offline';

  @override
  String get tcgImageMissing => 'No image';

  @override
  String get tcgImageRetry => 'Retry';

  @override
  String get tcgImageOtherPrint => 'Image from another printing of this card.';

  @override
  String get tcgImageOfflineHint =>
      'Images are downloaded when you view them: they can\'t be shown offline.';

  @override
  String get tcgCardClose => 'Close';

  @override
  String tcgHp(int hp) {
    final intl.NumberFormat hpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String hpString = hpNumberFormat.format(hp);

    return 'HP $hpString';
  }

  @override
  String get tcgAttacks => 'Attacks';

  @override
  String get tcgAbilities => 'Abilities';

  @override
  String get tcgWeakness => 'Weakness';

  @override
  String get tcgResistance => 'Resistance';

  @override
  String get tcgRetreat => 'Retreat cost';

  @override
  String tcgEvolvesFrom(String name) {
    return 'Evolves from $name';
  }

  @override
  String tcgSetNumber(String set, String number) {
    return '$set · $number';
  }

  @override
  String get tcgTypeGrass => 'Grass';

  @override
  String get tcgTypeFire => 'Fire';

  @override
  String get tcgTypeWater => 'Water';

  @override
  String get tcgTypeLightning => 'Lightning';

  @override
  String get tcgTypePsychic => 'Psychic';

  @override
  String get tcgTypeFighting => 'Fighting';

  @override
  String get tcgTypeDarkness => 'Darkness';

  @override
  String get tcgTypeMetal => 'Metal';

  @override
  String get tcgTypeDragon => 'Dragon';

  @override
  String get tcgTypeColorless => 'Colorless';

  @override
  String get tcgStageBasic => 'Basic';

  @override
  String get tcgStage1 => 'Stage 1';

  @override
  String get tcgStage2 => 'Stage 2';

  @override
  String get tcgEnergyBasic => 'Basic Energy';

  @override
  String get tcgEnergySpecial => 'Special Energy';

  @override
  String tcgAttackCost(String types) {
    return 'Cost: $types';
  }

  @override
  String get tcgRetreatNone => 'No cost';

  @override
  String tcgRetreatCost(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Colorless Energy',
      one: '1 Colorless Energy',
    );
    return '$_temp0';
  }

  @override
  String get tcgCredits =>
      'Tournaments and decks: Limitless (play.limitlesstcg.com), public community tournament data. Cards and images: TCGdex (tcgdex.dev); images are downloaded when you view them and kept in the device cache, never bundled in the app. Cards are © Nintendo / Creatures / GAME FREAK / The Pokémon Company.';

  @override
  String tcgDeckSemantics(int rank, String name, String stats, String usage) {
    final intl.NumberFormat rankNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String rankString = rankNumberFormat.format(rank);

    return '$rankString. $name, $stats, usage $usage';
  }
}
