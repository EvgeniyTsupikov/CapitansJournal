// test/features/security/app_lock_test.dart
//
// Блокировка в приложении: при запуске — экран ПИН-кода, записи не
// видны; «Назад» его не закрывает; неверный ПИН — сообщение; верный —
// главный экран. Возврат из фона блокирует, выбор файла — нет.
// «Быстрая запись» с виджета без ПИН-кода. «Забыли ПИН-код?» — код
// восстановления и новый ПИН. Настройки: включить, сменить, выключить.
// Отпечаток/лицо — по желанию: окно само на экране блокировки, ПИН-код
// остаётся запасным; без настройки окно не открывается.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/app/app.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';
import 'package:flutter_test_logger/features/security/data/app_lock.dart';
import 'package:flutter_test_logger/features/security/data/app_lock_store.dart';
import 'package:flutter_test_logger/features/security/data/biometric_auth.dart';
import 'package:flutter_test_logger/features/security/ui/lock_page.dart';
import 'package:flutter_test_logger/features/security/ui/security_settings_page.dart';

import '../../helpers/in_memory_notes.dart';
import '../../helpers/localized_app.dart';

Future<void> _type(WidgetTester tester, String pin, {bool ok = false}) async {
  for (final d in pin.split('')) {
    await tester.tap(find.byKey(Key('pin_key_$d')));
    await tester.pump();
  }
  if (ok) await tester.tap(find.byKey(const Key('pin_ok')));
  await tester.pumpAndSettle();
}

Future<void> _lifecycle(
  WidgetTester tester,
  List<AppLifecycleState> states,
) async {
  for (final s in states) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
  await tester.pumpAndSettle();
}

const _toBackground = [
  AppLifecycleState.inactive,
  AppLifecycleState.hidden,
  AppLifecycleState.paused,
];
const _toForeground = [
  AppLifecycleState.hidden,
  AppLifecycleState.inactive,
  AppLifecycleState.resumed,
];

/// Отпечаток/лицо в тестах: заданный ответ и счётчик окон.
class _FakeBiometrics extends BiometricAuth {
  _FakeBiometrics({
    this.available = true,
    this.result = BiometricResult.success,
  });

  bool available;
  BiometricResult result;
  int prompts = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<BiometricResult> authenticate({
    required String reason,
    required String title,
    required String cancel,
  }) async {
    prompts++;
    return result;
  }
}

void main() {
  useInMemoryNotes();

  late String recoveryCode;

  /// Приложение с включённой блокировкой (ПИН 1234).
  Future<void> startLocked(
    WidgetTester tester, {
    _FakeBiometrics? biometrics,
    bool biometric = false,
  }) async {
    SharedPreferences.setMockInitialValues({'welcome_shown': true});
    AppLockStore.iterations = 10;
    AppLock.resetForTests(biometrics: biometrics ?? _FakeBiometrics());
    if (biometric) await AppLock.instance.store.setBiometric(true);
    recoveryCode = (await AppLock.instance.store.setPin(
      '1234',
      newRecovery: true,
    ))!;
    await AppLock.instance.load();
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();
  }

  tearDown(() => AppLock.resetForTests());

  testWidgets('starts locked; Back does not reveal notes; PIN unlocks', (
    tester,
  ) async {
    await startLocked(tester);
    expect(find.byType(LockPage), findsOneWidget);
    expect(find.text('Введите ПИН-код'), findsOneWidget);
    // Главный экран под блокировкой не виден.
    expect(find.byType(AppBar).hitTestable(), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LockPage), findsOneWidget);

    await _type(tester, '9999');
    expect(find.byKey(const Key('pin_message')), findsOneWidget);
    expect(find.textContaining('Осталось попыток: 4'), findsOneWidget);
    expect(find.byType(LockPage), findsOneWidget);

    await _type(tester, '1234');
    expect(find.byType(LockPage), findsNothing);
    expect(AppLock.instance.locked.value, isFalse);
    expect(find.byType(AppBar).hitTestable(), findsOneWidget);
  });

  testWidgets('returning from background locks; a file picker does not', (
    tester,
  ) async {
    await startLocked(tester);
    await _type(tester, '1234');
    expect(find.byType(LockPage), findsNothing);

    // Выбор файла: приложение уходит в фон и возвращается — без ПИН-кода.
    // Результат выбора приходит раньше, чем приложение снова активно.
    await _lifecycle(tester, _toBackground);
    await AppLock.instance.whileAway(() async => 'файл');
    await _lifecycle(tester, _toForeground);
    expect(find.byType(LockPage), findsNothing);

    // Обычный выход из приложения — блокировка («сразу» по умолчанию).
    await _lifecycle(tester, _toBackground);
    await _lifecycle(tester, _toForeground);
    expect(find.byType(LockPage), findsOneWidget);
    await _type(tester, '1234');

    // «Через 5 минут»: короткий выход не блокирует.
    await AppLock.instance.setTimeoutSeconds(300);
    await _lifecycle(tester, _toBackground);
    await _lifecycle(tester, _toForeground);
    expect(find.byType(LockPage), findsNothing);
  });

  testWidgets('widget tap while locked opens a quick note without the PIN', (
    tester,
  ) async {
    await startLocked(tester);
    expect(AppLock.instance.requestQuickNote(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Быстрая запись'), findsOneWidget);
    expect(find.byType(AppBar).hitTestable(), findsNothing);

    await tester.enterText(
      find.byKey(const Key('quick_note_input')),
      'Запись с виджета',
    );
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('quick_note_save')));
      for (var i = 0; i < 50 && AppLock.instance.quickNote.value; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
    // Сохранено, снова экран ПИН-кода; записи по-прежнему не видны.
    expect(find.text('Введите ПИН-код'), findsOneWidget);
    expect(find.byType(LockPage), findsOneWidget);
    final saved = await tester.runAsync(
      () => NotesRepository.instance.loadAll(),
    );
    expect(saved!.map((n) => n.text), contains('Запись с виджета'));

    await _type(tester, '1234');
    expect(find.text('Запись с виджета'), findsOneWidget);
  });

  testWidgets('forgot PIN: recovery code sets a new PIN', (tester) async {
    await startLocked(tester);
    await tester.tap(find.byKey(const Key('pin_forgot')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('recovery_input')),
      recoveryCode.toLowerCase(),
    );
    await tester.tap(find.byKey(const Key('recovery_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Придумайте ПИН-код'), findsOneWidget);
    await _type(tester, '5678', ok: true);
    expect(find.text('Повторите ПИН-код'), findsOneWidget);
    await _type(tester, '5678');
    expect(find.byType(LockPage), findsNothing);
    expect(await AppLock.instance.store.checkPin('5678'), isA<PinAccepted>());
  });

  testWidgets('settings: turn on, change PIN, turn off', (tester) async {
    SharedPreferences.setMockInitialValues({});
    AppLockStore.iterations = 10;
    AppLock.resetForTests();
    await tester.pumpWidget(localizedApp(const SecuritySettingsPage()));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app_lock_change')), findsNothing);

    // Включить: ПИН, повтор (сначала не совпал), код восстановления.
    await tester.tap(find.byKey(const Key('app_lock_switch')));
    await tester.pumpAndSettle();
    await _type(tester, '1111', ok: true);
    await _type(tester, '2222');
    expect(find.text("The PINs don't match — try again"), findsOneWidget);
    await _type(tester, '1111', ok: true);
    await _type(tester, '1111');
    expect(find.byKey(const Key('recovery_code')), findsOneWidget);
    // «Готово» — только после «Я записал код».
    await tester.tap(find.byKey(const Key('recovery_code_done')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('recovery_code')), findsOneWidget);
    await tester.tap(find.byKey(const Key('recovery_code_saved')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('recovery_code_done')));
    await tester.pumpAndSettle();
    expect(AppLock.instance.enabled, isTrue);
    expect(await AppLock.instance.store.checkPin('1111'), isA<PinAccepted>());

    // «Блокировать»: через 15 минут.
    await tester.tap(find.byKey(const Key('app_lock_timeout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('lock_timeout_900')));
    await tester.pumpAndSettle();
    expect(AppLock.instance.timeoutSeconds, 900);
    expect(find.text('After 15 minutes in background'), findsOneWidget);

    // Сменить: текущий, новый, повтор.
    await tester.tap(find.byKey(const Key('app_lock_change')));
    await tester.pumpAndSettle();
    await _type(tester, '1111');
    await _type(tester, '24680', ok: true);
    await _type(tester, '24680');
    expect(find.text('PIN changed'), findsOneWidget);
    expect(await AppLock.instance.store.checkPin('24680'), isA<PinAccepted>());

    // Выключить — только с ПИН-кодом.
    await tester.tap(find.byKey(const Key('app_lock_switch')));
    await tester.pumpAndSettle();
    await _type(tester, '24680');
    expect(AppLock.instance.enabled, isFalse);
    expect(await AppLock.instance.store.isEnabled(), isFalse);
    expect(find.byKey(const Key('app_lock_change')), findsNothing);
  });

  testWidgets('fingerprint is optional: off by default, no prompt', (
    tester,
  ) async {
    final bio = _FakeBiometrics();
    await startLocked(tester, biometrics: bio);
    expect(bio.prompts, 0);
    expect(find.byKey(const Key('biometric_button')), findsNothing);
    expect(find.byType(LockPage), findsOneWidget);
  });

  testWidgets('fingerprint unlocks by itself when turned on', (tester) async {
    final bio = _FakeBiometrics();
    await startLocked(tester, biometrics: bio, biometric: true);
    expect(bio.prompts, 1);
    expect(find.byType(LockPage), findsNothing);
    expect(find.byType(AppBar).hitTestable(), findsOneWidget);

    // Возврат из фона — снова окно отпечатка.
    await _lifecycle(tester, _toBackground);
    await _lifecycle(tester, _toForeground);
    expect(bio.prompts, 2);
    expect(find.byType(LockPage), findsNothing);
  });

  testWidgets('a cancelled fingerprint leaves the PIN as a fallback', (
    tester,
  ) async {
    final bio = _FakeBiometrics(result: BiometricResult.failed);
    await startLocked(tester, biometrics: bio, biometric: true);
    expect(bio.prompts, 1);
    expect(find.byType(LockPage), findsOneWidget);

    await tester.tap(find.byKey(const Key('biometric_button')));
    await tester.pumpAndSettle();
    expect(bio.prompts, 2);
    expect(find.byType(LockPage), findsOneWidget);

    await _type(tester, '1234');
    expect(find.byType(LockPage), findsNothing);
  });

  testWidgets('settings: fingerprint needs a successful check to turn on', (
    tester,
  ) async {
    final bio = _FakeBiometrics(result: BiometricResult.failed);
    await startLocked(tester, biometrics: bio);
    await _type(tester, '1234');
    await tester.pumpWidget(localizedApp(const SecuritySettingsPage()));
    await tester.pumpAndSettle();

    final tile = find.byKey(const Key('app_lock_biometric'));
    expect(tile, findsOneWidget);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(AppLock.instance.biometricEnabled, isFalse);

    bio.result = BiometricResult.success;
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(AppLock.instance.biometricEnabled, isTrue);
    expect(await AppLock.instance.store.biometric(), isTrue);

    // Выключить ПИН-код — выключается и отпечаток.
    await tester.tap(find.byKey(const Key('app_lock_switch')));
    await tester.pumpAndSettle();
    await _type(tester, '1234');
    expect(AppLock.instance.biometricEnabled, isFalse);
    expect(await AppLock.instance.store.biometric(), isFalse);
  });

  testWidgets('settings: no fingerprint on the phone — the switch is off', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    AppLockStore.iterations = 10;
    AppLock.resetForTests(biometrics: _FakeBiometrics(available: false));
    await AppLock.instance.enable('1234');
    await tester.pumpWidget(localizedApp(const SecuritySettingsPage()));
    await tester.pumpAndSettle();
    expect(
      find.text('No fingerprint or face is set up on this phone'),
      findsOneWidget,
    );
    final tile = tester.widget<SwitchListTile>(
      find.byKey(const Key('app_lock_biometric')),
    );
    expect(tile.onChanged, isNull);
  });
}
