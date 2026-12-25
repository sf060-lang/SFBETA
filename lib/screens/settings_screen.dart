import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../state/iptv_controller.dart';
import '../theme.dart';
import '../widgets/focus_card.dart';
import '../widgets/item_tile.dart';
import '../widgets/pin_dialog.dart';
import '../widgets/update_dialog.dart';
import '../widgets/language_dialog.dart';
import 'guide_screen.dart';
import 'sources_screen.dart';
import 'new_items_screen.dart';
import 'pick_watch_screen.dart';
import 'speed_test_screen.dart';
import 'vpn_screen.dart';
import 'whats_new_screen.dart';
import '../widgets/weather_card.dart';
import '../widgets/tv_field.dart';

/// Bir ayar kutucuğu.
class _Tile {
  final String title;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  /// Açılıp kapanan ayarlarda durum; diğerlerinde null.
  final bool? on;

  /// Başlık ve değer ürün adı ya da dil adıysa çevrilmez.
  final bool translate;
  const _Tile(this.title, this.icon, this.onTap,
      {this.value = '', this.on, this.translate = true});
}

/// Aynı başlık altındaki kutucuklar.
class _Group {
  final String title;
  final List<Color> colors;
  final List<_Tile> tiles;
  const _Group(this.title, this.colors, this.tiles);
}

/// Ayarlar: başlıklar altında toplanmış kutucuklar.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _gap = 10.0;
  final _nodes = <String, FocusNode>{};

  /// Ekrandaki satırlar; kumandayla yukarı ve aşağı gezinirken kullanılır.
  var _rowsOnScreen = <List<FocusNode>>[];

  /// Kısa bir satırdan geçince dönülecek sütun.
  int _column = 0;

  FocusNode _node(String id) =>
      _nodes.putIfAbsent(id, () => FocusNode(debugLabel: 'ayar:$id'));

  @override
  void dispose() {
    for (final n in _nodes.values) {
      n.dispose();
    }
    super.dispose();
  }

  void _toast(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  void _push(Widget screen) => Navigator.push(
      context, MaterialPageRoute<void>(builder: (_) => screen));

  /// Yukarı/aşağı komşu satıra geçer. Kısa satırlar (ör. İnternet) sağdaki
  /// sütunlardayken de atlanmaz.
  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    final rows = _rowsOnScreen;
    final r = rows.indexWhere((row) => row.any((n) => n.hasPrimaryFocus));
    if (r < 0) return KeyEventResult.ignored;
    final col = rows[r].indexWhere((n) => n.hasPrimaryFocus);
    // Kısa satırda sütun sona yaslanır; asıl sütun unutulmaz.
    if (col != _column.clamp(0, rows[r].length - 1)) _column = col;
    FocusNode? to;
    if (k == LogicalKeyboardKey.arrowDown || k == LogicalKeyboardKey.arrowUp) {
      final next = r + (k == LogicalKeyboardKey.arrowDown ? 1 : -1);
      // İlk satırın üstünde ekran başlığı var.
      if (next < 0) return KeyEventResult.ignored;
      if (next >= rows.length) return KeyEventResult.handled;
      to = rows[next][_column.clamp(0, rows[next].length - 1)];
    } else if (k == LogicalKeyboardKey.arrowLeft ||
        k == LogicalKeyboardKey.arrowRight) {
      // Arapçada kutucuklar sağdan sola dizilir.
      final rtl = Directionality.of(context) == TextDirection.rtl;
      final next = col + ((k == LogicalKeyboardKey.arrowRight) != rtl ? 1 : -1);
      if (next < 0 || next >= rows[r].length) return KeyEventResult.handled;
      _column = next;
      to = rows[r][next];
    }
    if (to == null) return KeyEventResult.ignored;
    to.requestFocus();
    final target = to.context;
    if (target != null) {
      Scrollable.ensureVisible(target,
          alignment: 0.5, duration: const Duration(milliseconds: 150));
    }
    return KeyEventResult.handled;
  }

  /// Seçenekleri pencerede gösterir; iptalde null döner.
  Future<T?> _choose<T>(
          String title, String note, T selected, List<(T, String)> options) =>
      showDialog<T>(
        context: context,
        builder: (context) => SimpleDialog(
          backgroundColor: SfColors.surface,
          title: Text(title),
          children: [
            if (note.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Text(note,
                      style:
                          const TextStyle(fontSize: 14, color: Colors.white70)),
                ),
              ),
            for (final (value, label) in options)
              ListTile(
                autofocus: value == selected,
                leading: Icon(
                    value == selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: value == selected ? SfColors.pink : null),
                title: Text(label),
                onTap: () => Navigator.pop(context, value),
              ),
          ],
        ),
      );

  Future<void> _checkUpdate(IptvController c) async {
    if (c.checkingUpdate) return;
    if (c.availableUpdate != null) {
      await showUpdateDialog(context);
      return;
    }
    final u = await c.checkForUpdate(manual: true);
    if (!mounted) return;
    if (u != null) {
      await showUpdateDialog(context);
    } else if (c.updateCheckError == null) {
      _toast('En son sürümü kullanıyorsun.');
    }
  }

  void _reload(IptvController c) {
    if (!c.loading && !c.refreshingInBackground) c.reload();
    _toast('Liste güncelleniyor...');
  }

  Future<void> _clearFavorites(IptvController c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Favoriler silinsin mi?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Vazgeç')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sil')),
        ],
      ),
    );
    if (ok == true) await c.clearFavorites();
  }

  Future<void> _customAgent(IptvController c) async {
    final v = await showDialog<String>(
        context: context,
        builder: (_) => _AgentDialog(c.settings.customUserAgent));
    if (v != null) {
      await c.updateSettings(c.settings.copyWith(customUserAgent: v.trim()));
    }
  }

  Future<void> _agent(IptvController c) async {
    final s = c.settings;
    final v = await _choose(
        'Oynatıcı kimliği (User-Agent)',
        'Yalnızca sağlayıcın isterse değiştir.',
        s.userAgentMode, const [
      (UserAgentMode.vlc, 'VLC'),
      (UserAgentMode.player, 'SFBETA'),
      (UserAgentMode.custom, 'Özel'),
    ]);
    if (v == null) return;
    await c.updateSettings(s.copyWith(userAgentMode: v));
    if (v == UserAgentMode.custom && mounted) await _customAgent(c);
  }

  Future<void> _engine(IptvController c) async {
    final v = await _choose(
        'Oynatıcı motoru',
        'İlk denenecek oynatıcıyı seç. Yayın açılmazsa sıradaki oynatıcı kendiliğinden denenir. '
            'Otomatik çoğu kanal için uygundur.',
        c.settings.playerEngine,
        [for (final e in PlayerEngine.values) (e, _engineLabel(e))]);
    if (v != null) await c.updateSettings(c.settings.copyWith(playerEngine: v));
  }

  Future<void> _format(IptvController c) async {
    final v = await _choose(
        'Canlı yayın biçimi (Xtream)',
        'Kanallar açılmıyorsa diğer biçimi dene. TS çoğu sunucuda çalışır.',
        c.settings.liveFormat,
        const [(LiveFormat.ts, 'TS'), (LiveFormat.m3u8, 'HLS (m3u8)')]);
    if (v != null) await c.updateSettings(c.settings.copyWith(liveFormat: v));
  }

  Future<void> _timeout(IptvController c) async {
    final v = await _choose(
        'Bağlantı bekleme süresi',
        'İnternetin yavaşsa süreyi uzat.',
        _nearestTimeout(c.settings.networkTimeoutSeconds),
        [for (final v in const [10, 20, 30, 45, 60]) (v, '$v saniye')]);
    if (v != null) {
      await c.updateSettings(c.settings.copyWith(networkTimeoutSeconds: v));
    }
  }

  static String _engineLabel(PlayerEngine e) => switch (e) {
        PlayerEngine.auto => 'Otomatik',
        PlayerEngine.exo => 'ExoPlayer',
        PlayerEngine.mpv => 'MPV',
        PlayerEngine.vlc => 'VLC',
      };

  List<_Group> _groups(IptvController c) {
    final s = c.settings;
    final w = c.weather;
    final last = c.lastRefresh;
    _Tile toggle(String title, IconData icon, bool on,
            AppSettings Function(bool) change) =>
        _Tile(title, icon, () => c.updateSettings(change(!on)),
            on: on, value: on ? 'Etkin' : 'Kapalı');
    return [
      _Group('Genel', SfColors.palette[1], [
        _Tile('Dil / Language', Icons.language_rounded,
            () => chooseLanguage(context),
            value: AppLanguage.names[AppLanguage.current.value]!,
            translate: false),
        _Tile('Kullanım kılavuzu', Icons.menu_book_rounded,
            () => _push(const GuideScreen()),
            value: 'Kullanım, sorun çözme, destek'),
        _Tile('Yenilikler', Icons.auto_awesome_rounded,
            () => WhatsNewScreen.openAll(context),
            value: 'Sürümlerde neler değişti?'),
        _Tile('SEÇ İZLE', Icons.local_movies_rounded,
            () => _push(const PickWatchScreen()),
            value: 'Ücretsiz klasik filmler'),
        _Tile('Uygulama sürümü', Icons.system_update_rounded,
            () => _checkUpdate(c),
            value: c.checkingUpdate
                ? 'Yeni sürüm denetleniyor...'
                : c.availableUpdate != null
                    ? 'Yeni sürüm hazır: ${c.availableUpdate!.version}'
                    : c.updateCheckError != null
                        ? 'Denetlenemedi: ${c.updateCheckError}'
                        : '${c.appVersion.isEmpty ? 'SFBETA' : c.appVersion} · Denetle'),
        toggle('Açılışta yeni sürümü denetle', Icons.autorenew_rounded,
            s.autoUpdateCheck, (v) => s.copyWith(autoUpdateCheck: v)),
        _Tile(
            'Hakkında',
            Icons.info_outline_rounded,
            () => showAboutDialog(
                  context: context,
                  applicationName: 'SFBETA',
                  applicationVersion: c.appVersion,
                  applicationLegalese: tr(
                      'Kendi IPTV listeni oynatır. Uygulamada kanal ya da yayın yoktur.'),
                ),
            value: 'SFBETA'),
      ]),
      _Group('Listeler ve kanallar', SfColors.palette[0], [
        _Tile('Kaynaklar', Icons.dns_rounded,
            () => _push(const SourcesScreen()),
            value: c.active == null
                ? '${c.sources.length} kayıtlı liste'
                : 'Etkin: ${c.active!.name}'),
        _Tile('Yeni liste ekle', Icons.add_rounded,
            () => _push(const LoginChoiceScreen())),
        if (c.active != null)
          _Tile('Şimdi güncelle', Icons.refresh_rounded, () => _reload(c),
              value: last == null
                  ? 'Henüz yok'
                  : 'Son güncelleme: ${last.day}.${last.month}.${last.year} ${hm(last.toUtc())}'),
        toggle('Kanalları 24 saatte bir güncelle', Icons.update_rounded,
            s.autoRefreshDaily, (v) => s.copyWith(autoRefreshDaily: v)),
        if (c.addedItems.isNotEmpty)
          _Tile('Yeni eklenenler', Icons.fiber_new_rounded,
              () => _push(const NewItemsScreen()),
              value: '${c.addedItems.length} içerik'),
        toggle('Rehberi otomatik yükle', Icons.event_note_rounded, s.autoEpg,
            (v) => s.copyWith(autoEpg: v)),
        if (c.favorites.isNotEmpty)
          _Tile('Favorileri temizle', Icons.star_outline_rounded,
              () => _clearFavorites(c),
              value: '${c.favorites.length} içerik'),
      ]),
      _Group('İnternet', SfColors.palette[3], [
        _Tile('İnternet hız testi', Icons.speed_rounded,
            () => _push(const SpeedTestScreen()),
            value: 'IPTV için yeterli mi?'),
        _Tile('Ücretsiz VPN', Icons.vpn_key_rounded,
            () => _push(const VpnScreen()),
            value: 'Uygulamayı kur ve aç'),
      ]),
      _Group('Yetişkin içerik kilidi', SfColors.palette[2], _lockTiles(c)),
      _Group('Oynatma', SfColors.palette[4], [
        _Tile('Oynatıcı motoru', Icons.smart_display_rounded,
            () => _engine(c),
            value: _engineLabel(s.playerEngine)),
        _Tile('Canlı yayın biçimi (Xtream)', Icons.live_tv_rounded,
            () => _format(c),
            value: s.liveFormat == LiveFormat.ts ? 'TS' : 'HLS (m3u8)'),
        toggle('Açılmazsa diğer biçimi otomatik dene', Icons.swap_horiz_rounded,
            s.autoRetryOtherFormat,
            (v) => s.copyWith(autoRetryOtherFormat: v)),
        _Tile('Bağlantı bekleme süresi', Icons.timer_outlined,
            () => _timeout(c),
            value: '${s.networkTimeoutSeconds} saniye'),
        _Tile('Oynatıcı kimliği (User-Agent)', Icons.badge_outlined,
            () => _agent(c),
            value: switch (s.userAgentMode) {
              UserAgentMode.vlc => 'VLC',
              UserAgentMode.player => 'SFBETA',
              UserAgentMode.custom => 'Özel',
            }),
        if (s.userAgentMode == UserAgentMode.custom)
          _Tile('Özel User-Agent', Icons.edit_rounded, () => _customAgent(c),
              value: s.customUserAgent.trim().isEmpty
                  ? 'Belirlenmedi'
                  : s.customUserAgent),
        _Tile('Oynatma ayarlarını sıfırla', Icons.restore_rounded, () async {
          await c.updateSettings(const AppSettings());
          if (mounted) _toast('Oynatma ayarları sıfırlandı.');
        }),
      ]),
      _Group('Hava durumu', SfColors.palette[5], [
        _Tile('Hava durumu konumu', Icons.location_on_rounded,
            () => askWeatherLocation(context, w),
            value: w.locating
                ? 'Konum bulunuyor...'
                : w.place?.label ?? 'Belirlenmedi'),
        if (w.place != null)
          _Tile('Konumu kaldır', Icons.location_off_rounded, w.clearPlace,
              value: 'Ana sayfada hava durumu gösterilmez.'),
      ]),
    ];
  }

  List<_Tile> _lockTiles(IptvController c) {
    if (!c.pinSet) {
      return [
        _Tile('Şifre belirle', Icons.shield_outlined, () async {
          final pin = await askPin(context,
              title: 'Yeni şifre',
              message:
                  'Yetişkin kanalları şifreyle gizlenir. En az 4 rakamlı bir şifre belirle.',
              confirm: true);
          if (pin == null) return;
          await c.setPin(pin);
          if (mounted) {
            _toast('Kilit açıldı: yetişkin kanallar artık gizli.');
          }
        }, value: 'Yetişkin kanalları gizler'),
      ];
    }
    return [
      c.adultUnlocked
          ? _Tile('Kilitle', Icons.lock_open_rounded, c.lockAdult,
              value: 'Gizli kanallar görünüyor')
          : _Tile('Kilidi aç', Icons.lock_rounded,
              () => unlockWithPin(context),
              value: '${c.hiddenCount} içerik gizli'),
      _Tile('Gizlenen grupları seç', Icons.checklist_rounded, () async {
        if (!await unlockWithPin(context)) return;
        if (mounted) _push(const AdultGroupsScreen());
      }),
      _Tile('Şifreyi değiştir', Icons.password_rounded, () async {
        final old = await askPin(context, title: 'Mevcut şifre');
        if (old == null) return;
        final right = await c.storage.checkPin(old);
        if (!mounted) return;
        if (!right) {
          _toast('Şifre yanlış.');
          return;
        }
        final pin = await askPin(context, title: 'Yeni şifre', confirm: true);
        if (pin == null) return;
        await c.setPin(pin);
        if (mounted) _toast('Şifre değiştirildi.');
      }),
      _Tile('Kilidi kaldır', Icons.no_encryption_gmailerrorred_rounded,
          () async {
        final old = await askPin(context, title: 'Mevcut şifre');
        if (old == null) return;
        final ok = await c.removePin(old);
        if (mounted) _toast(ok ? 'Kilit kaldırıldı.' : 'Şifre yanlış.');
      }, value: 'Tüm kanallar herkese görünür'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: GradientBackground(
        child: ListenableBuilder(
          listenable: c.weather,
          builder: (context, _) => LayoutBuilder(
            builder: (context, box) => _body(context, _groups(c), box.maxWidth),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, List<_Group> groups, double maxWidth) {
    final width = maxWidth.clamp(0.0, 1200.0) - 28;
    final cols = (width / 200).floor().clamp(2, 6);
    final tile = (width - _gap * (cols - 1)) / cols;
    // Yazı boyutu büyütülmüş cihazlarda kutucuk da uzar.
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final height = 74 + 84 * scale.clamp(1.0, 2.0);
    final rows = <List<FocusNode>>[];
    for (final g in groups) {
      for (var i = 0; i < g.tiles.length; i += cols) {
        rows.add([
          for (final t in g.tiles.skip(i).take(cols)) _node(t.title),
        ]);
      }
    }
    _rowsOnScreen = rows;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 32),
        child: Center(
          child: SizedBox(
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (n, g) in groups.indexed) ...[
                  _Header(g.title, margin: 4),
                  Wrap(spacing: _gap, runSpacing: _gap, children: [
                    for (final (i, t) in g.tiles.indexed)
                      SizedBox(
                        key: ValueKey('ayar:${t.title}'),
                        width: tile,
                        height: height,
                        child: _SettingCard(
                            tile: t,
                            colors: g.colors,
                            node: _node(t.title),
                            autofocus: n == 0 && i == 0),
                      ),
                  ]),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingCard extends StatelessWidget {
  final _Tile tile;
  final List<Color> colors;
  final FocusNode node;
  final bool autofocus;
  const _SettingCard(
      {required this.tile,
      required this.colors,
      required this.node,
      required this.autofocus});

  @override
  Widget build(BuildContext context) => FocusCard(
        focusNode: node,
        autofocus: autofocus,
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(12),
        onTap: tile.onTap,
        builder: (context, focused) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: colors),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(7),
                child: Icon(tile.icon, size: 24, color: Colors.white),
              ),
              const Spacer(),
              if (tile.on != null)
                Icon(
                    tile.on!
                        ? Icons.toggle_on_rounded
                        : Icons.toggle_off_rounded,
                    size: 38,
                    color: tile.on!
                        ? SfColors.green
                        : focused
                            ? Colors.white
                            : Colors.white38),
            ]),
            const SizedBox(height: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: Text(tile.title,
                        translate: tile.translate,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 15,
                            height: 1.2,
                            fontWeight: FontWeight.w800)),
                  ),
                  if (tile.value.isNotEmpty)
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(tile.value,
                            translate: tile.translate,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 12.5,
                                height: 1.2,
                                color: focused
                                    ? Colors.white
                                    : Colors.white70)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
}

/// Sağlayıcının verdiği özel User-Agent değerini sorar.
class _AgentDialog extends StatefulWidget {
  final String initial;
  const _AgentDialog(this.initial);

  @override
  State<_AgentDialog> createState() => _AgentDialogState();
}

class _AgentDialogState extends State<_AgentDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        backgroundColor: SfColors.surface,
        title: const Text('Özel User-Agent'),
        content: TvField(
          label: 'Özel User-Agent',
          startEditing: true,
          builder: (context, node) => TextField(
            focusNode: node,
            controller: _text,
            textInputAction: TextInputAction.done,
            decoration:
                InputDecoration(hintText: tr('Sağlayıcının verdiği değer')),
            onSubmitted: (v) => Navigator.pop(context, v),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Vazgeç')),
          FilledButton(
              onPressed: () => Navigator.pop(context, _text.text),
              child: const Text('Kaydet')),
        ],
      );
}

/// Grupların yetişkin olarak işaretlenip işaretlenmediğini düzenler.
class AdultGroupsScreen extends StatelessWidget {
  const AdultGroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    const types = [
      (ContentType.live, 'Canlı TV'),
      (ContentType.movie, 'Filmler'),
      (ContentType.series, 'Diziler'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Gizlenen gruplar')),
      body: GradientBackground(
        child: ListView(
          children: _rows([
            const _Header(
                'İşaretli gruplar şifre girilmeden görünmez. Adı yetişkin içeriği andıran gruplar kendiliğinden işaretlenir.',
                plain: true),
            for (final (type, label) in types)
              if (c.allGroupsOf(type).isNotEmpty) ...[
                _Header(label),
                for (final g in c.allGroupsOf(type))
                  SwitchListTile(
                    title: Text(g),
                    value: c.isGroupAdult(type, g),
                    onChanged: (v) => c.setGroupAdult(type, g, v),
                  ),
              ],
          ]),
        ),
      ),
    );
  }
}

/// Başlık dışındaki her satırı kumandada belirgin görünecek şekilde sarar.
List<Widget> _rows(List<Widget> children) => [
      for (final w in children) w is _Header ? w : FocusRow(child: w),
    ];

class _Header extends StatelessWidget {
  final String text;
  final bool plain;
  final double margin;
  const _Header(this.text, {this.plain = false, this.margin = 16});

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox(height: 24);
    return Padding(
      padding: EdgeInsets.fromLTRB(margin, plain ? 16 : 20, margin, 8),
      child: plain
          ? Text(text)
          : Text(text,
              style: const TextStyle(
                  color: SfColors.pink,
                  fontWeight: FontWeight.bold,
                  fontSize: 15)),
    );
  }
}

int _nearestTimeout(int v) {
  const opts = [10, 20, 30, 45, 60];
  return opts.reduce((a, b) => (a - v).abs() <= (b - v).abs() ? a : b);
}
