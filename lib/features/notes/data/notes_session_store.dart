// lib/features/notes/data/notes_session_store.dart
//
// Мелкое состояние экрана записей, которое переживает перезапуск:
// черновик в поле ввода, незаконченная правка записи, позиции прокрутки,
// последняя открытая вкладка и месяц календаря.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Незаконченная правка: какая запись (по времени) и введённый текст.
class EditingDraft {
  const EditingDraft(this.noteCreatedAt, this.text);

  final String noteCreatedAt;
  final String text;
}

class NotesSessionStore {
  static const String draftTextKey = 'draft_text';
  static const String editingNoteStateKey = 'editing_note_state';
  static const String notesScrollKey = 'notes_scroll_position';
  static const String calendarScrollKey = 'calendar_scroll_position';
  static const String lastTabKey = 'last_tab';
  static const String calendarMonthKey = 'calendar_month';

  Future<String?> loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(draftTextKey);
  }

  Future<void> saveDraft(String text) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(draftTextKey, text);
  }

  Future<void> clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(draftTextKey);
  }

  Future<void> saveEditing(String noteCreatedAt, String text) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      editingNoteStateKey,
      jsonEncode({'noteCreatedAt': noteCreatedAt, 'text': text}),
    );
  }

  Future<void> clearEditing() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(editingNoteStateKey);
  }

  /// Сохранённая правка или null. Пустую или повреждённую — удаляет.
  Future<EditingDraft?> loadEditing() async {
    final prefs = await SharedPreferences.getInstance();
    final stateJson = prefs.getString(editingNoteStateKey);
    if (stateJson == null) return null;
    try {
      final state = jsonDecode(stateJson) as Map<String, dynamic>;
      final noteCreatedAt = state['noteCreatedAt'] as String;
      final text = state['text'] as String?;
      if (text == null || text.isEmpty) {
        await clearEditing();
        return null;
      }
      return EditingDraft(noteCreatedAt, text);
    } catch (_) {
      await clearEditing();
      return null;
    }
  }

  Future<double?> loadScroll(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(key);
  }

  Future<void> saveScroll(String key, double offset) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(key, offset);
  }

  Future<String?> loadLastTab() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(lastTabKey);
  }

  Future<void> saveLastTab(String tabId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(lastTabKey, tabId);
  }

  /// Месяц календаря (`ГГГГ-ММ`) или null, если не сохранён или испорчен.
  Future<DateTime?> loadCalendarMonth() async {
    final prefs = await SharedPreferences.getInstance();
    final parts = prefs.getString(calendarMonthKey)?.split('-');
    if (parts == null || parts.length != 2) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    if (year == null || month == null || month < 1 || month > 12) return null;
    return DateTime(year, month);
  }

  Future<void> saveCalendarMonth(DateTime month) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      calendarMonthKey,
      '${month.year}-${month.month.toString().padLeft(2, '0')}',
    );
  }
}
