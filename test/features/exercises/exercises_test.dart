// test/features/exercises/exercises_test.dart
//
// Упражнения: каталог (создать, изменить, удалить, фильтр по тегу),
// упражнения в рутине (ссылкой) и прямо в «Потоке».

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/exercises/data/exercises_store.dart';
import 'package:flutter_test_logger/features/exercises/models/exercise.dart';
import 'package:flutter_test_logger/features/exercises/ui/exercises_page.dart';
import 'package:flutter_test_logger/features/flow/data/flow_store.dart';
import 'package:flutter_test_logger/features/flow/models/flow_item.dart';
import 'package:flutter_test_logger/features/flow/ui/flow_page.dart';
import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/features/routines/ui/routine_library_page.dart';

import '../../helpers/localized_app.dart';
import '../../helpers/routine_stores.dart';

ExercisesStore _exercises({ActionLogStore? history}) => ExercisesStore(
  history: history,
  storage: JsonListStore<Exercise>(
    key: 'test_exercises',
    fromJson: Exercise.fromJson,
    toJson: (e) => e.toJson(),
  ),
);

Future<void> _tapKey(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

/// Окно упражнения: название, описание, теги — и «Сохранить».
Future<void> _fillExercise(
  WidgetTester tester,
  String name, {
  String description = '',
  String tags = '',
}) async {
  await tester.enterText(find.byKey(const Key('exercise_name')), name);
  await tester.enterText(
    find.byKey(const Key('exercise_description')),
    description,
  );
  await tester.enterText(find.byKey(const Key('exercise_tags')), tags);
  await tester.pump();
  await _tapKey(tester, 'exercise_save');
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('теги из строки: без пустых, повторов и «#»', () {
    expect(parseExerciseTags('#спина, Растяжка;; спина\nноги'), [
      'спина',
      'Растяжка',
      'ноги',
    ]);
  });

  test('каталог: сохраняется, теги, фильтр, журнал', () async {
    final history = ActionLogStore(
      storage: JsonListStore(
        key: 'test_logs',
        fromJson: (j) => throw UnimplementedError(),
        toJson: (l) => l.toJson(),
      ),
    );
    final store = _exercises(history: history);
    await store.load();
    final plank = store.add('Планка', description: '1 минута', tags: ['пресс']);
    store.add('Мост', tags: ['Спина', 'растяжка']);
    store.add('Кошка', tags: ['спина']);
    store.update(plank.copyWith(name: 'Боковая планка'));
    await store.flush();

    final reloaded = _exercises();
    await reloaded.load();
    expect(reloaded.exercises.map((e) => e.name), [
      'Боковая планка',
      'Кошка',
      'Мост',
    ]);
    expect(reloaded.allTags, ['пресс', 'растяжка', 'Спина']);
    expect(reloaded.withTag('спина').map((e) => e.name), ['Кошка', 'Мост']);
    expect(reloaded.byId(plank.id)?.description, '1 минута');

    reloaded.delete(plank.id);
    expect(reloaded.byId(plank.id), isNull);
    expect(history.logs.map((l) => '${l.action} ${l.metadata?['kind']}'), [
      'edit exercise',
      'create exercise',
      'create exercise',
      'create exercise',
    ]);
  });

  test('упражнения рутины: в «Поток» — шагами, удалённое пропадает', () async {
    final exercises = _exercises();
    final routines = prefsRoutinesStore();
    final flow = FlowStore(
      exercises: exercises,
      storage: JsonListStore<FlowItem>(
        key: 'test_flow',
        fromJson: FlowItem.fromJson,
        toJson: (i) => i.toJson(),
      ),
    );
    final squat = exercises.add('Приседания');
    final plank = exercises.add('Планка');
    routines.addRoutine(
      'Зарядка',
      ['Разминка'],
      exerciseIds: [squat.id, plank.id],
    );
    flow.addRoutine('2026-12-13', routines.routines.single);
    expect(flow.itemsOn('2026-12-13').single.steps, [
      'Разминка',
      'Приседания',
      'Планка',
    ]);

    exercises.delete(squat.id);
    routines.dropExercise(squat.id);
    expect(routines.routines.single.exerciseIds, [plank.id]);
    // Прошлые дни не меняются.
    expect(flow.itemsOn('2026-12-13').single.steps, hasLength(3));

    flow.addExercise('2026-12-14', plank);
    final item = flow.itemsOn('2026-12-14').single;
    expect(item.title, 'Планка');
    expect(item.isExercise, isTrue);
    expect(item.isTask, isFalse);
    expect(FlowItem.fromJson(item.toJson()).exerciseId, plank.id);
    await flow.flush();
    await routines.flush();
    await exercises.flush();
  });

  testWidgets('Архив → «Упражнения»: создать, фильтр, карточка, удалить', (
    tester,
  ) async {
    final store = _exercises();
    final routines = prefsRoutinesStore();
    await tester.pumpWidget(
      localizedApp(ExercisesPage(store: store, routines: routines)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('exercises_empty')), findsOneWidget);

    await _tapKey(tester, 'exercise_add');
    await _fillExercise(
      tester,
      'Plank',
      description: 'One minute',
      tags: 'core',
    );
    await _tapKey(tester, 'exercise_add');
    // Известный тег — подсказкой.
    await tester.enterText(find.byKey(const Key('exercise_name')), 'Bridge');
    await _tapKey(tester, 'exercise_tag_suggest_core');
    await tester.enterText(
      find.byKey(const Key('exercise_tags')),
      'core, back',
    );
    await tester.pump();
    await _tapKey(tester, 'exercise_save');
    await _tapKey(tester, 'exercise_add');
    await _fillExercise(tester, 'Cat', tags: 'back');
    expect(find.byKey(const Key('exercise_Plank')), findsOneWidget);
    expect(find.text('#core · One minute'), findsOneWidget);

    // Фильтр по тегу.
    await _tapKey(tester, 'exercise_filter_back');
    expect(find.byKey(const Key('exercise_Plank')), findsNothing);
    expect(find.byKey(const Key('exercise_Cat')), findsOneWidget);
    expect(find.byKey(const Key('exercise_Bridge')), findsOneWidget);
    await _tapKey(tester, 'exercise_filter_all');
    expect(find.byKey(const Key('exercise_Plank')), findsOneWidget);

    // Карточка → изменить.
    routines.addRoutine(
      'Morning',
      [],
      exerciseIds: [store.exercises.firstWhere((e) => e.name == 'Plank').id],
    );
    await _tapKey(tester, 'exercise_Plank');
    expect(find.byKey(const Key('exercise_card')), findsOneWidget);
    expect(find.text('In routines: Morning'), findsOneWidget);
    await _tapKey(tester, 'exercise_card_edit');
    await tester.enterText(
      find.byKey(const Key('exercise_name')),
      'Side plank',
    );
    await tester.pump();
    await _tapKey(tester, 'exercise_save');
    expect(find.byKey(const Key('exercise_Side plank')), findsOneWidget);

    // Удалить — пропадает и из рутины.
    await _tapKey(tester, 'exercise_menu_Side plank');
    await _tapKey(tester, 'exercise_delete');
    await _tapKey(tester, 'confirm_delete');
    expect(find.byKey(const Key('exercise_Side plank')), findsNothing);
    expect(routines.routines.single.exerciseIds, isEmpty);
    await tester.runAsync(() async {
      await store.flush();
      await routines.flush();
    });
  });

  testWidgets('рутина с упражнением; «Поток»: упражнение и новое', (
    tester,
  ) async {
    final exercises = _exercises();
    final routines = prefsRoutinesStore();
    final flow = FlowStore(
      exercises: exercises,
      storage: JsonListStore<FlowItem>(
        key: 'test_flow',
        fromJson: FlowItem.fromJson,
        toJson: (i) => i.toJson(),
      ),
    );
    exercises.add('Squats', tags: ['legs']);

    await tester.pumpWidget(
      localizedApp(RoutineLibraryPage(store: routines, exercises: exercises)),
    );
    await tester.pumpAndSettle();
    await _tapKey(tester, 'routine_add');
    await _tapKey(tester, 'routine_new_routine');
    await tester.enterText(find.byKey(const Key('routine_name')), 'Workout');
    await tester.enterText(find.byKey(const Key('routine_steps')), 'Warm-up');
    await tester.pump();
    await _tapKey(tester, 'routine_add_exercise');
    await _tapKey(tester, 'pick_exercise_Squats');
    await _tapKey(tester, 'pick_exercises_done');
    expect(find.byKey(const Key('routine_exercise_Squats')), findsOneWidget);
    await _tapKey(tester, 'routine_save');
    expect(find.text('Warm-up, Squats'), findsOneWidget);
    expect(routines.routines.single.exerciseIds, [
      exercises.exercises.single.id,
    ]);

    // «Поток»: «+» → «Упражнение» → новое прямо отсюда.
    await tester.pumpWidget(
      localizedApp(
        FlowPage(
          flow: flow,
          routines: routines,
          exercises: exercises,
          now: () => DateTime(2026, 12, 13, 9),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _tapKey(tester, 'flow_add');
    await _tapKey(tester, 'flow_add_exercise');
    await _tapKey(tester, 'pick_exercise_new');
    await _fillExercise(tester, 'Lunges', tags: 'legs');
    await _tapKey(tester, 'pick_exercise_Squats');
    await _tapKey(tester, 'pick_exercises_done');
    expect(find.text('Lunges'), findsOneWidget);
    expect(find.text('Squats'), findsOneWidget);
    expect(find.text('Done 0 of 2'), findsOneWidget);
    expect(exercises.exercises.map((e) => e.name), ['Lunges', 'Squats']);

    // Рутина в «Поток» — упражнения шагами.
    await _tapKey(tester, 'flow_add');
    await _tapKey(tester, 'flow_add_routine');
    await _tapKey(tester, 'pick_routine_Workout');
    await _tapKey(tester, 'pick_routines_ok');
    expect(find.text('• Warm-up'), findsOneWidget);
    expect(find.text('• Squats'), findsOneWidget);
    await tester.runAsync(() async {
      await flow.flush();
      await routines.flush();
      await exercises.flush();
    });
  });
}
