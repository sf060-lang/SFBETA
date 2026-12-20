import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/services/m3u_parser.dart';

void main() {
  test('Xtream canlı adresinde TS ve m3u8 arası geçiş', () {
    expect(AppSettings.alternateLiveUrl('http://a.com:80/live/u/p/123.ts'),
        'http://a.com:80/live/u/p/123.m3u8');
    expect(AppSettings.alternateLiveUrl('http://a.com/live/u/p/123.m3u8'),
        'http://a.com/live/u/p/123.ts');
    expect(
        AppSettings.alternateLiveUrl('http://a.com/movie/u/p/1.mp4'), isNull);
    expect(AppSettings.alternateLiveUrl('http://a.com/kanal.m3u8'), isNull);
  });

  test('ayarlar kaydedilip okunur', () {
    const s = AppSettings(
        liveFormat: LiveFormat.m3u8,
        userAgentMode: UserAgentMode.custom,
        customUserAgent: 'Ozel/1.0',
        autoEpg: false,
        networkTimeoutSeconds: 45);
    final r = AppSettings.fromJson(s.toJson());
    expect(r.liveFormat, LiveFormat.m3u8);
    expect(r.userAgent, 'Ozel/1.0');
    expect(r.autoEpg, isFalse);
    expect(r.networkTimeoutSeconds, 45);
    expect(AppSettings.fromJson({}).liveFormat, LiveFormat.ts);
    expect(const AppSettings().userAgent, AppSettings.vlcUserAgent);
  });

  test('M3U içindeki User-Agent ve Referer okunur', () {
    const text = '''#EXTM3U
#EXTINF:-1 group-title="Haber",Kanal A
#EXTVLCOPT:http-user-agent=Ozel Oynatici
#EXTVLCOPT:http-referrer=http://example.com/
http://example.com/a.m3u8
#EXTINF:-1,Kanal B
http://example.com/b.ts|User-Agent=Kodi%2F20&Referer=http://example.com/b
#EXTINF:-1,Kanal C
http://example.com/c.ts
''';
    final items = M3uParser.parse(text).items;
    expect(items.length, 3);
    expect(items[0].headers,
        {'User-Agent': 'Ozel Oynatici', 'Referer': 'http://example.com/'});
    expect(items[1].url, 'http://example.com/b.ts');
    expect(items[1].headers['User-Agent'], 'Kodi/20');
    expect(items[1].headers['Referer'], 'http://example.com/b');
    expect(items[2].headers, isEmpty);
  });
}
