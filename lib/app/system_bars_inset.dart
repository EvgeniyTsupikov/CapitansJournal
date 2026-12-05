// lib/app/system_bars_inset.dart
//
// Отступ от системной панели навигации для всех экранов сразу.
//
// На Android 15+ приложение рисуется под системными панелями (edge-to-edge),
// и низ экрана — последняя кнопка списка, поле, подсказка — может уйти под
// панель кнопок «Назад / Домой / Недавние» и не прокручиваться выше.
// Чтобы не помнить об этом на каждом экране, весь навигатор приложения
// обёрнут в SafeArea по низу и бокам; полоса под панелью закрашивается
// цветом фона. Верх не трогаем: его уже учитывает AppBar.
// Клавиатура на это не влияет: когда она открыта, нижний отступ равен 0,
// а место под неё освобождает Scaffold.

import 'package:material_ui/material_ui.dart';

class SystemBarsInset extends StatelessWidget {
  const SystemBarsInset({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(top: false, child: child),
    );
  }
}
