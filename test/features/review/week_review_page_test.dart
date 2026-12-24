import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/review/ui/week_review_page.dart';
import 'package:flutter_test_logger/features/trash/data/trash_store.dart';

import '../../helpers/in_memory_notes.dart';
import '../../helpers/localized_app.dart';
import '../../helpers/routine_stores.dart';

void main() {
  useInMemoryNotes();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('неделя, строки сравнения и переключение недели', (tester) async {
    final notes = NotesController(
      history: ActionLogStore(),
      trash: TrashStore(),
    );
    await tester.runAsync(notes.load);
    final quests = QuestsStore();
    await tester.runAsync(quests.load);
    final flow = prefsFlowStore(quests: quests);
    await tester.runAsync(flow.load);
    await tester.pumpWidget(
      localizedApp(
        WeekReviewPage(
          notes: notes,
          quests: quests,
          flow: flow,
          now: () => DateTime(2026, 12, 9, 12),
        ),
        locale: const Locale('ru'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Недельный обзор'), findsOneWidget);
    expect(find.byKey(const Key('review_row_Записей')), findsOneWidget);
    final before = tester
        .widget<Text>(find.byKey(const Key('review_label')))
        .data;
    await tester.tap(find.byKey(const Key('review_prev')));
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const Key('review_label'))).data,
      isNot(before),
    );
  });
}
