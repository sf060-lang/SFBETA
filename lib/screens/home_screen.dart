import 'dart:math';

import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../state/iptv_controller.dart';
import '../theme.dart';
import '../widgets/announcement_card.dart';
import '../widgets/clock.dart';
import '../widgets/item_tile.dart';
import '../widgets/radio_bar.dart';
import '../widgets/source_dialog.dart';
import '../widgets/update_dialog.dart';
import '../widgets/weather_card.dart';
import '../widgets/language_dialog.dart';
import 'iptv_screen.dart';
import 'new_items_screen.dart';
import 'radio_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'sources_screen.dart';

/// Ana ekran: karşılama ve bölüm kutuları.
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
    final hasSource = c.active != null;
    final tiles = [
      _Tile(
          'Canlı TV',
          Icons.live_tv_rounded,
          c.loading ? 'Kanallar yükleniyor...' : '${c.live.length} kanal',
          SfColors.palette[0], () => _openIptv(context, IptvScreen.tabLive)),
      _Tile('Filmler', Icons.movie_rounded, '${c.movies.length} film',
          SfColors.palette[1], () => _openIptv(context, IptvScreen.tabMovies)),
      _Tile('Diziler', Icons.video_library_rounded, '${c.series.length} dizi',
          SfColors.palette[4], () => _openIptv(context, IptvScreen.tabSeries)),
      _Tile('Radyo', Icons.radio_rounded, 'Türkiye ve dünya',
          SfColors.palette[3], () {
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => const RadioScreen()));
      }),
    ];

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: LayoutBuilder(builder: (context, box) {
            final width = box.maxWidth - 32;
            return Center(
              child: SizedBox(
                width: width,
                child: CustomScrollView(
                  // Büyüyen kutunun kenarı kesilmesin.
                  clipBehavior: Clip.none,
                  slivers: [
                    SliverToBoxAdapter(child: _header(context, c, width > 680)),
                    SliverToBoxAdapter(child: _expiryWarnings(c)),
                    SliverToBoxAdapter(child: _announcements(c)),
                    SliverToBoxAdapter(child: WeatherCard(weather: c.weather)),
                    SliverToBoxAdapter(child: RadioBar(radio: c.radio)),
                    if (!hasSource)
                      SliverToBoxAdapter(child: _addListCard(context)),
                    if (c.availableUpdate != null)
                      SliverToBoxAdapter(child: _appUpdateBanner(context, c)),
                    if (c.updateMessage != null)
                      SliverToBoxAdapter(child: _updateBanner(context, c)),
                    _tiles(tiles, hasSource),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  /// Bölüm kutuları: üsttekilerden kalan yerin tamamını kaplar. Yer çok
  /// azsa kutular küçülmez, ekran kayar.
  Widget _tiles(List<_Tile> tiles, bool hasSource) {
    const gap = 12.0, bottom = 16.0, least = 130.0;
    return SliverLayoutBuilder(builder: (context, box) {
      final width = box.crossAxisExtent;
      final free = box.viewportMainAxisExtent -
          box.precedingScrollExtent -
          gap -
          bottom;
      Size tile(int cols) {
        final rows = (tiles.length / cols).ceil();
        return Size((width - gap * (cols - 1)) / cols,
            max(least, (free - gap * (rows - 1)) / rows));
      }

      // Kutuların kareye en yakın olduğu dizilim: televizyonda yan yana dört,
      // telefonda ikişer.
      double off(int cols) => log(tile(cols).aspectRatio).abs();
      final cols =
          const [2, 4, 1].reduce((a, b) => off(b) < off(a) ? b : a);
      final size = tile(cols);
      return SliverPadding(
        padding: const EdgeInsets.only(top: gap, bottom: bottom),
        sliver: SliverGrid.count(
          crossAxisCount: cols,
          mainAxisSpacing: gap,
          crossAxisSpacing: gap,
          childAspectRatio: size.aspectRatio,
          children: [
            for (final (i, t) in tiles.indexed)
              // Liste varken kumanda ilk kutudan başlasın.
              _TileCard(t,
                  key: ValueKey('kutu:${t.title}:$hasSource'),
                  side: size.shortestSide,
                  autofocus: hasSource && i == 0),
          ],
        ),
      );
    });
  }

  /// Solda ad ve karşılama; sağda saat, altında düğmeler, onların altında
  /// IPTV bitiş tarihi.
  Widget _header(BuildContext context, IptvController c, bool wide) {
    final account = c.activeAccount;
    final expiry = account == null ? null : _ExpiryChip(account);
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dar telefonda düğmelere yer açmak için küçülür.
                  const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: GradientText('SFBETA',
                        style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 3)),
                  ),
                  Text('${greeting()}, hoş geldin!',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 15)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Padding(
                  padding: EdgeInsetsDirectional.only(end: 6),
                  child: ClockText(style: TextStyle(fontSize: 26, height: 1.1)),
                ),
                Row(mainAxisSize: MainAxisSize.min, children: _buttons(context, c)),
                if (wide && expiry != null) ...[
                  const SizedBox(height: 4),
                  expiry,
                ],
              ],
            ),
          ]),
          // Telefonda adın yanına sığmaz, kendi satırında durur.
          if (!wide && expiry != null) ...[const SizedBox(height: 6), expiry],
        ],
      ),
    );
  }

  List<Widget> _buttons(BuildContext context, IptvController c) => [
        for (final (tip, icon, onTap) in [
          if (c.active != null)
            (
              'Ara',
              Icons.search_rounded,
              () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SearchScreen()));
              }
            ),
          if (c.sources.isNotEmpty)
            (
              'Kullanıcı değiştir',
              Icons.switch_account_rounded,
              () {
                chooseSource(context);
              }
            ),
          (
            'Dil',
            Icons.language_rounded,
            () {
              chooseLanguage(context);
            }
          ),
          (
            'Ayarlar',
            Icons.settings_rounded,
            () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()));
            }
          ),
        ])
          IconButton(
            style: tvIconStyle,
            tooltip: tr(tip),
            icon: Icon(icon, size: 28),
            onPressed: onTap,
          ),
      ];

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

  /// Henüz liste yokken görünen ekleme kutusu.
  Widget _addListCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: SfColors.brand,
        borderRadius: BorderRadius.circular(26),
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Başlamak için kendi IPTV listeni ekle.',
              style: TextStyle(color: Colors.white, fontSize: 15)),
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
            icon: const Icon(Icons.add),
            label: const Text('Liste ekle'),
          ),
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
  final bool autofocus;

  /// Kutunun kısa kenarı; simge ve yazılar buna göre büyür.
  final double side;
  const _TileCard(this.t,
      {super.key, required this.side, this.autofocus = false});

  @override
  State<_TileCard> createState() => _TileCardState();
}

class _TileCardState extends State<_TileCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final k = (widget.side / 140).clamp(1.0, 2.0);
    return AnimatedScale(
      scale: _focused ? 1.03 : 1.0,
      duration: const Duration(milliseconds: 150),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          autofocus: widget.autofocus,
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
            padding: EdgeInsets.all(12 * k),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12 * k),
                  ),
                  padding: EdgeInsets.all(8 * k),
                  child: Icon(t.icon, color: Colors.white, size: 28 * k),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(t.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 17 * k,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                    Text(t.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: Colors.white70, fontSize: 12 + 3 * (k - 1))),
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
