import 'package:flutter/services.dart';

import 'languages.dart';
import 'playback.dart' show TrackOption;

/// Android'deki yedek oynatıcılardan biri (VLC ya da sistem oynatıcısı).
/// Görüntü [textureId] dokusuna çizilir.
class NativePlayer {
  static const _channel = MethodChannel('sfbeta/players');
  static final _open = <int, NativePlayer>{};
  static int _nextId = 1;

  final int _id = _nextId++;

  /// Olay türü (playing, paused, started, buffering, size, ended, error) ve
  /// varsa hata metni.
  final void Function(String type, String? message) onEvent;

  int? textureId;
  double aspect = 16 / 9;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  int width = 0;
  int height = 0;
  bool playing = false;
  bool buffering = true;

  NativePlayer(this.onEvent);

  /// Yayını açar. Oynatıcı bu cihazda yoksa hata fırlatır.
  Future<void> open(String kind, String url,
      {required Map<String, String> headers, required int timeout}) async {
    if (_open.isEmpty) _channel.setMethodCallHandler(_handle);
    _open[_id] = this;
    try {
      final id = await _channel.invokeMethod<int>('create', {
        'id': _id,
        'kind': kind,
        'url': url,
        'headers': headers,
        'timeout': timeout,
      });
      // Beklerken kapatıldıysa yerel tarafta da bırak.
      if (!_open.containsKey(_id)) {
        await _channel.invokeMethod('release', {'id': _id});
        return;
      }
      textureId = id;
    } catch (_) {
      _open.remove(_id);
      rethrow;
    }
  }

  static Future<void> _handle(MethodCall call) async {
    final a = call.arguments as Map;
    final p = _open[a['id']];
    if (p == null) return;
    final type = a['type'] as String;
    switch (type) {
      case 'playing':
        p.playing = true;
      case 'paused' || 'ended' || 'error':
        p.playing = false;
      case 'started':
        p.buffering = false;
      case 'buffering':
        p.buffering = a['value'] == true;
      case 'size':
        p.aspect = (a['aspect'] as num).toDouble();
    }
    p.onEvent(type, a['message'] as String?);
  }

  Future<void> _call(String method, [Map<String, Object?> args = const {}]) =>
      _channel.invokeMethod(method, {'id': _id, ...args});

  Future<void> play() => _call('play');
  Future<void> pause() => _call('pause');
  Future<void> seekTo(Duration to) =>
      _call('seekTo', {'ms': to.inMilliseconds});

  /// Konumu, süreyi ve görüntü boyutunu yerel oynatıcıdan alır.
  Future<void> refresh() async {
    final s = await _channel.invokeMapMethod<String, Object?>(
        'state', {'id': _id});
    if (s == null) return;
    int n(String key) => (s[key] as num?)?.toInt() ?? 0;
    position = Duration(milliseconds: n('position'));
    duration = Duration(milliseconds: n('duration'));
    width = n('width');
    height = n('height');
  }

  Future<List<TrackOption>> tracks(String kind) async {
    final list = await _channel.invokeListMethod<Map<Object?, Object?>>(
        'tracks', {'id': _id, 'kind': kind});
    return [
      for (final (i, t) in (list ?? const []).indexed)
        () {
          final name = '${t['name'] ?? ''}';
          // VLC dili adın içinde verir: "Track 1 - [Turkish]"
          final inName = RegExp(r'\[([^\]]+)\]').firstMatch(name)?.group(1);
          final lang = normalizeLanguage(t['language'] as String? ?? inName);
          return TrackOption(
              '${t['id']}',
              kind == 'video'
                  ? (name.isEmpty ? '${i + 1}. görüntü' : name)
                  : trackLabel(i + 1,
                      language: lang, title: lang == null ? name : null),
              language: lang,
              selected: t['selected'] == true);
        }()
    ];
  }

  Future<void> selectTrack(String kind, String? id) => _call('selectTrack',
      {'kind': kind, 'track': id == null ? null : int.tryParse(id)});
  Future<void> setSpeed(double v) => _call('speed', {'speed': v});
  Future<void> setVolume(int percent) => _call('volume', {'percent': percent});

  Future<void> dispose() async {
    if (_open.remove(_id) == null) return;
    try {
      await _call('release');
    } catch (_) {}
  }
}
