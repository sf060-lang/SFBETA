import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../state/iptv_controller.dart';
import '../theme.dart';
import '../widgets/focus_card.dart';
import '../widgets/item_tile.dart';

/// Son liste güncellemesinde eklenen kanal, film ve diziler.
class NewItemsScreen extends StatelessWidget {
  const NewItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = IptvScope.of(context).addedItems;
    final rows = <Object>[];
    for (final (type, title) in const [
      (ContentType.live, 'Canlı TV'),
      (ContentType.movie, 'Filmler'),
      (ContentType.series, 'Diziler'),
    ]) {
      final part = [
        for (final i in items)
          if (i.type == type) i
      ];
      if (part.isEmpty) continue;
      rows
        ..add('$title (${part.length})')
        ..addAll(part);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni eklenenler')),
      body: GradientBackground(
        child: rows.isEmpty
            ? const Center(child: Text('Burada içerik yok.'))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 32),
                itemCount: rows.length,
                itemBuilder: (context, index) {
                  final row = rows[index];
                  if (row is! MediaItem) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                      child: Text('$row',
                          style: const TextStyle(
                              color: SfColors.yellow,
                              fontSize: 18,
                              fontWeight: FontWeight.w800)),
                    );
                  }
                  return FocusCard(
                    autofocus: index == 1,
                    onTap: () => ItemTile.open(context, row, playlist: items),
                    onLongPress: () => ItemTile.showMenu(context, row),
                    builder: (context, _) => Row(children: [
                      Logo(url: row.logo, type: row.type, name: row.name),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(row.name,
                                translate: false,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700)),
                            Text(row.group,
                                translate: false,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 13, color: Colors.white70)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                    ]),
                  );
                },
              ),
      ),
    );
  }
}
