// Единый поиск: квесты (и выполненные), рутины, упражнения.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/exercises/models/exercise.dart';
import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/routines/models/routine.dart';
import 'package:flutter_test_logger/features/search/data/global_search.dart';
import 'package:flutter_test_logger/features/search/ui/search_page.dart';
import 'package:flutter_test_logger/features/trash/data/trash_store.dart';

import '../../helpers/in_memory_notes.dart';
import '../../helpers/localized_app.dart';
import '../../helpers/routine_stores.dart';

void main() {
  test('рутины ищутся по названию и шагам, «ё» не важна', () {
    final routines = [
      Routine(
        id: 'a',
        title: 'Зарядка',
        steps: ['Приседания', 'Ёлочка'],
        createdAt: DateTime(2026, 1, 1),
      ),
      Routine(id: 'b', title: 'Зубы', createdAt: DateTime(2026, 1, 1)),
    ];
    expect(searchRoutines(routines, 'присед').map((r) => r.id), ['a']);
    expect(searchRoutines(routines, 'елочка').map((r) => r.id), ['a']);
    expect(searchRoutines(routines, 'нет'), isEmpty);
    expect(searchRoutines(routines, ''), isEmpty);
  });

  test('упражнения: название, описание, теги', () {
    final exercises = [
      Exercise(
        id: 'x',
        name: 'Отжимания',
        description: 'Пресс и грудь',
        tags: const ['сила'],
        createdAt: DateTime(2026, 1, 1),
      ),
    ];
    expect(searchExercises(exercises, 'отжим'), hasLength(1));
    expect(searchExercises(exercises, 'грудь'), hasLength(1));
    expect(searchExercises(exercises, 'сила'), hasLength(1));
    expect(searchExercises(exercises, 'бег'), isEmpty);
  });

  group('screen', () {
    useInMemoryNotes();
    setUp(() => SharedPreferences.setMockInitialValues({}));

    testWidgets('одна строка ищет по квестам, рутинам и записям', (
      tester,
    ) async {
      final notes = NotesController(
        history: ActionLogStore(),
        trash: TrashStore(),
      );
      await tester.runAsync(notes.load);
      final quests = QuestsStore();
      await tester.runAsync(quests.load);
      await tester.runAsync(() async {
        quests.addQuest(
          Quest(
            id: 'q1',
            title: 'Купить гирлянду',
            folderId: quests.ensureFlowFolder('Папка'),
            isCompleted: true,
            createdAt: DateTime(2026, 12, 1),
          ),
        );
        await quests.flush();
      });
      final routines = prefsRoutinesStore();
      await tester.runAsync(routines.load);
      await tester.runAsync(() async {
        routines.addRoutine('Вечер', ['Повесить гирлянду']);
        await routines.flush();
      });
      await tester.pumpWidget(
        localizedApp(
          SearchPage(notes: notes, quests: quests, routines: routines),
          locale: const Locale('ru'),
        ),
      );
      await tester.pump();

      await tester.enterText(find.byKey(const Key('search_field')), 'гирлянд');
      await tester.pump();
      expect(find.byKey(const Key('search_quest_q1')), findsOneWidget);
      expect(find.byKey(const Key('search_quests')), findsOneWidget);
      expect(find.byKey(const Key('search_routines')), findsOneWidget);
      expect(find.byKey(const Key('search_nothing')), findsNothing);

      await tester.enterText(find.byKey(const Key('search_field')), 'снег');
      await tester.pump();
      expect(find.byKey(const Key('search_nothing')), findsOneWidget);
    });
  });
}
