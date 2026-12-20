import 'package:flutter/material.dart';

import '../state/iptv_controller.dart';
import 'iptv_screen.dart';
import 'settings_screen.dart';
import 'sources_screen.dart';

/// Ana ekran: bölümler arasından seçim yapılır.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('SFBETA',
            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2)),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Ayarlar',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: LayoutBuilder(builder: (context, box) {
        final cards = [
          _SectionCard(
            icon: Icons.live_tv_rounded,
            title: 'IPTV',
            subtitle: c.active == null
                ? 'Kendi listeni ekle'
                : '${c.active!.name} · ${c.live.length} kanal',
            color: scheme.primary,
            onTap: () {
              if (c.active == null) {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SourcesScreen()));
              } else {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const IptvScreen()));
              }
            },
          ),
          _SectionCard(
            icon: Icons.playlist_add_rounded,
            title: 'Listelerim',
            subtitle: '${c.sources.length} kayıtlı kaynak',
            color: scheme.tertiary,
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SourcesScreen())),
          ),
          _SectionCard(
            icon: Icons.settings_rounded,
            title: 'Ayarlar',
            subtitle: 'Liste, oynatma ve rehber ayarları',
            color: scheme.secondary,
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ];
        final width = box.maxWidth.clamp(0.0, 1000.0) - 40;
        final columns = width > 760 ? 3 : (width > 480 ? 2 : 1);
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: width,
              child: Wrap(
                children: [
                  for (final card in cards)
                    SizedBox(width: width / columns, child: card),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 180,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withValues(alpha: 0.35), color.withValues(alpha: 0.08)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, size: 48, color: color),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      Text(subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
