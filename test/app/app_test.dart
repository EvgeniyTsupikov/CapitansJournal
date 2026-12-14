// Smoke test: the app starts and opens the notes screen.

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/app/app.dart';
import 'package:flutter_test_logger/features/archive/ui/archive_page.dart';
import 'package:flutter_test_logger/features/calendar/ui/calendar_month_grid.dart';
import 'package:flutter_test_logger/features/home_widget/data/home_widget_launch.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/app/home_page.dart';
import 'package:flutter_test_logger/features/notes/ui/notes_tab.dart';
import 'package:flutter_test_logger/features/trash/data/trash_store.dart';
import 'package:flutter_test_logger/features/trash/models/deleted_note.dart';
import 'package:flutter_test_logger/features/notes/ui/note_input.dart';

import 'package:flutter_test_logger/features/settings/data/tab_settings.dart';

import '../helpers/in_memory_notes.dart';

void main() {
  useInMemoryNotes();

  testWidgets('app starts on the notes screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'welcome_shown': true});
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('a new note is saved to the database and survives a restart', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'welcome_shown': true});
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Запись в базе');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    expect(find.text('Запись в базе'), findsOneWidget);

    // Restart: the screen is rebuilt and the note is read back from SQLite.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Запись в базе'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('notes_json'), isNull);
  });

  testWidgets('notes deleted more than 30 days ago leave the trash on start', (
    WidgetTester tester,
  ) async {
    DeletedNote deleted(String text, int daysAgo) => DeletedNote(
          note: Note(text: text, createdAt: DateTime(2026, 1, 1)),
          deletedAt: DateTime.now().subtract(Duration(days: daysAgo)),
        );
    SharedPreferences.setMockInitialValues({
      'welcome_shown': true,
      'deleted_notes_json': jsonEncode([
        deleted('Старая', 31).toJson(),
        deleted('Свежая', 2).toJson(),
      ]),
    });
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();

    // Корзина перенесена в базу и очищена там.
    final trash = TrashStore();
    await tester.runAsync(trash.load);
    expect(trash.items.map((d) => d.note.text), ['Свежая']);
    // Старый JSON не трогается — остаётся копией на момент переноса.
    final prefs = await SharedPreferences.getInstance();
    final json = jsonDecode(prefs.getString('deleted_notes_json')!) as List;
    expect(json, hasLength(2));
  });

  testWidgets('welcome dialog is shown on first launch only', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Привет!'), findsOneWidget);
    expect(
      find.text(
        'Приложение с открытым исходным кодом для ведения дневника и заметок.',
      ),
      findsOneWidget,
    );
    // Theme switch in the welcome dialog changes the app theme right away.
    expect(
      find.text('Язык и тему можно выбрать сейчас или позже в настройках.'),
      findsOneWidget,
    );
    BuildContext appContext() => tester.element(find.byType(HomePage));
    expect(Theme.of(appContext()).brightness, Brightness.light);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(Theme.of(appContext()).brightness, Brightness.dark);
    // Версию в заголовке можно выключить прямо в приветствии.
    await tester.tap(find.byKey(const Key('welcome_show_version')));
    await tester.pumpAndSettle();
    expect(
      (await SharedPreferences.getInstance()).getBool('show_version_in_title'),
      isFalse,
    );
    expect(find.byType(AlertDialog), findsOneWidget);
    final prefsAfterToggle = await SharedPreferences.getInstance();
    expect(prefsAfterToggle.getBool('isDarkTheme'), isTrue);

    await tester.tap(find.text('ОК'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('welcome_shown'), isTrue);

    // Second launch: no dialog.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Привет!'), findsNothing);
  });

  testWidgets('language can be changed in the welcome dialog', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Привет!'), findsOneWidget);

    await tester.tap(find.byKey(const Key('welcome_language')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();

    // The dialog stays open and is re-localized right away.
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Hi!'), findsOneWidget);
    expect(find.text('Привет!'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('languageCode'), 'en');

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('keyboard opens on launch when the setting is on', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'welcome_shown': true,
      'keyboard_on_launch': true,
    });
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();

    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.byType(NoteInput),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.focusNode.hasFocus, isTrue);

    // Keyboard is requested again after launch (Android ignores the first
    // request until the window has focus).
    tester.testTextInput.log.clear();
    await tester.pump(const Duration(seconds: 2));
    expect(
      tester.testTextInput.log.where((c) => c.method == 'TextInput.show'),
      isNotEmpty,
    );
  });

  testWidgets(
      'keyboard does not come back after the menu or settings are closed', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'welcome_shown': true,
      'keyboard_on_launch': true,
    });
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();
    FocusNode inputFocus() => tester
        .widget<EditableText>(find.descendant(
          of: find.byType(NoteInput),
          matching: find.byType(EditableText),
        ))
        .focusNode;
    expect(inputFocus().hasFocus, isTrue);

    // "⋯" menu opened and closed without choosing anything.
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 500));
    await tester.pumpAndSettle();
    expect(inputFocus().hasFocus, isFalse);

    // Settings opened and closed.
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    expect(find.byType(NoteInput), findsNothing);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    expect(inputFocus().hasFocus, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);

    // Coming back to the app from the background opens it again.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(inputFocus().hasFocus, isTrue);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('keyboard closes and stays closed on other tabs', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'welcome_shown': true,
      'keyboard_on_launch': true,
    });
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    // Сразу после запуска — повторы «показать клавиатуру» ещё впереди.
    await tester.pump();
    await tester.pump();
    final focus = tester
        .widget<EditableText>(find.descendant(
          of: find.byType(NoteInput),
          matching: find.byType(EditableText),
        ))
        .focusNode;
    expect(focus.hasFocus, isTrue);

    await tester.tap(find.text('Календарь'));
    await tester.pumpAndSettle();
    expect(focus.hasFocus, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);

    // Запланированные повторы после запуска клавиатуру не возвращают.
    tester.testTextInput.log.clear();
    await tester.pump(const Duration(seconds: 2));
    expect(
      tester.testTextInput.log.where((c) => c.method == 'TextInput.show'),
      isEmpty,
    );
    expect(focus.hasFocus, isFalse);
  });

  testWidgets('keyboard comes back after the app returns from the background',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'welcome_shown': true,
      'keyboard_on_launch': true,
    });
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    FocusNode inputFocus() => tester
        .widget<EditableText>(find.descendant(
          of: find.byType(NoteInput),
          matching: find.byType(EditableText),
        ))
        .focusNode;
    expect(inputFocus().hasFocus, isTrue);

    // Свернули и открыли снова. На Android поле остаётся в фокусе, а связь
    // с клавиатурой система закрывает — поле должно подключиться заново.
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(inputFocus().hasFocus, isTrue);
    tester.testTextInput.log.clear();
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));

    final methods = tester.testTextInput.log.map((c) => c.method).toList();
    expect(inputFocus().hasFocus, isTrue);
    expect(methods, contains('TextInput.setClient'));
    expect(methods.lastIndexOf('TextInput.show'),
        greaterThan(methods.indexOf('TextInput.setClient')));
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('keyboard closed with Back does not open again by itself',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'welcome_shown': true,
      'keyboard_on_launch': true,
    });
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();

    // Клавиатура открылась, затем пользователь закрыл её кнопкой «Назад»:
    // поле осталось в фокусе, а высота клавиатуры стала нулевой.
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump();
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pump();
    tester.testTextInput.log.clear();
    await tester.pump(const Duration(seconds: 2));
    expect(
      tester.testTextInput.log.where((c) => c.method == 'TextInput.show'),
      isEmpty,
    );
  });

  testWidgets('calendar view switches between list and grid from the menu',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'welcome_shown': true});
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();

    // На вкладке «Заметки» пунктов вида календаря нет.
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    expect(find.text('Сетка'), findsNothing);
    await tester.tapAt(const Offset(5, 500));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Календарь'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarMonthGrid), findsNothing);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    expect(find.text('Вид календаря'), findsOneWidget);
    await tester.tap(find.text('Сетка'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarMonthGrid), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('calendar_view_mode'), 'grid');

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Список'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarMonthGrid), findsNothing);
    expect(prefs.getString('calendar_view_mode'), 'list');
  });

  testWidgets('archive tab is shown, also with an old saved tab order',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'welcome_shown': true,
      // Порядок, сохранённый до появления «Архива».
      'tab_order': '["notes","calendar","quests"]',
    });
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Архив'), findsOneWidget);
    await tester.tap(find.text('Архив'));
    await tester.pumpAndSettle();
    expect(find.byType(ArchivePage), findsOneWidget);
    expect(find.text('Записей пока нет'), findsOneWidget);
  });

  group('remember tab and position', () {
    Future<void> launch(WidgetTester tester) async {
      await tester.pumpWidget(
        const MyApp(initialDark: false, initialLocale: Locale('ru')),
      );
      await tester.pumpAndSettle();
    }

    /// Много записей на разные дни — список длиннее экрана. Записи лежат
    /// в старом JSON и переносятся в базу при запуске.
    String manyNotes() => jsonEncode([
          for (var i = 0; i < 40; i++)
            {
              'text': 'Запись номер $i',
              'createdAt': DateTime(2026, 1, 1 + i, 12).toIso8601String(),
            },
        ]);

    double notesOffset(WidgetTester tester) => tester
        .widget<ListView>(find.descendant(
          of: find.byType(NotesTab),
          matching: find.byType(ListView),
        ))
        .controller!
        .offset;

    testWidgets('off by default: default tab and top of the list',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'welcome_shown': true,
        'last_tab': 'calendar',
        'notes_scroll_position': 600.0,
        'notes_json': manyNotes(),
      });
      await launch(tester);
      expect(find.byType(NotesTab), findsOneWidget);
      expect(notesOffset(tester), 0);
    });

    testWidgets('on: notes list scrolls back to the saved place',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'welcome_shown': true,
        'remember_position': true,
        'last_tab': 'notes',
        'notes_scroll_position': 600.0,
        'notes_json': manyNotes(),
      });
      await launch(tester);
      expect(notesOffset(tester), 600);
    });

    testWidgets('on: last tab and calendar month are restored',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'welcome_shown': true,
        'remember_position': true,
        'last_tab': 'calendar',
        'calendar_month': '2025-03',
      });
      await launch(tester);
      expect(find.text('Март 2025'), findsOneWidget);
    });

    testWidgets('on: keyboard setting does not switch away from the tab',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'welcome_shown': true,
        'remember_position': true,
        'keyboard_on_launch': true,
        'last_tab': 'calendar',
        'calendar_month': '2025-03',
      });
      await launch(tester);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Март 2025'), findsOneWidget);
      expect(find.byType(NoteInput), findsNothing);

      // Возврат из фона тоже оставляет календарь.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Март 2025'), findsOneWidget);
      expect(find.byType(NoteInput), findsNothing);
    });

    testWidgets('on: keyboard opens when the notes tab was remembered',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'welcome_shown': true,
        'remember_position': true,
        'keyboard_on_launch': true,
        'last_tab': 'notes',
      });
      await launch(tester);
      await tester.pump(const Duration(seconds: 2));
      final field = tester.widget<EditableText>(find.descendant(
        of: find.byType(NoteInput),
        matching: find.byType(EditableText),
      ));
      expect(field.focusNode.hasFocus, isTrue);
    });

    testWidgets('on: switching tab and month is saved', (tester) async {
      SharedPreferences.setMockInitialValues({
        'welcome_shown': true,
        'remember_position': true,
        'calendar_month': '2025-03',
      });
      await launch(tester);
      await tester.tap(find.text('Календарь'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();
      expect(find.text('Апрель 2025'), findsOneWidget);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('last_tab'), 'calendar');
      expect(prefs.getString('calendar_month'), '2025-04');
    });
  });

  testWidgets('saved grid view opens on launch', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'welcome_shown': true,
      'calendar_view_mode': 'grid',
    });
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Календарь'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarMonthGrid), findsOneWidget);
  });

  testWidgets('keyboard stays closed on launch by default', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'welcome_shown': true});
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();

    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.byType(NoteInput),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.focusNode.hasFocus, isFalse);
  });

  test('home screen widget link is recognised', () {
    expect(
      isNewNoteUri(Uri.parse('captainsjournal://new-note')),
      isTrue,
    );
    expect(isNewNoteUri(Uri.parse('captainsjournal://other')), isFalse);
    expect(isNewNoteUri(Uri.parse('https://new-note')), isFalse);
    expect(isNewNoteUri(null), isFalse);
  });

  testWidgets('зажать вкладку и потащить — порядок меняется без меню', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'welcome_shown': true});
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();

    final from = tester.getCenter(find.byKey(const Key('tab_quests')));
    final to = tester.getCenter(find.byKey(const Key('tab_notes')));
    final gesture = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 600));
    // Тянем влево по шагам, как палец.
    for (var i = 1; i <= 10; i++) {
      await gesture.moveTo(Offset.lerp(from, to, i / 10)! - const Offset(40, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    final tabs = await TabSettings.load();
    expect(tabs.visibleTabs.indexOf('quests'),
        lessThan(tabs.visibleTabs.indexOf('calendar')));
    expect(tabs.visibleTabs.first, 'notes');
  });

  testWidgets('опция выключена — зажатие не меняет порядок', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'welcome_shown': true,
      TabSettings.longPressReorderKey: false,
    });
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();

    final from = tester.getCenter(find.byKey(const Key('tab_quests')));
    final gesture = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveBy(const Offset(-300, 0));
    await gesture.up();
    await tester.pumpAndSettle();
    final tabs = await TabSettings.load();
    expect(tabs.visibleTabs.indexOf('quests'), 2);
  });
}
