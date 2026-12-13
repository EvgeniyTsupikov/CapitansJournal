// Гайд «Как это работает»: показывает шапки соседних дней и закрывается;
// при первом запуске открывается один раз.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/onboarding/ui/guide_page.dart';

import '../../helpers/localized_app.dart';

void main() {
  testWidgets('гайд: шапки соседних дней и кнопка «ОК»', (tester) async {
    await tester.pumpWidget(
      localizedApp(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const GuidePage()),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('guide_prev_edge')), findsOneWidget);
    expect(find.byKey(const Key('guide_next_edge')), findsOneWidget);
    expect(find.text('Previous day'), findsOneWidget);
    expect(find.text('Next day'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('guide_close')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('guide_close')));
    await tester.pumpAndSettle();
    expect(find.byType(GuidePage), findsNothing);
  });

  testWidgets('первый запуск: гайд открывается один раз', (tester) async {
    SharedPreferences.setMockInitialValues({});
    late BuildContext ctx;
    await tester.pumpWidget(
      localizedApp(
        Builder(
          builder: (context) {
            ctx = context;
            return const SizedBox();
          },
        ),
      ),
    );
    unawaited(showGuideOnFirstLaunch(ctx));
    await tester.pumpAndSettle();
    expect(find.byType(GuidePage), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('guide_close')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('guide_close')));
    await tester.pumpAndSettle();
    unawaited(showGuideOnFirstLaunch(ctx));
    await tester.pumpAndSettle();
    expect(find.byType(GuidePage), findsNothing);
  });
}
