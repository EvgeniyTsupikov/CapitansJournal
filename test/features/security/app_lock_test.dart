// test/features/security/app_lock_test.dart
//
// Блокировка в приложении: при запуске — экран ПИН-кода, записи не
// видны; «Назад» его не закрывает; неверный ПИН — сообщение; верный —
// главный экран. Возврат из фона блокирует, выбор файла — нет.
// «Быстрая запись» с виджета без ПИН-кода. «Забыли ПИН-код?» — код
// восстановления и новый ПИН. Настройки: включить, сменить, выключить.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/app/app.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';
import 'package:flutter_test_logger/features/security/data/app_lock.dart';
import 'package:flutter_test_logger/features/security/data/app_lock_store.dart';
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

Future<void> _lifecycle(WidgetTester tester, List<AppLifecycleState> states) async {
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

void main() {
  useInMemoryNotes();

  late String recoveryCode;

  /// Приложение с включённой блокировкой (ПИН 1234).
  Future<void> startLocked(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'welcome_shown': true});
    AppLockStore.iterations = 10;
    AppLock.resetForTests();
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
}
