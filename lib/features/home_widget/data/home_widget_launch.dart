// lib/features/home_widget/data/home_widget_launch.dart
//
// Виджет «Введите заметку…» на главном экране Android. Нажатие открывает
// ссылку `captainsjournal://new-note`; здесь — её распознавание, подписка
// на нажатия и запрос «Добавить виджет?». Android-часть:
// android/app/src/main/kotlin/.../NoteInputWidgetProvider.kt.

import 'dart:async';
import 'dart:io' show Platform;

import 'package:home_widget/home_widget.dart';

/// Класс виджета в Android-коде (пакет — namespace, а не applicationId).
const String noteInputWidgetProvider =
    'com.example.flutter_test_logger.NoteInputWidgetProvider';

/// Ссылка, которую открывает виджет «поле ввода» на главном экране.
bool isNewNoteUri(Uri? uri) =>
    uri != null && uri.scheme == 'captainsjournal' && uri.host == 'new-note';

/// Приложение запущено нажатием на виджет.
Future<bool> launchedFromNoteWidget() async {
  if (!Platform.isAndroid) return false;
  try {
    return isNewNoteUri(await HomeWidget.initiallyLaunchedFromHomeWidget());
  } catch (_) {
    // Нет плагина (например, в тестах) — виджет просто не используется.
    return false;
  }
}

/// Нажатия на виджет, когда приложение уже запущено.
StreamSubscription<Uri?>? listenNoteWidgetClicks(void Function() onNewNote) {
  if (!Platform.isAndroid) return null;
  try {
    return HomeWidget.widgetClicked.listen((uri) {
      if (isNewNoteUri(uri)) onNewNote();
    });
  } catch (_) {
    return null;
  }
}

/// Системное окно «Добавить виджет?» (Android 8+, если лаунчер умеет).
/// false — не поддерживается, надо подсказать, как добавить вручную.
Future<bool> requestPinNoteWidget() async {
  try {
    final supported = await HomeWidget.isRequestPinWidgetSupported() ?? false;
    if (!supported) return false;
    await HomeWidget.requestPinWidget(qualifiedAndroidName: noteInputWidgetProvider);
    return true;
  } catch (_) {
    return false;
  }
}
