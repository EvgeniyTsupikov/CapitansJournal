// lib/features/settings/ui/archive_counters_page.dart
//
// Настройки → Интерфейс → «Счётчики в архиве»: какие числа показывать у
// года и месяца (месяцы, дни, записи) и в каком порядке. Каждое изменение
// сразу сохраняется.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/archive/data/archive_counters.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// Название счётчика.
String archiveCounterName(AppLocalizations l10n, ArchiveCounter c) =>
    switch (c) {
      ArchiveCounter.months => l10n.archiveCounterMonths,
      ArchiveCounter.days => l10n.archiveCounterDays,
      ArchiveCounter.notes => l10n.archiveCounterNotes,
    };

/// Видимые счётчики строкой: «Месяцы, дни, записи».
String archiveCountersSummary(
  AppLocalizations l10n,
  ArchiveCounterSettings settings,
) {
  final names = [for (final c in settings.visible) archiveCounterName(l10n, c)];
  if (names.isEmpty) return l10n.archiveCountersNone;
  return [
    names.first,
    for (final n in names.skip(1)) n.toLowerCase(),
  ].join(', ');
}

class ArchiveCountersPage extends StatefulWidget {
  const ArchiveCountersPage({super.key});

  @override
  State<ArchiveCountersPage> createState() => _ArchiveCountersPageState();
}

class _ArchiveCountersPageState extends State<ArchiveCountersPage> {
  ArchiveCounterSettings _settings = ArchiveCounterSettings();

  @override
  void initState() {
    super.initState();
    ArchiveCounterSettings.load().then((value) {
      if (mounted) setState(() => _settings = value);
    });
  }

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      final item = _settings.order.removeAt(oldIndex);
      _settings.order.insert(newIndex, item);
    });
    _settings.save();
  }

  void _setVisible(ArchiveCounter c, bool visible) {
    setState(() {
      if (visible) {
        _settings.hidden.remove(c);
      } else {
        _settings.hidden.add(c);
      }
    });
    _settings.save();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.archiveCounters)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              l10n.archiveCountersHint,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          Expanded(
            child: ReorderableListView.builder(
              itemCount: _settings.order.length,
              onReorderItem: _reorder,
              itemBuilder: (context, index) {
                final c = _settings.order[index];
                return ListTile(
                  key: ValueKey('archive_counter_${c.name}'),
                  title: Text(archiveCounterName(l10n, c)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        key: ValueKey('archive_counter_switch_${c.name}'),
                        value: !_settings.hidden.contains(c),
                        onChanged: (value) => _setVisible(c, value),
                      ),
                      const SizedBox(width: 5),
                      const Icon(Icons.drag_handle),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
