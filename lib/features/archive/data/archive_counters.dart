// lib/features/archive/data/archive_counters.dart
//
// Счётчики у года и месяца во вкладке «Архив»:
//   2026      4 месяца, 87 дней, 807 записей
//   Январь    31 день, 356 записей
// Какие счётчики показывать и в каком порядке, выбирается в
// Настройки → Интерфейс → «Счётчики в архиве». У месяца счётчика месяцев
// нет, у дня — только число записей.

import 'package:shared_preferences/shared_preferences.dart';

enum ArchiveCounter { months, days, notes }

class ArchiveCounterSettings {
  ArchiveCounterSettings({
    List<ArchiveCounter>? order,
    Set<ArchiveCounter>? hidden,
  }) : order = order ?? List.of(ArchiveCounter.values),
       hidden = hidden ?? {};

  static const String orderKey = 'archive_counters_order';
  static const String hiddenKey = 'archive_counters_hidden';

  /// Все счётчики в выбранном порядке.
  final List<ArchiveCounter> order;
  final Set<ArchiveCounter> hidden;

  /// Видимые счётчики по порядку.
  List<ArchiveCounter> get visible => [
    for (final c in order)
      if (!hidden.contains(c)) c,
  ];

  static ArchiveCounter? _byName(String name) {
    for (final c in ArchiveCounter.values) {
      if (c.name == name) return c;
    }
    return null;
  }

  static Future<ArchiveCounterSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final order = <ArchiveCounter>[
      for (final name in prefs.getStringList(orderKey) ?? const <String>[])
        if (_byName(name) case final c?) c,
    ];
    // Счётчики, которых нет в сохранённом порядке (новые), — в конец.
    for (final c in ArchiveCounter.values) {
      if (!order.contains(c)) order.add(c);
    }
    return ArchiveCounterSettings(
      order: order.toSet().toList(),
      hidden: {
        for (final name in prefs.getStringList(hiddenKey) ?? const <String>[])
          if (_byName(name) case final c?) c,
      },
    );
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(orderKey, [for (final c in order) c.name]);
    await prefs.setStringList(hiddenKey, [for (final c in hidden) c.name]);
  }
}
