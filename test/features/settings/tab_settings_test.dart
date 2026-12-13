import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/settings/data/tab_settings.dart';

void main() {
  test('defaults: all tabs visible, notes first', () async {
    SharedPreferences.setMockInitialValues({});
    final tabs = await TabSettings.load();
    expect(tabs.visibleTabs, [
      'notes',
      'calendar',
      'quests',
      'flow',
      'archive',
      'places',
    ]);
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
    // «Потока» и «Архива» не было в сохранённом порядке — они в конце.
    expect(loaded.visibleTabs, ['quests', 'notes', 'flow', 'archive', 'places']);
    expect(loaded.defaultTab, 'quests');
  });

  test('new tabs are appended to a saved order, unknown ids are dropped',
      () async {
    SharedPreferences.setMockInitialValues({
      TabSettings.orderKey: '["calendar","old_tab","notes","quests"]',
      TabSettings.visibilityKey: '{"notes":true,"calendar":true,"quests":false}',
    });
    final loaded = await TabSettings.load();
    expect(loaded.order, [
      'calendar',
      'notes',
      'quests',
      'flow',
      'archive',
      'places',
    ]);
    expect(loaded.visibleTabs, ['calendar', 'notes', 'flow', 'archive', 'places']);
  });
}
