// lib/features/places/data/place_route.dart
//
// Маршрут дня из найденных городов и его запись в строку локации:
//   «Мюнхен, Германия» — один город;
//   «Германия: Мюнхен → Хоф → Берлин; Чехия: Прага» — поездка (по умолчанию).
// Формат поездки выбирается в настройках ([RouteFormat]).

import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/places/data/gazetteer.dart';
import 'package:flutter_test_logger/features/places/data/place_detector.dart';

/// Как записывать поездку через несколько городов.
enum RouteFormat {
  /// «Германия: Мюнхен → Хоф; Чехия: Прага».
  byCountry,

  /// «Мюнхен (Германия) → Хоф (Германия) → Прага (Чехия)».
  withCountry,

  /// «Мюнхен → Хоф → Прага».
  citiesOnly,
}

const String _arrow = ' → ';

/// Города дня по времени записей; один и тот же город подряд — один раз.
List<PlaceMatch> dayRoute(
  List<Note> dayNotes,
  Gazetteer gazetteer, {
  String? preferCountry,
}) {
  final sorted = [...dayNotes]
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final route = <PlaceMatch>[];
  var country = preferCountry;
  for (final note in sorted) {
    for (final place in detectPlaces(
      note.text,
      gazetteer,
      preferCountry: country,
    )) {
      country = place.city.country;
      if (route.isEmpty || route.last.city.id != place.city.id) {
        route.add(place);
      }
    }
  }
  return route;
}

/// Подпись маршрута, не зависящая от формата и языка: id городов.
String routeSignature(List<PlaceMatch> route) =>
    route.map((p) => p.city.id).join('>');

/// Маршрут строкой для `#location:`. [countryName] — название страны по
/// коду на языке приложения.
String formatRoute(
  List<PlaceMatch> route,
  RouteFormat format,
  String Function(String code) countryName,
) {
  if (route.isEmpty) return '';
  if (route.length == 1) {
    final place = route.single;
    return format == RouteFormat.citiesOnly
        ? place.name
        : '${place.name}, ${countryName(place.city.country)}';
  }
  switch (format) {
    case RouteFormat.citiesOnly:
      return route.map((p) => p.name).join(_arrow);
    case RouteFormat.withCountry:
      return route
          .map((p) => '${p.name} (${countryName(p.city.country)})')
          .join(_arrow);
    case RouteFormat.byCountry:
      final groups = <List<PlaceMatch>>[];
      for (final place in route) {
        if (groups.isEmpty ||
            groups.last.last.city.country != place.city.country) {
          groups.add([place]);
        } else {
          groups.last.add(place);
        }
      }
      return groups
          .map((g) =>
              '${countryName(g.first.city.country)}: '
              '${g.map((p) => p.name).join(_arrow)}')
          .join('; ');
  }
}
