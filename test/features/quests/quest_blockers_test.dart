// Связи «зависит от / блокирует»: хранилище, кольца, предупреждение.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_folder_page.dart';

import '../../helpers/localized_app.dart';

Quest _q(String id, {List<String> blockedBy = const [], bool done = false}) =>
    Quest(
      id: id,
      title: 'Квест $id',
      folderId: 'f',
      blockedBy: blockedBy,
      isCompleted: done,
      createdAt: DateTime(2026, 1, 1),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('JSON: blockedBy пишется, только если не пусто', () {
    expect(_q('a', blockedBy: ['b']).toJson()['blockedBy'], ['b']);
    expect(_q('a').toJson().containsKey('blockedBy'), isFalse);
    expect(Quest.fromJson(_q('a', blockedBy: ['b']).toJson()).blockedBy, ['b']);
  });

  test('невыполненные блокирующие и зависящие', () async {
    final store = QuestsStore();
    await store.load();
    store.addQuest(_q('a', done: true));
    store.addQuest(_q('b'));
    store.addQuest(_q('c', blockedBy: ['a', 'b', 'удалён']));
    final c = store.quests.firstWhere((q) => q.id == 'c');
    expect(store.unfinishedBlockers(c).map((q) => q.id), ['b']);
    expect(store.dependentsOf('b').map((q) => q.id), ['c']);
  });

  test('кольцо запрещено: сам на себя и по цепочке', () async {
    final store = QuestsStore();
    await store.load();
    store.addQuest(_q('a'));
    store.addQuest(_q('b', blockedBy: ['a']));
    store.addQuest(_q('c', blockedBy: ['b']));
    final a = store.quests.firstWhere((q) => q.id == 'a');
    expect(store.canBlock(a, 'a'), isFalse);
    expect(store.canBlock(a, 'b'), isFalse); // b зависит от a
    expect(store.canBlock(a, 'c'), isFalse); // c зависит от a через b
    final c = store.quests.firstWhere((q) => q.id == 'c');
    expect(store.canBlock(c, 'a'), isTrue);
  });

  testWidgets('галочка заблокированного квеста спрашивает подтверждение', (
    tester,
  ) async {
    final store = QuestsStore();
    store.addFolder('Docs');
    final folder = store.folders.single;
    store.addQuest(_q('a').copyWith(folderId: folder.id));
    store.addQuest(_q('b', blockedBy: ['a']).copyWith(folderId: folder.id));
    await tester.pumpWidget(
      localizedApp(QuestFolderPage(store: store, folder: folder)),
    );
    expect(find.byKey(const Key('quest_blocked_b')), findsOneWidget);
    expect(find.byKey(const Key('quest_blocked_a')), findsNothing);

    // Вторая галочка — у «b».
    await tester.tap(find.byType(Checkbox).last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quest_blocked_dialog')), findsOneWidget);
    await tester.tap(find.byKey(const Key('quest_blocked_no')));
    await tester.pumpAndSettle();
    expect(store.quests.firstWhere((q) => q.id == 'b').isCompleted, isFalse);

    await tester.tap(find.byType(Checkbox).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quest_blocked_yes')));
    await tester.pumpAndSettle();
    expect(store.quests.firstWhere((q) => q.id == 'b').isCompleted, isTrue);
  });
}
