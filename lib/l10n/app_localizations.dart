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
  /// **'Captain\'s Journal'**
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
  /// **'Экспорт и резервная копия'**
  String get exportMenu;

  /// No description provided for @exportMenuSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Obsidian, ZIP-архив со всеми данными'**
  String get exportMenuSubtitle;

  /// No description provided for @exportMarkdown.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт в Markdown (Obsidian)'**
  String get exportMarkdown;

  /// No description provided for @exportMarkdownSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'ZIP: файл на каждый день и полная резервная копия'**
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
  /// **'Добавьте виджет вручную: долгое нажатие на главном экране → Виджеты → Captain’s Journal'**
  String get addWidgetManual;

  /// No description provided for @keyboardOnLaunchSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Сразу ставить курсор в поле новой записи, чтобы можно было писать'**
  String get keyboardOnLaunchSubtitle;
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
