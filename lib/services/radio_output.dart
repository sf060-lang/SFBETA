import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';
import 'package:video_player/video_player.dart';

/// Radyoyu çalan ses çıkışı (testlerde sahtesi kullanılır).
abstract class RadioOutput {
  /// Ses gelmeye başlayınca.
  void Function()? onStarted;

  /// Yayın açılamayınca, bitince ya da kopunca.
  void Function()? onEnded;

  Future<void> open(String url);
  Future<void> stop();
  Future<void> dispose() => stop();
}

/// Ana radyo oynatıcısı. Her yayın yeni oynatıcıyla açılır; böylece önceki
/// radyonun geç gelen olayı yenisini durdurmaz.
class MpvRadioOutput extends RadioOutput {
  Player? _player;
  final _subs = <StreamSubscription>[];
  int _id = 0;

  @override
  Future<void> open(String url) async {
    final id = ++_id;
    await _release();
    if (id != _id) return;
    final p = _player = Player();
    var first = Duration.zero;
    _subs
      // İlerleyen zaman: radyo çalıyor demektir.
      ..add(p.stream.position.listen((at) {
        if (at == Duration.zero) return;
        if (first == Duration.zero) {
          first = at;
        } else if (at != first) {
          onStarted?.call();
        }
      }))
      ..add(p.stream.completed.listen((done) {
        if (done) onEnded?.call();
      }))
      ..add(p.stream.error.listen((e) {
        // Diğer iletiler çalmaya engel olmayan uyarılar olabilir.
        if (e.startsWith('Failed to')) onEnded?.call();
      }));
    await p.open(Media(url, httpHeaders: const {'User-Agent': 'SFBETA/1.0'}));
  }

  Future<void> _release() async {
    final p = _player;
    _player = null;
    final subs = _subs.toList();
    _subs.clear();
    for (final s in subs) {
      s.cancel().ignore();
    }
    await p?.dispose();
  }

  @override
  Future<void> stop() {
    _id++;
    return _release();
  }
}

/// Cihazın kendi oynatıcısı (Android: ExoPlayer, iOS: AVPlayer). MPV'nin
/// açamadığı radyolarda denenir.
class DeviceRadioOutput extends RadioOutput {
  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  VideoPlayerController? _player;
  int _id = 0;

  @override
  Future<void> open(String url) async {
    final id = ++_id;
    await _release();
    if (id != _id) return;
    final c = _player = VideoPlayerController.networkUrl(
      Uri.parse(url),
      // Bazı radyo sunucuları tanımadığı uygulamaları reddeder.
      httpHeaders: const {'User-Agent': 'VLC/3.0.20 LibVLC/3.0.20'},
      formatHint:
          url.toLowerCase().contains('.m3u8') ? VideoFormat.hls : null,
      // Ana oynatıcı gibi, uygulama arkadayken de çalsın.
      videoPlayerOptions: VideoPlayerOptions(allowBackgroundPlayback: true),
    );
    await c.initialize();
    if (id != _id) return;
    final first = c.value.position;
    c.addListener(() {
      if (id != _id) return;
      final v = c.value;
      if (v.hasError || v.isCompleted) {
        onEnded?.call();
      } else if (v.isPlaying && v.position > first) {
        onStarted?.call();
      }
    });
    await c.play();
  }

  Future<void> _release() async {
    final c = _player;
    _player = null;
    await c?.dispose();
  }

  @override
  Future<void> stop() {
    _id++;
    return _release();
  }
}
