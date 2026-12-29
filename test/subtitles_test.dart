import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/services/languages.dart';
import 'package:sfbeta/services/subtitles.dart';
import 'package:sfbeta/services/versions.dart';

const _srt = '1\r\n00:00:01,000 --> 00:00:03,500\r\n<i>Merhaba</i>\r\n'
    '{\\an8}dünya\r\n\r\n2\r\n00:01:00,000 --> 00:01:02,000\r\nİkinci\r\n';

MediaItem _item(String name, String id) => MediaItem(
    id: id,
    name: name,
    url: 'http://x.example/movie/$id.mkv',
    group: 'Film',
    type: ContentType.movie);

void main() {
  test('SRT okunur ve doğru anda gösterilir', () {
    final cues = parseSubtitles(_srt);
    expect(cues, hasLength(2));
    expect(subtitleAt(cues, const Duration(seconds: 2)), 'Merhaba\ndünya');
    expect(subtitleAt(cues, const Duration(seconds: 10)), isNull);
    expect(subtitleAt(cues, const Duration(seconds: 61)), 'İkinci');
  });

  test('WebVTT okunur', () {
    final cues = parseSubtitles('WEBVTT\n\n00:05.500 --> 00:07.000\nSelam');
    expect(cues.single.start, const Duration(milliseconds: 5500));
  });

  test('film adı aramaya uygun hâle gelir', () {
    expect(subtitleQuery('TR | Yıldızlararası (2014) 4K'), 'Yıldızlararası');
    expect(subtitleQuery('[EN] The Matrix 1080p'), 'The Matrix');
    expect(subtitleQuery('Yenilmezler'), 'Yenilmezler');
    expect(subtitleQuery('Matrix Altyazılı 4K'), 'Matrix');
    expect(subtitleQuery('Matrix ALTYAZILI'), 'Matrix');
    expect(subtitleQuery('Dualı Gece'), 'Dualı Gece');
  });

  test('diller ve parça adları tanınır', () {
    expect(normalizeLanguage('tur'), 'tr');
    expect(normalizeLanguage('en-US'), 'en');
    expect(normalizeLanguage('Turkish'), 'tr');
    expect(normalizeLanguage('und'), isNull);
    expect(trackLabel(2, language: 'eng', channels: 6), 'İngilizce · 6 kanal');
    expect(trackLabel(2), '2. parça');
  });

  test('aynı filmin başka kaliteleri bulunur', () {
    final all = [
      _item('Matrix FHD', '1'),
      _item('Matrix 4K', '2'),
      _item('Matrix 2 4K', '3'),
    ];
    expect(otherVersions(all.first, all).map((e) => e.id), ['2']);
    expect(resolutionLabel(1920, 800), 'Full HD (1920×800)');
  });

  test('altyazı aranır, indirilir ve ikinci kez indirilmez', () async {
    final dir = await Directory.systemTemp.createTemp('altyazi');
    addTearDown(() => dir.delete(recursive: true));
    var downloads = 0;
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/subtitles')) {
        expect(r.headers['Api-Key'], 'anahtar');
        expect(r.url.queryParameters['languages'], 'tr');
        expect(r.url.queryParameters['season_number'], '1');
        return http.Response(
            jsonEncode({
              'data': [
                {
                  'attributes': {
                    'language': 'tr',
                    'release': 'WEB',
                    'download_count': 5,
                    'feature_details': {'movie_name': 'Dizi'},
                    'files': [
                      {'file_id': 42, 'file_name': 'a.srt'}
                    ]
                  }
                }
              ]
            }),
            200);
      }
      if (r.url.path.endsWith('/download')) {
        downloads++;
        return http.Response(
            jsonEncode({'link': 'https://dl.example/a.srt'}), 200);
      }
      return http.Response.bytes(utf8.encode(_srt), 200);
    });
    final s =
        SubtitleService(apiKey: 'anahtar', client: client, cacheDir: dir);
    final found = await s.search('Dizi', 'tr', season: 1, episode: 2);
    expect(found.single.name, 'Dizi\nWEB');
    expect(await s.download(found.single), hasLength(2));
    expect(await s.download(found.single), hasLength(2));
    expect(downloads, 1);
  });

  test('günlük sınır anlaşılır bir iletiyle bildirilir', () async {
    final s = SubtitleService(
        apiKey: 'a', client: MockClient((_) async => http.Response('', 406)));
    expect(
        s.search('x', 'tr'),
        throwsA(isA<SubtitleException>()
            .having((e) => e.message, 'message', contains('sınırına'))));
  });
}
