// lib/features/security/data/app_lock.dart
//
// Блокировка приложения ПИН-кодом.
//   - При запуске (если блокировка включена) сразу открыт экран
//     блокировки — содержимое не мелькает (см. [initialRoutes]).
//   - Приложение ушло в фон и вернулось через «Блокировать через» или
//     позже — экран блокировки поверх всего. Выбор файла, «Поделиться»,
//     ссылка в браузере ([whileAway]) — не считаются: вернувшись, человек
//     продолжает там, где был.
//   - Экран блокировки — верхний маршрут навигатора: «Назад» на нём
//     сворачивает приложение, а не открывает экран под ним; поле ввода под
//     ним теряет фокус, клавиатура закрывается.
//   - По желанию — вход по отпечатку пальца или лицу: окно открывается
//     само на экране блокировки, ПИН-код остаётся запасным.
//   - Нажатие на виджет при блокировке — «Быстрая запись»: поле для новой
//     записи без ПИН-кода, остальные записи не видны.
//   - После разблокировки [unlocks] увеличивается (после кадра) — экран
//     записей открывает клавиатуру, если так настроено.

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/security/data/app_lock_store.dart';
import 'package:flutter_test_logger/features/security/data/biometric_auth.dart';
import 'package:flutter_test_logger/features/security/data/secure_window.dart';
import 'package:flutter_test_logger/features/security/ui/lock_page.dart';

class AppLock with WidgetsBindingObserver {
  AppLock({AppLockStore? store, BiometricAuth? biometrics})
    : store = store ?? AppLockStore(),
      biometrics = biometrics ?? const BiometricAuth();

  static AppLock instance = AppLock();

  /// Новый экземпляр для теста (старый перестаёт следить за приложением).
  @visibleForTesting
  static void resetForTests({AppLockStore? store, BiometricAuth? biometrics}) {
    WidgetsBinding.instance.removeObserver(instance);
    instance = AppLock(store: store, biometrics: biometrics);
  }

  final AppLockStore store;
  final BiometricAuth biometrics;

  /// Навигатор приложения — экран блокировки открывается в нём.
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  bool _enabled = false;
  int _timeoutSeconds = 0;
  bool _hideContent = true;
  bool _biometric = false;
  bool _biometricPrompting = false;

  bool get enabled => _enabled;
  int get timeoutSeconds => _timeoutSeconds;
  bool get hideContent => _hideContent;

  /// Включён вход по отпечатку пальца или лицу.
  bool get biometricEnabled => _enabled && _biometric;

  /// Сейчас открыт экран блокировки.
  final ValueNotifier<bool> locked = ValueNotifier<bool>(false);

  /// На экране блокировки — «Быстрая запись» (нажали на виджет).
  final ValueNotifier<bool> quickNote = ValueNotifier<bool>(false);

  /// Счётчик разблокировок.
  final ValueNotifier<int> unlocks = ValueNotifier<int>(0);

  /// Сохраняет запись из «Быстрой записи»; задаёт экран записей.
  Future<bool> Function(String text)? quickNoteSaver;

  Route<void>? _route;
  DateTime? _hiddenAt;
  int _away = 0;
  bool _skipNextResume = false;
  bool _observing = false;

  /// Читает настройки; при включённой блокировке приложение откроется
  /// заблокированным.
  Future<void> load() async {
    _enabled = await store.isEnabled();
    _timeoutSeconds = await store.timeoutSeconds();
    _hideContent = await store.hideContent();
    _biometric = await store.biometric();
    locked.value = _enabled;
    await setSecureWindow(_enabled && _hideContent);
    if (!_observing) {
      WidgetsBinding.instance.addObserver(this);
      _observing = true;
    }
  }

  /// Первые маршруты навигатора: главный экран и, если заблокировано, —
  /// экран блокировки над ним.
  List<Route<dynamic>> initialRoutes(WidgetBuilder home) => [
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: Navigator.defaultRouteName),
      builder: home,
    ),
    if (locked.value) _newRoute(),
  ];

  Route<void> _newRoute() => _route = PageRouteBuilder<void>(
    settings: const RouteSettings(name: 'lock'),
    transitionDuration: Duration.zero,
    reverseTransitionDuration: const Duration(milliseconds: 150),
    pageBuilder: (_, _, _) => const LockPage(),
    transitionsBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );

  /// Открывает экран блокировки (если блокировка включена).
  void lock() {
    if (!_enabled) return;
    quickNote.value = false;
    locked.value = true;
    FocusManager.instance.primaryFocus?.unfocus();
    final route = _route;
    if (route != null && route.isActive) return;
    navigatorKey.currentState?.push(_newRoute());
  }

  /// Верный ПИН: убирает экран блокировки.
  void unlock() {
    locked.value = false;
    quickNote.value = false;
    final route = _route;
    _route = null;
    final navigator = navigatorKey.currentState;
    if (route != null && route.isActive && navigator != null) {
      if (route.isCurrent) {
        navigator.pop();
      } else {
        navigator.removeRoute(route);
      }
    }
    // После кадра: иначе экран под блокировкой сам снимет фокус с поля
    // (didPopNext) уже после того, как его поставили.
    WidgetsBinding.instance.addPostFrameCallback((_) => unlocks.value++);
  }

  /// Сразу, если не заблокировано; иначе — после разблокировки (после
  /// кадра). Окна, открытые при запуске (недописанная правка записи),
  /// ждут этого, чтобы не оказаться поверх экрана блокировки.
  Future<void> whenUnlocked() {
    if (!locked.value) return Future<void>.value();
    final done = Completer<void>();
    void listener() {
      unlocks.removeListener(listener);
      if (!done.isCompleted) done.complete();
    }

    unlocks.addListener(listener);
    return done.future;
  }

  /// Нажали на виджет: при блокировке — «Быстрая запись», true.
  /// Без блокировки — false, поле ввода открывает экран записей.
  bool requestQuickNote() {
    if (!locked.value) return false;
    quickNote.value = true;
    return true;
  }

  /// [action] уводит из приложения (выбор файла, «Поделиться», браузер):
  /// возврат из него не блокирует.
  Future<T> whileAway<T>(Future<T> Function() action) async {
    _away++;
    try {
      return await action();
    } finally {
      _away--;
      // Результат выбора файла приходит раньше, чем приложение снова
      // активно, — пропускаем ближайшее возвращение.
      final state = WidgetsBinding.instance.lifecycleState;
      if (state != null && state != AppLifecycleState.resumed) {
        _skipNextResume = true;
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _hiddenAt ??= DateTime.now();
      case AppLifecycleState.resumed:
        final hiddenAt = _hiddenAt;
        _hiddenAt = null;
        final skip = _skipNextResume || _away > 0;
        _skipNextResume = false;
        if (hiddenAt == null || skip || !_enabled || locked.value) return;
        final away = DateTime.now().difference(hiddenAt);
        if (away >= Duration(seconds: _timeoutSeconds)) lock();
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  /// Включает блокировку новым ПИН-кодом; возвращает код восстановления.
  Future<String> enable(String pin) async {
    final code = await store.setPin(pin, newRecovery: true);
    _enabled = true;
    await setSecureWindow(_hideContent);
    return code!;
  }

  /// Новый ПИН-код; код восстановления остаётся прежним.
  Future<void> changePin(String pin) async {
    await store.setPin(pin);
  }

  Future<void> disable() async {
    await store.disable();
    _enabled = false;
    _biometric = false;
    await setSecureWindow(false);
  }

  Future<void> setTimeoutSeconds(int seconds) async {
    _timeoutSeconds = seconds;
    await store.setTimeoutSeconds(seconds);
  }

  Future<void> setBiometric(bool value) async {
    _biometric = value;
    await store.setBiometric(value);
  }

  /// Системное окно отпечатка/лица. Окно не считается выходом из
  /// приложения ([whileAway]); два окна сразу не открываются.
  Future<BiometricResult> checkBiometric({
    required String reason,
    required String title,
    required String cancel,
  }) async {
    if (_biometricPrompting) return BiometricResult.failed;
    _biometricPrompting = true;
    try {
      return await whileAway(
        () => biometrics.authenticate(
          reason: reason,
          title: title,
          cancel: cancel,
        ),
      );
    } finally {
      _biometricPrompting = false;
    }
  }

  Future<void> setHideContent(bool value) async {
    _hideContent = value;
    await store.setHideContent(value);
    await setSecureWindow(_enabled && value);
  }
}
