import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../services/guide.dart';
import '../state/iptv_controller.dart';
import '../theme.dart';
import '../widgets/focus_card.dart';

/// Kullanım kılavuzu: konular. Bir konuya basınca adımları açılır.
class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Kullanım kılavuzu')),
        body: _Page(children: [
          for (final section in guideSections) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
              child: Text(section.title,
                  style: const TextStyle(
                      color: SfColors.pink,
                      fontWeight: FontWeight.bold,
                      fontSize: 17)),
            ),
            for (final topic in section.topics)
              FocusCard(
                autofocus: topic == guideSections.first.topics.first,
                padding: const EdgeInsets.all(14),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => GuideTopicScreen(topic: topic))),
                builder: (context, focused) => Row(children: [
                  Icon(topic.icon,
                      size: 30, color: focused ? Colors.white : SfColors.cyan),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(topic.title,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(topic.summary,
                            style: const TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ]),
              ),
          ],
        ]),
      );
}

/// Bir konunun adımları. Her adım kumandayla seçilebilir; böylece uzun
/// konular oklarla kaydırılarak okunur.
class GuideTopicScreen extends StatelessWidget {
  final GuideTopic topic;
  const GuideTopicScreen({super.key, required this.topic});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(topic.title)),
        body: _Page(children: [
          for (final (i, step) in topic.steps.indexed)
            _ReadableCard(
              autofocus: i == 0,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: SfColors.yellow,
                    child: Text('${i + 1}',
                        style: const TextStyle(
                            color: SfColors.bg, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(step,
                        style: const TextStyle(fontSize: 17, height: 1.4)),
                  ),
                ],
              ),
            ),
          if (topic.showDeviceInfo) const _DeviceInfo(),
        ]),
      );
}

/// Destek isterken gönderilecek bilgiler. Sunucu adresi, kullanıcı adı ve
/// parola burada bilerek yer almaz.
class _DeviceInfo extends StatelessWidget {
  const _DeviceInfo();

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    final s = c.settings;
    final source = c.active;
    final rows = [
      ('Uygulama', 'SFBETA ${c.appVersion}'),
      (
        'Cihaz',
        switch (defaultTargetPlatform) {
          TargetPlatform.android => 'Android',
          TargetPlatform.iOS => 'iOS',
          TargetPlatform.windows => 'Windows',
          _ => defaultTargetPlatform.name,
        }
      ),
      (
        'Giriş türü',
        source == null
            ? 'Liste eklenmemiş'
            : source.subscription
                ? 'SFBETA Aboneliği'
                : source.type == SourceType.m3u
                    ? 'M3U'
                    : 'Xtream Codes'
      ),
      ('Canlı kanal sayısı', '${c.live.length}'),
      (
        'Oynatıcı',
        switch (s.playerEngine) {
          PlayerEngine.auto => 'Otomatik',
          PlayerEngine.exo => 'ExoPlayer',
          PlayerEngine.mpv => 'MPV',
          PlayerEngine.vlc => 'VLC',
        }
      ),
      ('Canlı yayın biçimi', s.liveFormat == LiveFormat.ts ? 'TS' : 'HLS'),
      ('Bekleme süresi', '${s.networkTimeoutSeconds} saniye'),
    ];
    return _ReadableCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Cihaz bilgileri',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Text('$label: $value',
                  style: const TextStyle(fontSize: 16)),
            ),
        ],
      ),
    );
  }
}

/// Yalnızca okunan, ama kumandayla üzerine gelinebilen kart.
class _ReadableCard extends StatelessWidget {
  final Widget child;
  final bool autofocus;
  const _ReadableCard({required this.child, this.autofocus = false});

  @override
  Widget build(BuildContext context) => FocusCard(
        autofocus: autofocus,
        padding: const EdgeInsets.all(16),
        // Boş işlev kartı odaklanabilir yapar.
        onTap: () {},
        builder: (context, _) => child,
      );
}

class _Page extends StatelessWidget {
  final List<Widget> children;
  const _Page({required this.children});

  @override
  Widget build(BuildContext context) => GradientBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
              children: children,
            ),
          ),
        ),
      );
}
