// lib/features/routines/ui/routine_library_page.dart
//
// Библиотека рутин (Архив → «Рутины» и кнопка в «Потоке»): на первом
// экране — «Комплексы», папки и рутины без папки; в папке — вложенные
// папки и её рутины. «+» — «Новая рутина» или «Новая папка» здесь же.
// Нажатие на рутину — правка, «⋮» — выше / ниже / удалить.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/exercises/data/exercises_store.dart';
import 'package:flutter_test_logger/features/routines/data/routines_store.dart';
import 'package:flutter_test_logger/features/routines/models/routine.dart';
import 'package:flutter_test_logger/features/routines/ui/complexes_page.dart';
import 'package:flutter_test_logger/features/routines/ui/routine_dialogs.dart';
import 'package:flutter_test_logger/features/routines/ui/routine_schedule.dart';
import 'package:flutter_test_logger/features/stats/ui/routine_stats_page.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class RoutineLibraryPage extends StatelessWidget {
  const RoutineLibraryPage({
    super.key,
    required this.store,
    this.folder,
    this.embedded = false,
    this.exercises,
  });

  final RoutinesStore store;

  /// Каталог упражнений — для окна рутины; null — без упражнений.
  final ExercisesStore? exercises;

  /// Открытая папка; null — первый экран.
  final RoutineFolder? folder;

  /// Внутри Архива: без своей шапки.
  final bool embedded;

  String get _folderId => folder?.id ?? Routine.rootFolderId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      // Имена упражнений в подписях рутин — из каталога.
      listenable: Listenable.merge([store, exercises]),
      builder: (context, _) {
        final l10n = AppLocalizations.of(context)!;
        final name = folder == null
            ? l10n.archiveRoutines
            : store.folderById(folder!.id)?.name ?? folder!.name;
        return Scaffold(
          appBar: embedded ? null : AppBar(title: Text(name)),
          body: _body(context, l10n),
          floatingActionButton: FloatingActionButton(
            key: const Key('routine_add'),
            heroTag: null,
            tooltip: l10n.routineNew,
            onPressed: () => _add(context),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, AppLocalizations l10n) {
    final folders = store.foldersIn(folder?.id);
    final routines = store.routinesIn(_folderId);
    final grey = TextStyle(color: Colors.grey.shade600);
    return ReorderableListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      header: folder != null
          ? null
          : ListTile(
              key: const Key('routine_complexes'),
              leading: const Icon(Icons.playlist_play),
              title: Text(
                l10n.complexes,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                store.complexes.isEmpty
                    ? l10n.complexNew
                    : store.complexes.map((c) => c.name).join(', '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => ComplexesPage(store: store),
                ),
              ),
            ),
      itemCount: folders.length,
      onReorderItem: (from, to) => store.moveFolderIn(folder?.id, from, to),
      itemBuilder: (context, i) => _folderTile(context, l10n, folders[i]),
      footer: Column(
        children: [
          for (var i = 0; i < routines.length; i++)
            _routineTile(context, l10n, routines, i),
          if (folders.isEmpty && routines.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                folder == null ? l10n.routinesEmpty : l10n.routineFolderEmpty,
                key: const Key('routines_empty'),
                style: grey,
              ),
            ),
        ],
      ),
    );
  }

  Widget _folderTile(
    BuildContext context,
    AppLocalizations l10n,
    RoutineFolder child,
  ) {
    final nested = store.foldersIn(child.id).length;
    final count = store.routinesIn(child.id).length;
    return ListTile(
      key: ValueKey(child.id),
      leading: const Icon(Icons.folder),
      title: Text(child.name),
      subtitle: Text(
        [
          if (nested > 0) l10n.folderCount(nested),
          l10n.routineCount(count),
        ].join(' · '),
      ),
      trailing: PopupMenuButton<String>(
        key: Key('routine_folder_menu_${child.name}'),
        onSelected: (v) async {
          switch (v) {
            case 'edit':
              final name = await askText(
                context,
                title: l10n.editFolder,
                hint: l10n.folderName,
                initial: child.name,
              );
              if (name != null) store.renameFolder(child.id, name);
            case 'delete':
              final hasContent = nested > 0 || count > 0;
              if (await confirmDelete(
                context,
                title: l10n.deleteFolderTitle,
                message: hasContent ? l10n.routineFolderDeleteMessage : null,
              )) {
                store.deleteFolder(child.id);
              }
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
          PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
        ],
      ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => RoutineLibraryPage(
            store: store,
            folder: child,
            exercises: exercises,
          ),
        ),
      ),
    );
  }

  Widget _routineTile(
    BuildContext context,
    AppLocalizations l10n,
    List<Routine> routines,
    int index,
  ) {
    final r = routines[index];
    final line = routineStepsLine(r, exercises);
    return ListTile(
      key: Key('routine_${r.title}'),
      leading: const Icon(Icons.self_improvement),
      title: Text(r.title),
      subtitle: line.isEmpty && r.weekdays.isEmpty
          ? null
          : Text(
              [
                if (scheduleLabel(l10n, r.weekdays) case final label?)
                  '⏰ $label',
                if (line.isNotEmpty) line,
              ].join('\n'),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
      onTap: () => _edit(context, r),
      trailing: PopupMenuButton<String>(
        key: Key('routine_menu_${r.title}'),
        onSelected: (v) async {
          switch (v) {
            case 'edit':
              await _edit(context, r);
            case 'stats':
              await Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => RoutineStatsPage(routine: r),
                ),
              );
            case 'schedule':
              final days = await showScheduleDialog(context, r.weekdays);
              if (days != null) store.updateRoutine(r.copyWith(weekdays: days));
            case 'up':
              store.moveRoutineIn(_folderId, index, index - 1);
            case 'down':
              store.moveRoutineIn(_folderId, index, index + 1);
            case 'delete':
              if (await confirmDelete(
                context,
                title: l10n.routineDeleteTitle,
                message: l10n.routineDeleteMessage,
              )) {
                store.deleteRoutine(r.id);
              }
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
          PopupMenuItem(value: 'stats', child: Text(l10n.statsTitle)),
          PopupMenuItem(value: 'schedule', child: Text(l10n.scheduleTitle)),
          if (index > 0) PopupMenuItem(value: 'up', child: Text(l10n.moveUp)),
          if (index < routines.length - 1)
            PopupMenuItem(value: 'down', child: Text(l10n.moveDown)),
          PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
        ],
      ),
    );
  }

  Future<void> _edit(BuildContext context, Routine r) async {
    final result = await showRoutineDialog(
      context,
      routine: r,
      exercises: exercises,
    );
    if (result == null) return;
    final (title, steps, exerciseIds) = result;
    store.updateRoutine(
      r.copyWith(title: title, steps: steps, exerciseIds: exerciseIds),
    );
  }

  Future<void> _add(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('routine_new_routine'),
              leading: const Icon(Icons.self_improvement),
              title: Text(l10n.routineNew),
              onTap: () => Navigator.pop(sheet, 'routine'),
            ),
            ListTile(
              key: const Key('routine_new_folder'),
              leading: const Icon(Icons.create_new_folder_outlined),
              title: Text(l10n.newFolder),
              onTap: () => Navigator.pop(sheet, 'folder'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    switch (choice) {
      case 'routine':
        final result = await showRoutineDialog(context, exercises: exercises);
        if (result == null) return;
        final (title, steps, exerciseIds) = result;
        store.addRoutine(
          title,
          steps,
          folderId: _folderId,
          exerciseIds: exerciseIds,
        );
      case 'folder':
        final name = await askText(
          context,
          title: l10n.newFolder,
          hint: l10n.folderName,
        );
        if (name != null) store.addFolder(name, parentId: folder?.id);
    }
  }
}
