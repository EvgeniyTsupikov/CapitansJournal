# Архитектура CapitansJournal

Здесь описано, как устроен код: какие есть папки и файлы, что лежит в каждой и по каким правилам добавлять новое. **Если вы добавили, перенесли или удалили файл, обновите этот документ в том же PR.**

## Главная идея: папка на функцию

Код разложен **по функциям приложения**, а не по типу файлов. Всё, что относится к квестам (модели, хранение, экраны), лежит в `lib/features/quests/`. Чтобы изменить или переписать функцию, достаточно открыть её папку.

```
lib/
├── main.dart          # Точка входа: журнал ошибок, начальные тема и язык, runApp
├── app/               # Сборка приложения: MaterialApp, тема, язык, навигация
├── core/              # Общие инструменты без привязки к функциям
├── l10n/              # Переводы интерфейса (RU/EN/UK/DE)
└── features/          # Функции приложения, по папке на каждую
    └── <функция>/
        ├── models/    # Классы данных (Note, Quest…), toJson/fromJson
        ├── data/      # Хранение и обработка данных: база, репозитории, экспорт
        └── ui/        # Экраны и виджеты
```

Подпапки `models/`, `data/` и `ui/` заводятся, только когда в них что-то есть.

## Правила зависимостей

1. **`core/` не импортирует `features/` и `app/`.** Это общий фундамент, он ничего не знает о функциях.
2. **`models/` и `data/` не импортируют `ui/` и Flutter-виджеты** (`package:material_ui/material_ui.dart`). Логику и хранение можно тестировать без экранов.
3. **Функции зависят друг от друга только по необходимости и только «вниз»**: через модели и `data/` другой функции. Пример: корзина хранит `Note` из `features/notes/models/`. Экран одной функции может открыть экран другой. Это допустимо, но такие связи стоит держать на виду.
4. **`app/` собирает всё вместе** и может импортировать что угодно.
5. **Импорты только абсолютные**: `package:flutter_test_logger/...`, без `../`. Тогда при переносе файла не надо пересчитывать относительные пути.

## Дерево файлов

```
lib/
├── main.dart                                   # Точка входа
├── app/
│   ├── app.dart                                # MyApp: MaterialApp, тема, язык, сохранение выбора
│   ├── home_page.dart                          # Главный экран: собирает вкладки, меню «⋯», настройки
│   ├── route_observer.dart                     # Наблюдатель навигации (экраны узнают, что поверх них открылось/закрылось)
│   └── system_bars_inset.dart                  # Отступ от системной панели навигации для всех экранов сразу
├── core/
│   ├── debug/
│   │   ├── debug_log.dart                      # Журнал отладки: файл на телефоне, последние 500 строк
│   │   └── error_hooks.dart                    # Подключение журнала к ошибкам Flutter/платформы, строка о запуске
│   ├── storage/
│   │   ├── json_list_store.dart                # Список объектов одной JSON-строкой в SharedPreferences
│   │   ├── records_database.dart               # Интерфейс таблицы `records` и откуда взять базу
│   │   ├── db_list_store.dart                  # Список в SQLite с разовым переносом из JSON
│   │   └── write_queue.dart                    # Очередь записей: по порядку, flush() ждёт
│   └── utils/
│       └── date_format.dart                    # Ключ дня ГГГГ-ММ-ДД, форматы ДД.ММ.ГГГГ и ЧЧ:ММ
├── l10n/
│   ├── app_ru.arb, app_en.arb, app_uk.arb, app_de.arb  # Строки интерфейса; шаблон — app_ru.arb
│   └── app_localizations*.dart                 # Сгенерированы `flutter gen-l10n` (настройки в l10n.yaml), руками не править
└── features/
    ├── notes/                                  # Записи — главный экран
    │   ├── models/note.dart                    # Запись
    │   ├── data/journal_database.dart          # База SQLite (Drift): active_notes, app_metadata, records, day_facts; перенос записей из JSON
    │   ├── data/notes_repository.dart          # Хранилище записей для экранов; запасной режим на JSON
    │   ├── data/notes_controller.dart          # Состояние записей: добавить/править/перенести/в корзину/вернуть + «История»
    │   ├── data/notes_session_store.dart       # Черновик ввода, незаконченная правка, прокрутка, последняя вкладка и месяц календаря
    │   ├── ui/notes_tab.dart                   # Вкладка «Заметки»: поле ввода + дни
    │   ├── ui/day_section.dart                 # День: заголовок, записи, меню долгого нажатия
    │   ├── ui/note_dialogs.dart                # Диалоги: правка, удаление, дата, время, сведения о дне и «Итог дня»
    │   ├── ui/note_view_page.dart              # Запись целиком (из поиска и приёмов БАДа), подсветка, меню действий
    │   ├── ui/note_input.dart                  # Поле ввода новой записи
    │   ├── ui/capitalize_new_line_formatter.dart # Заглавная буква в начале каждой строки
    │   └── ui/launch_keyboard.dart             # Клавиатура при запуске и возврате из фона (mixin)
    ├── calendar/                               # Вкладка «Календарь»
    │   ├── data/calendar_notes.dart            # Записи по дням месяца, #команды, текст дня, запись локации, клетки сетки
    │   ├── data/calendar_view_mode.dart        # Вид: список или сетка (запоминается)
    │   ├── ui/calendar_view_page.dart          # Экран: месяц списком или сеткой, развёрнутые дни, прокрутка
    │   ├── ui/calendar_day_row.dart            # Заголовок таблицы и строка дня
    │   ├── ui/calendar_month_grid.dart         # Сетка месяца: недели с понедельника, метки записей, сегодня
    │   ├── ui/calendar_day_dialog.dart         # Окно дня из сетки: локация и записи
    │   ├── ui/calendar_day_menu.dart           # Меню долгого нажатия: правка, копирование, удаление
    │   └── ui/location_dialog.dart             # Выбор локации: страна → город → место или свой текст
    ├── archive/                                # Вкладка «Архив»: другой взгляд на те же данные
    │   ├── data/archive_notes.dart             # Дерево год → месяц → день, поиск по записям
    │   ├── data/archive_counters.dart          # Счётчики года и месяца: какие показывать и в каком порядке
    │   ├── ui/archive_page.dart                # Экран: выпадающий список разделов — «Всё», «Записи» (дерево, поиск), «Итоги», «Квесты», «БАДы»
    │   └── ui/quest_preview_dialog.dart        # Просмотр выполненного квеста (только чтение)
    ├── facts/                                  # Факты о днях — слой выводов над записями с происхождением
    │   ├── models/day_fact.dart                # Факт: значение, источник, уверенность, основания, статус
    │   ├── models/summary_period.dart          # Периоды итогов: день, неделя (ISO), месяц, год
    │   ├── data/facts_store.dart               # Загрузка, решения, локация дня (факт или #location из текста), итог дня
    │   ├── ui/period_summaries.dart            # Подпись периода, выбор периода, окно правки итога
    │   └── ui/fact_provenance.dart             # «Предположено правилами v1 · уверенность · по записям · ✓»
    ├── search/                                 # Поиск по записям (лупа в шапке)
    │   ├── data/note_search.dart               # Все слова, без регистра и «ё», места для подсветки, кусок текста
    │   └── ui/search_page.dart                 # Строка поиска, список, переход к записи
    ├── import/                                 # Импорт текстом и из ZIP экспорта → записи
    │   ├── data/text_import.dart               # Разбор: «ДД.ММ.ГГГГ» — день, «ЧЧ:ММ: текст» — запись
    │   ├── data/zip_import.dart                # ZIP: файлы дней обеих структур папок, копия пропускается
    │   ├── data/import_plan.dart               # Повторы (дата + время + текст), отчёт без текста записей
    │   ├── ui/import_plan_view.dart            # Общее: предпросмотр, «Импортировать», отчёт в системный журнал
    │   ├── ui/text_import_page.dart            # Экран: вставка текста
    │   └── ui/zip_import_page.dart             # Экран: что прочитано из архива
    ├── system_log/                             # Системный журнал: отчёты служебных операций (импорт, позже — другие)
    │   ├── data/system_log_store.dart          # События: вид, время, данные-отчёт; новые сверху, не больше 500
    │   └── ui/system_log_page.dart             # Настройки → Для разработчиков → «Системный журнал»
    ├── places/                                 # Вкладка «Локации»: города из текста записей → локация дня
    │   ├── data/gazetteer.dart                 # Словарь городов, начальные формы слов («Мюнхена» → «Мюнхен»)
    │   ├── data/place_detector.dart            # Города в тексте: после предлога, с заглавной буквы
    │   ├── data/place_route.dart               # Маршрут дня и его форматы («Германия: Мюнхен → Хоф»)
    │   ├── data/place_suggestions.dart         # Предположения по дням и принятые/скрытые решения
    │   ├── data/places_repository.dart         # Загрузка словаря и стран из ассетов, формат маршрута
    │   └── ui/places_page.dart                 # Экран: «Записать» / «Изменить» / «Скрыть»
    ├── flow/                                   # Вкладка «Поток» — план на день
    │   ├── models/flow_item.dart               # Пункт дня (рутина, рутина из комплекса, задача)
    │   ├── data/flow_store.dart                # Пункты по дням: добавить, отметить, порядок
    │   └── ui/flow_page.dart                   # Экран: день, прогресс, пункты, «+»
    ├── quests/                                 # Вкладка «Квесты»
    │   ├── models/quest.dart                   # Квест (folderId '' — без папки, теги)
    │   ├── models/quest_folder.dart            # Папка квестов (parentId — вложенность)
    │   ├── models/quest_checklist_item.dart    # Пункт чек-листа
    │   ├── data/quests_store.dart              # Папки и квесты: загрузка, сохранение, дерево папок, теги
    │   ├── data/quest_settings.dart            # Настройки квестов: что и в каком порядке показывать
    │   ├── ui/quest_settings_page.dart         # Экран «Настройки квестов»
    │   ├── ui/quest_dates.dart                 # Даты квестов в интерфейсе (срок, выполнен)
    │   ├── ui/quest_folder_picker.dart         # Выбор папки для переноса квеста
    │   ├── ui/quest_checklist_view.dart        # Подзадачи в карточке, вопрос «закрыть квест?»
    │   ├── ui/quests_page.dart                 # Вкладка: загрузка, первый экран = QuestFolderPage без папки
    │   ├── ui/quest_folder_page.dart           # Содержимое папки: вложенные папки, квесты, «+»
    │   └── ui/quest_edit_page.dart             # Редактор квеста
    ├── routines/                               # Рутины: библиотека для «Потока»
    │   ├── models/routine.dart                 # Папка (parentId), рутина (шаги), комплекс
    │   ├── data/routines_store.dart            # Папки, рутины, комплексы: хранение и изменения
    │   ├── ui/routine_library_page.dart        # Библиотека: «Комплексы», папки, рутины (и в Архиве)
    │   ├── ui/complexes_page.dart              # Комплексы и их редактор
    │   └── ui/routine_dialogs.dart             # Окна: текст, рутина, удаление, выбор рутин/комплекса
    ├── trash/                                  # Корзина (30 дней)
    │   ├── models/deleted_note.dart
    │   ├── data/trash_store.dart               # Список корзины, сохранение, очистка старше 30 дней
    │   └── ui/trash_page.dart
    ├── history/                                # Журнал действий с записями («История»)
    │   ├── models/action_log.dart
    │   ├── data/action_log_store.dart          # Журнал: новые сверху, не больше 1000
    │   └── ui/logs_page.dart
    ├── commands/                               # Команды вроде #location
    │   ├── models/command.dart
    │   ├── data/commands_store.dart            # Команды и значения по умолчанию
    │   └── ui/commands_page.dart
    ├── templates/                              # Шаблоны записей (экрана пока нет, данные хранятся)
    │   ├── models/template.dart
    │   └── data/templates_store.dart
    ├── onboarding/
    │   └── ui/welcome_dialog.dart              # Приветствие при первом запуске: язык и тема
    ├── home_widget/                            # Виджет «Введите заметку…» на главном экране Android
    │   └── data/home_widget_launch.dart        # Ссылка new-note, запуск/нажатия, «Добавить виджет?»
    ├── export/                                 # Импорт и экспорт: экспорт для Obsidian, резервная копия
    │   ├── data/markdown_export.dart           # Markdown для Obsidian + ZIP с копией данных
    │   ├── data/backup_data.dart               # Данные копии: настройки + актуальные списки из базы
    │   ├── data/export_period.dart             # Период экспорта: все / день / месяц / год / промежуток
    │   ├── data/text_export.dart               # Экспорт текстом в формате «Импорта текстом»
    │   ├── data/backup_restore.dart            # Восстановление из полной копии: только недостающее
    │   ├── data/data_category.dart             # Категории данных для галочек экспорта и восстановления
    │   ├── ui/restore_page.dart                # Что в копии и сколько нового по категориям (галочки), «Восстановить», отчёт
    │   ├── ui/text_export_page.dart            # Текст за период и кнопка «Копировать»
    │   ├── ui/export_period_picker.dart        # Выбор периода (диалоги)
    │   └── ui/export_page.dart                 # Меню «Импорт и экспорт»: период, структура папок, «Что экспортировать», сохранить/отправить ZIP, вход в «Импорт текстом»
    ├── supplements/                            # БАДы: справочник (Архив → «БАДы») и приёмы из записей
    │   ├── models/supplement.dart              # Категория и вещество: другие названия, доза по умолчанию
    │   ├── data/supplements_store.dart         # Справочник в базе (supplement_categories_json, supplements_json)
    │   ├── data/intake_matcher.dart            # Приёмы из текста записей: окончания, доза, единицы
    │   ├── ui/supplements_view.dart            # Архив → «БАДы»: категории, вещества, число приёмов
    │   ├── ui/supplement_dialogs.dart          # Окна категории и вещества
    │   ├── ui/supplement_details.dart          # Окно вещества, даты приёмов, запись целиком
    │   └── ui/take_supplements_sheet.dart      # «Принял БАД»: выбрать вещества — текст в поле ввода
    ├── security/                               # Блокировка ПИН-кодом
    │   ├── data/pin_hash.dart                  # PBKDF2-HMAC-SHA256, код восстановления
    │   ├── data/app_lock_store.dart            # Хеши, «Блокировать через», попытки и паузы (app_lock_*)
    │   ├── data/app_lock.dart                  # AppLock: когда блокировать, экран блокировки в навигаторе, «Быстрая запись»
    │   ├── data/biometric_auth.dart            # Отпечаток/лицо (local_auth): доступно ли, системное окно
    │   ├── data/secure_window.dart             # FLAG_SECURE и «свернуть» через канал captainsjournal/security
    │   ├── ui/lock_page.dart                   # Экран блокировки, «Забыли ПИН-код?», «Быстрая запись»
    │   ├── ui/pin_pad.dart                     # Точки и цифровая панель
    │   ├── ui/pin_verifier.dart                # Проверка ПИН-кода с паузами; VerifyPinPage для настроек
    │   ├── ui/pin_setup_page.dart              # Новый ПИН (дважды), окно кода восстановления
    │   └── ui/security_settings_page.dart      # Настройки → «Вход по ПИН-коду»
    ├── settings/
    │   ├── data/tab_settings.dart              # Порядок, видимость и вкладка по умолчанию
    │   ├── data/ui_preferences.dart            # Анимации вкл/выкл
    │   ├── data/notes_statistics.dart          # Сколько записей и дней — для статистики
    │   ├── ui/settings_page.dart               # Экран настроек
    │   ├── ui/tab_order_page.dart              # «Порядок вкладок»
    │   ├── ui/archive_counters_page.dart       # «Счётчики в архиве»: скрытие и порядок
    │   ├── ui/tab_names.dart                   # Названия вкладок на языке интерфейса
    │   └── ui/about_app_dialog.dart            # «О приложении»
    └── developers/                             # Раздел «Для разработчиков»
        └── ui/debug_log_page.dart              # Просмотр журнала отладки

test/                                           # Повторяет структуру lib/
├── app/app_test.dart                           # Запуск, приветствие, клавиатура
├── core/debug/debug_log_test.dart
├── features/<функция>/…_test.dart
├── l10n/app_localizations_test.dart            # Одинаковые ключи во всех ARB, множественное число
└── helpers/                                    # in_memory_notes.dart — база в памяти, localized_app.dart — MaterialApp с переводами
```

Вне `lib/`:

| Путь | Назначение |
|---|---|
| `android/` | Android-проект: сборка, подпись, бета-суффикс, виджет главного экрана (`NoteInputWidgetProvider.kt`, `res/layout/note_input_widget.xml`), канал блокировки в `MainActivity.kt` (`FlutterFragmentActivity` — для local_auth, темы AppCompat); `allowBackup=false` |
| `linux/`, `windows/`, `web/` | Остальные платформы (не поддерживаются, не собираются в CI) |
| `.github/workflows/` | `ci.yml` — проверки PR, `release.yml` — публикация релизов |
| `tool/release_notes.sh` | Достаёт раздел версии из `CHANGELOG.md` для текста релиза |
| `tool/build_places.py` | Собирает словарь городов `assets/places/` (GeoNames, CC BY 4.0) |
| `assets/places/` | Словарь городов (`cities.tsv.gz`) и названия стран (`countries.json`) для вкладки «Локации» |
| `.run/` | Конфигурация запуска для Android Studio |
| `.ai/` | Контекст, журнал и список идей/планов (`TODO_PLANNED.md`) для AI-ассистентов |
| `l10n.yaml` | Настройки генерации переводов из ARB |
| `CHANGELOG.md` | История версий для пользователей |
| `ARCHITECTURE.md` | Этот файл |

## Где хранятся данные

| Данные | Где | Код |
|---|---|---|
| Записи | SQLite, таблица `active_notes` | `features/notes/data/` |
| Корзина | SQLite, таблица `records`, коллекция `deleted_notes_json` | `features/trash/data/trash_store.dart` |
| Журнал действий | `records` / `action_logs_json` | `features/history/data/action_log_store.dart` |
| Команды, шаблоны | `records` / `commands_json`, `templates_json` | `features/commands/data/`, `features/templates/data/` |
| Черновик, незаконченная правка, прокрутка | SharedPreferences | `features/notes/data/notes_session_store.dart` |
| Вкладки | SharedPreferences (`tab_order`, `tab_visibility`, `default_tab`) | `features/settings/data/tab_settings.dart` |
| Квесты | `records` / `quests_json`, `quest_folders_json` | `features/quests/data/quests_store.dart` |
| Справочник БАДов | `records` / `supplement_categories_json`, `supplements_json` (приёмы не хранятся — находятся в тексте записей) | `features/supplements/data/` |
| Факты о днях (локация, итоги дня, недели, месяца, года) | SQLite, таблица `day_facts` | `features/facts/data/facts_store.dart` |
| Прочие настройки (тема, язык, анимации, клавиатура, приветствие, версия в заголовке, счётчики архива) | SharedPreferences | `app/app.dart`, `features/settings/data/ui_preferences.dart`, `notes/ui/launch_keyboard.dart`, `onboarding/` |
| Блокировка: хеши ПИН-кода и кода восстановления, «Блокировать через», отпечаток вкл/выкл, попытки | SharedPreferences (`app_lock_*`, не попадают в копию) | `features/security/data/app_lock_store.dart` |
| Системный журнал (отчёты импорта) | `records` / `system_log_json` | `features/system_log/data/system_log_store.dart` |
| Журнал отладки | файл `debug_log.txt` | `core/debug/debug_log.dart` |

Таблица `records` — общая для списков функций: строка на объект (`collection`, `position`, `data` = JSON объекта). Имя коллекции совпадает со старым ключом в SharedPreferences. Хранилища работают через `core/storage/db_list_store.dart` (записи квестов, рутин и «Потока» идут через очередь `core/storage/write_queue.dart` — строго по порядку, `flush()` ждёт их окончания): при первом обращении список один раз копируется из JSON в базу (отметки `records_migrated:<ключ>` и `records_saved:<ключ>` в `app_metadata`), сам JSON не удаляется. Если базы нет (запасной режим записей) или чтение из неё упало — до перезапуска используется старый JSON. База подключается в `main.dart` через `RecordsDatabase.provider`.

### Слои данных

Данные лежат слоями, каждый следующий ссылается на предыдущий и не меняет его:

1. **Записи** (`active_notes`) — ваш текст. Меняете только вы; автоматика их не трогает.
2. **Факты о днях** (`day_facts`) — выводы над записями: пока локация дня, дальше — другие виды. У факта есть происхождение: кто сделал (`source`: вы, правила, ИИ; `source_detail` — версия правил или модель), уверенность (`confidence`, 0–1, у ваших фактов пусто), основания (`evidence`: id записей и найденные фразы), состояние (`status`: предложен, подтверждён, исправлен, отклонён) и время решения. Факты не изменяются и не удаляются: новое решение — новый факт со ссылкой на прежний (`supersedes`). Локация дня — последний принятый факт; если его нет, берётся `#location:`, который вы написали в тексте записи (в базу он не копируется). Приложение `#location:` в текст больше не пишет.
3. **Сводки** (план) — сводки дня и месяца для ИИ-помощника, тоже со ссылками на факты и записи и с происхождением.

## Как связаны части главного экрана

`HomePage` (`app/home_page.dart`) создаёт хранилища (`ActionLogStore`, `TrashStore`, `CommandsStore`, `TemplatesStore`, `NotesSessionStore`) и `NotesController`, подписывается на их изменения и передаёт данные вкладкам и экранам меню. Логика записей живёт в `NotesController`, диалоги возвращают ответ, а экран решает, что с ним делать. Хранилища — `ChangeNotifier` из Flutter, без сторонних библиотек.

## Material и Cupertino

С Flutter 3.47 виджеты Material и Cupertino — отдельные пакеты. Импортируйте `package:material_ui/material_ui.dart` (не `package:flutter/material.dart`); `GlobalCupertinoLocalizations` — из `package:cupertino_ui/cupertino_ui.dart`. Сгенерированные `lib/l10n/app_localizations*.dart` исключены из анализа: их список делегатов устаревший, но приложение берёт делегаты из `app/app.dart`. `flutter analyze` должен проходить без замечаний.

## Как добавить новую функцию

1. Создайте папку `lib/features/<имя>/`, внутри по необходимости `models/`, `data/`, `ui/`.
2. Модели и хранение пишите без виджетов, экраны кладите в `ui/`.
3. Строки интерфейса добавьте во все 4 файла `lib/l10n/app_*.arb` и выполните `flutter gen-l10n`.
4. Тесты кладите в `test/features/<имя>/`.
5. Добавьте функцию в дерево выше и в таблицу данных, если она что-то хранит.
6. Запишите изменение в `CHANGELOG.md` (раздел `[Unreleased]`) и `.ai/CHANGELOG_AI.md`.

## Экран и системные панели

На Android 15+ приложение рисуется под системными панелями. Чтобы низ экрана (последняя кнопка, пункт списка) не уходил под панель навигации, весь навигатор обёрнут в `SystemBarsInset` (`app/system_bars_inset.dart`, подключён в `MaterialApp.builder`). Новым экранам ничего делать не нужно: свой `SafeArea` снизу не требуется. Проверка — `test/app/system_bars_inset_test.dart`.

## Известный долг

Над этим идёт работа, описанная структура — целевая:

- Технические имена `flutter_test_logger` (Dart-пакет) и `com.example.flutter_test_logger` (namespace Android) оставлены специально: от них не зависит ID приложения, а переименование задело бы весь код.
