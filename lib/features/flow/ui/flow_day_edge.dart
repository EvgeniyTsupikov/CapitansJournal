// lib/features/flow/ui/flow_day_edge.dart
//
// «Шапка» соседнего дня в «Потоке»: стрелка, подпись («Следующий день») и
// дата. Внизу списка — следующий день (нажатие или протяжка списка снизу
// вверх), вверху — предыдущий (протяжка сверху вниз). Тот же вид показан в
// гайде «Как это работает».

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/l10n/app_localizations.dart';

class FlowDayEdge extends StatelessWidget {
  const FlowDayEdge({
    super.key,
    required this.day,
    required this.next,
    this.onTap,
  });

  /// Соседний день, который показывается в шапке.
  final DateTime day;

  /// true — «Следующий день» (стрелка вверх), false — «Предыдущий».
  final bool next;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final date = DateFormat.MMMMEEEEd(l10n.localeName).format(day);
    final grey = Colors.grey.shade600;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, next ? 32 : 4, 16, next ? 16 : 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              next ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              color: grey,
            ),
            Text(
              next ? l10n.flowNextDay : l10n.flowPrevDay,
              style: TextStyle(fontSize: 12, color: grey),
            ),
            Text(date, style: Theme.of(context).textTheme.titleSmall),
          ],
        ),
      ),
    );
  }
}
