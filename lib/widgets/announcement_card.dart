import 'package:flutter/material.dart' hide Text;
import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n.dart';
import '../services/announcements.dart';
import '../theme.dart';

/// Ana sayfadaki duyuru kartı.
class AnnouncementCard extends StatelessWidget {
  final Announcement announcement;
  final VoidCallback onDismiss;
  const AnnouncementCard(
      {super.key, required this.announcement, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final a = announcement;
    final (:title, :message) = a.textFor(AppLanguage.current.value);
    final (icon, color) = switch (a.kind) {
      AnnouncementKind.info => (Icons.campaign_rounded, SfColors.cyan),
      AnnouncementKind.news => (Icons.auto_awesome_rounded, SfColors.green),
      AnnouncementKind.warning => (Icons.warning_amber_rounded, SfColors.yellow),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title.isNotEmpty)
                  Text(title,
                      translate: false,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                if (message.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(message,
                        translate: false,
                        style: const TextStyle(fontSize: 15, height: 1.35)),
                  ),
                if (a.link != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: OutlinedButton(
                      onPressed: () async {
                        try {
                          await launchUrl(a.link!,
                              mode: LaunchMode.externalApplication);
                        } catch (_) {}
                      },
                      child: const Text('Ayrıntılar'),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            style: tvIconStyle,
            tooltip: tr('Duyuruyu kapat'),
            icon: const Icon(Icons.close_rounded),
            onPressed: onDismiss,
          ),
        ],
      ),
    );
  }
}
