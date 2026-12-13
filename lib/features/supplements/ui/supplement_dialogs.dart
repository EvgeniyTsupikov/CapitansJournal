// lib/features/supplements/ui/supplement_dialogs.dart
//
// Окна справочника БАДов: название категории; вещество — название, другие
// названия (через запятую), доза по умолчанию и единица, категория,
// «Удалить»; порядок категорий.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/supplements/models/supplement.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// Единицы-подсказки под полем «Единица».
const List<String> supplementUnits = [
  'мг',
  'г',
  'мкг',
  'мл',
  'МЕ',
  'шт',
  'капс',
  'таб',
  'кап',
];

/// Название категории (новой или переименование); null — отмена.
Future<String?> showCategoryNameDialog(
  BuildContext context, {
  String initial = '',
}) => showDialog<String>(
  context: context,
  builder: (_) => _NameDialog(initial: initial),
);

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});

  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (_name.text.trim().isEmpty) return;
    Navigator.pop(context, _name.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(
        widget.initial.isEmpty
            ? l10n.supplementCategoryNew
            : l10n.supplementCategoryRename,
      ),
      content: TextField(
        key: const Key('supplement_category_name'),
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: l10n.supplementCategoryHint),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('supplement_category_save'),
          onPressed: _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// Что вернуло окно вещества.
sealed class SupplementEdit {
  const SupplementEdit();
}

class SupplementSaved extends SupplementEdit {
  const SupplementSaved({
    required this.categoryId,
    required this.name,
    required this.aliases,
    required this.dose,
    required this.unit,
  });

  final String categoryId;
  final String name;
  final List<String> aliases;
  final double? dose;
  final String unit;
}

class SupplementDeleted extends SupplementEdit {
  const SupplementDeleted();
}

/// Новое вещество ([supplement] = null) или правка; null — отмена.
Future<SupplementEdit?> showSupplementDialog(
  BuildContext context, {
  required List<SupplementCategory> categories,
  required String categoryId,
  Supplement? supplement,
}) => showDialog<SupplementEdit>(
  context: context,
  builder: (_) => _SupplementDialog(
    categories: categories,
    categoryId: categoryId,
    supplement: supplement,
  ),
);

class _SupplementDialog extends StatefulWidget {
  const _SupplementDialog({
    required this.categories,
    required this.categoryId,
    this.supplement,
  });

  final List<SupplementCategory> categories;
  final String categoryId;
  final Supplement? supplement;

  @override
  State<_SupplementDialog> createState() => _SupplementDialogState();
}

class _SupplementDialogState extends State<_SupplementDialog> {
  late final Supplement? _s = widget.supplement;
  late final TextEditingController _name = TextEditingController(
    text: _s?.name ?? '',
  );
  late final TextEditingController _aliases = TextEditingController(
    text: _s?.aliases.join(', ') ?? '',
  );
  late final TextEditingController _dose = TextEditingController(
    text: _s?.dose == null ? '' : formatDose(_s!.dose!),
  );
  late final TextEditingController _unit = TextEditingController(
    text: _s?.unit ?? '',
  );
  late String _categoryId = widget.categoryId;
  bool _badDose = false;

  @override
  void dispose() {
    _name.dispose();
    _aliases.dispose();
    _dose.dispose();
    _unit.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final doseText = _dose.text.trim().replaceAll(',', '.');
    final dose = doseText.isEmpty ? null : double.tryParse(doseText);
    if (doseText.isNotEmpty && (dose == null || dose < 0)) {
      setState(() => _badDose = true);
      return;
    }
    Navigator.pop(
      context,
      SupplementSaved(
        categoryId: _categoryId,
        name: name,
        aliases: _aliases.text
            .split(',')
            .map((a) => a.trim())
            .where((a) => a.isNotEmpty)
            .toList(),
        dose: dose,
        unit: _unit.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(_s == null ? l10n.supplementNew : l10n.supplementEdit),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('supplement_name'),
              controller: _name,
              autofocus: _s == null,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.supplementName,
                hintText: l10n.supplementNameHint,
              ),
            ),
            TextField(
              key: const Key('supplement_aliases'),
              controller: _aliases,
              decoration: InputDecoration(
                labelText: l10n.supplementAliases,
                helperText: l10n.supplementAliasesHint,
                helperMaxLines: 3,
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('supplement_dose'),
                    controller: _dose,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.supplementDose,
                      errorText: _badDose ? l10n.supplementBadDose : null,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    key: const Key('supplement_unit'),
                    controller: _unit,
                    decoration: InputDecoration(labelText: l10n.supplementUnit),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [
                for (final unit in supplementUnits)
                  ActionChip(
                    label: Text(unit),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => setState(() => _unit.text = unit),
                  ),
              ],
            ),
            if (widget.categories.length > 1)
              DropdownButtonFormField<String>(
                key: const Key('supplement_category'),
                initialValue: _categoryId,
                decoration: InputDecoration(labelText: l10n.supplementCategory),
                items: [
                  for (final c in widget.categories)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                onChanged: (v) =>
                    setState(() => _categoryId = v ?? _categoryId),
              ),
          ],
        ),
      ),
      actions: [
        if (_s != null)
          TextButton(
            key: const Key('supplement_delete'),
            onPressed: () => Navigator.pop(context, const SupplementDeleted()),
            child: Text(
              l10n.delete,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('supplement_save'),
          onPressed: _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// «Изменить порядок» категорий: перетащить или стрелки; null — отмена.
Future<List<SupplementCategory>?> showCategoryOrderDialog(
  BuildContext context,
  List<SupplementCategory> categories,
) {
  final l10n = AppLocalizations.of(context)!;
  var order = [...categories];
  return showDialog<List<SupplementCategory>>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setState) {
        void move(int from, int to) => setState(() {
          final item = order.removeAt(from);
          order.insert(to, item);
        });
        return AlertDialog(
          title: Text(l10n.supplementCategoryOrder),
          contentPadding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
          content: SizedBox(
            width: double.maxFinite,
            height: 56.0 * order.length + 40,
            child: Column(
              children: [
                Text(
                  l10n.supplementCategoryOrderHint,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                Expanded(
                  child: ReorderableListView.builder(
                    itemCount: order.length,
                    onReorderItem: move,
                    itemBuilder: (_, i) {
                      final c = order[i];
                      return ListTile(
                        key: Key('category_order_${c.name}'),
                        title: Text(c.name),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              key: Key('category_up_${c.name}'),
                              tooltip: l10n.moveUp,
                              icon: const Icon(Icons.arrow_upward),
                              onPressed: i == 0 ? null : () => move(i, i - 1),
                            ),
                            IconButton(
                              key: Key('category_down_${c.name}'),
                              tooltip: l10n.moveDown,
                              icon: const Icon(Icons.arrow_downward),
                              onPressed: i == order.length - 1
                                  ? null
                                  : () => move(i, i + 1),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: const Key('category_order_save'),
              onPressed: () => Navigator.pop(dialogContext, order),
              child: Text(l10n.save),
            ),
          ],
        );
      },
    ),
  );
}
