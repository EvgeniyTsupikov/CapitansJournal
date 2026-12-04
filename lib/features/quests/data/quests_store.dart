// lib/features/quests/data/quests_store.dart
//
// Папки квестов и квесты: загрузка, сохранение и изменения.
// Хранятся JSON-строками в SharedPreferences (`quest_folders_json`,
// `quests_json`). При первом запуске создаются четыре папки-примера.

import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:flutter_test_logger/core/storage/db_list_store.dart';
import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/models/quest_folder.dart';

class QuestsStore extends ChangeNotifier {
  QuestsStore({
    JsonListStore<QuestFolder>? folderStorage,
    JsonListStore<Quest>? questStorage,
  })  : _folderStorage = folderStorage ?? defaultFolderStorage,
        _questStorage = questStorage ?? defaultQuestStorage;

  static final JsonListStore<QuestFolder> defaultFolderStorage = DbListStore(
    key: 'quest_folders_json',
    fromJson: QuestFolder.fromJson,
    toJson: (f) => f.toJson(),
  );

  static final JsonListStore<Quest> defaultQuestStorage = DbListStore(
    key: 'quests_json',
    fromJson: Quest.fromJson,
    toJson: (q) => q.toJson(),
  );

  /// Папки, которые создаются при первом запуске.
  static const List<String> defaultFolderNames = [
    'Бытовуха',
    'Дойче квест',
    'Сюжетка',
    'Устойчивое развитие',
  ];

  final JsonListStore<QuestFolder> _folderStorage;
  final JsonListStore<Quest> _questStorage;

  List<QuestFolder> _folders = [];
  List<Quest> _quests = [];

  List<QuestFolder> get folders => _folders;
  List<Quest> get quests => _quests;

  /// Квесты папки в сохранённом порядке.
  List<Quest> questsIn(String folderId) =>
      _quests.where((q) => q.folderId == folderId).toList();

  int questCount(String folderId) =>
      _quests.where((q) => q.folderId == folderId).length;

  int completedCount(String folderId) =>
      _quests.where((q) => q.folderId == folderId && q.isCompleted).length;

  /// Уникальный id: время в миллисекундах + случайное число.
  static String generateId() =>
      DateTime.now().millisecondsSinceEpoch.toString() +
      Random().nextInt(1000).toString();

  Future<void> load() async {
    final folders = await _folderStorage.load();
    if (folders == null) {
      final now = DateTime.now();
      _folders = [
        for (final name in defaultFolderNames)
          QuestFolder(id: generateId(), name: name, createdAt: now),
      ];
      _folderStorage.save(_folders);
    } else {
      _folders = folders;
    }
    _quests = await _questStorage.load() ?? [];
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // Папки
  // ─────────────────────────────────────────────

  void addFolder(String name) {
    _folders.add(
        QuestFolder(id: generateId(), name: name, createdAt: DateTime.now()));
    _saveFolders();
  }

  void renameFolder(String folderId, String name) {
    final index = _folders.indexWhere((f) => f.id == folderId);
    if (index == -1) return;
    _folders[index] =
        _folders[index].copyWith(name: name, updatedAt: DateTime.now());
    _saveFolders();
  }

  /// Удаляет папку вместе со всеми её квестами.
  void deleteFolder(String folderId) {
    _folders.removeWhere((f) => f.id == folderId);
    _quests.removeWhere((q) => q.folderId == folderId);
    _saveFolders();
    _saveQuests();
  }

  /// [newIndex] — итоговая позиция папки (уже с учётом её удаления).
  void moveFolder(int oldIndex, int newIndex) {
    final folder = _folders.removeAt(oldIndex);
    _folders.insert(newIndex, folder);
    _saveFolders();
  }

  // ─────────────────────────────────────────────
  // Квесты
  // ─────────────────────────────────────────────

  /// Заменяет квесты папки новым списком (порядок сохраняется).
  void replaceQuestsIn(String folderId, List<Quest> quests) {
    _quests.removeWhere((q) => q.folderId == folderId);
    _quests.addAll(quests);
    _saveQuests();
  }

  void _saveFolders() {
    notifyListeners();
    _folderStorage.save(_folders);
  }

  void _saveQuests() {
    notifyListeners();
    _questStorage.save(_quests);
  }
}
