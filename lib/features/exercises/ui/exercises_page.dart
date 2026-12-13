// lib/features/exercises/ui/exercises_page.dart
//
// Каталог упражнений (Архив → «Упражнения»): фильтр по тегу, список,
// «+» — новое упражнение. Нажатие — карточка (описание, теги, в каких
// рутинах), «⋮» — изменить / удалить.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/exercises/data/exercises_store.dart';
import 'package:flutter_test_logger/features/exercises/models/exercise.dart';
import 'package:flutter_test_logger/features/exercises/ui/exercise_dialogs.dart';
import 'package:flutter_test_logger/features/routines/data/routines_store.dart';
import 'package:flutter_test_logger/features/routines/ui/routine_dialogs.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class ExercisesPage extends StatefulWidget {
  const ExercisesPage({
    super.key,
    required this.store,
    this.routines,
    this.embedded = false,
  });

  final ExercisesStore store;

  /// Рутины — показать, где упражнение используется, и убрать его
  /// из них при удалении.
  final RoutinesStore? routines;

  /// Внутри Архива: без своей шапки.
  final bool embedded;

  @override
  State<ExercisesPage> createState() => _ExercisesPageState();
}

class _ExercisesPageState extends State<ExercisesPage> {
  String? _tag;

  ExercisesStore get _store => widget.store;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final tags = _store.allTags;
        if (_tag != null && !tags.contains(_tag)) _tag = null;
        final list = _store.withTag(_tag);
        final grey = TextStyle(color: Colors.grey.shade600);
        return Scaffold(
          appBar: widget.embedded
              ? null
              : AppBar(title: Text(l10n.archiveExercises)),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (tags.isNotEmpty)
                ExerciseTagFilter(
                  tags: tags,
                  selected: _tag,
                  onSelected: (t) => setState(() => _tag = t),
                ),
              Expanded(
                child: list.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          _tag == null
                              ? l10n.exercisesEmpty
                              : l10n.exercisesNoneWithTag,
                          key: const Key('exercises_empty'),
                          style: grey,
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.only(bottom: 88),
                        children: [for (final e in list) _tile(l10n, e)],
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            key: const Key('exercise_add'),
            heroTag: null,
            tooltip: l10n.exerciseNew,
            onPressed: () => createExercise(context, _store),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  /// «Записать результат»: «20», «3×15», «40 кг» — за сегодня.
  Future<void> _addResult(AppLocalizations l10n, Exercise e) async {
    final value = await askText(
      context,
      title: e.name,
      hint: l10n.exerciseResultHint,
    );
    if (value == null) return;
    widget.store.addResult(e.id, dayKey(DateTime.now()), value);
  }

  Widget _tile(AppLocalizations l10n, Exercise e) {
    final details = [
      if (e.results.isNotEmpty) '📈 ${exerciseProgress(e)}',
      if (e.tags.isNotEmpty) exerciseTagsLine(e),
      if (e.description.isNotEmpty) e.description,
    ];
    return ListTile(
      key: Key('exercise_${e.name}'),
      leading: const Icon(Icons.fitness_center),
      title: Text(e.name),
      subtitle: details.isEmpty
          ? null
          : Text(
              details.join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
      onTap: () => _show(l10n, e),
      trailing: PopupMenuButton<String>(
        key: Key('exercise_menu_${e.name}'),
        onSelected: (v) => switch (v) {
          'edit' => _edit(e),
          'result' => _addResult(l10n, e),
          _ => _delete(l10n, e),
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
          PopupMenuItem(
            key: const Key('exercise_result'),
            value: 'result',
            child: Text(l10n.exerciseAddResult),
          ),
          PopupMenuItem(
            key: const Key('exercise_delete'),
            value: 'delete',
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  /// Карточка: описание, теги, рутины с этим упражнением.
  Future<void> _show(AppLocalizations l10n, Exercise e) async {
    final inRoutines = [
      for (final r in widget.routines?.routines ?? const [])
        if (r.exerciseIds.contains(e.id)) r.title,
    ];
    final action = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        key: const Key('exercise_card'),
        title: Text(e.name),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (e.description.isNotEmpty) Text(e.description),
              if (e.results.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.exerciseResults,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                for (final r in e.results.reversed.take(10))
                  Text('${r.day}: ${r.value}'),
              ],
              if (e.tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  exerciseTagsLine(e),
                  style: TextStyle(color: Theme.of(dialog).colorScheme.primary),
                ),
              ],
              if (inRoutines.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.exerciseInRoutines(inRoutines.join(', ')),
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, 'delete'),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.delete),
          ),
          TextButton(
            key: const Key('exercise_card_result'),
            onPressed: () => Navigator.pop(dialog, 'result'),
            child: Text(l10n.exerciseAddResult),
          ),
          TextButton(
            key: const Key('exercise_card_edit'),
            onPressed: () => Navigator.pop(dialog, 'edit'),
            child: Text(l10n.edit),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'edit':
        await _edit(e);
      case 'result':
        await _addResult(l10n, e);
      case 'delete':
        await _delete(l10n, e);
    }
  }

  Future<void> _edit(Exercise e) async {
    final result = await showExerciseDialog(
      context,
      exercise: e,
      knownTags: _store.allTags,
    );
    if (result == null) return;
    final (name, description, tags) = result;
    _store.update(e.copyWith(name: name, description: description, tags: tags));
  }

  Future<void> _delete(AppLocalizations l10n, Exercise e) async {
    if (!await confirmDelete(
      context,
      title: l10n.exerciseDeleteTitle,
      message: l10n.exerciseDeleteMessage,
    )) {
      return;
    }
    _store.delete(e.id);
    widget.routines?.dropExercise(e.id);
  }
}
