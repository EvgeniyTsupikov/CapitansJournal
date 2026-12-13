// lib/features/notes/ui/launch_keyboard.dart
//
// Клавиатура при запуске: курсор в поле новой записи и клавиатура —
// при запуске (если включено в настройках или запуск с виджета) и при
// возврате приложения из фона. После возврата из настроек, меню или
// диалога клавиатура сама не открывается. Возврат из фона вкладку не
// меняет: клавиатура открывается, только если открыта вкладка с полем.
// Если клавиатуру закрыли кнопкой «Назад», повторные попытки её показать
// отменяются. При блокировке ПИН-кодом — то же после ввода ПИН-кода.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/app/route_observer.dart';
import 'package:flutter_test_logger/features/security/data/app_lock.dart';

/// Ключ настройки «Открывать клавиатуру при запуске».
const String keyboardOnLaunchKey = 'keyboard_on_launch';

/// Задержки повторного показа клавиатуры после запуска.
const List<Duration> keyboardRetryDelays = [
  Duration(milliseconds: 150),
  Duration(milliseconds: 400),
  Duration(milliseconds: 800),
  Duration(milliseconds: 1500),
];

/// Подмешивается к состоянию экрана с полем ввода:
/// `with WidgetsBindingObserver, RouteAware, LaunchKeyboard<…>`.
mixin LaunchKeyboard<T extends StatefulWidget>
    on State<T>, WidgetsBindingObserver, RouteAware {
  /// Фокус поля новой записи.
  FocusNode get inputFocus;

  /// Показать вкладку с полем ввода (если оно на другой вкладке).
  void showInputTab();

  /// Открыта ли сейчас вкладка с полем ввода.
  bool get inputTabShown;

  bool _pendingFocus = false;

  /// Номер текущей серии попыток показать клавиатуру. Увеличивается, когда
  /// пользователь закрыл клавиатуру, — старые попытки больше не срабатывают.
  int _keyboardRequest = 0;

  /// Высота клавиатуры при прошлом изменении размеров окна.
  double _keyboardInset = 0;

  /// Вызывать из build(): поле могло появиться только сейчас.
  void focusInputIfPending() {
    if (_pendingFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _focusIfPending());
    }
  }

  void initLaunchKeyboard() {
    WidgetsBinding.instance.addObserver(this);
    AppLock.instance.unlocks.addListener(_onUnlocked);
  }

  /// Ввели ПИН-код: как возврат из фона — клавиатура, если включена.
  void _onUnlocked() {
    if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
    keyboardOnLaunchEnabled().then((enabled) {
      if (mounted && enabled) openNewNoteInput(switchTab: false);
    });
  }

  void subscribeLaunchKeyboardRoute() {
    final route = ModalRoute.of(context);
    if (route != null) {
      routeObserver.unsubscribe(this);
      routeObserver.subscribe(this, route);
    }
  }

  void disposeLaunchKeyboard() {
    WidgetsBinding.instance.removeObserver(this);
    AppLock.instance.unlocks.removeListener(_onUnlocked);
    routeObserver.unsubscribe(this);
  }

  Future<bool> keyboardOnLaunchEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyboardOnLaunchKey) ?? false;
  }

  /// Поверх экрана открылись настройки, меню «⋯», диалог и т.п.
  /// Снимаем фокус с поля ввода, иначе при возврате Flutter вернёт его
  /// в поле и снова откроет клавиатуру.
  /// Ушли с вкладки «Записи»: фокус с поля снимается (клавиатура
  /// закрывается), запланированные повторы «показать клавиатуру»
  /// отменяются — иначе она всплывёт на другой вкладке.
  void leaveInputTab() {
    _pendingFocus = false;
    _keyboardRequest++;
    if (inputFocus.hasFocus) inputFocus.unfocus();
  }

  @override
  void didPushNext() {
    _pendingFocus = false;
    inputFocus.unfocus();
  }

  /// Вернулись на экран: клавиатуру сами не открываем.
  @override
  void didPopNext() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && inputFocus.hasFocus) inputFocus.unfocus();
    });
  }

  /// Приложение снова открыто (из фона): при включённой настройке —
  /// курсор в поле и клавиатура, если сверху нет других экранов и открыта
  /// вкладка с полем. Вкладку не переключаем — пользователь вернулся туда,
  /// где был.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    keyboardOnLaunchEnabled().then((enabled) {
      if (mounted && enabled) openNewNoteInput(switchTab: false);
    });
  }

  /// Клавиатура закрылась (например, кнопкой «Назад»): отменяем
  /// запланированные повторы, иначе она откроется снова.
  @override
  void didChangeMetrics() {
    final view = WidgetsBinding.instance.platformDispatcher.implicitView;
    if (view == null) return;
    final inset = view.viewInsets.bottom;
    if (_keyboardInset > 0 && inset == 0) _keyboardRequest++;
    _keyboardInset = inset;
  }

  /// Переходит к полю новой записи и открывает клавиатуру.
  /// [switchTab] = false — только если вкладка с полем уже открыта.
  void openNewNoteInput({bool switchTab = true}) {
    if (!mounted) return;
    if (switchTab) {
      showInputTab();
    } else if (!inputTabShown) {
      return;
    }
    if (inputFocus.hasFocus) {
      // На Android Flutter не снимает фокус, когда приложение уходит в фон,
      // а система при этом закрывает связь поля с клавиатурой. Поэтому после
      // возврата одной просьбы «показать клавиатуру» мало — Android её
      // игнорирует. Снимаем фокус и ставим заново через кадр: поле заново
      // подключается к клавиатуре, как при первом запуске.
      inputFocus.unfocus();
      _pendingFocus = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _focusIfPending());
      setState(() {});
      return;
    }
    _pendingFocus = true;
    _focusIfPending();
    if (_pendingFocus) setState(() {});
  }

  /// Поле ввода может появиться позже (вкладки строятся асинхронно),
  /// поэтому фокус ставится, как только оно оказалось на экране.
  void _focusIfPending() {
    if (!_pendingFocus || !mounted) return;
    if (inputFocus.context != null) {
      _pendingFocus = false;
      inputFocus.requestFocus();
      _showKeyboardWithRetries();
    }
  }

  /// При запуске Android игнорирует запрос клавиатуры, пока окно приложения
  /// не получило фокус: курсор уже стоит, а клавиатуры нет. Поэтому просьбу
  /// показать клавиатуру повторяем несколько раз в первые полторы секунды —
  /// если она уже открыта, повтор ничего не меняет.
  void _showKeyboardWithRetries() {
    final request = ++_keyboardRequest;
    for (final delay in keyboardRetryDelays) {
      Future<void>.delayed(delay, () {
        if (!mounted || !inputFocus.hasFocus) return;
        if (request != _keyboardRequest) return;
        SystemChannels.textInput.invokeMethod<void>('TextInput.show');
      });
    }
  }
}
