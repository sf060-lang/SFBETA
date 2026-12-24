import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../services/privacy.dart';
import '../state/iptv_controller.dart';
import '../theme.dart';
import '../widgets/clock.dart';
import '../widgets/epg_sheet.dart';
import '../widgets/focus_card.dart';
import '../widgets/item_tile.dart';
import '../widgets/list_sheet.dart';
import '../widgets/live_browser.dart';
import '../widgets/pin_dialog.dart';
import 'custom_list_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'sources_screen.dart';

/// IPTV bölümü: Canlı TV, Rehber, Filmler, Diziler, Favoriler, Listelerim.
class IptvScreen extends StatelessWidget {
  static const tabLive = 0,
      tabGuide = 1,
      tabMovies = 2,
      tabSeries = 3,
      tabFav = 4,
      tabLists = 5;

  final int initialTab;
  const IptvScreen({super.key, this.initialTab = 0});

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    return DefaultTabController(
      length: 6,
      initialIndex: initialTab,
      child: Scaffold(
        extendBodyBehindAppBar: false,
        appBar: AppBar(
          title: Text(c.active?.name ?? 'IPTV'),
          actions: [
            if (MediaQuery.sizeOf(context).width >= 600)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Center(
                    child: ClockText(style: TextStyle(fontSize: 20))),
              ),
            if (c.pinSet)
              IconButton(
                style: tvIconStyle,
                tooltip:
                    tr(c.adultUnlocked ? 'Gizli kanalları kilitle' : 'Kilidi aç'),
                icon: Icon(
                    c.adultUnlocked
                        ? Icons.lock_open_rounded
                        : Icons.lock_rounded,
                    color: c.adultUnlocked ? SfColors.orange : SfColors.green),
                onPressed: () async {
                  if (c.adultUnlocked) {
                    c.lockAdult();
                  } else {
                    await unlockWithPin(context);
                  }
                },
              ),
            IconButton(
              style: tvIconStyle,
              tooltip: tr('Ara'),
              icon: const Icon(Icons.search_rounded),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SearchScreen())),
            ),
            IconButton(
              style: tvIconStyle,
              tooltip: tr('Güncelle'),
              icon: c.refreshingInBackground
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.refresh_rounded),
              onPressed:
                  c.loading || c.refreshingInBackground ? null : c.reload,
            ),
            PopupMenuButton<String>(
              onSelected: (v) {
                final page = v == 'sources'
                    ? const SourcesScreen()
                    : const SettingsScreen() as Widget;
                Navigator.push(
                    context, MaterialPageRoute(builder: (_) => page));
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'sources', child: Text('Kaynaklar')),
                PopupMenuItem(value: 'settings', child: Text('Ayarlar')),
              ],
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            labelPadding: const EdgeInsets.symmetric(horizontal: 14),
            tabs: [
              Tab(
                  icon: const Icon(Icons.live_tv_rounded, size: 20),
                  text: 'Canlı TV (${c.live.length})'),
              const Tab(
                  icon: Icon(Icons.event_note_rounded, size: 20),
                  text: 'Rehber'),
              Tab(
                  icon: const Icon(Icons.movie_rounded, size: 20),
                  text: 'Filmler (${c.movies.length})'),
              Tab(
                  icon: const Icon(Icons.video_library_rounded, size: 20),
                  text: 'Diziler (${c.series.length})'),
              Tab(
                  icon: const Icon(Icons.star_rounded, size: 20),
                  text: 'Favoriler (${c.favoriteItems.length})'),
              Tab(
                  icon: const Icon(Icons.queue_music_rounded, size: 20),
                  text: 'Listelerim (${c.customLists.length})'),
            ],
          ),
        ),
        body: GradientBackground(
          child: c.loading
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
                  ? _ErrorView(
                      message: withoutAddresses(c.error!), onRetry: c.reload)
                  : const TabBarView(
                      children: [
                        _GroupsView(type: ContentType.live),
                        GuideView(),
                        _GroupsView(type: ContentType.movie),
                        _GroupsView(type: ContentType.series),
                        _FavoritesView(),
                        CustomListsView(),
                      ],
                    ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 56, color: SfColors.pink),
            const SizedBox(height: 12),
            Text('Liste açılamadı: $message', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Tekrar dene')),
          ],
        ),
      ),
    );
  }
}

/// Bir grubu yetişkin olarak işaretleme menüsü.
Future<void> showGroupMenu(
    BuildContext context, ContentType type, String group) async {
  final c = IptvScope.of(context);
  final adult = c.isGroupAdult(type, group);
  await showModalBottomSheet(
    context: context,
    backgroundColor: SfColors.surface,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.folder_rounded),
            title: Text(group,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          ListTile(
            leading: Icon(adult ? Icons.visibility : Icons.visibility_off,
                color: SfColors.pink),
            title: Text(adult
                ? 'Yetişkin grubu işaretini kaldır'
                : 'Yetişkin grubu olarak işaretle'),
            subtitle: Text(c.pinSet
                ? 'Kilit açıkken bu grup gizlenir.'
                : 'Gizlemek için Ayarlar\'dan bir şifre belirle.'),
            onTap: () async {
              Navigator.pop(sheet);
              if (adult && c.pinSet && !c.adultUnlocked) {
                if (!await unlockWithPin(context)) return;
              }
              await c.setGroupAdult(type, group, !adult);
            },
          ),
        ],
      ),
    ),
  );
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
      return const _Empty(
          icon: Icons.inbox_rounded, text: 'Bu listede içerik yok.');
    }
    if (_selected != null && !groups.contains(_selected)) _selected = null;
    List<MediaItem> itemsFor(String? g) =>
        g == null ? all : all.where((i) => i.group == g).toList();

    return LayoutBuilder(builder: (context, box) {
      final wide = box.maxWidth > 800;
      final groupList = ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _groupTile(null, 'Tümü', all.length, wide),
          for (final g in groups)
            _groupTile(g, g, all.where((i) => i.group == g).length, wide),
        ],
      );
      if (wide) {
        final items = itemsFor(_selected);
        final isLive = widget.type == ContentType.live;
        // Film ve diziler her zaman, canlı kanallar yalnızca yetişkin
        // gruplarında kutucuk olarak dizilir.
        final grid = !isLive ||
            (_selected != null && c.isGroupAdult(widget.type, _selected!));
        return Row(
          children: [
            SizedBox(
                width: isLive ? 270 : 300,
                child: FocusColumn(
                    title: 'Gruplar',
                    icon: Icons.folder_rounded,
                    child: groupList)),
            Expanded(
                child: isLive
                    ? LiveBrowser(
                        key: ValueKey('canli:$grid'), items: items, grid: grid)
                    : FocusColumn(
                        title: _selected ?? 'Tümü',
                        icon: Icons.movie_rounded,
                        // Grup değişince liste baştan başlasın.
                        child: ItemList(
                            key: ValueKey('kutular:$_selected'),
                            items: items,
                            grid: grid))),
          ],
        );
      }
      return groupList;
    });
  }

  Widget _groupTile(String? g, String label, int count, bool wide) {
    final colors = SfColors.forText(label);
    final selected = wide && _selected == g;
    return FocusCard(
      selected: selected,
      // Ekran açılınca kumanda "Tümü" grubundan başlasın.
      autofocus: g == null,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      builder: (context, focused) => Row(children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors),
            borderRadius: BorderRadius.circular(10),
            border: focused ? Border.all(color: Colors.white, width: 2) : null,
          ),
          child: Icon(g == null ? Icons.apps_rounded : Icons.folder_rounded,
              color: Colors.white, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: focused ? 16 : 15,
                  fontWeight: focused ? FontWeight.w800 : FontWeight.w500)),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: focused ? 0.3 : 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text('$count'),
        ),
      ]),
      onLongPress:
          g == null ? null : () => showGroupMenu(context, widget.type, g),
      onTap: () {
        setState(() => _selected = g);
        if (!wide) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(title: Text(label)),
                body: GradientBackground(
                  child: Builder(builder: (ctx) {
                    final items = g == null
                        ? IptvScope.of(ctx).itemsOf(widget.type)
                        : IptvScope.of(ctx)
                            .itemsOf(widget.type)
                            .where((i) => i.group == g)
                            .toList();
                    final grid = widget.type != ContentType.live ||
                        (g != null &&
                            IptvScope.of(ctx).isGroupAdult(widget.type, g));
                    return widget.type == ContentType.live
                        ? LiveBrowser(items: items, grid: grid)
                        : ItemList(items: items, grid: grid);
                  }),
                ),
              ),
            ),
          );
        }
      },
    );
  }
}

class ItemList extends StatelessWidget {
  final List<MediaItem> items;

  /// Yan yana kutucuklar (filmler, diziler ve yetişkin grupları için).
  final bool grid;
  const ItemList({super.key, required this.items, this.grid = false});

  @override
  Widget build(BuildContext context) {
    IptvScope.of(context); // favori ve rehber değişince yeniden çiz
    if (items.isEmpty) {
      return const _Empty(
          icon: Icons.inbox_rounded, text: 'Burada içerik yok.');
    }
    if (grid) {
      return ItemGrid(
          items: items,
          posters: items.first.type != ContentType.live,
          tile: (_, item) => ItemGridTile(item: item, playlist: items));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: items.length,
      itemBuilder: (_, i) => ItemTile(item: items[i], playlist: items),
    );
  }
}

class _Empty extends StatelessWidget {
  final IconData icon;
  final String text;
  final Widget? action;
  const _Empty({required this.icon, required this.text, this.action});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShaderMask(
              shaderCallback: (r) => SfColors.brand.createShader(r),
              child: Icon(icon, size: 72, color: Colors.white),
            ),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

class _FavoritesView extends StatelessWidget {
  const _FavoritesView();

  @override
  Widget build(BuildContext context) {
    final favs = IptvScope.of(context).favoriteItems;
    if (favs.isEmpty) {
      return const _Empty(
          icon: Icons.star_rounded,
          text:
              'Henüz favorin yok.\nKanalın yanındaki yıldıza dokunarak ekleyebilirsin.');
    }
    return ItemList(items: favs);
  }
}

/// Kullanıcının kendi listeleri.
class CustomListsView extends StatelessWidget {
  const CustomListsView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    final create = FilledButton.icon(
      onPressed: () async {
        final name = await askListName(context);
        if (name != null) await c.createList(name);
      },
      icon: const Icon(Icons.add),
      label: const Text('Yeni liste oluştur'),
    );
    if (c.customLists.isEmpty) {
      return _Empty(
        icon: Icons.queue_music_rounded,
        text:
            'Kendi kanal listelerini oluştur.\nBir kanala uzun basıp "Listeye ekle"yi seçerek doldurabilirsin.',
        action: create,
      );
    }
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        for (final l in c.customLists)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Material(
              borderRadius: BorderRadius.circular(18),
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => CustomListScreen(listId: l.id))),
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      SfColors.forText(l.name)[0].withValues(alpha: 0.7),
                      SfColors.forText(l.name)[1].withValues(alpha: 0.4),
                    ]),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.queue_music_rounded,
                          size: 34, color: Colors.white),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.name,
                                style: const TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.bold)),
                            Text('${c.itemsOfList(l).length} içerik',
                                style: const TextStyle(color: Colors.white70)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Center(child: create),
        const SizedBox(height: 24),
      ],
    );
  }
}

/// Rehber: canlı kanallarda şu an ve sonra ne var.
class GuideView extends StatefulWidget {
  const GuideView({super.key});

  @override
  State<GuideView> createState() => _GuideViewState();
}

class _GuideViewState extends State<GuideView>
    with AutomaticKeepAliveClientMixin {
  String? _group;
  bool _onlyWithEpg = true;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final c = IptvScope.of(context);
    final groups = c.groupsOf(ContentType.live);
    if (_group != null && !groups.contains(_group)) _group = null;
    var items = c.live.where((i) => _group == null || i.group == _group);
    if (_onlyWithEpg && c.hasEpg) {
      items = items.where((i) => c.upcoming(i, limit: 1).isNotEmpty);
    }
    final list = items.toList();

    Widget chip(String label, String? value) => Padding(
          padding: const EdgeInsets.only(right: 6),
          child: ChoiceChip(
            label: Text(label),
            selected: _group == value,
            selectedColor: SfColors.pink,
            onSelected: (_) => setState(() => _group = value),
          ),
        );

    return Column(
      children: [
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            children: [
              chip('Tümü', null),
              for (final g in groups) chip(g, g),
            ],
          ),
        ),
        if (c.hasEpg)
          SwitchListTile(
            dense: true,
            title: const Text('Yalnızca rehberi olan kanallar'),
            value: _onlyWithEpg,
            onChanged: (v) => setState(() => _onlyWithEpg = v),
          ),
        Expanded(
          child: !c.hasEpg
              ? _Empty(
                  icon: Icons.event_note_rounded,
                  text: c.epgLoading
                      ? 'Yayın rehberi yükleniyor...'
                      : (c.settings.autoEpg
                          ? 'Bu liste için rehber bulunamadı.\nAyarlar\'dan bir XMLTV rehber bağlantısı ekleyebilir ya da kanala uzun basıp yayın akışına bakabilirsin.'
                          : 'Rehber kapalı. Ayarlar\'dan açabilirsin.'),
                )
              : list.isEmpty
                  ? const _Empty(
                      icon: Icons.event_busy_rounded,
                      text: 'Bu grupta rehberi olan kanal yok.')
                  : ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (_, i) =>
                          _GuideRow(item: list[i], playlist: list),
                    ),
        ),
      ],
    );
  }
}

class _GuideRow extends StatelessWidget {
  final MediaItem item;
  final List<MediaItem> playlist;
  const _GuideRow({required this.item, required this.playlist});

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    final progs = c.upcoming(item, limit: 3);
    final now = DateTime.now().toUtc();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Material(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => ItemTile.open(context, item, playlist: playlist),
          onLongPress: () => showEpgSheet(context, item),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(children: [
                  Logo(
                      url: item.logo,
                      type: item.type,
                      name: item.name,
                      size: 54),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 64,
                    child: Text(item.name, translate: false,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11)),
                  ),
                ]),
                const SizedBox(width: 10),
                Expanded(
                  child: progs.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.only(top: 16),
                          child: Text('Rehber bilgisi yok',
                              style: TextStyle(color: Colors.white54)),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final p in progs)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 1),
                                        decoration: BoxDecoration(
                                          color: p.isNow(now)
                                              ? SfColors.pink
                                              : Colors.white12,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                            p.isNow(now)
                                                ? 'ŞİMDİ'
                                                : hm(p.start),
                                            style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold)),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(p.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                                fontWeight: p.isNow(now)
                                                    ? FontWeight.bold
                                                    : FontWeight.normal)),
                                      ),
                                    ]),
                                    if (p.isNow(now))
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: EpgProgress(program: p),
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                ),
                IconButton(
                  style: tvIconStyle,
                  tooltip: tr('Yayın akışı'),
                  icon: const Icon(Icons.event_note, color: SfColors.orange),
                  onPressed: () => showEpgSheet(context, item),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
