// lib/core/storage/json_list_store.dart
//
// Список объектов, сохранённый одной JSON-строкой в SharedPreferences.
// Так пока хранятся корзина, журнал действий, команды и шаблоны.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class JsonListStore<T> {
  const JsonListStore({
    required this.key,
    required this.fromJson,
    required this.toJson,
  });

  /// Ключ в SharedPreferences.
  final String key;
  final T Function(Map<String, dynamic> json) fromJson;
  final Map<String, dynamic> Function(T item) toJson;

  /// Сохранённый список или null, если его ещё не сохраняли.
  Future<List<T>?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return null;
    return (jsonDecode(raw) as List)
        .map((e) => fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(Iterable<T> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(items.map(toJson).toList()));
  }
}
