import 'package:flutter/material.dart' hide Text;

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
import 'speed_test_screen.dart';
import 'vpn_screen.dart';
import 'whats_new_screen.dart';
import '../widgets/weather_card.dart';
import '../widgets/tv_field.dart';

/// Ayarlar: listeler, canlı yayın biçimi, tarayıcı kimliği, rehber.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    final s = c.settings;

    Widget header(String text) => _Header(text);

    Future<void> checkUpdate() async {
      if (c.availableUpdate != null) {
        await showUpdateDialog(context);
        return;
      }
      final u = await c.checkForUpdate(manual: true);
      if (!context.mounted) return;
      if (u != null) {
        await showUpdateDialog(context);
      } else if (c.updateCheckError == null) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('En son sürümü kullanıyorsun.')));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: GradientBackground(
        child: ListView(
          children: _rows([
            ListTile(
              leading: const Icon(Icons.language_rounded, color: SfColors.cyan),
              title: const Text('Dil / Language', translate: false),
              subtitle: Text(AppLanguage.names[AppLanguage.current.value]!,
                  translate: false),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => chooseLanguage(context),
            ),
            header('Yardım'),
            ListTile(
              leading:
                  const Icon(Icons.menu_book_rounded, color: SfColors.yellow),
              title: const Text('Kullanım kılavuzu'),
              subtitle: const Text(
                  'Nasıl kullanılır, sorunlar nasıl çözülür, ne zaman destek istenir?'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const GuideScreen())),
            ),
            ListTile(
              leading: const Icon(Icons.auto_awesome_rounded,
                  color: SfColors.green),
              title: const Text('Yenilikler'),
              subtitle: const Text('Sürümlerde neler değişti?'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => WhatsNewScreen.openAll(context),
            ),
            header('Uygulama sürümü'),
            ListTile(
              leading: const Icon(Icons.system_update_rounded,
                  color: SfColors.green),
              title: Text(
                  c.appVersion.isEmpty ? 'SFBETA' : 'SFBETA ${c.appVersion}'),
              subtitle: Text(c.checkingUpdate
                  ? 'Yeni sürüm denetleniyor...'
                  : c.availableUpdate != null
                      ? 'Yeni sürüm hazır: ${c.availableUpdate!.version}'
                      : (c.updateCheckError != null
                          ? 'Denetlenemedi: ${c.updateCheckError}'
                          : 'Güncellemeleri buradan denetleyebilirsin.')),
              onTap: c.checkingUpdate ? null : () => checkUpdate(),
              trailing: ExcludeFocus(
                child: FilledButton.tonal(
                  onPressed: c.checkingUpdate ? null : checkUpdate,
                  child:
                      Text(c.availableUpdate != null ? 'Güncelle' : 'Denetle'),
                ),
              ),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.autorenew_rounded),
              title: const Text('Açılışta yeni sürümü denetle'),
              value: s.autoUpdateCheck,
              onChanged: (v) =>
                  c.updateSettings(s.copyWith(autoUpdateCheck: v)),
            ),
            header('IPTV kaynakları'),
            ListTile(
              leading: const Icon(Icons.dns_rounded),
              title: const Text('Kaynaklar'),
              subtitle: Text(c.active == null
                  ? '${c.sources.length} kayıtlı liste'
                  : 'Etkin: ${c.active!.name} · ${c.sources.length} kayıtlı liste'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SourcesScreen())),
            ),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Yeni liste ekle'),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const LoginChoiceScreen())),
            ),
            header('Kanal güncelleme'),
            SwitchListTile(
              secondary:
                  const Icon(Icons.update_rounded, color: SfColors.green),
              title: const Text('Kanalları 24 saatte bir güncelle'),
              subtitle: const Text(
                  'Uygulama açılırken liste 24 saatten eskiyse yeni kanallar indirilir.'),
              value: s.autoRefreshDaily,
              onChanged: (v) =>
                  c.updateSettings(s.copyWith(autoRefreshDaily: v)),
            ),
            if (c.active != null)
              ListTile(
                leading: const Icon(Icons.history_rounded),
                title: const Text('Son güncelleme'),
                subtitle: Text(c.lastRefresh == null
                    ? 'Henüz yok'
                    : '${c.lastRefresh!.day}.${c.lastRefresh!.month}.${c.lastRefresh!.year} ${hm(c.lastRefresh!.toUtc())}'),
                onTap: c.loading || c.refreshingInBackground
                    ? null
                    : () {
                        c.reload();
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Liste güncelleniyor...')));
                      },
                trailing: ExcludeFocus(
                  child: FilledButton.tonal(
                    onPressed: c.loading || c.refreshingInBackground
                        ? null
                        : () {
                            c.reload();
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Liste güncelleniyor...')));
                          },
                    child: const Text('Şimdi güncelle'),
                  ),
                ),
              ),
            if (c.addedItems.isNotEmpty)
              ListTile(
                leading:
                    const Icon(Icons.fiber_new_rounded, color: SfColors.green),
                title: const Text('Yeni eklenenler'),
                subtitle: Text('${c.addedItems.length} içerik'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const NewItemsScreen())),
              ),
            header('İnternet'),
            ListTile(
              leading: const Icon(Icons.speed_rounded, color: SfColors.cyan),
              title: const Text('İnternet hız testi'),
              subtitle: const Text(
                  'Gecikme, indirme ve yükleme hızını ölç; IPTV için yeterli mi gör.'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SpeedTestScreen())),
            ),
            ListTile(
              leading: const Icon(Icons.vpn_key_rounded, color: SfColors.green),
              title: const Text('Ücretsiz VPN'),
              subtitle:
                  const Text('Güvenilir ücretsiz VPN uygulamalarını kur ve aç.'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const VpnScreen())),
            ),
            header('Yetişkin içerik kilidi'),
            ..._lockSection(context, c),
            header('Hava durumu'),
            ListenableBuilder(
              listenable: c.weather,
              builder: (context, _) {
                final w = c.weather;
                return ListTile(
                  leading: const Icon(Icons.location_on_rounded,
                      color: SfColors.yellow),
                  title: const Text('Hava durumu konumu'),
                  subtitle: Text(w.locating
                      ? 'Konum bulunuyor...'
                      : w.place?.label ?? 'Belirlenmedi'),
                  trailing: const Icon(Icons.edit_location_alt_rounded),
                  onTap: () => askWeatherLocation(context, w),
                );
              },
            ),
            ListenableBuilder(
              listenable: c.weather,
              builder: (context, _) => ListTile(
                leading: const Icon(Icons.location_off_rounded),
                title: const Text('Konumu kaldır'),
                subtitle: const Text('Ana sayfada hava durumu gösterilmez.'),
                enabled: c.weather.place != null,
                onTap: c.weather.clearPlace,
              ),
            ),
            header('Oynatma'),
            Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.smart_display_rounded),
                  title: Text('Oynatıcı motoru'),
                  subtitle: Text(
                      'İlk denenecek oynatıcıyı seç. Yayın açılmazsa sıradaki oynatıcı kendiliğinden denenir. '
                      'Otomatik çoğu kanal için uygundur.'),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SegmentedButton<PlayerEngine>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                          value: PlayerEngine.auto, label: Text('Otomatik')),
                      ButtonSegment(
                          value: PlayerEngine.exo, label: Text('ExoPlayer')),
                      ButtonSegment(
                          value: PlayerEngine.mpv, label: Text('MPV')),
                      ButtonSegment(
                          value: PlayerEngine.vlc, label: Text('VLC')),
                    ],
                    selected: {s.playerEngine},
                    onSelectionChanged: (v) =>
                        c.updateSettings(s.copyWith(playerEngine: v.first)),
                  ),
                  ),
                ),
              ],
            ),
            Column(children: [
              const ListTile(
                leading: Icon(Icons.live_tv),
                title: Text('Canlı yayın biçimi (Xtream)'),
                subtitle: Text(
                    'Kanallar açılmıyorsa diğer biçimi dene. TS çoğu sunucuda çalışır.'),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: SegmentedButton<LiveFormat>(
                  segments: const [
                    ButtonSegment(value: LiveFormat.ts, label: Text('TS')),
                    ButtonSegment(
                        value: LiveFormat.m3u8, label: Text('HLS (m3u8)')),
                  ],
                  selected: {s.liveFormat},
                  onSelectionChanged: (v) =>
                      c.updateSettings(s.copyWith(liveFormat: v.first)),
                ),
              ),
            ]),
            SwitchListTile(
              secondary: const Icon(Icons.swap_horiz),
              title: const Text('Açılmazsa diğer biçimi otomatik dene'),
              value: s.autoRetryOtherFormat,
              onChanged: (v) =>
                  c.updateSettings(s.copyWith(autoRetryOtherFormat: v)),
            ),
            Column(children: [
              ListTile(
                leading: const Icon(Icons.badge_outlined),
                title: const Text('Oynatıcı kimliği (User-Agent)'),
                subtitle: Text(s.userAgent),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: SegmentedButton<UserAgentMode>(
                  segments: const [
                    ButtonSegment(value: UserAgentMode.vlc, label: Text('VLC')),
                    ButtonSegment(
                        value: UserAgentMode.player, label: Text('SFBETA')),
                    ButtonSegment(
                        value: UserAgentMode.custom, label: Text('Özel')),
                  ],
                  selected: {s.userAgentMode},
                  onSelectionChanged: (v) =>
                      c.updateSettings(s.copyWith(userAgentMode: v.first)),
                ),
              ),
            ]),
            if (s.userAgentMode == UserAgentMode.custom)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TvField(
                    label: 'Özel User-Agent',
                    builder: (context, node) => TextFormField(
                          focusNode: node,
                          initialValue: s.customUserAgent,
                          decoration: InputDecoration(
                            labelText: tr('Özel User-Agent'),
                            hintText: tr('Sağlayıcının verdiği değer'),
                          ),
                          onFieldSubmitted: (v) =>
                              c.updateSettings(s.copyWith(customUserAgent: v)),
                          onChanged: (v) =>
                              c.updateSettings(s.copyWith(customUserAgent: v)),
                        )),
              ),
            Column(children: [
              ListTile(
                leading: const Icon(Icons.timer_outlined),
                title: const Text('Bağlantı bekleme süresi'),
                subtitle: Text(
                    '${s.networkTimeoutSeconds} saniye · sağ/sol okla değiştir'),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: [
                    for (final v in [10, 20, 30, 45, 60])
                      ButtonSegment(value: v, label: Text('$v sn')),
                  ],
                  selected: {_nearestTimeout(s.networkTimeoutSeconds)},
                  onSelectionChanged: (v) => c.updateSettings(
                      s.copyWith(networkTimeoutSeconds: v.first)),
                ),
              ),
            ]),
            header('Yayın rehberi'),
            SwitchListTile(
              secondary: const Icon(Icons.event_note),
              title: const Text('Rehberi otomatik yükle'),
              subtitle:
                  const Text('Büyük rehberler yavaş cihazlarda gecikebilir'),
              value: s.autoEpg,
              onChanged: (v) => c.updateSettings(s.copyWith(autoEpg: v)),
            ),
            header('Diğer'),
            ListTile(
              leading: const Icon(Icons.star_outline),
              title: const Text('Favorileri temizle'),
              enabled: c.favorites.isNotEmpty,
              onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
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
              },
            ),
            ListTile(
              leading: const Icon(Icons.restore),
              title: const Text('Oynatma ayarlarını sıfırla'),
              onTap: () => c.updateSettings(const AppSettings()),
            ),
            AboutListTile(
              icon: Icon(Icons.info_outline),
              applicationName: 'SFBETA',
              applicationVersion: c.appVersion,
              applicationLegalese: tr(
                  'Kendi IPTV listeni oynatır. Uygulamada kanal ya da yayın yoktur.'),
              child: Text('Hakkında'),
            ),
            const _Header(''),
          ]),
        ),
      ),
    );
  }

  List<Widget> _lockSection(BuildContext context, IptvController c) {
    void toast(String t) =>
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));
    if (!c.pinSet) {
      return [
        ListTile(
          leading: const Icon(Icons.shield_outlined, color: SfColors.pink),
          title: const Text('Şifre belirle'),
          subtitle: const Text(
              'Yetişkin kanalları şifreyle gizlenir. Adında XXX, +18, Adult gibi ifadeler olan gruplar kendiliğinden bulunur.'),
          onTap: () async {
            final pin = await askPin(context,
                title: 'Yeni şifre',
                message: 'En az 4 rakamlı bir şifre belirle.',
                confirm: true);
            if (pin == null) return;
            await c.setPin(pin);
            toast('Kilit açıldı: yetişkin kanallar artık gizli.');
          },
        ),
      ];
    }
    return [
      ListTile(
        leading: Icon(
            c.adultUnlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
            color: c.adultUnlocked ? SfColors.orange : SfColors.green),
        title: Text(c.adultUnlocked
            ? 'Kilit geçici olarak açık'
            : 'Kilit açık: ${c.hiddenCount} içerik gizli'),
        subtitle: Text(c.adultUnlocked
            ? 'Gizli kanallar görünüyor. Uygulama kapanınca yeniden kilitlenir.'
            : 'Görmek için IPTV ekranındaki kilit simgesine dokun.'),
        onTap: c.adultUnlocked ? c.lockAdult : () => unlockWithPin(context),
        trailing: ExcludeFocus(
          child: c.adultUnlocked
              ? TextButton(onPressed: c.lockAdult, child: const Text('Kilitle'))
              : TextButton(
                  onPressed: () => unlockWithPin(context),
                  child: const Text('Kilidi aç')),
        ),
      ),
      ListTile(
        leading: const Icon(Icons.checklist_rounded),
        title: const Text('Gizlenen grupları seç'),
        subtitle: const Text('Hangi grupların gizleneceğini elle değiştir'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          if (!await unlockWithPin(context)) return;
          if (!context.mounted) return;
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AdultGroupsScreen()));
        },
      ),
      ListTile(
        leading: const Icon(Icons.password_rounded),
        title: const Text('Şifreyi değiştir'),
        onTap: () async {
          final old = await askPin(context, title: 'Mevcut şifre');
          if (old == null) return;
          if (!await c.storage.checkPin(old)) {
            toast('Şifre yanlış.');
            return;
          }
          if (!context.mounted) return;
          final pin = await askPin(context, title: 'Yeni şifre', confirm: true);
          if (pin == null) return;
          await c.setPin(pin);
          toast('Şifre değiştirildi.');
        },
      ),
      ListTile(
        leading: const Icon(Icons.no_encryption_gmailerrorred_rounded,
            color: Colors.redAccent),
        title: const Text('Kilidi kaldır'),
        subtitle: const Text('Tüm kanallar herkese görünür'),
        onTap: () async {
          final old = await askPin(context, title: 'Mevcut şifre');
          if (old == null) return;
          final ok = await c.removePin(old);
          toast(ok ? 'Kilit kaldırıldı.' : 'Şifre yanlış.');
        },
      ),
    ];
  }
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
  const _Header(this.text, {this.plain = false});

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox(height: 24);
    return Padding(
      padding: EdgeInsets.fromLTRB(16, plain ? 16 : 22, 16, 6),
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
