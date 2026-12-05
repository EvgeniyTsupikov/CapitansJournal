// lib/features/export/data/export_period.dart
//
// Период экспорта: все записи, день, месяц, год или промежуток дат.
// Границы — по местному времени записи, как группирует экран записей:
// начало включительно, конец — не включительно.

import 'package:flutter_test_logger/features/notes/models/note.dart';

enum ExportPeriodKind { all, day, month, year, range }

class ExportPeriod {
  const ExportPeriod._(this.kind, this._start, this._end);

  /// Все записи — без ограничений.
  const ExportPeriod.all() : this._(ExportPeriodKind.all, null, null);

  /// Один день.
  factory ExportPeriod.day(DateTime day) => ExportPeriod._(
    ExportPeriodKind.day,
    DateTime(day.year, day.month, day.day),
    DateTime(day.year, day.month, day.day + 1),
  );

  /// Календарный месяц.
  factory ExportPeriod.month(int year, int month) => ExportPeriod._(
    ExportPeriodKind.month,
    DateTime(year, month),
    DateTime(year, month + 1),
  );

  /// Календарный год.
  factory ExportPeriod.year(int year) =>
      ExportPeriod._(ExportPeriodKind.year, DateTime(year), DateTime(year + 1));

  /// Промежуток дат: оба дня включительно (порядок неважен).
  factory ExportPeriod.range(DateTime from, DateTime to) {
    final a = DateTime(from.year, from.month, from.day);
    final b = DateTime(to.year, to.month, to.day);
    final first = a.isAfter(b) ? b : a;
    final last = a.isAfter(b) ? a : b;
    return ExportPeriod._(
      ExportPeriodKind.range,
      first,
      DateTime(last.year, last.month, last.day + 1),
    );
  }

  final ExportPeriodKind kind;
  final DateTime? _start;
  final DateTime? _end;

  bool get isAll => kind == ExportPeriodKind.all;

  /// Первый день периода (у «всех записей» — null).
  DateTime? get start => _start;

  /// Последний день периода включительно (у «всех записей» — null).
  DateTime? get lastDay {
    final end = _end;
    if (end == null) return null;
    return DateTime(end.year, end.month, end.day - 1);
  }

  bool contains(DateTime at) {
    final start = _start;
    final end = _end;
    if (start == null || end == null) return true;
    return !at.isBefore(start) && at.isBefore(end);
  }

  List<Note> filter(List<Note> notes) => isAll
      ? notes
      : [
          for (final n in notes)
            if (contains(n.createdAt)) n,
        ];

  static String _two(int v) => v.toString().padLeft(2, '0');

  static String _day(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

  /// Часть имени файла: `2025-03-14`, `2025-03`, `2025`,
  /// `2025-03-01_2025-03-31`; у «всех записей» — null.
  String? get fileSuffix {
    final start = _start;
    final last = lastDay;
    if (start == null || last == null) return null;
    return switch (kind) {
      ExportPeriodKind.all => null,
      ExportPeriodKind.day => _day(start),
      ExportPeriodKind.month => '${start.year}-${_two(start.month)}',
      ExportPeriodKind.year => '${start.year}',
      ExportPeriodKind.range => '${_day(start)}_${_day(last)}',
    };
  }

  @override
  bool operator ==(Object other) =>
      other is ExportPeriod &&
      other.kind == kind &&
      other._start == _start &&
      other._end == _end;

  @override
  int get hashCode => Object.hash(kind, _start, _end);
}
