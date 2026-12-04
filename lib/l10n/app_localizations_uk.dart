// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'Captain\'s Journal';

  @override
  String get hintText => 'Введіть нотатку...';

  @override
  String get editNote => 'Редагувати нотатку';

  @override
  String get enterNoteText => 'Введіть текст нотатки...';

  @override
  String get cancel => 'Скасувати';

  @override
  String get save => 'Зберегти';

  @override
  String get changeDate => 'Змінити дату';

  @override
  String get changeTime => 'Змінити час';

  @override
  String get selectDate => 'Виберіть дату';

  @override
  String get selectTime => 'Виберіть час';

  @override
  String get deleteNote => 'Видалити нотатку?';

  @override
  String get deleteConfirmation =>
      'Ви впевнені, що хочете видалити цю нотатку?';

  @override
  String get cannotUndo => 'Цю дію не можна скасувати.';

  @override
  String get delete => 'Видалити';

  @override
  String get noteDeleted => 'Нотатку видалено';

  @override
  String get editText => 'Редагувати текст';

  @override
  String get copy => 'Копіювати';

  @override
  String get noteCopied => 'Запис скопійовано';

  @override
  String get dayInfo => 'Інформація про день';

  @override
  String get notesCount => 'Записів';

  @override
  String get exportMenu => 'Експорт і резервна копія';

  @override
  String get exportMenuSubtitle => 'Obsidian, ZIP-архів з усіма даними';

  @override
  String get exportMarkdown => 'Експорт у Markdown (Obsidian)';

  @override
  String get exportMarkdownSubtitle =>
      'ZIP: файл на кожен день і повна резервна копія';

  @override
  String get exportNoNotes => 'Немає записів для експорту';

  @override
  String get exportFailed => 'Не вдалося виконати експорт';

  @override
  String get exportNotesHeading => 'Записи';

  @override
  String get settings => 'Налаштування';

  @override
  String get appearance => 'Зовнішній вигляд';

  @override
  String get darkTheme => 'Темна тема';

  @override
  String get darkThemeSubtitle => 'Перемкнути між світлою та темною темою';

  @override
  String get statistics => 'Статистика';

  @override
  String get totalNotes => 'Всього нотаток';

  @override
  String get daysWithNotes => 'Днів з нотатками';

  @override
  String get data => 'Дані';

  @override
  String get aboutApp => 'Про додаток';

  @override
  String get version => 'Версія';

  @override
  String get aboutDialogTitle => 'Про додаток';

  @override
  String get aboutDialogContent =>
      'Застосунок з відкритим вихідним кодом для ведення щоденника та нотаток.';

  @override
  String get welcomeTitle => 'Привіт!';

  @override
  String get developers => 'Для розробників';

  @override
  String get developersSubtitle =>
      'Журнал налагодження та службові інструменти';

  @override
  String get debugLog => 'Журнал налагодження';

  @override
  String get debugLogSubtitle => 'Помилки та технічні події застосунку';

  @override
  String get debugLogEmpty => 'Журнал порожній';

  @override
  String get debugLogCopied => 'Журнал скопійовано';

  @override
  String get debugLogShare => 'Поділитися файлом';

  @override
  String get debugLogClear => 'Очистити журнал';

  @override
  String get debugLogClearConfirm => 'Видалити всі рядки журналу?';

  @override
  String get clear => 'Очистити';

  @override
  String get storageError => 'Не вдалося зберегти запис';

  @override
  String get welcomeThemeHint =>
      'Мову й тему можна вибрати зараз або пізніше в налаштуваннях.';

  @override
  String get ok => 'ОК';

  @override
  String get sourceCode => 'Вихідний код на GitHub';

  @override
  String get close => 'Закрити';

  @override
  String get language => 'Мова';

  @override
  String get languageSubtitle => 'Виберіть мову інтерфейсу';

  @override
  String get russian => 'Русский';

  @override
  String get english => 'English';

  @override
  String get ukrainian => 'Українська';

  @override
  String get german => 'Deutsch';

  @override
  String get ui => 'Інтерфейс';

  @override
  String get uiSubtitle => 'Налаштування відображення елементів інтерфейсу';

  @override
  String get tabOrder => 'Порядок вкладок';

  @override
  String get tabOrderSubtitle => 'Змінити порядок або приховати вкладки';

  @override
  String get hideTab => 'Приховати вкладку';

  @override
  String get showTab => 'Показати вкладку';

  @override
  String get animations => 'Анімації';

  @override
  String get animationsSubtitle => 'Увімкнути або вимкнути анімації в додатку';

  @override
  String get enableAnimations => 'Увімкнути анімації';

  @override
  String get onLaunch => 'Під час запуску';

  @override
  String get keyboardOnLaunch => 'Відкривати клавіатуру';

  @override
  String get addWidget => 'Додати віджет на головний екран';

  @override
  String get addWidgetSubtitle =>
      'Поле «Введіть нотатку…»: натискання відкриває застосунок одразу з клавіатурою';

  @override
  String get addWidgetManual =>
      'Додайте віджет вручну: довге натискання на головному екрані → Віджети → Captain’s Journal';

  @override
  String get keyboardOnLaunchSubtitle =>
      'Одразу ставити курсор у поле нового запису, щоб можна було писати';
}
