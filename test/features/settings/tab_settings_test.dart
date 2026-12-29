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
      'inventory',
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
    expect(loaded.visibleTabs, [
      'quests',
      'notes',
      'flow',
      'archive',
      'places',
      'inventory',
    ]);
    expect(loaded.defaultTab, 'quests');
  });

  test(
    'new tabs are appended to a saved order, unknown ids are dropped',
    () async {
      SharedPreferences.setMockInitialValues({
        TabSettings.orderKey: '["calendar","old_tab","notes","quests"]',
        TabSettings.visibilityKey:
            '{"notes":true,"calendar":true,"quests":false}',
      });
      final loaded = await TabSettings.load();
      expect(loaded.order, [
        'calendar',
        'notes',
        'quests',
        'flow',
        'archive',
        'places',
        'inventory',
      ]);
      expect(loaded.visibleTabs, [
        'calendar',
        'notes',
        'flow',
        'archive',
        'places',
        'inventory',
      ]);
    },
  );

  test('reorderVisible: скрытые вкладки остаются на своих местах', () {
    final tabs = TabSettings(
      order: ['notes', 'calendar', 'quests', 'flow'],
      visibility: {
        'notes': true,
        'calendar': false,
        'quests': true,
        'flow': true,
      },
    );
    tabs.reorderVisible(['flow', 'notes', 'quests']);
    expect(tabs.order, ['flow', 'calendar', 'notes', 'quests']);
    expect(tabs.visibleTabs, ['flow', 'notes', 'quests']);
  });

  test(
    'долгое нажатие: по умолчанию включено, выключение сохраняется',
    () async {
      SharedPreferences.setMockInitialValues({});
      expect((await TabSettings.load()).longPressReorder, isTrue);
      final tabs = TabSettings()..longPressReorder = false;
      await tabs.save();
      expect((await TabSettings.load()).longPressReorder, isFalse);
    },
  );
}
