// test/features/places/real_gazetteer_test.dart
//
// Настоящий словарь из assets/places: города находятся в обычных фразах,
// а обычные слова после предлогов не принимаются за города.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/places/data/gazetteer.dart';
import 'package:flutter_test_logger/features/places/data/place_detector.dart';
import 'package:flutter_test_logger/features/places/data/place_route.dart';

void main() {
  late Gazetteer g;
  late Map<String, String> ru;

  setUpAll(() {
    g = Gazetteer.parse(utf8.decode(
        gzip.decode(File('assets/places/cities.tsv.gz').readAsBytesSync())));
    final countries = jsonDecode(
        File('assets/places/countries.json').readAsStringSync()) as Map;
    ru = (countries['ru'] as Map).cast<String, String>();
  });

  List<String> found(String text) =>
      detectPlaces(text, g).map((p) => '${p.name}/${p.city.country}').toList();

  test('пример из поездки по Германии', () {
    final notes = [
      Note(text: 'Отправился из Мюнхена', createdAt: DateTime(2026, 12, 5, 8)),
      Note(text: 'Прибыл в Хоф', createdAt: DateTime(2026, 12, 5, 11)),
      Note(text: 'Еду дальше', createdAt: DateTime(2026, 12, 5, 12)),
      Note(text: 'Прибыл в Берлин', createdAt: DateTime(2026, 12, 5, 15)),
    ];
    expect(
      formatRoute(dayRoute(notes, g), RouteFormat.byCountry, (c) => ru[c]!),
      'Германия: Мюнхен → Хоф → Берлин',
    );
    expect(
      formatRoute(dayRoute([notes.last], g), RouteFormat.byCountry,
          (c) => ru[c]!),
      'Берлин, Германия',
    );
  });

  test('падежи и языки', () {
    expect(found('Прибыл в Мюнхен'), ['Мюнхен/DE']);
    expect(found('Гуляю в Праге'), ['Прага/CZ']);
    expect(found('Вернулся в Москву'), ['Москва/RU']);
    expect(found('Выехал из Киева'), ['Киев/UA']);
    expect(found('Ночую у Києві'), ['Київ/UA']);
    expect(found('Перелёт до Варшавы'), ['Варшава/PL']);
    expect(found('Fahre nach München'), ['München/DE']);
    expect(found('Arrived in Vienna'), ['Vienna/AT']);
  });

  // Слово с заглавной буквы после предлога, совпавшее с названием
  // небольшого города (например, «в Кафе» — Кафуэ в Замбии), всё же будет
  // найдено. Поэтому найденное — только предположение, его подтверждают.
  test('обычные слова после предлога — не города', () {
    for (final text in [
      'Пошёл в Магазин',
      'Был в Восторге',
      'Встреча в Офисе',
      'Ужин в Ресторане',
      'Зашёл в Аптеку',
    ]) {
      expect(found(text), isEmpty, reason: text);
    }
  });
}
