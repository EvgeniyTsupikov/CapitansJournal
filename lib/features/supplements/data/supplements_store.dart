// lib/features/supplements/data/supplements_store.dart
//
// Справочник БАДов в базе (таблица `records`, коллекции
// `supplement_categories_json`, `supplements_json` и словарь сленга
// `supplement_slang_json`) — как квесты и команды:
// попадает в резервную копию и восстанавливается из неё. Сначала пуст:
// категории и вещества добавляются вручную (Архив → «БАДы»).

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'package:flutter_test_logger/core/storage/db_list_store.dart';
import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/supplements/models/slang_entry.dart';
import 'package:flutter_test_logger/features/supplements/models/supplement.dart';

class SupplementsStore extends ChangeNotifier {
  SupplementsStore({
    JsonListStore<SupplementCategory>? categoryStorage,
    JsonListStore<Supplement>? supplementStorage,
    JsonListStore<SlangEntry>? slangStorage,
  }) : _categoryStorage = categoryStorage ?? defaultCategoryStorage,
       _supplementStorage = supplementStorage ?? defaultSupplementStorage,
       _slangStorage = slangStorage ?? defaultSlangStorage;

  static final JsonListStore<SlangEntry> defaultSlangStorage = DbListStore(
    key: 'supplement_slang_json',
    fromJson: SlangEntry.fromJson,
    toJson: (e) => e.toJson(),
  );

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
  final JsonListStore<SlangEntry> _slangStorage;

  List<SupplementCategory> _categories = [];
  List<Supplement> _supplements = [];
  List<SlangEntry> _slang = [];

  List<SupplementCategory> get categories => _categories;
  List<Supplement> get supplements => _supplements;

  /// Словарь сленга, по порядку добавления.
  List<SlangEntry> get slang => _slang;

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
    _slang = await _slangStorage.load() ?? [];
    notifyListeners();
  }

  Future<void> _saveCategories() => _categoryStorage.save(_categories);
  Future<void> _saveSupplements() => _supplementStorage.save(_supplements);
  Future<void> _saveSlang() => _slangStorage.save(_slang);

  /// Новое слово словаря; пустое — ничего.
  Future<void> addSlang({
    required String phrase,
    required SlangKind kind,
    String? supplementId,
  }) async {
    final text = phrase.trim();
    if (text.isEmpty) return;
    _slang = [
      ..._slang,
      SlangEntry(
        id: const Uuid().v4(),
        phrase: text,
        kind: kind,
        supplementId: kind == SlangKind.supplement ? supplementId : null,
      ),
    ];
    notifyListeners();
    await _saveSlang();
  }

  Future<void> updateSlang(SlangEntry entry) async {
    _slang = [for (final e in _slang) e.id == entry.id ? entry : e];
    notifyListeners();
    await _saveSlang();
  }

  Future<void> deleteSlang(String id) async {
    _slang = _slang.where((e) => e.id != id).toList();
    notifyListeners();
    await _saveSlang();
  }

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
    // Сленг удалённого вещества больше ничего не значит.
    final slang = _slang.where((e) => e.supplementId != supplement.id).toList();
    final slangChanged = slang.length != _slang.length;
    _slang = slang;
    notifyListeners();
    await _saveSupplements();
    if (slangChanged) await _saveSlang();
  }
}
