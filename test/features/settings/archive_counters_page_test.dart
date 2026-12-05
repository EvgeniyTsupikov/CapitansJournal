// test/features/settings/archive_counters_page_test.dart
//
// «Счётчики в архиве»: скрытие и порядок сохраняются сразу.

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/archive/data/archive_counters.dart';
import 'package:flutter_test_logger/features/settings/ui/archive_counters_page.dart';

import '../../helpers/localized_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('hides and reorders counters', (tester) async {
    await tester.pumpWidget(localizedApp(const ArchiveCountersPage()));
    await tester.pumpAndSettle();
    expect(find.text('Months'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('archive_counter_switch_months')),
    );
    await tester.pumpAndSettle();

    // «Записи» — наверх.
    // На телефоне перетаскивание начинается долгим нажатием.
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Notes')),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    final saved = await ArchiveCounterSettings.load();
    expect(saved.hidden, {ArchiveCounter.months});
    expect(saved.order.first, ArchiveCounter.notes);
    expect(saved.visible, [ArchiveCounter.notes, ArchiveCounter.days]);
  });
}
