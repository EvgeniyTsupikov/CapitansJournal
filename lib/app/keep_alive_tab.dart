// lib/app/keep_alive_tab.dart
//
// Вкладка главного экрана, которая не уничтожается при уходе с неё: при
// возврате показывается готовое дерево (с прежней прокруткой), а не строится
// заново во время анимации перехода — отсюда плавность переключения.

import 'package:material_ui/material_ui.dart';

class KeepAliveTab extends StatefulWidget {
  const KeepAliveTab({super.key, required this.child});

  final Widget child;

  @override
  State<KeepAliveTab> createState() => _KeepAliveTabState();
}

class _KeepAliveTabState extends State<KeepAliveTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
