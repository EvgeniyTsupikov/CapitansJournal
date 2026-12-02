# Changelog

Все заметные изменения проекта фиксируются в этом файле.

Формат основан на [Keep a Changelog](https://keepachangelog.com/ru/1.1.0/),
версии следуют [семантическому версионированию](https://semver.org/lang/ru/).
Номер версии совпадает с `version` в `pubspec.yaml` (без `+build`), а git-тег — `vX.Y.Z`.

## [Unreleased]

### Добавлено
- Хранилище активных записей на Drift (SQLite): идентификаторы UUIDv7, раздельные `createdAt`/`entryAt` в UTC, мягкое удаление, транзакционная миграция из JSON.
- Автоматическая публикация релизов в GitHub Releases по git-тегу `vX.Y.Z`.

## [1.0.0] - 2026-02-20

### Добавлено
- Записи с группировкой по дням, редактирование текста, даты и времени.
- Календарный вид с переключением месяцев.
- Корзина с восстановлением и автоудалением через 30 дней.
- Журнал действий (последние 1000 операций).
- Светлая и тёмная тема, русский и английский язык, статистика.

[Unreleased]: https://github.com/EvgeniyTsupikov/CapitansJournal/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/EvgeniyTsupikov/CapitansJournal/releases/tag/v1.0.0
