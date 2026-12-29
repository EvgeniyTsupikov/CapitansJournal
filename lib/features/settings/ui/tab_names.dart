// lib/features/settings/ui/tab_names.dart
//
// Названия вкладок главного экрана на языке интерфейса.

import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// Название вкладки по её id из `TabSettings.allTabs`.
String tabName(AppLocalizations l10n, String tabId) {
  switch (tabId) {
    case 'notes':
      return l10n.tabNotes;
    case 'calendar':
      return l10n.tabCalendar;
    case 'quests':
      return l10n.tabQuests;
    case 'flow':
      return l10n.tabFlow;
    case 'archive':
      return l10n.tabArchive;
    case 'places':
      return l10n.tabPlaces;
    case 'inventory':
      return l10n.tabInventory;
    default:
      return tabId;
  }
}
