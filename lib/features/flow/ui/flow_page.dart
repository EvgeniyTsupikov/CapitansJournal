// lib/features/flow/ui/flow_page.dart
//
// Вкладка «Поток» — план на день. Вверху: день (стрелки, нажатие —
// календарь, «Сегодня»), кнопка библиотеки «Рутины», сколько выполнено.
// Ниже — пункты дня с галочками, перетаскиваются. «+» добавляет рутины,
// комплекс (каждой рутиной по пункту), упражнения из каталога или
// задачу. «⋮» у пункта —
// изменить (у задачи) и удалить.

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/exercises/data/exercises_store.dart';
import 'package:flutter_test_logger/features/exercises/ui/exercise_dialogs.dart';
import 'package:flutter_test_logger/features/flow/data/flow_store.dart';
import 'package:flutter_test_logger/features/flow/models/flow_item.dart';
import 'package:flutter_test_logger/features/routines/data/routines_store.dart';
import 'package:flutter_test_logger/features/routines/ui/routine_dialogs.dart';
import 'package:flutter_test_logger/features/routines/ui/routine_library_page.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class FlowPage extends StatefulWidget {
  const FlowPage({
    super.key,
    required this.flow,
    required this.routines,
    this.exercises,
    this.now,
  });

  final FlowStore flow;
  final RoutinesStore routines;

  /// Каталог упражнений; null — пункта «Упражнение» в «+» нет.
  final ExercisesStore? exercises;

  /// «Сейчас» — для тестов.
  final DateTime Function()? now;

  @override
  State<FlowPage> createState() => _FlowPageState();
}

class _FlowPageState extends State<FlowPage> {
  late DateTime _day = _today();

  DateTime _today() {
    final now = (widget.now ?? DateTime.now)();
    return DateTime(now.year, now.month, now.day);
  }

  String get _key => dayKey(_day);

  @override
  void initState() {
    super.initState();
    widget.flow.addListener(_schedule);
    widget.routines.addListener(_schedule);
    _schedule();
  }

  @override
  void dispose() {
    widget.flow.removeListener(_schedule);
    widget.routines.removeListener(_schedule);
    super.dispose();
  }

  /// Рутины по расписанию попадают в день, когда его открывают.
  void _schedule() => widget.flow.applySchedule(
    _key,
    widget.routines.routines,
    today: dayKey(_today()),
  );

  void _shift(int days) => setState(() {
    _day = DateTime(_day.year, _day.month, _day.day + days);
    _schedule();
  });

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _day = picked;
        _schedule();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: widget.flow,
      builder: (context, _) {
        final items = widget.flow.itemsOn(_key);
        final done = items.where((i) => i.done).length;
        return Scaffold(
          body: Column(
            children: [
              _header(context, l10n),
              if (items.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: done / items.length,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        l10n.flowProgress(done, items.length),
                        key: const Key('flow_progress'),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: items.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.flowEmpty,
                          key: const Key('flow_empty'),
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      )
                    : ReorderableListView.builder(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: items.length,
                        onReorderItem: (from, to) =>
                            widget.flow.moveIn(_key, from, to),
                        itemBuilder: (context, i) =>
                            _itemTile(context, l10n, items, i),
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            key: const Key('flow_add'),
            heroTag: null,
            tooltip: l10n.flowAdd,
            onPressed: _add,
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context, AppLocalizations l10n) {
    final isToday = _day == _today();
    final date = DateFormat.MMMMEEEEd(l10n.localeName).format(_day);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
      child: Row(
        children: [
          IconButton(
            key: const Key('flow_prev'),
            tooltip: l10n.flowPrevDay,
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _shift(-1),
          ),
          Expanded(
            child: InkWell(
              key: const Key('flow_date'),
              borderRadius: BorderRadius.circular(8),
              onTap: _pickDay,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    Text(
                      date,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (!isToday)
                      Text(
                        formatDate(_day),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            key: const Key('flow_next'),
            tooltip: l10n.flowNextDay,
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _shift(1),
          ),
          if (!isToday)
            IconButton(
              key: const Key('flow_today'),
              tooltip: l10n.flowToday,
              icon: const Icon(Icons.today),
              onPressed: () => setState(() {
                _day = _today();
                _schedule();
              }),
            ),
          IconButton(
            key: const Key('flow_library'),
            tooltip: l10n.archiveRoutines,
            icon: const Icon(Icons.self_improvement),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => RoutineLibraryPage(
                  store: widget.routines,
                  exercises: widget.exercises,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemTile(
    BuildContext context,
    AppLocalizations l10n,
    List<FlowItem> items,
    int index,
  ) {
    final item = items[index];
    final theme = Theme.of(context);
    // Название комплекса — над первой его рутиной подряд.
    final startsComplex =
        item.complexId != null &&
        (index == 0 ||
            items[index - 1].complexId != item.complexId ||
            items[index - 1].complexName != item.complexName);
    final grey = Colors.grey.shade600;
    final hasSteps = item.steps.isNotEmpty;
    // Под названием — время отметки; у свёрнутой рутины ещё и число шагов.
    final details = [
      if (hasSteps && item.collapsed) l10n.flowStepsCount(item.steps.length),
      if (item.doneAt case final at?) '✓ ${formatTime(at)}',
    ];
    return Column(
      key: ValueKey(item.id),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (startsComplex)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                Icon(
                  Icons.playlist_play,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  item.complexName ?? '',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ListTile(
          key: Key('flow_item_$index'),
          contentPadding: EdgeInsets.only(
            left: item.complexId != null ? 24 : 8,
            right: 8,
          ),
          leading: Checkbox(
            key: Key('flow_check_$index'),
            value: item.done,
            onChanged: (_) => widget.flow.toggle(item.id),
          ),
          title: Text(
            item.title,
            style: item.done
                ? TextStyle(color: grey, decoration: TextDecoration.lineThrough)
                : null,
          ),
          // Подзаголовок: время отметки, а у рутины — шаги списком
          // (у свёрнутой — только их число).
          subtitle: details.isEmpty && !hasSteps
              ? null
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (details.isNotEmpty)
                      Text(
                        details.join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (hasSteps && !item.collapsed)
                      Column(
                        key: Key('flow_steps_$index'),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final step in item.steps)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                '• $step',
                                style: TextStyle(color: grey),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
          // У рутины с шагами нажатие сворачивает и разворачивает шаги,
          // у остальных — отмечает пункт.
          onTap: hasSteps
              ? () => widget.flow.setCollapsed(item.id, !item.collapsed)
              : () => widget.flow.toggle(item.id),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasSteps)
                Icon(
                  item.collapsed ? Icons.expand_more : Icons.expand_less,
                  key: Key('flow_fold_$index'),
                  color: grey,
                ),
              _menu(context, l10n, item, index),
            ],
          ),
        ),
      ],
    );
  }

  Widget _menu(
    BuildContext context,
    AppLocalizations l10n,
    FlowItem item,
    int index,
  ) => PopupMenuButton<String>(
    key: Key('flow_menu_$index'),
    onSelected: (v) async {
      switch (v) {
        case 'edit':
          final title = await askText(
            context,
            title: l10n.flowEditTask,
            initial: item.title,
          );
          if (title != null) widget.flow.rename(item.id, title);
        case 'delete':
          widget.flow.delete(item.id);
      }
    },
    itemBuilder: (_) => [
      if (item.isTask) PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
      PopupMenuItem(
        key: const Key('flow_delete'),
        value: 'delete',
        child: Text(l10n.delete),
      ),
    ],
  );

  Future<void> _add() async {
    final l10n = AppLocalizations.of(context)!;
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('flow_add_routine'),
              leading: const Icon(Icons.self_improvement),
              title: Text(l10n.flowAddRoutine),
              onTap: () => Navigator.pop(sheet, 'routine'),
            ),
            ListTile(
              key: const Key('flow_add_complex'),
              leading: const Icon(Icons.playlist_play),
              title: Text(l10n.flowAddComplex),
              onTap: () => Navigator.pop(sheet, 'complex'),
            ),
            if (widget.exercises != null)
              ListTile(
                key: const Key('flow_add_exercise'),
                leading: const Icon(Icons.fitness_center),
                title: Text(l10n.flowAddExercise),
                onTap: () => Navigator.pop(sheet, 'exercise'),
              ),
            ListTile(
              key: const Key('flow_add_task'),
              leading: const Icon(Icons.check_box_outlined),
              title: Text(l10n.flowAddTask),
              onTap: () => Navigator.pop(sheet, 'task'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    final day = _key;
    switch (choice) {
      case 'routine':
        final picked = await pickRoutines(context, widget.routines);
        for (final r in picked ?? const []) {
          widget.flow.addRoutine(day, r);
        }
      case 'complex':
        final complex = await pickComplex(context, widget.routines);
        if (complex != null) {
          widget.flow.addComplex(
            day,
            complex,
            widget.routines.routinesOf(complex),
          );
        }
      case 'exercise':
        final picked = await pickExercises(context, widget.exercises!);
        for (final e in picked ?? const []) {
          widget.flow.addExercise(day, e);
        }
      case 'task':
        final title = await askText(
          context,
          title: l10n.flowAddTask,
          hint: l10n.flowTaskHint,
        );
        if (title != null) widget.flow.addTask(day, title);
    }
  }
}
