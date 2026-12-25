import 'dart:async';

import 'package:media_kit/media_kit.dart';

/// Radyoyu çalan ses çıkışı (testlerde sahtesi kullanılır).
abstract class RadioOutput {
  /// Ses gelmeye başlayınca.
  void Function()? onStarted;

  /// Yayın bitince ya da kopunca.
  void Function()? onEnded;

  Future<void> open(String url);
  Future<void> stop();
  Future<void> dispose();
}

class MpvRadioOutput extends RadioOutput {
  Player? _player;
  final _subs = <StreamSubscription>[];
  Duration _first = Duration.zero;
  bool _open = false;

  Player get _ready {
    final known = _player;
    if (known != null) return known;
    final p = _player = Player();
    _subs
      // İlerleyen zaman: radyo çalıyor demektir.
      ..add(p.stream.position.listen((at) {
        if (!_open || at == Duration.zero) return;
        if (_first == Duration.zero) {
          _first = at;
        } else if (at != _first) {
          onStarted?.call();
        }
      }))
      ..add(p.stream.completed.listen((done) {
        if (done && _open) onEnded?.call();
      }));
    return p;
  }

  @override
  Future<void> open(String url) async {
    final p = _ready;
    _open = false;
    await p.stop();
    _first = Duration.zero;
    await p.open(Media(url, httpHeaders: const {'User-Agent': 'SFBETA/1.0'}));
    _open = true;
  }

  @override
  Future<void> stop() async {
    _open = false;
    await _player?.stop();
  }

  @override
  Future<void> dispose() async {
    _open = false;
    for (final s in _subs) {
      await s.cancel();
    }
    await _player?.dispose();
  }
}
