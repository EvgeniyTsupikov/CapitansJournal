// lib/features/inventory/data/inventory_store.dart
//
// «Инвентарь»: вещи в базе, таблица `records` (`inventory_json`).
// Изменения сохраняются сразу и пишутся в журнал действий (вид `inventory`).

import 'package:flutter/foundation.dart';

import 'package:flutter_test_logger/core/storage/db_list_store.dart';
import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/core/storage/write_queue.dart';
import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/features/inventory/models/inventory_item.dart';
import 'package:flutter_test_logger/features/routines/data/routines_store.dart';

class InventoryStore extends ChangeNotifier {
  InventoryStore({JsonListStore<InventoryItem>? storage, this.history})
    : _storage = storage ?? defaultStorage;

  static final JsonListStore<InventoryItem> defaultStorage = DbListStore(
    key: 'inventory_json',
    fromJson: InventoryItem.fromJson,
    toJson: (e) => e.toJson(),
  );

  final JsonListStore<InventoryItem> _storage;
  final ActionLogStore? history;

  List<InventoryItem> _items = [];

  /// Вещи по номеру (без номера — в конце, по названию).
  List<InventoryItem> get items {
    final list = List.of(_items)
      ..sort((a, b) {
        final byNumber = (a.number ?? 1 << 30).compareTo(b.number ?? 1 << 30);
        return byNumber != 0
            ? byNumber
            : a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    return List.unmodifiable(list);
  }

  Future<void> load() async {
    _items = await _storage.load() ?? [];
    notifyListeners();
  }

  InventoryItem? byId(String id) {
    for (final e in _items) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// Вещи, подходящие под [query] (пустой — все).
  List<InventoryItem> search(String query) => [
    for (final e in items)
      if (e.matches(query)) e,
  ];

  /// Все теги по алфавиту (без повторов по регистру).
  List<String> get allTags {
    final byLower = <String, String>{};
    for (final e in _items) {
      for (final t in e.tags) {
        byLower.putIfAbsent(t.toLowerCase(), () => t);
      }
    }
    return byLower.values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  int get _nextNumber =>
      _items.fold<int>(0, (m, e) => (e.number ?? 0) > m ? e.number! : m) + 1;

  InventoryItem add(InventoryItem draft) {
    final item = InventoryItem(
      id: RoutinesStore.generateId(),
      number: _nextNumber,
      name: draft.name,
      brand: draft.brand,
      size: draft.size,
      color: draft.color,
      notes: draft.notes,
      tags: draft.tags,
      links: draft.links,
      createdAt: DateTime.now(),
    );
    _items.add(item);
    _save();
    _log('create', item);
    return item;
  }

  void update(InventoryItem item) {
    final i = _items.indexWhere((e) => e.id == item.id);
    if (i == -1) return;
    _items[i] = item.copyWith(
      number: _items[i].number,
      updatedAt: DateTime.now(),
    );
    _save();
    _log('edit', _items[i]);
  }

  void delete(String id) {
    final i = _items.indexWhere((e) => e.id == id);
    if (i == -1) return;
    final removed = _items.removeAt(i);
    _save();
    _log('delete', removed);
  }

  void _log(String action, InventoryItem e) =>
      history?.log(action, e.name, metadata: {'kind': 'inventory', 'id': e.id});

  final WriteQueue _writes = WriteQueue();

  /// Ждёт, пока сохранятся все изменения, сделанные до вызова.
  Future<void> flush() => _writes.idle;

  void _save() {
    notifyListeners();
    final snapshot = List.of(_items);
    _writes.add(() => _storage.save(snapshot));
  }
}
