// test/features/quests/quest_editing_test.dart
//
// Галочка «Выполнено» и вопрос «Сохранить?» при выходе из редактора.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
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
Future<List<Quest?>> _openEditor(
  WidgetTester tester, {
  Quest? quest,
  List<String> knownTags = const [],
}) async {
  final results = <Quest?>[];
  await tester.pumpWidget(
    localizedApp(
      Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            results.add(
              await Navigator.push<Quest>(
                context,
                MaterialPageRoute(
                  builder: (_) => QuestEditPage(
                    quest: quest ?? _quest,
                    knownTags: knownTags,
                  ),
                ),
              ),
            );
          },
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return results;
}

/// Хранилище квестов на SharedPreferences (в тестах — в памяти).
QuestsStore _prefsStore() => QuestsStore(
  folderStorage: JsonListStore<QuestFolder>(
    key: 'test_folders',
    fromJson: QuestFolder.fromJson,
    toJson: (f) => f.toJson(),
  ),
  questStorage: JsonListStore<Quest>(
    key: 'test_quests',
    fromJson: Quest.fromJson,
    toJson: (q) => q.toJson(),
  ),
);

Future<void> _back(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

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

  testWidgets('с изменениями: «Не сохранять» выходит без результата', (
    tester,
  ) async {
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
    final store = _prefsStore();
    store.addFolder('Docs');
    final folder = store.folders.single;
    store.addQuest(_quest.copyWith(folderId: folder.id));
    await tester.pumpWidget(
      localizedApp(QuestFolderPage(store: store, folder: folder)),
    );
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(store.quests.single.isCompleted, isTrue);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
  });

  testWidgets('теги: ввод через запятую, подсказка, удаление', (tester) async {
    final results = await _openEditor(
      tester,
      quest: _quest.copyWith(tags: ['work']),
      knownTags: ['health', 'work', 'finance'],
    );
    expect(find.byKey(const Key('quest_tag_work')), findsOneWidget);
    // Уже выбранный тег не подсказывается.
    expect(find.byKey(const Key('quest_tag_suggestion_work')), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('quest_tag_field')));
    await tester.enterText(
      find.byKey(const Key('quest_tag_field')),
      '#growth,',
    );
    await tester.pump();
    expect(find.byKey(const Key('quest_tag_growth')), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('quest_tag_suggestion_health')),
    );
    await tester.tap(find.byKey(const Key('quest_tag_suggestion_health')));
    await tester.pump();
    expect(find.byKey(const Key('quest_tag_health')), findsOneWidget);

    // Крестик убирает тег.
    await tester.ensureVisible(find.byKey(const Key('quest_tag_work')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('quest_tag_work')),
        matching: find.byTooltip('Remove tag'),
      ),
    );
    await tester.pump();

    // Набранное, но не добавленное тоже сохраняется; дубль — нет.
    await tester.enterText(find.byKey(const Key('quest_tag_field')), 'Health');
    await tester.pump();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(results.single?.tags, ['growth', 'health']);
  });

  test('теги и папка сохраняются в JSON, старые квесты — без тегов', () {
    final json = _quest.copyWith(tags: ['health']).toJson();
    expect(Quest.fromJson(json).tags, ['health']);
    json.remove('tags');
    expect(Quest.fromJson(json).tags, isEmpty);
    expect(_quest.toJson().containsKey('tags'), isFalse);
    json.remove('folderId');
    expect(Quest.fromJson(json).folderId, Quest.rootFolderId);

    final folder = QuestFolder(
      id: 'f2',
      name: 'Sub',
      parentId: 'f1',
      createdAt: DateTime(2025),
    );
    expect(QuestFolder.fromJson(folder.toJson()).parentId, 'f1');
    expect(folder.copyWith(parentId: () => null).parentId, isNull);
    expect(folder.copyWith(name: 'X').parentId, 'f1');
    expect(normalizeQuestTag('  ##Health '), 'Health');
  });

  test('номер квеста в JSON и код «Q-N»', () {
    expect(_quest.code, isEmpty);
    final numbered = _quest.copyWith(number: 12);
    expect(numbered.code, 'Q-12');
    expect(Quest.fromJson(numbered.toJson()).number, 12);
    expect(_quest.toJson().containsKey('number'), isFalse);
  });

  test('isCompleted сохраняется в JSON, старые квесты — не выполнены', () {
    final json = _quest.copyWith(isCompleted: true).toJson();
    expect(Quest.fromJson(json).isCompleted, isTrue);
    json.remove('isCompleted');
    expect(Quest.fromJson(json).isCompleted, isFalse);
  });
}
