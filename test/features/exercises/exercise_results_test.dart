// Результаты упражнений: запись по дням и ход «20 → 25 → 30».

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/exercises/data/exercises_store.dart';
import 'package:flutter_test_logger/features/exercises/models/exercise.dart';

ExercisesStore _store() => ExercisesStore(
  storage: JsonListStore<Exercise>(
    key: 'test_exercises_results',
    fromJson: Exercise.fromJson,
    toJson: (e) => e.toJson(),
  ),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('результаты по дням, замена за тот же день, ход и хранение', () async {
    final store = _store();
    await store.load();
    final e = store.add('Приседания');
    store.addResult(e.id, '2026-12-03', '30');
    store.addResult(e.id, '2026-12-01', '20');
    store.addResult(e.id, '2026-12-02', '25');
    store.addResult(e.id, '2026-12-03', '32');
    store.addResult(e.id, '2026-12-04', '  ');
    expect(exerciseProgress(store.byIds([e.id]).single), '20 → 25 → 32');

    store.removeResult(e.id, '2026-12-02');
    expect(exerciseProgress(store.byIds([e.id]).single), '20 → 32');

    await store.flush();
    final again = _store();
    await again.load();
    expect(exerciseProgress(again.byIds([e.id]).single), '20 → 32');
  });

  test('в ходе — только последние значения', () {
    final e = Exercise(
      id: 'x',
      name: 'Х',
      results: [
        for (var i = 1; i <= 8; i++)
          ExerciseResult(day: '2026-12-0$i', value: '$i'),
      ],
      createdAt: DateTime(2026),
    );
    expect(exerciseProgress(e), '3 → 4 → 5 → 6 → 7 → 8');
  });
}
