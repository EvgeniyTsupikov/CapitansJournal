// test/features/routines/routines_store_test.dart
//
// Библиотека рутин: вложенные папки, рутины в папках и без, комплексы;
// удаление убирает рутины из комплексов; всё сохраняется.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/routines/data/routines_store.dart';
import 'package:flutter_test_logger/features/routines/models/routine.dart';

import '../../helpers/routine_stores.dart';

Future<RoutinesStore> _reloaded() async {
  final store = prefsRoutinesStore();
  await store.load();
  return store;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('шаги из текста: по строке, без пустых и маркеров', () {
    expect(
      parseRoutineSteps('- Отжимания\n\n• Приседания \n  Наклоны  '),
      ['Отжимания', 'Приседания', 'Наклоны'],
    );
  });

  test('папки, рутины и комплексы сохраняются', () async {
    final store = await _reloaded();
    expect(store.folders, isEmpty);
    store.addFolder('Спорт');
    final sport = store.folders.single.id;
    store.addFolder('Йога', parentId: sport);
    final yoga = store.folders.last.id;
    store.addRoutine('Физические упражнения', ['Отжимания', 'Приседания'],
        folderId: sport);
    store.addRoutine('Сурья намаскар', [], folderId: yoga);
    store.addRoutine('Почистить зубы', []);

    final exercise = store.routinesIn(sport).single;
    final surya = store.routinesIn(yoga).single;
    store.addComplex('Утренняя рутина', [exercise.id, surya.id]);
    await Future<void>.delayed(Duration.zero);

    final saved = await _reloaded();
    expect(saved.foldersIn(null).map((f) => f.name), ['Спорт']);
    expect(saved.foldersIn(sport).map((f) => f.name), ['Йога']);
    expect(saved.folderPath(yoga), 'Спорт / Йога');
    expect(saved.routinesIn(Routine.rootFolderId).map((r) => r.title),
        ['Почистить зубы']);
    expect(saved.routinesIn(sport).single.steps, ['Отжимания', 'Приседания']);
    final complex = saved.complexes.single;
    expect(saved.routinesOf(complex).map((r) => r.title),
        ['Физические упражнения', 'Сурья намаскар']);
  });

  test('удаление рутины и папки убирает рутины из комплексов', () async {
    final store = await _reloaded();
    store.addFolder('Спорт');
    final sport = store.folders.single.id;
    store.addFolder('Йога', parentId: sport);
    final yoga = store.folders.last.id;
    store.addRoutine('A', [], folderId: yoga);
    store.addRoutine('B', []);
    store.addRoutine('C', []);
    final ids = [for (final r in store.routines) r.id];
    store.addComplex('Все', ids);

    store.deleteRoutine(ids[1]);
    expect(store.complexes.single.routineIds, [ids[0], ids[2]]);

    store.deleteFolder(sport);
    expect(store.folders, isEmpty);
    expect(store.routines.map((r) => r.title), ['C']);
    expect(store.complexes.single.routineIds, [ids[2]]);
  });

  test('порядок: рутины в папке и папки среди соседей', () async {
    final store = await _reloaded();
    store.addRoutine('A', []);
    store.addRoutine('B', []);
    store.addRoutine('C', []);
    store.moveRoutineIn(Routine.rootFolderId, 2, 0);
    expect(store.routinesIn('').map((r) => r.title), ['C', 'A', 'B']);

    store.addFolder('X');
    store.addFolder('Y');
    store.moveFolderIn(null, 1, 0);
    expect(store.foldersIn(null).map((f) => f.name), ['Y', 'X']);

    store.addComplex('1', []);
    store.addComplex('2', []);
    store.moveComplex(1, 0);
    expect(store.complexes.map((c) => c.name), ['2', '1']);
  });

  test('рутина из пропавшей папки видна на первом экране', () async {
    final store = await _reloaded();
    store.addRoutine('Сирота', [], folderId: 'gone');
    expect(store.routinesIn(Routine.rootFolderId).single.title, 'Сирота');
  });

  test('JSON: пустые поля не пишутся, старое читается', () {
    final r = Routine(id: 'r', title: 'T', createdAt: DateTime(2026));
    expect(r.toJson().containsKey('steps'), isFalse);
    expect(Routine.fromJson(r.toJson()).folderId, Routine.rootFolderId);
    final f = RoutineFolder(
      id: 'f',
      name: 'F',
      parentId: 'p',
      createdAt: DateTime(2026),
    );
    expect(RoutineFolder.fromJson(f.toJson()).parentId, 'p');
    expect(f.copyWith(parentId: () => null).parentId, isNull);
    final c = RoutineComplex(
      id: 'c',
      name: 'C',
      routineIds: ['a', 'b'],
      createdAt: DateTime(2026),
    );
    expect(RoutineComplex.fromJson(c.toJson()).routineIds, ['a', 'b']);
  });
}
