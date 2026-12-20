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
}
