import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../state/iptv_controller.dart';
import '../theme.dart';
import '../widgets/announcement_card.dart';
import '../widgets/clock.dart';
import '../widgets/item_tile.dart';
import '../widgets/update_dialog.dart';
import '../widgets/weather_card.dart';
import '../widgets/language_dialog.dart';
import 'iptv_screen.dart';
import 'new_items_screen.dart';
import 'pick_watch_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'sources_screen.dart';

/// Ana ekran: karşılama, IPTV bölümü ve hızlı geçiş kutuları.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static String greeting() {
    final h = DateTime.now().hour;
    if (h < 6) return 'İyi geceler';
    if (h < 12) return 'Günaydın';
    if (h < 18) return 'İyi günler';
    return 'İyi akşamlar';
  }

  void _openIptv(BuildContext context, int tab) {
    final c = IptvScope.of(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => c.active == null
            ? const SourcesScreen()
            : IptvScreen(initialTab: tab),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    final tiles = [
      _Tile('Canlı TV', Icons.live_tv_rounded, '${c.live.length} kanal',
          SfColors.palette[0], () => _openIptv(context, IptvScreen.tabLive)),
      _Tile(
          'Rehber',
          Icons.event_note_rounded,
          c.hasEpg ? 'Şimdi ve sonra' : 'Yayın akışı',
          SfColors.palette[2],
          () => _openIptv(context, IptvScreen.tabGuide)),
      _Tile('Filmler', Icons.movie_rounded, '${c.movies.length} film',
          SfColors.palette[1], () => _openIptv(context, IptvScreen.tabMovies)),
      _Tile('Diziler', Icons.video_library_rounded, '${c.series.length} dizi',
          SfColors.palette[4], () => _openIptv(context, IptvScreen.tabSeries)),
      _Tile('Favoriler', Icons.star_rounded, '${c.favoriteItems.length} içerik',
          SfColors.palette[5], () => _openIptv(context, IptvScreen.tabFav)),
      _Tile(
          'Listelerim',
          Icons.queue_music_rounded,
          '${c.customLists.length} liste',
          SfColors.palette[3],
          () => _openIptv(context, IptvScreen.tabLists)),
      _Tile('Kaynaklar', Icons.dns_rounded, '${c.sources.length} kaynak',
          SfColors.palette[6], () {
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => const SourcesScreen()));
      }),
      _Tile('SEÇ İZLE', Icons.local_movies_rounded, 'Ücretsiz klasik filmler',
          SfColors.palette[4], () {
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const PickWatchScreen()));
      }),
      _Tile('Ayarlar', Icons.settings_rounded, 'Kilit, güncelleme, oynatma',
          SfColors.palette[7], () {
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
      }),
    ];

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: LayoutBuilder(builder: (context, box) {
            final width = box.maxWidth.clamp(0.0, 1100.0) - 32;
            final cols = width > 900 ? 4 : (width > 560 ? 3 : 2);
            return Center(
              child: SizedBox(
                width: width,
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(child: _header(context, c, width > 680)),
                    SliverToBoxAdapter(child: _expiryWarnings(c)),
                    SliverToBoxAdapter(child: _announcements(c)),
                    SliverToBoxAdapter(child: WeatherCard(weather: c.weather)),
                    SliverToBoxAdapter(child: _hero(context, c)),
                    if (c.availableUpdate != null)
                      SliverToBoxAdapter(child: _appUpdateBanner(context, c)),
                    if (c.updateMessage != null)
                      SliverToBoxAdapter(child: _updateBanner(context, c)),
                    SliverPadding(
                      padding: const EdgeInsets.only(top: 12, bottom: 24),
                      sliver: SliverGrid.count(
                        crossAxisCount: cols,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.25,
                        children: [for (final t in tiles) _TileCard(t)],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, IptvController c, bool wide) {
    const clock = ClockText(style: TextStyle(fontSize: 26));
    final account = c.activeAccount;
    final expiry = account == null ? null : _ExpiryChip(account);
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 12),
      child: Column(children: [
        _headerRow(context, c, [
          if (wide)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  clock,
                  if (expiry != null) ...[const SizedBox(height: 4), expiry],
                ],
              ),
            ),
        ]),
        // Telefonda başlığın yanında yer kalmadığı için alt satırda.
        if (!wide)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(children: [
              clock,
              const SizedBox(width: 12),
              Expanded(
                child: Align(
                    alignment: Alignment.centerRight,
                    child: expiry ?? const SizedBox.shrink()),
              ),
            ]),
          ),
      ]),
    );
  }

  /// Süresi 7 günden az kalan her kaynak için bir uyarı.
  Widget _expiryWarnings(IptvController c) {
    return MinuteBuilder(
      builder: (context, now) => Column(children: [
        for (final (source, account) in c.expiringSources(now))
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              decoration: BoxDecoration(
                color: _expiryColor(account, now).withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _expiryColor(account, now)),
              ),
              child: ListTile(
                leading: Icon(Icons.warning_amber_rounded,
                    color: _expiryColor(account, now), size: 32),
                title: Text(
                    account.isExpired(now)
                        ? '${source.name}: IPTV süresi doldu'
                        : '${source.name}: IPTV süresi bitiyor, ${account.remainingText(now)}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: account.expiresAt == null
                    ? null
                    : Text('Bitiş: ${account.dateText} '
                        '${hm(account.expiresAt!.toUtc())}'),
              ),
            ),
          ),
      ]),
    );
  }

  Widget _announcements(IptvController c) => Column(children: [
        for (final a in c.visibleAnnouncements(DateTime.now()).take(3))
          AnnouncementCard(
              key: ValueKey('duyuru:${a.id}'),
              announcement: a,
              onDismiss: () => c.dismissAnnouncement(a)),
      ]);

  static Color _expiryColor(AccountInfo a, DateTime now) => a.isExpired(now)
      ? Colors.redAccent
      : (a.needsWarning(now) ? SfColors.yellow : SfColors.green);

  Widget _headerRow(
      BuildContext context, IptvController c, List<Widget> corner) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const GradientText('SFBETA',
                  style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3)),
              Text('${greeting()}, hoş geldin!',
                  style:
                      const TextStyle(color: Colors.white70, fontSize: 15)),
            ],
          ),
        ),
        ...corner,
        if (c.active != null)
          IconButton(
            style: tvIconStyle,
            tooltip: tr('Ara'),
            icon: const Icon(Icons.search_rounded, size: 28),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SearchScreen())),
          ),
        IconButton(
          style: tvIconStyle,
          tooltip: tr('Dil'),
          icon: const Icon(Icons.language_rounded, size: 28),
          onPressed: () => chooseLanguage(context),
        ),
        IconButton(
          style: tvIconStyle,
          tooltip: tr('Ayarlar'),
          icon: const Icon(Icons.settings_rounded, size: 28),
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const SettingsScreen())),
        ),
      ],
    );
  }

  Widget _hero(BuildContext context, IptvController c) {
    final hasSource = c.active != null;
    return Container(
      decoration: BoxDecoration(
        gradient: SfColors.brand,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
              color: SfColors.pink.withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 10)),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('IPTV',
                    style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: Colors.white)),
                const SizedBox(height: 4),
                Text(
                  !hasSource
                      ? 'Başlamak için kendi IPTV listeni ekle.'
                      : c.loading
                          ? 'Kanallar yükleniyor...'
                          : '${c.active!.name} · ${c.live.length} canlı kanal',
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
                if (hasSource && c.lastRefresh != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      c.refreshingInBackground
                          ? 'Liste güncelleniyor...'
                          : 'Son güncelleme: ${_when(c.lastRefresh!)}',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  autofocus: true,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: SfColors.purple,
                    side: const BorderSide(color: Colors.transparent, width: 3),
                  ).copyWith(
                    side: WidgetStateProperty.resolveWith((st) =>
                        st.contains(WidgetState.focused)
                            ? const BorderSide(color: SfColors.yellow, width: 4)
                            : null),
                  ),
                  onPressed: () => _openIptv(context, IptvScreen.tabLive),
                  icon: Icon(hasSource ? Icons.play_arrow_rounded : Icons.add),
                  label: Text(hasSource ? 'İzlemeye başla' : 'Liste ekle'),
                ),
              ],
            ),
          ),
          const Icon(Icons.connected_tv_rounded,
              size: 84, color: Colors.white24),
        ],
      ),
    );
  }

  Widget _appUpdateBanner(BuildContext context, IptvController c) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [
            SfColors.green.withValues(alpha: 0.35),
            SfColors.cyan.withValues(alpha: 0.25),
          ]),
          borderRadius: BorderRadius.circular(16),
        ),
        child: ListTile(
          leading: const Icon(Icons.system_update_rounded,
              color: SfColors.green, size: 32),
          title: Text('Yeni sürüm hazır: ${c.availableUpdate!.version}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('Yüklü sürüm: ${c.appVersion}'),
          trailing: FilledButton(
            onPressed: () => showUpdateDialog(context),
            child: const Text('Güncelle'),
          ),
        ),
      ),
    );
  }

  Widget _updateBanner(BuildContext context, IptvController c) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        decoration: BoxDecoration(
          color: SfColors.green.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: SfColors.green.withValues(alpha: 0.5)),
        ),
        // Kumanda vurgusu kutunun zemininin üstünde görünsün.
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
          leading: const Icon(Icons.auto_awesome, color: SfColors.green),
          title: Text(c.updateMessage!),
          subtitle: c.addedItems.isEmpty
              ? null
              : Text(
                  '${c.addedItems.take(3).map((i) => i.name).join(', ')}'
                  '${c.addedItems.length > 3 ? '...' : ''}',
                  translate: false,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
          onTap: c.addedItems.isEmpty
              ? null
              : () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const NewItemsScreen())),
          trailing: IconButton(
            style: tvIconStyle,
            icon: const Icon(Icons.close),
            onPressed: c.clearUpdateMessage,
          ),
        )),
      ),
    );
  }

  static String _when(DateTime t) {
    final now = DateTime.now();
    final sameDay =
        t.year == now.year && t.month == now.month && t.day == now.day;
    final time = hm(t.toUtc());
    return sameDay ? 'bugün $time' : '${t.day}.${t.month}.${t.year} $time';
  }
}

/// Köşedeki IPTV bitiş tarihi.
class _ExpiryChip extends StatelessWidget {
  final AccountInfo account;
  const _ExpiryChip(this.account);

  @override
  Widget build(BuildContext context) {
    return MinuteBuilder(builder: (context, now) {
      final color = HomeScreen._expiryColor(account, now);
      final left = account.remainingText(now);
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.7)),
        ),
        child: Text(
          'IPTV bitiş: ${account.dateText}${left.isEmpty ? '' : ' · $left'}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      );
    });
  }
}

class _Tile {
  final String title;
  final IconData icon;
  final String subtitle;
  final List<Color> colors;
  final VoidCallback onTap;
  _Tile(this.title, this.icon, this.subtitle, this.colors, this.onTap);
}

class _TileCard extends StatefulWidget {
  final _Tile t;
  const _TileCard(this.t);

  @override
  State<_TileCard> createState() => _TileCardState();
}

class _TileCardState extends State<_TileCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return AnimatedScale(
      scale: _focused ? 1.05 : 1.0,
      duration: const Duration(milliseconds: 150),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: t.onTap,
          onFocusChange: (f) => setState(() => _focused = f),
          focusColor: Colors.white.withValues(alpha: 0.15),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  t.colors[0].withValues(alpha: 0.85),
                  t.colors[1].withValues(alpha: 0.85),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                  color: _focused ? Colors.white : Colors.transparent,
                  width: 3),
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Icon(t.icon, color: Colors.white, size: 26),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(t.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                    Text(t.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12)),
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
