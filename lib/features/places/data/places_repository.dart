// lib/features/places/data/places_repository.dart
//
// Загрузка словаря городов и названий стран из ассетов, формат маршрута.
// Словарь большой (~34 000 городов), поэтому разбирается в отдельном
// изоляте один раз за запуск и затем берётся из памяти.

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/places/data/gazetteer.dart';
import 'package:flutter_test_logger/features/places/data/place_route.dart';

const String citiesAsset = 'assets/places/cities.tsv.gz';
const String countriesAsset = 'assets/places/countries.json';

class PlacesRepository {
  PlacesRepository({
    Future<Gazetteer> Function()? loadGazetteer,
    Future<Map<String, Map<String, String>>> Function()? loadCountries,
  })  : _loadGazetteer = loadGazetteer ?? _gazetteerFromAssets,
        _loadCountries = loadCountries ?? _countriesFromAssets;

  /// Общий экземпляр приложения. Тесты подменяют его своим словарём.
  static PlacesRepository instance = PlacesRepository();

  final Future<Gazetteer> Function() _loadGazetteer;
  final Future<Map<String, Map<String, String>>> Function() _loadCountries;
  Future<Gazetteer>? _gazetteer;
  Future<Map<String, Map<String, String>>>? _countries;

  Future<Gazetteer> gazetteer() => _gazetteer ??= _loadGazetteer();

  /// Функция «код страны → название» на языке [localeName]
  /// (ru, uk, de, en; для других — английский, затем сам код).
  Future<String Function(String code)> countryNames(String localeName) async {
    final all = await (_countries ??= _loadCountries());
    final language = localeName.split(RegExp('[_-]')).first;
    final names = all[language] ?? all['en'] ?? const {};
    final english = all['en'] ?? const {};
    return (String code) => names[code] ?? english[code] ?? code;
  }

  static Future<Gazetteer> _gazetteerFromAssets() async {
    final bytes = await rootBundle.load(citiesAsset);
    final data = bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);
    return Isolate.run(() => Gazetteer.parse(utf8.decode(gzip.decode(data))));
  }

  static Future<Map<String, Map<String, String>>> _countriesFromAssets() async {
    final json = jsonDecode(await rootBundle.loadString(countriesAsset)) as Map;
    return json.map((language, names) => MapEntry(
          language as String,
          (names as Map).map((k, v) => MapEntry(k as String, v as String)),
        ));
  }
}

const String routeFormatKey = 'route_format';

Future<RouteFormat> loadRouteFormat() async {
  final prefs = await SharedPreferences.getInstance();
  final name = prefs.getString(routeFormatKey);
  return RouteFormat.values.firstWhere(
    (f) => f.name == name,
    orElse: () => RouteFormat.byCountry,
  );
}

Future<void> saveRouteFormat(RouteFormat format) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(routeFormatKey, format.name);
}
