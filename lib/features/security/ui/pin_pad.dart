// lib/features/security/ui/pin_pad.dart
//
// Ввод ПИН-кода своими кнопками (без системной клавиатуры): точки
// и цифровая панель 1–9, 0, «стереть».
//   - [length] задан — ввод отправляется, как только набраны все цифры;
//   - иначе от [minPinLength] до [maxPinLength] цифр и кнопка «OK».
// После отправки поле очищается.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/security/data/app_lock_store.dart';

class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.onSubmit,
    this.length,
    this.enabled = true,
  });

  final int? length;
  final bool enabled;
  final Future<void> Function(String pin) onSubmit;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';
  bool _submitting = false;

  int get _max => widget.length ?? maxPinLength;
  bool get _active => widget.enabled && !_submitting;

  Future<void> _submit() async {
    final pin = _pin;
    setState(() => _submitting = true);
    try {
      await widget.onSubmit(pin);
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
          _pin = '';
        });
      }
    }
  }

  void _digit(int d) {
    if (!_active || _pin.length >= _max) return;
    setState(() => _pin += '$d');
    if (widget.length != null && _pin.length == widget.length) _submit();
  }

  void _backspace() {
    if (!_active || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dots =
        widget.length ??
        (_pin.length < minPinLength ? minPinLength : _pin.length);
    Widget key(Widget child, VoidCallback? onTap, String id) => SizedBox(
      width: 76,
      height: 64,
      child: TextButton(
        key: Key(id),
        onPressed: _active ? onTap : null,
        style: TextButton.styleFrom(shape: const CircleBorder()),
        child: child,
      ),
    );
    Widget digit(int d) => key(
      Text('$d', style: const TextStyle(fontSize: 28)),
      () => _digit(d),
      'pin_key_$d',
    );
    final canOk = widget.length == null && _pin.length >= minPinLength;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          key: const Key('pin_dots'),
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < dots; i++)
              Container(
                margin: const EdgeInsets.all(8),
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _pin.length ? scheme.primary : null,
                  border: Border.all(color: scheme.primary, width: 1.5),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        for (final row in const [
          [1, 2, 3],
          [4, 5, 6],
          [7, 8, 9],
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [for (final d in row) digit(d)],
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.length == null)
              key(
                const Text('OK', style: TextStyle(fontSize: 20)),
                canOk ? _submit : null,
                'pin_ok',
              )
            else
              const SizedBox(width: 76),
            digit(0),
            key(
              const Icon(Icons.backspace_outlined),
              _backspace,
              'pin_backspace',
            ),
          ],
        ),
      ],
    );
  }
}
