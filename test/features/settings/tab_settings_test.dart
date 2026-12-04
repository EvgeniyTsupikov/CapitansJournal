import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/settings/data/tab_settings.dart';

void main() {
  test('defaults: all tabs visible, notes first', () async {
    SharedPreferences.setMockInitialValues({});
    final tabs = await TabSettings.load();
    expect(tabs.visibleTabs, ['notes', 'calendar', 'quests']);
    expect(tabs.defaultTab, 'notes');
  });

  test('order, visibility and default tab round-trip', () async {
    SharedPreferences.setMockInitialValues({});
    final tabs = TabSettings(
      order: ['quests', 'notes', 'calendar'],
      visibility: {'notes': true, 'calendar': false, 'quests': true},
      defaultTab: 'quests',
    );
    await tabs.save();
    final loaded = await TabSettings.load();
    expect(loaded.visibleTabs, ['quests', 'notes']);
    expect(loaded.defaultTab, 'quests');
  });
}
