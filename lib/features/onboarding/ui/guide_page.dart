// lib/features/onboarding/ui/guide_page.dart
//
// Гайд «Как это работает»: жесты и подсказки («Поток», порядок вкладок,
// квесты). Открывается один раз после приветствия при первом запуске и
// всегда — из настроек («Интерфейс» → «Как это работает»).

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/flow/ui/flow_day_edge.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

const String guideShownKey = 'guide_shown';

/// Показывает гайд, если он ещё не показывался (после приветствия).
Future<void> showGuideOnFirstLaunch(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(guideShownKey) ?? false) return;
  await prefs.setBool(guideShownKey, true);
  if (!context.mounted) return;
  await Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const GuidePage()));
}

class GuidePage extends StatelessWidget {
  const GuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final today = DateTime.now();
    Widget section(String title, String text, {Widget? demo}) => Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(text),
          if (demo != null) ...[const SizedBox(height: 8), demo],
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.guideTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          section(
            l10n.guideFlowTitle,
            l10n.guideFlowText,
            demo: Card(
              child: Column(
                children: [
                  FlowDayEdge(
                    key: const Key('guide_prev_edge'),
                    day: DateTime(today.year, today.month, today.day - 1),
                    next: false,
                  ),
                  const Divider(),
                  FlowDayEdge(
                    key: const Key('guide_next_edge'),
                    day: DateTime(today.year, today.month, today.day + 1),
                    next: true,
                  ),
                ],
              ),
            ),
          ),
          section(l10n.guideTabsTitle, l10n.guideTabsText),
          section(l10n.guideQuestsTitle, l10n.guideQuestsText),
          FilledButton(
            key: const Key('guide_close'),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }
}
