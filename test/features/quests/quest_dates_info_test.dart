// test/features/quests/quest_dates_info_test.dart
//
// В редакторе квеста — даты создания и завершения (только чтение).

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_edit_page.dart';

import '../../helpers/localized_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('редактор: создан; у выполненного — ещё и завершён', (
    tester,
  ) async {
    final quest = Quest(
      id: 'a',
      title: 'Q',
      folderId: Quest.rootFolderId,
      isCompleted: true,
      completedAt: DateTime(2026, 12, 13, 18),
      createdAt: DateTime(2026, 12, 1),
    );
    await tester.pumpWidget(localizedApp(QuestEditPage(quest: quest)));
    await tester.pumpAndSettle();

    final info = tester.widget<Text>(
      find.byKey(const Key('quest_dates_info')),
    );
    expect(info.data, contains('Created'));
    expect(info.data, contains('Completed'));
  });

  testWidgets('редактор: у активного квеста только дата создания', (
    tester,
  ) async {
    final quest = Quest(
      id: 'a',
      title: 'Q',
      folderId: Quest.rootFolderId,
      createdAt: DateTime(2026, 12, 1),
    );
    await tester.pumpWidget(localizedApp(QuestEditPage(quest: quest)));
    await tester.pumpAndSettle();

    final info = tester.widget<Text>(
      find.byKey(const Key('quest_dates_info')),
    );
    expect(info.data, contains('Created'));
    expect(info.data, isNot(contains('Completed')));
  });
}
