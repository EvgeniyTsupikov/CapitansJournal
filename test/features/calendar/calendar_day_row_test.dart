// test/features/calendar/calendar_day_row_test.dart
//
// Строка дня календаря: число с стрелкой и заголовок «Локация»
// помещаются в одну строку на узком экране телефона.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_logger/features/calendar/ui/calendar_day_row.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

import '../../helpers/localized_app.dart';

void main() {
  testWidgets('число дня и заголовки не переносятся по буквам', (tester) async {
    // Ширина обычного телефона.
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(localizedApp(Scaffold(
      body: Column(children: [
        const CalendarTableHeader(),
        CalendarDayRow(
          day: 3,
          notes: [Note(text: 'a', createdAt: DateTime(2026, 12, 3, 10))],
          location: null,
          isExpanded: false,
          onToggle: () {},
          onShowAll: () {},
          onCollapse: () {},
          onLocationTap: () {},
          onLongPress: () {},
        ),
      ]),
    )));

    double lineHeight(Finder f) => tester.getSize(f).height;
    // Одна строка текста размером 14 — не выше ~20 пикселей (две строки — 40).
    expect(lineHeight(find.text('03')), lessThan(30));
    expect(find.byIcon(Icons.expand_more), findsWidgets);
    // Заголовок «Location» не разбит на две строки.
    expect(lineHeight(find.text('Location')), lessThan(30));
    expect(tester.takeException(), isNull);
  });
}
