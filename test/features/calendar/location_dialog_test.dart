// test/features/calendar/location_dialog_test.dart
//
// Диалог локации: выбор страна → город → место возвращает путь.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_logger/features/calendar/ui/location_dialog.dart';
import 'package:flutter_test_logger/features/commands/models/command.dart';

import '../../helpers/localized_app.dart';

void main() {
  final command = Command(name: 'location', values: [
    LocationValue(name: 'Germany', children: [
      LocationValue(name: 'Munich', children: [
        LocationValue(name: 'Airport'),
      ]),
    ]),
    LocationValue(name: 'Ukraine'),
  ]);

  Future<String?> pick(WidgetTester tester, List<String> taps,
      {String? current}) async {
    String? result = 'not closed';
    await tester.pumpWidget(localizedApp(Builder(
      builder: (context) => TextButton(
        onPressed: () async {
          result = await showLocationDialog(context,
              currentLocation: current, locationCommand: command);
        },
        child: const Text('open'),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    for (final label in taps) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('страна, город и место дают полный путь', (tester) async {
    expect(await pick(tester, ['Germany', 'Munich', 'Airport']),
        'Germany > Munich > Airport');
  });

  testWidgets('смена страны сбрасывает город', (tester) async {
    expect(await pick(tester, ['Germany', 'Munich', 'Ukraine']), 'Ukraine');
  });

  testWidgets('текущая локация отмечена при открытии', (tester) async {
    expect(await pick(tester, [], current: 'Germany > Munich'),
        'Germany > Munich');
  });
}
