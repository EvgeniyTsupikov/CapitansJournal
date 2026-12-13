// Расписание рутин: в «Поток» по дням недели, один раз на день.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/routines/models/routine.dart';

import '../../helpers/routine_stores.dart';

final _created = DateTime(2026, 1, 1);
// 2026-12-14 — понедельник, 2026-12-19 — суббота.
final _daily = Routine(
  id: 'd',
  title: 'Зарядка',
  weekdays: [1, 2, 3, 4, 5, 6, 7],
  createdAt: _created,
);
final _mwf = Routine(
  id: 'm',
  title: 'Зал',
  weekdays: [1, 3, 5],
  createdAt: _created,
);
final _none = Routine(id: 'n', title: 'Без', createdAt: _created);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('рутины по дням недели; без расписания не добавляются', () async {
    final flow = prefsFlowStore();
    await flow.load();
    final all = [_daily, _mwf, _none];
    expect(flow.applySchedule('2026-12-14', all), 2);
    expect(flow.itemsOn('2026-12-14').map((i) => i.title), ['Зарядка', 'Зал']);
    expect(flow.applySchedule('2026-12-19', all), 1);
    expect(flow.itemsOn('2026-12-19').map((i) => i.title), ['Зарядка']);
  });

  test(
    'повторно на тот же день не добавляется, удалённое не возвращается',
    () async {
      final flow = prefsFlowStore();
      await flow.load();
      flow.applySchedule('2026-12-14', [_daily]);
      flow.delete(flow.itemsOn('2026-12-14').single.id);
      expect(flow.applySchedule('2026-12-14', [_daily]), 0);
      expect(flow.itemsOn('2026-12-14'), isEmpty);
      await flow.flush();
      // После перезапуска отметки читаются из хранилища.
      final again = prefsFlowStore();
      await again.load();
      expect(again.applySchedule('2026-12-14', [_daily]), 0);
    },
  );

  test('прошлые дни не заполняются; уже есть такая рутина — не дублируется',
      () async {
    final flow = prefsFlowStore();
    await flow.load();
    expect(flow.applySchedule('2026-12-13', [_daily], today: '2026-12-14'), 0);
    expect(flow.applySchedule('2026-12-14', [_daily], today: '2026-12-14'), 1);
    // Копия без отметок (после восстановления): пункт уже в дне.
    final restored = prefsFlowStore();
    await restored.load();
    restored.addRoutine('2026-12-15', _daily);
    expect(
      restored.applySchedule('2026-12-15', [_daily], today: '2026-12-14'),
      0,
    );
    expect(restored.itemsOn('2026-12-15'), hasLength(1));
  });

  test('до загрузки ничего не добавляется', () {
    expect(prefsFlowStore().applySchedule('2026-12-14', [_daily]), 0);
  });

  test('расписание хранится в рутине', () {
    expect(Routine.fromJson(_mwf.toJson()).weekdays, [1, 3, 5]);
    expect(_none.toJson().containsKey('weekdays'), isFalse);
  });
}
