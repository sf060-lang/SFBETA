import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/iptv_controller.dart';
import 'sources_screen.dart';

/// Ayarlar: listeler, canlı yayın biçimi, tarayıcı kimliği, rehber.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    final s = c.settings;

    Widget header(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
          child: Text(text,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold)),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        children: [
          header('IPTV listeleri'),
          ListTile(
            leading: const Icon(Icons.playlist_play),
            title: const Text('Listelerim'),
            subtitle: Text(c.active == null
                ? '${c.sources.length} kayıtlı liste'
                : 'Etkin: ${c.active!.name} · ${c.sources.length} kayıtlı liste'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SourcesScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('Yeni liste ekle'),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AddSourceScreen())),
          ),
          if (c.active != null)
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Listeyi yenile'),
              subtitle: const Text('Kanalları ve rehberi yeniden indirir'),
              onTap: () {
                c.reload();
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Liste yenileniyor...')));
              },
            ),
          header('Oynatma'),
          const ListTile(
            leading: Icon(Icons.live_tv),
            title: Text('Canlı yayın biçimi (Xtream)'),
            subtitle: Text(
                'Kanallar açılmıyorsa diğer biçimi dene. TS çoğu sunucuda çalışır.'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<LiveFormat>(
              segments: const [
                ButtonSegment(value: LiveFormat.ts, label: Text('TS')),
                ButtonSegment(
                    value: LiveFormat.m3u8, label: Text('HLS (m3u8)')),
              ],
              selected: {s.liveFormat},
              onSelectionChanged: (v) =>
                  c.updateSettings(s.copyWith(liveFormat: v.first)),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.swap_horiz),
            title: const Text('Açılmazsa diğer biçimi otomatik dene'),
            value: s.autoRetryOtherFormat,
            onChanged: (v) =>
                c.updateSettings(s.copyWith(autoRetryOtherFormat: v)),
          ),
          ListTile(
            leading: const Icon(Icons.badge_outlined),
            title: const Text('Oynatıcı kimliği (User-Agent)'),
            subtitle: Text(s.userAgent),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<UserAgentMode>(
              segments: const [
                ButtonSegment(value: UserAgentMode.vlc, label: Text('VLC')),
                ButtonSegment(
                    value: UserAgentMode.player, label: Text('SFBETA')),
                ButtonSegment(value: UserAgentMode.custom, label: Text('Özel')),
              ],
              selected: {s.userAgentMode},
              onSelectionChanged: (v) =>
                  c.updateSettings(s.copyWith(userAgentMode: v.first)),
            ),
          ),
          if (s.userAgentMode == UserAgentMode.custom)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: TextFormField(
                initialValue: s.customUserAgent,
                decoration: const InputDecoration(
                  labelText: 'Özel User-Agent',
                  hintText: 'Sağlayıcının verdiği değer',
                ),
                onFieldSubmitted: (v) =>
                    c.updateSettings(s.copyWith(customUserAgent: v)),
                onChanged: (v) =>
                    c.updateSettings(s.copyWith(customUserAgent: v)),
              ),
            ),
          ListTile(
            leading: const Icon(Icons.timer_outlined),
            title: const Text('Bağlantı bekleme süresi'),
            subtitle: Text('${s.networkTimeoutSeconds} saniye'),
          ),
          Slider(
            min: 10,
            max: 60,
            divisions: 10,
            value: s.networkTimeoutSeconds.toDouble(),
            label: '${s.networkTimeoutSeconds} sn',
            onChanged: (v) =>
                c.updateSettings(s.copyWith(networkTimeoutSeconds: v.round())),
          ),
          header('Yayın rehberi'),
          SwitchListTile(
            secondary: const Icon(Icons.event_note),
            title: const Text('Rehberi otomatik yükle'),
            subtitle: const Text('Büyük rehberler yavaş cihazlarda gecikebilir'),
            value: s.autoEpg,
            onChanged: (v) => c.updateSettings(s.copyWith(autoEpg: v)),
          ),
          header('Diğer'),
          ListTile(
            leading: const Icon(Icons.star_outline),
            title: const Text('Favorileri temizle'),
            enabled: c.favorites.isNotEmpty,
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Favoriler silinsin mi?'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Vazgeç')),
                    FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Sil')),
                  ],
                ),
              );
              if (ok == true) await c.clearFavorites();
            },
          ),
          ListTile(
            leading: const Icon(Icons.restore),
            title: const Text('Oynatma ayarlarını sıfırla'),
            onTap: () => c.updateSettings(const AppSettings()),
          ),
          const AboutListTile(
            icon: Icon(Icons.info_outline),
            applicationName: 'SFBETA',
            applicationVersion: '1.1.0',
            applicationLegalese:
                'Kendi IPTV listeni oynatır. Uygulamada kanal ya da yayın yoktur.',
            child: Text('Hakkında'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
