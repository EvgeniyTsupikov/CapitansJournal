// lib/features/flow/data/flow_store.dart
//
// «Поток» — план на день: пункты по дням в выбранном порядке. Хранятся
// в базе, таблица `records` (`flow_items_json`). Изменения сохраняются
// сразу.

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/exercises/data/exercises_store.dart';
import 'package:flutter_test_logger/features/exercises/models/exercise.dart';
import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/core/storage/db_list_store.dart';
import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/flow/models/flow_item.dart';
import 'package:flutter_test_logger/features/routines/data/routines_store.dart';
import 'package:flutter_test_logger/features/routines/models/routine.dart';
import 'package:flutter_test_logger/core/storage/write_queue.dart';

class FlowStore extends ChangeNotifier {
  FlowStore({JsonListStore<FlowItem>? storage, this.history, this.exercises})
    : _storage = storage ?? defaultStorage;

  /// Журнал действий: задачи (создание, правка, удаление) и отметки
  /// выполнения задач и рутин.
  final ActionLogStore? history;

  /// Каталог упражнений: упражнения рутины копируются в пункт шагами.
  final ExercisesStore? exercises;

  void _log(String action, FlowItem item) => history?.log(
    action,
    item.title,
    metadata: {
      'kind': item.isTask
          ? 'task'
          : item.isExercise
          ? 'exercise'
          : 'routine',
      'id': item.id,
      'day': item.day,
    },
  );

  static final JsonListStore<FlowItem> defaultStorage = DbListStore(
    key: 'flow_items_json',
    fromJson: FlowItem.fromJson,
    toJson: (i) => i.toJson(),
  );

  final JsonListStore<FlowItem> _storage;
  List<FlowItem> _items = [];

  List<FlowItem> get items => List.unmodifiable(_items);

  /// Дни, на которые рутину уже добавляли по расписанию («день|id рутины»):
  /// удалённый вручную пункт не возвращается.
  static const String scheduledKey = 'flow_scheduled_json';
  Set<String> _scheduled = {};
  bool _loaded = false;

  Future<void> load() async {
    _items = await _storage.load() ?? [];
    try {
      final prefs = await SharedPreferences.getInstance();
      _scheduled = (prefs.getStringList(scheduledKey) ?? const []).toSet();
    } catch (_) {
      _scheduled = {};
    }
    _loaded = true;
    notifyListeners();
  }

  /// Добавляет на [day] рутины, у которых этот день недели в расписании
  /// (один раз на день и рутину). Прошлые дни не трогаем (история не
  /// заполняется задним числом), как и дни, где такая рутина уже есть —
  /// например, после восстановления из копии. Возвращает, сколько добавлено.
  int applySchedule(String day, Iterable<Routine> routines, {String? today}) {
    if (!_loaded) return 0;
    if (today != null && day.compareTo(today) < 0) return 0;
    final date = DateTime.parse(day);
    var added = 0;
    for (final r in routines) {
      if (!r.weekdays.contains(date.weekday)) continue;
      if (_items.any((i) => i.day == day && i.routineId == r.id)) continue;
      if (!_scheduled.add('$day|${r.id}')) continue;
      _items.add(_fromRoutine(day, r));
      added++;
    }
    if (added > 0) {
      _save();
      final marks = _scheduled.toList();
      _writes.add(() async {
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setStringList(scheduledKey, marks);
        } catch (_) {}
      });
    }
    return added;
  }

  /// Пункты дня [day] (`yyyy-MM-dd`) по порядку.
  List<FlowItem> itemsOn(String day) =>
      _items.where((i) => i.day == day).toList();

  /// Дни, в которых есть пункты, — новые сверху.
  List<String> get days {
    final days = {for (final i in _items) i.day}.toList()..sort();
    return days.reversed.toList();
  }

  FlowItem _fromRoutine(
    String day,
    Routine routine, {
    RoutineComplex? complex,
  }) => FlowItem(
    id: RoutinesStore.generateId(),
    day: day,
    title: routine.title,
    // Шаги и упражнения рутины копируются: прошлые дни не меняются.
    steps: [
      ...routine.steps,
      for (final e
          in exercises?.byIds(routine.exerciseIds) ?? const <Exercise>[])
        e.name,
    ],
    routineId: routine.id,
    complexId: complex?.id,
    complexName: complex?.name,
    createdAt: DateTime.now(),
  );

  void addRoutine(String day, Routine routine) {
    _items.add(_fromRoutine(day, routine));
    _save();
  }

  /// Комплекс — каждой рутиной по пункту, с названием комплекса.
  void addComplex(String day, RoutineComplex complex, List<Routine> routines) {
    if (routines.isEmpty) return;
    _items.addAll([
      for (final r in routines) _fromRoutine(day, r, complex: complex),
    ]);
    _save();
  }

  /// Упражнение из каталога — отдельным пунктом дня.
  void addExercise(String day, Exercise exercise) {
    final item = FlowItem(
      id: RoutinesStore.generateId(),
      day: day,
      title: exercise.name,
      exerciseId: exercise.id,
      createdAt: DateTime.now(),
    );
    _items.add(item);
    _save();
  }

  void addTask(String day, String title) {
    final task = FlowItem(
      id: RoutinesStore.generateId(),
      day: day,
      title: title,
      createdAt: DateTime.now(),
    );
    _items.add(task);
    _save();
    _log('create', task);
  }

  void toggle(String id) {
    final item = _replace(id, (i) => i.toggled(DateTime.now()));
    if (item != null) _log(item.done ? 'complete' : 'uncomplete', item);
  }

  void rename(String id, String title) {
    final item = _replace(id, (i) => i.withTitle(title));
    if (item != null) _log('edit', item);
  }

  /// Свернуть или развернуть шаги пункта.
  void setCollapsed(String id, bool collapsed) =>
      _replace(id, (i) => i.withCollapsed(collapsed));

  void delete(String id) {
    final index = _items.indexWhere((i) => i.id == id);
    if (index == -1) return;
    final removed = _items.removeAt(index);
    _save();
    if (removed.isTask) _log('delete', removed);
  }

  /// Перестановка внутри дня: [newIndex] — итоговая позиция (уже
  /// с учётом удаления).
  void moveIn(String day, int oldIndex, int newIndex) {
    final dayItems = itemsOn(day);
    dayItems.insert(newIndex, dayItems.removeAt(oldIndex));
    var next = 0;
    _items = [for (final i in _items) i.day == day ? dayItems[next++] : i];
    _save();
  }

  /// Меняет пункт и возвращает новый; нет такого — null.
  FlowItem? _replace(String id, FlowItem Function(FlowItem) change) {
    final i = _items.indexWhere((x) => x.id == id);
    if (i == -1) return null;
    _items[i] = change(_items[i]);
    _save();
    return _items[i];
  }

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
