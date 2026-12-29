# Журнал изменений AI-ассистентов

Записи добавляются в хронологическом порядке, новая запись — сверху.

## 2026-12-29 — «Инвентарь» (вкладка `inventory`)
- `features/inventory`: `InventoryItem` (код I-n), `InventoryStore` (`inventory_json`, номер = max+1), `InventoryPage`/`InventoryEditPage`. Вкладка в `TabSettings.allTabs`/`tabName`/`HomePage`; `DataCategory.inventory` + `RestoreSection.inventory`; вид журнала `inventory`. Тесты: `test/features/inventory/inventory_test.dart`. Не сделано: фото вещей, связь с квестами/продуктами.

## 2026-12-29 — Квесты 2.0: вложения (4/4)
- `QuestAttachment` (`file` в `quest_photos`, `name`), `Quest.attachments` (JSON `attachments`), блок `quest_attachment_add/_<file>/remove_<file>` в редакторе, открытие через `SharePlus` с временной копией; `QuestsStore.deleteQuest` стирает файлы. Без новых зависимостей. Не проверено на устройстве: выбор файла и открытие в просмотрщике.

## 2026-12-29 — Квесты 2.0: связи (3/4)
- `Quest.blockedBy` (JSON `blockedBy`), `QuestsStore.unfinishedBlockers/dependentsOf/canBlock` (запрет колец), строка `quest_blocked_by` в редакторе, значок `quest_blocked_<id>` и `askCompleteDespiteBlockers` в списке. Тест: `quest_blockers_test.dart`.

## 2026-12-29 — Квесты 2.0: сроки подзадач (2/4)
- `QuestChecklistItem.dueDate` (JSON `dueDate`, `isOverdue`), меню `quest_checklist_due_<id>` в редакторе, `TodayQuests.subtasks` и блок `today_subtasks` в «Потоке». Тесты: `quest_repeat_test.dart`, `today_quests_test.dart`.

## 2026-12-29 — Файл идей и планов
- Добавлен `.ai/TODO_PLANNED.md` (идеи и планы с датами внесения/начала/готовности): «Инвентарь» (следующая фича, утверждено), «Продукты и блюда» (дальний ящик, ИИ-поддержка меню по наличию продуктов), идеи Garmin/PocketBook/e2e, сделанное. `CONTEXT.md`: файл в обязательном чтении и правило ведения; `ARCHITECTURE.md` — строка про `.ai/`.

## 2026-12-24 — Квесты 2.0: повторы (1/4)
- `QuestRepeat`, `nextQuestDue`, `Quest.repeat`; `QuestsStore._nextInstance` (создаёт следующий при переходе в «выполнен»); `quest_repeat_menu` в `QuestEditPage`. Дальше: срок подзадач, связи «блокирует/зависит», вложения.

## 2026-12-14 — Недельный обзор
- `review/data/week_review.dart` (`WeekReview.compute`, `weekStartOf`), `review/ui/week_review_page.dart` (ключи `review_prev/next/label/copy`), пункт меню `week_review` в `HomePage`. Экспорт — копирование текстом; отдельного файла в ZIP пока нет.

## 2026-12-14 — «Поток»: подзадачи
- `FlowPage._subtasks` (сделано/всего по `checklist` квеста), ключи `flow_subtasks_count_<i>` и `flow_subtasks_<i>` (жёлтый «i» → `_showDetails`).

## 2026-12-14 — Единый поиск
- `search/data/global_search.dart` (`searchRoutines`, `searchExercises`), `SearchPage` принимает `quests/routines/exercises` (блоки `search_quests/_routines/_exercises`); квесты — через `searchQuests`. Подсказка `searchHintAll`. Тест экрана: запись квестов/рутин — внутри `tester.runAsync` (иначе in-memory база виснет под fake async).

## 2026-12-14 — «Сегодня» в «Потоке»
- `flow/data/today_quests.dart` (`TodayQuests.of`: просроченные и срок сегодня без квестов, уже стоящих в плане); `FlowPage._todaySection` (`flow_today_section`, `today_overdue`, `today_due`, `today_check_<id>`). БАДы и быстрый ввод в блок пока не входят: быстрый ввод уже есть — «+» → «Задача».

## 2026-12-14 — Надёжность данных: автокопия, проверка базы
- `export/data/auto_backup.dart` (`AutoBackup`: раз в 7 дней, папка из `auto_backup_dir`, запасная — папка приложения, `prune` оставляет 4, запись через `.tmp`), `export/ui/auto_backup_section.dart` на экране экспорта, запуск из `HomePage._maintainData`.
- `JournalDatabase.integrityProblems()`; `SystemEventKind.integrityCheck`; диалог `integrity_dialog`. `RestorePage`: `restore_quests_warning`.
- Ограничение: `FilePicker.getDirectoryPath` на Android 11+ часто даёт путь, в который нельзя писать, — тогда копия уходит в папку приложения (сообщение пользователю). Не проверено на устройстве.

## 2026-12-14 — Релиз 1.6.0
- Версия `1.6.0+32`, CHANGELOG `[Unreleased]` → `[1.6.0]`, README. В релиз вошли: фото в квестах, перестановка вкладок зажатием, шапки дней и гайд, плавность вкладок, даты и подробности квестов, CI (отмена прогонов, arm64, повтор при 429), два APK в релизе.

## 2026-12-13 — «Поток»: раскладка шапок дней; гайд
- `FlowPage`: `CustomScrollView` (`SliverReorderableList` + `SliverFillRemaining`) — `FlowDayEdge` «Следующий день» внизу экрана; верхняя шапка убрана (жест протяжки остался). `FlowDayEdge` вынесен в `flow/ui/flow_day_edge.dart`.
- `GuidePage` (`onboarding/ui/guide_page.dart`, флаг `guide_shown`): после приветствия при первом запуске (`showWelcomeOnFirstLaunch` теперь возвращает bool) и из настроек (`guide_tile`).

## 2026-12-13 — Подробности квеста/элемента «Потока»
- `showQuestPreview(..., onEdit:)` — кнопка «Править» (`quest_preview_edit`). Архив: кнопки `archive_quest_info_<id>`/`archive_quest_edit_<id>`. «Поток»: пункт `flow_details` → `_showDetails` (карточка квеста или `showFlowItemInfo` из `flow/ui/flow_item_info.dart`).

## 2026-12-13 — Даты квестов; активные квесты в архиве
- `showQuestPreview`: статус (выполнен/«Активен») и «Создан {date}»; `QuestEditPage`: строка `quest_dates_info` (создан · завершён).
- Архив → «Квесты» (`_questsView`): все квесты, активные перед выполненными; ключ `archiveNoQuests` вместо `archiveNoCompletedQuests`.

## 2026-12-13 — Плавность вкладок
- `KeepAliveTab` (`app/keep_alive_tab.dart`) оборачивает вкладки в `TabBarView`; после возврата из настроек вкладки пересобираются (`_tabsEpoch`, ключ `<id>-<epoch>`).
- `QuestsPage`/`ArchivePage` вызывают `load()` только если общее `QuestsStore` ещё не загружено (`isLoaded`); данные обновляются через слушателей.
- `NotesController.groupedByDay()` кэшируется до `notifyListeners()`; возвращаемую карту менять нельзя.

## 2026-12-13 — Перетаскивание вкладок без меню
- Окно `_reorderTabsDialog` убрано: `GestureDetector` на каждой `Tab` (долгое нажатие + движение) вызывает `_dragTabTo` — вкладки меняются местами, когда палец пересёк середину соседней; порядок сохраняется сразу (`_applyTabOrder`). Ограничение: панель вкладок при перетаскивании сама не прокручивается.

## 2026-12-13 — «Поток»: шапки соседних дней; анимации в «Интерфейс»
- `FlowPage`: `_dayEdge` (header/footer списка, ключи `flow_prev_edge`/`flow_next_edge`), `_onScroll` — протяжка за край ≥72 px при касании листает день (инерция не считается).
- Переключатель анимаций (`animations_switch`) перенесён в раздел «Интерфейс»; отдельная секция убрана.

## 2026-12-13 — Порядок вкладок долгим нажатием
- `TabSettings.longPressReorder` (pref `tab_long_press_reorder`, по умолчанию вкл.), `reorderVisible` (скрытые вкладки остаются на местах). Переключатель `tab_long_press_switch` в `TabOrderSettingsPage`; окно `_reorderTabsDialog` в `home_page.dart` (долгое нажатие на `Tab`, ключи `tab_<id>`).

## 2026-12-13 — Фото в квестах; CI
- `QuestPhotos` (`quests/data/quest_photos.dart`): файлы в `quest_photos/`, `.enc` = AES-256-GCM (пакет `cryptography`, Apache-2.0), ключ в Keystore (`quest_photos_key`). Чтение — по расширению, поэтому переключатель `encryptPhotos` касается только новых фото.
- `Quest.photos` (имена файлов), блок «Фото» в `QuestEditPage`, просмотр `QuestPhotoViewer`; фото в резервные копии не входят.
- CI: `concurrency` с отменой только для PR, arm64 на пушах, повтор сборок при 429.

## 2026-12-13 23:30 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** релиз 1.5.1 (версия, CHANGELOG, README). Задачи «Потока» стали квестами: `FlowItem.questId`, `QuestsStore.ensureFlowFolder/isLoaded`, `FlowStore.addTask/migrateTasks/titleOf/isDone`, диалог быстрой задачи с «Расширенными настройками», общий `QuestsStore` в `HomePage`.
- **Затронутые файлы:** `pubspec.yaml`, `CHANGELOG.md`, `README.md`, `lib/features/flow/…`, `lib/features/quests/data/quests_store.dart`, `lib/app/home_page.dart`, l10n, `test/features/flow/flow_tasks_as_quests_test.dart`
- **Проблемы, попытки и решения:** задача и квест — одно и то же (решение Мастера Евгения): отметка и название живут в квесте, пункт дня — ссылка. Ключи диалога (`ask_text_field`, `ask_text_save`) сохранены, чтобы не ломать тесты.

## 2026-12-13 22:50 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** `lib/features/stats/` — `computeDayStats` (серии, доля, окно 30 дней), `DayStatsView`, `RoutineStatsPage`; подключено к меню рутины и окну вещества.
- **Затронутые файлы:** `lib/features/stats/…`, `routines/ui/routine_library_page.dart`, `supplements/ui/supplement_details.dart`, l10n, `test/features/stats/day_stats_test.dart`
- **Проблемы, попытки и решения:** график — простая полоса из ячеек без новых зависимостей. Для БАДов процента нет (плана приёма нет) — показано число дней.

## 2026-12-13 22:10 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** `Exercise.results` (`ExerciseResult`), `ExercisesStore.addResult/removeResult`, `exerciseProgress`, пункт меню и история в карточке.
- **Затронутые файлы:** `lib/features/exercises/{models,data,ui}/…`, l10n, `test/features/exercises/exercise_results_test.dart`
- **Проблемы, попытки и решения:** нет. Результат за тот же день заменяется, а не дублируется.

## 2026-12-13 21:40 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** `Routine.weekdays`, `FlowStore.applySchedule` (отметки «день|id рутины» в SharedPreferences `flow_scheduled_json`), диалог расписания, пункт меню у рутины, подпись в плитке.
- **Затронутые файлы:** `routines/{models/routine,ui/routine_schedule,ui/routine_library_page}.dart`, `flow/{data/flow_store,ui/flow_page}.dart`, l10n, `test/features/flow/flow_schedule_test.dart`
- **Проблемы, попытки и решения:** до `load()` расписание не применяется (иначе загрузка затёрла бы добавленное).

## 2026-12-13 21:00 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** `LogsPage` стал StatefulWidget: поиск, чипы действия и вида; чистая функция `filterLogs`.
- **Затронутые файлы:** `lib/features/history/ui/logs_page.dart`, l10n, `test/features/history/{logs_filter,activity_log}_test.dart`
- **Проблемы, попытки и решения:** чип «Created» дублировал заголовок записи в старом тесте — тест ищет внутри ListTile.

## 2026-12-13 20:30 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** `SlangKind.notIntake`, встроенные `notIntakeWords`, фильтр в `IntakeMatcher.find`, третий раздел в словаре сленга.
- **Затронутые файлы:** `supplements/{models/slang_entry,data/intake_matcher,ui/slang_page}.dart`, l10n, тесты.
- **Проблемы, попытки и решения:** два старых теста использовали «кончился» как нейтральное слово — заменены нейтральными.

## 2026-12-13 20:00 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** поиск по квестам (`QuestSearchPage`, `searchQuests`), кнопка-лупа слева внизу.
- **Затронутые файлы:** `lib/features/quests/ui/{quest_search_page,quest_folder_page}.dart`, l10n, `test/features/quests/quest_search_test.dart`, `CHANGELOG.md`
- **Проблемы, попытки и решения:** нет.

## 2026-12-13 19:00 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** шифрование БД (SQLCipher + ключ в Keystore), переключатель в «Безопасности», зачистка открытых копий в SharedPreferences, ZIP с паролем (экспорт/импорт).
- **Затронутые файлы:** `pubspec.yaml`, `lib/core/storage/db_key_store.dart`, `lib/features/notes/data/{database_encryption,journal_database_opener,journal_database,notes_repository}.dart`, `lib/features/security/ui/security_settings_page.dart`, `lib/features/export/…`, `lib/features/import/data/zip_import.dart`, l10n, тесты.
- **Проблемы, попытки и решения:** `ATTACH` нового файла падал с «unable to open» — режим открытия был `readWrite` без создания; нужен `readWriteCreate`. Ошибки расшифровки ZIP всплывают при чтении записей, поэтому ловятся на верхнем уровне `parseZipImport`.

## 2026-12-13 18:00 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** `QuestsStore.generateId` — микросекунды + номер по порядку + случайное число (было: миллисекунды + случайное 0–999).
- **Затронутые файлы:** `lib/features/quests/data/quests_store.dart`, `CHANGELOG.md`
- **Проблемы, попытки и решения:** в CI (новый параллельный запуск) случайно упал `moveFolderIn меняет порядок только среди соседей` — RangeError: две из шести папок, созданных в одну миллисекунду, получили одинаковый id (вероятность ~1% на тест). Это настоящая ошибка приложения, а не теста.

## 2026-12-13 17:30 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по согласию пользователя — CI разнесён на параллельные задачи `test`, `apk`, `debug`; итоговая `build` (её требует защита веток beta/main) ждёт все три с `if: always()` и падает, если какая-то не прошла, затем выкладывает тестовый APK. Плюс устойчивость тестов квестов: `QuestsStore.lastLoad`, помощник `test/helpers/quests_page.dart`; тест переноса папки берёт свои папки по id и прокручивает список.
- **Затронутые файлы:** `.github/workflows/ci.yml`, `lib/features/quests/data/quests_store.dart`, `test/helpers/quests_page.dart`, `test/features/quests/*`
- **Проблемы, попытки и решения:** в CI упали `quest_move_test` (папки прошлого теста с теми же названиями в общей базе, нужная за краем списка) и `quest_due_test` (semantics-assert: загрузка экрана дольше 50 мс). Пропущенная задача засчитывается обязательной проверке как успех, поэтому у `build` — `always()` и явная проверка `needs.*.result`.

## 2026-12-13 17:00 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по согласию пользователя — `cache: gradle` в `actions/setup-java` в `ci.yml` и `release.yml`.
- **Затронутые файлы:** `.github/workflows/ci.yml`, `.github/workflows/release.yml`, `CHANGELOG.md`
- **Проблемы, попытки и решения:** сборки PR #51 и #53 падали на 429 от Maven Central при скачивании плагинов Gradle; кэш убирает большую часть запросов.

## 2026-12-13 16:30 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя — словарь сленга для учёта БАДов: «зарядил н, м, х» не находилось, потому что поиск знает только названия из справочника. Свои сокращения/сленг веществ и слова приёма; короткое сокращение считается рядом с дозой с единицей (предложение пользователя) или со словом приёма; «Проверить фразу».
- **Затронутые файлы:** `lib/features/supplements/{models/slang_entry.dart,data/intake_matcher.dart,data/supplements_store.dart,ui/slang_page.dart,ui/supplements_view.dart}`, `lib/features/export/{data/backup_restore.dart,data/data_category.dart,ui/restore_page.dart}`, ARB-файлы, `test/features/supplements/slang_test.dart`
- **Проблемы, попытки и решения:** однобуквенное «другое название» уже можно было задать, но оно ловило бы «5 м»; поэтому короткие слова требуют контекста. Точка между цифрами («1.5 л») фразу не обрывает.

## 2026-12-13 15:30 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по отзыву о бете (п. 4) — упражнения: каталог с тегами в Архиве, упражнения в рутинах (ссылкой по id), добавление и создание из «Потока», копия и восстановление.
- **Затронутые файлы:** `lib/features/exercises/**`, `lib/features/routines/{models/routine.dart,data/routines_store.dart,ui/routine_dialogs.dart,ui/routine_library_page.dart}`, `lib/features/flow/{models/flow_item.dart,data/flow_store.dart,ui/flow_page.dart}`, `lib/features/archive/ui/archive_page.dart`, `lib/features/export/{data/backup_restore.dart,data/data_category.dart,ui/restore_page.dart}`, `lib/features/history/ui/logs_page.dart`, `lib/app/home_page.dart`, ARB-файлы, `test/features/exercises/exercises_test.dart`
- **Проблемы, попытки и решения:** нет.

## 2026-12-13 14:40 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по отзыву о бете (п. 2.2 и 3.1) — квесты, задачи и рутины пишут в журнал действий в прежнем формате `ActionLog`; новые действия `complete`/`uncomplete`, вид — в `metadata.kind`.
- **Затронутые файлы:** `lib/features/{quests,routines,flow}/data/*_store.dart`, `lib/features/history/{models/action_log.dart,ui/logs_page.dart}`, `lib/features/quests/ui/quests_page.dart`, `lib/app/home_page.dart`, ARB-файлы, `test/features/history/activity_log_test.dart`, `test/helpers/routine_stores.dart`
- **Проблемы, попытки и решения:** `dart format lib` переформатировал весь проект — изменения в чужих файлах откачены, оставлены только в затронутых.

## 2026-12-13 14:00 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по отзыву о бете (п. 2.1) — сворачивание шагов рутины в «Потоке» нажатием; признак `collapsed` хранится в `FlowItem`.
- **Затронутые файлы:** `lib/features/flow/{models/flow_item.dart,data/flow_store.dart,ui/flow_page.dart}`, тесты «Потока», `CHANGELOG.md`, `.ai/CONTEXT.md`
- **Проблемы, попытки и решения:** первая версия ставила шаги отдельным блоком под `ListTile` и меняла содержимое `title`/`subtitle` — в виджет-тесте падали проверки дерева отрисовки (`_needsLayout`, `_owner != null`). Замена InkWell на GestureDetector не помогла; помогло держать шаги внутри `subtitle`, а значок сворачивания — в `trailing`.

## 2026-12-13 01:40 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя — подготовка стабильного релиза 1.5.0: раздел `[Unreleased]` перенесён в `## [1.5.0] - 2026-12-13`, ссылки сравнения обновлены, версия 1.5.0+29, статус в README.
- **Затронутые файлы:** `CHANGELOG.md`, `pubspec.yaml`, `README.md`
- **Проблемы, попытки и решения:** бета-релиз v1.5.0-beta.12 (12.12, 20:53 UTC) не вышел — упал тест календаря, зависевший от даты (исправлен в PR #49).

## 2026-12-13 01:20 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя — нестабильные тесты хранилища квестов. Причина: записи «выстрелил и забыл», тест перечитывал данные раньше, чем запись закончилась. Добавлена очередь `WriteQueue` (записи по порядку, `flush()`), подключена к квестам, рутинам и «Потоку»; тесты ждут `flush()` вместо фиксированных задержек.
- **Затронутые файлы:** `lib/core/storage/write_queue.dart`, `lib/features/{quests,routines,flow}/data/*_store.dart`, `test/core/storage/write_queue_test.dart`, тесты квестов, рутин, «Потока», восстановления, документация
- **Проблемы, попытки и решения:** первая версия очереди хранила готовый `Future.value()`, созданный в зоне ненастоящего времени виджет-теста, — `flush()` внутри `runAsync` зависал. Теперь пустая очередь не держит Future, первая запись начинается сразу. Полный набор — 6 прогонов подряд зелёные; в одном из 9 прогонов части тестов один раз упал тест переноса квеста, подробности поймать не удалось.

## 2026-12-13 00:30 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя — подзадачи: «3/5» и полоска в карточке, отметка пунктов без редактора, вопрос «закрыть квест?» после последнего пункта, поле «Новый пункт», перестановка пунктов. Тот же PR, что и перенос квеста (версия 1.5.0-beta.14+28).
- **Затронутые файлы:** `lib/features/quests/ui/{quest_checklist_view,quest_folder_page,quest_edit_page}.dart`, `lib/l10n/*`, `test/features/quests/quest_steps_test.dart`, документация
- **Проблемы, попытки и решения:** —

## 2026-12-12 23:55 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя — перенос квеста в другую папку: «Переместить…» в меню карточки и строка «Папка» в редакторе (`QuestsStore.moveQuest`, `folderDepth`, `pickQuestFolder`). Версия 1.5.0-beta.14+28.
- **Затронутые файлы:** `lib/features/quests/{data/quests_store,ui/quest_folder_picker,ui/quest_folder_page,ui/quest_edit_page}.dart`, `lib/l10n/*`, `test/features/quests/quest_move_test.dart`, документация
- **Проблемы, попытки и решения:** —

## 2026-12-12 22:45 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя — срок квеста (`Quest.dueDate`, выбор в редакторе, подсветка «Просрочен»/«Сегодня» на карточке, порядок «по сроку» в настройках) и время выполнения (`Quest.completedAt`, ставит хранилище). Тот же PR, что и настройки квестов, версия 1.5.0-beta.13+27.
- **Затронутые файлы:** `lib/features/quests/{models/quest,data/quests_store,data/quest_settings,ui/quest_dates,ui/quest_edit_page,ui/quest_folder_page,ui/quest_settings_page}.dart`, `lib/features/archive/ui/quest_preview_dialog.dart`, `lib/l10n/*`, `test/features/quests/quest_due_test.dart`, документация
- **Проблемы, попытки и решения:** старым выполненным квестам время не ставится (неизвестно) — отметка только при переходе «не выполнен → выполнен».

## 2026-12-12 22:10 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя (скриншот вкладки «Квесты») — кнопка «Настройки квестов» внизу слева: показ и место выполненных, порядок (как добавляли, новые, по приоритету), показ номера и тегов, приоритет нового квеста (`QuestSettings`, `QuestSettingsPage`). Версия 1.5.0-beta.13+27.
- **Затронутые файлы:** `lib/features/quests/{data/quest_settings,ui/quest_settings_page,ui/quest_folder_page,ui/quests_page}.dart`, `lib/l10n/*`, `test/features/quests/*`, документация
- **Проблемы, попытки и решения:** в тестах «+» теперь ищется по ключу `quest_add` — кнопок внизу две.

## 2026-12-06 19:00 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя — «Open source, лицензия GNU AGPL-3.0» в начале README и в окне «О приложении» (ссылка на текст лицензии на gnu.org, строка `aboutLicense` на 4 языках). Версия 1.5.0-beta.12+26.
- **Затронутые файлы:** `README.md`, `lib/features/settings/ui/about_app_dialog.dart`, `lib/l10n/*`, `test/features/settings/settings_about_test.dart`, `pubspec.yaml`, `CHANGELOG.md`
- **Проблемы, попытки и решения:** —

## 2026-12-06 18:40 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по решению владельца лицензия сменена с MIT на GNU AGPL-3.0 (официальный текст, сверен по двум источникам: choosealicense.com и SPDX). README: раздел «Лицензия» — что можно, что обязательно, другие условия — по согласию автора, прошлые версии остаются под MIT. Зависимости — BSD/MIT/Apache-2.0/MPL-2.0, с AGPL-3.0 совместимы.
- **Затронутые файлы:** `LICENSE`, `README.md`, `CHANGELOG.md`, `.ai/CONTEXT.md`, `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:** gnu.org закрыт сетью окружения — текст взят из репозитория choosealicense.com и сверен по словам с SPDX.

## 2026-12-06 18:10 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя — в коммитах и описаниях PR от ИИ-ассистентов теперь строка «Под руководством и управлением EvgeniyTsupikov <https://evgeniy-tsupikov.com/>» (правило в `.ai/CONTEXT.md`). Старая история не переписывается.
- **Затронутые файлы:** `.ai/CONTEXT.md`, `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:** —

## 2026-12-06 17:50 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя — уникальный номер квеста «Q-N» (`Quest.number`): выдаётся по порядку, не повторяется после удаления (prefs `quest_last_number`), старые квесты нумеруются при загрузке, повторы после восстановления перенумеровываются. Показ в списке, редакторе и Архиве. Версия 1.5.0-beta.11+25.
- **Затронутые файлы:** `lib/features/quests/{models/quest,data/quests_store,ui/quest_folder_page,ui/quest_edit_page}.dart`, `lib/features/archive/ui/{archive_page,quest_preview_dialog}.dart`, тесты квестов, документация
- **Проблемы, попытки и решения:** —

## 2026-12-06 17:30 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя — вкладка «Поток» (план на день: рутины, комплексы, задачи, галочки, листание дней, прогресс) и библиотека рутин (вложенные папки, рутины с шагами без папки и в папках, «Комплексы»), раздел «Рутины» в Архиве, категория «Рутины и поток» в копии и восстановлении. Синхронизация с Google Календарём — в дорожной карте. Версия 1.5.0-beta.10+24.
- **Затронутые файлы:** `lib/features/{flow,routines}/**`, `lib/app/home_page.dart`, `lib/features/archive/ui/archive_page.dart`, `lib/features/export/{data/backup_restore,data/data_category,ui/restore_page}.dart`, `lib/features/settings/{data/tab_settings,ui/tab_names}.dart`, `lib/l10n/*`, тесты, документация
- **Проблемы, попытки и решения:** контроллеры полей в окнах закрывались до конца анимации закрытия («used after being disposed») — убран ручной `dispose`, как в остальных окнах. Сохранённый выбор «Что экспортировать» не знал новой категории — добавлен `export_categories_known`.

## 2026-12-06 16:30 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя — квесты: квест на первом экране (`Quest.rootFolderId = ''`), вложенные папки (`QuestFolder.parentId`, `QuestsStore.foldersIn/folderPath/foldersByTree/moveFolderIn`, удаление с вложенными), теги квеста (`Quest.tags`, поле и подсказки в редакторе, `QuestsStore.allTags`). `QuestFolderPage` теперь работает прямо с `QuestsStore` и показывает и первый экран; «+» — «Новый квест» / «Новая папка». Архив группирует по пути папки и «Без папки»; восстановление объединяет папки по имени внутри того же родителя. Версия 1.5.0-beta.9+23.
- **Затронутые файлы:** `lib/features/quests/**`, `lib/features/archive/ui/{archive_page,quest_preview_dialog}.dart`, `lib/features/export/data/backup_restore.dart`, `lib/l10n/*`, `test/features/{quests,archive,export}/*`, документация
- **Проблемы, попытки и решения:** у `InputChip` в M3 другая иконка удаления — в тесте крестик ищется по подсказке «Remove tag».

## 2026-12-06 16:05 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя — порядок категорий БАДов: пункт «Изменить порядок» в «⋮» категории, окно с перетаскиванием (`ReorderableListView`, `onReorderItem`) и стрелками; `SupplementsStore.reorderCategories`. Версия 1.5.0-beta.8+22.
- **Затронутые файлы:** `lib/features/supplements/{data/supplements_store,ui/supplement_dialogs,ui/supplements_view}.dart`, `lib/l10n/*`, `test/features/supplements/supplements_test.dart`, документация
- **Проблемы, попытки и решения:** —

## 2026-12-06 15:45 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя тестовый APK называется по версии — `captains-journal-test-X.Y.Z-prN.apk` (артефакт CI и файл в пре-релизе `test-build`). Копия `captains-journal-test.apk` с постоянной ссылкой осталась рядом.
- **Затронутые файлы:** `.github/workflows/ci.yml`, `README.md`
- **Проблемы, попытки и решения:** —

## 2026-12-06 15:20 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** итоги недели, месяца и года по просьбе пользователя.
  - Хранение — факты новых видов о первом дне периода (без новой таблицы и раздела копии); итог дня переведён на те же общие методы.
  - «Архив» → «Итоги»: кнопки периодов, выбор периода (текущий и с записями), окно правки — то же, что ⓘ у дня; в «Всё» итог периода — над его последним днём.
  - Экспорт для Obsidian — файлы итогов в `CapitansJournal/summaries/`; импорт из ZIP их пропускает и больше не помечает текст итога дня в файле дня как нераспознанный.
  - Версия 1.5.0-beta.7+21.
- **Затронутые файлы:** `lib/features/facts/**`, `lib/features/archive/ui/archive_page.dart`, `lib/features/notes/ui/note_dialogs.dart`, `lib/features/export/{data/markdown_export,ui/export_page}.dart`, `lib/features/import/data/zip_import.dart`, `lib/l10n/*`, тесты, документация
- **Проблемы, попытки и решения:**
  - *Проблемы:* `dart format` по папке переформатировал чужие файлы; номер недели в имени файла брал год конца недели, а не год ISO.
  - *Что пробовал:* —
  - *Решение:* откат и точечные правки без форматирования; год недели — год её четверга.

## 2026-12-06 14:40 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя — поиск по записям, итог дня, «не приём» в БАДах, выпадающий список разделов «Архива» (по скриншоту) с «Всё» и «Итоги».
  - Поиск: лупа в шапке, все слова без регистра и «ё», подсветка, запись целиком (`NoteViewPage` вынесен из БАДов в `notes/ui`).
  - Итог дня — факт `summary` (не новая таблица): копия и восстановление уже были; в Obsidian — раздел «Итог дня».
  - «Не приём» хранится у вещества (`notIntakes`), без нового раздела копии.
  - «Архив»: `DropdownButtonFormField` вместо `SegmentedButton`, выбор в prefs.
  - Категория копии «Локации дней» переименована в «Локации и итоги дней».
- **Затронутые файлы:** `lib/features/search/**`, `lib/features/notes/ui/{note_view_page,note_dialogs,day_section,notes_tab}.dart`, `lib/features/facts/**`, `lib/features/archive/ui/archive_page.dart`, `lib/features/supplements/**`, `lib/features/export/{data/markdown_export,ui/export_page}.dart`, `lib/app/home_page.dart`, `lib/l10n/*`, тесты, документация
- **Проблемы, попытки и решения:**
  - *Проблемы:* `pageBack` не находит кнопку «Назад» на экранах из `material_ui`; нажатие на пункт выпадающего списка в тесте даёт предупреждение о промахе (его ловит InkWell меню).
  - *Что пробовал:* `ensureVisible` — не помогло.
  - *Решение:* `Navigator.pop` в тесте; `warnIfMissed: false` с пояснением.

## 2026-12-06 13:50 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** две правки по просьбе пользователя.
  - Импорт и экспорт по категориям: `DataCategory` (записи, корзина, квесты с папками, шаблоны, команды, история и журнал, локации дней, БАДы, настройки).
    - «Что экспортировать» — галочки в диалоге, выбор в prefs `export_categories`; `filterBackup` оставляет в копии только выбранное; без записей — без файлов дней. За период — только записи, как раньше.
    - «Восстановить из копии» — галочка у каждой категории с числами; `RestorePlan.apply(only:)` пропускает невыбранное.
  - БАДы: нажатие — окно вещества (первый и последний приём, всего по единицам), число приёмов — список дат, дата — запись целиком (`NoteViewPage`, меню действий из «Архива»); правка — долгое нажатие или «Настройки».
  - Версия 1.5.0-beta.5+19.
- **Затронутые файлы:** `lib/features/export/{data/data_category,data/backup_restore,ui/export_page,ui/restore_page}.dart`, `lib/features/supplements/ui/{supplement_details,supplements_view}.dart`, `lib/features/archive/ui/archive_page.dart`, `lib/l10n/*`, `test/features/{export,supplements,import}/*`, `pubspec.yaml`, документация
- **Проблемы, попытки и решения:**
  - *Проблемы:* новая строка в меню сдвинула «Импорт текстом» за край экрана теста; снэкбар «Сохранено» мешал следующему сообщению в тесте.
  - *Что пробовал:* —
  - *Решение:* `ensureVisible` перед нажатием; `clearSnackBars` между сохранениями.

## 2026-12-06 13:14 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** БАДы по просьбе пользователя (выбран вариант «из текста + кнопка»).
  - Справочник категорий и веществ в `records` (`supplement_categories_json`, `supplements_json`).
  - Приёмы не хранятся: `IntakeMatcher` находит их в тексте записей, поэтому правка записи и новые названия сразу учитываются.
    - Русские окончания: стем + до 3 букв.
    - Дефис и пробел в названии равнозначны; длинное совпадение важнее короткого; одно вещество в записи — один приём.
    - Доза после названия или перед ним (только с единицей); время не доза; без дозы — доза по умолчанию.
  - Архив → «БАДы»: справочник, число приёмов и последний приём.
  - «Принял БАД» у поля ввода (если справочник не пуст) вставляет «Магний 400 мг, …».
  - Восстановление из копии — новые разделы, по id.
  - История вещества — следующим шагом.
- **Затронутые файлы:** `lib/features/supplements/**`, `lib/features/archive/ui/archive_page.dart`, `lib/app/home_page.dart`, `lib/features/notes/ui/{note_input,notes_tab}.dart`, `lib/features/export/{data/backup_restore,ui/restore_page}.dart`, `lib/l10n/*`, `test/features/supplements/*`, `README.md`, `ARCHITECTURE.md`, `.ai/CONTEXT.md`, `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* запятая в «0,5 г» обрезала дозу; заполнение базы через `runAsync` в тесте главного экрана зависало.
  - *Что пробовал:* —
  - *Решение:* граница фрагмента — запятая не между цифрами; в тесте справочник задан старым JSON в prefs, база переносит его при первом чтении.

## 2026-12-06 12:52 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** безопасность, ступень 2 — вход по отпечатку пальца или лицу; по просьбе пользователя — по желанию (выключено по умолчанию).
  - `BiometricAuth` (local_auth 3, `biometricOnly: true`, подписи окна на языке приложения); результат — успех, не вышло (ПИН-код), недоступно.
  - `AppLock.checkBiometric` — через `whileAway` (окно не считается выходом), без двух окон сразу; `app_lock_biometric` в prefs, сбрасывается при выключении ПИН-кода.
  - `LockPage` открывает окно сам один раз, когда приложение на экране (`AppLifecycleListener`), не в «Быстрой записи»; кнопка — открыть снова.
  - В настройках переключатель включается только после удачной проверки; без отпечатка на телефоне — недоступен.
  - Android: `FlutterFragmentActivity`, темы `Theme.AppCompat.*` (+ `androidx.appcompat`), `USE_BIOMETRIC`.
  - Версия 1.5.0-beta.4+18.
- **Затронутые файлы:** `lib/features/security/**`, `android/app/{build.gradle.kts,src/main/AndroidManifest.xml,src/main/kotlin/.../MainActivity.kt,src/main/res/values*/styles.xml}`, `lib/l10n/*`, `test/features/security/app_lock_test.dart`, `pubspec.yaml`, `README.md`, `ARCHITECTURE.md`, `.ai/CONTEXT.md`, `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* при запуске экран блокировки строится раньше, чем приложение на экране, — окно отпечатка тогда не откроется.
  - *Что пробовал:* —
  - *Решение:* окно открывается после кадра, а если приложение ещё не активно — по `onResume`.

## 2026-12-06 12:26 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** безопасность, ступень 1 — вход по ПИН-коду (по просьбе пользователя; решения: ключ не привязан к ПИН-коду, автокопию Android отключить, виджет без ПИН-кода).
  - ПИН 4–6 цифр, хранится только PBKDF2-HMAC-SHA256 (20000 итераций, соль 16 байт); код восстановления 12 символов, тоже только хеш.
  - Паузы после 5 неверных попыток (30 с → 1 ч), хранятся в prefs и переживают перезапуск.
  - `AppLock`: блокирует при запуске и после «Блокировать через» в фоне; `whileAway` — выбор файла и «Поделиться» не блокируют.
  - Экран блокировки — маршрут навигатора (`PopScope`, «Назад» сворачивает); после разблокировки `unlocks` — `LaunchKeyboard` открывает клавиатуру; недописанная правка ждёт `whenUnlocked`.
  - Виджет при блокировке — «Быстрая запись» (`quickNoteSaver` из `HomePage`).
  - FLAG_SECURE и moveTaskToBack — канал `captainsjournal/security` в `MainActivity.kt`; `allowBackup=false`.
  - `app_lock_*` исключены из `collectBackup` и из восстанавливаемых настроек.
  - Версия 1.5.0-beta.3+17.
- **Затронутые файлы:** `lib/features/security/**`, `lib/main.dart`, `lib/app/{app,home_page}.dart`, `lib/features/notes/ui/launch_keyboard.dart`, `lib/features/settings/ui/settings_page.dart`, `lib/features/export/{data/backup_data,data/backup_restore,ui/export_page}.dart`, `lib/features/developers/ui/debug_log_page.dart`, `android/app/src/main/{AndroidManifest.xml,kotlin/.../MainActivity.kt}`, `lib/l10n/*`, `test/features/security/*`, `pubspec.yaml`, `README.md`, `ARCHITECTURE.md`, `.ai/CONTEXT.md`, `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* `home` и `onGenerateInitialRoutes` нельзя задать вместе; вызов канала без обработчика в тесте зависал (ответ платформы приходит вне fake async).
  - *Что пробовал:* —
  - *Решение:* главный экран — через `onGenerateRoute`/`initialRoutes` с построением по текущим теме и языку; канал вызывается только на Android.

## 2026-12-05 23:00 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** «Восстановить из копии» по просьбе пользователя (он час переносил данные вручную).
  - `BackupContents` читает `backup/shared_preferences.json` из ZIP (новые копии: списки JSON-строками, `active_notes`, `day_facts`; старые: `notes_json`).
  - `RestorePlan.build` сравнивает с текущими данными, `apply` пишет. Только добавление:
    - записи — по `importKey` (через `NotesController.importNotes`);
    - корзина — по времени записи, тексту и времени удаления;
    - папки квестов — по id, иначе по имени, с переносом `folderId` у квестов;
    - квесты, история, факты — по id; история сортируется и обрезается до 1000;
    - шаблоны — по id, пустой шаблон по умолчанию заполняется;
    - команды — объединение по `name` на всех уровнях (`values`/`children`).
  - Настройки — по галочке: всё, кроме `*_json`, данных и положения на экране; по умолчанию включено только на пустом приложении.
  - После восстановления `dataRestored` — `HomePage`, `QuestsPage`, `ArchivePage` перечитывают хранилища, иначе старый список в памяти затёр бы восстановленный при следующем сохранении.
  - Отчёт (только числа) — в системный журнал, вид `backup_restore`.
  - Вход: пункт «Восстановить из копии» и кнопка в «Импорте из ZIP», если в архиве есть копия.
  - Версия 1.5.0-beta.2+16 (1.5.0-beta.1 выпущена).
- **Затронутые файлы:** `lib/features/export/{data/backup_restore,ui/restore_page,ui/export_page}.dart`, `lib/core/storage/data_restored.dart`, `lib/app/home_page.dart`, `lib/features/{quests/ui/quests_page,archive/ui/archive_page}.dart`, `lib/features/import/{data/zip_import,ui/zip_import_page}.dart`, `lib/features/system_log/**`, `lib/l10n/*`, `test/features/export/{backup_restore_test,text_and_zip_page_test}.dart`, `README.md`, `ARCHITECTURE.md`, `.ai/CONTEXT.md`, `CHANGELOG.md`, `pubspec.yaml`
- **Проблемы, попытки и решения:**
  - *Проблемы:* папки квестов по умолчанию создаются с новыми id — при сопоставлении только по id папки бы задвоились; пустые шаблоны по умолчанию с теми же id не дали бы восстановить заполненные; спиннер на кнопке крутился под диалогом отчёта.
  - *Что пробовал:* —
  - *Что сработало:* сопоставление папок по имени, правило «пустой заполняется», сброс `_busy` до диалога.

---

## 2026-12-05 22:20 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** баг от пользователя: в «Импорте текстом» период показывался как `12/3/2026` (английский `yMd` — месяц/день/год). Добавлены `formatDate` (`ГГГГ-ММ-ДД`) и `formatDateTime` (`ГГГГ-ММ-ДД ЧЧ:ММ`) в `core/utils/date_format.dart`; ими заменены все `DateFormat.yMd`: предпросмотр и отчёт импорта, системный журнал, история фактов о днях.
- **Затронутые файлы:** `lib/core/utils/date_format.dart`, `lib/features/import/ui/import_plan_view.dart`, `lib/features/system_log/ui/system_log_page.dart`, `lib/features/facts/ui/fact_provenance.dart`, `test/features/import/text_import_page_test.dart`, `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* —
  - *Что пробовал:* —
  - *Что сработало:* проверка периода в тесте падает на старом коде; `flutter test`: 203 из 203.

---

## 2026-12-05 22:00 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя:
  - «Экспорт текстом»: `buildExportText` (формат «Импорта текстом», дни через пустую строку) и экран `TextExportPage` — выделяемый текст и кнопка «Копировать» в нижней панели; учитывает выбранный «Период»;
  - «Импорт из ZIP»: `parseZipImport` — `…/ГГГГ-ММ-ДД.md` с frontmatter разбирается `parseObsidianDayFile` (записи `- ЧЧ:ММ текст`, продолжение с отступом 2 пробела), остальные `.md` — `parseTextImport`; `backup/`, не-`.md`, `__MACOSX`, скрытые файлы пропускаются; не-ZIP (нет «PK») — `FormatException`. У `ImportWarning` появилось `file`, у `ImportIssue` — `unrecognized`, у `ImportSource` — `zip`, системный журнал — вид `zip_import`;
  - предпросмотр, кнопка импорта и отчёт вынесены из `TextImportPage` в общий `ImportPlanView`.
  - Версия 1.5.0-beta.1+15 (1.4.0 выпущена).
- **Затронутые файлы:** `lib/features/export/{data/text_export,ui/text_export_page,ui/export_page}.dart`, `lib/features/import/{data/zip_import,data/text_import,data/import_plan,ui/import_plan_view,ui/text_import_page,ui/zip_import_page}.dart`, `lib/features/system_log/**`, `lib/l10n/*`, тесты `test/features/import/zip_import_test.dart`, `test/features/export/text_and_zip_page_test.dart`, `test/features/import/text_import_page_test.dart`, `README.md`, `ARCHITECTURE.md`, `.ai/CONTEXT.md`, `CHANGELOG.md`, `pubspec.yaml`
- **Проблемы, попытки и решения:**
  - *Проблемы:* `ZipDecoder` на произвольных байтах не бросает ошибку, а возвращает пустой архив; после переноса предпросмотра в один блок `scrollUntilVisible` находил кнопку построенной, но за экраном.
  - *Что пробовал:* —
  - *Что сработало:* проверка сигнатуры «PK»; в тесте — `ensureVisible` после `scrollUntilVisible`. Полный круг «экспорт → импорт» проверен для обеих структур папок и для текста.

---

## 2026-12-05 21:45 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** подготовка стабильного выпуска 1.4.0 по просьбе пользователя: версия `1.4.0+14`; раздел `[Unreleased]` в `CHANGELOG.md` стал `[1.4.0] - 2026-12-05`, повторявшиеся заголовки (две группы «Добавлено/Изменено/Исправлено» после слияния веток) сведены в одну, все 45 пунктов сохранены; ссылки сравнения версий; статус в README.
- **Затронутые файлы:** `pubspec.yaml`, `CHANGELOG.md`, `README.md`, `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* —
  - *Что пробовал:* —
  - *Что сработало:* дальше PR в beta, затем PR beta → main и выпуск с main.

---

## 2026-12-05 21:15 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** экспорт за период по просьбе пользователя: все записи / день / месяц / год / промежуток дат.
  - `ExportPeriod` (границы по местному времени, начало включительно, конец — нет; промежуток включает оба дня), `fileSuffix` для имени архива;
  - `MarkdownExport.buildZip(backup: null)` — без полной копии; `zipFileName(periodSuffix:)`;
  - выбор: диалог видов периода, день — `showDatePicker`, месяц — свой диалог (год стрелками + 12 месяцев), год — годы, за которые есть записи, + текущий, промежуток — `showDateRangePicker`;
  - за период полная копия не кладётся: она всегда содержит все данные, и выгрузка «одного месяца» иначе унесла бы всё;
  - период не запоминается: каждый раз по умолчанию «Все записи».
  - Версия 1.4.0-beta.5+13 (1.4.0-beta.4 уже выпущена).
- **Затронутые файлы:** `lib/features/export/data/{export_period,markdown_export}.dart`, `lib/features/export/ui/{export_page,export_period_picker}.dart`, `lib/l10n/*`, `test/features/export/{export_period_test,export_page_test}.dart`, `README.md`, `ARCHITECTURE.md`, `.ai/CONTEXT.md`, `CHANGELOG.md`, `pubspec.yaml`
- **Проблемы, попытки и решения:**
  - *Проблемы:* выбор периода сначала читает записи из базы (годы), поэтому в тестах продолжение диалога шло в настоящем времени и не обрабатывалось `pumpAndSettle`.
  - *Что пробовал:* `pumpAndSettle` после нажатий — второй диалог не появлялся.
  - *Что сработало:* весь диалог в тесте — через `runAsync` с кадрами до появления нужного виджета.

---

## 2026-12-05 20:15 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** два бага, найденные пользователем на 1.4.0-beta:
  - клавиатура, закрытая кнопкой «Назад» после запуска, открывалась снова: запланированные повторы `TextInput.show` (до 1,5 с) срабатывали, потому что фокус в поле остаётся. В `LaunchKeyboard` добавлен `didChangeMetrics`: когда высота клавиатуры падает до нуля, номер серии повторов увеличивается, и старые повторы не срабатывают;
  - при «Запоминать вкладку и положение» и «Открывать клавиатуру при запуске» приложение возвращалось на «Заметки»: `openNewNoteInput()` всегда переключал вкладку — при запуске и при каждом возврате из фона. Теперь возврат из фона вкладку не меняет (`openNewNoteInput(switchTab: false)`, открывает клавиатуру только на вкладке с полем); при запуске `_onLaunch` ждёт выбора стартовой вкладки (`_tabsReady`) и переключает её только при запуске с виджета или если положение не запоминается.
- **Затронутые файлы:** `lib/features/notes/ui/launch_keyboard.dart`, `lib/app/home_page.dart`, `test/app/app_test.dart`, `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* `_onLaunch` и выбор запомненной вкладки шли параллельно в разных post-frame колбэках.
  - *Что пробовал:* —
  - *Что сработало:* `Completer` готовности вкладок. Новые тесты падают на старом коде и проходят на новом; `flutter test`: 184 из 184.

---

## 2026-12-05 19:30 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** технический долг, по просьбе пользователя закрыть:
  - переход на `material_ui` 1.12.0 и `cupertino_ui` 1.1.7: импорты `package:material_ui/material_ui.dart`, `GlobalCupertinoLocalizations` из `cupertino_ui`, у `flutter_localizations` — только `GlobalWidgetsLocalizations`; сгенерированные `lib/l10n/app_localizations*.dart` исключены из анализа (их `localizationsDelegates` устаревший и не используется). `flutter analyze`: «No issues found»;
  - тесты квестов: `pump()` после `enterText` перед нажатием кнопки, чтение хранилища в `runAsync`. Полный набор прошёл 4 раза подряд; конкретный сбой не воспроизвёлся, исправлены возможные причины;
  - главный экран `NotesPage` → `HomePage` в `lib/app/home_page.dart` (ARCHITECTURE: правило «app/ собирает всё вместе»).
- **Затронутые файлы:** почти все `lib/**/ui/*.dart` и `test/**` (строка импорта), `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `lib/app/{app,home_page}.dart`, `test/features/quests/*`, `test/app/app_test.dart`, `ARCHITECTURE.md`, `.ai/CONTEXT.md`, `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* `flutter_localizations` и `material_ui` оба экспортируют `GlobalMaterialLocalizations` — импорт `flutter_localizations` ограничен через `show`.
  - *Что пробовал:* —
  - *Что сработало:* `flutter test`: 181 из 181.

---

## 2026-12-05 19:00 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:**
  - Счётчики «Архива» по просьбе пользователя: год — месяцы, дни, записи; месяц — дни, записи (плюральные `monthCount`/`dayCount`). Порядок и видимость — Настройки → Интерфейс → «Счётчики в архиве» (`archive_counters_order`, `archive_counters_hidden`).
  - Пользователь уточнил своё хранилище Obsidian: файл дня `01` в `ГГГГ/ГГГГ.ММ/`, текст начинается с даты `дд.мм.гг`, «хочу, чтобы система понимала оба формата». Сделано: выбор структуры экспорта (`export_layout`: одна папка / по годам и месяцам с текстом в формате «Копировать день» и датой `дд.мм.гг`); «Импорт текстом» понимает `ДД.ММ.ГГ` (год 20ГГ). Экспорт по годам и месяцам снова читается импортом — проверено тестом.
  - Версия 1.4.0-beta.3+11: ручной релиз беты упал, потому что тег v1.4.0-beta.2 уже был.
- **Затронутые файлы:** `lib/features/archive/{data/archive_counters,data/archive_notes,ui/archive_page}.dart`, `lib/features/settings/ui/{archive_counters_page,settings_page}.dart`, `lib/features/export/{data/markdown_export,ui/export_page}.dart`, `lib/features/import/data/text_import.dart`, `lib/l10n/*`, `pubspec.yaml`, тесты архива, настроек, экспорта и импорта, `README.md`, `ARCHITECTURE.md`, `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* в тесте перетаскивания на телефоне нужен долгий тап и движение по шагам.
  - *Что пробовал:* —
  - *Что сработало:* `flutter test` — все тесты проходят.

---

## 2026-12-05 18:20 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя экспорт ZIP можно сохранить на устройстве без отправки. Новая зависимость `file_picker` (13.4.1): `FilePicker.saveFile` открывает системный диалог «Сохранить как» (Storage Access Framework) — без разрешений на память, плагин добавляет только `<queries>`. Пригодится и для будущего импорта из файла `.txt`/`.md`. Сборка ZIP вынесена в `_buildZip`, «Поделиться» осталось («Отправить ZIP»). Для тестов `ExportPage.saveFile` подменяется.
- **Затронутые файлы:** `pubspec.yaml`, `pubspec.lock`, `lib/features/export/ui/export_page.dart`, `lib/l10n/*` (`exportSave*`, `exportSaved`, тексты `exportMarkdown*`), тесты `test/features/export/export_page_test.dart`, `test/features/settings/settings_about_test.dart`, `test/features/import/text_import_page_test.dart`, `README.md`, `ARCHITECTURE.md`, `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* —
  - *Что пробовал:* —
  - *Что сработало:* `flutter test` — все тесты проходят. Диалог сохранения на телефоне не проверен.

---

## 2026-12-05 18:00 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** пользователь сообщил, что на экране «Импорт текстом» кнопка подтверждения уходит под системные кнопки и не прокручивается выше, и попросил предотвратить такое в будущем. Причина — edge-to-edge на Android 15+ (targetSdk 36): нижний системный отступ не учитывался. Вместо `SafeArea` на отдельных экранах — общий `SystemBarsInset` (SafeArea без верха + фон темы) в `MaterialApp.builder`, для всех экранов, включая будущие. Тест эмулирует панель 48 dp и проверяет главный экран и настройки; без исправления он падает (666,7 вместо 618,7).
- **Затронутые файлы:** `lib/app/system_bars_inset.dart` (новое), `lib/app/app.dart`, `test/app/system_bars_inset_test.dart`, `ARCHITECTURE.md` (раздел «Экран и системные панели»), `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* первый вариант (SafeArea только на экране импорта, прошлый коммит) решал один экран — заменён общим.
  - *Что пробовал:* —
  - *Что сработало:* `flutter test`: 174 из 174. На телефоне не проверено.

---

## 2026-12-05 17:40 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя экспорт и импорт собраны в одно меню: Настройки → Данные → «Импорт и экспорт» (разделы «Экспорт» и «Импорт»). Отдельный пункт «Импорт текстом» убран с экрана настроек. Отдельным коммитом — ошибка, замеченная на скриншоте пользователя: кнопка «Импортировать» уходила под системную панель навигации (`SafeArea`).
- **Затронутые файлы:** `lib/features/export/ui/export_page.dart`, `lib/features/settings/ui/settings_page.dart`, `lib/features/import/ui/text_import_page.dart`, `lib/l10n/*` (`exportMenu*`, `importExportSection*`), тесты `test/features/import/text_import_page_test.dart`, `test/features/settings/settings_about_test.dart`, `README.md`, `ARCHITECTURE.md`, `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* —
  - *Что пробовал:* —
  - *Что сработало:* `flutter test`: 173 из 173.

---

## 2026-12-05 17:10 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя версия приложения справа от названия на главном экране, с переключателем в Настройки → Интерфейс и в приветствии. По умолчанию включено. Версия — `PackageInfo.version` (у тестовой сборки с суффиксом `-prN`). Настройка `show_version_in_title` в SharedPreferences; главный экран перечитывает её после настроек и сразу узнаёт о переключении в приветствии (колбэк).
- **Затронутые файлы:** `lib/features/notes/ui/app_title.dart` (новое), `lib/features/notes/ui/notes_page.dart`, `lib/features/settings/{data/ui_preferences,ui/settings_page}.dart`, `lib/features/onboarding/ui/welcome_dialog.dart`, `lib/l10n/*`, тесты `test/features/notes/app_title_test.dart`, `test/app/app_test.dart`, `test/features/settings/settings_about_test.dart`, `README.md`, `ARCHITECTURE.md`, `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* новый переключатель сдвинул настройки — тест раздела «Для разработчиков» прокручивает список дальше; в приветствии два переключателя — тест темы берёт первый.
  - *Что пробовал:* —
  - *Что сработало:* `flutter test`: 172 из 172.

---

## 2026-12-05 16:50 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** по просьбе пользователя правильное название приложения — CapitansJournal вместо «Captain's Journal» везде, версия прежняя. Заменено отображаемое имя (метки Android для стабильной/беты/теста/dev, `appTitle`, виджет в подсказке, «О приложении», заголовок `MaterialApp` — был «Notes Demo»), папка экспорта Obsidian, документы, CI-тексты, конфигурация запуска `.run/`. Не менялись технические идентификаторы: `captains-journal-*.apk` (постоянная ссылка на тестовую сборку), имя архива экспорта, формат резервной копии, applicationId. Старые записи CHANGELOG о выпущенных версиях не переписывались.
- **Затронутые файлы:** `android/app/build.gradle.kts`, `lib/l10n/*`, `lib/app/app.dart`, `lib/features/export/data/markdown_export.dart`, `lib/features/settings/ui/about_app_dialog.dart`, `pubspec.yaml`, `.github/workflows/*`, `.run/`, `README.md`, `ARCHITECTURE.md`, `CHANGELOG.md`, `.ai/CONTEXT.md`, `android/test-signing/README.md`, тесты экспорта и «О приложении»
- **Проблемы, попытки и решения:**
  - *Проблемы:* —
  - *Что пробовал:* —
  - *Что сработало:* `flutter test` — все тесты проходят.

---

## 2026-12-05 16:30 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** импорт текстом по просьбе пользователя (ручной перенос из старой версии в Obsidian шёл медленно). Решения пользователя: две отдельные функции — импорт в приложение и сразу файлы Obsidian, сначала первая; вставка текстом сначала, выбор файла — позже; повторы пропускать; в конце отчёт, который сохраняется в отдельный системный журнал на будущее.
  - `parseTextImport`: `ДД.ММ.ГГГГ` — день, `Ч:ММ: текст` / `ЧЧ:ММ: текст` — запись, остальное — продолжение записи; CRLF, BOM, неразрывные пробелы. Предупреждения с номерами строк: текст до даты, несуществующая дата (записи под ней пропускаются), неверное время (строка остаётся в прошлой записи), пустая запись.
  - Повтор = день + ЧЧ:ММ + текст (без пробелов по краям), сверяется с записями приложения и с уже встреченными в тексте.
  - `NotesController.importNotes`: пишет через репозиторий по одной, ошибки не останавливают остальные; в «Историю» по записи не пишется.
  - `SystemLogStore` (`records`/`system_log_json`, до 500 событий) — общий для будущих операций; отчёт импорта без текста записей.
- **Затронутые файлы:**
  - `lib/features/import/**`, `lib/features/system_log/**` (новое)
  - `lib/features/notes/data/notes_controller.dart`, `lib/features/notes/ui/notes_page.dart`, `lib/features/settings/ui/settings_page.dart`
  - `lib/l10n/app_*.arb` и сгенерированные (`importText*`, `systemLog*`)
  - тесты: `test/features/import/*`
  - `ARCHITECTURE.md`, `README.md`, `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* строка с неверным временем без текущей записи давала два предупреждения — исправлено до коммита.
  - *Что пробовал:* —
  - *Что сработало:* `flutter test`: 171 из 171. На телефоне не проверено.

---

## 2026-12-05 15:30 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** многослойные данные по просьбе пользователя («Локация: Германия, Мюнхен (предположительно ИИ [модель; когда] на основании записей <ссылка>, подтверждено пользователем [когда])»). Решения пользователя: добавить уверенность выводов; перестать писать `#location:` в текст; сделать слой фактов до выпуска «Локаций».
  - База v4: таблица `day_facts` (day, kind, value JSON, source user/rules/ai, source_detail, confidence 0–1, evidence JSON [{note_id, quote}], status suggested/confirmed/edited/rejected, created/decided_at_utc, supersedes). Факты только добавляются. Доступ через `RecordsDatabase.readDayFacts/insertDayFact`; без базы — JSON `day_facts_json` в SharedPreferences.
  - `FactsStore`: локация дня = последний принятый факт, иначе `#location:` из текста (не копируется в базу — чтобы правка текста не расходилась с копией; от обещанного «переноса один раз» отказался по этой причине). Календарь пишет факт `user`; «Локации» — факт `rules` (v1) с уверенностью (0,9 крупный город / 0,8 небольшой / 0,6 есть тёзка сопоставимого размера — минимум по маршруту) и основаниями. `applyLocation` удалён.
  - `FactProvenance`: источник · время, уверенность, чипы записей-оснований (открывают текст, удалённая — «запись удалена»), «✓ Подтверждено / ✎ Исправлено вами …». Показывается в окне выбора локации, окне дня (сетка) и на карточке «Локаций».
  - Экспорт: локация дня из фактов (иначе из текста), факты в резервной копии (`day_facts`).
  - Текст локации в факте сохраняется в формате на момент решения; смена формата в настройках действует на новые предположения.
- **Затронутые файлы:**
  - `lib/features/facts/**` (новое), `lib/features/notes/data/journal_database.dart`, `lib/core/storage/records_database.dart`
  - `lib/features/places/**`, `lib/features/calendar/{data/calendar_notes,ui/calendar_view_page,ui/calendar_day_dialog,ui/location_dialog}.dart`, `lib/features/notes/ui/notes_page.dart`
  - `lib/features/export/{data/markdown_export,data/backup_data,ui/export_page}.dart`
  - `lib/l10n/app_*.arb` и сгенерированные (`fact*`)
  - тесты: `test/features/facts/*`, `test/features/places/*`, `test/features/calendar/*`, `test/features/notes/journal_database_test.dart`, `test/features/export/markdown_export_test.dart`, `test/core/storage/db_list_store_test.dart`
  - `ARCHITECTURE.md` (раздел «Слои данных»), `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* имя `LocationValue` уже занято моделью команд — значение факта названо `FactLocation`. «Неоднозначность» по любому тёзке давала Берлину 0,6 из-за Берлина в США — неоднозначным считается только тёзка с населением ≥10% выбранного.
  - *Что пробовал:* —
  - *Что сработало:* `flutter test`: 162 из 162. На телефоне не проверено.

---

## 2026-12-05 14:10 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** вкладка «Локации» — автоопределение локации по тексту записей. По ответам пользователя: только по тексту (без GPS); не ставить автоматически, а предлагать в отдельной вкладке с подтверждением и правкой; маршрут по умолчанию «Германия: Мюнхен → Хоф; Чехия: Прага», формат меняется в настройках (и правкой конкретного дня); сейчас — словарь и правила, позже — ИИ.
  - Словарь: `tool/build_places.py` (geonamescache + babel с PyPI; сам GeoNames из этой среды недоступен) → `assets/places/cities.tsv.gz` (34 006 городов ≥15 000 жителей, названия латиницей и кириллицей, 1,4 МБ) и `countries.json` (ru/uk/de/en). Разбор в `Isolate.run`, один раз за запуск.
  - Поиск: только после предлога места и с заглавной буквы; падежи — `nominativeCandidates` (сначала -а/-я, затем основа, -ь, -ия, украинское чередование о/е→і, є→ї, слово как есть — последним, т. к. в GeoNames есть падежные формы вроде «Киеву»). Одноимённые города: страна поездки (переносится и на следующий день), затем население.
  - Предположения: день показывается, если маршрут ≠ записанной `#location:` и решение по этой подписи (id городов) ещё не принято; решения в `place_decisions`.
  - Известное ограничение: слово с заглавной после предлога, совпавшее с небольшим городом («в Кафе» → Кафуэ, Замбия), будет предложено — поэтому всё через подтверждение.
- **Затронутые файлы:**
  - `lib/features/places/**`, `assets/places/*`, `tool/build_places.py`, `pubspec.yaml` (ассеты)
  - `lib/features/notes/ui/notes_page.dart`, `lib/features/settings/{data/tab_settings,ui/tab_names,ui/settings_page,ui/about_app_dialog}.dart`
  - `lib/l10n/app_*.arb` и сгенерированные файлы (`tabPlaces`, `places*`, `routeFormat*`)
  - тесты: `test/features/places/*`, `test/features/settings/{tab_settings_test,tab_order_page_test}.dart`
  - `ARCHITECTURE.md`, `README.md`, `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* `TextEditingController` окна правки освобождался до конца анимации закрытия — вынес окно в отдельный `StatefulWidget`. В тестах закешированный `Future` словаря из другого теста не завершается — репозиторий создаётся в каждом тесте.
  - *Что пробовал:* —
  - *Что сработало:* `flutter test`: 155 из 155. На телефоне не проверено (скорость загрузки словаря — тоже).

---

## 2026-12-05 13:20 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** исправлена ошибка: локация из календаря не сохранялась. `applyLocation` менял `note.text` прямо в памяти, затем календарь вызывал `onEditNote` → `_editNote` открывал окно правки; при «Сохранить» `result.text == note.text`, и `updateText` не вызывался — в базу ничего не попадало, после перезапуска локация пропадала. Теперь `applyLocation` чистая функция (возвращает `LocationChange(note, text)`), календарь вызывает новый `onNoteTextChanged` → `NotesController.updateText`.
- **Затронутые файлы:**
  - `lib/features/calendar/{data/calendar_notes,ui/calendar_view_page}.dart`, `lib/features/notes/ui/notes_page.dart`
  - тесты: `test/features/calendar/{calendar_notes_test,calendar_location_save_test}.dart`
  - `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* найдено при подготовке автоопределения локаций.
  - *Что пробовал:* тест с перезапуском приложения — падает на старом коде.
  - *Что сработало:* сохранение нового текста напрямую; тест проходит.

---

## 2026-12-05 09:50 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** тестовые сборки из PR (пользователь выбрал вариант «APK из каждого PR, отдельным приложением рядом» и тестовый ключ в репозитории). `CJ_TEST=true` в Gradle: суффикс `.test`, название «Test Captain’s Journal», подпись ключом `android/test-signing/test.keystore` (не секретный, пароль открыт в README рядом; с релизным ключом не связан, релизный ключ в PR-проверки не попадает). В `ci.yml` для `pull_request` вместо проверочной release-сборки собирается тестовая (arm64, `--build-name X.Y.Z-prN`, `--build-number` = номер запуска CI, чтобы ставилась поверх) и сохраняется артефактом на 14 дней, а также выкладывается в постоянный пре-релиз `test-build` (пересоздаётся каждым PR; прямая ссылка на `.apk` без zip и входа — по просьбе пользователя, артефакты GitHub всегда в zip); для push в `main`/`beta` всё как было.
- **Затронутые файлы:**
  - `android/app/build.gradle.kts`, `android/test-signing/{test.keystore,README.md}`
  - `.github/workflows/ci.yml`, `.gitignore`, `android/.gitignore` (исключение для тестового ключа)
  - `README.md`, `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* в CI ключ debug создаётся заново на каждом запуске — сборки не ставились бы друг поверх друга; использовать релизный ключ в PR небезопасно.
  - *Что пробовал:* —
  - *Что сработало:* отдельный открытый тестовый ключ. Локально Android SDK нет — сборка проверяется в CI.

---

## 2026-12-05 09:30 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** настройка «Запоминать вкладку и положение» (просьба пользователя: «запоминать и сохранять положение вкладки и экрана»). Ключ `remember_position` (`ui_preferences.dart`), выключена по умолчанию. Когда включена, при запуске восстанавливаются: последняя вкладка (`last_tab`, сохраняется всегда при смене вкладки, применяется только при включённой настройке), месяц календаря (`calendar_month`, `YYYY-MM`, через новый `CalendarViewPage.onMonthChanged`) и прокрутка списков записей и календаря. Старое восстановление прокрутки (`_loadScrollPositions`) никогда не работало — `jumpTo` вызывался до появления у контроллера клиентов; заменено на отложенное: позиция ждёт загрузки записей и появления списка, затем `jumpTo` с ограничением по `maxScrollExtent`.
- **Затронутые файлы:**
  - `lib/features/settings/{data/ui_preferences,ui/settings_page}.dart`
  - `lib/features/notes/{data/notes_session_store,ui/notes_page}.dart`
  - `lib/features/calendar/ui/calendar_view_page.dart`
  - `lib/l10n/app_*.arb` и сгенерированные файлы (`rememberPosition`, `rememberPositionSubtitle`)
  - `test/app/app_test.dart`, `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* тесты зависали при заведении 40 записей через `NotesRepository.instance.add` внутри `tester.runAsync`.
  - *Что пробовал:* запуск тестов по одному — зависали только два с записями.
  - *Что сработало:* записи кладутся в старый `notes_json`, репозиторий переносит их в базу при запуске. `flutter test`: 126 из 126. На телефоне не проверено.

---

## 2026-12-05 08:54 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** новая вкладка «Архив» (`lib/features/archive/`). По ответам пользователя: архив — другой способ показать все записи и выполненные квесты, ничего не переносится и не скрывается в других вкладках; квесты в архиве — только просмотр; вкладка видна сразу. «Записи»: `archiveTree`/`archiveDays`/`searchNotes`, дерево на `ExpansionTile` (свежий год и месяц раскрыты), поиск; действия с записью — общая функция `showNoteActions` (вынесена из `_NoteTile` в `day_section.dart`, поведение «Заметок» не изменилось), `NotesPage._noteActions` общий для обеих вкладок. «Квесты»: выполненные по папкам, `showQuestPreview`. `TabSettings.load` теперь дописывает в сохранённый порядок вкладки, которых в нём не было (и выбрасывает неизвестные id) — иначе «Архив» не появился бы у тех, кто менял порядок.
- **Затронутые файлы:**
  - `lib/features/archive/{data/archive_notes,ui/archive_page,ui/quest_preview_dialog}.dart`
  - `lib/features/notes/ui/{day_section,notes_page}.dart`
  - `lib/features/settings/{data/tab_settings,ui/tab_names}.dart`
  - `lib/l10n/app_*.arb` и сгенерированные файлы (`tabArchive`, `archive*`, `noteCount`)
  - тесты: `test/features/archive/*`, `test/features/settings/{tab_settings_test,tab_order_page_test}.dart`, `test/app/app_test.dart`
  - `ARCHITECTURE.md`, `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* сохранённый порядок вкладок — список; новая вкладка в нём отсутствовала бы.
  - *Что пробовал:* —
  - *Что сработало:* дописывание отсутствующих вкладок при загрузке, тест со «старым» порядком. `flutter test`: 122 из 122. На телефоне не проверено.

---

## 2026-12-05 08:41 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** календарь. (1) Исправлено: колонка даты была 15% ширины, на телефоне число со стрелкой переносилось «0 / 3»; теперь фиксированная ширина 64, заголовки колонок уменьшаются вместо переноса. (2) Исправлено: `extractCommandValue` не находил `#location` в конце записи — в регулярке было `\$` (буквальный доллар) вместо конца текста. (3) Добавлен вид «сетка месяца»: `CalendarMonthGrid` (недели с понедельника по `monthGridCells`, дни недели через `intl` `DateFormat.E`, точка у дней с записями, сегодня обведён), окно дня `showCalendarDayDialog`, долгое нажатие — прежнее меню дня. Вид (`CalendarViewMode`, ключ `calendar_view_mode`) выбирается в меню «⋮» только на вкладке «Календарь» — так попросил пользователь (набросок «view → list / grid»).
- **Затронутые файлы:**
  - `lib/features/calendar/data/{calendar_notes,calendar_view_mode}.dart`
  - `lib/features/calendar/ui/{calendar_day_row,calendar_view_page,calendar_month_grid,calendar_day_dialog}.dart`
  - `lib/features/notes/ui/notes_page.dart` (пункты меню)
  - `lib/l10n/app_*.arb` и сгенерированные файлы (`calendarView`, `calendarViewList`, `calendarViewGrid`)
  - тесты: `test/features/calendar/{calendar_day_row_test,calendar_month_grid_test,calendar_notes_test}.dart`, `test/app/app_test.dart`
  - `ARCHITECTURE.md`, `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* ошибку с `#location` в конце записи нашёл тест окна дня.
  - *Что пробовал:* —
  - *Что сработало:* исправления — отдельными коммитами с тестами, которые без исправления падают. `flutter test`: 111 из 111. Вид на телефоне не проверен.

---

## 2026-12-04 19:02 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** исправлена клавиатура при возврате из фона (настройка «Открывать клавиатуру»). На Android `FocusManager` не снимает фокус при уходе в фон (`_respondToLifecycleChange` = false для android/iOS), поле остаётся в фокусе, а система закрывает связь с IME; после возврата `LaunchKeyboard` слал только `TextInput.show`, и Android его игнорировал. Теперь при уже стоящем фокусе фокус снимается и ставится заново через кадр — поле заново подключается к клавиатуре (`setClient` → `show`), как при запуске, плюс прежние повторы показа.
- **Затронутые файлы:**
  - `lib/features/notes/ui/launch_keyboard.dart`
  - `test/app/app_test.dart` (тест возврата из фона)
  - `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* при первом запуске клавиатура открывалась, после сворачивания и возврата — нет.
  - *Что пробовал:* прогнал в тесте полный цикл inactive → hidden → paused → resumed: фокус сохраняется, в журнале ввода только `TextInput.show` без `setClient`.
  - *Что сработало:* переподключение поля через unfocus + requestFocus в следующем кадре. Новый тест без исправления падает, с ним проходит; `flutter test`: 98 из 98. На устройстве не проверено.

---

## 2026-12-04 05:29 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** SQLite, шаги 2–3: корзина, журнал действий, квесты (папки и квесты), команды и шаблоны переведены в базу. Общая таблица `records` (collection, position, data JSON), схема базы 3 (миграция 2→3 добавляет таблицу). `DbListStore<T> extends JsonListStore<T>` (core): разовый перенос из JSON по отметкам в `app_metadata`, JSON не удаляется; без базы или при ошибке чтения — JSON до перезапуска (чтобы не затереть базу). `RecordsDatabase` — интерфейс в core, реализует `JournalDatabase`, подключается в `main.dart`. Резервная копия (`export/data/backup_data.dart`) кладёт актуальные списки из базы под прежними ключами.
- **Затронутые файлы:**
  - `lib/core/storage/{records_database,db_list_store}.dart`, `lib/features/notes/data/{journal_database,notes_repository}.dart`, `lib/main.dart`
  - хранилища в `features/{trash,history,quests,commands,templates}/data/`
  - `lib/features/export/{data/backup_data.dart,ui/export_page.dart}`
  - тесты: `test/core/storage/db_list_store_test.dart`, обновление схемы в `journal_database_test`, `app_test` (корзина в базе), `commands_store_test`, `test/helpers/in_memory_notes.dart`
  - `ARCHITECTURE.md`, `README.md`, `.ai/CONTEXT.md`, `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* отдельные таблицы на каждую функцию потребовали бы, чтобы база (в notes) знала о квестах и командах; хранилища пишут списки целиком.
  - *Что пробовал:* —
  - *Что сработало:* общая таблица `records` со строкой на объект — схема не зависит от функций, интерфейсы хранилищ не изменились, поиск по `json_extract` возможен. `flutter test`: 97 из 97.

---

## 2026-12-04 05:14 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Квесты. (1) Хранение вынесено из `quests_page.dart` в `features/quests/data/quests_store.dart` (`QuestsStore`, ChangeNotifier, JSON в SharedPreferences, те же ключи); общий `QuestsStore.generateId()` вместо трёх копий. (2) `Quest.isCompleted` (JSON `isCompleted`, у старых квестов — false): галочка в списке папки (сохраняется сразу) и в редакторе, зачёркивание, «выполнено: N» у папки. (3) Редактор квеста: `PopScope` + диалог «Сохранить изменения?» (сохранить / не сохранять / отмена), если что-то изменено.
- **Затронутые файлы:**
  - `lib/features/quests/**`, `lib/l10n/*`
  - тесты: `test/features/quests/{quests_store_test,quests_page_test,quest_editing_test}.dart`
  - `ARCHITECTURE.md`, `CHANGELOG.md`, `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* нет.
  - *Что пробовал:* —
  - *Что сработало:* `quest_edit_page.dart` отформатирован `dart format` (экран обёрнут в `PopScope`, отступы сдвинулись). `flutter test`: все проходят.

---

## 2026-12-04 05:06 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Рефакторинг, шаг 4 (переводы). Переводы перенесены из ручной таблицы в `lib/l10n/app_{ru,en,uk,de}.arb` (шаблон — `app_ru.arb`, `l10n.yaml`, `generate: true`, сгенерированные файлы закоммичены). Все строки `isEnglish ? … : …` и `calendarText` в экранах заменены ключами на 4 языках (~90 ключей): корзина, история, команды, квесты, календарь, вкладки, меню. `ActionLog.actionName/actionNameEn` убраны из модели — название действия теперь в `LogsPage`. `calendar_strings.dart` удалён, названия вкладок — `settings/ui/tab_names.dart`.
- **Затронутые файлы:**
  - `lib/l10n/*`, `l10n.yaml`, `pubspec.yaml`
  - экраны в `lib/features/{calendar,commands,history,notes,quests,settings,trash}/ui/`, `history/models/action_log.dart`
  - тесты: `test/l10n/app_localizations_test.dart`, `test/helpers/localized_app.dart`, календарь и порядок вкладок
  - `README.md`, `ARCHITECTURE.md`, `.ai/CONTEXT.md`, `CHANGELOG.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* в русской таблице не было ключей `ukrainian`/`german` (в выборе языка были видны сами ключи) — исправлено отдельным коммитом с тестом. Склонения в корзине и квестах считались вручную и ошибались на 0, 21, 22 — теперь ICU plural.
  - *Что пробовал:* —
  - *Что сработало:* тест сверяет ключи всех ARB-файлов. `flutter test`: 79 из 79.
  - Анализатор: исправлены `RadioGroup` в диалоге локации (+ тест), `onReorderItem` (Flutter сам сдвигает newIndex — ручная поправка убрана), `initialValue` + ключ у выбора вкладки по умолчанию, `withValues`, `context.mounted` после await, порядок `child`, лишний импорт `dart:ui`. Остались только ~40 замечаний про переезд на `material_ui` — записано в долг.

---

## 2026-12-04 04:54 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Рефакторинг, шаг 3 — календарь (1319 → 226 строк экрана) и настройки (660 → 327) разделены. Календарь: `data/calendar_notes.dart` (группировка по дням, поиск `#команд`, текст дня, запись локации), `calendar_day_row.dart` (заголовок и строка дня), `calendar_day_menu.dart`, `location_dialog.dart`, `calendar_strings.dart`. Удалены 12 `debugPrint`, неиспользуемые `_buildDateCell`/`_buildNotesCell`/`_defaultMaxNotes`. Настройки: `tab_order_page.dart` на `TabSettings`, `about_app_dialog.dart`, `data/ui_preferences.dart` (ключ анимаций — одно место вместо двух), `data/notes_statistics.dart`.
- **Затронутые файлы:**
  - `lib/features/calendar/**`, `lib/features/settings/**`, `lib/features/notes/ui/notes_page.dart`
  - тесты: `calendar_notes_test` (новый, вместо фиктивных «утилит»), `tab_order_page_test` (новый)
  - `ARCHITECTURE.md`, `CHANGELOG.md`, `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* нет.
  - *Что пробовал:* —
  - *Что сработало:* состояние развёрнутых дней сведено к `Set` дней текущего месяца, очищаемому при смене месяца (раньше то же делалось сбросом карты во время build). Пересборка списка по счётчику и восстановление прокрутки сохранены как были. `flutter test`: 68 из 68.

---

## 2026-12-04 04:47 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Рефакторинг, шаг 2 — `notes_page.dart` (1633 → ~530 строк) разделён: `NotesController` (записи + «История» + корзина), `ActionLogStore`, `TrashStore`, `CommandsStore`, `TemplatesStore`, `TabSettings`, `NotesSessionStore`, общий `JsonListStore` и `date_format`; UI — `NotesTab`, `DaySection` (две копии плитки записи сведены в одну), `note_dialogs`, `CapitalizeNewLineFormatter`, mixin `LaunchKeyboard`, `welcome_dialog` (onboarding), `home_widget_launch` (виджет; настройки тоже пользуются им). `ARCHITECTURE.md` обновлён.
- **Затронутые файлы:**
  - `lib/features/notes/ui/notes_page.dart` и новые файлы в `lib/core/`, `lib/features/{notes,history,trash,commands,templates,settings,onboarding,home_widget}/`
  - `lib/features/settings/ui/settings_page.dart`
  - тесты: `notes_controller_test`, `trash_store_test`, `action_log_store_test`, `commands_store_test`, `tab_settings_test`; `app_test` (isNewNoteUri)
  - `ARCHITECTURE.md`, `CHANGELOG.md`, `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* при восстановлении незаконченной правки, если запись не найдена, открывался диалог для пустой записи (проверка `createdAt == DateTime.now()` никогда не срабатывала).
  - *Что пробовал:* —
  - *Что сработало:* теперь правка сбрасывается. Раскрытые дни хранятся на экране (не в вкладке), чтобы не сбрасываться при переключении вкладок. `flutter test`: 61 из 61.

---

## 2026-12-04 04:41 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Рефакторинг, шаг 1 — структура по функциям: `lib/app/` (MyApp, наблюдатель навигации), `lib/core/debug/` (журнал отладки, подключение к ошибкам — вынесено из `main.dart`), `lib/features/<функция>/models|data|ui` (notes, calendar, quests, trash, history, commands, templates, export, settings, developers). Тесты повторяют структуру. Все импорты внутри проекта — абсолютные `package:`. Удалены неиспользуемые `note_item`, `note_list`, `day_section`, `template_selector`, `templates_page`. Создан `ARCHITECTURE.md` (дерево, назначение файлов, правила зависимостей, хранение данных, как добавить функцию, известный долг); в `.ai/CONTEXT.md` — обязательное чтение и обновление `ARCHITECTURE.md`, правила раскладки и «рефакторинг без изменения поведения»; README ссылается на `ARCHITECTURE.md`. Поведение не менялось.
- **Затронутые файлы:**
  - все файлы `lib/` и `test/` (перенос, импорты)
  - `lib/app/app.dart`, `lib/core/debug/error_hooks.dart` (новые, из `main.dart`)
  - `ARCHITECTURE.md`, `README.md`, `CHANGELOG.md`, `.ai/CONTEXT.md`, `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* `dart format` по всему проекту дал огромный шумовой дифф.
  - *Что пробовал:* форматирование вместе с переносом.
  - *Что сработало:* перенос без форматирования (git видит переименования), форматирование — отдельно, если понадобится. `flutter test`: 52 из 52, `flutter analyze` без ошибок.

---

## 2026-12-04 04:25 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Журнал отладки: `DebugLog` (файл, 500 строк, уровни INFO/WARN/ERROR), перехват `FlutterError.onError` и `PlatformDispatcher.onError`, строка о запуске (версия, режим сборки, ОС), итог переноса в SQLite и запасной режим, ошибки сохранения записей. В настройках — раскрывающийся раздел «Для разработчиков» → «Журнал отладки» (копировать, поделиться файлом, очистить). Строки RU/EN/UK/DE.
- **Затронутые файлы:**
  - `lib/debug/debug_log.dart`
  - `lib/pages/debug_log_page.dart`
  - `lib/pages/settings_page.dart`
  - `lib/main.dart`
  - `lib/data/notes_repository.dart`
  - `lib/pages/notes_page.dart`
  - `lib/l10n/app_localizations.dart`
  - `test/debug_log_test.dart`, `test/settings_about_test.dart`
  - `CHANGELOG.md`, `.ai/CONTEXT.md`, `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* настоящего журнала отладки не было — только «История» действий и `debugPrint` в календаре (видно лишь в консоли).
  - *Что пробовал:* —
  - *Что сработало:* `flutter test`: 52 из 52.

---

## 2026-12-04 04:20 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Клавиатура при запуске: при возврате из настроек, меню «⋯» или диалогов Flutter возвращал фокус в поле ввода и открывал клавиатуру. Теперь `NotesPage` подписан на `routeObserver` (`lib/route_observer.dart`, `navigatorObservers` в `MaterialApp`): `didPushNext` снимает фокус с поля, `didPopNext` — страховка. При возврате приложения из фона (`AppLifecycleState.resumed`) и включённой настройке поле получает фокус и клавиатуру, если сверху нет других экранов.
- **Затронутые файлы:**
  - `lib/route_observer.dart`
  - `lib/main.dart`
  - `lib/pages/notes_page.dart`
  - `test/widget_test.dart`
  - `CHANGELOG.md`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* сообщение владельца с видео: клавиатура открывалась после выхода из настроек и после закрытия меню «⋯».
  - *Что пробовал:* —
  - *Что сработало:* новый тест (меню, настройки, возврат из фона) падает без исправления и проходит с ним. `flutter test`: 46 из 46.

---

## 2026-12-04 04:16 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Шаг 1 переезда на SQLite: экраны записей, экспорт и статистика работают через новый `NotesRepository` поверх `JournalDatabase` (Drift). Перенос из `notes_json` — один раз в транзакции, JSON остаётся копией. Если база не открылась — запасной режим на `notes_json`. В базе добавлены `getAllActiveNotes` и `restoreActiveNote`. Ошибки сохранения показываются снэкбаром (`storage_error`, RU/EN/UK/DE); текст новой записи при ошибке возвращается в поле.
- **Затронутые файлы:**
  - `lib/data/notes_repository.dart`
  - `lib/data/journal_database.dart`
  - `lib/pages/notes_page.dart`
  - `lib/pages/export_page.dart`
  - `lib/pages/settings_page.dart`
  - `lib/l10n/app_localizations.dart`
  - `test/helpers/in_memory_notes.dart`
  - `test/notes_repository_test.dart`
  - `test/widget_test.dart`, `test/notes_page_actions_test.dart`, `test/settings_about_test.dart`
  - `README.md`, `CHANGELOG.md`, `.ai/CONTEXT.md`, `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* в интерфейсе `Note.createdAt` изменяемый и означает время записи; в базе это `entry_at`, а `created_at` неизменяем. Виджет-тесты без подмены базы не видели записи.
  - *Что пробовал:* —
  - *Что сработало:* репозиторий отдаёт экрану `createdAt = entry_at` (локальное), правки даты идут в `moveActiveNote`. Тестам — база в памяти через `useInMemoryNotes()`. `flutter test`: 45 из 45.

---

## 2026-12-04 04:09 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Добавлен файл `LICENSE` (MIT, Copyright (c) 2026 Evgeniy Tsupikov), в README — ссылка на него.
- **Затронутые файлы:**
  - `LICENSE`
  - `README.md`
  - `CHANGELOG.md`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* при обзоре хранилища выяснилось, что `JournalDatabase` (Drift) нигде в приложении не используется: записи по-прежнему читаются и пишутся в `notes_json` в SharedPreferences.
  - *Что пробовал:* —
  - *Что сработало:* —

---

## 2026-12-04 01:33 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** В приветственном окне добавлен выбор языка (Русский / English / Українська / Deutsch). Язык меняется сразу: диалог берёт тексты из своего контекста и перестраивается вместе с приложением. Подсказка изменена на «Язык и тему можно выбрать сейчас или позже в настройках.» (RU/EN/UK/DE). Содержимое окна прокручивается на маленьких экранах.
- **Затронутые файлы:**
  - `lib/pages/notes_page.dart`
  - `lib/l10n/app_localizations.dart`
  - `test/widget_test.dart`
  - `CHANGELOG.md`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* раньше `l10n` брался до открытия диалога, и после смены языка окно осталось бы на старом языке.
  - *Что пробовал:* —
  - *Что сработало:* `AppLocalizations.of(context)` внутри `builder`. Новый тест: выбор English → заголовок «Hi!», `languageCode = en`. `flutter test` (40) проходит.

---

## 2026-12-04 01:07 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** По умолчанию — тёмная тема (`isDarkTheme ?? true`): у тех, кто тему не выбирал, приложение откроется тёмным. В приветственном окне добавлены строка «Тему можно выбрать сейчас или позже в настройках.» (RU/EN/UK/DE) и переключатель «Тёмная тема», который меняет тему сразу. Подготовлен стабильный релиз: версия `1.3.0+8`, раздел `[1.3.0]` в CHANGELOG, статус в README. Дальше — PR `beta` → `main`.
- **Затронутые файлы:**
  - `lib/main.dart`
  - `lib/pages/notes_page.dart`
  - `lib/l10n/app_localizations.dart`
  - `test/widget_test.dart`
  - `pubspec.yaml`
  - `CHANGELOG.md`
  - `README.md`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* —
  - *Что пробовал:* —
  - *Что сработало:* тест: переключатель в приветствии сразу меняет тему приложения и сохраняет её. `flutter test` (39) проходит. Владелец сообщил, что год записей лежит в старой сборке из Android Studio (debug-подпись), — перенос данных отдельно.

---

## 2026-12-04 00:42 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** В репозиторий добавлена общая конфигурация запуска для Android Studio: `.run/Captain's Journal (dev).run.xml` (тип Flutter, `lib/main.dart`). После открытия проекта кнопка Run ▶ сразу запускает приложение, ничего не нужно настраивать вручную. Нужен установленный плагин Flutter. README обновлён. Изменение добавлено в PR с исправлением клавиатуры.
- **Затронутые файлы:**
  - `.run/Captain's Journal (dev).run.xml`
  - `README.md`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* у владельца в Android Studio было «Add Configuration» и неактивная кнопка Run; вручную создавалась конфигурация типа «Android App» с ошибкой «Module not specified».
  - *Что пробовал:* —
  - *Что сработало:* `.run/` не попадает под `.gitignore` (там только `.idea/` и `*.iml`), поэтому конфигурация общая для всех клонов.

---

## 2026-12-04 00:35 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Исправлено: при включённой настройке «Открывать клавиатуру» (и при нажатии на виджет) курсор вставал в поле, а клавиатура не появлялась. Причина: при запуске Android игнорирует запрос клавиатуры, пока окно приложения не получило фокус. Теперь после фокуса поля запрос `TextInput.show` повторяется через 150, 400, 800 и 1500 мс, но только пока поле в фокусе. Версия `1.3.0-beta.4+7`.
- **Затронутые файлы:**
  - `lib/pages/notes_page.dart`
  - `test/widget_test.dart`
  - `pubspec.yaml`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* владелец проверил `1.3.0-beta.3`: курсор есть, клавиатуры нет.
  - *Что пробовал:* `windowSoftInputMode=stateAlwaysVisible` отклонён: он открывал бы клавиатуру при каждом запуске, без учёта настройки.
  - *Что сработало:* повторы показа. Тест проверяет, что после фокуса запрос клавиатуры повторяется. Реальное поведение проверит владелец на телефоне.

---

## 2026-12-04 00:00 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Экспорт вынесен в отдельное меню: в настройках (раздел «Данные») остался пункт «Экспорт и резервная копия», он открывает `ExportPage` с экспортом в Markdown. Сюда же позже добавятся импорт и восстановление из копии. Логика экспорта перенесена из `settings_page.dart` без изменений. Изменение добавлено в PR с виджетом (`1.3.0-beta.3`).
- **Затронутые файлы:**
  - `lib/pages/export_page.dart` (новый)
  - `lib/pages/settings_page.dart`
  - `lib/l10n/app_localizations.dart`
  - `test/settings_about_test.dart`
  - `README.md`, `CHANGELOG.md`, `.ai/CONTEXT.md`, `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* —
  - *Что пробовал:* —
  - *Что сработало:* тест: на главном экране настроек кнопки экспорта нет, меню открывает страницу с ней. `flutter test` (39) проходит.

---

## 2026-12-03 23:53 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Виджет главного экрана (вариант 1, согласован с владельцем по его картинке): скруглённая полоса «Введите заметку…» со стрелкой ➤ в цветах поля ввода приложения, светлая и тёмная тема, тексты RU/EN/UK/DE через ресурсы Android, размер 4×1 с растягиванием по ширине. Нажатие открывает `MainActivity` со ссылкой `captainsjournal://new-note` (`HomeWidgetLaunchIntent`). `NotesPage` при запуске с виджета или по нажатию на него, когда приложение уже открыто (`HomeWidget.widgetClicked`), переключается на вкладку «Заметки» и ставит курсор в поле ввода; если поле уже в фокусе, показывает клавиатуру. В настройках (Интерфейс) кнопка «Добавить виджет на главный экран» — `requestPinWidget`, а если лаунчер его не поддерживает, подсказка, как добавить вручную. Версия `1.3.0-beta.3+6`.
- **Затронутые файлы:**
  - `android/app/src/main/kotlin/com/example/flutter_test_logger/NoteInputWidgetProvider.kt`
  - `android/app/src/main/res/layout/note_input_widget.xml`
  - `android/app/src/main/res/xml/note_input_widget_info.xml`
  - `android/app/src/main/res/drawable/widget_input_background.xml`, `ic_widget_send.xml`
  - `android/app/src/main/res/values*/widget_colors.xml`, `widget_strings.xml`
  - `android/app/src/main/AndroidManifest.xml`
  - `lib/pages/notes_page.dart`, `lib/pages/settings_page.dart`, `lib/l10n/app_localizations.dart`
  - `test/widget_test.dart`
  - `pubspec.yaml`, `pubspec.lock`
  - `README.md`, `CHANGELOG.md`, `.ai/CONTEXT.md`, `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* настоящего текстового поля в виджете Android быть не может.
  - *Что пробовал:* —
  - *Что сработало:* виджет только выглядит как поле и открывает приложение для ввода. `requestPinWidget` использует полное имя класса (`com.example.flutter_test_logger.…`), потому что `applicationId` у беты и Dev другой. Локально `flutter test` (38) проходит; сборку проверяет CI, внешний вид и поведение — владелец на телефоне.

---

## 2026-12-03 23:45 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Debug-сборка (запуск из IDE, `flutter run`) — отдельное приложение: `applicationIdSuffix ".dev"`, название «Dev Captain's Journal» (для беты — «Dev β Captain's Journal»). Теперь её можно ставить на телефон рядом с релизом и бетой, без конфликта подписей и без риска для данных. В CI добавлена сборка `flutter build apk --debug`. В README — инструкция для Android Studio.
- **Затронутые файлы:**
  - `android/app/build.gradle.kts`
  - `.github/workflows/ci.yml`
  - `README.md`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* владелец создал в Android Studio конфигурацию типа «Android App» («Module not specified»), а для Flutter нужна конфигурация «Flutter». Debug-сборка с тем же `applicationId`, что и у релиза, не ставится поверх подписанного релиза (другая подпись).
  - *Что пробовал:* —
  - *Что сработало:* отдельный `applicationId` для debug. Проверяется сборкой debug APK в CI (локально нет Android SDK).

---

## 2026-12-03 23:41 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Настройка «Интерфейс → При запуске → Открывать клавиатуру» (ключ `keyboard_on_launch`, по умолчанию выключена, RU/EN/UK/DE). Если она включена, после запуска (и после приветствия, если оно показывается) поле новой записи получает фокус. `NoteInput` принимает внешний `focusNode`. Вкладки строятся асинхронно, поэтому фокус ставится, как только поле появилось на экране: флаг `_pendingLaunchFocus` и повтор после каждой отрисовки. Изменение добавлено в PR бета-версии `1.3.0-beta.2`.
- **Затронутые файлы:**
  - `lib/widgets/note_input.dart`
  - `lib/pages/notes_page.dart`
  - `lib/pages/settings_page.dart`
  - `lib/l10n/app_localizations.dart`
  - `test/widget_test.dart`
  - `README.md`
  - `CHANGELOG.md`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* при первой отрисовке экрана поля ввода ещё нет: показывается загрузка, пока создаются вкладки.
  - *Что пробовал:* —
  - *Что сработало:* отложенный фокус после построения поля. Тесты: настройка включена — поле в фокусе, по умолчанию — не в фокусе. `flutter test` (37) проходит. Если вкладкой по умолчанию выбран не «Заметки», фокус ставится, когда пользователь перейдёт на неё.

---

## 2026-12-03 23:36 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Приветственное окно при первом запуске: заголовок «Привет!» (RU/EN/UK/DE), текст из описания приложения (`about_dialog_content`), кнопка «ОК». Показ отмечается флагом `welcome_shown` в SharedPreferences, поэтому окно появляется один раз. Его увидят и те, кто обновляется с прежней версии, — тоже один раз. Окно закрывается только кнопкой. Добавлено в тот же PR, что и переименование беты (версия `1.3.0-beta.2`).
- **Затронутые файлы:**
  - `lib/pages/notes_page.dart`
  - `lib/l10n/app_localizations.dart`
  - `test/widget_test.dart`
  - `test/notes_page_actions_test.dart`
  - `CHANGELOG.md`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* окно перекрывало экран в существующих виджет-тестах.
  - *Что пробовал:* —
  - *Что сработало:* в этих тестах задан `welcome_shown: true`; добавлен тест «окно показывается только при первом запуске». `flutter test` (35) проходит.

---

## 2026-12-03 23:33 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Бета-приложение переименовано в «β Captain's Journal»: буква β стоит в начале названия, чтобы бету было легко отличить на экране телефона. Версия поднята до `1.3.0-beta.2+5`. Первая бета `v1.3.0-beta.1` проверена владельцем: вторая иконка появилась, основное приложение не затронуто, экспорт в ZIP работает.
- **Затронутые файлы:**
  - `android/app/build.gradle.kts`
  - `pubspec.yaml`
  - `.github/workflows/release.yml`
  - `README.md`
  - `CHANGELOG.md`
  - `.ai/CONTEXT.md`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* —
  - *Что пробовал:* —
  - *Что сработало:* `applicationId` беты не менялся, поэтому новая бета ставится поверх `1.3.0-beta.1` с сохранением её данных.

---

## 2026-12-03 22:45 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Первая бета. Владелец создал ветку `beta` с той же защитой, что у `main` (проверка `build`, ветка должна быть актуальной). PR с экспортом в Markdown перенаправлен в `beta`, версия поднята до `1.3.0-beta.1+4`. Раздела `[1.3.0-beta.1]` в CHANGELOG нет: заметки к бете берутся из `[Unreleased]`.
- **Затронутые файлы:**
  - `pubspec.yaml`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* сборка беты (`CJ_BETA=true`, отдельное приложение) ещё ни разу не запускалась.
  - *Что пробовал:* —
  - *Что сработало:* CI для PR в `beta` собирает APK как бету — это первая проверка gradle-настроек беты.

---

## 2026-12-03 16:11 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Экспорт в Markdown для Obsidian (Настройки → Данные). ZIP содержит `Captain's Journal/ГГГГ-ММ-ДД.md` с frontmatter `date`, `notes`, `location` (последнее значение `#location` за день), `source` и списком `- ЧЧ:ММ текст`; многострочные записи идут с отступом. Также в архиве `backup/shared_preferences.json` — полная копия всех ключей. Архив пишется во временную папку и отдаётся в системное меню «Поделиться». Логика вынесена в `lib/export/markdown_export.dart` и покрыта тестами. Новые зависимости: `archive`, `share_plus`, `path_provider`. Работа идёт через PR в `main`: владелец решил создать `beta` позже.
- **Затронутые файлы:**
  - `lib/export/markdown_export.dart`
  - `lib/pages/settings_page.dart`
  - `lib/l10n/app_localizations.dart`
  - `test/markdown_export_test.dart`
  - `pubspec.yaml`
  - `pubspec.lock`
  - `windows/flutter/*` (сгенерировано `pub get`)
  - `README.md`
  - `CHANGELOG.md`
  - `.ai/CONTEXT.md`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* владелец переносит записи (около года в КЖ и около двух лет в Google Таблице) в Obsidian на ПК, а вытащить записи из телефона было нельзя.
  - *Что пробовал:* —
  - *Что сработало:* экспорт сделан до перехода на SQLite: он только читает данные и заодно даёт резервную копию перед миграцией. Стабильных id в файлах пока нет — они появятся с SQLite. Локально `flutter test` (34) и `flutter analyze` проходят; сборка APK и меню «Поделиться» проверяются в CI и на телефоне.

---

## 2026-12-03 15:39 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** README приведён в соответствие с кодом. Добавлены раздел «Установка на телефон» (APK из Releases, бета — отдельное приложение), квесты, команда `#location`, копирование одной записи, кнопка ⓘ, четыре языка, настройки вкладок и анимаций, экран «О приложении». Обновлены статус (1.2.0), требования, структура проекта, зависимости, раздел «Разработка» (проверки перед PR, шаги добавления языка) и автор (сайт). Отмечено, что файла `LICENSE` в репозитории нет.
- **Затронутые файлы:**
  - `README.md`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* README описывал версию 1.0.0: два языка, несуществующий `note_list.dart`, ссылку на отсутствующий `LICENSE`; не упоминал квесты и команды.
  - *Что пробовал:* —
  - *Что сработало:* описание сверено с `lib/`, `pubspec.yaml` и `main.dart`. Страница шаблонов (`templates_page.dart`) есть в коде, но в интерфейсе на неё нет перехода, поэтому в возможностях она не указана.

---

## 2026-12-03 15:19 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Две ветки: `main` (стабильная) и `beta` (тестовая). Кнопка Run workflow с `beta` выпускает pre-release `X.Y.Z-beta.N`, с `main` — только `X.Y.Z`. Бета-сборка (`CJ_BETA=true`) — отдельное приложение: `applicationIdSuffix ".beta"`, название «Captain's Journal β» через `manifestPlaceholders["appLabel"]`, свои данные. CI запускается и на пуш в `beta`, PR в `beta` собираются как бета. Для беты заметки берутся из раздела версии, иначе из `[Unreleased]`. Добавлен `concurrency`, чтобы двойное нажатие не запускало две сборки параллельно.
- **Затронутые файлы:**
  - `.github/workflows/release.yml`
  - `.github/workflows/ci.yml`
  - `android/app/build.gradle.kts`
  - `android/app/src/main/AndroidManifest.xml`
  - `README.md`
  - `CHANGELOG.md`
  - `.ai/CONTEXT.md`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* владелец хочет тестировать новые версии, не рискуя основным дневником (впереди перенос записей в SQLite). При выпуске 1.2.0 кнопку нажали дважды — запустились две параллельные сборки.
  - *Что пробовал:* —
  - *Что сработало:* шаг проверки версии прогнан локально с подставным `gh`: main+стабильная, main+бета (ошибка), beta+бета, beta+стабильная (ошибка), чужая ветка (ошибка), пуш бета-тега. Сборка Android проверяется в CI (локально нет Android SDK); бета-сборка на GitHub ещё не проверена.

---

## 2026-12-03 14:47 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Релиз можно запустить кнопкой Run workflow (`workflow_dispatch`) — в том числе из мобильного приложения GitHub. Запуск разрешён только с `main`; версия и тег `vX.Y.Z` берутся из `pubspec.yaml`, тег создаётся `gh release create --target <commit>`; если такой тег уже есть — остановка с ошибкой. Запуск по пушу тега работает как раньше. README: раздел «Релизы».
- **Затронутые файлы:**
  - `.github/workflows/release.yml`
  - `README.md`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* владелец хочет выпускать релизы с телефона, где нет git; создание релиза вручную на сайте конфликтует с workflow (релиз уже существует).
  - *Что пробовал:* —
  - *Что сработало:* шаг проверки версии прогнан локально с подставным `gh`: ручной запуск с main, тег уже существует, не main, пуш тега, несовпадение версии. Сам ручной запуск на GitHub ещё не проверен.

---

## 2026-12-03 00:53 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Подготовлен выпуск 1.2.0 (`pubspec.yaml` → `1.2.0+3`, раздел `[1.2.0]` в `CHANGELOG.md`; новые функции — минорная версия). Зафиксировано решение владельца по итогам: сейчас — ручной ввод, ИИ — позже, опционально, локально; облако — только после предупреждения. Обновлены дорожная карта README и раздел «Принципы продукта» в `.ai/CONTEXT.md`.
- **Затронутые файлы:**
  - `pubspec.yaml`
  - `CHANGELOG.md`
  - `README.md`
  - `.ai/CONTEXT.md`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* нет.
  - *Что пробовал:* —
  - *Что сработало:* порядок работ согласован с владельцем: релиз 1.2.0 → перевод записей на SQLite → итог дня вручную в окне ⓘ → итоги недели/месяца/года.

---

## 2026-12-03 00:48 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** В заголовок дня на экране записей добавлена кнопка ⓘ: диалог с датой и количеством записей за день (RU/EN/UK/DE). Задел под будущую сводку дня. Количество считается из уже загруженного списка записей, хранилище не менялось.
- **Затронутые файлы:**
  - `lib/pages/notes_page.dart`
  - `lib/l10n/app_localizations.dart`
  - `test/notes_page_actions_test.dart` (переименован из `test/note_copy_test.dart`, добавлен тест кнопки ⓘ)
  - `CHANGELOG.md`, `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* первый вариант теста ставил записи на «сейчас» и «сейчас минус секунда» — около полуночи они попали бы в разные дни.
  - *Что пробовал:* —
  - *Что сработало:* записи на 12:00 и 11:00 сегодняшнего дня и 12:00 вчерашнего. Все 29 тестов проходят.
- **Состояние хранилища на момент записи (для следующих агентов):** UI читает и пишет записи только через SharedPreferences (JSON под ключом `notes_json`, корзина — `deleted_notes_json`, журнал действий — `action_logs_json`). `lib/data/journal_database.dart` (Drift/SQLite) нигде в UI не используется.

---

## 2026-12-03 00:43 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** В меню долгого нажатия на запись (экран записей, `_DaySection`, оба варианта — с анимацией и без) добавлен пункт «Копировать»: копирует текст записи без времени и показывает уведомление «Запись скопирована» (RU/EN/UK/DE).
- **Затронутые файлы:**
  - `lib/pages/notes_page.dart`
  - `lib/l10n/app_localizations.dart`
  - `test/note_copy_test.dart` (позже переименован в `test/notes_page_actions_test.dart`)
  - `CHANGELOG.md`, `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* нет.
  - *Что пробовал:* —
  - *Что сработало:* виджет-тест проверяет пункт меню, содержимое буфера и уведомление; все тесты проходят. Меню календаря и старый неиспользуемый `lib/widgets/day_section.dart` не менялись.

---

## 2026-12-03 00:30 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Диалог «О приложении» в настройках: название, описание (open source), версия из сборки, ссылка на репозиторий GitHub, «Created by Evgeniy Tsupikov» и ссылка на https://evgeniy-tsupikov.com/. Строка версии в настройках тоже берётся из сборки вместо захардкоженной `1.0.0`. Тексты на RU/EN/UK/DE.
- **Затронутые файлы:**
  - `lib/pages/settings_page.dart`
  - `lib/l10n/app_localizations.dart`
  - `android/app/src/main/AndroidManifest.xml` (`<queries>` для открытия https-ссылок)
  - `pubspec.yaml`, `pubspec.lock`, сгенерированные списки плагинов linux/windows
  - `test/settings_about_test.dart`
  - `CHANGELOG.md`, `.ai/CHANGELOG_AI.md`
- **Новые зависимости:**
  - `package_info_plus` — версия приложения из сборки; без неё номер пришлось бы править руками при каждом релизе (так и устарел `1.0.0`).
  - `url_launcher` — открытие ссылок во внешнем браузере; встроенных средств Flutter для этого нет.
- **Проблемы, попытки и решения:**
  - *Проблемы:* в виджет-тесте нажатие не попадало в нижний пункт ленивого списка.
  - *Что пробовал:* `ensureVisible` без прокрутки — элемент ещё не построен.
  - *Что сработало:* `scrollUntilVisible` + `ensureVisible`. Все 27 тестов проходят, ошибок анализатора нет; на устройстве не проверено.

---

## 2026-12-03 00:00 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** В `release.yml` имя ключа подписи задано явно (`upload`) вместо секрета `ANDROID_KEY_ALIAS`; перед сборкой workflow открывает keystore, выводит список ключей и SHA-256-отпечатки и останавливается с понятной ошибкой, если пароль не подходит или ключа `upload` нет.
- **Затронутые файлы:**
  - `.github/workflows/release.yml`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* релиз `v1.1.0` падал на подписи: сначала «keystore password was incorrect» (исправлено владельцем в секретах), затем «No key with alias … found» — значение алиаса скрыто в логах, причину по логу не увидеть.
  - *Что пробовал:* перезапуск после обновления секрета `ANDROID_KEY_ALIAS` — ошибка повторилась.
  - *Что сработало:* шаг проверен локально на тестовом keystore: верные данные, неверный алиас, неверный пароль. Секрет `ANDROID_KEY_ALIAS` больше не используется и может быть удалён.

---

## 2026-12-02 23:26 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Android-сборка приведена к шаблону Flutter 3.50: Gradle 8.12 → 9.5.0, AGP 8.9.1 → 9.3.1, Kotlin 2.1.0 → 2.4.20, Java 11 → 17, `kotlinOptions` заменён на `kotlin { compilerOptions }`, плагин `kotlin-android` убран из `app` (как в шаблоне), в `gradle.properties` флаги `android.newDsl=false` и `android.builtInKotlin=false` вместо `android.enableJetifier`.
- **Затронутые файлы:**
  - `android/gradle/wrapper/gradle-wrapper.properties`
  - `android/settings.gradle.kts`
  - `android/gradle.properties`
  - `android/app/build.gradle.kts`
  - `CHANGELOG.md`, `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* CI на `main` упал на `flutter build apk`: «Gradle 8.12.0 is lower than Flutter's minimum supported version of 9.3.1».
  - *Что пробовал:* сверил файлы с шаблонами `flutter_tools/templates/app` из Flutter 3.50.1; Android SDK в среде недоступен (dl.google.com заблокирован).
  - *Что сработало:* проверка сборки — CI этого PR.

---

## 2026-12-02 23:20 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Исправлена сборка, сломанная правкой от 2026-11-22 (выявлено первым запуском релиза `v1.1.0`): `drift_flutter` поднят до `^0.3.1` (0.2.x несовместим с `drift ^2.32`), `Variable.withNullable` заменён на `Variable(...)`, `Note.createdAt` снова изменяемый и при загрузке из JSON переводится в местное время (экран менял дату через это поле и выводил часы в UTC). Тесты: исправлена проверка исключения в `journal_database_test`, тесты календаря больше не зависят от текущего месяца (новый параметр `CalendarViewPage.initialMonth`) и ожидают текущий формат даты, шаблонный `widget_test` заменён проверкой запуска приложения. Добавлен CI (`.github/workflows/ci.yml`): анализ, тесты и сборка APK на каждый PR.
- **Затронутые файлы:**
  - `pubspec.yaml`, `pubspec.lock`
  - `linux/flutter/generated_plugins.cmake`, `windows/flutter/generated_plugins.cmake`
  - `lib/data/journal_database.dart`
  - `lib/models/note.dart`
  - `lib/pages/calendar_view_page.dart`
  - `test/journal_database_test.dart`, `test/calendar_view_page_test.dart`, `test/widget_test.dart`
  - `.github/workflows/ci.yml`
  - `CHANGELOG.md`, `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* `flutter pub get` не разрешал зависимости; 4 ошибки компиляции в `lib/`; 15 из 22 тестов падали (тесты календаря проходили только в декабре 2025).
  - *Что пробовал:* установил Flutter 3.50.1 (как в CI) во временную папку, воспроизвёл ошибки, проверил `flutter analyze` и `flutter test`.
  - *Что сработало:* 26/26 тестов проходят, ошибок анализатора нет. Сборка APK локально не проверена (нет Android SDK) — её проверяет CI.

---

## 2026-12-02 23:01 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Время записей журнала приведено к берлинскому (Europe/Berlin). Для прошлых записей без точного времени взято время соответствующих коммитов. В `.ai/CONTEXT.md` закреплено правило: время записей — текущее берлинское, с пометкой CET/CEST.
- **Затронутые файлы:**
  - `.ai/CHANGELOG_AI.md`
  - `.ai/CONTEXT.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* у прошлых записей время не было зафиксировано.
  - *Что пробовал:* сопоставил записи с коммитами по содержанию и порядку.
  - *Что сработало:* время коммитов в часовом поясе Europe/Berlin; оно может отличаться от фактического времени изменения на несколько минут.

---

## 2026-12-02 22:39 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** `applicationId` сменён на `io.github.evgeniytsupikov.captainsjournal` (по решению владельца; `namespace` и пакет `MainActivity` не менялись). Подготовлен выпуск 1.1.0: `pubspec.yaml` → `1.1.0+2`, раздел `[1.1.0]` в `CHANGELOG.md`.
- **Затронутые файлы:**
  - `android/app/build.gradle.kts`
  - `pubspec.yaml`
  - `CHANGELOG.md`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* смена идентификатора делает 1.1.0 отдельным приложением; данные 1.0.0 не переносятся автоматически. Сборка не проверена (нет Flutter).
  - *Что пробовал:* —
  - *Что сработало:* `applicationId` теперь нельзя менять после релиза — отмечено комментарием в Gradle.

---

## 2026-12-02 22:23 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Release-сборка Android подписывается ключом из `android/key.properties` (локально или созданным в CI из GitHub Secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`); без файла остаётся debug-подпись. Workflow релиза прерывается, если секреты не заданы.
- **Затронутые файлы:**
  - `android/app/build.gradle.kts`
  - `.github/workflows/release.yml`
  - `CHANGELOG.md`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* Flutter в среде отсутствует, сборка не проверена; `applicationId` пока шаблонный (`com.example.flutter_test_logger`), его смена ждёт решения владельца.
  - *Что пробовал:* проверил синтаксис YAML.
  - *Что сработало:* стандартная схема подписи Flutter через `key.properties` без новых зависимостей; `key.properties` и `*.jks` уже в `android/.gitignore`.

---

## 2026-12-02 22:17 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Обновлён `.ai/CONTEXT.md`: правило вести `CHANGELOG.md` (раздел Unreleased), раздел о секретах, актуальный список файлов (Drift-хранилище, `dev.notes`, файлы релизов), уточнён пункт о фиксации правил. Из репозитория удалена случайно закоммиченная пара SSH-ключей в корне; в `.gitignore` добавлены шаблоны ключей и секретов.
- **Затронутые файлы:**
  - `.ai/CONTEXT.md`
  - `.gitignore`
  - удалённые файлы ключа в корне репозитория
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* ключ остаётся в истории git (первый коммит), репозиторий публичный.
  - *Что пробовал:* удаление файлов обычным коммитом; переписывание истории не выполнялось без согласия владельца.
  - *Что сработало:* файлы удалены из рабочей версии и игнорируются; ключ нужно считать скомпрометированным и отозвать там, где он был добавлен.

---

## 2026-12-02 22:08 CET

- **AI-агент и версия:** Claude Code
- **Суть изменения:** Добавлена история релизов: пользовательский `CHANGELOG.md` (Keep a Changelog, SemVer), скрипт `tool/release_notes.sh` для извлечения раздела версии и workflow `.github/workflows/release.yml`, который по тегу `vX.Y.Z` сверяет версию с `pubspec.yaml`, запускает тесты, собирает APK и публикует GitHub Release. В README описан процесс выпуска.
- **Затронутые файлы:**
  - `CHANGELOG.md`
  - `tool/release_notes.sh`
  - `.github/workflows/release.yml`
  - `README.md`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* Flutter в среде отсутствует, сборка в CI локально не проверена. Release-сборка Android подписывается debug-ключом (так настроено в `android/app/build.gradle.kts`), а в CI он каждый раз новый, поэтому APK разных релизов не установятся поверх друг друга.
  - *Что пробовал:* проверил скрипт извлечения заметок на существующей версии, разделе Unreleased и отсутствующей версии; синтаксис YAML workflow.
  - *Что сработало:* релизный процесс работает без новых зависимостей; настройка постоянного ключа подписи оставлена отдельной задачей.

---

## 2026-11-22 01:44 CET

- **AI-агент и версия:** GitHub Copilot (версия не определена в среде)
- **Суть изменения:** Расширена схема Drift-хранилища активных записей: UUIDv7 стал идентификатором записи, фактическое время создания и дата записи разделены на `createdAt`/`entryAt`, временные метки переведены в UTC. Добавлены загрузка выбранного месяца, создание, изменение текста, перенос записи, мягкое удаление и транзакционная миграция legacy-данных с сохранением JSON до подтверждения успешного завершения.
- **Затронутые файлы:**
  - `pubspec.yaml`
  - `lib/models/note.dart`
  - `lib/data/journal_database.dart`
  - `test/journal_database_test.dart`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* инструмент не запускал Flutter-команды и не имел доступной рабочей копии для точечного обновления экрана `lib/pages/notes_page.dart`; поэтому экран пока продолжает читать прежний JSON и автономный слой не проверен компиляцией.
  - *Что пробовал:* изучил формат старых записей, выбрал UTC-хранилище для обеих временных меток и повторно безопасную миграцию. Для старых данных `createdAt` и `entryAt` принимаются как одно приближённое значение.
  - *Что сработало:* подготовлен атомарный миграционный путь без удаления исходного JSON до записи маркера успеха; прежний JSON остаётся управляемым SharedPreferences-ключом. Добавлены тесты операций хранения.

---

## 2026-11-21 07:14 CET

- **AI-агент и версия:** GitHub Copilot (версия не определена в среде)
- **Суть изменения:** Созданы входной контекст `.ai/CONTEXT.md` и этот журнал изменений для последующей работы AI-ассистентов с репозиторием.
- **Затронутые файлы:**
  - `.ai/CONTEXT.md`
  - `.ai/CHANGELOG_AI.md`
- **Проблемы, попытки и решения:**
  - *Проблемы:* нет
  - *Что пробовал:* проверил наличие файлов и репозиторные метаданные ветки `main`.
  - *Что сработало:* создана отдельная папка `.ai/` с двумя требуемыми файлами.

---

## Формат будущих записей

```markdown
## ГГГГ-ММ-ДД ЧЧ:MM CET  (или CEST летом; время по Берлину)

- **AI-агент и версия:** ...
- **Суть изменения:** ...
- **Затронутые файлы:**
  - `путь/к/файлу`
- **Проблемы, попытки и решения:**
  - *Проблемы:* нет или описание
  - *Что пробовал:* подходы и проверки
  - *Что сработало:* итоговое решение или нерешённая проблема

---
```

Не добавляйте в журнал секреты или персональные данные.

## Файлы папки `.ai/`

- `.ai/CONTEXT.md` — базовые правила и указатель контекста.
- `.ai/CHANGELOG_AI.md` — журнал изменений AI-ассистентов.
