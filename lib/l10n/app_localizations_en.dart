// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'CapitansJournal';

  @override
  String get hintText => 'Enter note...';

  @override
  String get editNote => 'Edit Note';

  @override
  String get enterNoteText => 'Enter note text...';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get changeDate => 'Change Date';

  @override
  String get changeTime => 'Change Time';

  @override
  String get selectDate => 'Select Date';

  @override
  String get selectTime => 'Select Time';

  @override
  String get deleteNote => 'Delete Note?';

  @override
  String get deleteConfirmation => 'Are you sure you want to delete this note?';

  @override
  String get cannotUndo => 'This action cannot be undone.';

  @override
  String get delete => 'Delete';

  @override
  String get noteDeleted => 'Note deleted';

  @override
  String get editText => 'Edit Text';

  @override
  String get copy => 'Copy';

  @override
  String get noteCopied => 'Note copied';

  @override
  String get dayInfo => 'Day info';

  @override
  String get notesCount => 'Notes';

  @override
  String get exportMenu => 'Import & export';

  @override
  String get exportMenuSubtitle => 'Obsidian, backup, import from text';

  @override
  String get exportMarkdown => 'Send ZIP';

  @override
  String get exportMarkdownSubtitle => 'The same — to a messenger, email or PC';

  @override
  String get exportNoNotes => 'No notes to export';

  @override
  String get exportFailed => 'Export failed';

  @override
  String get exportNotesHeading => 'Notes';

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get darkTheme => 'Dark Theme';

  @override
  String get darkThemeSubtitle => 'Switch between light and dark theme';

  @override
  String get statistics => 'Statistics';

  @override
  String get totalNotes => 'Total Notes';

  @override
  String get daysWithNotes => 'Days with Notes';

  @override
  String get data => 'Data';

  @override
  String get aboutApp => 'About';

  @override
  String get version => 'Version';

  @override
  String get aboutDialogTitle => 'About';

  @override
  String get aboutDialogContent =>
      'Open-source app for keeping a diary and notes.';

  @override
  String get welcomeTitle => 'Hi!';

  @override
  String get developers => 'For developers';

  @override
  String get developersSubtitle => 'Debug log and service tools';

  @override
  String get debugLog => 'Debug log';

  @override
  String get debugLogSubtitle => 'App errors and technical events';

  @override
  String get debugLogEmpty => 'The log is empty';

  @override
  String get debugLogCopied => 'Log copied';

  @override
  String get debugLogShare => 'Share file';

  @override
  String get debugLogClear => 'Clear log';

  @override
  String get debugLogClearConfirm => 'Delete all log lines?';

  @override
  String get clear => 'Clear';

  @override
  String get storageError => 'Could not save the note';

  @override
  String get welcomeThemeHint =>
      'You can choose the language and theme now or later in Settings.';

  @override
  String get ok => 'OK';

  @override
  String get sourceCode => 'Source code on GitHub';

  @override
  String get close => 'Close';

  @override
  String get language => 'Language';

  @override
  String get languageSubtitle => 'Select interface language';

  @override
  String get russian => 'Русский';

  @override
  String get english => 'English';

  @override
  String get ukrainian => 'Українська';

  @override
  String get german => 'Deutsch';

  @override
  String get ui => 'UI';

  @override
  String get uiSubtitle => 'Interface display settings';

  @override
  String get tabOrder => 'Tab Order';

  @override
  String get tabOrderSubtitle => 'Change order or hide tabs';

  @override
  String get hideTab => 'Hide Tab';

  @override
  String get showTab => 'Show Tab';

  @override
  String get animations => 'Animations';

  @override
  String get animationsSubtitle => 'Enable or disable animations in the app';

  @override
  String get enableAnimations => 'Enable Animations';

  @override
  String get onLaunch => 'On launch';

  @override
  String get keyboardOnLaunch => 'Open keyboard';

  @override
  String get addWidget => 'Add widget to home screen';

  @override
  String get addWidgetSubtitle =>
      'A “Enter a note…” field: a tap opens the app ready to type';

  @override
  String get addWidgetManual =>
      'Add the widget manually: long-press the home screen → Widgets → CapitansJournal';

  @override
  String get keyboardOnLaunchSubtitle =>
      'Put the cursor in the new note field right away so you can start typing';

  @override
  String get rememberPosition => 'Remember tab and position';

  @override
  String get rememberPositionSubtitle =>
      'Open the tab, calendar month and list position where you left off';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get untitled => 'Untitled';

  @override
  String get tabNotes => 'Notes';

  @override
  String get tabCalendar => 'Calendar';

  @override
  String get tabQuests => 'Quests';

  @override
  String get tabArchive => 'Archive';

  @override
  String get menuCommands => 'Commands';

  @override
  String get menuHistory => 'History';

  @override
  String get menuTrash => 'Trash';

  @override
  String get noTabsAvailable => 'No tabs available';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get tabVisible => 'Visible';

  @override
  String get tabHidden => 'Hidden';

  @override
  String get currentTabDisplay => 'Current Tab Display';

  @override
  String get noVisibleTabs => 'No visible tabs';

  @override
  String get defaultTab => 'Default Tab';

  @override
  String get trashEmpty => 'Trash is empty';

  @override
  String get clearTrashTitle => 'Clear Trash?';

  @override
  String get clearTrashMessage =>
      'All notes will be permanently deleted. This action cannot be undone.';

  @override
  String get trashCleared => 'Trash cleared';

  @override
  String get clearAll => 'Clear all';

  @override
  String trashCreatedAt(String date) {
    return 'Created: $date';
  }

  @override
  String trashDeletedAt(String date) {
    return 'Deleted: $date';
  }

  @override
  String trashDeletedIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return 'Will be deleted in: $_temp0';
  }

  @override
  String get trashDeletedSoon => 'Will be deleted soon';

  @override
  String get noteRestored => 'Note restored';

  @override
  String get restore => 'Restore';

  @override
  String get deleteForeverTitle => 'Permanently Delete?';

  @override
  String get deleteForeverMessage =>
      'This note will be permanently deleted and cannot be restored.';

  @override
  String get notePermanentlyDeleted => 'Note permanently deleted';

  @override
  String get deleteForever => 'Delete forever';

  @override
  String get actionLogsTitle => 'Action Logs';

  @override
  String get noLogsYet => 'No logs yet';

  @override
  String get actionCreate => 'Created';

  @override
  String get actionEdit => 'Edited';

  @override
  String get actionDelete => 'Deleted';

  @override
  String get actionRestore => 'Restored';

  @override
  String get actionChangeDate => 'Date Changed';

  @override
  String get actionChangeTime => 'Time Changed';

  @override
  String get actionComplete => 'Completed';

  @override
  String get actionUncomplete => 'Unchecked';

  @override
  String get logKindQuest => 'Quest';

  @override
  String get logKindTask => 'Task';

  @override
  String get logKindRoutine => 'Routine';

  @override
  String get commandsEmpty => 'No commands yet';

  @override
  String get commandValues => 'Values:';

  @override
  String get addCommand => 'Add Command';

  @override
  String get editCommand => 'Edit Command';

  @override
  String get commandNameLabel => 'Command name (without #)';

  @override
  String get nameCannotBeEmpty => 'Name cannot be empty';

  @override
  String get addCountry => 'Add country';

  @override
  String get addCity => 'Add city';

  @override
  String get addLocation => 'Add location';

  @override
  String get enterName => 'Enter name';

  @override
  String get calendarDate => 'Date';

  @override
  String get calendarLocation => 'Location';

  @override
  String get calendarDailyLog => 'Daily Log';

  @override
  String get calendarNoLocation => 'No location';

  @override
  String get calendarNoNotes => 'No notes';

  @override
  String get calendarView => 'Calendar view';

  @override
  String get calendarViewList => 'List';

  @override
  String get calendarViewGrid => 'Grid';

  @override
  String get showAll => 'Show all';

  @override
  String get collapse => 'Collapse';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get selectLocation => 'Select Location';

  @override
  String get countryLabel => 'Country:';

  @override
  String get cityLabel => 'City:';

  @override
  String get locationLabel => 'Location:';

  @override
  String get customLocation => 'Custom location';

  @override
  String get enterLocation => 'Enter location';

  @override
  String monthName(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'January',
      '2': 'February',
      '3': 'March',
      '4': 'April',
      '5': 'May',
      '6': 'June',
      '7': 'July',
      '8': 'August',
      '9': 'September',
      '10': 'October',
      '11': 'November',
      '12': 'December',
      'other': '$month',
    });
    return '$_temp0';
  }

  @override
  String get newFolder => 'New Folder';

  @override
  String get folderName => 'Folder name';

  @override
  String get editFolder => 'Edit Folder';

  @override
  String get deleteFolderTitle => 'Delete Folder?';

  @override
  String get deleteFolderMessage =>
      'All quests in this folder will also be deleted. This action cannot be undone.';

  @override
  String get noFoldersYet => 'No folders yet';

  @override
  String questCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count quests',
      one: '$count quest',
    );
    return '$_temp0';
  }

  @override
  String get addFolder => 'Add Folder';

  @override
  String get deleteQuestTitle => 'Delete Quest?';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityLow => 'Low';

  @override
  String get noQuestsYet => 'No quests yet';

  @override
  String get addQuest => 'Add Quest';

  @override
  String get addChecklistItem => 'Add Checklist Item';

  @override
  String get addItem => 'Add Item';

  @override
  String get itemText => 'Item text';

  @override
  String get editChecklistItem => 'Edit Checklist Item';

  @override
  String get editQuest => 'Edit Quest';

  @override
  String get questTitle => 'Title';

  @override
  String get priority => 'Priority';

  @override
  String get questNotes => 'Notes';

  @override
  String get enterNotes => 'Enter notes...';

  @override
  String get checklist => 'Checklist';

  @override
  String get noChecklistItems => 'No checklist items yet';

  @override
  String get questDone => 'Done';

  @override
  String questsDone(int count) {
    return 'done: $count';
  }

  @override
  String get unsavedChangesTitle => 'Save changes?';

  @override
  String get unsavedChangesMessage => 'This quest has unsaved changes.';

  @override
  String get discard => 'Discard';

  @override
  String get archiveNotes => 'Notes';

  @override
  String get archiveQuests => 'Quests';

  @override
  String get archiveSearchHint => 'Search notes';

  @override
  String get archiveEmpty => 'No notes yet';

  @override
  String get archiveNothingFound => 'Nothing found';

  @override
  String get archiveNoCompletedQuests => 'No completed quests yet';

  @override
  String noteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '$count note',
    );
    return '$_temp0';
  }

  @override
  String get tabPlaces => 'Places';

  @override
  String get placesLoading => 'Loading the city list…';

  @override
  String get placesEmpty =>
      'No new suggestions.\n\nWrite where you are, for example “Arrived in Munich” or “Left Berlin” — the city shows up here and can be saved as the day’s location.';

  @override
  String get placesHint =>
      'Looks like you were here. Save as the day’s location?';

  @override
  String placesCurrent(String location) {
    return 'Now: $location';
  }

  @override
  String get placesAccept => 'Save';

  @override
  String get placesEdit => 'Edit';

  @override
  String get placesDismiss => 'Hide';

  @override
  String get placesEditTitle => 'Location of the day';

  @override
  String get placesSaved => 'Location saved';

  @override
  String get placesSettings => 'Places';

  @override
  String get routeFormat => 'Trip format';

  @override
  String get routeFormatSubtitle =>
      'How several cities are written to the day’s location';

  @override
  String get routeFormatByCountry => 'Germany: Munich → Hof; Czechia: Prague';

  @override
  String get routeFormatWithCountry => 'Munich (Germany) → Prague (Czechia)';

  @override
  String get routeFormatCitiesOnly => 'Munich → Hof → Prague';

  @override
  String get placesDataCredit => 'Cities: GeoNames (CC BY 4.0)';

  @override
  String get factByUser => 'Set by you';

  @override
  String get factByUserInNote => 'Written by you in a note';

  @override
  String factByRules(String version) {
    return 'Suggested by rules $version';
  }

  @override
  String factByAi(String model) {
    return 'Suggested by AI: $model';
  }

  @override
  String factConfidence(int percent) {
    return 'Confidence: $percent%';
  }

  @override
  String get factEvidence => 'Based on notes:';

  @override
  String factConfirmed(String date) {
    return '✓ Confirmed by you $date';
  }

  @override
  String factEdited(String date) {
    return '✎ Corrected by you $date';
  }

  @override
  String get factNoteDeleted => 'note deleted';

  @override
  String get importText => 'Import from text';

  @override
  String get importTextSubtitle =>
      'A month of text from the old version → notes by day';

  @override
  String get importTextHint =>
      'Paste text from the old version of the app. A date line starts a day, each note starts with its time. Lines without a time continue the note. Notes that already exist (same date, time and text) are skipped, so you can import again safely.';

  @override
  String get importTextExample => 'Example';

  @override
  String get importTextFieldHint => 'Paste text here';

  @override
  String get importTextPaste => 'Paste';

  @override
  String get importTextClear => 'Clear';

  @override
  String get importTextCheck => 'Check';

  @override
  String importTextSummary(int days, int notes) {
    return 'Days: $days · notes: $notes';
  }

  @override
  String importTextPeriod(String from, String to) {
    return 'Period: $from — $to';
  }

  @override
  String importTextNew(int count) {
    return 'New: $count';
  }

  @override
  String importTextDuplicates(int count) {
    return 'Already there, skipped: $count';
  }

  @override
  String importTextWarnings(int count) {
    return 'Lines not recognised: $count';
  }

  @override
  String importTextIssueBeforeFirstDate(int line) {
    return 'Line $line: text without a date or time — skipped';
  }

  @override
  String importTextIssueBadDate(int line) {
    return 'Line $line: no such date';
  }

  @override
  String importTextIssueBadTime(int line) {
    return 'Line $line: invalid time — kept in the previous note';
  }

  @override
  String importTextIssueEmptyNote(int line) {
    return 'Line $line: empty note — skipped';
  }

  @override
  String importTextIssueNoDate(int line) {
    return 'Line $line: note without a valid day date — skipped';
  }

  @override
  String importTextRun(int count) {
    return 'Import ($count)';
  }

  @override
  String get importTextNothingNew =>
      'No new notes — everything is already in the app';

  @override
  String get importTextNoNotes =>
      'No notes found. Compare the format with the example.';

  @override
  String get importTextDone => 'Import finished';

  @override
  String importTextAdded(int count) {
    return 'Notes added: $count';
  }

  @override
  String importTextFailed(int count) {
    return 'Could not save: $count';
  }

  @override
  String get importTextLogged =>
      'The report is saved to the system log: Settings → Developers.';

  @override
  String get systemLog => 'System log';

  @override
  String get systemLogSubtitle => 'Reports on imports and other operations';

  @override
  String get systemLogEmpty => 'Nothing yet';

  @override
  String get showVersionInTitle => 'Version next to the title';

  @override
  String get showVersionInTitleSubtitle =>
      'Show the version number to the right of the app name';

  @override
  String get importExportSectionExport => 'Export';

  @override
  String get importExportSectionImport => 'Import';

  @override
  String get exportSaveToDevice => 'Save ZIP to device';

  @override
  String get exportSaveToDeviceSubtitle =>
      'Markdown for Obsidian plus a full backup — to a folder you choose, without sending';

  @override
  String exportSaved(String name) {
    return 'Saved: $name';
  }

  @override
  String monthCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '$count month',
    );
    return '$_temp0';
  }

  @override
  String dayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String get archiveCounters => 'Archive counters';

  @override
  String get archiveCountersSubtitle =>
      'What to show for years and months, and in what order';

  @override
  String get archiveCountersHint =>
      'Drag to reorder. Months are not counted for a month.';

  @override
  String get archiveCounterMonths => 'Months';

  @override
  String get archiveCounterDays => 'Days';

  @override
  String get archiveCounterNotes => 'Notes';

  @override
  String get archiveCountersNone => 'Nothing';

  @override
  String get exportLayout => 'Folder structure';

  @override
  String get exportLayoutFlat => 'One folder: CapitansJournal/YYYY-MM-DD.md';

  @override
  String get exportLayoutByYearMonth => 'By year and month: YYYY/YYYY.MM/DD.md';

  @override
  String get exportLayoutByYearMonthHint =>
      'A day file starts with the date dd.mm.yy, then notes \"HH:MM: text\"';

  @override
  String get exportPeriod => 'Period';

  @override
  String get exportPeriodAll => 'All notes';

  @override
  String get exportPeriodDay => 'Day';

  @override
  String get exportPeriodMonth => 'Month';

  @override
  String get exportPeriodYear => 'Year';

  @override
  String get exportPeriodRange => 'Date range';

  @override
  String get exportPeriodPartialHint =>
      'Only notes from this period, without the full backup';

  @override
  String get exportNoNotesInPeriod => 'No notes in the selected period';

  @override
  String get exportText => 'Export as text';

  @override
  String get exportTextSubtitle =>
      'Preview and copy, in the “Import from text” format';

  @override
  String get exportTextCopy => 'Copy';

  @override
  String get exportTextCopied => 'Text copied';

  @override
  String get importZip => 'Import from ZIP';

  @override
  String get importZipSubtitle =>
      'An export archive: day files in either folder structure';

  @override
  String get importZipBad => 'Could not read the archive';

  @override
  String importZipFiles(int read, int skipped) {
    return 'Files with notes: $read · other files skipped: $skipped';
  }

  @override
  String importTextIssueUnrecognized(int line) {
    return 'Line $line: not recognised — skipped';
  }

  @override
  String get restoreBackup => 'Restore from backup';

  @override
  String get restoreBackupSubtitle =>
      'The full backup in an export ZIP: notes, trash, quests, templates, commands, history, locations';

  @override
  String get restoreBackupHint =>
      'Only what is missing in the app is added from the backup. Nothing is deleted or replaced, and what is already there is skipped — you can restore again.';

  @override
  String get restoreNoBackup =>
      'The archive has no full backup. It is in a ZIP saved with the period “All notes”.';

  @override
  String get restoreBadBackup => 'The full backup in the archive is damaged';

  @override
  String get restoreSectionNotes => 'Notes';

  @override
  String get restoreSectionTrash => 'Trash';

  @override
  String get restoreSectionQuestFolders => 'Quest folders';

  @override
  String get restoreSectionQuests => 'Quests';

  @override
  String get restoreSectionTemplates => 'Templates';

  @override
  String get restoreSectionCommands => 'Commands';

  @override
  String get restoreSectionHistory => 'Action history';

  @override
  String get restoreSectionFacts => 'Day locations';

  @override
  String get restoreSectionSettings => 'Settings';

  @override
  String get restoreSettings => 'Settings too';

  @override
  String get restoreSettingsHint =>
      'Theme, language, tabs and more replace the current ones. They fully apply after the app restarts.';

  @override
  String get restoreRun => 'Restore';

  @override
  String get restoreNothing =>
      'Everything from the backup is already in the app';

  @override
  String get restoreDone => 'Restore complete';

  @override
  String get restoreRestart => 'Restart the app so the settings fully apply.';

  @override
  String get restoreFromArchive => 'Restore from the full backup';

  @override
  String get restoreArchiveHasBackup =>
      'The archive has a full backup: besides notes, it brings back trash, quests, templates, commands, history and locations.';

  @override
  String restoreFrom(String date) {
    return 'Backup from $date';
  }

  @override
  String restoreCounts(int all, int added) {
    return 'in backup $all · new $added';
  }

  @override
  String get security => 'Security';

  @override
  String get securitySubtitle => 'PIN on launch, hiding in recent apps';

  @override
  String get appLock => 'PIN lock';

  @override
  String get appLockSubtitle => 'The app opens only after entering the PIN';

  @override
  String get appLockNote =>
      'The PIN protects against someone who picks up your phone. The notes themselves are not encrypted yet — that is the next step. From the widget you can add a note without the PIN; other notes stay hidden. Android auto-backup to Google Drive is off — move data with a ZIP export.';

  @override
  String get pinEnter => 'Enter PIN';

  @override
  String get pinEnterCurrent => 'Enter current PIN';

  @override
  String get pinCreate => 'Create a PIN';

  @override
  String get pinCreateHint => '4 to 6 digits, then “OK”';

  @override
  String get pinRepeat => 'Repeat the PIN';

  @override
  String get pinMismatch => 'The PINs don\'t match — try again';

  @override
  String get pinChange => 'Change PIN';

  @override
  String get pinChanged => 'PIN changed';

  @override
  String get pinForgot => 'Forgot PIN?';

  @override
  String get lockAfter => 'Lock';

  @override
  String get lockImmediately => 'Right after leaving';

  @override
  String get lockAfter1 => 'After 1 minute in background';

  @override
  String get lockAfter5 => 'After 5 minutes in background';

  @override
  String get lockAfter15 => 'After 15 minutes in background';

  @override
  String get hideContent => 'Hide content';

  @override
  String get hideContentSubtitle =>
      'Recent apps show a blank screen; screenshots are blocked';

  @override
  String get recoveryCodeTitle => 'Recovery code';

  @override
  String get recoveryCodeHint =>
      'If you forget the PIN, this code lets you set a new one without losing notes. Write it down and keep it away from the phone — it won\'t be shown again.';

  @override
  String get recoveryCodeSaved => 'I wrote the code down';

  @override
  String get recoveryCodeDone => 'Done';

  @override
  String get recoveryCodeNew => 'New recovery code';

  @override
  String get recoveryCodeNewSubtitle => 'The old code will stop working';

  @override
  String get recoveryEnterHint =>
      'Enter the recovery code shown when you turned the PIN on.';

  @override
  String get recoveryCheck => 'Check';

  @override
  String get quickNote => 'Quick note';

  @override
  String get quickNoteHint =>
      'The note is added without the PIN; other notes stay hidden.';

  @override
  String get quickNoteUnlock => 'Unlock with PIN';

  @override
  String get quickNoteSaved => 'Note saved';

  @override
  String pinWrong(int count) {
    return 'Wrong PIN. Attempts left: $count';
  }

  @override
  String recoveryCodeWrong(int count) {
    return 'Wrong code. Attempts left: $count';
  }

  @override
  String pinBlocked(String wait) {
    return 'Too many attempts. Try again in $wait';
  }

  @override
  String get biometric => 'Fingerprint or face';

  @override
  String get biometricSubtitle =>
      'Unlock without the PIN; the PIN stays as a fallback';

  @override
  String get biometricUnavailable =>
      'No fingerprint or face is set up on this phone';

  @override
  String get biometricConfirm => 'Confirm to unlock with fingerprint or face';

  @override
  String get biometricReason => 'Unlock CapitansJournal';

  @override
  String get biometricUnlock => 'Unlock with fingerprint or face';

  @override
  String get biometricUsePin => 'Use PIN';

  @override
  String get archiveSupplements => 'Supplements';

  @override
  String get supplementCategoryNew => 'New category';

  @override
  String get supplementCategoryRename => 'Rename';

  @override
  String get supplementCategoryHint => 'For example, “Minerals”';

  @override
  String get supplementNew => 'Add substance';

  @override
  String get supplementEdit => 'Substance';

  @override
  String get supplementName => 'Name';

  @override
  String get supplementNameHint => 'For example, “Magnesium”';

  @override
  String get supplementAliases => 'Other names';

  @override
  String get supplementAliasesHint =>
      'Comma-separated — used to find the substance in notes: “l-theanine, theanine”';

  @override
  String get supplementDose => 'Default dose';

  @override
  String get supplementBadDose => 'A number, e.g. 400 or 1.5';

  @override
  String get supplementUnit => 'Unit';

  @override
  String get supplementCategory => 'Category';

  @override
  String get supplementsEmpty =>
      'The supplements list is empty. Add a category (e.g. “Minerals”), then substances in it — and the app will find their intakes in your notes.';

  @override
  String get supplementsHint =>
      'An intake is found in the note text: “magnesium 400 mg, glycine”. Without a dose, the default dose is used. The “Took supplements” button next to the input inserts such text.';

  @override
  String get supplementNoIntakes => 'no intakes';

  @override
  String get supplementTake => 'Took supplements';

  @override
  String get supplementInsert => 'Insert into note';

  @override
  String get restoreSectionSupplementCategories => 'Supplement categories';

  @override
  String get restoreSectionSupplements => 'Supplements';

  @override
  String supplementDeleteConfirm(String name) {
    return 'Remove “$name” from the list? Notes won\'t change.';
  }

  @override
  String supplementCategoryDeleteConfirm(String name, int count) {
    return 'Delete the category “$name” and its substances: $count? Notes won\'t change.';
  }

  @override
  String supplementLast(String date) {
    return 'last $date';
  }

  @override
  String supplementIntakes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count intakes',
      one: '$count intake',
    );
    return '$_temp0';
  }

  @override
  String get dataNotes => 'Notes';

  @override
  String get dataTrash => 'Trash';

  @override
  String get dataQuests => 'Quests and folders';

  @override
  String get dataTemplates => 'Templates';

  @override
  String get dataCommands => 'Commands';

  @override
  String get dataHistory => 'History and log';

  @override
  String get dataPlaces => 'Day locations and summaries';

  @override
  String get dataSupplements => 'Supplements';

  @override
  String get dataSettings => 'Settings';

  @override
  String get dataAll => 'All data';

  @override
  String get exportCategories => 'What to export';

  @override
  String get exportCategoriesPeriodHint => 'For a period — notes only';

  @override
  String get exportNothingChosen => 'Nothing chosen to export';

  @override
  String get supplementSettings => 'Settings';

  @override
  String supplementCategoryOf(String name) {
    return 'Category: $name';
  }

  @override
  String supplementOtherNames(String names) {
    return 'Other names: $names';
  }

  @override
  String supplementDefaultDose(String dose) {
    return 'Default dose: $dose';
  }

  @override
  String supplementFirstIntake(String date) {
    return 'First intake: $date';
  }

  @override
  String supplementLastIntake(String date) {
    return 'Last intake: $date';
  }

  @override
  String supplementTotal(String amounts) {
    return 'Total: $amounts';
  }

  @override
  String get supplementShowIntakes => 'Show intake dates';

  @override
  String get supplementFromDefault => 'default dose';

  @override
  String get noteActionsTooltip => 'Note actions';

  @override
  String get searchTooltip => 'Search';

  @override
  String get searchHint => 'Search notes';

  @override
  String get searchClear => 'Clear';

  @override
  String get searchStart =>
      'Type one or more words — notes containing all of them are found. Case does not matter.';

  @override
  String get searchNothing => 'Nothing found';

  @override
  String searchFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes found',
      one: '$count note found',
    );
    return '$_temp0';
  }

  @override
  String get noteViewRemoved => 'The note was deleted';

  @override
  String get daySummary => 'Day summary';

  @override
  String get daySummaryHint => 'How the day went, in your own words';

  @override
  String get daySummarySaved => 'Day summary saved';

  @override
  String get supplementNotIntake => 'Not an intake';

  @override
  String get supplementIsIntake => 'This is an intake';

  @override
  String get supplementExcluded => 'not an intake';

  @override
  String get supplementIntakesHint =>
      'Long press — mark as not an intake (“ran out of magnesium”)';

  @override
  String get archiveAll => 'Everything';

  @override
  String get archiveSummaries => 'Summaries';

  @override
  String get archiveSection => 'Section';

  @override
  String get archiveNoSummaries =>
      'No summaries yet. Write a day summary with ⓘ next to the day on the Notes tab, and week, month and year summaries with the buttons above.';

  @override
  String get summaryWeek => 'Week summary';

  @override
  String get summaryMonth => 'Month summary';

  @override
  String get summaryYear => 'Year summary';

  @override
  String summaryWeekLabel(int week, String range) {
    return 'Week $week · $range';
  }

  @override
  String get summaryPeriodHint => 'How this period went, in your own words';

  @override
  String get summaryChoosePeriod => 'Choose a period';

  @override
  String get summaryWritten => 'summary written';

  @override
  String get summarySaved => 'Summary saved';

  @override
  String get supplementCategoryOrder => 'Change order';

  @override
  String get supplementCategoryOrderHint =>
      'Drag a category or tap the arrows.';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get newQuest => 'New quest';

  @override
  String folderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders',
      one: '$count folder',
    );
    return '$_temp0';
  }

  @override
  String get questsEmpty => 'No folders or quests yet';

  @override
  String get questTags => 'Tags';

  @override
  String get questTagHint => 'For example: health, finance, growth';

  @override
  String get questAddTag => 'Add tag';

  @override
  String get questRemoveTag => 'Remove tag';

  @override
  String get questsWithoutFolder => 'No folder';

  @override
  String get deleteFolderNestedMessage =>
      'All nested folders and their quests will be deleted too. This cannot be undone.';

  @override
  String get tabFlow => 'Flow';

  @override
  String get archiveRoutines => 'Routines';

  @override
  String get routineNew => 'New routine';

  @override
  String get routineEdit => 'Edit routine';

  @override
  String get routineName => 'Name';

  @override
  String get routineSteps => 'Steps — one per line';

  @override
  String get routineStepsHint => 'Push-ups\nSquats\nBends';

  @override
  String routineStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '$count step',
    );
    return '$_temp0';
  }

  @override
  String routineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '$count routine',
    );
    return '$_temp0';
  }

  @override
  String get routinesEmpty =>
      'No routines yet. Tap “+” to create a routine or a folder.';

  @override
  String get routineFolderEmpty => 'No routines in this folder yet';

  @override
  String get routineDeleteTitle => 'Delete routine?';

  @override
  String get routineDeleteMessage =>
      'It will be removed from complexes too. What is already in the flow stays.';

  @override
  String get routineFolderDeleteMessage =>
      'Nested folders and their routines will be deleted too. What is already in the flow stays.';

  @override
  String get complexes => 'Complexes';

  @override
  String get complexNew => 'New complex';

  @override
  String get complexEdit => 'Edit complex';

  @override
  String get complexName => 'Complex name';

  @override
  String get complexesEmpty =>
      'No complexes yet. Build one from routines, e.g. “Morning routine”.';

  @override
  String get complexAddRoutines => 'Add routines';

  @override
  String get complexNoRoutines => 'No routines in this complex yet';

  @override
  String get complexDeleteTitle => 'Delete complex?';

  @override
  String get flowAdd => 'Add to flow';

  @override
  String get flowAddRoutine => 'Routine';

  @override
  String get flowAddComplex => 'Complex';

  @override
  String get flowAddTask => 'Task';

  @override
  String get flowTaskHint => 'What to do?';

  @override
  String get flowEditTask => 'Edit task';

  @override
  String get flowEmpty =>
      'Nothing planned for this day. Tap “+” to add a routine, a complex or a task.';

  @override
  String flowProgress(int done, int total) {
    return 'Done $done of $total';
  }

  @override
  String get flowToday => 'Today';

  @override
  String get flowPrevDay => 'Previous day';

  @override
  String get flowNextDay => 'Next day';

  @override
  String get flowNoRoutines =>
      'No routines yet. Create them in “Routines” (button at the top).';

  @override
  String get flowNoComplexes =>
      'No complexes yet. Build them in “Routines” → “Complexes”.';

  @override
  String get flowPickRoutines => 'Choose routines';

  @override
  String get flowPickComplex => 'Choose a complex';

  @override
  String get dataRoutines => 'Routines and flow';

  @override
  String get restoreSectionRoutineFolders => 'Routine folders';

  @override
  String get restoreSectionRoutines => 'Routines';

  @override
  String get restoreSectionRoutineComplexes => 'Routine complexes';

  @override
  String get restoreSectionFlow => 'Flow (day plan)';

  @override
  String get aboutLicense => 'Open source, licensed under GNU AGPL-3.0';

  @override
  String get questSettings => 'Quest settings';

  @override
  String get questShowCompleted => 'Show completed';

  @override
  String get questShowCompletedHint =>
      'Completed quests are always in Archive → “Quests”';

  @override
  String get questCompletedLast => 'Completed at the end of the list';

  @override
  String get questOrder => 'Quest order';

  @override
  String get questOrderAdded => 'As added';

  @override
  String get questOrderNewest => 'Newest first';

  @override
  String get questOrderPriority => 'By priority';

  @override
  String get questShowNumber => 'Show number (Q-12)';

  @override
  String get questShowTags => 'Show tags';

  @override
  String get questDefaultPriority => 'Priority of a new quest';

  @override
  String questsCompletedHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completed quests hidden',
      one: '$count completed quest hidden',
    );
    return '$_temp0';
  }

  @override
  String get questDue => 'Due date';

  @override
  String get questNoDue => 'No due date';

  @override
  String get questDueClear => 'Remove due date';

  @override
  String get questOverdue => 'Overdue';

  @override
  String get questDueToday => 'Today';

  @override
  String questCompletedOn(String date) {
    return 'Completed $date';
  }

  @override
  String get questOrderDue => 'By due date';

  @override
  String get questMove => 'Move…';

  @override
  String get questMoveTitle => 'Move to folder';

  @override
  String get questFolder => 'Folder';

  @override
  String questMoved(String folder) {
    return 'Moved to $folder';
  }

  @override
  String get questAllStepsDoneTitle => 'All steps done';

  @override
  String get questAllStepsDoneMessage => 'Mark the quest as completed?';

  @override
  String get questNotYet => 'Not yet';

  @override
  String get questMarkDone => 'Completed';

  @override
  String questStepsProgress(int done, int total) {
    return 'Steps: $done of $total';
  }

  @override
  String get questNewStep => 'New step';

  @override
  String get questMoveFolderTitle => 'Move folder';

  @override
  String flowStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '$count step',
    );
    return '$_temp0';
  }

  @override
  String get archiveExercises => 'Exercises';

  @override
  String get exerciseNew => 'New exercise';

  @override
  String get exerciseEdit => 'Edit exercise';

  @override
  String get exerciseName => 'Name';

  @override
  String get exerciseDescription => 'Description';

  @override
  String get exerciseDescriptionHint => 'How to do it, how many reps';

  @override
  String get exerciseTags => 'Tags';

  @override
  String get exerciseTagsHint => 'Comma-separated: back, stretching';

  @override
  String get exercisesEmpty => 'No exercises yet. Tap “+” to add one.';

  @override
  String get exercisesNoneWithTag => 'No exercises with this tag';

  @override
  String get exerciseAllTags => 'All';

  @override
  String get exerciseDeleteTitle => 'Delete exercise?';

  @override
  String get exerciseDeleteMessage =>
      'It will also disappear from routines. Past days in Flow won\'t change.';

  @override
  String exerciseInRoutines(String names) {
    return 'In routines: $names';
  }

  @override
  String get exercisesPick => 'Choose exercises';

  @override
  String get routineExercises => 'Exercises';

  @override
  String get routineAddExercise => 'Add exercise';

  @override
  String get flowAddExercise => 'Exercise';

  @override
  String get logKindExercise => 'Exercise';

  @override
  String get restoreSectionExercises => 'Exercises';

  @override
  String get slangTitle => 'Slang dictionary';

  @override
  String get slangTileHint =>
      'Your abbreviations and intake words: “took m, z”';

  @override
  String get slangIntro =>
      'So intakes are found in notes written your way. A 1–2 character abbreviation counts only next to a dose with a unit (“m 400 mg”) or when the same sentence has an intake word (“took m”).';

  @override
  String get slangProbe => 'Test a phrase';

  @override
  String get slangProbeHint => 'For example: took m, z';

  @override
  String get slangProbeNothing => 'Nothing found';

  @override
  String slangProbeFound(String names) {
    return 'Found: $names';
  }

  @override
  String get slangSupplements => 'Abbreviations and slang for substances';

  @override
  String get slangSupplementsEmpty => 'None yet. Tap “+”: “m” → Magnesium.';

  @override
  String get slangIntakeWords => 'Intake words';

  @override
  String slangBuiltIn(String words) {
    return 'Built-in: $words';
  }

  @override
  String get slangAdd => 'New word';

  @override
  String get slangEdit => 'Edit word';

  @override
  String get slangKindSupplement => 'Substance';

  @override
  String get slangKindIntake => 'Intake word';

  @override
  String get slangPhrase => 'How you write it';

  @override
  String get slangPhraseSupplementHint => 'm, mag';

  @override
  String get slangPhraseIntakeHint => 'took, popped';

  @override
  String get slangMeans => 'Means';

  @override
  String get slangNoSupplements => 'Add a substance to the catalog first';

  @override
  String get slangShortNote => 'only with a dose or an intake word';

  @override
  String get slangShortHint =>
      'Short: counts only next to a dose with a unit (“m 400 mg”) or when the same sentence has an intake word (“took m”).';

  @override
  String get restoreSectionSlang => 'Supplement slang dictionary';

  @override
  String get dbEncryption => 'Encrypt data';

  @override
  String get dbEncryptionSubtitle =>
      'The database is encrypted with a key from the phone\'s Keystore. Make a backup first; applies after restart.';

  @override
  String get dbEncryptionRestart =>
      'Encryption will change after the app restarts.';

  @override
  String get zipPassword => 'Archive password';

  @override
  String get zipPasswordHint =>
      'Optional: the ZIP is AES-encrypted and can\'t be opened without it';

  @override
  String get zipPasswordPrompt =>
      'The archive is encrypted — enter the password';

  @override
  String get zipPasswordWrong => 'Wrong password';

  @override
  String get zipPasswordField => 'Password';

  @override
  String get questSearchHint => 'Title, notes, tag or Q-12';

  @override
  String get questSearchNothing => 'Nothing found';

  @override
  String get questSearch => 'Search quests';

  @override
  String get slangNotIntakeWords => 'Not-an-intake words';

  @override
  String get slangNotIntakeNote =>
      'If such a word is in the phrase, the mention isn\'t counted as an intake.';

  @override
  String get slangKindNotIntake => 'Not an intake';

  @override
  String get slangPhraseNotIntakeHint => 'ran out, bought';

  @override
  String get logsSearchHint => 'Search text';

  @override
  String get logsFilterAll => 'All';

  @override
  String get logKindNote => 'Note';

  @override
  String get logsNothingFound => 'Nothing found';

  @override
  String get scheduleTitle => 'Schedule';

  @override
  String get scheduleEveryDay => 'Every day';

  @override
  String get scheduleWorkdays => 'Weekdays';

  @override
  String get scheduleHint =>
      'The routine appears in Flow on the chosen days. An item you delete by hand doesn\'t come back.';

  @override
  String get exerciseAddResult => 'Log a result';

  @override
  String get exerciseResults => 'Results history';

  @override
  String get exerciseResultHint => 'For example: 20, 3×15, 40 kg';

  @override
  String get statsStreak => 'Streak, days';

  @override
  String get statsBestStreak => 'Best streak';

  @override
  String get statsPercent => 'Last 30 days';

  @override
  String get statsDays => 'Days in 30';

  @override
  String statsLastDays(int n) {
    return 'Last $n days';
  }

  @override
  String get statsTitle => 'Statistics';

  @override
  String get flowAddTaskAdvanced => 'Advanced settings';

  @override
  String get flowTasksFolder => 'Tasks from Flow';

  @override
  String get questPhotos => 'Photos';

  @override
  String get questPhotoAdd => 'Add photo';

  @override
  String get questPhotoRemove => 'Remove photo';

  @override
  String get questPhotoError => 'Could not add the photo';

  @override
  String get questEncryptPhotos => 'Encrypt new photos';

  @override
  String get questEncryptPhotosHint =>
      'Photos are stored encrypted with a key from the phone\'s secure storage. Photos already saved are not changed. Photos are not included in backups.';

  @override
  String get tabLongPressReorder => 'Reorder by long press';

  @override
  String get tabLongPressReorderHint =>
      'Press and hold a tab, then drag it to the place you want';

  @override
  String questCreatedOn(String date) {
    return 'Created $date';
  }

  @override
  String get questActive => 'Active';

  @override
  String get archiveNoQuests => 'No quests yet';

  @override
  String get details => 'Details';

  @override
  String get flowKindTask => 'Task';

  @override
  String get flowKindRoutine => 'Routine';

  @override
  String get flowKindComplex => 'Complex';

  @override
  String get flowKindExercise => 'Exercise';

  @override
  String flowInfoDay(String day) {
    return 'Day: $day';
  }

  @override
  String flowInfoDoneAt(String time) {
    return 'Done at $time';
  }

  @override
  String get flowInfoNotDone => 'Not done';

  @override
  String get flowInfoSteps => 'Steps';

  @override
  String get guideTitle => 'How it works';

  @override
  String get guideSubtitle => 'Gestures and tips: Flow, tabs, quests';

  @override
  String get guideFlowTitle => 'Flow: switching days';

  @override
  String get guideFlowText =>
      'Switch days with the arrows at the top. Or with gestures: pull the list up from the bottom and release for the next day, pull down from the top for the previous one. Tapping “Next day” at the bottom does the same. This is how the neighbouring-day headers look:';

  @override
  String get guideTabsTitle => 'Tabs: order';

  @override
  String get guideTabsText =>
      'To reorder tabs, press and hold a tab, drag it where you want and release — it stays there. You can turn the gesture off in Settings: “Tab Order”.';

  @override
  String get guideQuestsTitle => 'Quests and tasks';

  @override
  String get guideQuestsText =>
      'Flow tasks are quests in the default folder. The “⋮” menu of a Flow item has “Details”. In the Archive every quest has an (i) button for details and a pencil for editing; the Archive shows both completed and still-active quests.';

  @override
  String get autoBackup => 'Weekly auto-backup';

  @override
  String autoBackupHint(int count) {
    return 'A full data backup at launch, at most once a week. The last $count are kept.';
  }

  @override
  String get autoBackupFolder => 'Backup folder';

  @override
  String get autoBackupFolderDefault => 'App folder (tap to choose your own)';

  @override
  String get autoBackupNow => 'Back up now';

  @override
  String get autoBackupNever => 'No backups yet';

  @override
  String autoBackupLast(String date) {
    return 'Last: $date';
  }

  @override
  String get autoBackupSaved => 'Backup saved';

  @override
  String get autoBackupSavedFallback =>
      'The chosen folder is unavailable — backup saved to the app folder';

  @override
  String get autoBackupFailed => 'Could not save the backup';

  @override
  String get restoreQuestsUnchecked =>
      'The backup has quests, but they are not selected — they will not be restored.';

  @override
  String get integrityTitle => 'Database check';

  @override
  String get integrityProblem =>
      'Problems were found while checking the database. Nothing was changed. We recommend making a backup and, if needed, restoring from the latest auto-backup (Export → Restore from backup).';

  @override
  String get flowOverdue => 'Overdue';

  @override
  String get flowDueToday => 'Due today';

  @override
  String get searchHintAll => 'Search notes, quests, routines';

  @override
  String get searchSectionExercises => 'Exercises';

  @override
  String get weekReviewTitle => 'Weekly review';

  @override
  String get weekReviewNotes => 'Notes';

  @override
  String get weekReviewQuestsDone => 'Quests done';

  @override
  String get weekReviewQuestsMissed => 'Quests missed';

  @override
  String get weekReviewPlan => 'Flow plan';

  @override
  String get weekReviewActiveDays => 'Active days';

  @override
  String get weekReviewStreak => 'Active-day streak';

  @override
  String get weekReviewVsPrevious =>
      'On the right: change from the previous week';

  @override
  String get weekReviewCopy => 'Copy as text';

  @override
  String get weekReviewCopied => 'Review copied';

  @override
  String get weekReviewPrev => 'Previous week';

  @override
  String get weekReviewNext => 'Next week';

  @override
  String get questRepeat => 'Repeat';

  @override
  String get questRepeatNone => 'No repeat';

  @override
  String get questRepeatDaily => 'Every day';

  @override
  String get questRepeatWeekly => 'Every week';

  @override
  String get questRepeatMonthly => 'Every month';

  @override
  String get questChecklistDue => 'Due date';

  @override
  String get flowSubtasksDue => 'Subtasks due';

  @override
  String get questBlockedBy => 'Depends on';

  @override
  String get questBlockedByNone => 'Depends on nothing';

  @override
  String get questBlocks => 'Blocks';

  @override
  String get questBlockedByNoOptions => 'No other quests to choose';

  @override
  String get questBlockedTitle => 'Quest is waiting';

  @override
  String get questBlockedMessage => 'These come first:';

  @override
  String get questAttachments => 'Attachments';

  @override
  String get questAttachmentAdd => 'Add a file';

  @override
  String get questAttachmentError => 'Could not add the file';

  @override
  String get questAttachmentMissing => 'The file is not on this phone';

  @override
  String get tabInventory => 'Items';

  @override
  String get dataInventory => 'Inventory';

  @override
  String get logKindInventory => 'Item';

  @override
  String get inventorySearchHint => 'Search: name, brand, I-7…';

  @override
  String get inventoryEmpty => 'No items yet.\n\nTap “+” to add the first one.';

  @override
  String get inventoryNew => 'New item';

  @override
  String get inventoryName => 'Name';

  @override
  String get inventoryBrand => 'Brand';

  @override
  String get inventorySize => 'Size';

  @override
  String get inventoryColor => 'Colour';

  @override
  String get inventoryTags => 'Tags (comma-separated)';

  @override
  String get inventoryNotes => 'Notes';

  @override
  String get inventoryLinks => 'Purchase links';

  @override
  String get inventoryLinkHint => 'Link (https://…)';

  @override
  String get inventoryLinkError => 'Could not open the link';

  @override
  String get inventoryDeleteTitle => 'Delete this item?';
}
