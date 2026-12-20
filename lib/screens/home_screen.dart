import 'package:flutter/material.dart';

import '../state/iptv_controller.dart';
import 'iptv_screen.dart';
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
      ),
      body: LayoutBuilder(builder: (context, box) {
        final wide = box.maxWidth > 700;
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
        ];
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: wide
                  ? Row(
                      children: [
                        for (final card in cards) Expanded(child: card)
                      ],
                    )
                  : ListView(children: cards),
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    Text(subtitle,
                        style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
