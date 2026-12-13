// Кнопки квестов не уезжают вверх вместе с клавиатурой: экран квестов
// не подстраивается под неё (клавиатура — на экране правки).

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/quests/data/quests_store.dart';

import '../../helpers/quests_page.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('экран квестов не сдвигает кнопки при клавиатуре', (
    tester,
  ) async {
    await pumpQuestsPage(tester, QuestsStore());
    final scaffold = tester.widget<Scaffold>(
      find.ancestor(
        of: find.byKey(const Key('quest_add')),
        matching: find.byType(Scaffold),
      ),
    );
    expect(scaffold.resizeToAvoidBottomInset, isFalse);
  });
}
