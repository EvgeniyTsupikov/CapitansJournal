import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uk.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('de'),
    Locale('en'),
    Locale('ru'),
    Locale('uk'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'CapitansJournal'**
  String get appTitle;

  /// No description provided for @hintText.
  ///
  /// In ru, this message translates to:
  /// **'Введите заметку...'**
  String get hintText;

  /// No description provided for @editNote.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать заметку'**
  String get editNote;

  /// No description provided for @enterNoteText.
  ///
  /// In ru, this message translates to:
  /// **'Введите текст заметки...'**
  String get enterNoteText;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @changeDate.
  ///
  /// In ru, this message translates to:
  /// **'Изменить дату'**
  String get changeDate;

  /// No description provided for @changeTime.
  ///
  /// In ru, this message translates to:
  /// **'Изменить время'**
  String get changeTime;

  /// No description provided for @selectDate.
  ///
  /// In ru, this message translates to:
  /// **'Выберите дату'**
  String get selectDate;

  /// No description provided for @selectTime.
  ///
  /// In ru, this message translates to:
  /// **'Выберите время'**
  String get selectTime;

  /// No description provided for @deleteNote.
  ///
  /// In ru, this message translates to:
  /// **'Удалить заметку?'**
  String get deleteNote;

  /// No description provided for @deleteConfirmation.
  ///
  /// In ru, this message translates to:
  /// **'Вы уверены, что хотите удалить эту заметку?'**
  String get deleteConfirmation;

  /// No description provided for @cannotUndo.
  ///
  /// In ru, this message translates to:
  /// **'Это действие нельзя отменить.'**
  String get cannotUndo;

  /// No description provided for @delete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get delete;

  /// No description provided for @noteDeleted.
  ///
  /// In ru, this message translates to:
  /// **'Заметка удалена'**
  String get noteDeleted;

  /// No description provided for @editText.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать текст'**
  String get editText;

  /// No description provided for @copy.
  ///
  /// In ru, this message translates to:
  /// **'Копировать'**
  String get copy;

  /// No description provided for @noteCopied.
  ///
  /// In ru, this message translates to:
  /// **'Запись скопирована'**
  String get noteCopied;

  /// No description provided for @dayInfo.
  ///
  /// In ru, this message translates to:
  /// **'Информация о дне'**
  String get dayInfo;

  /// No description provided for @notesCount.
  ///
  /// In ru, this message translates to:
  /// **'Записей'**
  String get notesCount;

  /// No description provided for @exportMenu.
  ///
  /// In ru, this message translates to:
  /// **'Импорт и экспорт'**
  String get exportMenu;

  /// No description provided for @exportMenuSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Obsidian, резервная копия, импорт текстом'**
  String get exportMenuSubtitle;

  /// No description provided for @exportMarkdown.
  ///
  /// In ru, this message translates to:
  /// **'Отправить ZIP'**
  String get exportMarkdown;

  /// No description provided for @exportMarkdownSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'То же самое — в мессенджер, на почту или на ПК'**
  String get exportMarkdownSubtitle;

  /// No description provided for @exportNoNotes.
  ///
  /// In ru, this message translates to:
  /// **'Нет записей для экспорта'**
  String get exportNoNotes;

  /// No description provided for @exportFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось выполнить экспорт'**
  String get exportFailed;

  /// No description provided for @exportNotesHeading.
  ///
  /// In ru, this message translates to:
  /// **'Записи'**
  String get exportNotesHeading;

  /// No description provided for @settings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settings;

  /// No description provided for @appearance.
  ///
  /// In ru, this message translates to:
  /// **'Внешний вид'**
  String get appearance;

  /// No description provided for @darkTheme.
  ///
  /// In ru, this message translates to:
  /// **'Темная тема'**
  String get darkTheme;

  /// No description provided for @darkThemeSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Переключить между светлой и темной темой'**
  String get darkThemeSubtitle;

  /// No description provided for @statistics.
  ///
  /// In ru, this message translates to:
  /// **'Статистика'**
  String get statistics;

  /// No description provided for @totalNotes.
  ///
  /// In ru, this message translates to:
  /// **'Всего заметок'**
  String get totalNotes;

  /// No description provided for @daysWithNotes.
  ///
  /// In ru, this message translates to:
  /// **'Дней с заметками'**
  String get daysWithNotes;

  /// No description provided for @data.
  ///
  /// In ru, this message translates to:
  /// **'Данные'**
  String get data;

  /// No description provided for @aboutApp.
  ///
  /// In ru, this message translates to:
  /// **'О приложении'**
  String get aboutApp;

  /// No description provided for @version.
  ///
  /// In ru, this message translates to:
  /// **'Версия'**
  String get version;

  /// No description provided for @aboutDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'О приложении'**
  String get aboutDialogTitle;

  /// No description provided for @aboutDialogContent.
  ///
  /// In ru, this message translates to:
  /// **'Приложение с открытым исходным кодом для ведения дневника и заметок.'**
  String get aboutDialogContent;

  /// No description provided for @welcomeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Привет!'**
  String get welcomeTitle;

  /// No description provided for @developers.
  ///
  /// In ru, this message translates to:
  /// **'Для разработчиков'**
  String get developers;

  /// No description provided for @developersSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Журнал отладки и служебные инструменты'**
  String get developersSubtitle;

  /// No description provided for @debugLog.
  ///
  /// In ru, this message translates to:
  /// **'Журнал отладки'**
  String get debugLog;

  /// No description provided for @debugLogSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Ошибки и технические события приложения'**
  String get debugLogSubtitle;

  /// No description provided for @debugLogEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Журнал пуст'**
  String get debugLogEmpty;

  /// No description provided for @debugLogCopied.
  ///
  /// In ru, this message translates to:
  /// **'Журнал скопирован'**
  String get debugLogCopied;

  /// No description provided for @debugLogShare.
  ///
  /// In ru, this message translates to:
  /// **'Поделиться файлом'**
  String get debugLogShare;

  /// No description provided for @debugLogClear.
  ///
  /// In ru, this message translates to:
  /// **'Очистить журнал'**
  String get debugLogClear;

  /// No description provided for @debugLogClearConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить все строки журнала?'**
  String get debugLogClearConfirm;

  /// No description provided for @clear.
  ///
  /// In ru, this message translates to:
  /// **'Очистить'**
  String get clear;

  /// No description provided for @storageError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить запись'**
  String get storageError;

  /// No description provided for @welcomeThemeHint.
  ///
  /// In ru, this message translates to:
  /// **'Язык и тему можно выбрать сейчас или позже в настройках.'**
  String get welcomeThemeHint;

  /// No description provided for @ok.
  ///
  /// In ru, this message translates to:
  /// **'ОК'**
  String get ok;

  /// No description provided for @sourceCode.
  ///
  /// In ru, this message translates to:
  /// **'Исходный код на GitHub'**
  String get sourceCode;

  /// No description provided for @close.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть'**
  String get close;

  /// No description provided for @language.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get language;

  /// No description provided for @languageSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Выберите язык интерфейса'**
  String get languageSubtitle;

  /// No description provided for @russian.
  ///
  /// In ru, this message translates to:
  /// **'Русский'**
  String get russian;

  /// No description provided for @english.
  ///
  /// In ru, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @ukrainian.
  ///
  /// In ru, this message translates to:
  /// **'Українська'**
  String get ukrainian;

  /// No description provided for @german.
  ///
  /// In ru, this message translates to:
  /// **'Deutsch'**
  String get german;

  /// No description provided for @ui.
  ///
  /// In ru, this message translates to:
  /// **'Интерфейс'**
  String get ui;

  /// No description provided for @uiSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Настройка отображения элементов интерфейса'**
  String get uiSubtitle;

  /// No description provided for @tabOrder.
  ///
  /// In ru, this message translates to:
  /// **'Порядок вкладок'**
  String get tabOrder;

  /// No description provided for @tabOrderSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Изменить порядок или скрыть вкладки'**
  String get tabOrderSubtitle;

  /// No description provided for @hideTab.
  ///
  /// In ru, this message translates to:
  /// **'Скрыть вкладку'**
  String get hideTab;

  /// No description provided for @showTab.
  ///
  /// In ru, this message translates to:
  /// **'Показать вкладку'**
  String get showTab;

  /// No description provided for @animations.
  ///
  /// In ru, this message translates to:
  /// **'Анимации'**
  String get animations;

  /// No description provided for @animationsSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Включить или выключить анимации в приложении'**
  String get animationsSubtitle;

  /// No description provided for @enableAnimations.
  ///
  /// In ru, this message translates to:
  /// **'Включить анимации'**
  String get enableAnimations;

  /// No description provided for @onLaunch.
  ///
  /// In ru, this message translates to:
  /// **'При запуске'**
  String get onLaunch;

  /// No description provided for @keyboardOnLaunch.
  ///
  /// In ru, this message translates to:
  /// **'Открывать клавиатуру'**
  String get keyboardOnLaunch;

  /// No description provided for @addWidget.
  ///
  /// In ru, this message translates to:
  /// **'Добавить виджет на главный экран'**
  String get addWidget;

  /// No description provided for @addWidgetSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Поле «Введите заметку…»: нажатие открывает приложение сразу с клавиатурой'**
  String get addWidgetSubtitle;

  /// No description provided for @addWidgetManual.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте виджет вручную: долгое нажатие на главном экране → Виджеты → CapitansJournal'**
  String get addWidgetManual;

  /// No description provided for @keyboardOnLaunchSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Сразу ставить курсор в поле новой записи, чтобы можно было писать'**
  String get keyboardOnLaunchSubtitle;

  /// No description provided for @rememberPosition.
  ///
  /// In ru, this message translates to:
  /// **'Запоминать вкладку и положение'**
  String get rememberPosition;

  /// No description provided for @rememberPositionSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Открывать вкладку, месяц календаря и место в списке, где вы остановились'**
  String get rememberPositionSubtitle;

  /// No description provided for @add.
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать'**
  String get edit;

  /// No description provided for @untitled.
  ///
  /// In ru, this message translates to:
  /// **'Без названия'**
  String get untitled;

  /// No description provided for @tabNotes.
  ///
  /// In ru, this message translates to:
  /// **'Заметки'**
  String get tabNotes;

  /// No description provided for @tabCalendar.
  ///
  /// In ru, this message translates to:
  /// **'Календарь'**
  String get tabCalendar;

  /// No description provided for @tabQuests.
  ///
  /// In ru, this message translates to:
  /// **'Квесты'**
  String get tabQuests;

  /// Название вкладки «Архив»
  ///
  /// In ru, this message translates to:
  /// **'Архив'**
  String get tabArchive;

  /// No description provided for @menuCommands.
  ///
  /// In ru, this message translates to:
  /// **'Команды'**
  String get menuCommands;

  /// No description provided for @menuHistory.
  ///
  /// In ru, this message translates to:
  /// **'История'**
  String get menuHistory;

  /// No description provided for @menuTrash.
  ///
  /// In ru, this message translates to:
  /// **'Корзина'**
  String get menuTrash;

  /// No description provided for @noTabsAvailable.
  ///
  /// In ru, this message translates to:
  /// **'Нет доступных вкладок'**
  String get noTabsAvailable;

  /// No description provided for @saveChanges.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить изменения'**
  String get saveChanges;

  /// No description provided for @tabVisible.
  ///
  /// In ru, this message translates to:
  /// **'Видима'**
  String get tabVisible;

  /// No description provided for @tabHidden.
  ///
  /// In ru, this message translates to:
  /// **'Скрыта'**
  String get tabHidden;

  /// No description provided for @currentTabDisplay.
  ///
  /// In ru, this message translates to:
  /// **'Текущее отображение вкладок'**
  String get currentTabDisplay;

  /// No description provided for @noVisibleTabs.
  ///
  /// In ru, this message translates to:
  /// **'Нет видимых вкладок'**
  String get noVisibleTabs;

  /// No description provided for @defaultTab.
  ///
  /// In ru, this message translates to:
  /// **'Вкладка по умолчанию'**
  String get defaultTab;

  /// No description provided for @trashEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Корзина пуста'**
  String get trashEmpty;

  /// No description provided for @clearTrashTitle.
  ///
  /// In ru, this message translates to:
  /// **'Очистить корзину?'**
  String get clearTrashTitle;

  /// No description provided for @clearTrashMessage.
  ///
  /// In ru, this message translates to:
  /// **'Все заметки будут удалены навсегда. Это действие нельзя отменить.'**
  String get clearTrashMessage;

  /// No description provided for @trashCleared.
  ///
  /// In ru, this message translates to:
  /// **'Корзина очищена'**
  String get trashCleared;

  /// No description provided for @clearAll.
  ///
  /// In ru, this message translates to:
  /// **'Очистить всё'**
  String get clearAll;

  /// No description provided for @trashCreatedAt.
  ///
  /// In ru, this message translates to:
  /// **'Создано: {date}'**
  String trashCreatedAt(String date);

  /// No description provided for @trashDeletedAt.
  ///
  /// In ru, this message translates to:
  /// **'Удалено: {date}'**
  String trashDeletedAt(String date);

  /// No description provided for @trashDeletedIn.
  ///
  /// In ru, this message translates to:
  /// **'Будет удалено через: {days, plural, one{{days} день} few{{days} дня} other{{days} дней}}'**
  String trashDeletedIn(int days);

  /// No description provided for @trashDeletedSoon.
  ///
  /// In ru, this message translates to:
  /// **'Будет удалено в ближайшее время'**
  String get trashDeletedSoon;

  /// No description provided for @noteRestored.
  ///
  /// In ru, this message translates to:
  /// **'Заметка восстановлена'**
  String get noteRestored;

  /// No description provided for @restore.
  ///
  /// In ru, this message translates to:
  /// **'Восстановить'**
  String get restore;

  /// No description provided for @deleteForeverTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить навсегда?'**
  String get deleteForeverTitle;

  /// No description provided for @deleteForeverMessage.
  ///
  /// In ru, this message translates to:
  /// **'Эта заметка будет удалена навсегда и не может быть восстановлена.'**
  String get deleteForeverMessage;

  /// No description provided for @notePermanentlyDeleted.
  ///
  /// In ru, this message translates to:
  /// **'Заметка удалена навсегда'**
  String get notePermanentlyDeleted;

  /// No description provided for @deleteForever.
  ///
  /// In ru, this message translates to:
  /// **'Удалить навсегда'**
  String get deleteForever;

  /// No description provided for @actionLogsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Логи действий'**
  String get actionLogsTitle;

  /// No description provided for @noLogsYet.
  ///
  /// In ru, this message translates to:
  /// **'Логов пока нет'**
  String get noLogsYet;

  /// No description provided for @actionCreate.
  ///
  /// In ru, this message translates to:
  /// **'Создание'**
  String get actionCreate;

  /// No description provided for @actionEdit.
  ///
  /// In ru, this message translates to:
  /// **'Редактирование'**
  String get actionEdit;

  /// No description provided for @actionDelete.
  ///
  /// In ru, this message translates to:
  /// **'Удаление'**
  String get actionDelete;

  /// No description provided for @actionRestore.
  ///
  /// In ru, this message translates to:
  /// **'Восстановление'**
  String get actionRestore;

  /// No description provided for @actionChangeDate.
  ///
  /// In ru, this message translates to:
  /// **'Изменение даты'**
  String get actionChangeDate;

  /// No description provided for @actionChangeTime.
  ///
  /// In ru, this message translates to:
  /// **'Изменение времени'**
  String get actionChangeTime;

  /// No description provided for @actionComplete.
  ///
  /// In ru, this message translates to:
  /// **'Выполнено'**
  String get actionComplete;

  /// No description provided for @actionUncomplete.
  ///
  /// In ru, this message translates to:
  /// **'Отметка снята'**
  String get actionUncomplete;

  /// No description provided for @logKindQuest.
  ///
  /// In ru, this message translates to:
  /// **'Квест'**
  String get logKindQuest;

  /// No description provided for @logKindTask.
  ///
  /// In ru, this message translates to:
  /// **'Задача'**
  String get logKindTask;

  /// No description provided for @logKindRoutine.
  ///
  /// In ru, this message translates to:
  /// **'Рутина'**
  String get logKindRoutine;

  /// No description provided for @commandsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Команды пока не добавлены'**
  String get commandsEmpty;

  /// No description provided for @commandValues.
  ///
  /// In ru, this message translates to:
  /// **'Значения:'**
  String get commandValues;

  /// No description provided for @addCommand.
  ///
  /// In ru, this message translates to:
  /// **'Добавить команду'**
  String get addCommand;

  /// No description provided for @editCommand.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать команду'**
  String get editCommand;

  /// No description provided for @commandNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Имя команды (без #)'**
  String get commandNameLabel;

  /// No description provided for @nameCannotBeEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Имя не может быть пустым'**
  String get nameCannotBeEmpty;

  /// No description provided for @addCountry.
  ///
  /// In ru, this message translates to:
  /// **'Добавить страну'**
  String get addCountry;

  /// No description provided for @addCity.
  ///
  /// In ru, this message translates to:
  /// **'Добавить город'**
  String get addCity;

  /// No description provided for @addLocation.
  ///
  /// In ru, this message translates to:
  /// **'Добавить локацию'**
  String get addLocation;

  /// No description provided for @enterName.
  ///
  /// In ru, this message translates to:
  /// **'Введите название'**
  String get enterName;

  /// No description provided for @calendarDate.
  ///
  /// In ru, this message translates to:
  /// **'Дата'**
  String get calendarDate;

  /// No description provided for @calendarLocation.
  ///
  /// In ru, this message translates to:
  /// **'Локация'**
  String get calendarLocation;

  /// No description provided for @calendarDailyLog.
  ///
  /// In ru, this message translates to:
  /// **'КЖ лог'**
  String get calendarDailyLog;

  /// No description provided for @calendarNoLocation.
  ///
  /// In ru, this message translates to:
  /// **'Нет локации'**
  String get calendarNoLocation;

  /// No description provided for @calendarNoNotes.
  ///
  /// In ru, this message translates to:
  /// **'Нет записей'**
  String get calendarNoNotes;

  /// Заголовок выбора вида календаря в меню «⋮»
  ///
  /// In ru, this message translates to:
  /// **'Вид календаря'**
  String get calendarView;

  /// No description provided for @calendarViewList.
  ///
  /// In ru, this message translates to:
  /// **'Список'**
  String get calendarViewList;

  /// No description provided for @calendarViewGrid.
  ///
  /// In ru, this message translates to:
  /// **'Сетка'**
  String get calendarViewGrid;

  /// No description provided for @showAll.
  ///
  /// In ru, this message translates to:
  /// **'Показать все'**
  String get showAll;

  /// No description provided for @collapse.
  ///
  /// In ru, this message translates to:
  /// **'Свернуть'**
  String get collapse;

  /// No description provided for @copiedToClipboard.
  ///
  /// In ru, this message translates to:
  /// **'Скопировано в буфер обмена'**
  String get copiedToClipboard;

  /// No description provided for @selectLocation.
  ///
  /// In ru, this message translates to:
  /// **'Выберите локацию'**
  String get selectLocation;

  /// No description provided for @countryLabel.
  ///
  /// In ru, this message translates to:
  /// **'Страна:'**
  String get countryLabel;

  /// No description provided for @cityLabel.
  ///
  /// In ru, this message translates to:
  /// **'Город:'**
  String get cityLabel;

  /// No description provided for @locationLabel.
  ///
  /// In ru, this message translates to:
  /// **'Локация:'**
  String get locationLabel;

  /// No description provided for @customLocation.
  ///
  /// In ru, this message translates to:
  /// **'Произвольная локация'**
  String get customLocation;

  /// No description provided for @enterLocation.
  ///
  /// In ru, this message translates to:
  /// **'Введите локацию'**
  String get enterLocation;

  /// No description provided for @monthName.
  ///
  /// In ru, this message translates to:
  /// **'{month, select, 1{Январь} 2{Февраль} 3{Март} 4{Апрель} 5{Май} 6{Июнь} 7{Июль} 8{Август} 9{Сентябрь} 10{Октябрь} 11{Ноябрь} 12{Декабрь} other{{month}}}'**
  String monthName(String month);

  /// No description provided for @newFolder.
  ///
  /// In ru, this message translates to:
  /// **'Новая папка'**
  String get newFolder;

  /// No description provided for @folderName.
  ///
  /// In ru, this message translates to:
  /// **'Название папки'**
  String get folderName;

  /// No description provided for @editFolder.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать папку'**
  String get editFolder;

  /// No description provided for @deleteFolderTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить папку?'**
  String get deleteFolderTitle;

  /// No description provided for @deleteFolderMessage.
  ///
  /// In ru, this message translates to:
  /// **'Все квесты в этой папке также будут удалены. Это действие нельзя отменить.'**
  String get deleteFolderMessage;

  /// No description provided for @noFoldersYet.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет папок'**
  String get noFoldersYet;

  /// No description provided for @questCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} квест} few{{count} квеста} other{{count} квестов}}'**
  String questCount(int count);

  /// No description provided for @addFolder.
  ///
  /// In ru, this message translates to:
  /// **'Добавить папку'**
  String get addFolder;

  /// No description provided for @deleteQuestTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить квест?'**
  String get deleteQuestTitle;

  /// No description provided for @priorityHigh.
  ///
  /// In ru, this message translates to:
  /// **'Высокий'**
  String get priorityHigh;

  /// No description provided for @priorityMedium.
  ///
  /// In ru, this message translates to:
  /// **'Средний'**
  String get priorityMedium;

  /// No description provided for @priorityLow.
  ///
  /// In ru, this message translates to:
  /// **'Низкий'**
  String get priorityLow;

  /// No description provided for @noQuestsYet.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет квестов'**
  String get noQuestsYet;

  /// No description provided for @addQuest.
  ///
  /// In ru, this message translates to:
  /// **'Добавить квест'**
  String get addQuest;

  /// No description provided for @addChecklistItem.
  ///
  /// In ru, this message translates to:
  /// **'Добавить элемент'**
  String get addChecklistItem;

  /// No description provided for @addItem.
  ///
  /// In ru, this message translates to:
  /// **'Добавить элемент'**
  String get addItem;

  /// No description provided for @itemText.
  ///
  /// In ru, this message translates to:
  /// **'Текст элемента'**
  String get itemText;

  /// No description provided for @editChecklistItem.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать элемент'**
  String get editChecklistItem;

  /// No description provided for @editQuest.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать квест'**
  String get editQuest;

  /// No description provided for @questTitle.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get questTitle;

  /// No description provided for @priority.
  ///
  /// In ru, this message translates to:
  /// **'Приоритет'**
  String get priority;

  /// No description provided for @questNotes.
  ///
  /// In ru, this message translates to:
  /// **'Заметки'**
  String get questNotes;

  /// No description provided for @enterNotes.
  ///
  /// In ru, this message translates to:
  /// **'Введите заметки...'**
  String get enterNotes;

  /// No description provided for @checklist.
  ///
  /// In ru, this message translates to:
  /// **'Чеклист'**
  String get checklist;

  /// No description provided for @noChecklistItems.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет элементов'**
  String get noChecklistItems;

  /// No description provided for @questDone.
  ///
  /// In ru, this message translates to:
  /// **'Выполнено'**
  String get questDone;

  /// No description provided for @questsDone.
  ///
  /// In ru, this message translates to:
  /// **'выполнено: {count}'**
  String questsDone(int count);

  /// No description provided for @unsavedChangesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить изменения?'**
  String get unsavedChangesTitle;

  /// No description provided for @unsavedChangesMessage.
  ///
  /// In ru, this message translates to:
  /// **'В квесте есть несохранённые изменения.'**
  String get unsavedChangesMessage;

  /// No description provided for @discard.
  ///
  /// In ru, this message translates to:
  /// **'Не сохранять'**
  String get discard;

  /// Раздел вкладки «Архив» со всеми записями
  ///
  /// In ru, this message translates to:
  /// **'Записи'**
  String get archiveNotes;

  /// Раздел вкладки «Архив» со всеми квестами: выполненными и активными
  ///
  /// In ru, this message translates to:
  /// **'Квесты'**
  String get archiveQuests;

  /// No description provided for @archiveSearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по записям'**
  String get archiveSearchHint;

  /// No description provided for @archiveEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Записей пока нет'**
  String get archiveEmpty;

  /// No description provided for @archiveNothingFound.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get archiveNothingFound;

  /// No description provided for @archiveNoCompletedQuests.
  ///
  /// In ru, this message translates to:
  /// **'Выполненных квестов пока нет'**
  String get archiveNoCompletedQuests;

  /// Число записей (в архиве: у года, месяца и дня)
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} запись} few{{count} записи} other{{count} записей}}'**
  String noteCount(int count);

  /// No description provided for @tabPlaces.
  ///
  /// In ru, this message translates to:
  /// **'Локации'**
  String get tabPlaces;

  /// No description provided for @placesLoading.
  ///
  /// In ru, this message translates to:
  /// **'Загружаю словарь городов…'**
  String get placesLoading;

  /// No description provided for @placesEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Новых предположений нет.\n\nПишите, где вы, например: «Прибыл в Мюнхен», «Выехал из Берлина» — город появится здесь, и его можно будет записать в локацию дня.'**
  String get placesEmpty;

  /// No description provided for @placesHint.
  ///
  /// In ru, this message translates to:
  /// **'Похоже, вы были здесь. Записать в локацию дня?'**
  String get placesHint;

  /// No description provided for @placesCurrent.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас: {location}'**
  String placesCurrent(String location);

  /// No description provided for @placesAccept.
  ///
  /// In ru, this message translates to:
  /// **'Записать'**
  String get placesAccept;

  /// No description provided for @placesEdit.
  ///
  /// In ru, this message translates to:
  /// **'Изменить'**
  String get placesEdit;

  /// No description provided for @placesDismiss.
  ///
  /// In ru, this message translates to:
  /// **'Скрыть'**
  String get placesDismiss;

  /// No description provided for @placesEditTitle.
  ///
  /// In ru, this message translates to:
  /// **'Локация дня'**
  String get placesEditTitle;

  /// No description provided for @placesSaved.
  ///
  /// In ru, this message translates to:
  /// **'Локация записана'**
  String get placesSaved;

  /// No description provided for @placesSettings.
  ///
  /// In ru, this message translates to:
  /// **'Локации'**
  String get placesSettings;

  /// No description provided for @routeFormat.
  ///
  /// In ru, this message translates to:
  /// **'Формат поездки'**
  String get routeFormat;

  /// No description provided for @routeFormatSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Как записывать в локацию дня несколько городов'**
  String get routeFormatSubtitle;

  /// No description provided for @routeFormatByCountry.
  ///
  /// In ru, this message translates to:
  /// **'Германия: Мюнхен → Хоф; Чехия: Прага'**
  String get routeFormatByCountry;

  /// No description provided for @routeFormatWithCountry.
  ///
  /// In ru, this message translates to:
  /// **'Мюнхен (Германия) → Прага (Чехия)'**
  String get routeFormatWithCountry;

  /// No description provided for @routeFormatCitiesOnly.
  ///
  /// In ru, this message translates to:
  /// **'Мюнхен → Хоф → Прага'**
  String get routeFormatCitiesOnly;

  /// No description provided for @placesDataCredit.
  ///
  /// In ru, this message translates to:
  /// **'Города: GeoNames (CC BY 4.0)'**
  String get placesDataCredit;

  /// No description provided for @factByUser.
  ///
  /// In ru, this message translates to:
  /// **'Указано вами'**
  String get factByUser;

  /// No description provided for @factByUserInNote.
  ///
  /// In ru, this message translates to:
  /// **'Указано вами в записи'**
  String get factByUserInNote;

  /// No description provided for @factByRules.
  ///
  /// In ru, this message translates to:
  /// **'Предположено правилами {version}'**
  String factByRules(String version);

  /// No description provided for @factByAi.
  ///
  /// In ru, this message translates to:
  /// **'Предположено ИИ: {model}'**
  String factByAi(String model);

  /// No description provided for @factConfidence.
  ///
  /// In ru, this message translates to:
  /// **'Уверенность: {percent}%'**
  String factConfidence(int percent);

  /// No description provided for @factEvidence.
  ///
  /// In ru, this message translates to:
  /// **'По записям:'**
  String get factEvidence;

  /// No description provided for @factConfirmed.
  ///
  /// In ru, this message translates to:
  /// **'✓ Подтверждено вами {date}'**
  String factConfirmed(String date);

  /// No description provided for @factEdited.
  ///
  /// In ru, this message translates to:
  /// **'✎ Исправлено вами {date}'**
  String factEdited(String date);

  /// No description provided for @factNoteDeleted.
  ///
  /// In ru, this message translates to:
  /// **'запись удалена'**
  String get factNoteDeleted;

  /// No description provided for @importText.
  ///
  /// In ru, this message translates to:
  /// **'Импорт текстом'**
  String get importText;

  /// No description provided for @importTextSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Текст за месяц из старой версии → записи по дням'**
  String get importTextSubtitle;

  /// No description provided for @importTextHint.
  ///
  /// In ru, this message translates to:
  /// **'Вставьте текст из старой версии приложения. Строка с датой начинает день, у каждой записи в начале время. Строки без времени — продолжение записи. Записи, которые уже есть (та же дата, время и текст), пропускаются — импорт можно повторять.'**
  String get importTextHint;

  /// No description provided for @importTextExample.
  ///
  /// In ru, this message translates to:
  /// **'Пример'**
  String get importTextExample;

  /// No description provided for @importTextFieldHint.
  ///
  /// In ru, this message translates to:
  /// **'Вставьте текст сюда'**
  String get importTextFieldHint;

  /// No description provided for @importTextPaste.
  ///
  /// In ru, this message translates to:
  /// **'Вставить'**
  String get importTextPaste;

  /// No description provided for @importTextClear.
  ///
  /// In ru, this message translates to:
  /// **'Очистить'**
  String get importTextClear;

  /// No description provided for @importTextCheck.
  ///
  /// In ru, this message translates to:
  /// **'Разобрать'**
  String get importTextCheck;

  /// No description provided for @importTextSummary.
  ///
  /// In ru, this message translates to:
  /// **'Дней: {days} · записей: {notes}'**
  String importTextSummary(int days, int notes);

  /// No description provided for @importTextPeriod.
  ///
  /// In ru, this message translates to:
  /// **'Период: {from} — {to}'**
  String importTextPeriod(String from, String to);

  /// No description provided for @importTextNew.
  ///
  /// In ru, this message translates to:
  /// **'Новых: {count}'**
  String importTextNew(int count);

  /// No description provided for @importTextDuplicates.
  ///
  /// In ru, this message translates to:
  /// **'Уже есть, пропустим: {count}'**
  String importTextDuplicates(int count);

  /// No description provided for @importTextWarnings.
  ///
  /// In ru, this message translates to:
  /// **'Не разобрано строк: {count}'**
  String importTextWarnings(int count);

  /// No description provided for @importTextIssueBeforeFirstDate.
  ///
  /// In ru, this message translates to:
  /// **'Строка {line}: текст без даты или времени — пропущен'**
  String importTextIssueBeforeFirstDate(int line);

  /// No description provided for @importTextIssueBadDate.
  ///
  /// In ru, this message translates to:
  /// **'Строка {line}: такой даты нет'**
  String importTextIssueBadDate(int line);

  /// No description provided for @importTextIssueBadTime.
  ///
  /// In ru, this message translates to:
  /// **'Строка {line}: неверное время — строка оставлена в предыдущей записи'**
  String importTextIssueBadTime(int line);

  /// No description provided for @importTextIssueEmptyNote.
  ///
  /// In ru, this message translates to:
  /// **'Строка {line}: запись без текста — пропущена'**
  String importTextIssueEmptyNote(int line);

  /// No description provided for @importTextIssueNoDate.
  ///
  /// In ru, this message translates to:
  /// **'Строка {line}: запись без верной даты дня — пропущена'**
  String importTextIssueNoDate(int line);

  /// No description provided for @importTextRun.
  ///
  /// In ru, this message translates to:
  /// **'Импортировать ({count})'**
  String importTextRun(int count);

  /// No description provided for @importTextNothingNew.
  ///
  /// In ru, this message translates to:
  /// **'Новых записей нет — всё уже есть в приложении'**
  String get importTextNothingNew;

  /// No description provided for @importTextNoNotes.
  ///
  /// In ru, this message translates to:
  /// **'Записей не найдено. Сверьте формат с примером.'**
  String get importTextNoNotes;

  /// No description provided for @importTextDone.
  ///
  /// In ru, this message translates to:
  /// **'Импорт завершён'**
  String get importTextDone;

  /// No description provided for @importTextAdded.
  ///
  /// In ru, this message translates to:
  /// **'Добавлено записей: {count}'**
  String importTextAdded(int count);

  /// No description provided for @importTextFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить: {count}'**
  String importTextFailed(int count);

  /// No description provided for @importTextLogged.
  ///
  /// In ru, this message translates to:
  /// **'Отчёт сохранён в системный журнал: Настройки → Для разработчиков.'**
  String get importTextLogged;

  /// No description provided for @systemLog.
  ///
  /// In ru, this message translates to:
  /// **'Системный журнал'**
  String get systemLog;

  /// No description provided for @systemLogSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Отчёты об импорте и других операциях'**
  String get systemLogSubtitle;

  /// No description provided for @systemLogEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пока пусто'**
  String get systemLogEmpty;

  /// No description provided for @showVersionInTitle.
  ///
  /// In ru, this message translates to:
  /// **'Версия рядом с названием'**
  String get showVersionInTitle;

  /// No description provided for @showVersionInTitleSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Показывать номер версии справа от названия приложения'**
  String get showVersionInTitleSubtitle;

  /// No description provided for @importExportSectionExport.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт'**
  String get importExportSectionExport;

  /// No description provided for @importExportSectionImport.
  ///
  /// In ru, this message translates to:
  /// **'Импорт'**
  String get importExportSectionImport;

  /// No description provided for @exportSaveToDevice.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить ZIP на устройстве'**
  String get exportSaveToDevice;

  /// No description provided for @exportSaveToDeviceSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Markdown для Obsidian и полная копия — в выбранную папку, без отправки'**
  String get exportSaveToDeviceSubtitle;

  /// No description provided for @exportSaved.
  ///
  /// In ru, this message translates to:
  /// **'Сохранено: {name}'**
  String exportSaved(String name);

  /// No description provided for @monthCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} месяц} few{{count} месяца} other{{count} месяцев}}'**
  String monthCount(int count);

  /// No description provided for @dayCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} день} few{{count} дня} other{{count} дней}}'**
  String dayCount(int count);

  /// No description provided for @archiveCounters.
  ///
  /// In ru, this message translates to:
  /// **'Счётчики в архиве'**
  String get archiveCounters;

  /// No description provided for @archiveCountersSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Что показывать у года и месяца и в каком порядке'**
  String get archiveCountersSubtitle;

  /// No description provided for @archiveCountersHint.
  ///
  /// In ru, this message translates to:
  /// **'Перетащите, чтобы изменить порядок. У месяца счётчика месяцев нет.'**
  String get archiveCountersHint;

  /// No description provided for @archiveCounterMonths.
  ///
  /// In ru, this message translates to:
  /// **'Месяцы'**
  String get archiveCounterMonths;

  /// No description provided for @archiveCounterDays.
  ///
  /// In ru, this message translates to:
  /// **'Дни'**
  String get archiveCounterDays;

  /// No description provided for @archiveCounterNotes.
  ///
  /// In ru, this message translates to:
  /// **'Записи'**
  String get archiveCounterNotes;

  /// No description provided for @archiveCountersNone.
  ///
  /// In ru, this message translates to:
  /// **'Ничего'**
  String get archiveCountersNone;

  /// No description provided for @exportLayout.
  ///
  /// In ru, this message translates to:
  /// **'Структура папок'**
  String get exportLayout;

  /// No description provided for @exportLayoutFlat.
  ///
  /// In ru, this message translates to:
  /// **'Одна папка: CapitansJournal/ГГГГ-ММ-ДД.md'**
  String get exportLayoutFlat;

  /// No description provided for @exportLayoutByYearMonth.
  ///
  /// In ru, this message translates to:
  /// **'По годам и месяцам: ГГГГ/ГГГГ.ММ/ДД.md'**
  String get exportLayoutByYearMonth;

  /// No description provided for @exportLayoutByYearMonthHint.
  ///
  /// In ru, this message translates to:
  /// **'Файл дня начинается с даты дд.мм.гг, дальше записи «ЧЧ:ММ: текст»'**
  String get exportLayoutByYearMonthHint;

  /// No description provided for @exportPeriod.
  ///
  /// In ru, this message translates to:
  /// **'Период'**
  String get exportPeriod;

  /// No description provided for @exportPeriodAll.
  ///
  /// In ru, this message translates to:
  /// **'Все записи'**
  String get exportPeriodAll;

  /// No description provided for @exportPeriodDay.
  ///
  /// In ru, this message translates to:
  /// **'День'**
  String get exportPeriodDay;

  /// No description provided for @exportPeriodMonth.
  ///
  /// In ru, this message translates to:
  /// **'Месяц'**
  String get exportPeriodMonth;

  /// No description provided for @exportPeriodYear.
  ///
  /// In ru, this message translates to:
  /// **'Год'**
  String get exportPeriodYear;

  /// No description provided for @exportPeriodRange.
  ///
  /// In ru, this message translates to:
  /// **'Промежуток дат'**
  String get exportPeriodRange;

  /// No description provided for @exportPeriodPartialHint.
  ///
  /// In ru, this message translates to:
  /// **'Только записи за период, без полной копии'**
  String get exportPeriodPartialHint;

  /// No description provided for @exportNoNotesInPeriod.
  ///
  /// In ru, this message translates to:
  /// **'Нет записей за выбранный период'**
  String get exportNoNotesInPeriod;

  /// No description provided for @exportText.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт текстом'**
  String get exportText;

  /// No description provided for @exportTextSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Посмотреть и скопировать — в формате «Импорта текстом»'**
  String get exportTextSubtitle;

  /// No description provided for @exportTextCopy.
  ///
  /// In ru, this message translates to:
  /// **'Копировать'**
  String get exportTextCopy;

  /// No description provided for @exportTextCopied.
  ///
  /// In ru, this message translates to:
  /// **'Текст скопирован'**
  String get exportTextCopied;

  /// No description provided for @importZip.
  ///
  /// In ru, this message translates to:
  /// **'Импорт из ZIP'**
  String get importZip;

  /// No description provided for @importZipSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Архив экспорта: файлы дней в любой структуре папок'**
  String get importZipSubtitle;

  /// No description provided for @importZipBad.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось прочитать архив'**
  String get importZipBad;

  /// No description provided for @importZipFiles.
  ///
  /// In ru, this message translates to:
  /// **'Файлов с записями: {read} · других файлов пропущено: {skipped}'**
  String importZipFiles(int read, int skipped);

  /// No description provided for @importTextIssueUnrecognized.
  ///
  /// In ru, this message translates to:
  /// **'Строка {line}: не распознана — пропущена'**
  String importTextIssueUnrecognized(int line);

  /// No description provided for @restoreBackup.
  ///
  /// In ru, this message translates to:
  /// **'Восстановить из копии'**
  String get restoreBackup;

  /// No description provided for @restoreBackupSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Полная копия из ZIP экспорта: записи, корзина, квесты, шаблоны, команды, история, локации'**
  String get restoreBackupSubtitle;

  /// No description provided for @restoreBackupHint.
  ///
  /// In ru, this message translates to:
  /// **'Из копии добавляется то, чего нет в приложении. Ничего не удаляется и не заменяется, а то, что уже есть, пропускается — восстановление можно повторять.'**
  String get restoreBackupHint;

  /// No description provided for @restoreNoBackup.
  ///
  /// In ru, this message translates to:
  /// **'В архиве нет полной копии. Она есть в ZIP, сохранённом с периодом «Все записи».'**
  String get restoreNoBackup;

  /// No description provided for @restoreBadBackup.
  ///
  /// In ru, this message translates to:
  /// **'Полная копия в архиве повреждена'**
  String get restoreBadBackup;

  /// No description provided for @restoreSectionNotes.
  ///
  /// In ru, this message translates to:
  /// **'Записи'**
  String get restoreSectionNotes;

  /// No description provided for @restoreSectionTrash.
  ///
  /// In ru, this message translates to:
  /// **'Корзина'**
  String get restoreSectionTrash;

  /// No description provided for @restoreSectionQuestFolders.
  ///
  /// In ru, this message translates to:
  /// **'Папки квестов'**
  String get restoreSectionQuestFolders;

  /// No description provided for @restoreSectionQuests.
  ///
  /// In ru, this message translates to:
  /// **'Квесты'**
  String get restoreSectionQuests;

  /// No description provided for @restoreSectionTemplates.
  ///
  /// In ru, this message translates to:
  /// **'Шаблоны'**
  String get restoreSectionTemplates;

  /// No description provided for @restoreSectionCommands.
  ///
  /// In ru, this message translates to:
  /// **'Команды'**
  String get restoreSectionCommands;

  /// No description provided for @restoreSectionHistory.
  ///
  /// In ru, this message translates to:
  /// **'История действий'**
  String get restoreSectionHistory;

  /// No description provided for @restoreSectionFacts.
  ///
  /// In ru, this message translates to:
  /// **'Локации дней'**
  String get restoreSectionFacts;

  /// No description provided for @restoreSectionSettings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get restoreSectionSettings;

  /// No description provided for @restoreSettings.
  ///
  /// In ru, this message translates to:
  /// **'Также настройки'**
  String get restoreSettings;

  /// No description provided for @restoreSettingsHint.
  ///
  /// In ru, this message translates to:
  /// **'Тема, язык, вкладки и другие — заменят текущие. Полностью применятся после перезапуска приложения.'**
  String get restoreSettingsHint;

  /// No description provided for @restoreRun.
  ///
  /// In ru, this message translates to:
  /// **'Восстановить'**
  String get restoreRun;

  /// No description provided for @restoreNothing.
  ///
  /// In ru, this message translates to:
  /// **'Всё из копии уже есть в приложении'**
  String get restoreNothing;

  /// No description provided for @restoreDone.
  ///
  /// In ru, this message translates to:
  /// **'Восстановление завершено'**
  String get restoreDone;

  /// No description provided for @restoreRestart.
  ///
  /// In ru, this message translates to:
  /// **'Перезапустите приложение, чтобы настройки применились полностью.'**
  String get restoreRestart;

  /// No description provided for @restoreFromArchive.
  ///
  /// In ru, this message translates to:
  /// **'Восстановить из полной копии'**
  String get restoreFromArchive;

  /// No description provided for @restoreArchiveHasBackup.
  ///
  /// In ru, this message translates to:
  /// **'В архиве есть полная копия: она вернёт не только записи, но и корзину, квесты, шаблоны, команды, историю и локации.'**
  String get restoreArchiveHasBackup;

  /// No description provided for @restoreFrom.
  ///
  /// In ru, this message translates to:
  /// **'Копия от {date}'**
  String restoreFrom(String date);

  /// No description provided for @restoreCounts.
  ///
  /// In ru, this message translates to:
  /// **'в копии {all} · новых {added}'**
  String restoreCounts(int all, int added);

  /// No description provided for @security.
  ///
  /// In ru, this message translates to:
  /// **'Безопасность'**
  String get security;

  /// No description provided for @securitySubtitle.
  ///
  /// In ru, this message translates to:
  /// **'ПИН-код на вход, скрытие в недавних'**
  String get securitySubtitle;

  /// No description provided for @appLock.
  ///
  /// In ru, this message translates to:
  /// **'Вход по ПИН-коду'**
  String get appLock;

  /// No description provided for @appLockSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Приложение открывается только после ввода ПИН-кода'**
  String get appLockSubtitle;

  /// No description provided for @appLockNote.
  ///
  /// In ru, this message translates to:
  /// **'ПИН-код защищает от тех, кто возьмёт телефон в руки. Сами записи пока хранятся без шифрования — оно будет следующим шагом. С виджета можно добавить запись и без ПИН-кода: остальные записи при этом не видны. Автокопия Android в Google Drive отключена — переносите данные экспортом в ZIP.'**
  String get appLockNote;

  /// No description provided for @pinEnter.
  ///
  /// In ru, this message translates to:
  /// **'Введите ПИН-код'**
  String get pinEnter;

  /// No description provided for @pinEnterCurrent.
  ///
  /// In ru, this message translates to:
  /// **'Введите текущий ПИН-код'**
  String get pinEnterCurrent;

  /// No description provided for @pinCreate.
  ///
  /// In ru, this message translates to:
  /// **'Придумайте ПИН-код'**
  String get pinCreate;

  /// No description provided for @pinCreateHint.
  ///
  /// In ru, this message translates to:
  /// **'От 4 до 6 цифр, затем «OK»'**
  String get pinCreateHint;

  /// No description provided for @pinRepeat.
  ///
  /// In ru, this message translates to:
  /// **'Повторите ПИН-код'**
  String get pinRepeat;

  /// No description provided for @pinMismatch.
  ///
  /// In ru, this message translates to:
  /// **'ПИН-коды не совпали — ещё раз'**
  String get pinMismatch;

  /// No description provided for @pinChange.
  ///
  /// In ru, this message translates to:
  /// **'Сменить ПИН-код'**
  String get pinChange;

  /// No description provided for @pinChanged.
  ///
  /// In ru, this message translates to:
  /// **'ПИН-код изменён'**
  String get pinChanged;

  /// No description provided for @pinForgot.
  ///
  /// In ru, this message translates to:
  /// **'Забыли ПИН-код?'**
  String get pinForgot;

  /// No description provided for @lockAfter.
  ///
  /// In ru, this message translates to:
  /// **'Блокировать'**
  String get lockAfter;

  /// No description provided for @lockImmediately.
  ///
  /// In ru, this message translates to:
  /// **'Сразу после выхода'**
  String get lockImmediately;

  /// No description provided for @lockAfter1.
  ///
  /// In ru, this message translates to:
  /// **'Через 1 минуту в фоне'**
  String get lockAfter1;

  /// No description provided for @lockAfter5.
  ///
  /// In ru, this message translates to:
  /// **'Через 5 минут в фоне'**
  String get lockAfter5;

  /// No description provided for @lockAfter15.
  ///
  /// In ru, this message translates to:
  /// **'Через 15 минут в фоне'**
  String get lockAfter15;

  /// No description provided for @hideContent.
  ///
  /// In ru, this message translates to:
  /// **'Скрывать содержимое'**
  String get hideContent;

  /// No description provided for @hideContentSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'В списке недавних приложений — пустой экран; скриншоты запрещены'**
  String get hideContentSubtitle;

  /// No description provided for @recoveryCodeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Код восстановления'**
  String get recoveryCodeTitle;

  /// No description provided for @recoveryCodeHint.
  ///
  /// In ru, this message translates to:
  /// **'Если забудете ПИН-код, этот код позволит задать новый, не потеряв записи. Запишите его и храните отдельно от телефона — больше он показан не будет.'**
  String get recoveryCodeHint;

  /// No description provided for @recoveryCodeSaved.
  ///
  /// In ru, this message translates to:
  /// **'Я записал код'**
  String get recoveryCodeSaved;

  /// No description provided for @recoveryCodeDone.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get recoveryCodeDone;

  /// No description provided for @recoveryCodeNew.
  ///
  /// In ru, this message translates to:
  /// **'Новый код восстановления'**
  String get recoveryCodeNew;

  /// No description provided for @recoveryCodeNewSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Старый код перестанет подходить'**
  String get recoveryCodeNewSubtitle;

  /// No description provided for @recoveryEnterHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите код восстановления, который был показан при включении ПИН-кода.'**
  String get recoveryEnterHint;

  /// No description provided for @recoveryCheck.
  ///
  /// In ru, this message translates to:
  /// **'Проверить'**
  String get recoveryCheck;

  /// No description provided for @quickNote.
  ///
  /// In ru, this message translates to:
  /// **'Быстрая запись'**
  String get quickNote;

  /// No description provided for @quickNoteHint.
  ///
  /// In ru, this message translates to:
  /// **'Запись добавится без ПИН-кода; остальные записи не видны.'**
  String get quickNoteHint;

  /// No description provided for @quickNoteUnlock.
  ///
  /// In ru, this message translates to:
  /// **'Войти по ПИН-коду'**
  String get quickNoteUnlock;

  /// No description provided for @quickNoteSaved.
  ///
  /// In ru, this message translates to:
  /// **'Запись сохранена'**
  String get quickNoteSaved;

  /// No description provided for @pinWrong.
  ///
  /// In ru, this message translates to:
  /// **'Неверный ПИН-код. Осталось попыток: {count}'**
  String pinWrong(int count);

  /// No description provided for @recoveryCodeWrong.
  ///
  /// In ru, this message translates to:
  /// **'Неверный код. Осталось попыток: {count}'**
  String recoveryCodeWrong(int count);

  /// No description provided for @pinBlocked.
  ///
  /// In ru, this message translates to:
  /// **'Слишком много попыток. Повторите через {wait}'**
  String pinBlocked(String wait);

  /// No description provided for @biometric.
  ///
  /// In ru, this message translates to:
  /// **'Отпечаток пальца или лицо'**
  String get biometric;

  /// No description provided for @biometricSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Входить без ПИН-кода; ПИН-код остаётся запасным'**
  String get biometricSubtitle;

  /// No description provided for @biometricUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'На телефоне не настроен отпечаток пальца или лицо'**
  String get biometricUnavailable;

  /// No description provided for @biometricConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердите, чтобы входить по отпечатку или лицу'**
  String get biometricConfirm;

  /// No description provided for @biometricReason.
  ///
  /// In ru, this message translates to:
  /// **'Вход в CapitansJournal'**
  String get biometricReason;

  /// No description provided for @biometricUnlock.
  ///
  /// In ru, this message translates to:
  /// **'Войти по отпечатку или лицу'**
  String get biometricUnlock;

  /// No description provided for @biometricUsePin.
  ///
  /// In ru, this message translates to:
  /// **'Ввести ПИН-код'**
  String get biometricUsePin;

  /// No description provided for @archiveSupplements.
  ///
  /// In ru, this message translates to:
  /// **'БАДы'**
  String get archiveSupplements;

  /// No description provided for @supplementCategoryNew.
  ///
  /// In ru, this message translates to:
  /// **'Новая категория'**
  String get supplementCategoryNew;

  /// No description provided for @supplementCategoryRename.
  ///
  /// In ru, this message translates to:
  /// **'Переименовать'**
  String get supplementCategoryRename;

  /// No description provided for @supplementCategoryHint.
  ///
  /// In ru, this message translates to:
  /// **'Например, «Минералы»'**
  String get supplementCategoryHint;

  /// No description provided for @supplementNew.
  ///
  /// In ru, this message translates to:
  /// **'Добавить вещество'**
  String get supplementNew;

  /// No description provided for @supplementEdit.
  ///
  /// In ru, this message translates to:
  /// **'Вещество'**
  String get supplementEdit;

  /// No description provided for @supplementName.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get supplementName;

  /// No description provided for @supplementNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Например, «Магний»'**
  String get supplementNameHint;

  /// No description provided for @supplementAliases.
  ///
  /// In ru, this message translates to:
  /// **'Другие названия'**
  String get supplementAliases;

  /// No description provided for @supplementAliasesHint.
  ///
  /// In ru, this message translates to:
  /// **'Через запятую — по ним вещество узнаётся в записях: «л-теанин, теанин»'**
  String get supplementAliasesHint;

  /// No description provided for @supplementDose.
  ///
  /// In ru, this message translates to:
  /// **'Доза по умолчанию'**
  String get supplementDose;

  /// No description provided for @supplementBadDose.
  ///
  /// In ru, this message translates to:
  /// **'Число, например 400 или 1,5'**
  String get supplementBadDose;

  /// No description provided for @supplementUnit.
  ///
  /// In ru, this message translates to:
  /// **'Единица'**
  String get supplementUnit;

  /// No description provided for @supplementCategory.
  ///
  /// In ru, this message translates to:
  /// **'Категория'**
  String get supplementCategory;

  /// No description provided for @supplementsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Справочник БАДов пуст. Добавьте категорию (например, «Минералы»), затем вещества в ней — и приложение будет находить их приёмы в ваших записях.'**
  String get supplementsEmpty;

  /// No description provided for @supplementsHint.
  ///
  /// In ru, this message translates to:
  /// **'Приём находится в тексте записи: «магний 400 мг, глицин». Без дозы берётся доза по умолчанию. Кнопка «Принял БАД» у поля ввода вставляет такой текст.'**
  String get supplementsHint;

  /// No description provided for @supplementNoIntakes.
  ///
  /// In ru, this message translates to:
  /// **'приёмов нет'**
  String get supplementNoIntakes;

  /// No description provided for @supplementTake.
  ///
  /// In ru, this message translates to:
  /// **'Принял БАД'**
  String get supplementTake;

  /// No description provided for @supplementInsert.
  ///
  /// In ru, this message translates to:
  /// **'Вставить в запись'**
  String get supplementInsert;

  /// No description provided for @restoreSectionSupplementCategories.
  ///
  /// In ru, this message translates to:
  /// **'Категории БАДов'**
  String get restoreSectionSupplementCategories;

  /// No description provided for @restoreSectionSupplements.
  ///
  /// In ru, this message translates to:
  /// **'БАДы'**
  String get restoreSectionSupplements;

  /// No description provided for @supplementDeleteConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить «{name}» из справочника? Записи не изменятся.'**
  String supplementDeleteConfirm(String name);

  /// No description provided for @supplementCategoryDeleteConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить категорию «{name}» и веществ в ней: {count}? Записи не изменятся.'**
  String supplementCategoryDeleteConfirm(String name, int count);

  /// No description provided for @supplementLast.
  ///
  /// In ru, this message translates to:
  /// **'последний {date}'**
  String supplementLast(String date);

  /// No description provided for @supplementIntakes.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} приём} few{{count} приёма} other{{count} приёмов}}'**
  String supplementIntakes(num count);

  /// No description provided for @dataNotes.
  ///
  /// In ru, this message translates to:
  /// **'Записи'**
  String get dataNotes;

  /// No description provided for @dataTrash.
  ///
  /// In ru, this message translates to:
  /// **'Корзина'**
  String get dataTrash;

  /// No description provided for @dataQuests.
  ///
  /// In ru, this message translates to:
  /// **'Квесты и папки'**
  String get dataQuests;

  /// No description provided for @dataTemplates.
  ///
  /// In ru, this message translates to:
  /// **'Шаблоны'**
  String get dataTemplates;

  /// No description provided for @dataCommands.
  ///
  /// In ru, this message translates to:
  /// **'Команды'**
  String get dataCommands;

  /// No description provided for @dataHistory.
  ///
  /// In ru, this message translates to:
  /// **'История и журнал'**
  String get dataHistory;

  /// No description provided for @dataPlaces.
  ///
  /// In ru, this message translates to:
  /// **'Локации и итоги дней'**
  String get dataPlaces;

  /// No description provided for @dataSupplements.
  ///
  /// In ru, this message translates to:
  /// **'БАДы'**
  String get dataSupplements;

  /// No description provided for @dataSettings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get dataSettings;

  /// No description provided for @dataAll.
  ///
  /// In ru, this message translates to:
  /// **'Все данные'**
  String get dataAll;

  /// No description provided for @exportCategories.
  ///
  /// In ru, this message translates to:
  /// **'Что экспортировать'**
  String get exportCategories;

  /// No description provided for @exportCategoriesPeriodHint.
  ///
  /// In ru, this message translates to:
  /// **'За период — только записи'**
  String get exportCategoriesPeriodHint;

  /// No description provided for @exportNothingChosen.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не выбрано для экспорта'**
  String get exportNothingChosen;

  /// No description provided for @supplementSettings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get supplementSettings;

  /// No description provided for @supplementCategoryOf.
  ///
  /// In ru, this message translates to:
  /// **'Категория: {name}'**
  String supplementCategoryOf(String name);

  /// No description provided for @supplementOtherNames.
  ///
  /// In ru, this message translates to:
  /// **'Другие названия: {names}'**
  String supplementOtherNames(String names);

  /// No description provided for @supplementDefaultDose.
  ///
  /// In ru, this message translates to:
  /// **'Доза по умолчанию: {dose}'**
  String supplementDefaultDose(String dose);

  /// No description provided for @supplementFirstIntake.
  ///
  /// In ru, this message translates to:
  /// **'Первый приём: {date}'**
  String supplementFirstIntake(String date);

  /// No description provided for @supplementLastIntake.
  ///
  /// In ru, this message translates to:
  /// **'Последний приём: {date}'**
  String supplementLastIntake(String date);

  /// No description provided for @supplementTotal.
  ///
  /// In ru, this message translates to:
  /// **'Всего: {amounts}'**
  String supplementTotal(String amounts);

  /// No description provided for @supplementShowIntakes.
  ///
  /// In ru, this message translates to:
  /// **'Показать даты приёмов'**
  String get supplementShowIntakes;

  /// No description provided for @supplementFromDefault.
  ///
  /// In ru, this message translates to:
  /// **'доза по умолчанию'**
  String get supplementFromDefault;

  /// No description provided for @noteActionsTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Действия с записью'**
  String get noteActionsTooltip;

  /// No description provided for @searchTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Поиск'**
  String get searchTooltip;

  /// No description provided for @searchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по записям'**
  String get searchHint;

  /// No description provided for @searchClear.
  ///
  /// In ru, this message translates to:
  /// **'Очистить'**
  String get searchClear;

  /// No description provided for @searchStart.
  ///
  /// In ru, this message translates to:
  /// **'Введите слово или несколько — найдутся записи, где есть все. Регистр и «ё» не важны.'**
  String get searchStart;

  /// No description provided for @searchNothing.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get searchNothing;

  /// No description provided for @searchFound.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{Найдена {count} запись} few{Найдено {count} записи} other{Найдено {count} записей}}'**
  String searchFound(int count);

  /// No description provided for @noteViewRemoved.
  ///
  /// In ru, this message translates to:
  /// **'Запись удалена'**
  String get noteViewRemoved;

  /// No description provided for @daySummary.
  ///
  /// In ru, this message translates to:
  /// **'Итог дня'**
  String get daySummary;

  /// No description provided for @daySummaryHint.
  ///
  /// In ru, this message translates to:
  /// **'Как прошёл день — своими словами'**
  String get daySummaryHint;

  /// No description provided for @daySummarySaved.
  ///
  /// In ru, this message translates to:
  /// **'Итог дня сохранён'**
  String get daySummarySaved;

  /// No description provided for @supplementNotIntake.
  ///
  /// In ru, this message translates to:
  /// **'Это не приём'**
  String get supplementNotIntake;

  /// No description provided for @supplementIsIntake.
  ///
  /// In ru, this message translates to:
  /// **'Это приём'**
  String get supplementIsIntake;

  /// No description provided for @supplementExcluded.
  ///
  /// In ru, this message translates to:
  /// **'не приём'**
  String get supplementExcluded;

  /// No description provided for @supplementIntakesHint.
  ///
  /// In ru, this message translates to:
  /// **'Долгое нажатие — отметить «не приём» («кончился магний»)'**
  String get supplementIntakesHint;

  /// No description provided for @archiveAll.
  ///
  /// In ru, this message translates to:
  /// **'Всё'**
  String get archiveAll;

  /// No description provided for @archiveSummaries.
  ///
  /// In ru, this message translates to:
  /// **'Итоги'**
  String get archiveSummaries;

  /// No description provided for @archiveSection.
  ///
  /// In ru, this message translates to:
  /// **'Раздел'**
  String get archiveSection;

  /// No description provided for @archiveNoSummaries.
  ///
  /// In ru, this message translates to:
  /// **'Итогов пока нет. Итог дня пишется в ⓘ у дня на вкладке «Заметки», итоги недели, месяца и года — кнопками выше.'**
  String get archiveNoSummaries;

  /// No description provided for @summaryWeek.
  ///
  /// In ru, this message translates to:
  /// **'Итог недели'**
  String get summaryWeek;

  /// No description provided for @summaryMonth.
  ///
  /// In ru, this message translates to:
  /// **'Итог месяца'**
  String get summaryMonth;

  /// No description provided for @summaryYear.
  ///
  /// In ru, this message translates to:
  /// **'Итог года'**
  String get summaryYear;

  /// No description provided for @summaryWeekLabel.
  ///
  /// In ru, this message translates to:
  /// **'Неделя {week} · {range}'**
  String summaryWeekLabel(int week, String range);

  /// No description provided for @summaryPeriodHint.
  ///
  /// In ru, this message translates to:
  /// **'Как прошёл этот период — своими словами'**
  String get summaryPeriodHint;

  /// No description provided for @summaryChoosePeriod.
  ///
  /// In ru, this message translates to:
  /// **'Выберите период'**
  String get summaryChoosePeriod;

  /// No description provided for @summaryWritten.
  ///
  /// In ru, this message translates to:
  /// **'итог написан'**
  String get summaryWritten;

  /// No description provided for @summarySaved.
  ///
  /// In ru, this message translates to:
  /// **'Итог сохранён'**
  String get summarySaved;

  /// No description provided for @supplementCategoryOrder.
  ///
  /// In ru, this message translates to:
  /// **'Изменить порядок'**
  String get supplementCategoryOrder;

  /// No description provided for @supplementCategoryOrderHint.
  ///
  /// In ru, this message translates to:
  /// **'Перетащите категорию или нажмите стрелки.'**
  String get supplementCategoryOrderHint;

  /// No description provided for @moveUp.
  ///
  /// In ru, this message translates to:
  /// **'Выше'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In ru, this message translates to:
  /// **'Ниже'**
  String get moveDown;

  /// No description provided for @newQuest.
  ///
  /// In ru, this message translates to:
  /// **'Новый квест'**
  String get newQuest;

  /// No description provided for @folderCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} папка} few{{count} папки} other{{count} папок}}'**
  String folderCount(int count);

  /// No description provided for @questsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет ни папок, ни квестов'**
  String get questsEmpty;

  /// No description provided for @questTags.
  ///
  /// In ru, this message translates to:
  /// **'Теги'**
  String get questTags;

  /// No description provided for @questTagHint.
  ///
  /// In ru, this message translates to:
  /// **'Например: здоровье, финансы, развитие'**
  String get questTagHint;

  /// No description provided for @questAddTag.
  ///
  /// In ru, this message translates to:
  /// **'Добавить тег'**
  String get questAddTag;

  /// No description provided for @questRemoveTag.
  ///
  /// In ru, this message translates to:
  /// **'Убрать тег'**
  String get questRemoveTag;

  /// No description provided for @questsWithoutFolder.
  ///
  /// In ru, this message translates to:
  /// **'Без папки'**
  String get questsWithoutFolder;

  /// No description provided for @deleteFolderNestedMessage.
  ///
  /// In ru, this message translates to:
  /// **'Все вложенные папки и квесты в них также будут удалены. Это действие нельзя отменить.'**
  String get deleteFolderNestedMessage;

  /// No description provided for @tabFlow.
  ///
  /// In ru, this message translates to:
  /// **'Поток'**
  String get tabFlow;

  /// No description provided for @archiveRoutines.
  ///
  /// In ru, this message translates to:
  /// **'Рутины'**
  String get archiveRoutines;

  /// No description provided for @routineNew.
  ///
  /// In ru, this message translates to:
  /// **'Новая рутина'**
  String get routineNew;

  /// No description provided for @routineEdit.
  ///
  /// In ru, this message translates to:
  /// **'Изменить рутину'**
  String get routineEdit;

  /// No description provided for @routineName.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get routineName;

  /// No description provided for @routineSteps.
  ///
  /// In ru, this message translates to:
  /// **'Шаги — по одному в строке'**
  String get routineSteps;

  /// No description provided for @routineStepsHint.
  ///
  /// In ru, this message translates to:
  /// **'Отжимания\nПриседания\nНаклоны'**
  String get routineStepsHint;

  /// No description provided for @routineStepCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} шаг} few{{count} шага} other{{count} шагов}}'**
  String routineStepCount(int count);

  /// No description provided for @routineCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} рутина} few{{count} рутины} other{{count} рутин}}'**
  String routineCount(int count);

  /// No description provided for @routinesEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет рутин. Нажмите «+», чтобы создать рутину или папку.'**
  String get routinesEmpty;

  /// No description provided for @routineFolderEmpty.
  ///
  /// In ru, this message translates to:
  /// **'В папке пока нет рутин'**
  String get routineFolderEmpty;

  /// No description provided for @routineDeleteTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить рутину?'**
  String get routineDeleteTitle;

  /// No description provided for @routineDeleteMessage.
  ///
  /// In ru, this message translates to:
  /// **'Из комплексов она тоже уберётся. Уже добавленное в поток не изменится.'**
  String get routineDeleteMessage;

  /// No description provided for @routineFolderDeleteMessage.
  ///
  /// In ru, this message translates to:
  /// **'Вложенные папки и рутины в них тоже будут удалены. Уже добавленное в поток не изменится.'**
  String get routineFolderDeleteMessage;

  /// No description provided for @complexes.
  ///
  /// In ru, this message translates to:
  /// **'Комплексы'**
  String get complexes;

  /// No description provided for @complexNew.
  ///
  /// In ru, this message translates to:
  /// **'Новый комплекс'**
  String get complexNew;

  /// No description provided for @complexEdit.
  ///
  /// In ru, this message translates to:
  /// **'Изменить комплекс'**
  String get complexEdit;

  /// No description provided for @complexName.
  ///
  /// In ru, this message translates to:
  /// **'Название комплекса'**
  String get complexName;

  /// No description provided for @complexesEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет комплексов. Соберите комплекс из рутин: например, «Утренняя рутина».'**
  String get complexesEmpty;

  /// No description provided for @complexAddRoutines.
  ///
  /// In ru, this message translates to:
  /// **'Добавить рутины'**
  String get complexAddRoutines;

  /// No description provided for @complexNoRoutines.
  ///
  /// In ru, this message translates to:
  /// **'В комплексе пока нет рутин'**
  String get complexNoRoutines;

  /// No description provided for @complexDeleteTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить комплекс?'**
  String get complexDeleteTitle;

  /// No description provided for @flowAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить в поток'**
  String get flowAdd;

  /// No description provided for @flowAddRoutine.
  ///
  /// In ru, this message translates to:
  /// **'Рутина'**
  String get flowAddRoutine;

  /// No description provided for @flowAddComplex.
  ///
  /// In ru, this message translates to:
  /// **'Комплекс'**
  String get flowAddComplex;

  /// No description provided for @flowAddTask.
  ///
  /// In ru, this message translates to:
  /// **'Задача'**
  String get flowAddTask;

  /// No description provided for @flowTaskHint.
  ///
  /// In ru, this message translates to:
  /// **'Что сделать?'**
  String get flowTaskHint;

  /// No description provided for @flowEditTask.
  ///
  /// In ru, this message translates to:
  /// **'Изменить задачу'**
  String get flowEditTask;

  /// No description provided for @flowEmpty.
  ///
  /// In ru, this message translates to:
  /// **'На этот день пока ничего. Нажмите «+», чтобы добавить рутину, комплекс или задачу.'**
  String get flowEmpty;

  /// No description provided for @flowProgress.
  ///
  /// In ru, this message translates to:
  /// **'Выполнено {done} из {total}'**
  String flowProgress(int done, int total);

  /// No description provided for @flowToday.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get flowToday;

  /// No description provided for @flowPrevDay.
  ///
  /// In ru, this message translates to:
  /// **'Предыдущий день'**
  String get flowPrevDay;

  /// No description provided for @flowNextDay.
  ///
  /// In ru, this message translates to:
  /// **'Следующий день'**
  String get flowNextDay;

  /// No description provided for @flowNoRoutines.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет рутин. Создайте их в «Рутинах» (кнопка вверху).'**
  String get flowNoRoutines;

  /// No description provided for @flowNoComplexes.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет комплексов. Соберите их в «Рутинах» → «Комплексы».'**
  String get flowNoComplexes;

  /// No description provided for @flowPickRoutines.
  ///
  /// In ru, this message translates to:
  /// **'Выберите рутины'**
  String get flowPickRoutines;

  /// No description provided for @flowPickComplex.
  ///
  /// In ru, this message translates to:
  /// **'Выберите комплекс'**
  String get flowPickComplex;

  /// No description provided for @dataRoutines.
  ///
  /// In ru, this message translates to:
  /// **'Рутины и поток'**
  String get dataRoutines;

  /// No description provided for @restoreSectionRoutineFolders.
  ///
  /// In ru, this message translates to:
  /// **'Папки рутин'**
  String get restoreSectionRoutineFolders;

  /// No description provided for @restoreSectionRoutines.
  ///
  /// In ru, this message translates to:
  /// **'Рутины'**
  String get restoreSectionRoutines;

  /// No description provided for @restoreSectionRoutineComplexes.
  ///
  /// In ru, this message translates to:
  /// **'Комплексы рутин'**
  String get restoreSectionRoutineComplexes;

  /// No description provided for @restoreSectionFlow.
  ///
  /// In ru, this message translates to:
  /// **'Поток (план дня)'**
  String get restoreSectionFlow;

  /// No description provided for @aboutLicense.
  ///
  /// In ru, this message translates to:
  /// **'Open source, лицензия GNU AGPL-3.0'**
  String get aboutLicense;

  /// No description provided for @questSettings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки квестов'**
  String get questSettings;

  /// No description provided for @questShowCompleted.
  ///
  /// In ru, this message translates to:
  /// **'Показывать выполненные'**
  String get questShowCompleted;

  /// No description provided for @questShowCompletedHint.
  ///
  /// In ru, this message translates to:
  /// **'Выполненные квесты всегда видны в Архиве → «Квесты»'**
  String get questShowCompletedHint;

  /// No description provided for @questCompletedLast.
  ///
  /// In ru, this message translates to:
  /// **'Выполненные — в конце списка'**
  String get questCompletedLast;

  /// No description provided for @questOrder.
  ///
  /// In ru, this message translates to:
  /// **'Порядок квестов'**
  String get questOrder;

  /// No description provided for @questOrderAdded.
  ///
  /// In ru, this message translates to:
  /// **'Как добавляли'**
  String get questOrderAdded;

  /// No description provided for @questOrderNewest.
  ///
  /// In ru, this message translates to:
  /// **'Сначала новые'**
  String get questOrderNewest;

  /// No description provided for @questOrderPriority.
  ///
  /// In ru, this message translates to:
  /// **'По приоритету'**
  String get questOrderPriority;

  /// No description provided for @questShowNumber.
  ///
  /// In ru, this message translates to:
  /// **'Показывать номер (Q-12)'**
  String get questShowNumber;

  /// No description provided for @questShowTags.
  ///
  /// In ru, this message translates to:
  /// **'Показывать теги'**
  String get questShowTags;

  /// No description provided for @questDefaultPriority.
  ///
  /// In ru, this message translates to:
  /// **'Приоритет нового квеста'**
  String get questDefaultPriority;

  /// No description provided for @questsCompletedHidden.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{Скрыт {count} выполненный квест} few{Скрыто {count} выполненных квеста} other{Скрыто {count} выполненных квестов}}'**
  String questsCompletedHidden(int count);

  /// No description provided for @questDue.
  ///
  /// In ru, this message translates to:
  /// **'Срок'**
  String get questDue;

  /// No description provided for @questNoDue.
  ///
  /// In ru, this message translates to:
  /// **'Без срока'**
  String get questNoDue;

  /// No description provided for @questDueClear.
  ///
  /// In ru, this message translates to:
  /// **'Убрать срок'**
  String get questDueClear;

  /// No description provided for @questOverdue.
  ///
  /// In ru, this message translates to:
  /// **'Просрочен'**
  String get questOverdue;

  /// No description provided for @questDueToday.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get questDueToday;

  /// No description provided for @questCompletedOn.
  ///
  /// In ru, this message translates to:
  /// **'Выполнен {date}'**
  String questCompletedOn(String date);

  /// No description provided for @questOrderDue.
  ///
  /// In ru, this message translates to:
  /// **'По сроку'**
  String get questOrderDue;

  /// No description provided for @questMove.
  ///
  /// In ru, this message translates to:
  /// **'Переместить…'**
  String get questMove;

  /// No description provided for @questMoveTitle.
  ///
  /// In ru, this message translates to:
  /// **'Переместить в папку'**
  String get questMoveTitle;

  /// No description provided for @questFolder.
  ///
  /// In ru, this message translates to:
  /// **'Папка'**
  String get questFolder;

  /// No description provided for @questMoved.
  ///
  /// In ru, this message translates to:
  /// **'Перемещено: {folder}'**
  String questMoved(String folder);

  /// No description provided for @questAllStepsDoneTitle.
  ///
  /// In ru, this message translates to:
  /// **'Все подзадачи выполнены'**
  String get questAllStepsDoneTitle;

  /// No description provided for @questAllStepsDoneMessage.
  ///
  /// In ru, this message translates to:
  /// **'Отметить квест выполненным?'**
  String get questAllStepsDoneMessage;

  /// No description provided for @questNotYet.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет'**
  String get questNotYet;

  /// No description provided for @questMarkDone.
  ///
  /// In ru, this message translates to:
  /// **'Выполнен'**
  String get questMarkDone;

  /// No description provided for @questStepsProgress.
  ///
  /// In ru, this message translates to:
  /// **'Подзадачи: {done} из {total}'**
  String questStepsProgress(int done, int total);

  /// No description provided for @questNewStep.
  ///
  /// In ru, this message translates to:
  /// **'Новый пункт'**
  String get questNewStep;

  /// No description provided for @questMoveFolderTitle.
  ///
  /// In ru, this message translates to:
  /// **'Переместить папку'**
  String get questMoveFolderTitle;

  /// No description provided for @flowStepsCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} шаг} few{{count} шага} many{{count} шагов} other{{count} шага}}'**
  String flowStepsCount(int count);

  /// No description provided for @archiveExercises.
  ///
  /// In ru, this message translates to:
  /// **'Упражнения'**
  String get archiveExercises;

  /// No description provided for @exerciseNew.
  ///
  /// In ru, this message translates to:
  /// **'Новое упражнение'**
  String get exerciseNew;

  /// No description provided for @exerciseEdit.
  ///
  /// In ru, this message translates to:
  /// **'Изменить упражнение'**
  String get exerciseEdit;

  /// No description provided for @exerciseName.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get exerciseName;

  /// No description provided for @exerciseDescription.
  ///
  /// In ru, this message translates to:
  /// **'Описание'**
  String get exerciseDescription;

  /// No description provided for @exerciseDescriptionHint.
  ///
  /// In ru, this message translates to:
  /// **'Как выполнять, сколько повторов'**
  String get exerciseDescriptionHint;

  /// No description provided for @exerciseTags.
  ///
  /// In ru, this message translates to:
  /// **'Теги'**
  String get exerciseTags;

  /// No description provided for @exerciseTagsHint.
  ///
  /// In ru, this message translates to:
  /// **'Через запятую: спина, растяжка'**
  String get exerciseTagsHint;

  /// No description provided for @exercisesEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Упражнений пока нет. Нажмите «+», чтобы добавить.'**
  String get exercisesEmpty;

  /// No description provided for @exercisesNoneWithTag.
  ///
  /// In ru, this message translates to:
  /// **'Нет упражнений с этим тегом'**
  String get exercisesNoneWithTag;

  /// No description provided for @exerciseAllTags.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get exerciseAllTags;

  /// No description provided for @exerciseDeleteTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить упражнение?'**
  String get exerciseDeleteTitle;

  /// No description provided for @exerciseDeleteMessage.
  ///
  /// In ru, this message translates to:
  /// **'Из рутин оно тоже пропадёт. Прошлые дни в «Потоке» не изменятся.'**
  String get exerciseDeleteMessage;

  /// No description provided for @exerciseInRoutines.
  ///
  /// In ru, this message translates to:
  /// **'В рутинах: {names}'**
  String exerciseInRoutines(String names);

  /// No description provided for @exercisesPick.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать упражнения'**
  String get exercisesPick;

  /// No description provided for @routineExercises.
  ///
  /// In ru, this message translates to:
  /// **'Упражнения'**
  String get routineExercises;

  /// No description provided for @routineAddExercise.
  ///
  /// In ru, this message translates to:
  /// **'Добавить упражнение'**
  String get routineAddExercise;

  /// No description provided for @flowAddExercise.
  ///
  /// In ru, this message translates to:
  /// **'Упражнение'**
  String get flowAddExercise;

  /// No description provided for @logKindExercise.
  ///
  /// In ru, this message translates to:
  /// **'Упражнение'**
  String get logKindExercise;

  /// No description provided for @restoreSectionExercises.
  ///
  /// In ru, this message translates to:
  /// **'Упражнения'**
  String get restoreSectionExercises;

  /// No description provided for @slangTitle.
  ///
  /// In ru, this message translates to:
  /// **'Словарь сленга'**
  String get slangTitle;

  /// No description provided for @slangTileHint.
  ///
  /// In ru, this message translates to:
  /// **'Свои сокращения и слова приёма: «зарядил н, м, х»'**
  String get slangTileHint;

  /// No description provided for @slangIntro.
  ///
  /// In ru, this message translates to:
  /// **'Чтобы приёмы находились и в записях на своём языке. Сокращение из 1–2 знаков считается, только если рядом доза с единицей («м 400 мг») или в той же фразе есть слово приёма («зарядил м»).'**
  String get slangIntro;

  /// No description provided for @slangProbe.
  ///
  /// In ru, this message translates to:
  /// **'Проверить фразу'**
  String get slangProbe;

  /// No description provided for @slangProbeHint.
  ///
  /// In ru, this message translates to:
  /// **'Например: зарядил н, м, х'**
  String get slangProbeHint;

  /// No description provided for @slangProbeNothing.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get slangProbeNothing;

  /// No description provided for @slangProbeFound.
  ///
  /// In ru, this message translates to:
  /// **'Найдено: {names}'**
  String slangProbeFound(String names);

  /// No description provided for @slangSupplements.
  ///
  /// In ru, this message translates to:
  /// **'Сокращения и сленг веществ'**
  String get slangSupplements;

  /// No description provided for @slangSupplementsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет. Нажмите «+»: «м» → Магний.'**
  String get slangSupplementsEmpty;

  /// No description provided for @slangIntakeWords.
  ///
  /// In ru, this message translates to:
  /// **'Слова приёма'**
  String get slangIntakeWords;

  /// No description provided for @slangBuiltIn.
  ///
  /// In ru, this message translates to:
  /// **'Встроенные: {words}'**
  String slangBuiltIn(String words);

  /// No description provided for @slangAdd.
  ///
  /// In ru, this message translates to:
  /// **'Новое слово'**
  String get slangAdd;

  /// No description provided for @slangEdit.
  ///
  /// In ru, this message translates to:
  /// **'Изменить слово'**
  String get slangEdit;

  /// No description provided for @slangKindSupplement.
  ///
  /// In ru, this message translates to:
  /// **'Вещество'**
  String get slangKindSupplement;

  /// No description provided for @slangKindIntake.
  ///
  /// In ru, this message translates to:
  /// **'Слово приёма'**
  String get slangKindIntake;

  /// No description provided for @slangPhrase.
  ///
  /// In ru, this message translates to:
  /// **'Как пишете'**
  String get slangPhrase;

  /// No description provided for @slangPhraseSupplementHint.
  ///
  /// In ru, this message translates to:
  /// **'м, магнюха'**
  String get slangPhraseSupplementHint;

  /// No description provided for @slangPhraseIntakeHint.
  ///
  /// In ru, this message translates to:
  /// **'зарядил, закинул'**
  String get slangPhraseIntakeHint;

  /// No description provided for @slangMeans.
  ///
  /// In ru, this message translates to:
  /// **'Что значит'**
  String get slangMeans;

  /// No description provided for @slangNoSupplements.
  ///
  /// In ru, this message translates to:
  /// **'Сначала добавьте вещество в справочник'**
  String get slangNoSupplements;

  /// No description provided for @slangShortNote.
  ///
  /// In ru, this message translates to:
  /// **'только с дозой или словом приёма'**
  String get slangShortNote;

  /// No description provided for @slangShortHint.
  ///
  /// In ru, this message translates to:
  /// **'Короткое: считается, только если рядом доза с единицей («м 400 мг») или в той же фразе есть слово приёма («зарядил м»).'**
  String get slangShortHint;

  /// No description provided for @restoreSectionSlang.
  ///
  /// In ru, this message translates to:
  /// **'Словарь сленга БАДов'**
  String get restoreSectionSlang;

  /// No description provided for @dbEncryption.
  ///
  /// In ru, this message translates to:
  /// **'Шифровать данные'**
  String get dbEncryption;

  /// No description provided for @dbEncryptionSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'База шифруется ключом из Keystore телефона. Сделайте копию перед включением; применится после перезапуска.'**
  String get dbEncryptionSubtitle;

  /// No description provided for @dbEncryptionRestart.
  ///
  /// In ru, this message translates to:
  /// **'Шифрование изменится после перезапуска приложения.'**
  String get dbEncryptionRestart;

  /// No description provided for @zipPassword.
  ///
  /// In ru, this message translates to:
  /// **'Пароль для архива'**
  String get zipPassword;

  /// No description provided for @zipPasswordHint.
  ///
  /// In ru, this message translates to:
  /// **'Необязательно: ZIP шифруется AES, без пароля его не открыть'**
  String get zipPasswordHint;

  /// No description provided for @zipPasswordPrompt.
  ///
  /// In ru, this message translates to:
  /// **'Архив зашифрован — введите пароль'**
  String get zipPasswordPrompt;

  /// No description provided for @zipPasswordWrong.
  ///
  /// In ru, this message translates to:
  /// **'Неверный пароль'**
  String get zipPasswordWrong;

  /// No description provided for @zipPasswordField.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get zipPasswordField;

  /// No description provided for @questSearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Название, заметки, тег или Q-12'**
  String get questSearchHint;

  /// No description provided for @questSearchNothing.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get questSearchNothing;

  /// No description provided for @questSearch.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по квестам'**
  String get questSearch;

  /// No description provided for @slangNotIntakeWords.
  ///
  /// In ru, this message translates to:
  /// **'Слова «не приём»'**
  String get slangNotIntakeWords;

  /// No description provided for @slangNotIntakeNote.
  ///
  /// In ru, this message translates to:
  /// **'Если слово есть во фразе, упоминание не считается приёмом.'**
  String get slangNotIntakeNote;

  /// No description provided for @slangKindNotIntake.
  ///
  /// In ru, this message translates to:
  /// **'Не приём'**
  String get slangKindNotIntake;

  /// No description provided for @slangPhraseNotIntakeHint.
  ///
  /// In ru, this message translates to:
  /// **'кончился, купил'**
  String get slangPhraseNotIntakeHint;

  /// No description provided for @logsSearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по тексту'**
  String get logsSearchHint;

  /// No description provided for @logsFilterAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get logsFilterAll;

  /// No description provided for @logKindNote.
  ///
  /// In ru, this message translates to:
  /// **'Заметка'**
  String get logKindNote;

  /// No description provided for @logsNothingFound.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get logsNothingFound;

  /// No description provided for @scheduleTitle.
  ///
  /// In ru, this message translates to:
  /// **'Расписание'**
  String get scheduleTitle;

  /// No description provided for @scheduleEveryDay.
  ///
  /// In ru, this message translates to:
  /// **'Каждый день'**
  String get scheduleEveryDay;

  /// No description provided for @scheduleWorkdays.
  ///
  /// In ru, this message translates to:
  /// **'По будням'**
  String get scheduleWorkdays;

  /// No description provided for @scheduleHint.
  ///
  /// In ru, this message translates to:
  /// **'Рутина сама появится в «Потоке» в выбранные дни. Удалённый вручную пункт не возвращается.'**
  String get scheduleHint;

  /// No description provided for @exerciseAddResult.
  ///
  /// In ru, this message translates to:
  /// **'Записать результат'**
  String get exerciseAddResult;

  /// No description provided for @exerciseResults.
  ///
  /// In ru, this message translates to:
  /// **'История результатов'**
  String get exerciseResults;

  /// No description provided for @exerciseResultHint.
  ///
  /// In ru, this message translates to:
  /// **'Например: 20, 3×15, 40 кг'**
  String get exerciseResultHint;

  /// No description provided for @statsStreak.
  ///
  /// In ru, this message translates to:
  /// **'Серия, дней'**
  String get statsStreak;

  /// No description provided for @statsBestStreak.
  ///
  /// In ru, this message translates to:
  /// **'Лучшая серия'**
  String get statsBestStreak;

  /// No description provided for @statsPercent.
  ///
  /// In ru, this message translates to:
  /// **'За 30 дней'**
  String get statsPercent;

  /// No description provided for @statsDays.
  ///
  /// In ru, this message translates to:
  /// **'Дней за 30'**
  String get statsDays;

  /// No description provided for @statsLastDays.
  ///
  /// In ru, this message translates to:
  /// **'За последние {n} дней'**
  String statsLastDays(int n);

  /// No description provided for @statsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Статистика'**
  String get statsTitle;

  /// No description provided for @flowAddTaskAdvanced.
  ///
  /// In ru, this message translates to:
  /// **'Расширенные настройки'**
  String get flowAddTaskAdvanced;

  /// No description provided for @flowTasksFolder.
  ///
  /// In ru, this message translates to:
  /// **'Задачи из «Потока»'**
  String get flowTasksFolder;

  /// No description provided for @questPhotos.
  ///
  /// In ru, this message translates to:
  /// **'Фото'**
  String get questPhotos;

  /// No description provided for @questPhotoAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить фото'**
  String get questPhotoAdd;

  /// No description provided for @questPhotoRemove.
  ///
  /// In ru, this message translates to:
  /// **'Убрать фото'**
  String get questPhotoRemove;

  /// No description provided for @questPhotoError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось добавить фото'**
  String get questPhotoError;

  /// No description provided for @questEncryptPhotos.
  ///
  /// In ru, this message translates to:
  /// **'Шифровать новые фото'**
  String get questEncryptPhotos;

  /// No description provided for @questEncryptPhotosHint.
  ///
  /// In ru, this message translates to:
  /// **'Фото сохраняются зашифрованными ключом из защищённого хранилища телефона. Уже сохранённые фото не меняются. Фото не входят в резервные копии.'**
  String get questEncryptPhotosHint;

  /// No description provided for @tabLongPressReorder.
  ///
  /// In ru, this message translates to:
  /// **'Менять порядок долгим нажатием'**
  String get tabLongPressReorder;

  /// No description provided for @tabLongPressReorderHint.
  ///
  /// In ru, this message translates to:
  /// **'Зажмите вкладку и перетащите на нужное место'**
  String get tabLongPressReorderHint;

  /// No description provided for @questCreatedOn.
  ///
  /// In ru, this message translates to:
  /// **'Создан {date}'**
  String questCreatedOn(String date);

  /// No description provided for @questActive.
  ///
  /// In ru, this message translates to:
  /// **'Активен'**
  String get questActive;

  /// No description provided for @archiveNoQuests.
  ///
  /// In ru, this message translates to:
  /// **'Квестов пока нет'**
  String get archiveNoQuests;

  /// No description provided for @details.
  ///
  /// In ru, this message translates to:
  /// **'Подробности'**
  String get details;

  /// No description provided for @flowKindTask.
  ///
  /// In ru, this message translates to:
  /// **'Задача'**
  String get flowKindTask;

  /// No description provided for @flowKindRoutine.
  ///
  /// In ru, this message translates to:
  /// **'Рутина'**
  String get flowKindRoutine;

  /// No description provided for @flowKindComplex.
  ///
  /// In ru, this message translates to:
  /// **'Комплекс'**
  String get flowKindComplex;

  /// No description provided for @flowKindExercise.
  ///
  /// In ru, this message translates to:
  /// **'Упражнение'**
  String get flowKindExercise;

  /// No description provided for @flowInfoDay.
  ///
  /// In ru, this message translates to:
  /// **'День: {day}'**
  String flowInfoDay(String day);

  /// No description provided for @flowInfoDoneAt.
  ///
  /// In ru, this message translates to:
  /// **'Выполнено в {time}'**
  String flowInfoDoneAt(String time);

  /// No description provided for @flowInfoNotDone.
  ///
  /// In ru, this message translates to:
  /// **'Не выполнено'**
  String get flowInfoNotDone;

  /// No description provided for @flowInfoSteps.
  ///
  /// In ru, this message translates to:
  /// **'Шаги'**
  String get flowInfoSteps;

  /// No description provided for @guideTitle.
  ///
  /// In ru, this message translates to:
  /// **'Как это работает'**
  String get guideTitle;

  /// No description provided for @guideSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Жесты и подсказки: «Поток», вкладки, квесты'**
  String get guideSubtitle;

  /// No description provided for @guideFlowTitle.
  ///
  /// In ru, this message translates to:
  /// **'«Поток»: смена дней'**
  String get guideFlowTitle;

  /// No description provided for @guideFlowText.
  ///
  /// In ru, this message translates to:
  /// **'Дни переключаются стрелками вверху. Жестами: потяните список снизу вверх и отпустите — следующий день, сверху вниз — предыдущий. Нажатие на «Следующий день» внизу делает то же. Так выглядят шапки соседних дней:'**
  String get guideFlowText;

  /// No description provided for @guideTabsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вкладки: порядок'**
  String get guideTabsTitle;

  /// No description provided for @guideTabsText.
  ///
  /// In ru, this message translates to:
  /// **'Чтобы поменять порядок вкладок, зажмите вкладку и потащите на нужное место, отпустите — она там и останется. Отключить жест можно в настройках: «Порядок вкладок».'**
  String get guideTabsText;

  /// No description provided for @guideQuestsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Квесты и задачи'**
  String get guideQuestsTitle;

  /// No description provided for @guideQuestsText.
  ///
  /// In ru, this message translates to:
  /// **'Задачи «Потока» — это квесты в папке по умолчанию. В меню «⋮» элемента «Потока» есть «Подробности». В «Архиве» у каждого квеста кнопки (i) — подробности и карандаш — правка; в архиве видны и выполненные, и ещё активные квесты.'**
  String get guideQuestsText;

  /// No description provided for @autoBackup.
  ///
  /// In ru, this message translates to:
  /// **'Автокопия раз в неделю'**
  String get autoBackup;

  /// No description provided for @autoBackupHint.
  ///
  /// In ru, this message translates to:
  /// **'Полная копия данных при запуске, не чаще раза в неделю. Хранятся последние {count}.'**
  String autoBackupHint(int count);

  /// No description provided for @autoBackupFolder.
  ///
  /// In ru, this message translates to:
  /// **'Папка для копий'**
  String get autoBackupFolder;

  /// No description provided for @autoBackupFolderDefault.
  ///
  /// In ru, this message translates to:
  /// **'Папка приложения (нажмите, чтобы выбрать свою)'**
  String get autoBackupFolderDefault;

  /// No description provided for @autoBackupNow.
  ///
  /// In ru, this message translates to:
  /// **'Сделать копию сейчас'**
  String get autoBackupNow;

  /// No description provided for @autoBackupNever.
  ///
  /// In ru, this message translates to:
  /// **'Копий ещё не было'**
  String get autoBackupNever;

  /// No description provided for @autoBackupLast.
  ///
  /// In ru, this message translates to:
  /// **'Последняя: {date}'**
  String autoBackupLast(String date);

  /// No description provided for @autoBackupSaved.
  ///
  /// In ru, this message translates to:
  /// **'Копия сохранена'**
  String get autoBackupSaved;

  /// No description provided for @autoBackupSavedFallback.
  ///
  /// In ru, this message translates to:
  /// **'Выбранная папка недоступна — копия сохранена в папке приложения'**
  String get autoBackupSavedFallback;

  /// No description provided for @autoBackupFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить копию'**
  String get autoBackupFailed;

  /// No description provided for @restoreQuestsUnchecked.
  ///
  /// In ru, this message translates to:
  /// **'Квесты в копии есть, но не отмечены — они не будут восстановлены.'**
  String get restoreQuestsUnchecked;

  /// No description provided for @integrityTitle.
  ///
  /// In ru, this message translates to:
  /// **'Проверка базы'**
  String get integrityTitle;

  /// No description provided for @integrityProblem.
  ///
  /// In ru, this message translates to:
  /// **'При проверке базы найдены проблемы. Данные не менялись. Рекомендуем сделать копию и при необходимости восстановить данные из последней автокопии (Экспорт → Восстановить из копии).'**
  String get integrityProblem;

  /// No description provided for @flowOverdue.
  ///
  /// In ru, this message translates to:
  /// **'Просрочено'**
  String get flowOverdue;

  /// No description provided for @flowDueToday.
  ///
  /// In ru, this message translates to:
  /// **'Срок сегодня'**
  String get flowDueToday;

  /// No description provided for @searchHintAll.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по записям, квестам, рутинам'**
  String get searchHintAll;

  /// No description provided for @searchSectionExercises.
  ///
  /// In ru, this message translates to:
  /// **'Упражнения'**
  String get searchSectionExercises;

  /// No description provided for @weekReviewTitle.
  ///
  /// In ru, this message translates to:
  /// **'Недельный обзор'**
  String get weekReviewTitle;

  /// No description provided for @weekReviewNotes.
  ///
  /// In ru, this message translates to:
  /// **'Записей'**
  String get weekReviewNotes;

  /// No description provided for @weekReviewQuestsDone.
  ///
  /// In ru, this message translates to:
  /// **'Квестов выполнено'**
  String get weekReviewQuestsDone;

  /// No description provided for @weekReviewQuestsMissed.
  ///
  /// In ru, this message translates to:
  /// **'Квестов пропущено'**
  String get weekReviewQuestsMissed;

  /// No description provided for @weekReviewPlan.
  ///
  /// In ru, this message translates to:
  /// **'План «Потока»'**
  String get weekReviewPlan;

  /// No description provided for @weekReviewActiveDays.
  ///
  /// In ru, this message translates to:
  /// **'Активных дней'**
  String get weekReviewActiveDays;

  /// No description provided for @weekReviewStreak.
  ///
  /// In ru, this message translates to:
  /// **'Серия активных дней'**
  String get weekReviewStreak;

  /// No description provided for @weekReviewVsPrevious.
  ///
  /// In ru, this message translates to:
  /// **'Справа — изменение к прошлой неделе'**
  String get weekReviewVsPrevious;

  /// No description provided for @weekReviewCopy.
  ///
  /// In ru, this message translates to:
  /// **'Копировать текстом'**
  String get weekReviewCopy;

  /// No description provided for @weekReviewCopied.
  ///
  /// In ru, this message translates to:
  /// **'Обзор скопирован'**
  String get weekReviewCopied;

  /// No description provided for @weekReviewPrev.
  ///
  /// In ru, this message translates to:
  /// **'Прошлая неделя'**
  String get weekReviewPrev;

  /// No description provided for @weekReviewNext.
  ///
  /// In ru, this message translates to:
  /// **'Следующая неделя'**
  String get weekReviewNext;

  /// No description provided for @questRepeat.
  ///
  /// In ru, this message translates to:
  /// **'Повтор'**
  String get questRepeat;

  /// No description provided for @questRepeatNone.
  ///
  /// In ru, this message translates to:
  /// **'Не повторять'**
  String get questRepeatNone;

  /// No description provided for @questRepeatDaily.
  ///
  /// In ru, this message translates to:
  /// **'Каждый день'**
  String get questRepeatDaily;

  /// No description provided for @questRepeatWeekly.
  ///
  /// In ru, this message translates to:
  /// **'Каждую неделю'**
  String get questRepeatWeekly;

  /// No description provided for @questRepeatMonthly.
  ///
  /// In ru, this message translates to:
  /// **'Каждый месяц'**
  String get questRepeatMonthly;

  /// No description provided for @questChecklistDue.
  ///
  /// In ru, this message translates to:
  /// **'Срок'**
  String get questChecklistDue;

  /// No description provided for @flowSubtasksDue.
  ///
  /// In ru, this message translates to:
  /// **'Подзадачи со сроком'**
  String get flowSubtasksDue;

  /// No description provided for @questBlockedBy.
  ///
  /// In ru, this message translates to:
  /// **'Зависит от'**
  String get questBlockedBy;

  /// No description provided for @questBlockedByNone.
  ///
  /// In ru, this message translates to:
  /// **'Ни от кого не зависит'**
  String get questBlockedByNone;

  /// No description provided for @questBlocks.
  ///
  /// In ru, this message translates to:
  /// **'Блокирует'**
  String get questBlocks;

  /// No description provided for @questBlockedByNoOptions.
  ///
  /// In ru, this message translates to:
  /// **'Нет других квестов для выбора'**
  String get questBlockedByNoOptions;

  /// No description provided for @questBlockedTitle.
  ///
  /// In ru, this message translates to:
  /// **'Квест ждёт другие'**
  String get questBlockedTitle;

  /// No description provided for @questBlockedMessage.
  ///
  /// In ru, this message translates to:
  /// **'Сначала нужно выполнить:'**
  String get questBlockedMessage;

  /// No description provided for @questAttachments.
  ///
  /// In ru, this message translates to:
  /// **'Вложения'**
  String get questAttachments;

  /// No description provided for @questAttachmentAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить файл'**
  String get questAttachmentAdd;

  /// No description provided for @questAttachmentError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось добавить файл'**
  String get questAttachmentError;

  /// No description provided for @questAttachmentMissing.
  ///
  /// In ru, this message translates to:
  /// **'Файла нет на этом телефоне'**
  String get questAttachmentMissing;

  /// No description provided for @tabInventory.
  ///
  /// In ru, this message translates to:
  /// **'Вещи'**
  String get tabInventory;

  /// No description provided for @dataInventory.
  ///
  /// In ru, this message translates to:
  /// **'Инвентарь'**
  String get dataInventory;

  /// No description provided for @logKindInventory.
  ///
  /// In ru, this message translates to:
  /// **'Вещь'**
  String get logKindInventory;

  /// No description provided for @inventorySearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск: название, бренд, I-7…'**
  String get inventorySearchHint;

  /// No description provided for @inventoryEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Вещей пока нет.\n\nНажмите «+», чтобы добавить первую.'**
  String get inventoryEmpty;

  /// No description provided for @inventoryNew.
  ///
  /// In ru, this message translates to:
  /// **'Новая вещь'**
  String get inventoryNew;

  /// No description provided for @inventoryName.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get inventoryName;

  /// No description provided for @inventoryBrand.
  ///
  /// In ru, this message translates to:
  /// **'Бренд'**
  String get inventoryBrand;

  /// No description provided for @inventorySize.
  ///
  /// In ru, this message translates to:
  /// **'Размер'**
  String get inventorySize;

  /// No description provided for @inventoryColor.
  ///
  /// In ru, this message translates to:
  /// **'Цвет'**
  String get inventoryColor;

  /// No description provided for @inventoryTags.
  ///
  /// In ru, this message translates to:
  /// **'Теги (через запятую)'**
  String get inventoryTags;

  /// No description provided for @inventoryNotes.
  ///
  /// In ru, this message translates to:
  /// **'Заметки'**
  String get inventoryNotes;

  /// No description provided for @inventoryLinks.
  ///
  /// In ru, this message translates to:
  /// **'Ссылки на покупку'**
  String get inventoryLinks;

  /// No description provided for @inventoryLinkHint.
  ///
  /// In ru, this message translates to:
  /// **'Ссылка (https://…)'**
  String get inventoryLinkHint;

  /// No description provided for @inventoryLinkError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть ссылку'**
  String get inventoryLinkError;

  /// No description provided for @inventoryDeleteTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить вещь?'**
  String get inventoryDeleteTitle;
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
      <String>['de', 'en', 'ru', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
