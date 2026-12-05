// lib/features/calendar/data/calendar_view_mode.dart
//
// Вид вкладки «Календарь»: список дней или сетка месяца.
// Выбирается в меню «⋮» и запоминается в SharedPreferences.

import 'package:shared_preferences/shared_preferences.dart';

enum CalendarViewMode { list, grid }

const String calendarViewModeKey = 'calendar_view_mode';

/// Сохранённый вид; по умолчанию — список, как было раньше.
Future<CalendarViewMode> loadCalendarViewMode() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString(calendarViewModeKey);
  return CalendarViewMode.values.firstWhere(
    (mode) => mode.name == saved,
    orElse: () => CalendarViewMode.list,
  );
}

Future<void> saveCalendarViewMode(CalendarViewMode mode) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(calendarViewModeKey, mode.name);
}
