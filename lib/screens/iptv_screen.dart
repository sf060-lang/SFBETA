import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/iptv_controller.dart';
import '../widgets/item_tile.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'sources_screen.dart';

/// IPTV bölümü: Canlı TV, Filmler, Diziler ve Favoriler sekmeleri.
class IptvScreen extends StatelessWidget {
  const IptvScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(c.active?.name ?? 'IPTV'),
          actions: [
            IconButton(
              tooltip: 'Ara',
              icon: const Icon(Icons.search),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SearchScreen())),
            ),
            IconButton(
              tooltip: 'Yenile',
              icon: const Icon(Icons.refresh),
              onPressed: c.loading ? null : c.reload,
            ),
            IconButton(
              tooltip: 'Listelerim',
              icon: const Icon(Icons.playlist_play),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SourcesScreen())),
            ),
            IconButton(
              tooltip: 'Ayarlar',
              icon: const Icon(Icons.settings),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen())),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Canlı TV (${c.live.length})'),
              Tab(text: 'Filmler (${c.movies.length})'),
              Tab(text: 'Diziler (${c.series.length})'),
              Tab(text: 'Favoriler (${c.favoriteItems.length})'),
            ],
          ),
        ),
        body: c.loading
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Liste yükleniyor...'),
                  ],
                ),
              )
            : c.error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline, size: 48),
                          const SizedBox(height: 12),
                          Text('Liste açılamadı: ${c.error}',
                              textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          FilledButton(
                              onPressed: c.reload,
                              child: const Text('Tekrar dene')),
                        ],
                      ),
                    ),
                  )
                : const TabBarView(
                    children: [
                      _GroupsView(type: ContentType.live),
                      _GroupsView(type: ContentType.movie),
                      _GroupsView(type: ContentType.series),
                      _FavoritesView(),
                    ],
                  ),
      ),
    );
  }
}

class _GroupsView extends StatefulWidget {
  final ContentType type;
  const _GroupsView({required this.type});

  @override
  State<_GroupsView> createState() => _GroupsViewState();
}

class _GroupsViewState extends State<_GroupsView>
    with AutomaticKeepAliveClientMixin {
  String? _selected;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final c = IptvScope.of(context);
    final groups = c.groupsOf(widget.type);
    final all = c.itemsOf(widget.type);
    if (all.isEmpty) {
      return const Center(child: Text('Bu listede içerik yok.'));
    }
    List<MediaItem> itemsFor(String? g) =>
        g == null ? all : all.where((i) => i.group == g).toList();

    return LayoutBuilder(builder: (context, box) {
      final groupList = ListView(
        children: [
          _groupTile(null, 'Tümü', all.length, c),
          for (final g in groups)
            _groupTile(g, g, all.where((i) => i.group == g).length, c),
        ],
      );
      if (box.maxWidth > 800) {
        // Geniş ekran (Windows, tablet): grup listesi solda, içerik sağda.
        final items = itemsFor(_selected);
        return Row(
          children: [
            SizedBox(width: 280, child: groupList),
            const VerticalDivider(width: 1),
            Expanded(child: _ItemList(items: items)),
          ],
        );
      }
      return groupList;
    });
  }

  Widget _groupTile(String? g, String label, int count, IptvController c) {
    return ListTile(
      selected: _selected == g,
      leading: const Icon(Icons.folder_outlined),
      title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text('$count'),
      onTap: () {
        setState(() => _selected = g);
        if (MediaQuery.of(context).size.width <= 800) {
          final items = g == null
              ? c.itemsOf(widget.type)
              : c.itemsOf(widget.type).where((i) => i.group == g).toList();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(title: Text(label)),
                body: _ItemList(items: items),
              ),
            ),
          );
        }
      },
    );
  }
}

class _ItemList extends StatelessWidget {
  final List<MediaItem> items;
  const _ItemList({required this.items});

  @override
  Widget build(BuildContext context) {
    IptvScope.of(context); // favori değişince yeniden çiz
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (_, i) => ItemTile(item: items[i], playlist: items),
    );
  }
}

class _FavoritesView extends StatelessWidget {
  const _FavoritesView();

  @override
  Widget build(BuildContext context) {
    final favs = IptvScope.of(context).favoriteItems;
    if (favs.isEmpty) {
      return const Center(
          child: Text('Yıldıza dokunarak favori ekleyebilirsin.'));
    }
    return _ItemList(items: favs);
  }
}
