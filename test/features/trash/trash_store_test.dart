import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/trash/data/trash_store.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('items are saved and loaded back', () async {
    final trash = TrashStore()..add(Note(text: 'Удалённая', createdAt: DateTime(2026)));
    await Future<void>.delayed(Duration.zero);

    final reloaded = TrashStore();
    await reloaded.load();
    expect(reloaded.items.single.note.text, 'Удалённая');
    expect(trash.items, hasLength(1));
  });

  test('removeExpired drops items older than 30 days', () async {
    final trash = TrashStore()
      ..add(Note(text: 'Старая', createdAt: DateTime(2026)))
      ..add(Note(text: 'Свежая', createdAt: DateTime(2026)));
    final now = trash.items.last.deletedAt;
    trash.removeExpired(now: now.add(const Duration(days: 29)));
    expect(trash.items, hasLength(2));
    trash.removeExpired(now: now.add(const Duration(days: 30)));
    expect(trash.items, isEmpty);
  });
}
