// lib/features/security/ui/security_settings_page.dart
//
// Настройки → «Безопасность»: вход по ПИН-коду (включить — придумать ПИН
// и записать код восстановления; выключить — ввести ПИН), по желанию —
// вход по отпечатку пальца или лицу (включить — приложить палец), сменить ПИН,
// «Блокировать» (сразу / через 1, 5, 15 минут в фоне), скрывать содержимое
// в недавних, новый код восстановления.

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/notes/data/database_encryption.dart';

import 'package:flutter_test_logger/features/security/data/app_lock.dart';
import 'package:flutter_test_logger/features/security/data/app_lock_store.dart';
import 'package:flutter_test_logger/features/security/data/biometric_auth.dart';
import 'package:flutter_test_logger/features/security/ui/pin_setup_page.dart';
import 'package:flutter_test_logger/features/security/ui/pin_verifier.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// «Сразу», «Через 1 минуту»…
String lockTimeoutLabel(AppLocalizations l10n, int seconds) =>
    switch (seconds) {
      0 => l10n.lockImmediately,
      60 => l10n.lockAfter1,
      300 => l10n.lockAfter5,
      _ => l10n.lockAfter15,
    };

class SecuritySettingsPage extends StatefulWidget {
  const SecuritySettingsPage({super.key});

  @override
  State<SecuritySettingsPage> createState() => _SecuritySettingsPageState();
}

class _SecuritySettingsPageState extends State<SecuritySettingsPage> {
  AppLock get _lock => AppLock.instance;

  /// Есть ли на телефоне отпечаток или лицо (null — ещё проверяем).
  bool? _biometricAvailable;

  /// Желаемое состояние шифрования (применится после перезапуска).
  bool _encryptWanted = false;

  @override
  void initState() {
    super.initState();
    _checkBiometric();
    SharedPreferences.getInstance().then((p) {
      final v = p.getBool(DatabaseEncryption.enabledKey) ?? false;
      if (mounted) setState(() => _encryptWanted = v);
    });
  }

  Future<void> _checkBiometric() async {
    final available = await _lock.biometrics.isAvailable();
    if (mounted) setState(() => _biometricAvailable = available);
  }

  /// Включить — только после удачной проверки: так видно, что работает.
  Future<void> _toggleBiometric(bool on) async {
    if (!on) {
      await _lock.setBiometric(false);
      if (mounted) setState(() {});
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final result = await _lock.checkBiometric(
      reason: l10n.biometricConfirm,
      title: l10n.biometric,
      cancel: l10n.cancel,
    );
    if (!mounted) return;
    switch (result) {
      case BiometricResult.success:
        await _lock.setBiometric(true);
        if (mounted) setState(() {});
      case BiometricResult.unavailable:
        setState(() => _biometricAvailable = false);
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.biometricUnavailable)),
        );
      case BiometricResult.failed:
        break;
    }
  }

  Future<void> _toggle(bool on) async {
    if (on) {
      final pin = await PinSetupPage.create(context);
      if (pin == null || !mounted) return;
      final code = await _lock.enable(pin);
      if (!mounted) return;
      setState(() {});
      await showRecoveryCode(context, code);
    } else {
      if (!await VerifyPinPage.confirm(context)) return;
      await _lock.disable();
      if (mounted) setState(() {});
    }
  }

  Future<void> _changePin() async {
    if (!await VerifyPinPage.confirm(context) || !mounted) return;
    final pin = await PinSetupPage.create(context);
    if (pin == null || !mounted) return;
    await _lock.changePin(pin);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.pinChanged)),
    );
  }

  Future<void> _newRecovery() async {
    if (!await VerifyPinPage.confirm(context) || !mounted) return;
    final code = await _lock.store.createRecoveryCode();
    if (mounted) await showRecoveryCode(context, code);
  }

  Future<void> _pickTimeout(AppLocalizations l10n) async {
    final seconds = await showDialog<int>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.lockAfter),
        children: [
          RadioGroup<int>(
            groupValue: _lock.timeoutSeconds,
            onChanged: (v) => Navigator.pop(dialogContext, v),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final option in lockTimeoutOptions)
                  RadioListTile<int>(
                    key: Key('lock_timeout_$option'),
                    value: option,
                    title: Text(lockTimeoutLabel(l10n, option)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (seconds == null) return;
    await _lock.setTimeoutSeconds(seconds);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final enabled = _lock.enabled;
    final grey = TextStyle(fontSize: 13, color: Colors.grey.shade600);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.security)),
      body: ListView(
        children: [
          SwitchListTile(
            key: const Key('app_lock_switch'),
            secondary: const Icon(Icons.pin_outlined),
            title: Text(l10n.appLock),
            subtitle: Text(l10n.appLockSubtitle),
            value: enabled,
            onChanged: _toggle,
          ),
          SwitchListTile(
            key: const Key('db_encryption_switch'),
            secondary: const Icon(Icons.enhanced_encryption_outlined),
            title: Text(l10n.dbEncryption),
            subtitle: Text(l10n.dbEncryptionSubtitle),
            value: _encryptWanted,
            onChanged: (v) async {
              final messenger = ScaffoldMessenger.of(context);
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool(DatabaseEncryption.enabledKey, v);
              if (!mounted) return;
              setState(() => _encryptWanted = v);
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.dbEncryptionRestart)),
              );
            },
          ),
          if (enabled) ...[
            if (_biometricAvailable != null)
              SwitchListTile(
                key: const Key('app_lock_biometric'),
                secondary: const Icon(Icons.fingerprint),
                title: Text(l10n.biometric),
                subtitle: Text(
                  _biometricAvailable!
                      ? l10n.biometricSubtitle
                      : l10n.biometricUnavailable,
                ),
                value: _lock.biometricEnabled,
                onChanged: _biometricAvailable! || _lock.biometricEnabled
                    ? _toggleBiometric
                    : null,
              ),
            ListTile(
              key: const Key('app_lock_change'),
              leading: const Icon(Icons.password),
              title: Text(l10n.pinChange),
              onTap: _changePin,
            ),
            ListTile(
              key: const Key('app_lock_timeout'),
              leading: const Icon(Icons.timer_outlined),
              title: Text(l10n.lockAfter),
              subtitle: Text(lockTimeoutLabel(l10n, _lock.timeoutSeconds)),
              onTap: () => _pickTimeout(l10n),
            ),
            SwitchListTile(
              key: const Key('app_lock_hide'),
              secondary: const Icon(Icons.visibility_off_outlined),
              title: Text(l10n.hideContent),
              subtitle: Text(l10n.hideContentSubtitle),
              value: _lock.hideContent,
              onChanged: (v) async {
                await _lock.setHideContent(v);
                if (mounted) setState(() {});
              },
            ),
            ListTile(
              key: const Key('app_lock_recovery'),
              leading: const Icon(Icons.key_outlined),
              title: Text(l10n.recoveryCodeNew),
              subtitle: Text(l10n.recoveryCodeNewSubtitle),
              onTap: _newRecovery,
            ),
          ],
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l10n.appLockNote, style: grey),
          ),
        ],
      ),
    );
  }
}
