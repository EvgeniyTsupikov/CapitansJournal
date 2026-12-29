// lib/features/history/ui/logs_page.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test_logger/features/history/models/action_log.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// Что отмечено в записи журнала: 'quest' / 'task' / 'routine' /
/// 'exercise', у заметок — 'note'.
String logKind(ActionLog log) => (log.metadata?['kind'] as String?) ?? 'note';

/// Записи под фильтром: [action] и [kind] (null — любые), [query] —
/// слова из текста записи (все должны найтись, без учёта регистра).
List<ActionLog> filterLogs(
  List<ActionLog> logs, {
  String? action,
  String? kind,
  String query = '',
}) {
  final words = query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty);
  return [
    for (final log in logs)
      if ((action == null || log.action == action) &&
          (kind == null || logKind(log) == kind) &&
          words.every(log.noteText.toLowerCase().contains))
        log,
  ];
}

class LogsPage extends StatefulWidget {
  final List<ActionLog> actionLogs;

  const LogsPage({super.key, required this.actionLogs});

  @override
  State<LogsPage> createState() => _LogsPageState();
}

class _LogsPageState extends State<LogsPage> {
  List<ActionLog> get actionLogs => widget.actionLogs;
  String? _action;
  String? _kind;
  String _query = '';

  Widget _filters(AppLocalizations l10n) {
    final actions = {for (final l in actionLogs) l.action}.toList()..sort();
    final kinds = {for (final l in actionLogs) logKind(l)}.toList()..sort();
    Widget chips<T>(
      String keyPrefix,
      List<String> values,
      String? selected,
      String Function(String) label,
      void Function(String?) pick,
    ) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(
              key: Key('${keyPrefix}_all'),
              label: Text(l10n.logsFilterAll),
              selected: selected == null,
              onSelected: (_) => pick(null),
            ),
          ),
          for (final v in values)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                key: Key('${keyPrefix}_$v'),
                label: Text(label(v)),
                selected: selected == v,
                onSelected: (_) => pick(selected == v ? null : v),
              ),
            ),
        ],
      ),
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: TextField(
            key: const Key('logs_search'),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l10n.logsSearchHint,
              isDense: true,
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        chips(
          'logs_action',
          actions,
          _action,
          (a) => _actionName(l10n, a),
          (v) => setState(() => _action = v),
        ),
        chips(
          'logs_kind',
          kinds,
          _kind,
          (k) => _kindName(l10n, k),
          (v) => setState(() => _kind = v),
        ),
      ],
    );
  }

  String _kindName(AppLocalizations l10n, String kind) => switch (kind) {
    'quest' => l10n.logKindQuest,
    'task' => l10n.logKindTask,
    'routine' => l10n.logKindRoutine,
    'exercise' => l10n.logKindExercise,
    'inventory' => l10n.logKindInventory,
    _ => l10n.logKindNote,
  };

  String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}';
  }

  /// Название действия для заголовка; неизвестное действие — как есть.
  String _actionName(AppLocalizations l10n, String action) {
    switch (action) {
      case 'create':
        return l10n.actionCreate;
      case 'edit':
        return l10n.actionEdit;
      case 'delete':
        return l10n.actionDelete;
      case 'restore':
        return l10n.actionRestore;
      case 'change_date':
        return l10n.actionChangeDate;
      case 'change_time':
        return l10n.actionChangeTime;
      case 'complete':
        return l10n.actionComplete;
      case 'uncomplete':
        return l10n.actionUncomplete;
      default:
        return action;
    }
  }

  /// Заголовок записи: действие, а для квестов, задач и рутин — ещё и
  /// что именно («Создание · Квест»). У записей заметок вида нет.
  String _title(AppLocalizations l10n, ActionLog log) {
    final kind = switch (log.metadata?['kind']) {
      'quest' => l10n.logKindQuest,
      'task' => l10n.logKindTask,
      'routine' => l10n.logKindRoutine,
      'exercise' => l10n.logKindExercise,
      'inventory' => l10n.logKindInventory,
      _ => null,
    };
    final name = _actionName(l10n, log.action);
    return kind == null ? name : '$name · $kind';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final shown = filterLogs(
      actionLogs,
      action: _action,
      kind: _kind,
      query: _query,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.actionLogsTitle)),
      body: actionLogs.isEmpty
          ? Center(
              child: Text(
                l10n.noLogsYet,
                style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
              ),
            )
          : Column(
              children: [
                _filters(l10n),
                Expanded(
                  child: shown.isEmpty
                      ? Center(child: Text(l10n.logsNothingFound))
                      : _list(l10n, shown),
                ),
              ],
            ),
    );
  }

  Widget _list(AppLocalizations l10n, List<ActionLog> shown) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: shown.length,
      itemBuilder: (context, index) {
        final log = shown[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            leading: Icon(
              _getActionIcon(log.action),
              color: _getActionColor(log.action),
            ),
            title: Text(
              _title(l10n, log),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  log.noteText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDateTime(log.timestamp),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  IconData _getActionIcon(String action) {
    switch (action) {
      case 'create':
        return Icons.add_circle;
      case 'edit':
        return Icons.edit;
      case 'delete':
        return Icons.delete;
      case 'restore':
        return Icons.restore;
      case 'change_date':
        return Icons.calendar_today;
      case 'change_time':
        return Icons.access_time;
      case 'complete':
        return Icons.check_circle;
      case 'uncomplete':
        return Icons.radio_button_unchecked;
      default:
        return Icons.info;
    }
  }

  Color _getActionColor(String action) {
    switch (action) {
      case 'create':
        return Colors.green;
      case 'edit':
        return Colors.blue;
      case 'delete':
        return Colors.red;
      case 'restore':
        return Colors.orange;
      case 'change_date':
      case 'change_time':
        return Colors.purple;
      case 'complete':
        return Colors.teal;
      case 'uncomplete':
        return Colors.blueGrey;
      default:
        return Colors.grey;
    }
  }
}
