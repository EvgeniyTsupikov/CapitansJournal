// lib/features/calendar/ui/calendar_view_page.dart
//
// Вкладка «Календарь»: месяц списком (таблица: дата, локация, записи)
// или сеткой (недели с понедельника), переход между месяцами,
// разворачивание дня, выбор локации, меню дня.
// Строки таблицы — calendar_day_row.dart, сетка — calendar_month_grid.dart,
// обработка записей — data/calendar_notes.dart.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test_logger/features/calendar/data/calendar_notes.dart';
import 'package:flutter_test_logger/features/calendar/data/calendar_view_mode.dart';
import 'package:flutter_test_logger/features/calendar/ui/calendar_day_dialog.dart';
import 'package:flutter_test_logger/features/calendar/ui/calendar_day_menu.dart';
import 'package:flutter_test_logger/features/calendar/ui/calendar_day_row.dart';
import 'package:flutter_test_logger/features/calendar/ui/calendar_month_grid.dart';
import 'package:flutter_test_logger/features/calendar/ui/location_dialog.dart';
import 'package:flutter_test_logger/features/facts/data/facts_store.dart';
import 'package:flutter_test_logger/features/facts/ui/fact_provenance.dart';
import 'package:flutter_test_logger/features/commands/models/command.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// Календарный вид записей: строка на каждый день месяца.
class CalendarViewPage extends StatefulWidget {
  /// Все записи; показываются только записи выбранного месяца.
  final List<Note> notes;

  /// Открыть правку записи (из меню дня).
  final void Function(Note)? onEditNote;

  /// Удалить запись (из меню дня).
  final void Function(Note)? onDeleteNote;

  /// Локация дня и её происхождение. По умолчанию — `#location:` из
  /// текста записей дня.
  final DayLocation? Function(DateTime day, List<Note> dayNotes)? locationFor;

  /// Сохранить локацию дня, выбранную вами.
  final void Function(DateTime day, String location)? onSetLocation;

  /// Прокрутка таблицы; экран сохраняет и восстанавливает её позицию.
  final ScrollController? scrollController;

  /// Команды для поиска значений (например, #location).
  final List<Command> commands;

  /// Месяц, открываемый при запуске; по умолчанию — текущий.
  final DateTime? initialMonth;

  /// Показан другой месяц (стрелками).
  final void Function(DateTime month)? onMonthChanged;

  /// Список дней или сетка месяца.
  final CalendarViewMode viewMode;

  /// «Сегодня» для выделения в сетке; по умолчанию — текущая дата.
  final DateTime? today;

  const CalendarViewPage({
    super.key,
    required this.notes,
    this.onEditNote,
    this.onDeleteNote,
    this.locationFor,
    this.onSetLocation,
    this.scrollController,
    this.commands = const [],
    this.initialMonth,
    this.onMonthChanged,
    this.viewMode = CalendarViewMode.list,
    this.today,
  });

  @override
  State<CalendarViewPage> createState() => _CalendarViewPageState();
}

class _CalendarViewPageState extends State<CalendarViewPage> {
  /// Показанный месяц.
  late DateTime _currentMonth;

  /// Развёрнутые дни показанного месяца. При смене месяца все сворачиваются.
  final Set<int> _expandedDays = {};

  /// Растёт при каждом разворачивании/сворачивании. Входит в ключ списка,
  /// поэтому список строится заново, а позицию прокрутки восстанавливаем вручную.
  int _stateChangeCounter = 0;

  @override
  void initState() {
    super.initState();
    _currentMonth = widget.initialMonth ?? DateTime.now();
  }

  // ─────────────────────────────────────────────
  // Месяцы и развёрнутые дни
  // ─────────────────────────────────────────────

  void _changeMonth(int delta) {
    setState(() {
      _currentMonth = DateTime(
        _currentMonth.year,
        _currentMonth.month + delta,
        1,
      );
      _expandedDays.clear();
    });
    widget.onMonthChanged?.call(_currentMonth);
  }

  ScrollController? get _scroll {
    final c = widget.scrollController;
    return c != null && c.hasClients ? c : null;
  }

  void _setExpanded(int day, bool expanded) {
    setState(() {
      expanded ? _expandedDays.add(day) : _expandedDays.remove(day);
      _stateChangeCounter++;
    });
  }

  /// Разворачивает/сворачивает день и возвращает прокрутку на то же место.
  void _setExpandedKeepingScroll(int day, bool expanded) {
    final saved = _scroll?.offset;
    _setExpanded(day, expanded);
    if (saved == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scroll?.jumpTo(saved);
    });
  }

  /// Сворачивает день. Таблица становится короче, поэтому позиция
  /// прокрутки пересчитывается пропорционально новой длине.
  void _collapse(int day) {
    final saved = _scroll?.offset;
    final savedMax = _scroll?.position.maxScrollExtent;
    _setExpanded(day, false);
    if (saved == null || savedMax == null) return;
    // Два кадра: ждём, пока список полностью перестроится.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final scroll = _scroll;
        if (scroll == null) return;
        final newMax = scroll.position.maxScrollExtent;
        double target;
        if (savedMax > 0 && newMax < savedMax) {
          target = saved * (newMax / savedMax);
          if (target > newMax) target = newMax;
        } else {
          target = saved > newMax ? newMax : saved;
        }
        scroll.jumpTo(target);
      });
    });
  }

  // ─────────────────────────────────────────────
  // Локация и меню
  // ─────────────────────────────────────────────

  Command get _locationCommand => widget.commands.firstWhere(
    (cmd) => cmd.name.toLowerCase() == 'location',
    orElse: () => Command(name: 'location', values: []),
  );

  DayLocation? _location(DateTime day, List<Note> dayNotes) {
    final custom = widget.locationFor;
    if (custom != null) return custom(day, dayNotes);
    for (final note in dayNotes) {
      final text = extractCommandValue([note], 'location');
      if (text != null && text.isNotEmpty) return DayLocation(text, note: note);
    }
    return null;
  }

  Widget? _provenance(DayLocation? location) => location == null
      ? null
      : FactProvenance(location: location, notes: widget.notes);

  Future<void> _editLocation(DateTime day, DayLocation? current) async {
    final selected = await showLocationDialog(
      context,
      currentLocation: current?.text,
      locationCommand: _locationCommand,
      provenance: _provenance(current),
    );
    if (selected == null || selected == current?.text) return;
    widget.onSetLocation?.call(day, selected);
  }

  // ─────────────────────────────────────────────
  // Экран
  // ─────────────────────────────────────────────

  Widget _monthBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _changeMonth(-1),
          ),
          Text(
            '${AppLocalizations.of(context)!.monthName('${_currentMonth.month}')} ${_currentMonth.year}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _changeMonth(1),
          ),
        ],
      ),
    );
  }

  Widget _table() {
    final month = _currentMonth;
    final notesByDay = notesByDayOfMonth(widget.notes, month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    return Column(
      children: [
        const CalendarTableHeader(),
        Expanded(
          child: ListView.builder(
            key: ValueKey(
              'calendar_list_${month.year}_${month.month}_$_stateChangeCounter',
            ),
            controller: widget.scrollController,
            itemCount: daysInMonth,
            itemBuilder: (context, index) {
              final day = index + 1;
              final dayNotes = notesByDay[day] ?? const <Note>[];
              final date = DateTime(month.year, month.month, day);
              final location = _location(date, dayNotes);
              final expanded = _expandedDays.contains(day);
              return CalendarDayRow(
                key: ValueKey('day_${month.year}-${month.month}-$day'),
                day: day,
                notes: dayNotes,
                location: location?.text,
                isExpanded: expanded,
                onToggle: () => _setExpandedKeepingScroll(day, !expanded),
                onShowAll: () => _setExpandedKeepingScroll(day, true),
                onCollapse: () => _collapse(day),
                onLocationTap: () => _editLocation(date, location),
                onLongPress: () => _showDayMenu(dayNotes),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _grid() {
    final month = _currentMonth;
    final notesByDay = notesByDayOfMonth(widget.notes, month);
    return CalendarMonthGrid(
      key: ValueKey('calendar_grid_${month.year}_${month.month}'),
      month: month,
      notesByDay: notesByDay,
      today: widget.today ?? DateTime.now(),
      onDayTap: (day) {
        final dayNotes = notesByDay[day] ?? const <Note>[];
        final date = DateTime(month.year, month.month, day);
        final location = _location(date, dayNotes);
        showCalendarDayDialog(
          context,
          date: date,
          notes: dayNotes,
          location: location?.text,
          provenance: _provenance(location),
          onLocationTap: () => _editLocation(date, location),
          onNotesLongPress: () => _showDayMenu(dayNotes),
        );
      },
      onDayLongPress: (day) => _showDayMenu(notesByDay[day] ?? const <Note>[]),
    );
  }

  void _showDayMenu(List<Note> dayNotes) => showCalendarDayMenu(
    context,
    dayNotes,
    onEdit: widget.onEditNote,
    onDelete: widget.onDeleteNote,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _monthBar(),
          const Divider(height: 1),
          Expanded(
            child: widget.viewMode == CalendarViewMode.grid
                ? _grid()
                : _table(),
          ),
        ],
      ),
    );
  }
}
