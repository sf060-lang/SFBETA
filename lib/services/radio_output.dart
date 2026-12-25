import 'dart:async';

import 'package:media_kit/media_kit.dart';

/// Radyoyu çalan ses çıkışı (testlerde sahtesi kullanılır).
abstract class RadioOutput {
  /// Ses geldikçe (çalarken sürekli) çağrılır.
  void Function()? onStarted;

  /// Yayın bitince ya da kopunca.
  void Function()? onEnded;

  Future<void> open(String url, {Map<String, String> headers = const {}});
  Future<void> stop();

  /// Yol tarifi gibi kısa seslerde yayın durdurulmadan susturulur.
  Future<void> setMuted(bool muted) async {}
  Future<void> dispose();
}

/// Görüntüyü hiç açmaz; TV kanalının da yalnızca sesi çalar.
class MpvRadioOutput extends RadioOutput {
  static const _agent = 'SFBETA/1.0';

  Player? _player;
  final _subs = <StreamSubscription>[];
  Duration _first = Duration.zero;
  bool _open = false;

  /// Hızlı kanal değişiminde yalnızca son istek geçerlidir.
  int _request = 0;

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
          _first = at;
          onStarted?.call();
        }
      }))
      ..add(p.stream.completed.listen((done) {
        if (done && _open) onEnded?.call();
      }));
    return p;
  }

  @override
  Future<void> open(String url,
      {Map<String, String> headers = const {}}) async {
    final id = ++_request;
    final p = _ready;
    _open = false;
    await p.stop();
    if (id != _request) return;
    final agent = headers['User-Agent'] ?? _agent;
    final mpv = p.platform;
    if (mpv is NativePlayer) {
      await mpv.setProperty('user-agent', agent);
      await mpv.setProperty('vid', 'no');
    }
    if (id != _request) return;
    _first = Duration.zero;
    await p.open(Media(url, httpHeaders: {...headers, 'User-Agent': agent}));
    if (id == _request) _open = true;
  }

  @override
  Future<void> stop() async {
    _request++;
    _open = false;
    await _player?.stop();
  }

  @override
  Future<void> setMuted(bool muted) async =>
      _player?.setVolume(muted ? 0 : 100);

  @override
  Future<void> dispose() async {
    _request++;
    _open = false;
    for (final s in _subs) {
      await s.cancel();
    }
    await _player?.dispose();
  }
}
