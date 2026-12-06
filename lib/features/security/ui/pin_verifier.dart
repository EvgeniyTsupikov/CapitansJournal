// lib/features/security/ui/pin_verifier.dart
//
// Проверка ПИН-кода: заголовок, точки, панель, сообщение «Неверный
// ПИН-код, осталось попыток N» или «Повторите через 0:45» (с обратным
// отсчётом). Общий для экрана блокировки и для подтверждения в настройках
// (сменить ПИН, выключить блокировку).

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/security/data/app_lock.dart';
import 'package:flutter_test_logger/features/security/data/app_lock_store.dart';
import 'package:flutter_test_logger/features/security/ui/pin_pad.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// «0:45», «4:59», «59:00».
String formatWait(Duration d) {
  final seconds = d.inSeconds < 0 ? 0 : d.inSeconds;
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

class PinVerifier extends StatefulWidget {
  const PinVerifier({super.key, required this.title, required this.onAccepted});

  final String title;
  final VoidCallback onAccepted;

  @override
  State<PinVerifier> createState() => _PinVerifierState();
}

class _PinVerifierState extends State<PinVerifier> {
  AppLockStore get _store => AppLock.instance.store;

  int? _length;
  int? _attemptsLeft;
  DateTime? _blockedUntil;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final length = await _store.pinLength();
    final blocked = await _store.blockedUntil();
    if (!mounted) return;
    setState(() => _length = length);
    _setBlocked(blocked);
  }

  void _setBlocked(DateTime? until) {
    _ticker?.cancel();
    setState(() => _blockedUntil = until);
    if (until == null) return;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (DateTime.now().isAfter(until)) {
        _ticker?.cancel();
        setState(() {
          _blockedUntil = null;
          _attemptsLeft = null;
        });
      } else {
        setState(() {});
      }
    });
  }

  Future<void> _submit(String pin) async {
    final result = await _store.checkPin(pin);
    if (!mounted) return;
    switch (result) {
      case PinAccepted():
        widget.onAccepted();
      case PinRejected(:final attemptsLeft, :final blockedUntil):
        setState(() => _attemptsLeft = attemptsLeft);
        _setBlocked(blockedUntil);
      case PinBlocked(:final until):
        _setBlocked(until);
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final length = _length;
    final blocked = _blockedUntil;
    final error = Theme.of(context).colorScheme.error;
    final String? message = blocked != null
        ? l10n.pinBlocked(formatWait(blocked.difference(DateTime.now())))
        : _attemptsLeft != null
        ? l10n.pinWrong(_attemptsLeft!)
        : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
        SizedBox(
          height: 40,
          child: Center(
            child: message == null
                ? null
                : Text(
                    message,
                    key: const Key('pin_message'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: error),
                  ),
          ),
        ),
        if (length == null)
          const SizedBox(height: 320)
        else
          PinPad(length: length, enabled: blocked == null, onSubmit: _submit),
      ],
    );
  }
}

/// Подтверждение ПИН-кодом (в настройках): `true`, если введён верно.
class VerifyPinPage extends StatelessWidget {
  const VerifyPinPage({super.key});

  static Future<bool> confirm(BuildContext context) async =>
      await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const VerifyPinPage()),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: SingleChildScrollView(
          child: PinVerifier(
            title: l10n.pinEnterCurrent,
            onAccepted: () => Navigator.pop(context, true),
          ),
        ),
      ),
    );
  }
}
