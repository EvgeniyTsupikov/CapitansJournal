// test/features/places/places_tab_app_test.dart
//
// Вкладка «Локации» в приложении: предположение записывается в локацию
// дня и сохраняется в базе. И настоящий словарь грузится из ассетов.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/app/app.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';
import 'package:flutter_test_logger/features/places/data/gazetteer.dart';
import 'package:flutter_test_logger/features/places/data/places_repository.dart';

import '../../helpers/in_memory_notes.dart';

void main() {
  useInMemoryNotes();

  setUp(() {
    PlacesRepository.instance = PlacesRepository(
      loadGazetteer: () async =>
          Gazetteer.parse('1\tDE\t1500000\tMunich\tМюнхен\n'),
      loadCountries: () async => {
        'ru': {'DE': 'Германия'},
      },
    );
  });
  tearDown(() => PlacesRepository.instance = PlacesRepository());

  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a suggestion is saved as the location of the day', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'welcome_shown': true,
      'notes_json': jsonEncode([
        {
          'text': 'Прибыл в Мюнхен',
          'createdAt': DateTime(2026, 12, 5, 9).toIso8601String(),
        },
      ]),
    });
    await launch(tester);
    await tester.tap(find.text('Локации'));
    await tester.pumpAndSettle();
    expect(find.text('Мюнхен, Германия'), findsOneWidget);

    await tester.tap(find.text('Записать'));
    await tester.pumpAndSettle();
    expect(find.text('Мюнхен, Германия'), findsNothing);

    final saved =
        await tester.runAsync(() => NotesRepository.instance.loadAll());
    expect(saved!.single.text, '#location: Мюнхен, Германия\nПрибыл в Мюнхен');
  });

  testWidgets('the real city list loads from the assets', (tester) async {
    final repo = PlacesRepository();
    final g = await tester.runAsync(repo.gazetteer);
    expect(g!.cities.length, greaterThan(30000));
    expect(g.find('Хоф')!.city.country, 'DE');
    final names = await tester.runAsync(() => repo.countryNames('uk'));
    expect(names!('DE'), 'Німеччина');
    expect(names('XX'), 'XX');
  });
}
