// test/features/calendar/calendar_month_grid_test.dart
//
// Календарь в виде сетки: дни недели, метки записей, выделение сегодняшнего
// дня и окно с записями дня по нажатию.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_logger/features/calendar/data/calendar_view_mode.dart';
import 'package:flutter_test_logger/features/calendar/ui/calendar_month_grid.dart';
import 'package:flutter_test_logger/features/calendar/ui/calendar_view_page.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

import '../../helpers/localized_app.dart';

void main() {
  final notes = [
    Note(text: 'Breakfast', createdAt: DateTime(2025, 12, 1, 8, 5)),
    Note(text: '#location: Munich', createdAt: DateTime(2025, 12, 1, 7, 0)),
    Note(text: 'Walk', createdAt: DateTime(2025, 12, 2, 18, 30)),
    Note(text: 'Other month', createdAt: DateTime(2025, 11, 30, 10)),
  ];

  Future<void> pumpGrid(WidgetTester tester) async {
    await tester.pumpWidget(localizedApp(CalendarViewPage(
      notes: notes,
      initialMonth: DateTime(2025, 12),
      today: DateTime(2025, 12, 2),
      viewMode: CalendarViewMode.grid,
    )));
    await tester.pumpAndSettle();
  }

  testWidgets('показывает дни недели с понедельника и числа месяца',
      (tester) async {
    await pumpGrid(tester);
    expect(find.byType(CalendarMonthGrid), findsOneWidget);
    expect(CalendarMonthGrid.weekdayNames('en'),
        ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']);
    expect(CalendarMonthGrid.weekdayNames('ru').first.toLowerCase(), 'пн');
    expect(find.text('Mon'), findsOneWidget);
    expect(find.text('Sun'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('31'), findsOneWidget);
    // Таблицы-списка нет.
    expect(find.text('Daily Log'), findsNothing);
  });

  testWidgets('метка только у дней с записями', (tester) async {
    await pumpGrid(tester);
    expect(find.byKey(const ValueKey('grid_dot_1')), findsOneWidget);
    expect(find.byKey(const ValueKey('grid_dot_2')), findsOneWidget);
    expect(find.byKey(const ValueKey('grid_dot_3')), findsNothing);
    expect(find.byKey(const ValueKey('grid_dot_30')), findsNothing);
  });

  testWidgets('сегодняшний день обведён', (tester) async {
    await pumpGrid(tester);
    BoxDecoration decorationOf(int day) => tester
        .widget<Container>(find.descendant(
          of: find.byKey(ValueKey('grid_day_$day')),
          matching: find.byType(Container),
        ).first)
        .decoration! as BoxDecoration;
    expect(decorationOf(2).border, isNotNull);
    expect(decorationOf(1).border, isNull);
  });

  testWidgets('нажатие на день открывает окно с записями и локацией',
      (tester) async {
    await pumpGrid(tester);
    await tester.tap(find.byKey(const ValueKey('grid_day_1')));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('December 1, 2025'), findsOneWidget);
    expect(find.text('Munich'), findsOneWidget);
    expect(find.text('07:00: #location: Munich'), findsOneWidget);
    expect(find.text('08:05: Breakfast'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('день без записей — окно с «No notes»', (tester) async {
    await pumpGrid(tester);
    await tester.tap(find.byKey(const ValueKey('grid_day_10')));
    await tester.pumpAndSettle();
    expect(find.text('No notes'), findsOneWidget);
    expect(find.text('No location'), findsOneWidget);
  });

  testWidgets('долгое нажатие на день с записями открывает меню дня',
      (tester) async {
    await pumpGrid(tester);
    await tester.longPress(find.byKey(const ValueKey('grid_day_2')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Copy'), findsOneWidget);
  });
}
