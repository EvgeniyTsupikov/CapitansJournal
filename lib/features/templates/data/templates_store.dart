// lib/features/templates/data/templates_store.dart
//
// Шаблоны записей. Экрана для них пока нет; при первом запуске создаются
// шаблоны «Утро» и «Вечер», чтобы данные были на месте.

import 'package:flutter_test_logger/core/storage/db_list_store.dart';
import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/templates/models/template.dart';

class TemplatesStore {
  TemplatesStore({JsonListStore<Template>? storage})
      : _storage = storage ?? defaultStorage;

  static final JsonListStore<Template> defaultStorage = DbListStore(
    key: 'templates_json',
    fromJson: Template.fromJson,
    toJson: (t) => t.toJson(),
  );

  final JsonListStore<Template> _storage;
  List<Template> templates = [];

  Future<void> load() async {
    final saved = await _storage.load();
    if (saved == null) {
      templates = [
        Template(id: '1', name: 'Утро', location: '', state: '', practices: ''),
        Template(id: '2', name: 'Вечер', location: '', state: '', practices: ''),
      ];
      await _storage.save(templates);
    } else {
      templates = saved;
    }
  }
}
