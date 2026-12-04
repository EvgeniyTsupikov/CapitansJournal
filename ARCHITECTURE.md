# Архитектура Captain's Journal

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
2. **`models/` и `data/` не импортируют `ui/` и Flutter-виджеты** (`package:flutter/material.dart`). Логику и хранение можно тестировать без экранов.
3. **Функции зависят друг от друга только по необходимости и только «вниз»**: через модели и `data/` другой функции. Пример: корзина хранит `Note` из `features/notes/models/`. Экран одной функции может открыть экран другой. Это допустимо, но такие связи стоит держать на виду.
4. **`app/` собирает всё вместе** и может импортировать что угодно.
5. **Импорты только абсолютные**: `package:flutter_test_logger/...`, без `../`. Тогда при переносе файла не надо пересчитывать относительные пути.

## Дерево файлов

```
lib/
├── main.dart                                   # Точка входа
├── app/
│   ├── app.dart                                # MyApp: MaterialApp, тема, язык, сохранение выбора
│   └── route_observer.dart                     # Наблюдатель навигации (экраны узнают, что поверх них открылось/закрылось)
├── core/
│   └── debug/
│       ├── debug_log.dart                      # Журнал отладки: файл на телефоне, последние 500 строк
│       └── error_hooks.dart                    # Подключение журнала к ошибкам Flutter/платформы, строка о запуске
├── l10n/
│   └── app_localizations.dart                  # Все строки интерфейса на 4 языках + геттеры
└── features/
    ├── notes/                                  # Записи — главный экран
    │   ├── models/note.dart                    # Запись
    │   ├── data/journal_database.dart          # SQLite (Drift): таблица active_notes, перенос из JSON
    │   ├── data/notes_repository.dart          # Хранилище записей для экранов; запасной режим на JSON
    │   ├── ui/notes_page.dart                  # Главный экран: вкладки, записи по дням, ввод, меню
    │   └── ui/note_input.dart                  # Поле ввода новой записи
    ├── calendar/
    │   └── ui/calendar_view_page.dart          # Вкладка «Календарь»: таблица дней месяца
    ├── quests/                                 # Вкладка «Квесты»
    │   ├── models/quest.dart                   # Квест
    │   ├── models/quest_folder.dart            # Папка квестов
    │   ├── models/quest_checklist_item.dart    # Пункт чек-листа
    │   ├── ui/quests_page.dart                 # Список папок и квестов; хранение в настройках
    │   ├── ui/quest_folder_page.dart           # Содержимое папки
    │   └── ui/quest_edit_page.dart             # Редактор квеста
    ├── trash/                                  # Корзина (30 дней)
    │   ├── models/deleted_note.dart
    │   └── ui/trash_page.dart
    ├── history/                                # Журнал действий с записями («История»)
    │   ├── models/action_log.dart
    │   └── ui/logs_page.dart
    ├── commands/                               # Команды вроде #location
    │   ├── models/command.dart
    │   └── ui/commands_page.dart
    ├── templates/                              # Шаблоны записей (экрана пока нет, данные хранятся)
    │   └── models/template.dart
    ├── export/                                 # Экспорт и резервная копия
    │   ├── data/markdown_export.dart           # Markdown для Obsidian + ZIP с копией данных
    │   └── ui/export_page.dart                 # Меню «Экспорт и резервная копия»
    ├── settings/
    │   └── ui/settings_page.dart               # Настройки, порядок вкладок, «О приложении»
    └── developers/                             # Раздел «Для разработчиков»
        └── ui/debug_log_page.dart              # Просмотр журнала отладки

test/                                           # Повторяет структуру lib/
├── app/app_test.dart                           # Запуск, приветствие, клавиатура
├── core/debug/debug_log_test.dart
├── features/<функция>/…_test.dart
└── helpers/in_memory_notes.dart                # База записей в памяти для тестов
```

Вне `lib/`:

| Путь | Назначение |
|---|---|
| `android/` | Android-проект: сборка, подпись, бета-суффикс, виджет главного экрана (`NoteInputWidgetProvider.kt`, `res/layout/note_input_widget.xml`) |
| `linux/`, `windows/`, `web/` | Остальные платформы (не поддерживаются, не собираются в CI) |
| `.github/workflows/` | `ci.yml` — проверки PR, `release.yml` — публикация релизов |
| `tool/release_notes.sh` | Достаёт раздел версии из `CHANGELOG.md` для текста релиза |
| `.run/` | Конфигурация запуска для Android Studio |
| `.ai/` | Контекст и журнал для AI-ассистентов |
| `CHANGELOG.md` | История версий для пользователей |
| `ARCHITECTURE.md` | Этот файл |

## Где хранятся данные

| Данные | Где | Код |
|---|---|---|
| Записи | SQLite, таблица `active_notes` | `features/notes/data/` |
| Корзина, журнал действий, команды, шаблоны | JSON в SharedPreferences (`deleted_notes_json`, `action_logs_json`, `commands_json`, `templates_json`) | пока в `features/notes/ui/notes_page.dart` |
| Квесты | JSON в SharedPreferences (`quests_json`, `quest_folders_json`) | `features/quests/ui/quests_page.dart` |
| Настройки (тема, язык, вкладки, черновик, флаги) | SharedPreferences | экраны, которые их используют |
| Журнал отладки | файл `debug_log.txt` | `core/debug/debug_log.dart` |

Корзину, журнал, квесты, шаблоны и команды планируется перенести в SQLite.

## Как добавить новую функцию

1. Создайте папку `lib/features/<имя>/`, внутри по необходимости `models/`, `data/`, `ui/`.
2. Модели и хранение пишите без виджетов, экраны кладите в `ui/`.
3. Строки интерфейса добавьте в `lib/l10n/app_localizations.dart` на всех 4 языках.
4. Тесты кладите в `test/features/<имя>/`.
5. Добавьте функцию в дерево выше и в таблицу данных, если она что-то хранит.
6. Запишите изменение в `CHANGELOG.md` (раздел `[Unreleased]`) и `.ai/CHANGELOG_AI.md`.

## Известный долг

Над этим идёт работа, описанная структура — целевая:

- `features/notes/ui/notes_page.dart` (~1600 строк) держит состояние сразу нескольких функций: корзины, истории, шаблонов, команд, вкладок, черновика, клавиатуры при запуске, виджета и приветствия. Его разрежут на контроллеры по функциям и отдельные виджеты.
- `features/calendar/ui/calendar_view_page.dart` (~1300 строк) и `features/settings/ui/settings_page.dart` (~670) тоже будут разрезаны.
- Квесты хранят данные прямо в экране, хранение переедет в `features/quests/data/`.
- Переводы будут перенесены в ARB-файлы Flutter (по файлу на язык).
- Технические имена `flutter_test_logger` (Dart-пакет) и `com.example.flutter_test_logger` (namespace Android) оставлены специально: от них не зависит ID приложения, а переименование задело бы весь код.
