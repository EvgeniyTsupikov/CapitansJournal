// lib/features/stats/ui/routine_stats_page.dart
//
// Статистика рутины: по пунктам «Потока», где она была (день планировался),
// и по отмеченным выполненными.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/flow/data/flow_store.dart';
import 'package:flutter_test_logger/features/routines/models/routine.dart';
import 'package:flutter_test_logger/features/stats/data/day_stats.dart';
import 'package:flutter_test_logger/features/stats/ui/day_stats_view.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class RoutineStatsPage extends StatefulWidget {
  const RoutineStatsPage({
    super.key,
    required this.routine,
    this.flow,
    this.now,
  });

  final Routine routine;

  /// «Поток»; по умолчанию загружается свой.
  final FlowStore? flow;
  final DateTime Function()? now;

  @override
  State<RoutineStatsPage> createState() => _RoutineStatsPageState();
}

class _RoutineStatsPageState extends State<RoutineStatsPage> {
  late final FlowStore _flow = widget.flow ?? FlowStore();
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _flow.load().then((_) {
      if (mounted) setState(() => _loaded = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mine = [
      for (final i in _flow.items)
        if (i.routineId == widget.routine.id) i,
    ];
    final stats = computeDayStats(
      active: {
        for (final i in mine)
          if (i.done) i.day,
      },
      planned: {for (final i in mine) i.day},
      today: (widget.now ?? DateTime.now)(),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.statsTitle}: ${widget.routine.title}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _loaded
            ? DayStatsView(stats: stats)
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
