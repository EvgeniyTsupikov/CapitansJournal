// lib/features/export/data/data_category.dart
//
// Категории данных — галочки «Что экспортировать» и «Что восстановить»:
// записи, корзина, квесты (с папками), шаблоны, команды, история (журнал
// действий и системный журнал), локации дней, БАДы (справочник),
// рутины, упражнения и поток, настройки. Здесь же — к какой категории относится ключ полной копии
// и раздел восстановления, и сохранённый выбор для экспорта.

import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/export/data/backup_restore.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

enum DataCategory {
  notes,
  trash,
  quests,
  templates,
  commands,
  history,
  places,
  supplements,
  routines,
  inventory,
  settings,
}

const Map<String, DataCategory> _keyCategories = {
  'active_notes': DataCategory.notes,
  'notes_json': DataCategory.notes,
  'deleted_notes_json': DataCategory.trash,
  'quests_json': DataCategory.quests,
  'quest_folders_json': DataCategory.quests,
  'templates_json': DataCategory.templates,
  'commands_json': DataCategory.commands,
  'action_logs_json': DataCategory.history,
  'system_log_json': DataCategory.history,
  'day_facts': DataCategory.places,
  'supplement_categories_json': DataCategory.supplements,
  'supplements_json': DataCategory.supplements,
  'supplement_slang_json': DataCategory.supplements,
  'routine_folders_json': DataCategory.routines,
  'routines_json': DataCategory.routines,
  'routine_complexes_json': DataCategory.routines,
  'exercises_json': DataCategory.routines,
  'flow_items_json': DataCategory.routines,
  'inventory_json': DataCategory.inventory,
};

/// Категория ключа полной копии; прочие списки (`…_json`) — null (входят
/// в копию, только если выбрано всё), остальное — настройки.
DataCategory? categoryOfBackupKey(String key) {
  if (_keyCategories[key] case final category?) return category;
  if (key.endsWith('_json')) return null;
  return DataCategory.settings;
}

/// Полная копия только с выбранными категориями.
Map<String, Object?> filterBackup(
  Map<String, Object?> backup,
  Set<DataCategory> categories,
) {
  final all = categories.length == DataCategory.values.length;
  return {
    for (final entry in backup.entries)
      if (categoryOfBackupKey(entry.key) case final c
          when c == null ? all : categories.contains(c))
        entry.key: entry.value,
  };
}

/// Категория раздела восстановления.
DataCategory categoryOfSection(RestoreSection section) => switch (section) {
  RestoreSection.notes => DataCategory.notes,
  RestoreSection.trash => DataCategory.trash,
  RestoreSection.questFolders || RestoreSection.quests => DataCategory.quests,
  RestoreSection.templates => DataCategory.templates,
  RestoreSection.commands => DataCategory.commands,
  RestoreSection.history => DataCategory.history,
  RestoreSection.facts => DataCategory.places,
  RestoreSection.supplementCategories ||
  RestoreSection.supplements ||
  RestoreSection.supplementSlang => DataCategory.supplements,
  RestoreSection.routineFolders ||
  RestoreSection.routines ||
  RestoreSection.routineComplexes ||
  RestoreSection.exercises ||
  RestoreSection.flow => DataCategory.routines,
  RestoreSection.inventory => DataCategory.inventory,
  RestoreSection.settings => DataCategory.settings,
};

String dataCategoryName(AppLocalizations l10n, DataCategory c) => switch (c) {
  DataCategory.notes => l10n.dataNotes,
  DataCategory.trash => l10n.dataTrash,
  DataCategory.quests => l10n.dataQuests,
  DataCategory.templates => l10n.dataTemplates,
  DataCategory.commands => l10n.dataCommands,
  DataCategory.history => l10n.dataHistory,
  DataCategory.places => l10n.dataPlaces,
  DataCategory.supplements => l10n.dataSupplements,
  DataCategory.routines => l10n.dataRoutines,
  DataCategory.inventory => l10n.dataInventory,
  DataCategory.settings => l10n.dataSettings,
};

/// «Все данные» или «Записи, Квесты, БАДы».
String dataCategoriesLabel(AppLocalizations l10n, Set<DataCategory> chosen) {
  if (chosen.length == DataCategory.values.length) return l10n.dataAll;
  return [
    for (final c in DataCategory.values)
      if (chosen.contains(c)) dataCategoryName(l10n, c),
  ].join(', ');
}

/// Выбор «Что экспортировать» (по умолчанию — всё).
const String exportCategoriesKey = 'export_categories';

/// Какие категории были в приложении, когда выбор сохранили: новые
/// (появившиеся позже) по умолчанию выбраны.
const String exportCategoriesKnownKey = 'export_categories_known';

/// Категории до появления [exportCategoriesKnownKey] (версия 1.5.0-beta.8).
const List<String> _legacyKnown = [
  'notes',
  'trash',
  'quests',
  'templates',
  'commands',
  'history',
  'places',
  'supplements',
  'settings',
];

Future<Set<DataCategory>> loadExportCategories() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getStringList(exportCategoriesKey);
  if (saved == null) return DataCategory.values.toSet();
  final known = prefs.getStringList(exportCategoriesKnownKey) ?? _legacyKnown;
  return {
    for (final c in DataCategory.values)
      if (saved.contains(c.name) || !known.contains(c.name)) c,
  };
}

Future<void> saveExportCategories(Set<DataCategory> chosen) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(exportCategoriesKey, [
    for (final c in chosen) c.name,
  ]);
  await prefs.setStringList(exportCategoriesKnownKey, [
    for (final c in DataCategory.values) c.name,
  ]);
}
