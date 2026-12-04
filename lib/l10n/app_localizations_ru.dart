// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Captain\'s Journal';

  @override
  String get hintText => 'Введите заметку...';

  @override
  String get editNote => 'Редактировать заметку';

  @override
  String get enterNoteText => 'Введите текст заметки...';

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get changeDate => 'Изменить дату';

  @override
  String get changeTime => 'Изменить время';

  @override
  String get selectDate => 'Выберите дату';

  @override
  String get selectTime => 'Выберите время';

  @override
  String get deleteNote => 'Удалить заметку?';

  @override
  String get deleteConfirmation =>
      'Вы уверены, что хотите удалить эту заметку?';

  @override
  String get cannotUndo => 'Это действие нельзя отменить.';

  @override
  String get delete => 'Удалить';

  @override
  String get noteDeleted => 'Заметка удалена';

  @override
  String get editText => 'Редактировать текст';

  @override
  String get copy => 'Копировать';

  @override
  String get noteCopied => 'Запись скопирована';

  @override
  String get dayInfo => 'Информация о дне';

  @override
  String get notesCount => 'Записей';

  @override
  String get exportMenu => 'Экспорт и резервная копия';

  @override
  String get exportMenuSubtitle => 'Obsidian, ZIP-архив со всеми данными';

  @override
  String get exportMarkdown => 'Экспорт в Markdown (Obsidian)';

  @override
  String get exportMarkdownSubtitle =>
      'ZIP: файл на каждый день и полная резервная копия';

  @override
  String get exportNoNotes => 'Нет записей для экспорта';

  @override
  String get exportFailed => 'Не удалось выполнить экспорт';

  @override
  String get exportNotesHeading => 'Записи';

  @override
  String get settings => 'Настройки';

  @override
  String get appearance => 'Внешний вид';

  @override
  String get darkTheme => 'Темная тема';

  @override
  String get darkThemeSubtitle => 'Переключить между светлой и темной темой';

  @override
  String get statistics => 'Статистика';

  @override
  String get totalNotes => 'Всего заметок';

  @override
  String get daysWithNotes => 'Дней с заметками';

  @override
  String get data => 'Данные';

  @override
  String get aboutApp => 'О приложении';

  @override
  String get version => 'Версия';

  @override
  String get aboutDialogTitle => 'О приложении';

  @override
  String get aboutDialogContent =>
      'Приложение с открытым исходным кодом для ведения дневника и заметок.';

  @override
  String get welcomeTitle => 'Привет!';

  @override
  String get developers => 'Для разработчиков';

  @override
  String get developersSubtitle => 'Журнал отладки и служебные инструменты';

  @override
  String get debugLog => 'Журнал отладки';

  @override
  String get debugLogSubtitle => 'Ошибки и технические события приложения';

  @override
  String get debugLogEmpty => 'Журнал пуст';

  @override
  String get debugLogCopied => 'Журнал скопирован';

  @override
  String get debugLogShare => 'Поделиться файлом';

  @override
  String get debugLogClear => 'Очистить журнал';

  @override
  String get debugLogClearConfirm => 'Удалить все строки журнала?';

  @override
  String get clear => 'Очистить';

  @override
  String get storageError => 'Не удалось сохранить запись';

  @override
  String get welcomeThemeHint =>
      'Язык и тему можно выбрать сейчас или позже в настройках.';

  @override
  String get ok => 'ОК';

  @override
  String get sourceCode => 'Исходный код на GitHub';

  @override
  String get close => 'Закрыть';

  @override
  String get language => 'Язык';

  @override
  String get languageSubtitle => 'Выберите язык интерфейса';

  @override
  String get russian => 'Русский';

  @override
  String get english => 'English';

  @override
  String get ukrainian => 'Українська';

  @override
  String get german => 'Deutsch';

  @override
  String get ui => 'Интерфейс';

  @override
  String get uiSubtitle => 'Настройка отображения элементов интерфейса';

  @override
  String get tabOrder => 'Порядок вкладок';

  @override
  String get tabOrderSubtitle => 'Изменить порядок или скрыть вкладки';

  @override
  String get hideTab => 'Скрыть вкладку';

  @override
  String get showTab => 'Показать вкладку';

  @override
  String get animations => 'Анимации';

  @override
  String get animationsSubtitle =>
      'Включить или выключить анимации в приложении';

  @override
  String get enableAnimations => 'Включить анимации';

  @override
  String get onLaunch => 'При запуске';

  @override
  String get keyboardOnLaunch => 'Открывать клавиатуру';

  @override
  String get addWidget => 'Добавить виджет на главный экран';

  @override
  String get addWidgetSubtitle =>
      'Поле «Введите заметку…»: нажатие открывает приложение сразу с клавиатурой';

  @override
  String get addWidgetManual =>
      'Добавьте виджет вручную: долгое нажатие на главном экране → Виджеты → Captain’s Journal';

  @override
  String get keyboardOnLaunchSubtitle =>
      'Сразу ставить курсор в поле новой записи, чтобы можно было писать';
}
