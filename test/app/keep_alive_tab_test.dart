import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/app/keep_alive_tab.dart';

class _Counter extends StatefulWidget {
  const _Counter();
  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  static int created = 0;
  @override
  void initState() {
    super.initState();
    created++;
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

void main() {
  testWidgets('KeepAliveTab: вкладка не строится заново при возврате', (
    tester,
  ) async {
    _CounterState.created = 0;
    final controller = TabController(length: 2, vsync: tester);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: TabBarView(
          controller: controller,
          children: const [
            KeepAliveTab(key: ValueKey('a'), child: _Counter()),
            KeepAliveTab(key: ValueKey('b'), child: SizedBox()),
          ],
        ),
      ),
    );
    expect(_CounterState.created, 1);
    controller.index = 1;
    await tester.pumpAndSettle();
    controller.index = 0;
    await tester.pumpAndSettle();
    expect(_CounterState.created, 1);
  });
}
