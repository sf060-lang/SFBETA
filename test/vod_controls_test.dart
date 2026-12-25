import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/screens/fullscreen_player.dart';
import 'package:sfbeta/services/playback.dart';
import 'package:sfbeta/services/screen_awake.dart';
import 'package:sfbeta/state/iptv_controller.dart';
import 'package:sfbeta/widgets/vod_controls.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'memory_storage.dart';

/// 10 dakikalık, iki ses dilli film oynatan sahte oynatıcı.
class _FakeFilm extends VideoPlayerPlatform {
  final seeks = <Duration>[];
  final speeds = <double>[];
  var pauses = 0;
  var audio = '0_0';
  var _position = const Duration(seconds: 60);

  @override
  Future<void> init() async {}
  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async => 1;
  @override
  Stream<VideoEvent> videoEventsFor(int playerId) async* {
    yield VideoEvent(
      eventType: VideoEventType.initialized,
      duration: const Duration(minutes: 10),
      size: const Size(1920, 1080),
      rotationCorrection: 0,
    );
    await Completer<void>().future;
  }

  @override
  Widget buildViewWithOptions(VideoViewOptions options) => const SizedBox();
  @override
  Future<void> dispose(int playerId) async {}
  @override
  Future<void> play(int playerId) async {}
  @override
  Future<void> pause(int playerId) async => pauses++;
  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> setVolume(int playerId, double volume) async {}
  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async =>
      speeds.add(speed);
  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}
  @override
  Future<Duration> getPosition(int playerId) async => _position;
  @override
  Future<void> seekTo(int playerId, Duration position) async {
    seeks.add(position);
    _position = position;
  }

  @override
  bool isAudioTrackSupportAvailable() => true;
  @override
  Future<List<VideoAudioTrack>> getAudioTracks(int playerId) async => [
        VideoAudioTrack(
            id: '0_0', label: null, language: 'tur', isSelected: audio == '0_0'),
        VideoAudioTrack(
            id: '0_1', label: null, language: 'en', isSelected: audio == '0_1'),
      ];
  @override
  Future<void> selectAudioTrack(int playerId, String trackId) async =>
      audio = trackId;
  @override
  bool isVideoTrackSupportAvailable() => false;
}

const _film = MediaItem(
    id: 'f1',
    name: 'Deneme Filmi FHD',
    url: 'http://x.example/movie/1.mkv',
    group: 'Film',
    type: ContentType.movie);

void main() {
  late _FakeFilm fake;

  Future<void> open(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final old = ScreenAwake.apply;
    ScreenAwake.apply = (_) async {};
    addTearDown(() => ScreenAwake.apply = old);
    Playback.preferredAudio = null;
    Playback.onPreferredAudioChanged = null;
    fake = _FakeFilm();
    VideoPlayerPlatform.instance = fake;
    final p = Playback(const AppSettings(playerEngine: PlayerEngine.exo),
        exoAvailable: true);
    p.openItem(_film);
    await tester.pumpWidget(IptvScope(
      controller: IptvController(MemoryStorage()),
      child: MaterialApp(
          home: FullscreenPlayer(playback: p, ownsPlayback: true)),
    ));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  /// Oynatıcıyı kapatır ve bekleyen sayaçların bitmesini bekler.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 40));
  }

  testWidgets('oklarla sarılır, OK ile duraklatılır', (tester) async {
    await open(tester, const Size(1280, 720));
    expect(find.text('10:00'), findsOneWidget);
    expect(find.textContaining('1920×1080'), findsOneWidget);

    // Art arda basışlar tek sarmada birleşir.
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    }
    await tester.pump(const Duration(milliseconds: 500));
    expect(fake.seeks, [const Duration(seconds: 90)]);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump(const Duration(milliseconds: 500));
    expect(fake.seeks.last, const Duration(seconds: 80));

    // Eklenti açılışta da bir kez duraklatır; yalnızca OK'in etkisine bak.
    final before = fake.pauses;
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(milliseconds: 100));
    expect(fake.pauses, before + 1);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    // Duraklatılınca denetimler kapanmaz.
    await tester.pump(const Duration(seconds: 10));
    expect(find.byType(VodControls), findsOneWidget);
    await close(tester);
  });

  testWidgets('kumandayla ayarlar açılır ve ses dili değişir', (tester) async {
    await open(tester, const Size(1280, 720));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    }
    expect(fake.seeks, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(milliseconds: 500));
    // Dil listesi oynatıcıdan gelince pencere yenilenir.
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Çözünürlük'), findsOneWidget);
    expect(find.text('Türkçe'), findsOneWidget);
    // Anahtar verilmeden derlenince indirme seçeneği görünmez.
    expect(find.text('Altyazı ara ve indir'), findsNothing);

    await tester.tap(find.text('Ses dili'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('İngilizce'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(fake.audio, '0_1');
    expect(Playback.preferredAudio, 'en');
    await close(tester);
  });

  testWidgets('kumandayla oynatma hızı değişir', (tester) async {
    await open(tester, const Size(960, 540));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Oynatma hızı'), findsOneWidget);
    await tester.tap(find.text('1.5x'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(fake.speeds.last, 1.5);
    expect(find.textContaining('Hız: 1.5x'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('telefon ekranına sığar', (tester) async {
    await open(tester, const Size(360, 640));
    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Altyazı'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
}
