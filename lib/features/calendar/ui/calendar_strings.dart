// lib/features/calendar/ui/calendar_strings.dart
//
// Строки календаря на 4 языках. Временное решение: при переходе
// на ARB-файлы эти строки переедут в общие переводы.

import 'package:flutter/widgets.dart';

/// Строка на языке интерфейса; для uk/de без перевода — русская.
String calendarText(
  BuildContext context, {
  required String en,
  required String ru,
  String? uk,
  String? de,
}) {
  switch (Localizations.localeOf(context).languageCode) {
    case 'en':
      return en;
    case 'uk':
      return uk ?? ru;
    case 'de':
      return de ?? ru;
    default:
      return ru;
  }
}

const _monthsRu = [
  'Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь',
  'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь',
];
const _monthsEn = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];
const _monthsUk = [
  'Січень', 'Лютий', 'Березень', 'Квітень', 'Травень', 'Червень',
  'Липень', 'Серпень', 'Вересень', 'Жовтень', 'Листопад', 'Грудень',
];
const _monthsDe = [
  'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni',
  'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember',
];

/// «Декабрь 2025» / «December 2025» для заголовка.
String formatMonthYear(BuildContext context, DateTime month) {
  final names = switch (Localizations.localeOf(context).languageCode) {
    'en' => _monthsEn,
    'uk' => _monthsUk,
    'de' => _monthsDe,
    _ => _monthsRu,
  };
  return '${names[month.month - 1]} ${month.year}';
}
