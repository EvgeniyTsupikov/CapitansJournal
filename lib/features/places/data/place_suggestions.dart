// lib/features/places/data/place_suggestions.dart
//
// Предположения о локации по дням для вкладки «Локации».
//
// День попадает в список, если в его записях найдены города, маршрут
// отличается от уже записанной `#location:` и вы ещё не принимали
// и не скрывали именно этот маршрут. Решения хранятся по подписи маршрута
// (id городов), поэтому смена формата в настройках не возвращает
// разобранные дни, а новые города в записях дня — возвращают.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/archive/data/archive_notes.dart';
import 'package:flutter_test_logger/features/calendar/data/calendar_notes.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/places/data/gazetteer.dart';
import 'package:flutter_test_logger/features/places/data/place_route.dart';

/// Предположение для одного дня.
class PlaceSuggestion {
  const PlaceSuggestion({
    required this.date,
    required this.notes,
    required this.route,
    required this.text,
    required this.current,
  });

  /// Дата без времени.
  final DateTime date;

  /// Записи дня, от ранних к поздним.
  final List<Note> notes;

  /// Найденные города по порядку.
  final List<PlaceMatch> route;

  /// Маршрут строкой в выбранном формате.
  final String text;

  /// Локация, уже записанная в этот день, или null.
  final String? current;

  String get signature => routeSignature(route);
}

/// Предположения от нового дня к старому. [decisions] — разобранные дни:
/// ключ дня (`yyyy-MM-dd`) → подпись маршрута.
List<PlaceSuggestion> placeSuggestions(
  Iterable<Note> notes,
  Gazetteer gazetteer, {
  required RouteFormat format,
  required String Function(String code) countryName,
  Map<String, String> decisions = const {},
}) {
  final result = <PlaceSuggestion>[];
  String? country;
  // От старых дней к новым: страна последнего города переходит на
  // следующий день и помогает выбрать между одноимёнными городами.
  for (final day in archiveDays(notes).reversed) {
    final route = dayRoute(day.notes, gazetteer, preferCountry: country);
    if (route.isEmpty) continue;
    country = route.last.city.country;
    final text = formatRoute(route, format, countryName);
    final current = extractCommandValue(day.notes, 'location');
    if (current == text) continue;
    if (decisions[dayKey(day.date)] == routeSignature(route)) continue;
    result.add(PlaceSuggestion(
      date: day.date,
      notes: day.notes,
      route: route,
      text: text,
      current: current,
    ));
  }
  return result.reversed.toList();
}

/// Принятые и скрытые предположения.
class PlaceDecisions {
  PlaceDecisions([Map<String, String>? decided]) : decided = decided ?? {};

  static const String storageKey = 'place_decisions';

  /// Ключ дня → подпись маршрута.
  final Map<String, String> decided;

  static Future<PlaceDecisions> load() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(storageKey);
    if (json == null) return PlaceDecisions();
    try {
      return PlaceDecisions((jsonDecode(json) as Map).map(
        (key, value) => MapEntry(key as String, value as String),
      ));
    } catch (_) {
      return PlaceDecisions();
    }
  }

  /// Запоминает решение по дню предположения.
  Future<void> decide(PlaceSuggestion suggestion) async {
    decided[dayKey(suggestion.date)] = suggestion.signature;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode(decided));
  }
}
