import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/services/playback.dart';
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

  test('oynatma ayarları sıfırlanınca diğer seçimler korunur', () {
    final r = const AppSettings(
            liveFormat: LiveFormat.m3u8,
            userAgentMode: UserAgentMode.custom,
            customUserAgent: 'Ozel/1.0',
            autoRetryOtherFormat: false,
            networkTimeoutSeconds: 60,
            playerEngine: PlayerEngine.vlc,
            autoEpg: false,
            autoRefreshDaily: false,
            autoUpdateCheck: false)
        .resetPlayback();
    expect(
        r.toJson(),
        const AppSettings(
                autoEpg: false, autoRefreshDaily: false, autoUpdateCheck: false)
            .toJson());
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

  test('oynatıcı motoru kaydedilir ve canlı kanallar için seçilir', () {
    final s = AppSettings.fromJson(const AppSettings(
            playerEngine: PlayerEngine.mpv, autoUpdateCheck: false)
        .toJson());
    expect(s.playerEngine, PlayerEngine.mpv);
    expect(s.autoUpdateCheck, isFalse);

    const live = MediaItem(
        id: 'l',
        name: 'K',
        url: 'http://x/live/a/b/1.ts',
        group: 'g',
        type: ContentType.live);
    const movie = MediaItem(
        id: 'm',
        name: 'F',
        url: 'http://x/movie/a/b/1.mkv',
        group: 'g',
        type: ContentType.movie);
    final auto = Playback(const AppSettings(), exoAvailable: true);
    expect(auto.engineFor(live), VideoEngine.exo);
    expect(auto.engineFor(movie), VideoEngine.mpv);
    // Dizi bölümleri (yalnızca adresle açılır) da MPV ile oynar.
    expect(auto.engineFor(null), VideoEngine.mpv);
    final mpv = Playback(const AppSettings(playerEngine: PlayerEngine.mpv),
        exoAvailable: true);
    expect(mpv.engineFor(live), VideoEngine.mpv);
    final desktop = Playback(const AppSettings(), exoAvailable: false);
    expect(desktop.engineFor(live), VideoEngine.mpv);
    final exo = Playback(const AppSettings(playerEngine: PlayerEngine.exo),
        exoAvailable: true);
    expect(exo.engineFor(movie), VideoEngine.exo);
  });

  test('kanal hatırlanan oynatıcıyla açılır',
      () {
    const live = MediaItem(
        id: 'l',
        name: 'K',
        url: 'http://x/live/a/b/7.ts',
        group: 'g',
        type: ContentType.live);
    Playback.channelEngines.clear();
    addTearDown(Playback.channelEngines.clear);
    final p = Playback(const AppSettings(), exoAvailable: true);
    expect(p.engineFor(live), VideoEngine.exo);
    Playback.channelEngines[live.url] = VideoEngine.vlc;
    expect(p.engineFor(live), VideoEngine.vlc);
    // VLC yalnızca Android'de var; diğer cihazda varsayılan kullanılır.
    expect(Playback(const AppSettings(), exoAvailable: false).engineFor(live),
        VideoEngine.mpv);
    // Ayarlar'dan seçilen oynatıcı önce gelir.
    expect(
        Playback(const AppSettings(playerEngine: PlayerEngine.mpv),
                exoAvailable: true)
            .engineFor(live),
        VideoEngine.mpv);
  });

  test('açılmayan yayında oynatıcılar sırayla denenir', () {
    final p = Playback(const AppSettings(), exoAvailable: true);
    final tried = <VideoEngine>{};
    final order = <VideoEngine>[];
    for (var e = Playback.firstUntried(p.engines, tried);
        e != null;
        e = Playback.firstUntried(p.engines, tried)) {
      order.add(e);
      tried.add(e);
    }
    expect(order, [
      VideoEngine.exo,
      VideoEngine.mpv,
      VideoEngine.vlc,
      VideoEngine.mpvSoft,
      VideoEngine.system
    ]);
    // Başka bir oynatıcıyla başlanırsa kalanların hepsi yine denenir.
    expect(Playback.firstUntried(p.engines, {VideoEngine.vlc}),
        VideoEngine.exo);
    expect(Playback(const AppSettings(), exoAvailable: false).engines,
        [VideoEngine.mpv, VideoEngine.mpvSoft]);
  });

  test('ağır çekimde yazılımla çözme denenmez, geçici hatada ExoPlayer\'a dönülür',
      () {
    final all =
        Playback(const AppSettings(), exoAvailable: true).engines;
    // ExoPlayer açamadı, MPV ağır kaldı.
    const tried = {VideoEngine.exo, VideoEngine.mpv};
    expect(Playback.nextAfterSlow(all, tried, revisitExo: true),
        VideoEngine.exo);
    expect(Playback.nextAfterSlow(all, tried), VideoEngine.vlc);
    expect(Playback.nextAfterSlow(all, {...tried, VideoEngine.vlc}),
        VideoEngine.system);
    expect(
        Playback.nextAfterSlow(
            all, {...tried, VideoEngine.vlc, VideoEngine.system}),
        isNull);
    // Saklanmış MPV ile açılıp ağır kalan kanal önce ExoPlayer'a geçer.
    expect(Playback.nextAfterSlow(all, {VideoEngine.mpv}), VideoEngine.exo);
    // Windows ve iOS'ta başka hızlı oynatıcı yok.
    final desktop =
        Playback(const AppSettings(), exoAvailable: false).engines;
    expect(Playback.nextAfterSlow(desktop, {VideoEngine.mpv}, revisitExo: true),
        isNull);
  });

  test('sessiz kalacak ses ve açılışta takılan yayın anlaşılır', () {
    expect(Playback.exoAudioProblem(tracks: 0, selected: false), isNotNull);
    expect(Playback.exoAudioProblem(tracks: 2, selected: false), isNotNull);
    expect(Playback.exoAudioProblem(tracks: 1, selected: true, channels: 6),
        isNotNull);
    expect(Playback.exoAudioProblem(tracks: 1, selected: true, channels: 2),
        isNull);
    expect(Playback.exoAudioProblem(tracks: 1, selected: true), isNull);
    // Kullanıcı ExoPlayer'ı kendisi seçtiyse 5.1 sese karışılmaz.
    expect(
        Playback.exoAudioProblem(
            tracks: 1, selected: true, channels: 6, chosen: true),
        isNull);

    expect(Playback.isStuckAtStart(7, buffering: false), isFalse);
    expect(Playback.isStuckAtStart(8, buffering: false), isTrue);
    expect(Playback.isStuckAtStart(8, buffering: true), isFalse);
    expect(Playback.isStuckAtStart(15, buffering: true), isTrue);
  });

  test('açılamayan dosya ile ara hatalar ayırt edilir', () {
    expect(Playback.isOpenFailure('Failed to open http://x/movie/1.mkv.'), isTrue);
    expect(Playback.isOpenFailure('Failed to recognize file format.'), isTrue);
    expect(Playback.isOpenFailure('Error decoding audio.'), isFalse);
    expect(Playback.isOpenFailure('Failed to open audio driver.'), isFalse);
  });

  test('durdurulmuş oynatıcı yeniden durdurulunca bir şey yapmaz', () async {
    final p = Playback(const AppSettings(), exoAvailable: false);
    expect(await p.suspend(), isFalse);
    p.dispose();
  });
}
