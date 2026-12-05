import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/commands/data/commands_store.dart';
import 'package:flutter_test_logger/features/commands/models/command.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('first launch creates the default location command and saves it', () async {
    final store = CommandsStore();
    await store.load();
    expect(store.commands.single.name, 'location');
    await pumpEventQueue();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('commands_json'), isNotNull);
  });

  test('replaceAll is saved', () async {
    CommandsStore().replaceAll([Command(name: 'mood', values: [])]);
    await Future<void>.delayed(Duration.zero);
    final reloaded = CommandsStore();
    await reloaded.load();
    expect(reloaded.commands.single.name, 'mood');
  });
}
