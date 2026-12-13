// lib/features/routines/ui/routine_dialogs.dart
//
// Окна рутин и «Потока»: ввод текста (папка, задача, комплекс), рутина
// (название и шаги), подтверждение удаления, выбор рутин и комплекса.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/exercises/data/exercises_store.dart';
import 'package:flutter_test_logger/features/exercises/ui/exercise_dialogs.dart';
import 'package:flutter_test_logger/features/routines/data/routines_store.dart';
import 'package:flutter_test_logger/features/routines/models/routine.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

// Контроллеры полей не закрываются вручную: окно ещё доигрывает
// анимацию закрытия и пользуется ими; их соберёт сборщик мусора.

/// Одна строка текста; null — отмена, пустое тоже считается отменой.
Future<String?> askText(
  BuildContext context, {
  required String title,
  String? hint,
  String initial = '',
}) async {
  final l10n = AppLocalizations.of(context)!;
  final controller = TextEditingController(text: initial);
  final result = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        key: const Key('ask_text_field'),
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: hint),
        onSubmitted: (v) => Navigator.pop(context, v.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('ask_text_save'),
          onPressed: () => Navigator.pop(context, controller.text.trim()),
          child: Text(l10n.save),
        ),
      ],
    ),
  );
  return result == null || result.isEmpty ? null : result;
}

/// Да / нет перед удалением.
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  String? message,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('confirm_delete'),
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Рутина из окна: название, шаги и упражнения каталога (id).
typedef RoutineDraft = (String, List<String>, List<String>);

/// Рутина: название, шаги (по строке на шаг) и, если передан каталог
/// [exercises], упражнения из него. null — отмена.
Future<RoutineDraft?> showRoutineDialog(
  BuildContext context, {
  Routine? routine,
  ExercisesStore? exercises,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final title = TextEditingController(text: routine?.title ?? '');
  final steps = TextEditingController(text: routine?.steps.join('\n') ?? '');
  final exerciseIds = <String>[
    for (final e
        in exercises?.byIds(routine?.exerciseIds ?? const []) ?? const [])
      e.id,
  ];
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(routine == null ? l10n.routineNew : l10n.routineEdit),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('routine_name'),
              controller: title,
              autofocus: routine == null,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.routineName),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('routine_steps'),
              controller: steps,
              minLines: 3,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.routineSteps,
                hintText: l10n.routineStepsHint,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
            ),
            if (exercises != null)
              StatefulBuilder(
                builder: (context, setState) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Text(
                      l10n.routineExercises,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final e in exercises.byIds(exerciseIds))
                          InputChip(
                            key: Key('routine_exercise_${e.name}'),
                            avatar: const Icon(Icons.fitness_center, size: 16),
                            label: Text(e.name),
                            onDeleted: () =>
                                setState(() => exerciseIds.remove(e.id)),
                          ),
                        ActionChip(
                          key: const Key('routine_add_exercise'),
                          avatar: const Icon(Icons.add, size: 16),
                          label: Text(l10n.routineAddExercise),
                          onPressed: () async {
                            final picked = await pickExercises(
                              context,
                              exercises,
                            );
                            setState(() {
                              for (final e in picked ?? const []) {
                                if (!exerciseIds.contains(e.id)) {
                                  exerciseIds.add(e.id);
                                }
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('routine_save'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.save),
        ),
      ],
    ),
  );
  final name = title.text.trim();
  final parsed = parseRoutineSteps(steps.text);
  if (ok != true) return null;
  // Без названия — первый шаг или «Без названия».
  final finalName = name.isNotEmpty
      ? name
      : (parsed.isNotEmpty ? parsed.first : l10n.untitled);
  // Упражнения без каталога не трогаются.
  return (
    finalName,
    parsed,
    exercises == null ? routine?.exerciseIds ?? const <String>[] : exerciseIds,
  );
}

/// Подпись рутины: шаги и упражнения через запятую.
String routineStepsLine(Routine routine, [ExercisesStore? exercises]) => [
  ...routine.steps,
  for (final e in exercises?.byIds(routine.exerciseIds) ?? const []) e.name,
].join(', ');

/// Выбор нескольких рутин (по папкам). null — отмена.
Future<List<Routine>?> pickRoutines(
  BuildContext context,
  RoutinesStore store,
) async {
  final l10n = AppLocalizations.of(context)!;
  final all = [
    for (final r in store.routinesIn(Routine.rootFolderId)) (r, ''),
    for (final f in _foldersByTree(store))
      for (final r in store.routinesIn(f.id)) (r, store.folderPath(f.id)),
  ];
  if (all.isEmpty) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.flowNoRoutines)));
    return null;
  }
  final chosen = <String>{};
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(l10n.flowPickRoutines),
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final (r, path) in all)
                CheckboxListTile(
                  key: Key('pick_routine_${r.title}'),
                  value: chosen.contains(r.id),
                  title: Text(r.title),
                  subtitle: path.isEmpty && r.steps.isEmpty
                      ? null
                      : Text(
                          [
                            if (path.isNotEmpty) path,
                            routineStepsLine(r),
                          ].where((s) => s.isNotEmpty).join(' · '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                  onChanged: (v) => setState(
                    () => v == true ? chosen.add(r.id) : chosen.remove(r.id),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('pick_routines_ok'),
            onPressed: chosen.isEmpty
                ? null
                : () => Navigator.pop(context, true),
            child: Text(l10n.add),
          ),
        ],
      ),
    ),
  );
  if (ok != true) return null;
  return [
    for (final (r, _) in all)
      if (chosen.contains(r.id)) r,
  ];
}

/// Выбор комплекса. null — отмена.
Future<RoutineComplex?> pickComplex(
  BuildContext context,
  RoutinesStore store,
) async {
  final l10n = AppLocalizations.of(context)!;
  if (store.complexes.isEmpty) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.flowNoComplexes)));
    return null;
  }
  return showDialog<RoutineComplex>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(l10n.flowPickComplex),
      children: [
        for (final c in store.complexes)
          ListTile(
            key: Key('pick_complex_${c.name}'),
            leading: const Icon(Icons.playlist_play),
            title: Text(c.name),
            subtitle: Text(
              store.routinesOf(c).map((r) => r.title).join(' → '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => Navigator.pop(context, c),
          ),
      ],
    ),
  );
}

/// Папки по дереву: папка, затем вложенные.
List<RoutineFolder> _foldersByTree(RoutinesStore store) {
  final result = <RoutineFolder>[];
  final seen = <String>{};
  void walk(String? parent) {
    for (final f in store.foldersIn(parent)) {
      if (!seen.add(f.id)) continue;
      result.add(f);
      walk(f.id);
    }
  }

  walk(null);
  return result;
}
