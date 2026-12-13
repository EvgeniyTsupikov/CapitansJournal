// lib/features/exercises/data/exercises_store.dart
//
// Каталог упражнений. Хранится в базе, таблица `records`
// (`exercises_json`); изменения сохраняются сразу и пишутся в журнал
// действий (вид `exercise`).

import 'package:flutter/foundation.dart';

import 'package:flutter_test_logger/core/storage/db_list_store.dart';
import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/core/storage/write_queue.dart';
import 'package:flutter_test_logger/features/exercises/models/exercise.dart';
import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/features/routines/data/routines_store.dart';

class ExercisesStore extends ChangeNotifier {
  ExercisesStore({JsonListStore<Exercise>? storage, this.history})
    : _storage = storage ?? defaultStorage;

  static final JsonListStore<Exercise> defaultStorage = DbListStore(
    key: 'exercises_json',
    fromJson: Exercise.fromJson,
    toJson: (e) => e.toJson(),
  );

  final JsonListStore<Exercise> _storage;

  /// Журнал действий: создание, правка и удаление упражнений.
  final ActionLogStore? history;

  List<Exercise> _items = [];

  /// Упражнения по алфавиту.
  List<Exercise> get exercises {
    final list = List.of(_items)
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return List.unmodifiable(list);
  }

  Future<void> load() async {
    _items = await _storage.load() ?? [];
    notifyListeners();
  }

  Exercise? byId(String id) {
    for (final e in _items) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// Упражнения по id в том же порядке; удалённые пропускаются.
  List<Exercise> byIds(List<String> ids) => [
    for (final id in ids)
      if (byId(id) case final e?) e,
  ];

  /// Все теги каталога по алфавиту (без повторов по регистру).
  List<String> get allTags {
    final byLower = <String, String>{};
    for (final e in _items) {
      for (final t in e.tags) {
        byLower.putIfAbsent(t.toLowerCase(), () => t);
      }
    }
    final tags = byLower.values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return tags;
  }

  /// Упражнения с тегом [tag]; null — все.
  List<Exercise> withTag(String? tag) => tag == null
      ? exercises
      : exercises
            .where(
              (e) => e.tags.any((t) => t.toLowerCase() == tag.toLowerCase()),
            )
            .toList();

  Exercise add(
    String name, {
    String description = '',
    List<String> tags = const [],
  }) {
    final exercise = Exercise(
      id: RoutinesStore.generateId(),
      name: name,
      description: description,
      tags: tags,
      createdAt: DateTime.now(),
    );
    _items.add(exercise);
    _save();
    _log('create', exercise);
    return exercise;
  }

  void update(Exercise exercise) {
    final i = _items.indexWhere((e) => e.id == exercise.id);
    if (i == -1) return;
    _items[i] = exercise.copyWith(updatedAt: DateTime.now());
    _save();
    _log('edit', _items[i]);
  }

  /// Записывает результат за день [day]; повторная запись за тот же день
  /// заменяет прежнюю. Пустое значение — ничего.
  void addResult(String id, String day, String value) {
    final text = value.trim();
    final i = _items.indexWhere((e) => e.id == id);
    if (i == -1 || text.isEmpty) return;
    final results = [
      for (final r in _items[i].results)
        if (r.day != day) r,
      ExerciseResult(day: day, value: text),
    ]..sort((a, b) => a.day.compareTo(b.day));
    _items[i] = _items[i].copyWith(results: results);
    _save();
  }

  /// Убирает результат за день [day].
  void removeResult(String id, String day) {
    final i = _items.indexWhere((e) => e.id == id);
    if (i == -1) return;
    _items[i] = _items[i].copyWith(
      results: [
        for (final r in _items[i].results)
          if (r.day != day) r,
      ],
    );
    _save();
  }

  void delete(String id) {
    final i = _items.indexWhere((e) => e.id == id);
    if (i == -1) return;
    final removed = _items.removeAt(i);
    _save();
    _log('delete', removed);
  }

  void _log(String action, Exercise e) =>
      history?.log(action, e.name, metadata: {'kind': 'exercise', 'id': e.id});

  /// Записи в хранилище — строго по порядку.
  final WriteQueue _writes = WriteQueue();

  /// Ждёт, пока сохранятся все изменения, сделанные до вызова.
  Future<void> flush() => _writes.idle;

  void _save() {
    notifyListeners();
    final snapshot = List.of(_items);
    _writes.add(() => _storage.save(snapshot));
  }
}
