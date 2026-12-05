// test/features/quests/quest_editing_test.dart
//
// Галочка «Выполнено» и вопрос «Сохранить?» при выходе из редактора.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/models/quest_folder.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_edit_page.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_folder_page.dart';

import '../../helpers/localized_app.dart';

final _quest = Quest(
  id: 'q1',
  title: 'Visa',
  folderId: 'f1',
  createdAt: DateTime(2025, 1, 1),
);

/// Открывает редактор поверх пустого экрана и возвращает результат.
Future<List<Quest?>> _openEditor(WidgetTester tester) async {
  final results = <Quest?>[];
  await tester.pumpWidget(localizedApp(Builder(
    builder: (context) => TextButton(
      onPressed: () async {
        results.add(await Navigator.push<Quest>(
          context,
          MaterialPageRoute(builder: (_) => QuestEditPage(quest: _quest)),
        ));
      },
      child: const Text('open'),
    ),
  )));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return results;
}

Future<void> _back(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('без изменений выход без вопроса', (tester) async {
    final results = await _openEditor(tester);
    await _back(tester);
    expect(find.text('Save changes?'), findsNothing);
    expect(results, [null]);
  });

  testWidgets('с изменениями: «Отмена» оставляет в редакторе', (tester) async {
    final results = await _openEditor(tester);
    await tester.enterText(find.byType(TextField).first, 'Visa renewal');
    await tester.pump();
    await _back(tester);
    expect(find.text('Save changes?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(QuestEditPage), findsOneWidget);
    expect(results, isEmpty);
  });

  testWidgets('с изменениями: «Не сохранять» выходит без результата',
      (tester) async {
    final results = await _openEditor(tester);
    await tester.tap(find.text('Done'));
    await _back(tester);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.byType(QuestEditPage), findsNothing);
    expect(results, [null]);
  });

  testWidgets('с изменениями: «Сохранить» возвращает квест', (tester) async {
    final results = await _openEditor(tester);
    await tester.enterText(find.byType(TextField).first, 'Visa renewal');
    await tester.pump();
    await tester.tap(find.text('Done'));
    await _back(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Save').last);
    await tester.pumpAndSettle();
    expect(results.single?.title, 'Visa renewal');
    expect(results.single?.isCompleted, isTrue);
  });

  testWidgets('галочка в списке отмечает квест и сохраняет', (tester) async {
    List<Quest>? saved;
    await tester.pumpWidget(localizedApp(QuestFolderPage(
      folder: QuestFolder(id: 'f1', name: 'Docs', createdAt: DateTime(2025)),
      quests: [_quest],
      onQuestsChanged: (q) => saved = q,
    )));
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(saved?.single.isCompleted, isTrue);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
  });

  test('isCompleted сохраняется в JSON, старые квесты — не выполнены', () {
    final json = _quest.copyWith(isCompleted: true).toJson();
    expect(Quest.fromJson(json).isCompleted, isTrue);
    json.remove('isCompleted');
    expect(Quest.fromJson(json).isCompleted, isFalse);
  });
}
