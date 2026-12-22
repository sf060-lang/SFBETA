import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/services/xtream_client.dart';

void main() {
  final mock = MockClient((req) async {
    final a = req.url.queryParameters['action'];
    final body = switch (a) {
      null => {
          'user_info': {'auth': 1}
        },
      'get_live_categories' => [
          {'category_id': '1', 'category_name': 'Ulusal'}
        ],
      'get_live_streams' => [
          {
            'stream_id': 10,
            'name': 'Kanal A',
            'category_id': '1',
            'epg_channel_id': 'a.tr',
            'stream_icon': ''
          }
        ],
      'get_series_info' => {
          'episodes': {
            '1': [
              {
                'id': '501',
                'episode_num': 2,
                'title': 'B2',
                'container_extension': 'mkv'
              },
              {
                'id': '500',
                'episode_num': 1,
                'title': 'B1',
                'container_extension': 'mp4'
              },
            ]
          }
        },
      _ => <dynamic>[],
    };
    return http.Response(jsonEncode(body), 200);
  });

  final x = XtreamClient(
      server: 'example.com:8080/',
      username: 'kul',
      password: 'ş@f',
      client: mock);

  test('sunucu adresi düzeltilir', () {
    expect(x.server, 'http://example.com:8080');
  });

  test('giriş doğrulanır', () async {
    await x.authenticate();
  });

  test('canlı kanallar kategorisiyle gelir', () async {
    final live = await x.liveStreams();
    expect(live.single.name, 'Kanal A');
    expect(live.single.group, 'Ulusal');
    expect(live.single.epgId, 'a.tr');
    expect(live.single.logo, isNull);
    expect(live.single.type, ContentType.live);
    expect(
        live.single.url, 'http://example.com:8080/live/kul/%C5%9F%40f/10.ts');
  });

  test('dizi bölümleri sıralanır', () async {
    final eps = await x.seriesEpisodes('7');
    expect(eps.map((e) => e.number), [1, 2]);
    expect(eps.first.url, endsWith('/series/kul/%C5%9F%40f/500.mp4'));
  });

  test('sezonları dizi olarak gelen ve uzantısı boş bölümler okunur', () async {
    XtreamClient of(dynamic episodes) => XtreamClient(
        server: 'example.com',
        username: 'u',
        password: 'p',
        client: MockClient((_) async =>
            http.Response(jsonEncode({'episodes': episodes}), 200)));
    final list = await of([
      [
        {'id': '1', 'episode_num': 1, 'season': 1, 'container_extension': ''},
      ],
      [
        {'id': '2', 'episode_num': 1, 'season': 2, 'container_extension': 'mkv'},
      ],
    ]).seriesEpisodes('7');
    expect(list.map((e) => e.season), [1, 2]);
    expect(list.first.url, 'http://example.com/series/u/p/1.mp4');
    expect(list.last.url, 'http://example.com/series/u/p/2.mkv');
    final map = await of({
      '3': {
        '0': {'id': '9', 'episode_num': 4}
      }
    }).seriesEpisodes('7');
    expect(map.single.season, 3);
    expect(map.single.number, 4);
    expect(await of(null).seriesEpisodes('7'), isEmpty);
  });

  test('kanallar ve gruplar sağlayıcının sırasıyla gelir', () async {
    XtreamClient of(List<int?> nums) => XtreamClient(
        server: 'example.com',
        username: 'u',
        password: 'p',
        client: MockClient((req) async {
          final a = req.url.queryParameters['action'];
          return http.Response(
              jsonEncode(a == 'get_live_categories'
                  ? [
                      {'category_id': '9', 'category_name': 'Ulusal'},
                      {'category_id': '2', 'category_name': 'Spor'},
                    ]
                  : [
                      for (var i = 0; i < nums.length; i++)
                        {
                          'num': nums[i],
                          'stream_id': i,
                          'name': 'K$i',
                          'category_id': i.isEven ? '2' : '9'
                        }
                    ]),
              200);
        }));
    final x = of([3, 1, 2]);
    expect((await x.liveStreams()).map((e) => e.name), ['K1', 'K2', 'K0']);
    expect(x.groupOrder[ContentType.live], ['Ulusal', 'Spor']);
    // Numara eksik ya da tekrarlıysa sunucunun sırası bozulmaz.
    expect((await of([3, null, 2]).liveStreams()).map((e) => e.name),
        ['K0', 'K1', 'K2']);
    expect((await of([2, 1, 1]).liveStreams()).map((e) => e.name),
        ['K0', 'K1', 'K2']);
  });
}
