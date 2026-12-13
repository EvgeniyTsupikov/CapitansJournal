// test/features/supplements/supplements_test.dart
//
// Справочник БАДов: хранится в базе и переживает перезапуск; удаление
// категории убирает её вещества; попадает в резервную копию и
// восстанавливается из неё (только недостающее). Архив → «БАДы»: пустой
// справочник с подсказкой, добавить категорию и вещество, число приёмов
// и последний приём из записей, правка (долгое нажатие) и удаление; окно
// вещества, даты приёмов и сама запись; «не приём»; порядок категорий. «Принял БАД»: выбрать
// вещества и дозу — текст в поле ввода.

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/app/app.dart';
import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/export/data/backup_data.dart';
import 'package:flutter_test_logger/features/export/data/backup_restore.dart';
import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/supplements/data/supplements_store.dart';
import 'package:flutter_test_logger/features/supplements/models/supplement.dart';
import 'package:flutter_test_logger/features/supplements/ui/supplements_view.dart';
import 'package:flutter_test_logger/features/supplements/ui/take_supplements_sheet.dart';
import 'package:flutter_test_logger/features/trash/data/trash_store.dart';

import '../../helpers/in_memory_notes.dart';
import '../../helpers/localized_app.dart';

/// Хранилище в SharedPreferences (без базы) — для экранов.
SupplementsStore _prefsStore() => SupplementsStore(
  categoryStorage: const JsonListStore(
    key: 'test_supplement_categories',
    fromJson: SupplementCategory.fromJson,
    toJson: _categoryJson,
  ),
  supplementStorage: const JsonListStore(
    key: 'test_supplements',
    fromJson: Supplement.fromJson,
    toJson: _supplementJson,
  ),
);

Map<String, dynamic> _categoryJson(SupplementCategory c) => c.toJson();
Map<String, dynamic> _supplementJson(Supplement s) => s.toJson();

void main() {
  group('in the database', () {
    useInMemoryNotes();

    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('catalog survives a restart; deleting a category removes its '
        'substances', () async {
      final store = SupplementsStore();
      await store.load();
      expect(store.categories, isEmpty);
      final minerals = await store.addCategory(' Минералы ');
      final amino = await store.addCategory('Аминокислоты');
      await store.addSupplement(
        categoryId: minerals.id,
        name: 'Магний',
        dose: 400,
        unit: 'мг',
      );
      await store.addSupplement(
        categoryId: amino.id,
        name: 'L-теанин',
        aliases: ['теанин'],
      );

      final again = SupplementsStore();
      await again.load();
      expect(again.categories.map((c) => c.name), ['Минералы', 'Аминокислоты']);
      final mg = again.supplements.firstWhere((s) => s.name == 'Магний');
      expect(mg.dose, 400);
      expect(mg.unit, 'мг');
      expect(
        again.supplements.firstWhere((s) => s.name == 'L-теанин').aliases,
        ['теанин'],
      );

      await again.deleteCategory(
        again.categories.firstWhere((c) => c.name == 'Аминокислоты'),
      );
      final third = SupplementsStore();
      await third.load();
      expect(third.categories.map((c) => c.name), ['Минералы']);
      expect(third.supplements.map((s) => s.name), ['Магний']);
    });

    testWidgets('home: no catalog — no take button', (tester) async {
      SharedPreferences.setMockInitialValues({'welcome_shown': true});
      await tester.pumpWidget(
        const MyApp(initialDark: false, initialLocale: Locale('ru')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('take_supplements')), findsNothing);
    });

    testWidgets('home: the take button fills the input', (tester) async {
      // Справочник из старого JSON — база перенесёт его при первом чтении.
      SharedPreferences.setMockInitialValues({
        'welcome_shown': true,
        'supplement_categories_json': jsonEncode([
          {'id': 'min', 'name': 'Минералы'},
        ]),
        'supplements_json': jsonEncode([
          Supplement(
            id: 'mg',
            categoryId: 'min',
            name: 'Магний',
            dose: 400,
            unit: 'мг',
          ).toJson(),
        ]),
      });
      await tester.pumpWidget(
        const MyApp(initialDark: false, initialLocale: Locale('ru')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Утро');
      await tester.tap(find.byKey(const Key('take_supplements')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('take_Магний')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('take_insert')));
      await tester.pumpAndSettle();
      final input = tester.widget<TextField>(find.byType(TextField).first);
      expect(input.controller!.text, 'Утро\nМагний 400 мг');
      // Повторы показа клавиатуры после вставки.
      await tester.pump(const Duration(seconds: 2));
    });

    test('catalog goes into the backup and is restored once', () async {
      final store = SupplementsStore();
      await store.load();
      final minerals = await store.addCategory('Минералы');
      await store.addSupplement(categoryId: minerals.id, name: 'Магний');
      final backup = await collectBackup(const []);
      expect(backup.keys, containsAll(['supplements_json']));

      // Новый телефон: справочник пуст.
      await store.deleteCategory(minerals);
      final notes = NotesController(
        history: ActionLogStore(),
        trash: TrashStore(),
      );
      await notes.load();
      final contents = BackupContents(data: backup);
      final plan = await RestorePlan.build(contents, currentNotes: notes.notes);
      expect(plan.toAdd[RestoreSection.supplementCategories], 1);
      expect(plan.toAdd[RestoreSection.supplements], 1);
      await plan.apply(notes: notes, settings: false);

      final restored = SupplementsStore();
      await restored.load();
      expect(restored.categories.map((c) => c.name), ['Минералы']);
      expect(restored.supplements.map((s) => s.name), ['Магний']);

      final again = await RestorePlan.build(
        contents,
        currentNotes: notes.notes,
      );
      expect(again.toAdd[RestoreSection.supplements], 0);
    });
  });

  group('screens', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    testWidgets('archive: add a category and a substance, see intakes', (
      tester,
    ) async {
      final store = _prefsStore();
      await store.load();
      final notes = [
        Note(text: 'магний 300 мг', createdAt: DateTime(2026, 12, 1, 8)),
        Note(text: 'Магния 200 мг', createdAt: DateTime(2026, 12, 5, 22)),
        Note(text: 'Глицин', createdAt: DateTime(2026, 12, 5, 23)),
      ];
      await tester.pumpWidget(
        localizedApp(
          Scaffold(
            body: SupplementsView(store: store, notes: notes),
          ),
          locale: const Locale('ru'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Справочник БАДов пуст'), findsOneWidget);

      await tester.tap(find.byKey(const Key('supplement_add_category')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('supplement_category_name')),
        'Минералы',
      );
      await tester.tap(find.byKey(const Key('supplement_category_save')));
      await tester.pumpAndSettle();
      expect(find.text('Минералы'), findsOneWidget);

      await tester.tap(find.byKey(const Key('supplement_add_Минералы')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('supplement_name')),
        'Магний',
      );
      await tester.enterText(find.byKey(const Key('supplement_dose')), '400');
      await tester.tap(find.text('мг').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('supplement_save')));
      await tester.pumpAndSettle();

      expect(store.supplements.single.dose, 400);
      expect(store.supplements.single.unit, 'мг');
      expect(
        find.text('400 мг · 2 приёма · последний 2026-12-05'),
        findsOneWidget,
      );

      // Неверная доза — подсказка, окно не закрывается.
      await tester.longPress(find.byKey(const Key('supplement_Магний')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('supplement_dose')), 'много');
      await tester.tap(find.byKey(const Key('supplement_save')));
      await tester.pumpAndSettle();
      expect(find.text('Число, например 400 или 1,5'), findsOneWidget);
      // Другое название: «глицин» теперь тоже магний (для проверки).
      await tester.enterText(find.byKey(const Key('supplement_dose')), '1,5');
      await tester.enterText(
        find.byKey(const Key('supplement_aliases')),
        'глицин',
      );
      await tester.tap(find.byKey(const Key('supplement_save')));
      await tester.pumpAndSettle();
      expect(store.supplements.single.dose, 1.5);
      expect(find.textContaining('3 приёма'), findsOneWidget);

      // Удалить вещество: окно вещества → «Настройки».
      await tester.tap(find.byKey(const Key('supplement_Магний')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('supplement_settings')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('supplement_delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('supplement_confirm_delete')));
      await tester.pumpAndSettle();
      expect(store.supplements, isEmpty);
      expect(find.byKey(const Key('supplement_Магний')), findsNothing);
    });

    testWidgets('tap: details, intake dates and the note itself', (
      tester,
    ) async {
      final store = _prefsStore();
      await store.load();
      final c = await store.addCategory('Минералы');
      await store.addSupplement(
        categoryId: c.id,
        name: 'Магний',
        aliases: ['mg'],
        dose: 400,
        unit: 'мг',
      );
      final notes = [
        Note(text: 'магний 300 мг', createdAt: DateTime(2026, 12, 1, 8, 15)),
        Note(
          text: 'Вечер.\nМагний перед сном',
          createdAt: DateTime(2026, 12, 5, 22, 30),
        ),
      ];
      await tester.pumpWidget(
        localizedApp(
          Scaffold(
            body: SupplementsView(store: store, notes: notes),
          ),
          locale: const Locale('ru'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('supplement_Магний')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('supplement_details')), findsOneWidget);
      expect(find.text('Категория: Минералы'), findsOneWidget);
      expect(find.text('Другие названия: mg'), findsOneWidget);
      expect(find.text('Доза по умолчанию: 400 мг'), findsOneWidget);
      expect(find.text('Первый приём: 2026-12-01 08:15'), findsOneWidget);
      expect(find.text('Последний приём: 2026-12-05 22:30'), findsOneWidget);
      expect(find.text('Всего: 700 мг'), findsOneWidget);
      // Окно — не правка.
      expect(find.byKey(const Key('supplement_name')), findsNothing);

      await tester.tap(find.byKey(const Key('supplement_intakes')));
      await tester.pumpAndSettle();
      expect(find.text('2026-12-05 22:30'), findsOneWidget);
      expect(find.text('400 мг · доза по умолчанию'), findsOneWidget);
      expect(find.text('2026-12-01 08:15'), findsOneWidget);
      expect(find.text('300 мг'), findsOneWidget);

      await tester.tap(find.byKey(const Key('intake_0')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SelectableText>(find.byKey(const Key('note_view_text')))
            .textSpan!
            .toPlainText(),
        'Вечер.\nМагний перед сном',
      );
      // Без действий с записью — без меню.
      expect(find.byKey(const Key('note_view_actions')), findsNothing);

      // «Кончился магний» — не приём: серым, не считается.
      Navigator.of(
        tester.element(find.byKey(const Key('note_view_text'))),
      ).pop();
      await tester.pumpAndSettle();
      await tester.longPress(find.byKey(const Key('intake_0')));
      await tester.pumpAndSettle();
      expect(find.text('Это не приём'), findsOneWidget);
      await tester.tap(find.byKey(const Key('intake_toggle')));
      await tester.pumpAndSettle();
      expect(find.text('не приём'), findsOneWidget);
      expect(find.text('Магний · 1 приём'), findsOneWidget);
      expect(store.supplements.single.notIntakes, hasLength(1));
      Navigator.of(tester.element(find.byKey(const Key('intake_0')))).pop();
      await tester.pumpAndSettle();
      expect(find.text('Всего: 300 мг'), findsOneWidget);
      expect(find.text('Последний приём: 2026-12-01 08:15'), findsOneWidget);
      await tester.tap(find.text('Закрыть'));
      await tester.pumpAndSettle();
      expect(
        find.text('400 мг · 1 приём · последний 2026-12-01'),
        findsOneWidget,
      );

      // Правка вещества отметку не теряет; вернуть приём.
      await tester.longPress(find.byKey(const Key('supplement_Магний')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('supplement_save')));
      await tester.pumpAndSettle();
      expect(store.supplements.single.notIntakes, hasLength(1));
      await tester.tap(find.byKey(const Key('supplement_Магний')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('supplement_intakes')));
      await tester.pumpAndSettle();
      await tester.longPress(find.byKey(const Key('intake_0')));
      await tester.pumpAndSettle();
      expect(find.text('Это приём'), findsOneWidget);
      await tester.tap(find.byKey(const Key('intake_toggle')));
      await tester.pumpAndSettle();
      expect(find.text('Магний · 2 приёма'), findsOneWidget);
    });

    testWidgets('category order: menu → move with arrows → saved', (
      tester,
    ) async {
      final store = _prefsStore();
      await store.load();
      for (final name in ['Алкоголь', 'Бады', 'Грибы']) {
        await store.addCategory(name);
      }
      await tester.pumpWidget(
        localizedApp(
          Scaffold(
            body: SupplementsView(store: store, notes: const []),
          ),
          locale: const Locale('ru'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('supplement_category_menu_Грибы')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('supplement_category_reorder')));
      await tester.pumpAndSettle();
      // Первая — вверх нельзя.
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('category_up_Алкоголь')))
            .onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const Key('category_up_Грибы')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('category_up_Грибы')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('category_order_save')));
      await tester.pumpAndSettle();
      expect(store.categories.map((c) => c.name), [
        'Грибы',
        'Алкоголь',
        'Бады',
      ]);
      expect(
        tester.getTopLeft(find.text('Грибы')).dy,
        lessThan(tester.getTopLeft(find.text('Алкоголь')).dy),
      );

      final again = _prefsStore();
      await again.load();
      expect(again.categories.map((c) => c.name), [
        'Грибы',
        'Алкоголь',
        'Бады',
      ]);
    });

    testWidgets('take sheet builds the note text', (tester) async {
      final store = _prefsStore();
      await store.load();
      final c = await store.addCategory('Минералы');
      await store.addSupplement(
        categoryId: c.id,
        name: 'Магний',
        dose: 400,
        unit: 'мг',
      );
      await store.addSupplement(
        categoryId: c.id,
        name: 'Цинк',
        dose: 15,
        unit: 'мг',
      );
      String? result;
      await tester.pumpWidget(
        localizedApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  result = await showTakeSupplementsSheet(context, store),
              child: const Text('open'),
            ),
          ),
          locale: const Locale('ru'),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final insert = find.byKey(const Key('take_insert'));
      expect(tester.widget<FilledButton>(insert).onPressed, isNull);

      await tester.tap(find.byKey(const Key('take_Магний')));
      await tester.enterText(find.byKey(const Key('take_dose_Цинк')), '25');
      await tester.pump();
      await tester.tap(insert);
      await tester.pumpAndSettle();
      expect(result, 'Магний 400 мг, Цинк 25 мг');
    });
  });
}
