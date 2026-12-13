// lib/core/utils/date_format.dart
//
// Ключ дня и короткие форматы даты/времени, которые используют экраны.

String _two(int v) => v.toString().padLeft(2, '0');

/// Ключ дня `ГГГГ-ММ-ДД` по локальной дате — по нему записи группируются.
String dayKey(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

/// `ГГГГ-ММ-ДД` → `ДД.ММ.ГГГГ`.
String formatDayKey(String key) {
  final p = key.split('-');
  return '${p[2]}.${p[1]}.${p[0]}';
}

/// `ЧЧ:ММ`.
String formatTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

/// Дата цифрами — год, месяц, день: `ГГГГ-ММ-ДД` на любом языке, чтобы
/// не путать `12/3/2026` (3 декабря) с 12 марта.
String formatDate(DateTime d) => dayKey(d);

/// `ГГГГ-ММ-ДД ЧЧ:ММ`.
String formatDateTime(DateTime d) => '${formatDate(d)} ${formatTime(d)}';
