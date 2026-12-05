// lib/features/trash/ui/trash_page.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test_logger/features/trash/models/deleted_note.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class TrashPage extends StatelessWidget {
  final List<DeletedNote> deletedNotes;
  final void Function(DeletedNote) onRestore;
  final void Function(DeletedNote) onPermanentDelete;

  const TrashPage({
    super.key,
    required this.deletedNotes,
    required this.onRestore,
    required this.onPermanentDelete,
  });

  String _formatDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year} '
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  String _formatDeletedDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year} '
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.menuTrash),
        actions: [
          if (deletedNotes.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(l10n.clearTrashTitle),
                    content: Text(l10n.clearTrashMessage),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(l10n.cancel),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          for (final note in deletedNotes) {
                            onPermanentDelete(note);
                          }
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.trashCleared),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(l10n.clear),
                      ),
                    ],
                  ),
                );
              },
              tooltip: l10n.clearAll,
            ),
        ],
      ),
      body: deletedNotes.isEmpty
          ? Center(
              child: Text(
                l10n.trashEmpty,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: deletedNotes.length,
              itemBuilder: (context, index) {
                final deletedNote = deletedNotes[index];
                final daysLeft = deletedNote.daysUntilPermanentDelete;

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: const Icon(Icons.delete_outline, color: Colors.red),
                    title: Text(
                      deletedNote.note.text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          l10n.trashCreatedAt(_formatDate(deletedNote.note.createdAt)),
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                        Text(
                          l10n.trashDeletedAt(_formatDeletedDate(deletedNote.deletedAt)),
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: daysLeft <= 7 ? Colors.red.shade100 : Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            daysLeft > 0
                                ? l10n.trashDeletedIn(daysLeft)
                                : l10n.trashDeletedSoon,
                            style: TextStyle(
                              fontSize: 11,
                              color: daysLeft <= 7 ? Colors.red.shade700 : Colors.orange.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.restore, color: Colors.green),
                          onPressed: () {
                            onRestore(deletedNote);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.noteRestored),
                              ),
                            );
                          },
                          tooltip: l10n.restore,
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_forever, color: Colors.red),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(l10n.deleteForeverTitle),
                                content: Text(l10n.deleteForeverMessage),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: Text(l10n.cancel),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      onPermanentDelete(deletedNote);
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(l10n.notePermanentlyDeleted),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: Text(l10n.delete),
                                  ),
                                ],
                              ),
                            );
                          },
                          tooltip: l10n.deleteForever,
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
}

