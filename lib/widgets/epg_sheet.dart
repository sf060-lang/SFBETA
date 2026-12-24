import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../state/iptv_controller.dart';
import '../theme.dart';
import 'item_tile.dart';

/// Bir kanalın yayın akışını alttan açılan pencerede gösterir.
void showEpgSheet(BuildContext context, MediaItem item) {
  final c = IptvScope.of(context);
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: SfColors.surface,
    showDragHandle: true,
    builder: (sheet) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.95,
      builder: (_, scroll) => FutureBuilder<List<EpgProgram>>(
        future: c.programsFor(item, limit: 40),
        builder: (_, snap) {
          final list = snap.data ?? const <EpgProgram>[];
          final now = DateTime.now().toUtc();
          return ListView(
            controller: scroll,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              ListTile(
                leading: Logo(url: item.logo, type: item.type, name: item.name),
                title: Text(item.name, translate: false,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Yayın akışı'),
                trailing: IconButton.filled(
                  icon: const Icon(Icons.play_arrow),
                  onPressed: () {
                    Navigator.pop(sheet);
                    ItemTile.open(context, item);
                  },
                ),
              ),
              if (snap.connectionState != ConnectionState.done)
                const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()))
              else if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                      c.epgLoading
                          ? 'Rehber yükleniyor, birazdan tekrar bak.'
                          : 'Bu kanal için rehber bilgisi yok.',
                      textAlign: TextAlign.center),
                )
              else
                for (final p in list)
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    decoration: BoxDecoration(
                      gradient: p.isNow(now)
                          ? LinearGradient(colors: [
                              SfColors.purple.withValues(alpha: 0.5),
                              SfColors.pink.withValues(alpha: 0.3)
                            ])
                          : null,
                      color: p.isNow(now)
                          ? null
                          : Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ListTile(
                      leading: Text('${hm(p.start)}\n${hm(p.stop)}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12)),
                      title: Text(p.title,
                          style: TextStyle(
                              fontWeight: p.isNow(now)
                                  ? FontWeight.bold
                                  : FontWeight.normal)),
                      subtitle: p.description == null || p.description!.isEmpty
                          ? null
                          : Text(p.description!,
                              maxLines: 3, overflow: TextOverflow.ellipsis),
                    ),
                  ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    ),
  );
}
