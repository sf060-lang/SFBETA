import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/screens/fullscreen_player.dart';
import 'package:sfbeta/services/playback.dart';
import 'package:sfbeta/services/screen_awake.dart';
import 'package:sfbeta/state/iptv_controller.dart';
import 'package:sfbeta/widgets/video_view.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'memory_storage.dart';

/// Yayını hiç başlatmayan sahte oynatıcı.
class _Silent extends VideoPlayerPlatform {
  var opened = 0;
  @override
  Future<void> init() async {}
  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async =>
      ++opened;
  @override
  Stream<VideoEvent> videoEventsFor(int playerId) =>
      StreamController<VideoEvent>().stream;
  @override
  Widget buildViewWithOptions(VideoViewOptions options) => const SizedBox();
  @override
  Future<void> dispose(int playerId) async {}
  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}
}

void main() {
  late _Silent fake;

  Future<Playback> failed(WidgetTester tester, ContentType type) async {
    final old = ScreenAwake.apply;
    ScreenAwake.apply = (_) async {};
    addTearDown(() => ScreenAwake.apply = old);
    fake = _Silent();
    VideoPlayerPlatform.instance = fake;
    final p = Playback(const AppSettings(playerEngine: PlayerEngine.exo),
        exoAvailable: true);
    p.openItem(MediaItem(
        id: '1',
        name: 'Deneme',
        url: 'http://x.example/live/1.ts',
        group: 'Genel',
        type: type));
    await tester.pump(const Duration(milliseconds: 300));
    p.error = 'ExoPlayer: Source error';
    return p;
  }

  testWidgets('açılmayan kanalda açıklama çıkar, OK yeniden dener',
      (tester) async {
    tester.view.physicalSize = const Size(960, 540);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final p = await failed(tester, ContentType.live);
    await tester.pumpWidget(IptvScope(
      controller: IptvController(MemoryStorage()),
      child: MaterialApp(
          home: FullscreenPlayer(playback: p, ownsPlayback: true)),
    ));
    await tester.pump();
    expect(find.text('Bu kanal şu an açılamıyor'), findsOneWidget);
    expect(find.textContaining('yayın sağlayıcınıza bildirin'), findsOneWidget);
    expect(fake.opened, 1);

    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(milliseconds: 300));
    expect(fake.opened, 2);
    expect(find.text('Bu kanal şu an açılamıyor'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 40));
  });

  testWidgets('film yazısı küçük pencereye sığar', (tester) async {
    final p = await failed(tester, ContentType.movie);
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: SizedBox(
            width: 320, height: 180, child: VideoView(playback: p, compact: true)),
      ),
    ));
    expect(find.text('Bu yayın şu an açılamıyor'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    p.dispose();
    await tester.pump(const Duration(seconds: 40));
  });
}
