import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../screens/sources_screen.dart';
import '../state/iptv_controller.dart';
import '../theme.dart';

/// Kayıtlı kullanıcılar (IPTV listeleri) arasında geçiş yaptırır. Seçince ana
/// ekranda kalınır.
Future<void> chooseSource(BuildContext context) async {
  final c = IptvScope.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final now = DateTime.now();

  String about(IptvSource s) {
    final left = c.accounts[s.id]?.remainingText(now) ?? '';
    return [
      s.subscription
          ? tr('SFBETA Aboneliği')
          : s.type == SourceType.m3u
              ? tr('M3U listesi')
              : 'Xtream',
      if (s.type != SourceType.m3u) s.username ?? '',
      if (left.isNotEmpty) tr(left),
    ].where((t) => t.isNotEmpty).join(' · ');
  }

  // (true, null): yeni kullanıcı ekle.
  final pick = await showDialog<(bool, IptvSource?)>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('Kullanıcı değiştir'),
      children: [
        for (final (i, s) in c.sources.indexed)
          ListTile(
            autofocus: c.active == null ? i == 0 : s.id == c.active!.id,
            leading: Icon(
                s.id == c.active?.id
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: s.id == c.active?.id ? SfColors.pink : null),
            title: Text(s.name, translate: false),
            subtitle: Text(about(s), translate: false),
            onTap: () => Navigator.pop(context, (false, s)),
          ),
        ListTile(
          leading: const Icon(Icons.person_add_alt_1_rounded),
          title: const Text('Yeni kullanıcı ekle'),
          onTap: () => Navigator.pop(context, (true, null)),
        ),
      ],
    ),
  );
  if (pick == null) return;
  final (add, source) = pick;
  if (add) {
    navigator.push(
        MaterialPageRoute<void>(builder: (_) => const LoginChoiceScreen()));
    return;
  }
  if (source == null || source.id == c.active?.id) return;
  await c.select(source);
  if (c.active?.id == source.id && c.error != null) {
    messenger.showSnackBar(SnackBar(
        content: Text(
            '${source.name}: liste yüklenemedi. Daha sonra tekrar dene.')));
  }
}
