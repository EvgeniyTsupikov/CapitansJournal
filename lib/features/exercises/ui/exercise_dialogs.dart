// lib/features/exercises/ui/exercise_dialogs.dart
//
// Окна упражнений: правка (название, описание, теги — с подсказками из
// уже известных), карточка упражнения и выбор упражнений из каталога
// (с фильтром по тегу и кнопкой «Новое упражнение»).

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/exercises/data/exercises_store.dart';
import 'package:flutter_test_logger/features/exercises/models/exercise.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

// Контроллеры полей не закрываются вручную: окно ещё доигрывает
// анимацию закрытия и пользуется ими; их соберёт сборщик мусора.

/// Новое или изменённое упражнение: название, описание, теги.
/// null — отмена.
Future<(String, String, List<String>)?> showExerciseDialog(
  BuildContext context, {
  Exercise? exercise,
  List<String> knownTags = const [],
}) async {
  final l10n = AppLocalizations.of(context)!;
  final name = TextEditingController(text: exercise?.name ?? '');
  final description = TextEditingController(text: exercise?.description ?? '');
  final tags = TextEditingController(text: exercise?.tags.join(', ') ?? '');
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(exercise == null ? l10n.exerciseNew : l10n.exerciseEdit),
      content: SingleChildScrollView(
        child: StatefulBuilder(
          builder: (context, setState) {
            final chosen = {
              for (final t in parseExerciseTags(tags.text)) t.toLowerCase(),
            };
            final suggestions = [
              for (final t in knownTags)
                if (!chosen.contains(t.toLowerCase())) t,
            ];
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  key: const Key('exercise_name'),
                  controller: name,
                  autofocus: exercise == null,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: l10n.exerciseName),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('exercise_description'),
                  controller: description,
                  minLines: 2,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.exerciseDescription,
                    hintText: l10n.exerciseDescriptionHint,
                    alignLabelWithHint: true,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('exercise_tags'),
                  controller: tags,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l10n.exerciseTags,
                    hintText: l10n.exerciseTagsHint,
                  ),
                ),
                if (suggestions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final t in suggestions)
                        ActionChip(
                          key: Key('exercise_tag_suggest_$t'),
                          label: Text('#$t'),
                          onPressed: () => setState(() {
                            final current = parseExerciseTags(tags.text);
                            tags.text = [...current, t].join(', ');
                          }),
                        ),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('exercise_save'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.save),
        ),
      ],
    ),
  );
  if (ok != true) return null;
  final title = name.text.trim();
  return (
    title.isEmpty ? l10n.untitled : title,
    description.text.trim(),
    parseExerciseTags(tags.text),
  );
}

/// «Новое упражнение»: окно и запись в каталог. null — отмена.
Future<Exercise?> createExercise(
  BuildContext context,
  ExercisesStore store,
) async {
  final result = await showExerciseDialog(context, knownTags: store.allTags);
  if (result == null) return null;
  final (name, description, tags) = result;
  return store.add(name, description: description, tags: tags);
}

/// Теги строкой: «#спина #растяжка».
String exerciseTagsLine(Exercise e) => e.tags.map((t) => '#$t').join(' ');

/// Ряд фильтра по тегу: «Все» и теги каталога. [selected] null — «Все».
class ExerciseTagFilter extends StatelessWidget {
  const ExerciseTagFilter({
    super.key,
    required this.tags,
    required this.selected,
    required this.onSelected,
  });

  final List<String> tags;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          ChoiceChip(
            key: const Key('exercise_filter_all'),
            label: Text(l10n.exerciseAllTags),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final t in tags)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: ChoiceChip(
                key: Key('exercise_filter_$t'),
                label: Text('#$t'),
                selected: selected == t,
                onSelected: (_) => onSelected(selected == t ? null : t),
              ),
            ),
        ],
      ),
    );
  }
}

/// Выбор упражнений из каталога (несколько). Здесь же можно создать
/// новое — оно сразу отмечается. null — отмена.
Future<List<Exercise>?> pickExercises(
  BuildContext context,
  ExercisesStore store,
) async {
  final l10n = AppLocalizations.of(context)!;
  final chosen = <String>[];
  String? tag;
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setState) {
        final tags = store.allTags;
        if (tag != null && !tags.contains(tag)) tag = null;
        final list = store.withTag(tag);
        return AlertDialog(
          title: Text(l10n.exercisesPick),
          contentPadding: const EdgeInsets.only(top: 12),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (tags.isNotEmpty)
                  ExerciseTagFilter(
                    tags: tags,
                    selected: tag,
                    onSelected: (t) => setState(() => tag = t),
                  ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final e in list)
                        CheckboxListTile(
                          key: Key('pick_exercise_${e.name}'),
                          value: chosen.contains(e.id),
                          title: Text(e.name),
                          subtitle: e.tags.isEmpty
                              ? null
                              : Text(exerciseTagsLine(e)),
                          onChanged: (v) => setState(() {
                            v == true ? chosen.add(e.id) : chosen.remove(e.id);
                          }),
                        ),
                      ListTile(
                        key: const Key('pick_exercise_new'),
                        leading: const Icon(Icons.add),
                        title: Text(l10n.exerciseNew),
                        onTap: () async {
                          final created = await createExercise(
                            dialogContext,
                            store,
                          );
                          if (created != null) {
                            setState(() {
                              tag = null;
                              chosen.add(created.id);
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              key: const Key('pick_exercises_done'),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.add),
            ),
          ],
        );
      },
    ),
  );
  if (ok != true) return null;
  return store.byIds(chosen);
}
