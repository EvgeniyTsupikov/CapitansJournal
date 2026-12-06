// lib/features/security/ui/pin_setup_page.dart
//
// Новый ПИН-код: «Придумайте ПИН-код» (4–6 цифр, «OK»), затем «Повторите»;
// не совпали — заново. Возвращает ПИН (или null, если вышли).
// И окно с кодом восстановления: показывается один раз, закрыть можно,
// только отметив «Я записал код».

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/security/ui/pin_pad.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class PinSetupPage extends StatefulWidget {
  const PinSetupPage({super.key});

  static Future<String?> create(BuildContext context) =>
      Navigator.push<String>(
        context,
        MaterialPageRoute(builder: (_) => const PinSetupPage()),
      );

  @override
  State<PinSetupPage> createState() => _PinSetupPageState();
}

class _PinSetupPageState extends State<PinSetupPage> {
  String? _first;
  bool _mismatch = false;

  Future<void> _submit(String pin) async {
    final first = _first;
    if (first == null) {
      setState(() {
        _first = pin;
        _mismatch = false;
      });
    } else if (first == pin) {
      Navigator.pop(context, pin);
    } else {
      setState(() {
        _first = null;
        _mismatch = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final first = _first;
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                first == null ? l10n.pinCreate : l10n.pinRepeat,
                key: const Key('pin_setup_title'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(
                height: 40,
                child: Center(
                  child: Text(
                    _mismatch ? l10n.pinMismatch : l10n.pinCreateHint,
                    style: _mismatch
                        ? TextStyle(color: Theme.of(context).colorScheme.error)
                        : TextStyle(color: Colors.grey.shade600),
                  ),
                ),
              ),
              PinPad(
                key: ValueKey(first == null),
                length: first?.length,
                onSubmit: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Показывает код восстановления; закрыть — только отметив «Я записал».
Future<void> showRecoveryCode(BuildContext context, String code) =>
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _RecoveryCodeDialog(code: code),
    );

class _RecoveryCodeDialog extends StatefulWidget {
  const _RecoveryCodeDialog({required this.code});

  final String code;

  @override
  State<_RecoveryCodeDialog> createState() => _RecoveryCodeDialogState();
}

class _RecoveryCodeDialogState extends State<_RecoveryCodeDialog> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(l10n.recoveryCodeTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.recoveryCodeHint),
              const SizedBox(height: 16),
              Center(
                child: SelectableText(
                  widget.code,
                  key: const Key('recovery_code'),
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ),
              Center(
                child: TextButton.icon(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await Clipboard.setData(ClipboardData(text: widget.code));
                    messenger.showSnackBar(
                      SnackBar(content: Text(l10n.copiedToClipboard)),
                    );
                  },
                  icon: const Icon(Icons.copy),
                  label: Text(l10n.copy),
                ),
              ),
              CheckboxListTile(
                key: const Key('recovery_code_saved'),
                contentPadding: EdgeInsets.zero,
                value: _saved,
                onChanged: (v) => setState(() => _saved = v ?? false),
                title: Text(l10n.recoveryCodeSaved),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            key: const Key('recovery_code_done'),
            onPressed: _saved ? () => Navigator.pop(context) : null,
            child: Text(l10n.recoveryCodeDone),
          ),
        ],
      ),
    );
  }
}
