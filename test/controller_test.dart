import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/services/storage.dart';
import 'package:sfbeta/services/xmltv_parser.dart';
import 'package:sfbeta/state/iptv_controller.dart';

import 'memory_storage.dart';

const _m3u = '''#EXTM3U
#EXTINF:-1 group-title="Haber",Haber 1
http://example.com/live/haber1.ts
#EXTINF:-1 group-title="Spor",Spor 1
http://example.com/live/spor1.ts
#EXTINF:-1 group-title="XXX Kanallar",Gece Kanalı
http://example.com/live/x1.ts
#EXTINF:-1 group-title="Eğlence",Kanal +18 Gece
http://example.com/live/x2.ts
#EXTINF:-1 group-title="Belgesel",Doğa
http://example.com/live/doga.ts
''';

void main() {
  late Directory dir;
  late File file;
  late MemoryStorage storage;
  late IptvController c;
  const src = IptvSource(id: 's1', name: 'Test', type: SourceType.m3u);

  IptvSource withFile(String path) => IptvSource(
      id: src.id, name: src.name, type: SourceType.m3u, m3uUrl: path);

  setUp(() {
    dir = Directory.systemTemp.createTempSync('sfbeta');
    file = File('${dir.path}/liste.m3u')..writeAsStringSync(_m3u);
    storage = MemoryStorage()..settings = const AppSettings(autoEpg: false);
    c = IptvController(storage);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('ilk açılışta liste indirilir ve önbelleğe yazılır', () async {
    await c.init();
    await c.select(withFile(file.path));
    expect(c.live.length, 5);
    expect(storage.caches['s1']!.live.length, 5);
    expect(c.lastRefresh, isNotNull);
  });

  test('24 saatten yeni önbellek varsa liste yeniden indirilmez', () async {
    storage.caches['s1'] = ContentCache(
      savedAt: DateTime.now().subtract(const Duration(hours: 2)),
      live: const [
        MediaItem(
            id: 'a',
            name: 'Önbellek',
            url: 'u',
            group: 'G',
            type: ContentType.live)
      ],
      movies: const [],
      series: const [],
    );
    await c.init();
    await c.select(withFile('${dir.path}/olmayan.m3u'));
    expect(c.live.single.name, 'Önbellek');
    expect(c.error, isNull);
  });

  test('24 saatten eski önbellek güncellenir ve yeni kanallar sayılır',
      () async {
    storage.caches['s1'] = ContentCache(
      savedAt: DateTime.now().subtract(const Duration(hours: 30)),
      live: const [
        MediaItem(
            id: 'http://example.com/live/haber1.ts',
            name: 'Haber 1',
            url: 'http://example.com/live/haber1.ts',
            group: 'Haber',
            type: ContentType.live)
      ],
      movies: const [],
      series: const [],
    );
    await c.init();
    await c.select(withFile(file.path));
    // Arka plan güncellemesinin bitmesini bekle.
    for (var i = 0; i < 50 && c.refreshingInBackground; i++) {
      await Future.delayed(const Duration(milliseconds: 50));
    }
    expect(c.live.length, 5);
    expect(c.updateMessage, contains('4 yeni içerik'));
    expect(c.addedItems, hasLength(4));
    expect(c.addedItems.map((i) => i.name), isNot(contains('Haber 1')));
    expect(
        storage.caches['s1']!.savedAt
            .isAfter(DateTime.now().subtract(const Duration(minutes: 1))),
        isTrue);
  });

  test('otomatik güncelleme kapalıysa eski önbellek kullanılır', () async {
    storage.settings =
        const AppSettings(autoEpg: false, autoRefreshDaily: false);
    storage.caches['s1'] = ContentCache(
      savedAt: DateTime.now().subtract(const Duration(days: 3)),
      live: const [],
      movies: const [],
      series: const [],
    );
    await c.init();
    await c.select(withFile(file.path));
    expect(c.refreshingInBackground, isFalse);
    expect(c.live, isEmpty);
  });

  test('yetişkin kanalları şifreyle gizlenir', () async {
    await c.init();
    await c.select(withFile(file.path));
    expect(c.live.length, 5);

    await c.setPin('1234');
    expect(c.live.map((e) => e.name), ['Haber 1', 'Spor 1', 'Doğa']);
    expect(c.groupsOf(ContentType.live), isNot(contains('XXX Kanallar')));
    expect(c.hiddenCount, 2);
    expect(c.search('gece'), isEmpty);

    expect(await c.unlockAdult('0000'), isFalse);
    expect(c.live.length, 3);
    expect(await c.unlockAdult('1234'), isTrue);
    expect(c.live.length, 5);
    c.lockAdult();
    expect(c.live.length, 3);

    // Elle işaretlenen grup da gizlenir.
    await c.setGroupAdult(ContentType.live, 'Spor', true);
    expect(c.live.map((e) => e.name), ['Haber 1', 'Doğa']);
    // Otomatik bulunan grubun işareti kaldırılabilir.
    await c.setGroupAdult(ContentType.live, 'XXX Kanallar', false);
    expect(c.live.map((e) => e.name), ['Haber 1', 'Gece Kanalı', 'Doğa']);

    expect(await c.removePin('9999'), isFalse);
    expect(await c.removePin('1234'), isTrue);
    expect(c.live.length, 5);
  });

  test('kendi listeleri oluşturulur, gizli kanallar listede görünmez',
      () async {
    await c.init();
    await c.select(withFile(file.path));
    final l = await c.createList('Akşam');
    final haber = c.live.first;
    final gece = c.live.firstWhere((e) => e.name == 'Gece Kanalı');
    await c.toggleInList(l, haber);
    await c.toggleInList(c.customLists.single, gece);
    expect(c.itemsOfList(c.customLists.single).length, 2);
    expect(storage.lists['s1']!.single.keys.length, 2);

    await c.setPin('1234');
    expect(c.itemsOfList(c.customLists.single).single.name, 'Haber 1');

    await c.renameList(c.customLists.single, 'Gece listesi');
    expect(c.customLists.single.name, 'Gece listesi');
    await c.toggleInList(c.customLists.single, haber);
    expect(c.itemsOfList(c.customLists.single), isEmpty);
    await c.deleteList(c.customLists.single);
    expect(c.customLists, isEmpty);
  });

  test('favoriler eklenip çıkarılır', () async {
    await c.init();
    await c.select(withFile(file.path));
    await c.toggleFavorite(c.live[1]);
    expect(c.favoriteItems.single.name, 'Spor 1');
    expect(storage.favs['s1']!.length, 1);
    await c.toggleFavorite(c.live[1]);
    expect(c.favoriteItems, isEmpty);
  });

  test('rehber kanal adları okunur', () {
    const xml = '''<tv>
<channel id="haber.tr"><display-name>Haber 1 HD</display-name></channel>
<programme start="20261220090000 +0000" stop="20261220100000 +0000" channel="haber.tr"><title>Sabah</title></programme>
</tv>''';
    final d = EpgData.parse(
        xml, DateTime.utc(2026, 12, 20), DateTime.utc(2026, 12, 21));
    expect(d.names['Haber 1 HD'], 'haber.tr');
    expect(d.programs['haber.tr']!.single.title, 'Sabah');
  });

  test('Latin harfli olmayan kanallar kendi rehberiyle eşleşir', () async {
    file.writeAsStringSync('''#EXTM3U url-tvg="http://example.com/epg.xml"
#EXTINF:-1,Первый канал
http://example.com/live/1.ts
#EXTINF:-1,Россия 1 HD
http://example.com/live/2.ts
#EXTINF:-1,Канал 1
http://example.com/live/3.ts
#EXTINF:-1,العربية
http://example.com/live/4.ts
#EXTINF:-1,TRT 1
http://example.com/live/5.ts
''');
    String time(Duration d) {
      final t = DateTime.now().toUtc().add(d).toIso8601String();
      return '${t.substring(0, 19).replaceAll(RegExp('[^0-9]'), '')} +0000';
    }

    final xml = StringBuffer('<tv>');
    for (final (id, name) in const [
      ('perviy', 'Первый канал HD'),
      ('rossiya', 'Россия 1'),
      ('trt1', 'TRT 1 Türkiye'),
    ]) {
      xml
        ..write('<channel id="$id"><display-name>$name</display-name></channel>')
        ..write('<programme channel="$id" '
            'start="${time(const Duration(hours: -1))}" '
            'stop="${time(const Duration(hours: 1))}">'
            '<title>$id</title></programme>');
    }
    xml.write('</tv>');
    storage.settings = const AppSettings();
    await http.runWithClient(() async {
      await c.init();
      await c.select(withFile(file.path));
      for (var i = 0; i < 100 && c.epgLoading; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    },
        () => MockClient((_) async =>
            http.Response.bytes(utf8.encode(xml.toString()), 200)));
    expect([for (final i in c.live) c.nowPlaying(i)?.title],
        ['perviy', 'rossiya', null, null, 'trt1']);
  });

  test('yetişkin adı tanıma', () {
    expect(AdultFilter.looksAdult('XXX Kanallar'), isTrue);
    expect(AdultFilter.looksAdult('Yetişkin'), isTrue);
    expect(AdultFilter.looksAdult('FOR ADULTS'), isTrue);
    expect(AdultFilter.looksAdult('TR | YETİŞKİN'), isTrue);
    expect(AdultFilter.looksAdult('YETISKIN'), isTrue);
    expect(AdultFilter.looksAdult('EROTİK FİLMLER'), isTrue);
    expect(AdultFilter.looksAdult('Kanal 18+'), isTrue);
    expect(AdultFilter.looksAdult('Haber'), isFalse);
    expect(AdultFilter.looksAdult('Sussex Spor'), isFalse);
    expect(AdultFilter.looksAdult('TRT 1'), isFalse);
  });

  test('içerik önbelleği kodlanıp çözülür', () {
    final cache = ContentCache(
      savedAt: DateTime(2026, 12, 20, 10),
      live: const [
        MediaItem(
            id: '1',
            name: 'A',
            url: 'u',
            group: 'G',
            type: ContentType.live,
            epgId: 'a.tr',
            headers: {'User-Agent': 'x'})
      ],
      movies: const [],
      series: const [],
      epgUrl: 'http://example.com/epg.xml',
    );
    final r = ContentCache.decode(cache.encode());
    expect(r.live.single.epgId, 'a.tr');
    expect(r.live.single.headers['User-Agent'], 'x');
    expect(r.epgUrl, 'http://example.com/epg.xml');
    expect(r.isFresh(DateTime(2026, 12, 21, 9)), isTrue);
    expect(r.isFresh(DateTime(2026, 12, 21, 11)), isFalse);
  });

  test('gruplar sağlayıcının sırasıyla dizilir ve önbellekte saklanır',
      () async {
    MediaItem k(String name, String group) => MediaItem(
        id: name,
        name: name,
        url: 'http://example.com/$name.ts',
        group: group,
        type: ContentType.live);
    final cache = ContentCache(
      savedAt: DateTime.now(),
      live: [k('a', 'Spor'), k('b', 'Yeni'), k('c', 'Ulusal')],
      movies: const [],
      series: const [],
      groupOrder: const {
        ContentType.live: ['Ulusal', 'Boş', 'Spor']
      },
    );
    storage.caches['s1'] = ContentCache.decode(cache.encode());
    await c.init();
    await c.select(withFile('${dir.path}/olmayan.m3u'));
    expect(c.groupsOf(ContentType.live), ['Ulusal', 'Spor', 'Yeni']);
    expect(c.allGroupsOf(ContentType.live), ['Ulusal', 'Spor', 'Yeni']);
    expect(c.live.map((e) => e.name), ['a', 'b', 'c']);
  });

  test('boş ya da hatalı yanıt kayıtlı listeyi silmez', () async {
    await c.init();
    await c.select(withFile(file.path));
    for (final bad in ['', '<html>\nHesap bulunamadı\n</html>']) {
      file.writeAsStringSync(bad);
      await c.reload();
      expect(c.live.length, 5);
      expect(storage.caches['s1']!.live.length, 5);
      expect(c.updateMessage, contains('güncellenemedi'));
    }
  });

  test('UTF-8 olmayan liste dosyası da açılır', () async {
    file.writeAsBytesSync(latin1.encode(
        '#EXTM3U\n#EXTINF:-1,Müzik\nhttp://example.com/m.ts\n'));
    await c.init();
    await c.select(withFile(file.path));
    expect(c.error, isNull);
    expect(c.live.single.url, 'http://example.com/m.ts');
  });

  test('alınamayan filmler listeden silinmez', () async {
    var broken = false;
    final mock = MockClient((req) async {
      final a = req.url.queryParameters['action'];
      if (broken && (a?.contains('vod') ?? false)) {
        return http.Response('', 503);
      }
      final body = switch (a) {
        'get_live_streams' => [
            {'stream_id': 1, 'name': 'Kanal', 'category_id': '1'}
          ],
        'get_vod_categories' => [
            {'category_id': '7', 'category_name': 'Aksiyon'}
          ],
        'get_vod_streams' => [
            {'stream_id': 2, 'name': 'Film', 'category_id': '7'}
          ],
        null => {
            'user_info': {'auth': 1}
          },
        _ => <dynamic>[],
      };
      return http.Response(jsonEncode(body), 200);
    });
    await http.runWithClient(() async {
      await c.init();
      await c.select(const IptvSource(
          id: 'x1',
          name: 'Test',
          type: SourceType.xtream,
          server: 'http://example.com',
          username: 'u',
          password: 'p'));
      expect(c.movies.single.name, 'Film');
      broken = true;
      await c.reload();
    }, () => mock);
    expect(c.live.single.name, 'Kanal');
    expect(c.movies.single.name, 'Film');
    expect(c.groupsOf(ContentType.movie), ['Aksiyon']);
    expect(storage.caches['x1']!.movies.single.name, 'Film');
  });
}
