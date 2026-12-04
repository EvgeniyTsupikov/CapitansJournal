// lib/features/trash/data/trash_store.dart
//
// Корзина: удалённые записи хранятся [keepDays] дней.

import 'package:flutter/foundation.dart';

import 'package:flutter_test_logger/core/storage/db_list_store.dart';
import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/trash/models/deleted_note.dart';

class TrashStore extends ChangeNotifier {
  TrashStore({JsonListStore<DeletedNote>? storage})
      : _storage = storage ?? defaultStorage;

  static const int keepDays = 30;

  static final JsonListStore<DeletedNote> defaultStorage = DbListStore(
    key: 'deleted_notes_json',
    fromJson: DeletedNote.fromJson,
    toJson: (item) => item.toJson(),
  );

  final JsonListStore<DeletedNote> _storage;
  final List<DeletedNote> _items = [];

  /// Записи в корзине. Список живой: экран корзины читает его.
  List<DeletedNote> get items => _items;

  Future<void> load() async {
    final saved = await _storage.load();
    if (saved == null) return;
    _items
      ..clear()
      ..addAll(saved);
    notifyListeners();
  }

  void add(Note note) {
    _items.add(DeletedNote(note: note, deletedAt: DateTime.now()));
    _changed();
  }

  void remove(DeletedNote item) {
    _items.remove(item);
    _changed();
  }

  /// Удаляет записи, пролежавшие в корзине [keepDays] дней и дольше.
  void removeExpired({DateTime? now}) {
    final at = now ?? DateTime.now();
    final before = _items.length;
    _items.removeWhere((d) => at.difference(d.deletedAt).inDays >= keepDays);
    if (_items.length != before) _changed();
  }

  void _changed() {
    notifyListeners();
    _storage.save(_items);
  }
}
