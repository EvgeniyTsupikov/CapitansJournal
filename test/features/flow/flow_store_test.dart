// test/features/flow/flow_store_test.dart
//
// «Поток»: комплекс — по пункту на рутину, галочка с временем, порядок
// внутри дня, задачи, удаление; всё сохраняется.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/flow/models/flow_item.dart';
import 'package:flutter_test_logger/features/routines/models/routine.dart';

import '../../helpers/routine_stores.dart';

final _created = DateTime(2026, 1, 1);
final _a = Routine(id: 'a', title: 'Отжимания', steps: ['20'], createdAt: _created);
final _b = Routine(id: 'b', title: 'Сурья намаскар', createdAt: _created);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('комплекс, рутина и задача в дне; порядок и галочки', () async {
    final flow = prefsFlowStore();
    await flow.load();
    final complex = RoutineComplex(
      id: 'm',
      name: 'Утро',
      routineIds: ['a', 'b'],
      createdAt: _created,
    );
    flow.addComplex('2026-12-06', complex, [_a, _b]);
    flow.addTask('2026-12-07', 'Завтра');
    flow.addTask('2026-12-06', 'Купить хлеб');
    flow.addRoutine('2026-12-06', _b);

    var day = flow.itemsOn('2026-12-06');
    expect(day.map((i) => i.title),
        ['Отжимания', 'Сурья намаскар', 'Купить хлеб', 'Сурья намаскар']);
    expect(day.first.complexName, 'Утро');
    expect(day.first.steps, ['20']);
    expect(day[2].isTask, isTrue);
    expect(day[3].complexId, isNull);

    flow.toggle(day.first.id);
    flow.moveIn('2026-12-06', 2, 0);
    flow.rename(day[2].id, 'Купить хлеб и молоко');
    flow.delete(day[3].id);
    await flow.flush();

    final saved = prefsFlowStore();
    await saved.load();
    day = saved.itemsOn('2026-12-06');
    expect(day.map((i) => i.title),
        ['Купить хлеб и молоко', 'Отжимания', 'Сурья намаскар']);
    expect(day[1].done, isTrue);
    expect(day[1].doneAt, isNotNull);
    expect(saved.itemsOn('2026-12-07').single.title, 'Завтра');
    expect(saved.days, ['2026-12-07', '2026-12-06']);

    saved.toggle(day[1].id);
    expect(saved.itemsOn('2026-12-06')[1].done, isFalse);
    expect(saved.itemsOn('2026-12-06')[1].doneAt, isNull);
  });

  test('свёрнутые шаги сохраняются', () async {
    final flow = prefsFlowStore();
    await flow.load();
    flow.addRoutine('2026-12-06', _a);
    final id = flow.items.single.id;
    flow.setCollapsed(id, true);
    await flow.flush();
    final saved = prefsFlowStore();
    await saved.load();
    expect(saved.items.single.collapsed, isTrue);
    expect(saved.items.single.toJson().containsKey('collapsed'), isTrue);
    saved.setCollapsed(id, false);
    expect(saved.items.single.toJson().containsKey('collapsed'), isFalse);
  });

  test('пустой комплекс ничего не добавляет', () async {
    final flow = prefsFlowStore();
    await flow.load();
    flow.addComplex(
      '2026-12-06',
      RoutineComplex(id: 'm', name: 'Пусто', createdAt: _created),
      [],
    );
    expect(flow.items, isEmpty);
  });

  test('JSON пункта', () {
    final item = FlowItem(
      id: 'i',
      day: '2026-12-06',
      title: 'T',
      createdAt: _created,
    );
    final json = item.toJson();
    expect(json.containsKey('routineId'), isFalse);
    final back = FlowItem.fromJson(json);
    expect(back.isTask, isTrue);
    expect(back.done, isFalse);
  });
}
