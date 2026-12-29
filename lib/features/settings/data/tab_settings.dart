// lib/features/settings/data/tab_settings.dart
//
// Вкладки главного экрана: порядок, видимость и вкладка по умолчанию.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class TabSettings {
  TabSettings({
    List<String>? order,
    Map<String, bool>? visibility,
    this.defaultTab = 'notes',
    this.longPressReorder = true,
  }) : order = order ?? List.of(allTabs),
       visibility = visibility ?? {for (final t in allTabs) t: true};

  static const List<String> allTabs = [
    'notes',
    'calendar',
    'quests',
    'flow',
    'archive',
    'places',
    'inventory',
  ];

  static const String orderKey = 'tab_order';
  static const String visibilityKey = 'tab_visibility';
  static const String defaultTabKey = 'default_tab';
  static const String longPressReorderKey = 'tab_long_press_reorder';

  List<String> order;
  Map<String, bool> visibility;
  String defaultTab;

  /// Долгое нажатие на вкладку открывает окно смены порядка.
  bool longPressReorder;

  /// Видимые вкладки в новом порядке: скрытые вкладки остаются на своих местах.
  void reorderVisible(List<String> visibleInNewOrder) {
    final slots = [
      for (var i = 0; i < order.length; i++)
        if (visibility[order[i]] ?? true) i,
    ];
    if (slots.length != visibleInNewOrder.length) return;
    for (var i = 0; i < slots.length; i++) {
      order[slots[i]] = visibleInNewOrder[i];
    }
  }

  /// Видимые вкладки в выбранном порядке.
  List<String> get visibleTabs =>
      order.where((tabId) => visibility[tabId] ?? true).toList();

  static Future<TabSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final settings = TabSettings();
    final orderJson = prefs.getString(orderKey);
    if (orderJson != null) {
      final saved = (jsonDecode(orderJson) as List).cast<String>();
      // Вкладки, которых не было при сохранении порядка (появились в новой
      // версии), добавляются в конец — иначе их не видно, пока порядок
      // не сбросишь. Неизвестные id (от удалённых вкладок) пропускаются.
      settings.order = [
        for (final tab in saved)
          if (allTabs.contains(tab)) tab,
        for (final tab in allTabs)
          if (!saved.contains(tab)) tab,
      ];
    }
    final visibilityJson = prefs.getString(visibilityKey);
    if (visibilityJson != null) {
      settings.visibility = (jsonDecode(visibilityJson) as Map).map(
        (key, value) => MapEntry(key as String, value as bool),
      );
    }
    settings.defaultTab = prefs.getString(defaultTabKey) ?? settings.defaultTab;
    settings.longPressReorder =
        prefs.getBool(longPressReorderKey) ?? settings.longPressReorder;
    return settings;
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(orderKey, jsonEncode(order));
    await prefs.setString(visibilityKey, jsonEncode(visibility));
    await prefs.setString(defaultTabKey, defaultTab);
    await prefs.setBool(longPressReorderKey, longPressReorder);
  }
}
