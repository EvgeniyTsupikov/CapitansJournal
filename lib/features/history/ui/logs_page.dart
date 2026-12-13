// lib/features/history/ui/logs_page.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test_logger/features/history/models/action_log.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class LogsPage extends StatelessWidget {
  final List<ActionLog> actionLogs;

  const LogsPage({super.key, required this.actionLogs});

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
      _ => null,
    };
    final name = _actionName(l10n, log.action);
    return kind == null ? name : '$name · $kind';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.actionLogsTitle)),
      body: actionLogs.isEmpty
          ? Center(
              child: Text(
                l10n.noLogsYet,
                style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: actionLogs.length,
              itemBuilder: (context, index) {
                final log = actionLogs[index];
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
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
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
