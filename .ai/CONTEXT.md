# AI Assistant Context

Этот файл — точка входа для AI-ассистентов, работающих с репозиторием **EvgeniyTsupikov/CapitansJournal**.

## Начало работы

Перед любой задачей необходимо:

1. Прочитать этот файл, `.ai/TODO_PLANNED.md` (идеи и планы с датами), `.ai/CHANGELOG_AI.md` и остальные файлы в `.ai/`.
2. **Прочитать [`ARCHITECTURE.md`](../ARCHITECTURE.md)** — структуру папок и файлов, правила зависимостей и порядок добавления функций. Сверяться с ним, когда решаете, куда положить новый код. Если файлы добавлены, перенесены или удалены — обновить `ARCHITECTURE.md` в том же изменении.
3. Точечно изучить только файлы проекта, напрямую относящиеся к задаче.
4. Если в ходе работы появилось новое правило или договорённость по репозиторию, записать его в этот файл (и отметить в журнале).

## Правила изменений

- Писать чистый, понятный и поддерживаемый код.
- Предпочитать стандартные средства языка/фреймворка и уже используемые зависимости.
- Не добавлять новую зависимость, если задача надёжно решается имеющимися средствами. Если зависимость всё же необходима, кратко обосновать выбор в журнале изменений.
- Минимизировать область изменений, не рефакторить сторонний код без явного запроса.
- Код раскладывать по функциям (`lib/features/<функция>/models|data|ui`), общий — в `lib/core/`, сборку приложения — в `lib/app/`. Импорты только абсолютные (`package:flutter_test_logger/...`). Подробности — в `ARCHITECTURE.md`.
- Рефакторинг не меняет поведение: никаких новых функций и правок интерфейса в том же PR; найденные по пути баги — отдельными коммитами с пометкой в описании.
- Не нарушать существующее поведение и учитывать пограничные случаи и ошибки.
- Строки интерфейса — только через переводы: ключ во всех 4 файлах `lib/l10n/app_{ru,en,uk,de}.arb`, затем `flutter gen-l10n`; в коде `AppLocalizations.of(context)!.ключ`. Не писать строки прямо в экранах и не ветвиться по `isEnglish`. Сгенерированные `app_localizations*.dart` руками не править.
- После любого изменения проекта обновлять `.ai/CHANGELOG_AI.md`.
- Идеи и планы пользователя вести в `.ai/TODO_PLANNED.md`: новая идея — сразу туда с датой внесения; при старте работы — дата «Начато», по завершении — «Готово» (и перенос в «Сделано»). Пункты не удалять. Не начинать то, что в статусе «Предложено», без слова пользователя.
- Ветки: `main` — стабильная, `beta` — тестовая. Новые функции по умолчанию идут PR в `beta`; в `main` — через PR `beta` → `main`. Бета собирается как отдельное приложение (`CJ_BETA=true` → `applicationIdSuffix ".beta"`, название «β CapitansJournal»), поэтому у неё свои данные.
- Если изменение заметно пользователю или важно для релиза, добавить пункт в раздел `## [Unreleased]` файла `CHANGELOG.md` (подразделы «Добавлено», «Изменено», «Исправлено», «Удалено»). Версию и тег не ставить без явного запроса.

## Принципы продукта

- Всё хранится локально; приложение само не обращается к сети. Открыть ссылку в браузере по нажатию пользователя — допустимо.
- Итоги (дня, недели, месяца, года) сейчас пишет пользователь вручную.
- ИИ для итогов — только как опция в будущем. По умолчанию — модель на своём железе (на телефоне или на ПК/ноутбуке пользователя). Отправка записей в облачный сервис — только после явного предупреждения о рисках и согласия пользователя; по умолчанию выключено.
- Хранилище: активные записи — SQLite (Drift, таблица `active_notes`), экраны ходят через `NotesRepository` (`lib/features/notes/data/notes_repository.dart`, общий `NotesRepository.instance`; в тестах подменяется базой в памяти, `test/helpers/in_memory_notes.dart`). Перенос из `notes_json` — один раз, маркер в `app_metadata`; JSON не удаляется. Если база не открылась — «старый режим» на `notes_json`. В интерфейсе `Note.createdAt` = время записи (`entry_at`), реальный момент создания хранится в базе отдельно. Корзина, журнал, квесты, шаблоны, команды — та же база, таблица `records` (строка на объект, коллекция = старый ключ SharedPreferences), через `core/storage/db_list_store.dart`: разовый перенос из JSON, JSON не удаляется, без базы — запасной режим на JSON. В тестах база в памяти подключается `useInMemoryNotes()` (ставит и `RecordsDatabase.provider`).
- Шифрование: файл `capitans_journal.sqlite` — SQLCipher (хук `sqlite3` в `pubspec.yaml`), ключ 32 байта в Android Keystore (`core/storage/db_key_store.dart`). Открытие и конвертация — `notes/data/{journal_database_opener,database_encryption}.dart`; настройка `db_encryption_enabled` (применяется при старте), фактическое состояние — `DatabaseEncryption.active`. Ключ потерян → ошибка, файл не трогается. При активном шифровании `NotesRepository._purgePlainCopies` удаляет из SharedPreferences JSON-копии только тех данных, у которых есть отметка миграции. ZIP-экспорт: необязательный пароль (AES, `ZipEncoder(password:)`); импорт — `ZipPasswordException`.

## Секреты

- Не коммитить ключи SSH, keystore, `key.properties`, токены, пароли и `.env`-файлы — ни в код, ни в журнал.
- Перед коммитом проверять `git status` и не использовать вслепую `git add .`.
- Лицензия — GNU AGPL-3.0 (для всего, что выйдет после 1.5.0-beta.7; эта и прежние версии — MIT). Новые зависимости — только совместимые с AGPL-3.0 (MIT, BSD, Apache-2.0, MPL-2.0, LGPL, GPL-3.0/AGPL-3.0).
- Коммиты и описания PR от ИИ-ассистентов: перед служебными строками (`Co-Authored-By`, `Claude-Session` и т. п.) — строка «Под руководством и управлением EvgeniyTsupikov <https://evgeniy-tsupikov.com/>». Поля `author`/`committer` в git — технические («кто внёс изменение»), правообладатель проекта — Evgeniy Tsupikov.
- Секреты для CI хранить только в GitHub Secrets.

## Гигиена журнала

- Время записи — текущее время по Берлину (Europe/Berlin) в формате `ГГГГ-ММ-ДД ЧЧ:MM CET` (летом `CEST`). Получить его: `TZ=Europe/Berlin date '+%Y-%m-%d %H:%M %Z'` (bash) или `[System.TimeZoneInfo]::ConvertTimeBySystemTimeZoneId((Get-Date), 'W. Europe Standard Time').ToString('yyyy-MM-dd HH:mm')` (PowerShell).
- Если доступа к часам нет, взять время своего коммита в Europe/Berlin; не писать «время не предоставлено».
- Не записывать секреты, ключи, пароли, токены, личные данные или пользовательский контент.
- При обновлении этого файла отметить изменение в журнале.

## Основные файлы репозитория

- `README.md` — описание проекта.
- `pubspec.yaml` — зависимости и метаданные Flutter-проекта.
- `analysis_options.yaml` — правила статического анализа Dart.
- `ARCHITECTURE.md` — структура кода: дерево `lib/`, назначение файлов, правила зависимостей, где хранятся данные.
- `lib/` — основной код приложения (по функциям, см. `ARCHITECTURE.md`).
- Журнал отладки — `lib/core/debug/debug_log.dart` (`DebugLog.instance`): файл `debug_log.txt` в каталоге поддержки приложения, последние 500 строк; ошибки Flutter/платформы подключаются в `lib/core/debug/error_hooks.dart`. Страница — `lib/features/developers/ui/debug_log_page.dart` (Настройки → «Для разработчиков»). Текст записей пользователя в журнал не писать.
- `test/` — тесты.
- `CHANGELOG.md` — пользовательская история версий (Keep a Changelog, SemVer).
- `dev.notes` — заметки разработчика о реализованных функциях.
- `.github/workflows/release.yml` — публикация GitHub Release: кнопкой Run workflow с `main` (стабильная `X.Y.Z`) или с `beta` (pre-release `X.Y.Z-beta.N`), либо по тегу; порядок выпуска описан в README, раздел «Релизы».
- `lib/features/export/data/markdown_export.dart` — экспорт записей в Markdown (файл на день для Obsidian) и ZIP с полной копией SharedPreferences; меню `lib/features/export/ui/export_page.dart` (Настройки → Данные → «Импорт и экспорт»). Период экспорта — `lib/features/export/data/export_period.dart`: при «Все записи» ZIP с полной копией, за период — только файлы дней. «Экспорт текстом» — `text_export.dart` / `text_export_page.dart`. Импорт: текстом (`import/ui/text_import_page.dart`) и из ZIP (`import/data/zip_import.dart`, `import/ui/zip_import_page.dart`), общий предпросмотр и отчёт — `import/ui/import_plan_view.dart`. Восстановление из полной копии — `export/data/backup_restore.dart` (`RestorePlan`: только добавляет недостающее) и `export/ui/restore_page.dart`; после него `core/storage/data_restored.dart` (`dataRestored`) заставляет открытые экраны перечитать списки.
- `android/app/src/main/kotlin/.../NoteInputWidgetProvider.kt`, `res/layout/note_input_widget.xml`, `res/xml/note_input_widget_info.xml` — виджет главного экрана «поле ввода»; нажатие открывает `captainsjournal://new-note`, обработка в `HomePage` (`lib/app/home_page.dart`) через `home_widget`.
- Блокировка ПИН-кодом — `lib/features/security/`: `AppLock.instance` (загружается в `main.dart`, экран блокировки — верхний маршрут навигатора `MaterialApp.navigatorKey`, при запуске — через `onGenerateInitialRoutes`); выход в выбор файла/«Поделиться» оборачивать в `AppLock.instance.whileAway`, окна при запуске — после `whenUnlocked()`. Отпечаток/лицо — `security/data/biometric_auth.dart` (local_auth, только биометрия), включается в настройках по желанию; `MainActivity` — `FlutterFragmentActivity`, темы — AppCompat. Ключи `app_lock_*` не попадают в копию и не восстанавливаются.
- БАДы — `lib/features/supplements/`: справочник в `records` (`SupplementsStore`, один экземпляр в `HomePage`, передаётся в `ArchivePage`); приёмы не хранятся, а каждый раз находятся в тексте записей (`IntakeMatcher`). Восстановление из копии — разделы `supplementCategories`, `supplements`. Нажатие на вещество — `showSupplementDetails` (окно → `SupplementIntakesPage` → `NoteViewPage`), долгое нажатие — правка.
- Поиск — `lib/features/search/` (`searchNotes`, `SearchPage`, лупа в шапке `HomePage`); запись целиком — `notes/ui/note_view_page.dart` (с `NotesController` обновляется после правки). В «Архиве» свой поиск (`archive/data/archive_notes.dart`) остаётся.
- Итог дня — факт `FactKind.summary` (`{'text': …}`, история через `supersedes`), `FactsStore.daySummary` / `setDaySummary`; окно ⓘ — `showDayInfoDialog`; в Obsidian — раздел перед записями (только структура «одна папка»).
- Итоги недели, месяца и года — факты `summary_week` / `summary_month` / `summary_year` о первом дне периода (`SummaryPeriod` в `facts/models/summary_period.dart`); `FactsStore.summaryOf` / `summaries` / `setSummary`; UI — `facts/ui/period_summaries.dart`; экспорт — `CapitansJournal/summaries/*.md`, импорт из ZIP их пропускает.
- «Архив» — выпадающий список разделов (`archive_section` в prefs): «Всё», «Записи», «Итоги», «Квесты», «БАДы».
- Квесты: `QuestFolder.parentId` (null — первый экран; пропавший родитель — тоже первый экран), `Quest.folderId == Quest.rootFolderId` ('') — квест без папки, `Quest.tags` (json `tags`, пустые не пишутся). `Quest.number` — уникальный номер (`code` = «Q-N»): выдаёт `QuestsStore` (`_takeNumber`, последний — в prefs `quest_last_number`, не повторяется), при загрузке `_ensureNumbers` нумерует старые (по `createdAt`) и повторы. Один экран `QuestFolderPage(store, folder?)` и для первого экрана, и для папки; правки сразу в `QuestsStore` (`addQuest/updateQuest/deleteQuest`, `addFolder(parentId:)`, `moveFolderIn`). Восстановление: папка совпадает по имени внутри того же (уже сопоставленного) родителя. «Настройки квестов» — `QuestSettings` (prefs `quest_settings`, JSON; `arrange()` фильтрует и сортирует квесты папки), передаётся из `QuestsPage` в `QuestFolderPage(settings:)`; кнопка `quest_settings` внизу слева, «+» — `quest_add`. Срок — `Quest.dueDate` (только день, json `dueDate` = «ГГГГ-ММ-ДД», без часового пояса; `isOverdue/isDueToday`). `Quest.completedAt` ставит и снимает только `QuestsStore` (`_stampCompletion` в `addQuest/updateQuest`); у квестов, выполненных до появления поля, остаётся null. `copyWith` для `dueDate`/`completedAt` принимает функцию (`() => null` — очистить). Перенос квеста — `QuestsStore.moveQuest(id, folderId)` (несуществующая папка — ничего), выбор папки — `pickQuestFolder` (ключи `quest_folder_option_<id|root>`); в редакторе строка «Папка» (`quest_folder`) есть, только если передан `store`. Подзадачи = `Quest.checklist`: в карточке `QuestCardChecklist` (ключи `quest_progress_<id>`, `quest_step_<itemId>`), после последнего пункта — `askCompleteQuest` (`justFinishedChecklist`); в редакторе поле `quest_checklist_new` и `ReorderableListView` с ручками `quest_checklist_drag_<itemId>`. Зачёркивание в карточке — только у выполненного квеста. Перенос папки — `QuestsStore.moveFolderTo(id, parentId)` (проверка `canMoveFolder`: не в себя и не во вложенные; встаёт последней среди новых соседей); `questCount`/`completedCount` считают с вложенными папками.
- «Поток» (вкладка `flow`) и рутины: `RoutinesStore` (`routine_folders_json`, `routines_json`, `routine_complexes_json`) и `FlowStore` (`flow_items_json`) — общие экземпляры в `home_page`, передаются во `FlowPage` и `ArchivePage` (раздел «Рутины» = `RoutineLibraryPage(embedded: true)`). `FlowItem` копирует название и шаги рутины — прошлые дни не меняются. В копии — категория `DataCategory.routines`; `export_categories_known` помнит, какие категории были при сохранении выбора, новые выбираются сами. `FlowItem.collapsed` — свёрнуты ли шаги (пишется в JSON только `true`); шаги — в `subtitle` у `ListTile`, а не отдельным виджетом под ним: смена структуры элемента `ReorderableListView` ломала дерево отрисовки в тестах. На будущее: синхронизация с Google Календарём.
- «Не приём» — `Supplement.notIntakes` (ключи записей `intakeNoteKey`: id или `at:<entryAt ms>`); `IntakeMatcher` отдаёт все упоминания с `notIntake`, считать — `countedIntakes`.
- Категории данных — `lib/features/export/data/data_category.dart`: `DataCategory`, `filterBackup` (экспорт, выбор в prefs `export_categories`), `RestorePlan.apply(only:)` (восстановление). Новый список в копии — добавить его ключ в `_keyCategories`, иначе он попадает только в копию «всего».
- `tool/release_notes.sh` — извлекает раздел версии из `CHANGELOG.md`.
- Платформенные каталоги: `android/`, `linux/`, `windows/`, `web/`.

## Другие файлы `.ai/`

- `.ai/CHANGELOG_AI.md` — обязательный журнал изменений AI-агентов.
- `.ai/TODO_PLANNED.md` — идеи и планы с датами внесения и работы (очередь, дальний ящик, сделанное). Читать в начале каждой задачи.
- Словарь сленга БАДов: `SlangEntry` (`supplements/models/slang_entry.dart`), хранится в `SupplementsStore.slang` (`supplement_slang_json`, раздел восстановления `supplementSlang`); `IntakeMatcher(catalog, slang:)` — сленг вещества как ещё одно название, короткое (`isShortSlang`, ≤2 знака) — только рядом с дозой с единицей или словом приёма во фразе (`intakeWords` + свои). Экран — `SlangPage`.
- Упражнения (`lib/features/exercises`): `ExercisesStore` (`exercises_json`, категория копии — `routines`, раздел восстановления `exercises`) — общий экземпляр в `home_page`, передаётся в `FlowStore` (имена упражнений рутины копируются в шаги пункта), `FlowPage`, `ArchivePage` (раздел «Упражнения» = `ExercisesPage`) и `RoutineLibraryPage`. `Routine.exerciseIds` — ссылки; `RoutinesStore.dropExercise` убирает удалённое. `FlowItem.exerciseId` — упражнение отдельным пунктом (не задача). Теги — `parseExerciseTags`.
- Журнал действий (`ActionLogStore`, экран `LogsPage`) пишут не только заметки: `QuestsStore`, `RoutinesStore` и `FlowStore` принимают `history` и пишут `create`/`edit`/`complete`/`uncomplete`/`delete`, в `metadata` — `kind` (`quest`/`task`/`routine`) и `id`. Правка квеста отличается от галочки сравнением полей без `isCompleted`/`completedAt`/`updatedAt`. Сворачивание шагов и перестановки не пишутся.
- Записи `QuestsStore`, `RoutinesStore`, `FlowStore` идут через `WriteQueue` (`core/storage/write_queue.dart`): по порядку, копия списка на момент правки; `flush()` ждёт всех записей. В тестах «сохранили — перечитали» ждать `await store.flush()` (в виджет-тестах — внутри `runAsync`), а не фиксированную задержку; экрану квестов в тестах передавать своё хранилище (`QuestsPage(store: store)`), чтобы его можно было дождаться.
