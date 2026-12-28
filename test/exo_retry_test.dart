import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/services/playback.dart';
import 'package:sfbeta/services/screen_awake.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// İlk [failures] açılışta hata veren, sonra oynayan sahte ExoPlayer.
class _FakeExo extends VideoPlayerPlatform {
  final int failures;
  final String message;
  int opened = 0;

  /// Açılan bu kadar yayın, oynamaya başladıktan sonra kesilir.
  final int drops;
  _FakeExo(this.failures, this.message, {this.drops = 0});

  @override
  Future<void> init() async {}
  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async =>
      ++opened;
  @override
  Stream<VideoEvent> videoEventsFor(int playerId) async* {
    if (playerId <= failures) {
      throw PlatformException(code: 'VideoError', message: message);
    }
    yield VideoEvent(
      eventType: VideoEventType.initialized,
      duration: Duration.zero,
      size: const Size(1280, 720),
      rotationCorrection: 0,
    );
    if (playerId <= drops) {
      await Future<void>.delayed(const Duration(milliseconds: 1000));
      yield VideoEvent(eventType: VideoEventType.completed);
      // Bitmeyen akış, oynatıcı kapatılırken sonsuza dek bekletir.
      return;
    }
    await Completer<void>().future;
  }

  @override
  Future<void> dispose(int playerId) async {}
  @override
  Future<void> play(int playerId) async {}
  @override
  Future<void> pause(int playerId) async {}
  @override
  Future<void> seekTo(int playerId, Duration position) async {}
  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> setVolume(int playerId, double volume) async {}
  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}
  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}
  @override
  Future<Duration> getPosition(int playerId) async =>
      drops > 0 ? const Duration(seconds: 5) : Duration.zero;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ExoPlayer\'ın geçici hatasında aynı oynatıcı bir kez daha denenir',
      () async {
    final fake = _FakeExo(1, 'Video player had error: Source error');
    VideoPlayerPlatform.instance = fake;
    final p = Playback(const AppSettings(), exoAvailable: true);
    addTearDown(p.dispose);
    await p.openItem(const MediaItem(
        id: '1',
        name: 'Kanal',
        url: 'http://x.example/live/1.ts',
        group: 'Genel',
        type: ContentType.live));
    await Future<void>.delayed(const Duration(milliseconds: 2500));
    expect(fake.opened, 2);
    expect(p.engine, VideoEngine.exo);
    expect(p.started, isTrue);
    expect(p.error, isNull);
  });

  test('kesilen canlı yayına aynı oynatıcıyla yeniden bağlanılır', () async {
    final fake = _FakeExo(0, '', drops: 1);
    VideoPlayerPlatform.instance = fake;
    final p = Playback(const AppSettings(), exoAvailable: true);
    addTearDown(p.dispose);
    await p.openItem(const MediaItem(
        id: '3',
        name: 'Kanal',
        url: 'http://x.example/live/3.ts',
        group: 'Genel',
        type: ContentType.live));
    await Future<void>.delayed(const Duration(milliseconds: 2500));
    expect(fake.opened, 2);
    expect(p.engine, VideoEngine.exo);
    expect(p.started, isTrue);
    expect(p.error, isNull);
  });

  test('duraklatılıp sürdürülen canlı yayın yeniden açılmaz', () async {
    final fake = _FakeExo(0, '');
    VideoPlayerPlatform.instance = fake;
    final p = Playback(const AppSettings(), exoAvailable: true);
    addTearDown(p.dispose);
    await p.openItem(const MediaItem(
        id: '5',
        name: 'Kanal',
        url: 'http://x.example/live/5.ts',
        group: 'Genel',
        type: ContentType.live));
    await Future<void>.delayed(const Duration(milliseconds: 500));
    await p.playOrPause();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(p.playing, isFalse);
    await p.playOrPause();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(p.playing, isTrue);
    expect(fake.opened, 1);
  });

  test('biten film yeniden açılmaz', () async {
    final fake = _FakeExo(0, '', drops: 1);
    VideoPlayerPlatform.instance = fake;
    final p = Playback(const AppSettings(playerEngine: PlayerEngine.exo),
        exoAvailable: true);
    addTearDown(p.dispose);
    await p.openItem(const MediaItem(
        id: '4',
        name: 'Film',
        url: 'http://x.example/movie/4.mp4',
        group: 'Genel',
        type: ContentType.movie));
    await Future<void>.delayed(const Duration(milliseconds: 2500));
    expect(fake.opened, 1);
    expect(p.error, isNull);
  });

  test('ExoPlayer oynarken ekran koruyucu engellenir', () async {
    final calls = <bool>[];
    final old = ScreenAwake.apply;
    ScreenAwake.apply = (on) async => calls.add(on);
    addTearDown(() => ScreenAwake.apply = old);
    VideoPlayerPlatform.instance = _FakeExo(0, '');
    final p = Playback(const AppSettings(), exoAvailable: true);
    await p.openItem(const MediaItem(
        id: '2',
        name: 'Kanal',
        url: 'http://x.example/live/2.ts',
        group: 'Genel',
        type: ContentType.live));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(p.started, isTrue);
    expect(calls, [true]);
    p.dispose();
  });

  test('çözücü hatası ile bağlantı hatası ayırt edilir', () {
    expect(
        Playback.isDecoderError('Video player had error '
            'androidx.media3.exoplayer.ExoPlaybackException: '
            'MediaCodecVideoRenderer error, index=0'),
        isTrue);
    expect(
        Playback.isDecoderError('Video player had error '
            'androidx.media3.exoplayer.ExoPlaybackException: Source error'),
        isFalse);
  });
}
