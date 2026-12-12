// lib/features/quests/ui/quest_dates.dart
//
// Даты квестов в интерфейсе: «5 дек.» в этом году, «5 дек. 2027 г.» —
// в другом.

import 'package:intl/intl.dart';

String formatQuestDay(DateTime day, String locale, {DateTime? now}) {
  final sameYear = day.year == (now ?? DateTime.now()).year;
  return (sameYear ? DateFormat.MMMd(locale) : DateFormat.yMMMd(locale))
      .format(day);
}
