// lib/features/notes/ui/app_title.dart
//
// Заголовок главного экрана: название приложения и, если включено
// (Настройки → Интерфейс), справа от него мелким серым — версия.

import 'package:material_ui/material_ui.dart';

class AppTitle extends StatelessWidget {
  const AppTitle({super.key, required this.title, this.version});

  final String title;

  /// Версия (`1.4.0-beta.2`) или null — не показывать.
  final String? version;

  @override
  Widget build(BuildContext context) {
    final v = version;
    if (v == null || v.isEmpty) return Text(title);
    final base = DefaultTextStyle.of(context).style;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: title),
          TextSpan(
            text: '  $v',
            style: TextStyle(
              fontSize: (base.fontSize ?? 22) * 0.55,
              color: Theme.of(context).hintColor,
            ),
          ),
        ],
      ),
      key: const Key('app_title'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
