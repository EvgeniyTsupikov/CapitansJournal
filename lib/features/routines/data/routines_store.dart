// lib/features/routines/data/routines_store.dart
//
// Библиотека рутин: папки (вложенные), рутины и комплексы. Хранятся
// в базе, таблица `records` (`routine_folders_json`, `routines_json`,
// `routine_complexes_json`). Изменения сохраняются сразу.

import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/core/storage/db_list_store.dart';
import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/routines/models/routine.dart';
import 'package:flutter_test_logger/core/storage/write_queue.dart';

class RoutinesStore extends ChangeNotifier {
  RoutinesStore({
    JsonListStore<RoutineFolder>? folderStorage,
    JsonListStore<Routine>? routineStorage,
    JsonListStore<RoutineComplex>? complexStorage,
    this.history,
  }) : _folderStorage = folderStorage ?? defaultFolderStorage,
       _routineStorage = routineStorage ?? defaultRoutineStorage,
       _complexStorage = complexStorage ?? defaultComplexStorage;

  static final JsonListStore<RoutineFolder> defaultFolderStorage = DbListStore(
    key: 'routine_folders_json',
    fromJson: RoutineFolder.fromJson,
    toJson: (f) => f.toJson(),
  );

  static final JsonListStore<Routine> defaultRoutineStorage = DbListStore(
    key: 'routines_json',
    fromJson: Routine.fromJson,
    toJson: (r) => r.toJson(),
  );

  static final JsonListStore<RoutineComplex> defaultComplexStorage =
      DbListStore(
        key: 'routine_complexes_json',
        fromJson: RoutineComplex.fromJson,
        toJson: (c) => c.toJson(),
      );

  final JsonListStore<RoutineFolder> _folderStorage;
  final JsonListStore<Routine> _routineStorage;
  final JsonListStore<RoutineComplex> _complexStorage;

  List<RoutineFolder> _folders = [];
  List<Routine> _routines = [];
  List<RoutineComplex> _complexes = [];

  List<RoutineFolder> get folders => List.unmodifiable(_folders);
  List<Routine> get routines => List.unmodifiable(_routines);
  List<RoutineComplex> get complexes => List.unmodifiable(_complexes);

  static int _seq = 0;

  /// Уникальный id: время, номер по порядку и случайное число.
  static String generateId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${_seq++}-'
      '${Random().nextInt(1000)}';

  Future<void> load() async {
    _folders = await _folderStorage.load() ?? [];
    _routines = await _routineStorage.load() ?? [];
    _complexes = await _complexStorage.load() ?? [];
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // Папки
  // ─────────────────────────────────────────────

  RoutineFolder? folderById(String id) {
    for (final f in _folders) {
      if (f.id == id) return f;
    }
    return null;
  }

  /// Родитель папки; null — верхний уровень (и если родителя уже нет).
  String? _parentOf(RoutineFolder folder) {
    final parent = folder.parentId;
    return parent != null && folderById(parent) != null ? parent : null;
  }

  /// Папки внутри [parentId] (null — первый экран) в сохранённом порядке.
  List<RoutineFolder> foldersIn(String? parentId) =>
      _folders.where((f) => _parentOf(f) == parentId).toList();

  /// Путь папки: «Спорт / Йога».
  String folderPath(String folderId) {
    final names = <String>[];
    final seen = <String>{};
    var folder = folderById(folderId);
    while (folder != null && seen.add(folder.id)) {
      names.insert(0, folder.name);
      final parent = _parentOf(folder);
      folder = parent == null ? null : folderById(parent);
    }
    return names.join(' / ');
  }

  Set<String> _withNested(String folderId) {
    final ids = {folderId};
    var grew = true;
    while (grew) {
      grew = false;
      for (final f in _folders) {
        if (f.parentId != null && ids.contains(f.parentId) && ids.add(f.id)) {
          grew = true;
        }
      }
    }
    return ids;
  }

  void addFolder(String name, {String? parentId}) {
    _folders.add(
      RoutineFolder(
        id: generateId(),
        name: name,
        parentId: parentId,
        createdAt: DateTime.now(),
      ),
    );
    _saveFolders();
  }

  void renameFolder(String folderId, String name) {
    final i = _folders.indexWhere((f) => f.id == folderId);
    if (i == -1) return;
    _folders[i] = _folders[i].copyWith(name: name, updatedAt: DateTime.now());
    _saveFolders();
  }

  /// Удаляет папку с вложенными папками и их рутинами; из комплексов
  /// удалённые рутины тоже убираются.
  void deleteFolder(String folderId) {
    final ids = _withNested(folderId);
    final gone = {
      for (final r in _routines)
        if (ids.contains(r.folderId)) r.id,
    };
    _folders.removeWhere((f) => ids.contains(f.id));
    _routines.removeWhere((r) => gone.contains(r.id));
    _saveFolders();
    _saveRoutines();
    _dropFromComplexes(gone);
  }

  /// Перестановка среди папок с тем же родителем.
  void moveFolderIn(String? parentId, int oldIndex, int newIndex) {
    final siblings = foldersIn(parentId);
    final ids = {for (final f in siblings) f.id};
    siblings.insert(newIndex, siblings.removeAt(oldIndex));
    var next = 0;
    _folders = [
      for (final f in _folders) ids.contains(f.id) ? siblings[next++] : f,
    ];
    _saveFolders();
  }

  // ─────────────────────────────────────────────
  // Рутины
  // ─────────────────────────────────────────────

  Routine? routineById(String id) {
    for (final r in _routines) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// Рутины папки ([Routine.rootFolderId] — первый экран). Рутины из
  /// пропавших папок тоже показываются на первом экране.
  List<Routine> routinesIn(String folderId) => _routines.where((r) {
    final home =
        r.folderId == Routine.rootFolderId || folderById(r.folderId) != null
        ? r.folderId
        : Routine.rootFolderId;
    return home == folderId;
  }).toList();

  /// Журнал действий: создание, правка и удаление рутин.
  final ActionLogStore? history;

  void _log(String action, Routine routine) => history?.log(
    action,
    routine.title,
    metadata: {'kind': 'routine', 'id': routine.id},
  );

  void addRoutine(
    String title,
    List<String> steps, {
    String? folderId,
    List<String> exerciseIds = const [],
  }) {
    final routine = Routine(
      id: generateId(),
      title: title,
      steps: steps,
      exerciseIds: exerciseIds,
      folderId: folderId ?? Routine.rootFolderId,
      createdAt: DateTime.now(),
    );
    _routines.add(routine);
    _saveRoutines();
    _log('create', routine);
  }

  void updateRoutine(Routine routine) {
    final i = _routines.indexWhere((r) => r.id == routine.id);
    if (i == -1) return;
    _routines[i] = routine.copyWith(updatedAt: DateTime.now());
    _saveRoutines();
    _log('edit', _routines[i]);
  }

  void deleteRoutine(String routineId) {
    final i = _routines.indexWhere((r) => r.id == routineId);
    if (i == -1) return;
    final removed = _routines.removeAt(i);
    _saveRoutines();
    _log('delete', removed);
    _dropFromComplexes({routineId});
  }

  /// Упражнение удалено из каталога — убрать его из всех рутин.
  void dropExercise(String exerciseId) {
    var changed = false;
    for (var i = 0; i < _routines.length; i++) {
      final r = _routines[i];
      if (!r.exerciseIds.contains(exerciseId)) continue;
      _routines[i] = r.copyWith(
        exerciseIds: [
          for (final id in r.exerciseIds)
            if (id != exerciseId) id,
        ],
      );
      changed = true;
    }
    if (changed) _saveRoutines();
  }

  /// Перестановка рутин внутри папки.
  void moveRoutineIn(String folderId, int oldIndex, int newIndex) {
    final siblings = routinesIn(folderId);
    final ids = {for (final r in siblings) r.id};
    siblings.insert(newIndex, siblings.removeAt(oldIndex));
    var next = 0;
    _routines = [
      for (final r in _routines) ids.contains(r.id) ? siblings[next++] : r,
    ];
    _saveRoutines();
  }

  // ─────────────────────────────────────────────
  // Комплексы
  // ─────────────────────────────────────────────

  RoutineComplex? complexById(String id) {
    for (final c in _complexes) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Рутины комплекса по порядку (удалённые пропускаются).
  List<Routine> routinesOf(RoutineComplex complex) => [
    for (final id in complex.routineIds)
      if (routineById(id) case final r?) r,
  ];

  /// Новый комплекс; возвращает его.
  RoutineComplex addComplex(String name, List<String> routineIds) {
    final complex = RoutineComplex(
      id: generateId(),
      name: name,
      routineIds: routineIds,
      createdAt: DateTime.now(),
    );
    _complexes.add(complex);
    _saveComplexes();
    return complex;
  }

  void updateComplex(RoutineComplex complex) {
    final i = _complexes.indexWhere((c) => c.id == complex.id);
    if (i == -1) return;
    _complexes[i] = complex.copyWith(updatedAt: DateTime.now());
    _saveComplexes();
  }

  void deleteComplex(String complexId) {
    _complexes.removeWhere((c) => c.id == complexId);
    _saveComplexes();
  }

  void moveComplex(int oldIndex, int newIndex) {
    _complexes.insert(newIndex, _complexes.removeAt(oldIndex));
    _saveComplexes();
  }

  void _dropFromComplexes(Set<String> routineIds) {
    if (routineIds.isEmpty) return;
    var changed = false;
    _complexes = [
      for (final c in _complexes)
        if (c.routineIds.any(routineIds.contains))
          () {
            changed = true;
            return c.copyWith(
              routineIds: [
                for (final id in c.routineIds)
                  if (!routineIds.contains(id)) id,
              ],
            );
          }()
        else
          c,
    ];
    if (changed) _saveComplexes();
  }

  /// Записи в хранилище — строго по порядку.
  final WriteQueue _writes = WriteQueue();

  /// Ждёт, пока сохранятся все изменения, сделанные до вызова.
  Future<void> flush() => _writes.idle;

  void _saveFolders() {
    notifyListeners();
    final snapshot = List.of(_folders);
    _writes.add(() => _folderStorage.save(snapshot));
  }

  void _saveRoutines() {
    notifyListeners();
    final snapshot = List.of(_routines);
    _writes.add(() => _routineStorage.save(snapshot));
  }

  void _saveComplexes() {
    notifyListeners();
    final snapshot = List.of(_complexes);
    _writes.add(() => _complexStorage.save(snapshot));
  }
}
