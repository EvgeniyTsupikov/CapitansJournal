// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Captain\'s Journal';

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
  String get exportMenu => 'Export and backup';

  @override
  String get exportMenuSubtitle => 'Obsidian, ZIP archive with all data';

  @override
  String get exportMarkdown => 'Export to Markdown (Obsidian)';

  @override
  String get exportMarkdownSubtitle =>
      'ZIP: one file per day plus a full backup';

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
      'Add the widget manually: long-press the home screen → Widgets → Captain’s Journal';

  @override
  String get keyboardOnLaunchSubtitle =>
      'Put the cursor in the new note field right away so you can start typing';
}
