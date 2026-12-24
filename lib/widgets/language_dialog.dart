import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../state/iptv_controller.dart';
import '../theme.dart';

/// Uygulama dilini seçtirir.
Future<void> chooseLanguage(BuildContext context) async {
  final c = IptvScope.of(context);
  final code = await showDialog<String>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('Dil / Language', translate: false),
      children: [
        for (final e in AppLanguage.names.entries)
          ListTile(
            autofocus: e.key == AppLanguage.current.value,
            leading: Icon(
                e.key == AppLanguage.current.value
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color:
                    e.key == AppLanguage.current.value ? SfColors.pink : null),
            title: Text(e.value, translate: false),
            onTap: () => Navigator.pop(context, e.key),
          ),
      ],
    ),
  );
  if (code != null) await c.setLanguage(code);
}
