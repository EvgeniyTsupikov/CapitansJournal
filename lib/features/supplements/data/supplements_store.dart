// lib/features/supplements/data/supplements_store.dart
//
// Справочник БАДов в базе (таблица `records`, коллекции
// `supplement_categories_json` и `supplements_json`) — как квесты и команды:
// попадает в резервную копию и восстанавливается из неё. Сначала пуст:
// категории и вещества добавляются вручную (Архив → «БАДы»).

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'package:flutter_test_logger/core/storage/db_list_store.dart';
import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/supplements/models/supplement.dart';

class SupplementsStore extends ChangeNotifier {
  SupplementsStore({
    JsonListStore<SupplementCategory>? categoryStorage,
    JsonListStore<Supplement>? supplementStorage,
  }) : _categoryStorage = categoryStorage ?? defaultCategoryStorage,
       _supplementStorage = supplementStorage ?? defaultSupplementStorage;

  static final JsonListStore<SupplementCategory> defaultCategoryStorage =
      DbListStore(
        key: 'supplement_categories_json',
        fromJson: SupplementCategory.fromJson,
        toJson: (c) => c.toJson(),
      );

  static final JsonListStore<Supplement> defaultSupplementStorage = DbListStore(
    key: 'supplements_json',
    fromJson: Supplement.fromJson,
    toJson: (s) => s.toJson(),
  );

  final JsonListStore<SupplementCategory> _categoryStorage;
  final JsonListStore<Supplement> _supplementStorage;

  List<SupplementCategory> _categories = [];
  List<Supplement> _supplements = [];

  List<SupplementCategory> get categories => _categories;
  List<Supplement> get supplements => _supplements;

  List<Supplement> inCategory(String categoryId) =>
      _supplements.where((s) => s.categoryId == categoryId).toList();

  Supplement? byId(String id) {
    for (final s in _supplements) {
      if (s.id == id) return s;
    }
    return null;
  }

  Future<void> load() async {
    _categories = await _categoryStorage.load() ?? [];
    _supplements = await _supplementStorage.load() ?? [];
    notifyListeners();
  }

  Future<void> _saveCategories() => _categoryStorage.save(_categories);
  Future<void> _saveSupplements() => _supplementStorage.save(_supplements);

  Future<SupplementCategory> addCategory(String name) async {
    final category = SupplementCategory(
      id: const Uuid().v4(),
      name: name.trim(),
    );
    _categories = [..._categories, category];
    notifyListeners();
    await _saveCategories();
    return category;
  }

  Future<void> renameCategory(SupplementCategory category, String name) async {
    category.name = name.trim();
    _categories = [..._categories];
    notifyListeners();
    await _saveCategories();
  }

  /// Новый порядок категорий (вещества не меняются).
  Future<void> reorderCategories(List<SupplementCategory> ordered) async {
    final ids = {for (final c in ordered) c.id};
    _categories = [
      ...ordered.where((c) => _categories.any((k) => k.id == c.id)),
      ..._categories.where((c) => !ids.contains(c.id)),
    ];
    notifyListeners();
    await _saveCategories();
  }

  /// Удаляет категорию вместе с её веществами (записи не трогаются).
  Future<void> deleteCategory(SupplementCategory category) async {
    _categories = _categories.where((c) => c.id != category.id).toList();
    _supplements = _supplements
        .where((s) => s.categoryId != category.id)
        .toList();
    notifyListeners();
    await _saveCategories();
    await _saveSupplements();
  }

  Future<Supplement> addSupplement({
    required String categoryId,
    required String name,
    List<String> aliases = const [],
    double? dose,
    String unit = '',
  }) async {
    final supplement = Supplement(
      id: const Uuid().v4(),
      categoryId: categoryId,
      name: name.trim(),
      aliases: aliases,
      dose: dose,
      unit: unit.trim(),
    );
    _supplements = [..._supplements, supplement];
    notifyListeners();
    await _saveSupplements();
    return supplement;
  }

  /// Сохраняет изменённое вещество.
  Future<void> updateSupplement(Supplement supplement) async {
    _supplements = [
      for (final s in _supplements) s.id == supplement.id ? supplement : s,
    ];
    notifyListeners();
    await _saveSupplements();
  }

  /// Отметить упоминание в записи как «не приём» или вернуть приём.
  Future<void> setNotIntake(
    Supplement supplement,
    String noteKey, {
    required bool notIntake,
  }) async {
    final current = byId(supplement.id);
    if (current == null) return;
    final keys = {...current.notIntakes};
    if (notIntake) {
      keys.add(noteKey);
    } else {
      keys.remove(noteKey);
    }
    current.notIntakes = keys.toList();
    _supplements = [..._supplements];
    notifyListeners();
    await _saveSupplements();
  }

  Future<void> deleteSupplement(Supplement supplement) async {
    _supplements = _supplements.where((s) => s.id != supplement.id).toList();
    notifyListeners();
    await _saveSupplements();
  }
}
