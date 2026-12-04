// lib/l10n/app_localizations.dart
import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'ru': {
      // Notes Page
      'app_title': 'Captain\'s Journal',
      'hint_text': 'Введите заметку...',
      'edit_note': 'Редактировать заметку',
      'enter_note_text': 'Введите текст заметки...',
      'cancel': 'Отмена',
      'save': 'Сохранить',
      'change_date': 'Изменить дату',
      'change_time': 'Изменить время',
      'select_date': 'Выберите дату',
      'select_time': 'Выберите время',
      'delete_note': 'Удалить заметку?',
      'delete_confirmation': 'Вы уверены, что хотите удалить эту заметку?',
      'cannot_undo': 'Это действие нельзя отменить.',
      'delete': 'Удалить',
      'note_deleted': 'Заметка удалена',
      'edit_text': 'Редактировать текст',
      'copy': 'Копировать',
      'note_copied': 'Запись скопирована',
      'day_info': 'Информация о дне',
      'notes_count': 'Записей',
      'export_menu': 'Экспорт и резервная копия',
      'export_menu_subtitle': 'Obsidian, ZIP-архив со всеми данными',
      'export_markdown': 'Экспорт в Markdown (Obsidian)',
      'export_markdown_subtitle': 'ZIP: файл на каждый день и полная резервная копия',
      'export_no_notes': 'Нет записей для экспорта',
      'export_failed': 'Не удалось выполнить экспорт',
      'export_notes_heading': 'Записи',
      
      // Settings Page
      'settings': 'Настройки',
      'appearance': 'Внешний вид',
      'dark_theme': 'Темная тема',
      'dark_theme_subtitle': 'Переключить между светлой и темной темой',
      'statistics': 'Статистика',
      'total_notes': 'Всего заметок',
      'days_with_notes': 'Дней с заметками',
      'data': 'Данные',
      'about_app': 'О приложении',
      'version': 'Версия',
      'about_dialog_title': 'О приложении',
      'about_dialog_content': 'Приложение с открытым исходным кодом для ведения дневника и заметок.',
      'welcome_title': 'Привет!',
      'developers': 'Для разработчиков',
      'developers_subtitle': 'Журнал отладки и служебные инструменты',
      'debug_log': 'Журнал отладки',
      'debug_log_subtitle': 'Ошибки и технические события приложения',
      'debug_log_empty': 'Журнал пуст',
      'debug_log_copied': 'Журнал скопирован',
      'debug_log_share': 'Поделиться файлом',
      'debug_log_clear': 'Очистить журнал',
      'debug_log_clear_confirm': 'Удалить все строки журнала?',
      'clear': 'Очистить',
      'storage_error': 'Не удалось сохранить запись',
      'welcome_theme_hint': 'Язык и тему можно выбрать сейчас или позже в настройках.',
      'ok': 'ОК',
      'source_code': 'Исходный код на GitHub',
      'close': 'Закрыть',
      'language': 'Язык',
      'language_subtitle': 'Выберите язык интерфейса',
      'russian': 'Русский',
      'english': 'English',
      'ukrainian': 'Українська',
      'german': 'Deutsch',
      'ui': 'Интерфейс',
      'ui_subtitle': 'Настройка отображения элементов интерфейса',
      'tab_order': 'Порядок вкладок',
      'tab_order_subtitle': 'Изменить порядок или скрыть вкладки',
      'hide_tab': 'Скрыть вкладку',
      'show_tab': 'Показать вкладку',
      'animations': 'Анимации',
      'animations_subtitle': 'Включить или выключить анимации в приложении',
      'enable_animations': 'Включить анимации',
      'on_launch': 'При запуске',
      'keyboard_on_launch': 'Открывать клавиатуру',
      'add_widget': 'Добавить виджет на главный экран',
      'add_widget_subtitle': 'Поле «Введите заметку…»: нажатие открывает приложение сразу с клавиатурой',
      'add_widget_manual': 'Добавьте виджет вручную: долгое нажатие на главном экране → Виджеты → Captain’s Journal',
      'keyboard_on_launch_subtitle': 'Сразу ставить курсор в поле новой записи, чтобы можно было писать',
    },
    'en': {
      // Notes Page
      'app_title': 'Captain\'s Journal',
      'hint_text': 'Enter note...',
      'edit_note': 'Edit Note',
      'enter_note_text': 'Enter note text...',
      'cancel': 'Cancel',
      'save': 'Save',
      'change_date': 'Change Date',
      'change_time': 'Change Time',
      'select_date': 'Select Date',
      'select_time': 'Select Time',
      'delete_note': 'Delete Note?',
      'delete_confirmation': 'Are you sure you want to delete this note?',
      'cannot_undo': 'This action cannot be undone.',
      'delete': 'Delete',
      'note_deleted': 'Note deleted',
      'edit_text': 'Edit Text',
      'copy': 'Copy',
      'note_copied': 'Note copied',
      'day_info': 'Day info',
      'notes_count': 'Notes',
      'export_menu': 'Export and backup',
      'export_menu_subtitle': 'Obsidian, ZIP archive with all data',
      'export_markdown': 'Export to Markdown (Obsidian)',
      'export_markdown_subtitle': 'ZIP: one file per day plus a full backup',
      'export_no_notes': 'No notes to export',
      'export_failed': 'Export failed',
      'export_notes_heading': 'Notes',
      
      // Settings Page
      'settings': 'Settings',
      'appearance': 'Appearance',
      'dark_theme': 'Dark Theme',
      'dark_theme_subtitle': 'Switch between light and dark theme',
      'statistics': 'Statistics',
      'total_notes': 'Total Notes',
      'days_with_notes': 'Days with Notes',
      'data': 'Data',
      'about_app': 'About',
      'version': 'Version',
      'about_dialog_title': 'About',
      'about_dialog_content': 'Open-source app for keeping a diary and notes.',
      'welcome_title': 'Hi!',
      'developers': 'For developers',
      'developers_subtitle': 'Debug log and service tools',
      'debug_log': 'Debug log',
      'debug_log_subtitle': 'App errors and technical events',
      'debug_log_empty': 'The log is empty',
      'debug_log_copied': 'Log copied',
      'debug_log_share': 'Share file',
      'debug_log_clear': 'Clear log',
      'debug_log_clear_confirm': 'Delete all log lines?',
      'clear': 'Clear',
      'storage_error': 'Could not save the note',
      'welcome_theme_hint': 'You can choose the language and theme now or later in Settings.',
      'ok': 'OK',
      'source_code': 'Source code on GitHub',
      'close': 'Close',
      'language': 'Language',
      'language_subtitle': 'Select interface language',
      'russian': 'Русский',
      'english': 'English',
      'ukrainian': 'Українська',
      'german': 'Deutsch',
      'ui': 'UI',
      'ui_subtitle': 'Interface display settings',
      'tab_order': 'Tab Order',
      'tab_order_subtitle': 'Change order or hide tabs',
      'hide_tab': 'Hide Tab',
      'show_tab': 'Show Tab',
      'animations': 'Animations',
      'animations_subtitle': 'Enable or disable animations in the app',
      'enable_animations': 'Enable Animations',
      'on_launch': 'On launch',
      'keyboard_on_launch': 'Open keyboard',
      'add_widget': 'Add widget to home screen',
      'add_widget_subtitle': 'A “Enter a note…” field: a tap opens the app ready to type',
      'add_widget_manual': 'Add the widget manually: long-press the home screen → Widgets → Captain’s Journal',
      'keyboard_on_launch_subtitle': 'Put the cursor in the new note field right away so you can start typing',
    },
    'uk': {
      // Notes Page
      'app_title': 'Captain\'s Journal',
      'hint_text': 'Введіть нотатку...',
      'edit_note': 'Редагувати нотатку',
      'enter_note_text': 'Введіть текст нотатки...',
      'cancel': 'Скасувати',
      'save': 'Зберегти',
      'change_date': 'Змінити дату',
      'change_time': 'Змінити час',
      'select_date': 'Виберіть дату',
      'select_time': 'Виберіть час',
      'delete_note': 'Видалити нотатку?',
      'delete_confirmation': 'Ви впевнені, що хочете видалити цю нотатку?',
      'cannot_undo': 'Цю дію не можна скасувати.',
      'delete': 'Видалити',
      'note_deleted': 'Нотатку видалено',
      'edit_text': 'Редагувати текст',
      'copy': 'Копіювати',
      'note_copied': 'Запис скопійовано',
      'day_info': 'Інформація про день',
      'notes_count': 'Записів',
      'export_menu': 'Експорт і резервна копія',
      'export_menu_subtitle': 'Obsidian, ZIP-архів з усіма даними',
      'export_markdown': 'Експорт у Markdown (Obsidian)',
      'export_markdown_subtitle': 'ZIP: файл на кожен день і повна резервна копія',
      'export_no_notes': 'Немає записів для експорту',
      'export_failed': 'Не вдалося виконати експорт',
      'export_notes_heading': 'Записи',
      
      // Settings Page
      'settings': 'Налаштування',
      'appearance': 'Зовнішній вигляд',
      'dark_theme': 'Темна тема',
      'dark_theme_subtitle': 'Перемкнути між світлою та темною темою',
      'statistics': 'Статистика',
      'total_notes': 'Всього нотаток',
      'days_with_notes': 'Днів з нотатками',
      'data': 'Дані',
      'about_app': 'Про додаток',
      'version': 'Версія',
      'about_dialog_title': 'Про додаток',
      'about_dialog_content': 'Застосунок з відкритим вихідним кодом для ведення щоденника та нотаток.',
      'welcome_title': 'Привіт!',
      'developers': 'Для розробників',
      'developers_subtitle': 'Журнал налагодження та службові інструменти',
      'debug_log': 'Журнал налагодження',
      'debug_log_subtitle': 'Помилки та технічні події застосунку',
      'debug_log_empty': 'Журнал порожній',
      'debug_log_copied': 'Журнал скопійовано',
      'debug_log_share': 'Поділитися файлом',
      'debug_log_clear': 'Очистити журнал',
      'debug_log_clear_confirm': 'Видалити всі рядки журналу?',
      'clear': 'Очистити',
      'storage_error': 'Не вдалося зберегти запис',
      'welcome_theme_hint': 'Мову й тему можна вибрати зараз або пізніше в налаштуваннях.',
      'ok': 'ОК',
      'source_code': 'Вихідний код на GitHub',
      'close': 'Закрити',
      'language': 'Мова',
      'language_subtitle': 'Виберіть мову інтерфейсу',
      'russian': 'Русский',
      'english': 'English',
      'ukrainian': 'Українська',
      'german': 'Deutsch',
      'ui': 'Інтерфейс',
      'ui_subtitle': 'Налаштування відображення елементів інтерфейсу',
      'tab_order': 'Порядок вкладок',
      'tab_order_subtitle': 'Змінити порядок або приховати вкладки',
      'hide_tab': 'Приховати вкладку',
      'show_tab': 'Показати вкладку',
      'animations': 'Анімації',
      'animations_subtitle': 'Увімкнути або вимкнути анімації в додатку',
      'enable_animations': 'Увімкнути анімації',
      'on_launch': 'Під час запуску',
      'keyboard_on_launch': 'Відкривати клавіатуру',
      'add_widget': 'Додати віджет на головний екран',
      'add_widget_subtitle': 'Поле «Введіть нотатку…»: натискання відкриває застосунок одразу з клавіатурою',
      'add_widget_manual': 'Додайте віджет вручну: довге натискання на головному екрані → Віджети → Captain’s Journal',
      'keyboard_on_launch_subtitle': 'Одразу ставити курсор у поле нового запису, щоб можна було писати',
    },
    'de': {
      // Notes Page
      'app_title': 'Captain\'s Journal',
      'hint_text': 'Notiz eingeben...',
      'edit_note': 'Notiz bearbeiten',
      'enter_note_text': 'Notiztext eingeben...',
      'cancel': 'Abbrechen',
      'save': 'Speichern',
      'change_date': 'Datum ändern',
      'change_time': 'Uhrzeit ändern',
      'select_date': 'Datum auswählen',
      'select_time': 'Uhrzeit auswählen',
      'delete_note': 'Notiz löschen?',
      'delete_confirmation': 'Sind Sie sicher, dass Sie diese Notiz löschen möchten?',
      'cannot_undo': 'Diese Aktion kann nicht rückgängig gemacht werden.',
      'delete': 'Löschen',
      'note_deleted': 'Notiz gelöscht',
      'edit_text': 'Text bearbeiten',
      'copy': 'Kopieren',
      'note_copied': 'Eintrag kopiert',
      'day_info': 'Tagesinfo',
      'notes_count': 'Einträge',
      'export_menu': 'Export und Sicherung',
      'export_menu_subtitle': 'Obsidian, ZIP-Archiv mit allen Daten',
      'export_markdown': 'Export nach Markdown (Obsidian)',
      'export_markdown_subtitle': 'ZIP: eine Datei pro Tag plus vollständige Sicherung',
      'export_no_notes': 'Keine Einträge zum Exportieren',
      'export_failed': 'Export fehlgeschlagen',
      'export_notes_heading': 'Einträge',
      
      // Settings Page
      'settings': 'Einstellungen',
      'appearance': 'Erscheinungsbild',
      'dark_theme': 'Dunkles Design',
      'dark_theme_subtitle': 'Zwischen hellem und dunklem Design wechseln',
      'statistics': 'Statistiken',
      'total_notes': 'Gesamt Notizen',
      'days_with_notes': 'Tage mit Notizen',
      'data': 'Daten',
      'about_app': 'Über',
      'version': 'Version',
      'about_dialog_title': 'Über',
      'about_dialog_content': 'Open-Source-App zum Führen eines Tagebuchs und von Notizen.',
      'welcome_title': 'Hallo!',
      'developers': 'Für Entwickler',
      'developers_subtitle': 'Debug-Protokoll und Service-Werkzeuge',
      'debug_log': 'Debug-Protokoll',
      'debug_log_subtitle': 'App-Fehler und technische Ereignisse',
      'debug_log_empty': 'Das Protokoll ist leer',
      'debug_log_copied': 'Protokoll kopiert',
      'debug_log_share': 'Datei teilen',
      'debug_log_clear': 'Protokoll leeren',
      'debug_log_clear_confirm': 'Alle Protokollzeilen löschen?',
      'clear': 'Leeren',
      'storage_error': 'Eintrag konnte nicht gespeichert werden',
      'welcome_theme_hint': 'Sprache und Design kannst du jetzt oder später in den Einstellungen wählen.',
      'ok': 'OK',
      'source_code': 'Quellcode auf GitHub',
      'close': 'Schließen',
      'language': 'Sprache',
      'language_subtitle': 'Interface-Sprache auswählen',
      'russian': 'Русский',
      'english': 'English',
      'ukrainian': 'Українська',
      'german': 'Deutsch',
      'ui': 'Benutzeroberfläche',
      'ui_subtitle': 'Einstellungen für die Anzeige der Benutzeroberfläche',
      'tab_order': 'Tab-Reihenfolge',
      'tab_order_subtitle': 'Reihenfolge ändern oder Tabs ausblenden',
      'hide_tab': 'Tab ausblenden',
      'show_tab': 'Tab anzeigen',
      'animations': 'Animationen',
      'animations_subtitle': 'Animationen in der App aktivieren oder deaktivieren',
      'enable_animations': 'Animationen aktivieren',
      'on_launch': 'Beim Start',
      'keyboard_on_launch': 'Tastatur öffnen',
      'add_widget': 'Widget zum Startbildschirm hinzufügen',
      'add_widget_subtitle': 'Feld „Notiz eingeben…“: Antippen öffnet die App direkt mit Tastatur',
      'add_widget_manual': 'Widget manuell hinzufügen: Startbildschirm lange drücken → Widgets → Captain’s Journal',
      'keyboard_on_launch_subtitle': 'Cursor sofort in das Feld für einen neuen Eintrag setzen, um gleich zu schreiben',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }

  // Getters for convenience
  String get appTitle => translate('app_title');
  String get hintText => translate('hint_text');
  String get editNote => translate('edit_note');
  String get enterNoteText => translate('enter_note_text');
  String get cancel => translate('cancel');
  String get save => translate('save');
  String get changeDate => translate('change_date');
  String get changeTime => translate('change_time');
  String get selectDate => translate('select_date');
  String get selectTime => translate('select_time');
  String get deleteNote => translate('delete_note');
  String get deleteConfirmation => translate('delete_confirmation');
  String get cannotUndo => translate('cannot_undo');
  String get delete => translate('delete');
  String get noteDeleted => translate('note_deleted');
  String get editText => translate('edit_text');
  String get copy => translate('copy');
  String get noteCopied => translate('note_copied');
  String get dayInfo => translate('day_info');
  String get notesCount => translate('notes_count');
  String get exportMenu => translate('export_menu');
  String get exportMenuSubtitle => translate('export_menu_subtitle');
  String get exportMarkdown => translate('export_markdown');
  String get exportMarkdownSubtitle => translate('export_markdown_subtitle');
  String get exportNoNotes => translate('export_no_notes');
  String get exportFailed => translate('export_failed');
  String get exportNotesHeading => translate('export_notes_heading');
  String get settings => translate('settings');
  String get appearance => translate('appearance');
  String get darkTheme => translate('dark_theme');
  String get darkThemeSubtitle => translate('dark_theme_subtitle');
  String get statistics => translate('statistics');
  String get totalNotes => translate('total_notes');
  String get daysWithNotes => translate('days_with_notes');
  String get data => translate('data');
  String get aboutApp => translate('about_app');
  String get version => translate('version');
  String get aboutDialogTitle => translate('about_dialog_title');
  String get aboutDialogContent => translate('about_dialog_content');
  String get welcomeTitle => translate('welcome_title');
  String get storageError => translate('storage_error');
  String get developers => translate('developers');
  String get developersSubtitle => translate('developers_subtitle');
  String get debugLog => translate('debug_log');
  String get debugLogSubtitle => translate('debug_log_subtitle');
  String get debugLogEmpty => translate('debug_log_empty');
  String get debugLogCopied => translate('debug_log_copied');
  String get debugLogShare => translate('debug_log_share');
  String get debugLogClear => translate('debug_log_clear');
  String get debugLogClearConfirm => translate('debug_log_clear_confirm');
  String get clear => translate('clear');
  String get welcomeThemeHint => translate('welcome_theme_hint');
  String get ok => translate('ok');
  String get sourceCode => translate('source_code');
  String get close => translate('close');
  String get language => translate('language');
  String get languageSubtitle => translate('language_subtitle');
  String get russian => translate('russian');
  String get english => translate('english');
  String get ukrainian => translate('ukrainian');
  String get german => translate('german');
  String get ui => translate('ui');
  String get uiSubtitle => translate('ui_subtitle');
  String get tabOrder => translate('tab_order');
  String get tabOrderSubtitle => translate('tab_order_subtitle');
  String get hideTab => translate('hide_tab');
  String get showTab => translate('show_tab');
  String get animations => translate('animations');
  String get animationsSubtitle => translate('animations_subtitle');
  String get enableAnimations => translate('enable_animations');
  String get onLaunch => translate('on_launch');
  String get keyboardOnLaunch => translate('keyboard_on_launch');
  String get addWidget => translate('add_widget');
  String get addWidgetSubtitle => translate('add_widget_subtitle');
  String get addWidgetManual => translate('add_widget_manual');
  String get keyboardOnLaunchSubtitle =>
      translate('keyboard_on_launch_subtitle');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['ru', 'en', 'uk', 'de'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

