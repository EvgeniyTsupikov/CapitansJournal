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
import 'package:flutter_test_logger/features/archive/ui/quest_preview_dialog.dart';
import 'package:flutter_test_logger/features/flow/data/flow_store.dart';
import 'package:flutter_test_logger/features/flow/data/today_quests.dart';
import 'package:flutter_test_logger/features/flow/ui/flow_day_edge.dart';
import 'package:flutter_test_logger/features/flow/ui/flow_item_info.dart';
import 'package:flutter_test_logger/features/flow/models/flow_item.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_edit_page.dart';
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
    this.quests,
    this.now,
  });

  final FlowStore flow;
  final RoutinesStore routines;

  /// Квесты: быстрая задача — квест в папке по умолчанию; null — задача
  /// остаётся пунктом дня.
  final QuestsStore? quests;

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
    widget.quests?.addListener(_schedule);
    _schedule();
  }

  @override
  void dispose() {
    widget.flow.removeListener(_schedule);
    widget.routines.removeListener(_schedule);
    widget.quests?.removeListener(_schedule);
    super.dispose();
  }

  /// Рутины по расписанию попадают в день, когда его открывают.
  void _schedule() {
    // Старые задачи «Потока» становятся квестами (один раз, когда всё загружено).
    widget.flow.migrateTasks(_tasksFolder);
    _applySchedule();
  }

  /// Название папки для задач из «Потока» (на языке приложения).
  String _tasksFolder = 'Задачи из «Потока»';

  void _applySchedule() => widget.flow.applySchedule(
    _key,
    widget.routines.routines,
    today: dayKey(_today()),
  );

  void _shift(int days) => setState(() {
    _day = DateTime(_day.year, _day.month, _day.day + days);
    _schedule();
  });

  /// Сколько пикселей надо дотянуть за край списка, чтобы сменился день.
  static const double _pullToShift = 72;

  /// Накопленная «протяжка» за край в текущем жесте: >0 — за нижний,
  /// <0 — за верхний.
  double _pull = 0;

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    if (n is ScrollStartNotification) {
      _pull = 0;
    } else if (n is OverscrollNotification) {
      // Только пока палец на экране: инерция списка день не листает.
      if (n.dragDetails != null) _pull += n.overscroll;
    } else if (n is ScrollEndNotification) {
      final pull = _pull;
      _pull = 0;
      if (pull >= _pullToShift) {
        _shift(1);
      } else if (pull <= -_pullToShift) {
        _shift(-1);
      }
    }
    return false;
  }

  /// «Шапка» следующего дня — в самом низу экрана (если задач мало) или
  /// сразу под последней задачей. Предыдущий день — только протяжкой
  /// сверху вниз, без надписи на экране (она показана в гайде).
  Widget _nextDayEdge() => FlowDayEdge(
    key: const Key('flow_next_edge'),
    day: DateTime(_day.year, _day.month, _day.day + 1),
    next: true,
    onTap: () => _shift(1),
  );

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
      listenable: Listenable.merge([widget.flow, widget.quests]),
      builder: (context, _) {
        _tasksFolder = l10n.flowTasksFolder;
        final items = widget.flow.itemsOn(_key);
        final done = items.where(widget.flow.isDone).length;
        // «Сегодня»: просроченные квесты и квесты со сроком сегодня, которых
        // ещё нет в плане дня (только на сегодняшнем дне).
        final today = _day == _today() && widget.quests != null
            ? TodayQuests.of(
                widget.quests!.quests,
                _today(),
                planned: {
                  for (final i in items)
                    if (i.questId != null) i.questId!,
                },
              )
            : const TodayQuests(overdue: [], dueToday: []);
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
                // Потянули список за край и отпустили — следующий/предыдущий
                // день; следующий — ещё и нажатием на «шапку» внизу.
                child: NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      if (!today.isEmpty)
                        SliverToBoxAdapter(
                          child: _todaySection(context, l10n, today),
                        ),
                      if (items.isEmpty && today.isEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              l10n.flowEmpty,
                              key: const Key('flow_empty'),
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ),
                        )
                      else if (items.isNotEmpty)
                        SliverReorderableList(
                          itemCount: items.length,
                          onReorderItem: (from, to) =>
                              widget.flow.moveIn(_key, from, to),
                          itemBuilder: (context, i) =>
                              ReorderableDelayedDragStartListener(
                                key: ValueKey(items[i].id),
                                index: i,
                                child: _itemTile(context, l10n, items, i),
                              ),
                        ),
                      // Заполняет остаток экрана: «Следующий день» — внизу.
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: _nextDayEdge(),
                        ),
                      ),
                    ],
                  ),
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

  /// Блок «Просрочено» и «Срок сегодня»: галочка выполняет квест,
  /// нажатие открывает карточку.
  Widget _todaySection(
    BuildContext context,
    AppLocalizations l10n,
    TodayQuests today,
  ) {
    final store = widget.quests!;
    Widget group(
      String key,
      String title,
      List<Quest> quests, {
      bool late = false,
    }) {
      if (quests.isEmpty) return const SizedBox.shrink();
      final color = late
          ? Theme.of(context).colorScheme.error
          : Theme.of(context).colorScheme.primary;
      return Column(
        key: Key(key),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              '$title · ${quests.length}',
              style: TextStyle(fontWeight: FontWeight.w600, color: color),
            ),
          ),
          for (final q in quests)
            ListTile(
              key: Key('today_quest_${q.id}'),
              contentPadding: const EdgeInsets.only(left: 8, right: 8),
              leading: Checkbox(
                key: Key('today_check_${q.id}'),
                value: false,
                onChanged: (_) => store.updateQuest(
                  q.copyWith(isCompleted: true, updatedAt: DateTime.now()),
                ),
              ),
              title: Text(q.title),
              subtitle: late ? Text(formatDate(q.dueDate!)) : null,
              onTap: () => showQuestPreview(
                context,
                q,
                onEdit: () async {
                  final result = await Navigator.push<Quest>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuestEditPage(
                        quest: q,
                        knownTags: store.allTags,
                        store: store,
                      ),
                    ),
                  );
                  if (result != null) {
                    store.updateQuest(
                      result.copyWith(updatedAt: DateTime.now()),
                    );
                  }
                },
              ),
            ),
        ],
      );
    }

    return Column(
      key: const Key('flow_today_section'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        group('today_overdue', l10n.flowOverdue, today.overdue, late: true),
        group('today_due', l10n.flowDueToday, today.dueToday),
        if (today.subtasks.isNotEmpty)
          Column(
            key: const Key('today_subtasks'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  '${l10n.flowSubtasksDue} · ${today.subtasks.length}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              for (final s in today.subtasks)
                ListTile(
                  key: Key('today_subtask_${s.item.id}'),
                  contentPadding: const EdgeInsets.only(left: 8, right: 8),
                  leading: Checkbox(
                    key: Key('today_subtask_check_${s.item.id}'),
                    value: false,
                    onChanged: (_) => store.updateQuest(
                      s.quest.copyWith(
                        checklist: [
                          for (final c in s.quest.checklist)
                            c.id == s.item.id
                                ? c.copyWith(isCompleted: true)
                                : c,
                        ],
                        updatedAt: DateTime.now(),
                      ),
                    ),
                  ),
                  title: Text(s.item.text),
                  subtitle: Text(
                    '${s.quest.title} · ${formatDate(s.item.dueDate!)}',
                  ),
                ),
            ],
          ),
      ],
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

  /// Быстрая задача: одна строка. «Расширенные настройки» — создаёт её и
  /// открывает полную правку квеста (папка, срок, теги, заметки, чек-лист).
  Future<(String, bool)?> _askTask(AppLocalizations l10n) {
    final controller = TextEditingController();
    return showDialog<(String, bool)>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (dialog, setState) {
          final text = controller.text.trim();
          return AlertDialog(
            title: Text(l10n.flowAddTask),
            content: TextField(
              key: const Key('ask_text_field'),
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(hintText: l10n.flowTaskHint),
              onChanged: (_) => setState(() {}),
              onSubmitted: (v) => v.trim().isEmpty
                  ? null
                  : Navigator.pop(dialog, (v.trim(), false)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog),
                child: Text(l10n.cancel),
              ),
              if (widget.quests != null)
                TextButton(
                  key: const Key('flow_task_advanced'),
                  onPressed: text.isEmpty
                      ? null
                      : () => Navigator.pop(dialog, (text, true)),
                  child: Text(l10n.flowAddTaskAdvanced),
                ),
              TextButton(
                key: const Key('ask_text_save'),
                onPressed: text.isEmpty
                    ? null
                    : () => Navigator.pop(dialog, (text, false)),
                child: Text(l10n.save),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Полная правка квеста, на который ссылается задача.
  /// Подробности: у задачи-квеста — карточка квеста (с кнопкой «Править»),
  /// у остальных элементов — краткая справка.
  void _showDetails(FlowItem item) {
    final store = widget.quests;
    final quest = item.questId == null
        ? null
        : store?.quests.where((q) => q.id == item.questId).firstOrNull;
    if (quest != null) {
      showQuestPreview(context, quest, onEdit: () => _openQuest(item));
    } else {
      showFlowItemInfo(context, widget.flow, item);
    }
  }

  Future<void> _openQuest(FlowItem task) async {
    final store = widget.quests;
    final id = task.questId;
    if (store == null || id == null) return;
    final quest = store.quests.where((q) => q.id == id).firstOrNull;
    if (quest == null) return;
    final result = await Navigator.push<Quest>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            QuestEditPage(quest: quest, knownTags: store.allTags, store: store),
      ),
    );
    if (result != null) {
      store.updateQuest(result.copyWith(updatedAt: DateTime.now()));
    }
  }

  /// (сделано, всего) подзадач квеста пункта; null — подзадач нет.
  (int, int)? _subtasks(FlowItem item) {
    final id = item.questId;
    if (id == null) return null;
    final quest = widget.quests?.quests.where((q) => q.id == id).firstOrNull;
    if (quest == null || quest.checklist.isEmpty) return null;
    return (
      quest.checklist.where((c) => c.isCompleted).length,
      quest.checklist.length,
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
      if (widget.flow.doneAtOf(item) case final at?) '✓ ${formatTime(at)}',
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
            value: widget.flow.isDone(item),
            onChanged: (_) => widget.flow.toggle(item.id),
          ),
          title: Text(
            widget.flow.titleOf(item),
            style: widget.flow.isDone(item)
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
              // У задачи с подзадачами — жёлтый «i»: нажатие открывает карточку.
              if (_subtasks(item) case (final n, final m))
                Text(
                  '$n/$m',
                  key: Key('flow_subtasks_count_$index'),
                  style: TextStyle(color: grey),
                ),
              if (_subtasks(item) != null)
                IconButton(
                  key: Key('flow_subtasks_$index'),
                  tooltip: l10n.details,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.info, color: Colors.amber),
                  onPressed: () => _showDetails(item),
                ),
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
            initial: widget.flow.titleOf(item),
          );
          if (title != null) widget.flow.rename(item.id, title);
        case 'details':
          _showDetails(item);
        case 'quest':
          await _openQuest(item);
        case 'delete':
          widget.flow.delete(item.id);
      }
    },
    itemBuilder: (_) => [
      PopupMenuItem(
        key: const Key('flow_details'),
        value: 'details',
        child: Text(l10n.details),
      ),
      if (item.isTask) PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
      if (item.questId != null)
        PopupMenuItem(
          key: const Key('flow_quest_open'),
          value: 'quest',
          child: Text(l10n.flowAddTaskAdvanced),
        ),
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
        final result = await _askTask(l10n);
        if (result == null) return;
        final task = widget.flow.addTask(
          day,
          result.$1,
          folderName: l10n.flowTasksFolder,
        );
        if (result.$2) await _openQuest(task);
    }
  }
}
