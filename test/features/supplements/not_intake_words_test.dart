// Слова «не приём»: «кончился магний», «купил магний».

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/supplements/data/intake_matcher.dart';
import 'package:flutter_test_logger/features/supplements/models/slang_entry.dart';
import 'package:flutter_test_logger/features/supplements/models/supplement.dart';

void main() {
  final magnesium = Supplement(
    id: 'mg',
    categoryId: 'min',
    name: 'Магний',
    dose: 400,
    unit: 'мг',
  );
  List<String> found(String text, {List<SlangEntry> slang = const []}) =>
      IntakeMatcher([magnesium], slang: slang)
          .find(Note(text: text, createdAt: DateTime(2026)))
          .map((i) => i.supplement.name)
          .toList();

  test('обычное упоминание — приём', () {
    expect(found('Магний вечером'), ['Магний']);
  });
  test('встроенные «кончился», «купил» — не приём', () {
    expect(found('Магний кончился'), isEmpty);
    expect(found('Купил магний'), isEmpty);
  });
  test('слово из другой фразы не мешает', () {
    expect(found('Купил хлеб. Выпил магний'), ['Магний']);
  });
  test('своё слово «не приём» из словаря', () {
    final slang = [
      const SlangEntry(id: '1', phrase: 'нету', kind: SlangKind.notIntake),
    ];
    expect(found('Магния нету', slang: slang), isEmpty);
    expect(found('Магний нету'), ['Магний']);
  });
}
