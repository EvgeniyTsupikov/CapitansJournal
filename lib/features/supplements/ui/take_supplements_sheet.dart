// lib/features/supplements/ui/take_supplements_sheet.dart
//
// Кнопка «Принял БАД» у поля ввода: отметить вещества из справочника,
// при желании поправить дозу — и в поле ввода вставляется текст вроде
// «Магний 400 мг, Глицин 1 шт». Запись отправляется как обычно; приём
// находится в её тексте.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/supplements/data/supplements_store.dart';
import 'package:flutter_test_logger/features/supplements/models/supplement.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// Текст для записи: «Магний 400 мг, Глицин» (без дозы — только название).
String intakeText(List<(Supplement, String)> picked) => picked
    .map((p) {
      final dose = p.$2.trim();
      if (dose.isEmpty) return p.$1.name;
      return '${p.$1.name} $dose ${p.$1.unit}'.trim();
    })
    .join(', ');

/// Окно выбора; возвращает текст для записи или null.
Future<String?> showTakeSupplementsSheet(
  BuildContext context,
  SupplementsStore store,
) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _TakeSheet(store: store),
);

class _TakeSheet extends StatefulWidget {
  const _TakeSheet({required this.store});

  final SupplementsStore store;

  @override
  State<_TakeSheet> createState() => _TakeSheetState();
}

class _TakeSheetState extends State<_TakeSheet> {
  final Set<String> _picked = {};
  late final Map<String, TextEditingController> _doses = {
    for (final s in widget.store.supplements)
      s.id: TextEditingController(
        text: s.dose == null ? '' : formatDose(s.dose!),
      ),
  };

  @override
  void dispose() {
    for (final c in _doses.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _insert() {
    final picked = [
      for (final s in widget.store.supplements)
        if (_picked.contains(s.id)) (s, _doses[s.id]!.text),
    ];
    if (picked.isEmpty) return;
    Navigator.pop(context, intakeText(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final store = widget.store;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                l10n.supplementTake,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final category in store.categories)
                    if (store.inCategory(category.id) case final items
                        when items.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: Text(
                          category.name,
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ),
                      for (final s in items)
                        CheckboxListTile(
                          key: Key('take_${s.name}'),
                          value: _picked.contains(s.id),
                          controlAffinity: ListTileControlAffinity.leading,
                          onChanged: (v) => setState(() {
                            if (v ?? false) {
                              _picked.add(s.id);
                            } else {
                              _picked.remove(s.id);
                            }
                          }),
                          title: Text(s.name),
                          secondary: SizedBox(
                            width: 110,
                            child: TextField(
                              key: Key('take_dose_${s.name}'),
                              controller: _doses[s.id],
                              textAlign: TextAlign.end,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              onChanged: (_) =>
                                  setState(() => _picked.add(s.id)),
                              decoration: InputDecoration(
                                isDense: true,
                                suffixText: s.unit,
                                hintText: '—',
                              ),
                            ),
                          ),
                        ),
                    ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                key: const Key('take_insert'),
                onPressed: _picked.isEmpty ? null : _insert,
                icon: const Icon(Icons.edit_note),
                label: Text(l10n.supplementInsert),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
