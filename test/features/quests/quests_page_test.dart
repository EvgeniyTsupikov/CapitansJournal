// test/features/quests/quests_page_test.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/ui/quests_page.dart';

import '../../helpers/localized_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('показывает папки и добавляет новую', (tester) async {
    await tester.pumpWidget(localizedApp(const QuestsPage()));
    await tester.pumpAndSettle();
    for (final name in QuestsStore.defaultFolderNames) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('0 quests'), findsNWidgets(4));
    expect(find.byType(AppBar), findsNothing);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Travel');
    // Текст должен попасть в поле до нажатия «Сохранить».
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Travel'), findsOneWidget);
    // Сохранение не ждёт экран: читаем хранилище по-настоящему асинхронно.
    final store = QuestsStore();
    await tester.runAsync(store.load);
    expect(store.folders.last.name, 'Travel');
  });
}
