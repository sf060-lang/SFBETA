import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/main.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/services/privacy.dart';
import 'package:sfbeta/services/storage.dart';
import 'package:sfbeta/state/iptv_controller.dart';
import 'package:sfbeta/widgets/clock.dart';

import 'memory_storage.dart';

/// Testler uydurma bir adresle çalışır:
/// flutter test --dart-define=SFBETA_SERVER=http://sunucu.example:80
final _host = Uri.parse(IptvSource.subscriptionServer).host;

void main() {
  test('sunucu adresi derlemeden gelir', () => expect(_host, isNotEmpty));

  testWidgets('liste yokken ana ekranda liste ekleme açılır',
      (tester) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = IptvController(MemoryStorage());
    await c.init();
    await tester.pumpWidget(SfBetaApp(controller: c));
    expect(find.text('SFBETA'), findsOneWidget);
    expect(find.text('IPTV'), findsNothing);
    expect(find.text('Başlamak için kendi IPTV listeni ekle.'), findsOneWidget);
    expect(find.byTooltip('Ayarlar'), findsOneWidget);
    for (final t in const ['Ayarlar', 'EPG', 'Favoriler', 'Listelerim', 'Kaynaklar', 'SEÇ İZLE']) {
      expect(find.text(t), findsNothing);
    }

    await tester.tap(find.text('Liste ekle').first);
    await tester.pumpAndSettle();
    expect(find.text('Kaynaklar'), findsOneWidget);

    await tester.tap(find.text('Başka liste ya da sunucu'));
    await tester.pumpAndSettle();
    expect(find.text('M3U'), findsOneWidget);
    expect(find.text('Xtream Codes'), findsOneWidget);
    // Xtream Codes solda, M3U sağda durur.
    expect(tester.getCenter(find.text('Xtream Codes')).dx,
        lessThan(tester.getCenter(find.text('M3U')).dx));

    // Ekran Xtream Codes seçili açılır.
    expect(find.text('Sunucu adresi'), findsOneWidget);
    expect(find.text('Şifre'), findsOneWidget);

    await tester.tap(find.text('M3U'));
    await tester.pumpAndSettle();
    expect(find.text('Sunucu adresi'), findsNothing);
    expect(find.text('M3U bağlantısı ya da dosya'), findsWidgets);
  });

  for (final size in const [Size(360, 740), Size(960, 540), Size(1920, 1080)]) {
    testWidgets('kutular ekranı doldurur (${size.width.toInt()})',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final s = MemoryStorage()
        ..settings = const AppSettings(autoEpg: false)
        ..sources = const [
          IptvSource(id: 's', name: 'Ev', type: SourceType.m3u, m3uUrl: 'x')
        ]
        ..active = 's'
        ..accounts = {
          's': AccountInfo(
              expiresAt: DateTime.now().add(const Duration(days: 90)))
        }
        ..caches['s'] = ContentCache(
            savedAt: DateTime.now(),
            live: const [],
            movies: const [],
            series: const []);
      final c = IptvController(s);
      await c.init();
      await tester.pumpWidget(SfBetaApp(controller: c));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);

      Rect tile(String t) =>
          tester.getRect(find.byKey(ValueKey('kutu:$t:true')));
      final last = tile('Radyo');
      expect(last.bottom, closeTo(size.height - 16, 1));
      expect(last.right, closeTo(size.width - 16, 1));
      expect(tile('Canlı TV').left, closeTo(16, 1));
      // Geniş ekranda dördü yan yana, telefonda ikişer.
      expect(tile('Diziler').top == tile('Canlı TV').top, size.width > 600);

      // Saat en üstte, düğmeler altında, bitiş tarihi onların altında.
      final clock = tester.getRect(find.byType(ClockText));
      final gear = tester.getRect(find.byTooltip('Ayarlar'));
      final expiry = tester.getRect(find.textContaining('IPTV bitiş'));
      expect(clock.bottom, lessThanOrEqualTo(gear.top + 1));
      expect(gear.bottom, lessThanOrEqualTo(expiry.top + 1));
      for (final r in [clock, gear, expiry]) {
        expect(r.right, greaterThan(size.width - 40));
      }
    });
  }

  testWidgets('kullanıcı değiştirilir, ana ekranda kalınır', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    MediaItem channel(String id) => MediaItem(
        id: id, name: id, url: id, group: 'g', type: ContentType.live);
    ContentCache cache(List<MediaItem> live) => ContentCache(
        savedAt: DateTime.now(),
        live: live,
        movies: const [],
        series: const []);
    final s = MemoryStorage()
      ..settings = const AppSettings(autoEpg: false)
      ..sources = const [
        IptvSource(id: 'a', name: 'Ev', type: SourceType.m3u, m3uUrl: 'x'),
        IptvSource(id: 'b', name: 'Yazlık', type: SourceType.m3u, m3uUrl: 'y'),
      ]
      ..active = 'a'
      ..caches['a'] = cache([channel('1')])
      ..caches['b'] = cache([channel('2'), channel('3')]);
    final c = IptvController(s);
    await c.init();
    await tester.pumpWidget(SfBetaApp(controller: c));
    await tester.pumpAndSettle();
    expect(find.text('1 kanal'), findsOneWidget);
    // Simge büyütecin hemen yanında.
    expect(
        tester.getTopLeft(find.byTooltip('Kullanıcı değiştir')).dx -
            tester.getTopRight(find.byTooltip('Ara')).dx,
        inInclusiveRange(0, 8));
    await tester.tap(find.byTooltip('Kullanıcı değiştir'));
    await tester.pumpAndSettle();
    expect(find.text('Yeni kullanıcı ekle'), findsOneWidget);
    await tester.tap(find.text('Yazlık'));
    await tester.pumpAndSettle();
    expect(c.active!.id, 'b');
    expect(s.active, 'b');
    expect(find.text('2 kanal'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Ayarlar bölümleri istenen sırada', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = IptvController(MemoryStorage());
    await c.init();
    await tester.pumpWidget(SfBetaApp(controller: c));
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();
    final tops = [
      for (final t in const [
        'Uygulama sürümü',
        'Yeni liste ekle',
        'Kanalları 24 saatte bir güncelle',
        'İnternet hız testi',
        'Şifre belirle',
      ])
        tester.getTopLeft(find.byKey(ValueKey('ayar:$t'))).dy
    ];
    expect(tops, [...tops]..sort());
    // Aynı başlığın kutucukları yan yana durur.
    expect(tester.getTopLeft(find.byKey(const ValueKey('ayar:Kaynaklar'))).dy,
        tester.getTopLeft(find.byKey(const ValueKey('ayar:Yeni liste ekle'))).dy);
  });

  testWidgets('SEÇ İZLE Ayarlar\'da durur', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = IptvController(MemoryStorage());
    await c.init();
    await tester.pumpWidget(SfBetaApp(controller: c));
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();
    expect(find.text('SEÇ İZLE'), findsOneWidget);
  });

  testWidgets('Ayarlar ekranı açılır ve biçim değişir', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = IptvController(MemoryStorage());
    await c.init();
    await tester.pumpWidget(SfBetaApp(controller: c));
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();
    expect(find.text('Kullanım kılavuzu'), findsOneWidget);
    for (final t in const [
      'Kanalları 24 saatte bir güncelle',
      'İnternet hız testi',
      'Şifre belirle',
      'Canlı yayın biçimi (Xtream)',
    ]) {
      await tester.ensureVisible(find.text(t));
      await tester.pumpAndSettle();
      expect(find.text(t).hitTestable(), findsOneWidget);
    }
    // Seçenekler pencerede açılır.
    expect(c.settings.liveFormat, LiveFormat.ts);
    await tester.tap(find.text('Canlı yayın biçimi (Xtream)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('HLS (m3u8)'));
    await tester.pumpAndSettle();
    expect(c.settings.liveFormat, LiveFormat.m3u8);
    // Açılıp kapanan ayar tek dokunuşla değişir.
    await tester.ensureVisible(find.text('Rehberi otomatik yükle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rehberi otomatik yükle'));
    await tester.pumpAndSettle();
    expect(c.settings.autoEpg, isFalse);
    expect(tester.takeException(), isNull);
  });

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    testWidgets(
        'SFBETA aboneliğinde sunucu adresi sorulmaz (${size.width.toInt()})',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = IptvController(MemoryStorage());
      await c.init();
      await tester.pumpWidget(SfBetaApp(controller: c));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Liste ekle').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('SFBETA Aboneliği'));
      await tester.pumpAndSettle();
      expect(find.text('Liste adı'), findsOneWidget);
      expect(find.text('Kullanıcı adı'), findsOneWidget);
      expect(find.text('Parola'), findsOneWidget);
      expect(find.text('Sunucu adresi'), findsNothing);
      expect(find.text('M3U'), findsNothing);
      expect(find.textContaining(_host), findsNothing);
      expect(find.textContaining('XMLTV'), findsNothing);
      // Boş bırakılan alanlar uyarılır.
      await tester.tap(find.text('Giriş yap'));
      await tester.pumpAndSettle();
      expect(find.text('Bu alan gerekli'), findsNWidgets(2));
    });
  }

  test('abonelik kaydedilir, adres saklanmaz ve ekrana yazılmaz', () {
    const s = IptvSource.subscription(
        id: '1', name: 'SFBETA', username: 'ali', password: 'gizli');
    final j = s.toJson();
    expect(j['server'], isNull);
    final r = IptvSource.fromJson(j);
    expect(r.subscription, isTrue);
    expect(r.server, IptvSource.subscriptionServer);
    expect(r.username, 'ali');
    final text = withoutAddresses(
        'Failed to open ${s.server}/live/ali/gizli/1.ts. '
        "Failed host lookup: '$_host'");
    expect(text, isNot(contains(_host)));
    expect(text, isNot(contains('gizli')));
    expect(text, contains('Failed host lookup'));
    // Eski kayıtlar değişmeden okunur.
    final old = IptvSource.fromJson(const {
      'id': '2',
      'name': 'x',
      'type': 'xtream',
      'server': 'http://ornek.com',
      'username': 'u',
      'password': 'p'
    });
    expect(old.subscription, isFalse);
    expect(old.server, 'http://ornek.com');
  });
}
