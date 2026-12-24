import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../screens/fullscreen_player.dart';
import '../screens/series_screen.dart';
import '../state/iptv_controller.dart';
import '../theme.dart';
import 'epg_sheet.dart';
import 'focus_card.dart';
import 'list_sheet.dart';
import 'live_browser.dart';

/// Kanal, film ya da dizi satırı. Canlı kanallarda şu an ve sonra
/// yayınlanacak programı gösterir.
class ItemTile extends StatelessWidget {
  final MediaItem item;
  final List<MediaItem> playlist;
  final Widget? trailingExtra;

  /// Verilirse dokununca bu çalışır (önizlemeli kanal listesi için).
  final VoidCallback? onTap;

  /// Önizlemede oynayan kanal.
  final bool selected;
  final bool autofocus;

  const ItemTile(
      {super.key,
      required this.item,
      this.playlist = const [],
      this.trailingExtra,
      this.onTap,
      this.selected = false,
      this.autofocus = false});

  static void open(BuildContext context, MediaItem item,
      {List<MediaItem> playlist = const []}) {
    if (item.type == ContentType.series && item.url.isEmpty) {
      Navigator.push(
          context, MaterialPageRoute(builder: (_) => SeriesScreen(show: item)));
      return;
    }
    if (item.type == ContentType.live) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LiveBrowserScreen(
            items: playlist.where((e) => e.type == ContentType.live).toList(),
            initial: item,
          ),
        ),
      );
      return;
    }
    FullscreenPlayer.openVod(context, item: item);
  }

  static void showMenu(BuildContext context, MediaItem item) {
    final c = IptvScope.of(context);
    final fav = c.isFavorite(item);
    showModalBottomSheet(
      context: context,
      backgroundColor: SfColors.surface,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Logo(url: item.logo, type: item.type, name: item.name),
              title: Text(item.name, translate: false,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(item.group),
            ),
            const Divider(),
            ListTile(
              leading:
                  const Icon(Icons.play_circle_fill, color: SfColors.green),
              title: const Text('Oynat'),
              onTap: () {
                Navigator.pop(sheet);
                open(context, item);
              },
            ),
            ListTile(
              leading: Icon(fav ? Icons.star : Icons.star_border,
                  color: SfColors.yellow),
              title: Text(fav ? 'Favorilerden çıkar' : 'Favorilere ekle'),
              onTap: () {
                Navigator.pop(sheet);
                c.toggleFavorite(item);
              },
            ),
            ListTile(
              leading: const Icon(Icons.playlist_add, color: SfColors.cyan),
              title: const Text('Listeye ekle'),
              onTap: () {
                Navigator.pop(sheet);
                showAddToListSheet(context, item);
              },
            ),
            if (item.type == ContentType.live)
              ListTile(
                leading: const Icon(Icons.event_note, color: SfColors.orange),
                title: const Text('Yayın akışı'),
                onTap: () {
                  Navigator.pop(sheet);
                  showEpgSheet(context, item);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    final isLive = item.type == ContentType.live;
    final now = isLive ? c.nowPlaying(item) : null;
    final next = isLive ? c.nextProgram(item) : null;
    final fav = c.isFavorite(item);

    return FocusCard(
      selected: selected,
      autofocus: autofocus,
      onTap: onTap ?? () => open(context, item, playlist: playlist),
      onLongPress: () => showMenu(context, item),
      builder: (context, focused) => Row(
        children: [
          Logo(url: item.logo, type: item.type, name: item.name, size: 44),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  if (selected) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: SfColors.green,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('OYNUYOR',
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.black)),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Expanded(
                    // Uzun kanal adları iki satıra sığar.
                    child: Text(item.name, translate: false,
                        maxLines: 2,
                        softWrap: true,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            height: 1.15,
                            fontWeight:
                                focused ? FontWeight.w800 : FontWeight.w600,
                            fontSize: 15)),
                  ),
                ]),
                const SizedBox(height: 2),
                if (now != null) ...[
                  Text('Şimdi: ${now.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: focused ? Colors.white : SfColors.cyan,
                          fontSize: 13)),
                  const SizedBox(height: 4),
                  EpgProgress(program: now),
                ] else
                  Text(item.group,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: focused ? Colors.white : Colors.white60,
                          fontSize: 13)),
                if (next != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text('Sonra ${hm(next.start)}: ${next.title}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: focused ? Colors.white70 : Colors.white54,
                            fontSize: 12)),
                  ),
              ],
            ),
          ),
          if (trailingExtra != null) trailingExtra!,
          IconButton(
            style: tvIconStyle,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            tooltip: tr(fav ? 'Favorilerden çıkar' : 'Favorilere ekle'),
            icon: Icon(fav ? Icons.star_rounded : Icons.star_border_rounded,
                color: fav ? SfColors.yellow : Colors.white54),
            onPressed: () => c.toggleFavorite(item),
          ),
          IconButton(
            style: tvIconStyle,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            tooltip: tr('Diğer'),
            icon: const Icon(Icons.more_vert, color: Colors.white54),
            onPressed: () => showMenu(context, item),
          ),
        ],
      ),
    );
  }
}

/// Programın ne kadarının geçtiğini gösteren çubuk.
class EpgProgress extends StatelessWidget {
  final EpgProgram program;
  const EpgProgress({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().toUtc();
    final total = program.stop.difference(program.start).inSeconds;
    final done = now.difference(program.start).inSeconds;
    final v = total <= 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    return Row(
      children: [
        Text(hm(program.start),
            style: const TextStyle(fontSize: 11, color: Colors.white54)),
        const SizedBox(width: 6),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: v,
              minHeight: 4,
              backgroundColor: Colors.white12,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(hm(program.stop),
            style: const TextStyle(fontSize: 11, color: Colors.white54)),
      ],
    );
  }
}

String hm(DateTime utc) {
  final t = utc.toLocal();
  return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

class Logo extends StatelessWidget {
  final String? url;
  final ContentType type;
  final String name;
  final double size;
  const Logo(
      {super.key,
      this.url,
      required this.type,
      this.name = '',
      this.size = 50});

  @override
  Widget build(BuildContext context) {
    final colors = SfColors.forText(name.isEmpty ? type.name : name);
    final letter = name.trim().isEmpty ? '' : name.trim()[0].toUpperCase();
    final fallback = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: letter.isEmpty
          ? Icon(
              switch (type) {
                ContentType.live => Icons.live_tv,
                ContentType.movie => Icons.movie,
                ContentType.series => Icons.video_library,
              },
              color: Colors.white,
              size: size * 0.5)
          : Text(letter,
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: size * 0.42)),
    );
    return SizedBox(
      width: size,
      height: size,
      child: url == null
          ? fallback
          : Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(3),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: CachedNetworkImage(
                  imageUrl: url!,
                  fit: BoxFit.contain,
                  errorWidget: (_, __, ___) => fallback,
                  placeholder: (_, __) => fallback,
                ),
              ),
            ),
    );
  }
}

/// Yan yana dizilen kutucuk. Yetişkin kanallarında logo, film ve dizilerde
/// kutucuğu dolduran afiş gösterir.
class ItemGridTile extends StatelessWidget {
  final MediaItem item;
  final List<MediaItem> playlist;
  final VoidCallback? onTap;
  final bool selected;
  final bool autofocus;

  const ItemGridTile(
      {super.key,
      required this.item,
      this.playlist = const [],
      this.onTap,
      this.selected = false,
      this.autofocus = false});

  @override
  Widget build(BuildContext context) {
    final poster = item.type != ContentType.live;
    return FocusCard(
      selected: selected,
      autofocus: autofocus,
      margin: const EdgeInsets.all(5),
      padding: const EdgeInsets.all(8),
      onTap: onTap ?? () => ItemTile.open(context, item, playlist: playlist),
      onLongPress: () => ItemTile.showMenu(context, item),
      builder: (context, focused) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: poster
                ? _Poster(
                    item: item,
                    favorite: IptvScope.of(context).isFavorite(item))
                : LayoutBuilder(
                    builder: (context, box) => Center(
                      child: Logo(
                          url: item.logo,
                          type: item.type,
                          name: item.name,
                          size: box.biggest.shortestSide.clamp(24.0, 96.0)),
                    ),
                  ),
          ),
          const SizedBox(height: 6),
          Text(item.name, translate: false,
              maxLines: poster ? 2 : 3,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: focused ? FontWeight.w800 : FontWeight.w500)),
          if (selected)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: SfColors.pink,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('OYNUYOR',
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ),
        ],
      ),
    );
  }
}

/// Film ya da dizi afişi. Afiş yoksa ya da yüklenemezse renkli zemin üzerinde
/// adın ilk harfi görünür. Favorilerde köşede yıldız çıkar.
class _Poster extends StatelessWidget {
  final MediaItem item;
  final bool favorite;
  const _Poster({required this.item, required this.favorite});

  @override
  Widget build(BuildContext context) {
    final name = item.name.trim();
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: SfColors.forText(name.isEmpty ? item.type.name : name),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: name.isEmpty
            ? const Icon(Icons.movie_rounded, color: Colors.white, size: 40)
            : Text(name[0].toUpperCase(),
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 40)),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (item.logo == null)
            fallback
          else
            CachedNetworkImage(
              imageUrl: item.logo!,
              fit: BoxFit.cover,
              // Büyük afişler TV kutularında belleği doldurmasın.
              memCacheWidth: 320,
              errorWidget: (_, __, ___) => fallback,
              placeholder: (_, __) => fallback,
            ),
          if (favorite)
            const Positioned(
              top: 4,
              right: 4,
              child: DecoratedBox(
                decoration: BoxDecoration(
                    color: Colors.black54, shape: BoxShape.circle),
                child: Padding(
                  padding: EdgeInsets.all(3),
                  child: Icon(Icons.star_rounded,
                      size: 18, color: SfColors.yellow),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Kutucukları ekran genişliğine göre yan yana dizer.
class ItemGrid extends StatelessWidget {
  final List<MediaItem> items;
  final Widget Function(BuildContext context, MediaItem item) tile;

  /// Film ve dizi afişleri için dikey, uzun kutucuklar.
  final bool posters;
  const ItemGrid(
      {super.key,
      required this.items,
      required this.tile,
      this.posters = false});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 160,
        childAspectRatio: posters ? 0.6 : 0.95,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) => tile(context, items[i]),
    );
  }
}
