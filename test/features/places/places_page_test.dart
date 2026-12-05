// test/features/places/places_page_test.dart
//
// Вкладка «Локации»: предположение по дню с основаниями и уверенностью,
// «Записать», «Изменить», «Скрыть» — решения сохраняются фактами,
// текст записей не меняется.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/storage/records_database.dart';
import 'package:flutter_test_logger/features/facts/data/facts_store.dart';
import 'package:flutter_test_logger/features/facts/models/day_fact.dart';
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
  late FactsStore facts;
  late List<Note> notes;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    RecordsDatabase.provider = null;
    repo = newRepo();
    facts = FactsStore();
    notes = [
      Note(id: 'a', text: 'из Мюнхена', createdAt: DateTime(2026, 12, 5, 8)),
      Note(id: 'b', text: 'Прибыл в Хоф', createdAt: DateTime(2026, 12, 5, 11)),
      Note(id: 'c', text: 'Прибыл в Берлин', createdAt: DateTime(2026, 12, 5, 15)),
      Note(id: 'd', text: 'Обычный день', createdAt: DateTime(2026, 12, 6, 9)),
    ];
  });

  Future<void> show(WidgetTester tester) async {
    await tester.pumpWidget(localizedApp(Scaffold(
      body: PlacesPage(notes: notes, facts: facts, repository: repo),
    )));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the trip with its rules, confidence and phrases', (
    tester,
  ) async {
    await show(tester);
    expect(find.text('Germany: Мюнхен → Хоф → Берлин'), findsOneWidget);
    expect(find.text('Suggested by rules v1 · Confidence: 80%'), findsOneWidget);
    expect(find.text('«из Мюнхена»'), findsOneWidget);
    expect(find.byType(Card), findsOneWidget);
  });

  testWidgets('Save stores a confirmed fact and leaves notes untouched', (
    tester,
  ) async {
    await show(tester);
    await tester.tap(find.text('Save').last);
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsNothing);

    final fact = facts.acceptedLocation('2026-12-05')!;
    expect(fact.status, FactStatus.confirmed);
    expect(fact.source, FactSource.rules);
    expect(fact.confidence, 0.8);
    expect(fact.evidence.map((e) => e.noteId), ['a', 'b', 'c']);
    expect(FactLocation.fromJson(fact.value).text,
        'Germany: Мюнхен → Хоф → Берлин');
    expect(notes.first.text, 'из Мюнхена');
  });

  testWidgets('Edit stores the corrected text as edited', (tester) async {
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
    final fact = facts.acceptedLocation('2026-12-05')!;
    expect(fact.status, FactStatus.edited);
    expect(FactLocation.fromJson(fact.value).text, 'Мюнхен → Берлин');
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('Hide stores a rejected fact; the day stays hidden', (
    tester,
  ) async {
    await show(tester);
    await tester.tap(find.text('Hide'));
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsNothing);
    expect(facts.acceptedLocation('2026-12-05'), isNull);
    expect(facts.facts.single.status, FactStatus.rejected);

    // Новый экран и новая загрузка фактов — решение сохранено.
    await tester.pumpWidget(const SizedBox());
    facts = FactsStore();
    await facts.load();
    repo = newRepo();
    await show(tester);
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('a different current location is shown with its source', (
    tester,
  ) async {
    notes.first.text = '#location: Дом\nиз Мюнхена';
    await show(tester);
    expect(find.text('Now: Дом'), findsOneWidget);
    expect(find.text('Written by you in a note'), findsOneWidget);
  });
}
