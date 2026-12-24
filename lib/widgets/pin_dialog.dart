import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../state/iptv_controller.dart';
import '../theme.dart';
import 'tv_field.dart';

/// Şifre sorar. [confirm] true ise iki kez yazdırır. İptalde null döner.
Future<String?> askPin(BuildContext context,
    {required String title, String? message, bool confirm = false}) {
  return showDialog<String>(
    context: context,
    builder: (_) =>
        _PinDialog(title: title, message: message, confirm: confirm),
  );
}

/// Yetişkin kilidini açmak için şifre sorar ve doğrular.
Future<bool> unlockWithPin(BuildContext context) async {
  final c = IptvScope.of(context);
  if (!c.adultLockActive) return true;
  final pin = await askPin(context,
      title: 'Kilidi aç', message: 'Gizli kanalları görmek için şifreni gir.');
  if (pin == null) return false;
  final ok = await c.unlockAdult(pin);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Şifre yanlış.')));
  }
  return ok;
}

class _PinDialog extends StatefulWidget {
  final String title;
  final String? message;
  final bool confirm;
  const _PinDialog({required this.title, this.message, required this.confirm});

  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  final _a = TextEditingController();
  final _b = TextEditingController();
  String? _err;

  void _submit() {
    final a = _a.text.trim();
    if (a.length < 4) {
      setState(() => _err = 'Şifre en az 4 rakam olmalı.');
      return;
    }
    if (widget.confirm && a != _b.text.trim()) {
      setState(() => _err = 'Şifreler aynı değil.');
      return;
    }
    Navigator.pop(context, a);
  }

  InputDecoration _dec(String label) => InputDecoration(
        labelText: tr(label),
        prefixIcon: const Icon(Icons.lock_outline),
        counterText: '',
      );

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: SfColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(children: [
        const Icon(Icons.shield_moon, color: SfColors.pink),
        const SizedBox(width: 8),
        Expanded(child: Text(widget.title)),
      ]),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.message != null) ...[
            Text(widget.message!),
            const SizedBox(height: 12),
          ],
          TvField(
            label: 'Şifre',
            startEditing: true,
            builder: (context, node) => TextField(
              focusNode: node,
              controller: _a,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 8,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: _dec('Şifre'),
              textInputAction:
                  widget.confirm ? TextInputAction.next : TextInputAction.done,
              onSubmitted: (_) => widget.confirm
                  ? FocusScope.of(context).nextFocus()
                  : _submit(),
            ),
          ),
          if (widget.confirm) ...[
            const SizedBox(height: 8),
            TvField(
              label: 'Şifre tekrar',
              builder: (context, node) => TextField(
                focusNode: node,
                controller: _b,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 8,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: _dec('Şifre tekrar'),
                onSubmitted: (_) => _submit(),
              ),
            ),
          ],
          if (_err != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child:
                  Text(_err!, style: const TextStyle(color: Colors.redAccent)),
            ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Vazgeç')),
        FilledButton(onPressed: _submit, child: const Text('Tamam')),
      ],
    );
  }
}
