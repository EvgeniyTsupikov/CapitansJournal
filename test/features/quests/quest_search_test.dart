// Поиск по квестам: название, заметки, теги, код.

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_search_page.dart';

Quest q(
  String title, {
  String notes = '',
  List<String> tags = const [],
  int? n,
}) => Quest(
  id: title,
  title: title,
  notes: notes,
  tags: tags,
  number: n,
  folderId: '',
  createdAt: DateTime(2026),
);

void main() {
  final quests = [
    q('Купить молоко', notes: 'в магазине у дома', tags: ['дом'], n: 12),
    q('Сдать отчёт', tags: ['работа'], n: 7),
  ];
  List<String> find(String s) =>
      searchQuests(quests, s).map((e) => e.title).toList();

  test('по названию без учёта регистра', () {
    expect(find('МОЛОКО'), ['Купить молоко']);
  });
  test('по заметкам и тегам', () {
    expect(find('магазин'), ['Купить молоко']);
    expect(find('работа'), ['Сдать отчёт']);
  });
  test('по коду: Q-12 и просто 12', () {
    expect(find('Q-12'), ['Купить молоко']);
    expect(find('12'), ['Купить молоко']);
  });
  test('несколько слов — все должны найтись; пустой запрос — ничего', () {
    expect(find('купить дом'), ['Купить молоко']);
    expect(find('купить работа'), isEmpty);
    expect(find('  '), isEmpty);
  });
}
