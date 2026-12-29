import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/models/quest_checklist_item.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  subtaskDueTests();

  test('сдвиг срока: день, неделя, месяц (конец месяца)', () {
    final d = DateTime(2026, 1, 31);
    expect(nextQuestDue(d, QuestRepeat.daily), DateTime(2026, 2, 1));
    expect(nextQuestDue(d, QuestRepeat.weekly), DateTime(2026, 2, 7));
    expect(nextQuestDue(d, QuestRepeat.monthly), DateTime(2026, 2, 28));
    expect(
      nextQuestDue(DateTime(2026, 12, 15), QuestRepeat.monthly),
      DateTime(2027, 1, 15),
    );
  });

  test('повтор переживает JSON; без повтора поля нет', () {
    final q = Quest(
      id: 'a',
      title: 'a',
      folderId: '',
      repeat: QuestRepeat.weekly,
      createdAt: DateTime(2026, 1, 1),
    );
    expect(Quest.fromJson(q.toJson()).repeat, QuestRepeat.weekly);
    expect(
      q.copyWith(repeat: QuestRepeat.none).toJson().containsKey('repeat'),
      isFalse,
    );
  });

  test('выполнили повторяющийся — появляется следующий', () async {
    final store = QuestsStore();
    await store.load();
    final due = DateTime.now().add(const Duration(days: 2));
    store.addQuest(
      Quest(
        id: 'r',
        title: 'Полить цветы',
        folderId: '',
        tags: const ['дом'],
        repeat: QuestRepeat.weekly,
        dueDate: due,
        checklist: [
          QuestChecklistItem(id: 'c', text: 'Шаг', isCompleted: true),
        ],
        createdAt: DateTime(2026, 1, 1),
      ),
    );
    final original = store.quests.firstWhere((q) => q.id == 'r');
    store.updateQuest(original.copyWith(isCompleted: true));

    expect(store.quests, hasLength(2));
    final next = store.quests.firstWhere((q) => q.id != 'r');
    expect(next.title, 'Полить цветы');
    expect(next.isCompleted, isFalse);
    expect(next.tags, ['дом']);
    expect(next.repeat, QuestRepeat.weekly);
    expect(next.dueDate, nextQuestDue(questDay(due), QuestRepeat.weekly));
    expect(next.checklist.single.isCompleted, isFalse);
    expect(next.checklist.single.id, isNot('c'));

    // Повторная правка выполненного новых экземпляров не плодит.
    store.updateQuest(store.quests.firstWhere((q) => q.id == 'r'));
    expect(store.quests, hasLength(2));
  });

  test('просроченный повторяющийся: следующий срок — в будущем', () async {
    final store = QuestsStore();
    await store.load();
    store.addQuest(
      Quest(
        id: 'old',
        title: 'Старый',
        folderId: '',
        repeat: QuestRepeat.daily,
        dueDate: DateTime.now().subtract(const Duration(days: 10)),
        createdAt: DateTime(2026, 1, 1),
      ),
    );
    store.updateQuest(
      store.quests.firstWhere((q) => q.id == 'old').copyWith(isCompleted: true),
    );
    final next = store.quests.firstWhere((q) => q.id != 'old');
    expect(next.dueDate!.isAfter(questDay(DateTime.now())), isTrue);
  });
}

// Сроки подзадач (часть «Квесты 2.0»).
void subtaskDueTests() {
  test('срок подзадачи: JSON и просрочка', () {
    final item = QuestChecklistItem(
      id: 'c',
      text: 'Шаг',
      dueDate: DateTime(2026, 12, 1, 15),
    );
    expect(item.dueDate, DateTime(2026, 12, 1));
    expect(QuestChecklistItem.fromJson(item.toJson()).dueDate, item.dueDate);
    expect(item.isOverdue(DateTime(2026, 12, 2)), isTrue);
    expect(item.isOverdue(DateTime(2026, 12, 1)), isFalse);
    expect(item.copyWith(isCompleted: true).isOverdue(DateTime(2027)), isFalse);
    expect(
      item.copyWith(dueDate: () => null).toJson().containsKey('dueDate'),
      isFalse,
    );
  });
}
