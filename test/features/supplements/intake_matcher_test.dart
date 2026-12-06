// test/features/supplements/intake_matcher_test.dart
//
// Приёмы БАДов в тексте записей: окончания («магния»), другие названия
// («л-теанин»), доза после и перед названием, единицы, время не доза,
// доза по умолчанию, длинное совпадение важнее короткого, одно вещество
// в записи — один приём, без справочника — ничего.

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/supplements/data/intake_matcher.dart';
import 'package:flutter_test_logger/features/supplements/models/supplement.dart';
import 'package:flutter_test_logger/features/supplements/ui/take_supplements_sheet.dart';

final _magnesium = Supplement(
  id: 'mg',
  categoryId: 'min',
  name: 'Магний',
  dose: 400,
  unit: 'мг',
);
final _magnesiumB6 = Supplement(
  id: 'mgb6',
  categoryId: 'min',
  name: 'Магний B6',
  unit: 'таб',
);
final _theanine = Supplement(
  id: 'th',
  categoryId: 'amino',
  name: 'L-теанин',
  aliases: ['теанин'],
  dose: 200,
  unit: 'мг',
);
final _glycine = Supplement(
  id: 'gly',
  categoryId: 'amino',
  name: 'Глицин',
  dose: 1,
  unit: 'шт',
);
final _d3 = Supplement(
  id: 'd3',
  categoryId: 'vit',
  name: 'Витамин D3',
  unit: 'МЕ',
);

Note _note(String text, [int hour = 9]) =>
    Note(text: text, createdAt: DateTime(2026, 12, 6, hour));

String _show(Intake i) =>
    '${i.supplement.name} ${i.amount == null ? '?' : formatDose(i.amount!)} '
    '${i.unit}${i.fromDefault ? ' (по умолч.)' : ''}';

void main() {
  final matcher = IntakeMatcher([
    _magnesium,
    _magnesiumB6,
    _theanine,
    _glycine,
    _d3,
  ]);

  List<String> find(String text) =>
      matcher.find(_note(text)).map(_show).toList();

  test('doses after the name, endings and other names', () {
    expect(find('Выпил магний 400 мг, глицин 2 и л-теанин 100мг'), [
      'Магний 400 мг',
      'Глицин 2 шт',
      'L-теанин 100 мг',
    ]);
    expect(find('принял магния 0,5 г'), ['Магний 0.5 г']);
    expect(find('Теанин: 50 mg'), ['L-теанин 50 мг']);
    expect(find('L теанин (200 мг)'), ['L-теанин 200 мг']);
    expect(find('витамина d3 2000 ме'), ['Витамин D3 2000 МЕ']);
  });

  test('a dose before the name needs a unit', () {
    expect(find('2 капсулы глицина'), ['Глицин 2 капс']);
    expect(find('выпил 400 мг магния'), ['Магний 400 мг']);
    expect(find('в 8 магний'), ['Магний 400 мг (по умолч.)']);
  });

  test('no dose — the default; time is not a dose', () {
    expect(find('Глицин перед сном'), ['Глицин 1 шт (по умолч.)']);
    expect(find('магний 22:30'), ['Магний 400 мг (по умолч.)']);
    expect(find('Магний B6'), ['Магний B6 ? таб (по умолч.)']);
  });

  test('the longer match wins and one substance counts once', () {
    expect(find('магний b6 1 таб'), ['Магний B6 1 таб']);
    expect(find('магний утром, магний вечером 200 мг'), [
      'Магний 400 мг (по умолч.)',
    ]);
  });

  test('unrelated words do not count', () {
    expect(find('Купил глицерин и магнитики'), isEmpty);
    expect(find('Ничего не принимал'), isEmpty);
    expect(IntakeMatcher(const []).find(_note('магний 400 мг')), isEmpty);
  });

  test('intakes by substance, newest first', () {
    final notes = [
      _note('магний 200 мг', 8),
      _note('глицин', 9),
      _note('Магний 300 мг', 22),
    ];
    final by = matcher.bySupplement(notes);
    expect(by.keys.toSet(), {'mg', 'gly'});
    expect(by['mg']!.map((i) => i.amount), [300, 200]);
    expect(by['mg']!.first.at, DateTime(2026, 12, 6, 22));
  });

  test('a mention marked as not an intake is found but not counted', () {
    final kept = Note(
      id: 'n1',
      text: 'кончился магний',
      createdAt: DateTime(2026, 12, 6, 9),
    );
    final old = Note(text: 'магний', createdAt: DateTime(2026, 12, 5, 9));
    final marked = Supplement(
      id: 'mg',
      categoryId: 'min',
      name: 'Магний',
      notIntakes: ['n1', intakeNoteKey(old)],
    );
    final all = IntakeMatcher([marked]).bySupplement([
      kept,
      old,
      _note('магний 100 мг'),
    ])['mg']!;
    expect(all, hasLength(3));
    expect(all.where((i) => i.notIntake), hasLength(2));
    expect(countedIntakes(all).single.amount, 100);
    expect(intakeNoteKey(old), startsWith('at:'));
  });

  test('the take sheet text is recognised back', () {
    final text = intakeText([
      (_magnesium, '400'),
      (_theanine, '200'),
      (_glycine, ''),
    ]);
    expect(text, 'Магний 400 мг, L-теанин 200 мг, Глицин');
    expect(find(text), [
      'Магний 400 мг',
      'L-теанин 200 мг',
      'Глицин 1 шт (по умолч.)',
    ]);
  });
}
