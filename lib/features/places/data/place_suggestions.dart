// lib/features/places/data/place_suggestions.dart
//
// Предположения о локации по дням для вкладки «Локации».
//
// День попадает в список, если в его записях найдены города, маршрут
// отличается от текущей локации дня, и по этому маршруту (его подписи —
// id городов) ещё нет вашего решения в фактах: принятого или
// отклонённого. Поэтому смена формата в настройках не возвращает
// разобранные дни, а новые города в записях дня — возвращают.

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/archive/data/archive_notes.dart';
import 'package:flutter_test_logger/features/facts/data/facts_store.dart';
import 'package:flutter_test_logger/features/facts/models/day_fact.dart';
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

  /// Локация дня сейчас, или null.
  final DayLocation? current;

  String get day => dayKey(date);

  String get signature => routeSignature(route);

  /// Значение будущего факта: текст и города.
  FactLocation get value => FactLocation(text, [
        for (final p in route)
          LocationPlace(p.city.id, p.name, p.city.country),
      ]);

  /// Основания: записи и фразы, где найдены города.
  List<FactEvidence> get evidence => [
        for (final p in route)
          if (p.noteId != null) FactEvidence(p.noteId!, p.quote),
      ];

  double get confidence => routeConfidence(route);
}

/// Предположения от нового дня к старому.
List<PlaceSuggestion> placeSuggestions(
  Iterable<Note> notes,
  Gazetteer gazetteer, {
  required RouteFormat format,
  required String Function(String code) countryName,
  required FactsStore facts,
}) {
  final result = <PlaceSuggestion>[];
  String? country;
  // От старых дней к новым: страна последнего города переходит на
  // следующий день и помогает выбрать между одноимёнными городами.
  for (final day in archiveDays(notes).reversed) {
    final route = dayRoute(day.notes, gazetteer, preferCountry: country);
    if (route.isEmpty) continue;
    country = route.last.city.country;
    final key = dayKey(day.date);
    final text = formatRoute(route, format, countryName);
    final current = facts.locationFor(key, day.notes);
    if (current?.text == text) continue;
    final signature = routeSignature(route);
    final decided = facts.forDay(key, FactKind.location).any((f) =>
        f.source != FactSource.user &&
        FactLocation.fromJson(f.value).signature == signature);
    if (decided) continue;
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
