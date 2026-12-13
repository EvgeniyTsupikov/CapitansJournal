// lib/features/security/ui/lock_page.dart
//
// Экран блокировки: ввод ПИН-кода, по желанию — отпечаток пальца или лицо
// (окно открывается само, кнопка — открыть снова), «Забыли ПИН-код?» (код
// восстановления → новый ПИН) и «Быстрая запись» — после нажатия на виджет можно добавить
// запись без ПИН-кода; остальные записи при этом не видны.
// «Назад» сворачивает приложение.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/security/data/app_lock.dart';
import 'package:flutter_test_logger/features/security/data/app_lock_store.dart';
import 'package:flutter_test_logger/features/security/data/biometric_auth.dart';
import 'package:flutter_test_logger/features/security/data/secure_window.dart';
import 'package:flutter_test_logger/features/security/ui/pin_setup_page.dart';
import 'package:flutter_test_logger/features/security/ui/pin_verifier.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class LockPage extends StatefulWidget {
  const LockPage({super.key});

  @override
  State<LockPage> createState() => _LockPageState();
}

class _LockPageState extends State<LockPage> {
  AppLock get _lock => AppLock.instance;

  AppLifecycleListener? _resumeListener;

  @override
  void initState() {
    super.initState();
    // Окно отпечатка/лица — само, один раз, когда приложение на экране
    // (при запуске экран блокировки строится раньше).
    if (_lock.biometricEnabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _autoBiometric());
    }
  }

  void _autoBiometric() {
    if (!mounted || _lock.quickNote.value) return;
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == null || state == AppLifecycleState.resumed) {
      _biometric();
      return;
    }
    _resumeListener ??= AppLifecycleListener(
      onResume: () {
        _resumeListener?.dispose();
        _resumeListener = null;
        if (mounted && !_lock.quickNote.value) _biometric();
      },
    );
  }

  Future<void> _biometric() async {
    final l10n = AppLocalizations.of(context)!;
    final result = await _lock.checkBiometric(
      reason: l10n.biometricReason,
      title: l10n.appLock,
      cancel: l10n.biometricUsePin,
    );
    if (!mounted) return;
    if (result == BiometricResult.success && _lock.locked.value) {
      _lock.unlock();
    }
  }

  @override
  void dispose() {
    _resumeListener?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lock = _lock;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) moveAppToBack();
      },
      child: Scaffold(
        key: const Key('lock_page'),
        body: SafeArea(
          child: ValueListenableBuilder<bool>(
            valueListenable: lock.quickNote,
            builder: (context, quick, _) => quick
                ? const _QuickNote()
                : Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.lock_outline,
                            size: 40,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          PinVerifier(
                            title: l10n.pinEnter,
                            onAccepted: lock.unlock,
                          ),
                          if (lock.biometricEnabled)
                            TextButton.icon(
                              key: const Key('biometric_button'),
                              onPressed: _biometric,
                              icon: const Icon(Icons.fingerprint),
                              label: Text(l10n.biometricUnlock),
                            ),
                          const SizedBox(height: 8),
                          TextButton(
                            key: const Key('pin_forgot'),
                            onPressed: () => _forgot(context),
                            child: Text(l10n.pinForgot),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  /// Код восстановления → новый ПИН-код → вход.
  Future<void> _forgot(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const _RecoveryDialog(),
    );
    if (code == null || code.trim().isEmpty || !context.mounted) return;
    final result = await AppLock.instance.store.checkRecoveryCode(code);
    if (!context.mounted) return;
    switch (result) {
      case PinAccepted():
        final pin = await PinSetupPage.create(context);
        if (pin == null) return;
        await AppLock.instance.changePin(pin);
        AppLock.instance.unlock();
      case PinRejected(:final attemptsLeft, :final blockedUntil):
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              blockedUntil != null
                  ? l10n.pinBlocked(
                      formatWait(blockedUntil.difference(DateTime.now())),
                    )
                  : l10n.recoveryCodeWrong(attemptsLeft),
            ),
          ),
        );
      case PinBlocked(:final until):
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              l10n.pinBlocked(formatWait(until.difference(DateTime.now()))),
            ),
          ),
        );
    }
  }
}

class _RecoveryDialog extends StatefulWidget {
  const _RecoveryDialog();

  @override
  State<_RecoveryDialog> createState() => _RecoveryDialogState();
}

class _RecoveryDialogState extends State<_RecoveryDialog> {
  final TextEditingController _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.pinForgot),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.recoveryEnterHint),
          const SizedBox(height: 12),
          TextField(
            key: const Key('recovery_input'),
            controller: _code,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            enableSuggestions: false,
            decoration: const InputDecoration(hintText: 'XXXX-XXXX-XXXX'),
            onSubmitted: (v) => Navigator.pop(context, v),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('recovery_submit'),
          onPressed: () => Navigator.pop(context, _code.text),
          child: Text(l10n.recoveryCheck),
        ),
      ],
    );
  }
}

/// «Быстрая запись»: одно поле и «Сохранить»; записи не видны.
class _QuickNote extends StatefulWidget {
  const _QuickNote();

  @override
  State<_QuickNote> createState() => _QuickNoteState();
}

class _QuickNoteState extends State<_QuickNote> {
  final TextEditingController _text = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _text.text.trim();
    final saver = AppLock.instance.quickNoteSaver;
    if (text.isEmpty || saver == null || _saving) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    final saved = await saver(text);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!saved) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.storageError)));
      return;
    }
    _text.clear();
    messenger.showSnackBar(SnackBar(content: Text(l10n.quickNoteSaved)));
    AppLock.instance.quickNote.value = false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.quickNote, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            l10n.quickNoteHint,
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('quick_note_input'),
            controller: _text,
            autofocus: true,
            minLines: 3,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l10n.enterNoteText,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              TextButton(
                key: const Key('quick_note_unlock'),
                onPressed: () => AppLock.instance.quickNote.value = false,
                child: Text(l10n.quickNoteUnlock),
              ),
              const Spacer(),
              FilledButton.icon(
                key: const Key('quick_note_save'),
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.check),
                label: Text(l10n.save),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
