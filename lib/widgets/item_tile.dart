import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/models.dart';
import '../screens/player_screen.dart';
import '../screens/series_screen.dart';
import '../state/iptv_controller.dart';

/// Kanal, film ya da dizi satırı.
class ItemTile extends StatelessWidget {
  final MediaItem item;
  final List<MediaItem> playlist;

  const ItemTile({super.key, required this.item, this.playlist = const []});

  static void open(BuildContext context, MediaItem item,
      {List<MediaItem> playlist = const []}) {
    if (item.type == ContentType.series && item.url.isEmpty) {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => SeriesScreen(show: item)));
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerScreen(
          title: item.name,
          url: item.url,
          item: item,
          playlist: item.type == ContentType.live ? playlist : const [],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    final now = item.type == ContentType.live ? c.nowPlaying(item) : null;
    final fav = c.isFavorite(item);
    return ListTile(
      leading: Logo(url: item.logo, type: item.type),
      title: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(now?.title ?? item.group,
          maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: IconButton(
        tooltip: fav ? 'Favorilerden çıkar' : 'Favorilere ekle',
        icon: Icon(fav ? Icons.star : Icons.star_border,
            color: fav ? Colors.amber : null),
        onPressed: () => c.toggleFavorite(item),
      ),
      onTap: () => open(context, item, playlist: playlist),
    );
  }
}

class Logo extends StatelessWidget {
  final String? url;
  final ContentType type;
  final double size;
  const Logo({super.key, this.url, required this.type, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(
      switch (type) {
        ContentType.live => Icons.tv,
        ContentType.movie => Icons.movie_outlined,
        ContentType.series => Icons.video_library_outlined,
      },
      size: size * 0.6,
    );
    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: url == null
            ? Center(child: fallback)
            : CachedNetworkImage(
                imageUrl: url!,
                fit: BoxFit.contain,
                errorWidget: (_, __, ___) => Center(child: fallback),
                placeholder: (_, __) => Center(child: fallback),
              ),
      ),
    );
  }
}
