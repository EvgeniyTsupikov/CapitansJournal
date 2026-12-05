// test/features/places/places_page_test.dart
//
// Вкладка «Локации»: предположение по дню, «Записать», «Изменить», «Скрыть».

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/places/data/gazetteer.dart';
import 'package:flutter_test_logger/features/places/data/places_repository.dart';
import 'package:flutter_test_logger/features/places/ui/places_page.dart';

import '../../helpers/localized_app.dart';

void main() {
  // Свой репозиторий в каждом тесте: кеш словаря — это Future, привязанный
  // к тесту, в котором он создан.
  PlacesRepository newRepo() => PlacesRepository(
    loadGazetteer: () async => Gazetteer.parse(
      '1\tDE\t1500000\tMunich\tМюнхен\n'
      '2\tDE\t45000\tHof\tХоф\n'
      '3\tDE\t3400000\tBerlin\tБерлин\n',
    ),
    loadCountries: () async => {
      'en': {'DE': 'Germany'},
    },
  );

  late PlacesRepository repo;
  late List<Note> notes;
  late List<(Note, String)> saved;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repo = newRepo();
    notes = [
      Note(text: 'Left Munich, из Мюнхена', createdAt: DateTime(2026, 12, 5, 8)),
      Note(text: 'Прибыл в Хоф', createdAt: DateTime(2026, 12, 5, 11)),
      Note(text: 'Прибыл в Берлин', createdAt: DateTime(2026, 12, 5, 15)),
      Note(text: 'Обычный день', createdAt: DateTime(2026, 12, 6, 9)),
    ];
    saved = [];
  });

  Future<void> show(WidgetTester tester) async {
    await tester.pumpWidget(localizedApp(Scaffold(
      body: PlacesPage(
        notes: notes,
        repository: repo,
        onNoteTextChanged: (note, text) {
          saved.add((note, text));
          note.text = text;
        },
      ),
    )));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the trip of the day', (tester) async {
    await show(tester);
    expect(find.text('Germany: Мюнхен → Хоф → Берлин'), findsOneWidget);
    expect(find.byType(Card), findsOneWidget);
  });

  testWidgets('Save writes #location into the first note of the day', (
    tester,
  ) async {
    await show(tester);
    await tester.tap(find.text('Save').last);
    await tester.pumpAndSettle();
    expect(saved.single.$1, same(notes.first));
    expect(
      saved.single.$2,
      '#location: Germany: Мюнхен → Хоф → Берлин\nLeft Munich, из Мюнхена',
    );
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('Edit saves the corrected text', (tester) async {
    await show(tester);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Мюнхен → Берлин');
    await tester.pump();
    await tester.tap(find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text('Save'),
    ));
    await tester.pumpAndSettle();
    expect(saved.single.$2, startsWith('#location: Мюнхен → Берлин\n'));
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('Hide keeps the day and remembers the decision', (tester) async {
    await show(tester);
    await tester.tap(find.text('Hide'));
    await tester.pumpAndSettle();
    expect(saved, isEmpty);
    expect(find.byType(Card), findsNothing);

    // Новый экран — решение сохранено.
    await tester.pumpWidget(const SizedBox());
    repo = newRepo();
    await show(tester);
    expect(find.byType(Card), findsNothing);
  });
}
