import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/iptv_controller.dart';
import '../widgets/item_tile.dart';
import 'player_screen.dart';

/// Xtream dizisinin sezon ve bölümleri.
class SeriesScreen extends StatefulWidget {
  final MediaItem show;
  const SeriesScreen({super.key, required this.show});

  @override
  State<SeriesScreen> createState() => _SeriesScreenState();
}

class _SeriesScreenState extends State<SeriesScreen> {
  Future<List<Episode>>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= IptvScope.of(context).episodesFor(widget.show);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.show.name)),
      body: FutureBuilder<List<Episode>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Bölümler alınamadı: ${snap.error}'));
          }
          final eps = snap.data ?? [];
          if (eps.isEmpty) {
            return const Center(child: Text('Bölüm bulunamadı.'));
          }
          final seasons = <int, List<Episode>>{};
          for (final e in eps) {
            seasons.putIfAbsent(e.season, () => []).add(e);
          }
          return ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Logo(
                    url: widget.show.logo,
                    type: ContentType.series,
                    size: 140),
              ),
              for (final entry in seasons.entries)
                ExpansionTile(
                  initiallyExpanded: entry.key == seasons.keys.first,
                  title: Text('${entry.key}. Sezon'),
                  children: [
                    for (final e in entry.value)
                      ListTile(
                        leading: CircleAvatar(child: Text('${e.number}')),
                        title: Text(e.title,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: e.plot == null
                            ? null
                            : Text(e.plot!,
                                maxLines: 2, overflow: TextOverflow.ellipsis),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PlayerScreen(
                              title:
                                  '${widget.show.name} S${e.season}B${e.number}',
                              url: e.url,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}
