// test/features/supplements/slang_test.dart
//
// Словарь сленга: «зарядил н, м, х» — приёмы трёх веществ; короткое
// сокращение без дозы с единицей и без слова приёма не считается; свой сленг вещества — везде;
// свои слова приёма; словарь сохраняется, удаление вещества убирает
// его сленг; экран словаря с проверкой фразы.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/supplements/data/intake_matcher.dart';
import 'package:flutter_test_logger/features/supplements/data/supplements_store.dart';
import 'package:flutter_test_logger/features/supplements/models/slang_entry.dart';
import 'package:flutter_test_logger/features/supplements/models/supplement.dart';
import 'package:flutter_test_logger/features/supplements/ui/slang_page.dart';

import '../../helpers/localized_app.dart';

final _mg = Supplement(
  id: 'mg',
  categoryId: 'c',
  name: 'Магний',
  dose: 400,
  unit: 'мг',
);
final _nac = Supplement(id: 'nac', categoryId: 'c', name: 'NAC');
final _zn = Supplement(id: 'zn', categoryId: 'c', name: 'Цинк');

SlangEntry _short(String phrase, String id) => SlangEntry(
  id: 's_$phrase',
  phrase: phrase,
  kind: SlangKind.supplement,
  supplementId: id,
);

final _slang = [
  _short('м', 'mg'),
  _short('н', 'nac'),
  _short('х', 'zn'),
  _short('магнюха', 'mg'),
  const SlangEntry(id: 'w', phrase: 'вкинул', kind: SlangKind.intake),
];

List<String> _found(String text, {List<SlangEntry>? slang}) => [
  for (final i in IntakeMatcher(
    [_mg, _nac, _zn],
    slang: slang ?? _slang,
  ).find(Note(text: text, createdAt: DateTime(2026, 12, 13))))
    i.supplement.name,
];

SupplementsStore _store() => SupplementsStore(
  categoryStorage: JsonListStore<SupplementCategory>(
    key: 'test_sc',
    fromJson: SupplementCategory.fromJson,
    toJson: (c) => c.toJson(),
  ),
  supplementStorage: JsonListStore<Supplement>(
    key: 'test_s',
    fromJson: Supplement.fromJson,
    toJson: (s) => s.toJson(),
  ),
  slangStorage: JsonListStore<SlangEntry>(
    key: 'test_slang',
    fromJson: SlangEntry.fromJson,
    toJson: (e) => e.toJson(),
  ),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('«зарядил н, м, х» — три приёма, доза по умолчанию', () {
    expect(_found('Зарядил н,м,х'), ['NAC', 'Магний', 'Цинк']);
    expect(_found('зарядила н, м, х перед сном'), ['NAC', 'Магний', 'Цинк']);
    final intake = IntakeMatcher(
      [_mg],
      slang: _slang,
    ).find(Note(text: 'зарядил м', createdAt: DateTime(2026))).single;
    expect(intake.amount, 400);
    expect(intake.fromDefault, isTrue);
  });

  test('короткое без слова приёма — не приём; фраза — до точки', () {
    expect(_found('в 5 м от дома'), isEmpty);
    expect(_found('Зарядил кофе. Прошёл 5 м'), isEmpty);
    expect(_found('выпил 1.5 л воды и м'), ['Магний']);
    // Доза с единицей рядом — тоже приём; число без единицы — нет.
    expect(_found('м 400 мг'), ['Магний']);
    expect(_found('2 капс н, х 15 мг'), ['NAC', 'Цинк']);
    expect(_found('м 5'), isEmpty);
    // Свои слова приёма.
    expect(_found('вкинул х'), ['Цинк']);
    expect(_found('вкинул х', slang: [_short('х', 'zn')]), isEmpty);
  });

  test('длинный сленг вещества — без слова приёма, с окончаниями', () {
    expect(_found('кончилась магнюха'), ['Магний']);
    expect(_found('нет магнюхи'), ['Магний']);
  });

  test('словарь сохраняется; удаление вещества убирает его сленг', () async {
    final store = _store();
    await store.load();
    final c = await store.addCategory('Минералы');
    final mg = await store.addSupplement(categoryId: c.id, name: 'Магний');
    await store.addSlang(
      phrase: ' м ',
      kind: SlangKind.supplement,
      supplementId: mg.id,
    );
    await store.addSlang(phrase: 'зарядил', kind: SlangKind.intake);
    await store.addSlang(phrase: '  ', kind: SlangKind.intake);

    final reloaded = _store();
    await reloaded.load();
    expect(reloaded.slang.map((e) => e.phrase), ['м', 'зарядил']);
    expect(reloaded.slang.first.supplementId, mg.id);

    await reloaded.deleteSupplement(reloaded.byId(mg.id)!);
    expect(reloaded.slang.map((e) => e.phrase), ['зарядил']);
  });

  testWidgets('экран словаря: добавить сокращение, проверить фразу', (
    tester,
  ) async {
    final store = _store();
    await tester.runAsync(() async {
      await store.load();
      final c = await store.addCategory('Minerals');
      await store.addSupplement(
        categoryId: c.id,
        name: 'Magnesium',
        dose: 400,
        unit: 'mg',
      );
    });
    await tester.pumpWidget(localizedApp(SlangPage(store: store)));
    await tester.pumpAndSettle();
    expect(find.text('None yet. Tap “+”: “m” → Magnesium.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('slang_probe')), 'took m');
    await tester.pump();
    expect(find.text('Nothing found'), findsOneWidget);

    await tester.tap(find.byKey(const Key('slang_add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('slang_phrase')), 'm');
    await tester.pump();
    expect(find.textContaining('Short: counts only next to a dose'), findsOneWidget);
    await tester.tap(find.byKey(const Key('slang_save')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('slang_m')), findsOneWidget);
    expect(find.text('→ Magnesium · only with a dose or an intake word'), findsOneWidget);
    expect(find.text('Found: Magnesium 400 mg'), findsOneWidget);

    // Слово приёма.
    await tester.tap(find.byKey(const Key('slang_add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('slang_kind_intake')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('slang_phrase')), 'popped');
    await tester.pump();
    await tester.tap(find.byKey(const Key('slang_save')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('slang_probe')), 'popped m');
    await tester.pump();
    expect(find.text('Found: Magnesium 400 mg'), findsOneWidget);

    // Удаление.
    await tester.tap(find.byKey(const Key('slang_delete_m')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nothing found'), findsOneWidget);
  });
}
