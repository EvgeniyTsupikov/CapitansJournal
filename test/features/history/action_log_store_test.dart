import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/history/data/action_log_store.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('newest first, capped, and persisted', () async {
    final store = ActionLogStore();
    for (var i = 0; i < ActionLogStore.maxEntries + 5; i++) {
      store.log('create', 'запись $i');
    }
    expect(store.logs.length, ActionLogStore.maxEntries);
    expect(
      store.logs.first.noteText,
      'запись ${ActionLogStore.maxEntries + 4}',
    );
    await Future<void>.delayed(Duration.zero);

    final reloaded = ActionLogStore();
    await reloaded.load();
    expect(reloaded.logs.length, ActionLogStore.maxEntries);
  });
}
