// test/helpers/quests_page.dart
//
// Экран квестов в виджет-тесте: экран сам загружает хранилище и
// настройки — по-настоящему асинхронно. Ждём, пока загрузка закончится
// (а не фиксированную паузу: на медленной машине CI её не хватало, и
// кадр рисовался посреди загрузки), и только потом рисуем кадры.

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/ui/quests_page.dart';

import 'localized_app.dart';

Future<void> pumpQuestsPage(WidgetTester tester, QuestsStore store) async {
  await tester.pumpWidget(localizedApp(QuestsPage(store: store)));
  await tester.runAsync(() async {
    await store.lastLoad;
    // Настройки экрана читаются из SharedPreferences (в тестах — память).
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  await tester.pumpAndSettle();
}
