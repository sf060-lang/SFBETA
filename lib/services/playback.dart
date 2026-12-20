import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../models/models.dart';

/// Tek bir oynatıcı: önizleme penceresi ile tam ekran aynı oynatıcıyı
/// paylaşır, böylece tam ekrana geçince yayın yeniden açılmaz.
class Playback extends ChangeNotifier {
  final AppSettings settings;

  late final Player player = Player(
    configuration: const PlayerConfiguration(
      bufferSize: 64 * 1024 * 1024,
      logLevel: MPVLogLevel.warn,
      // IPTV yayınlarında kullanılan ağ protokolleri.
      protocolWhitelist: [
        'file',
        'tcp',
        'tls',
        'http',
        'https',
        'crypto',
        'data',
        'hls',
        'udp',
        'rtp',
        'rtmp',
        'rtmps',
        'rtsp',
        'httpproxy',
        'ffrtmphttp',
      ],
    ),
  );
  late final VideoController video = VideoController(player);

  MediaItem? item;
  String url = '';
  List<MediaItem> playlist = const [];

  /// Yayın görüntü ya da ses vermeye başladı mı?
  bool started = false;
  bool buffering = false;

  /// Yalnızca yayın hiç başlamadıysa dolu olur.
  String? error;
  final log = <String>[];

  final _subs = <StreamSubscription>[];
  Timer? _watchdog;
  Timer? _errorDelay;
  bool _triedAlternate = false;
  Duration _firstPos = Duration.zero;
  bool _ready = false;
  bool _disposed = false;

  Playback(this.settings) {
    _subs.add(player.stream.error.listen(_onError));
    _subs.add(player.stream.log.listen((l) {
      if (l.level == 'error' || l.level == 'fatal') {
        _addLog('${l.prefix}: ${l.text.trim()}');
      }
    }));
    _subs.add(player.stream.buffering.listen((b) {
      buffering = b;
      _notify();
    }));
    // Görüntü boyutu, ses ya da ilerleyen zaman: yayın oynuyor demektir.
    _subs.add(player.stream.width.listen((w) {
      if (w != null && w > 0) _markStarted();
    }));
    _subs.add(player.stream.audioParams.listen((p) {
      if ((p.sampleRate ?? 0) > 0) _markStarted();
    }));
    _subs.add(player.stream.position.listen((p) {
      if (p == Duration.zero) return;
      if (_firstPos == Duration.zero) {
        _firstPos = p;
      } else if (p != _firstPos) {
        _markStarted();
      }
    }));
  }

  Future<void> _prepare() async {
    if (_ready) return;
    _ready = true;
    final native = player.platform;
    if (native is NativePlayer) {
      final props = <String, String>{
        'network-timeout': '${settings.networkTimeoutSeconds}',
        // Kopan yayınlara yeniden bağlan.
        'stream-lavf-o':
            'reconnect=1,reconnect_streamed=1,reconnect_on_network_error=1,reconnect_delay_max=5',
        'cache-on-disk': 'no',
        'demuxer-max-back-bytes': '${8 * 1024 * 1024}',
        'tls-verify': 'no',
      };
      for (final e in props.entries) {
        try {
          await native.setProperty(e.key, e.value);
        } catch (_) {}
      }
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _addLog(String line) {
    if (line.isEmpty) return;
    log.add(line);
    if (log.length > 30) log.removeAt(0);
  }

  void _markStarted() {
    _watchdog?.cancel();
    _errorDelay?.cancel();
    if (started && error == null) return;
    started = true;
    error = null;
    _notify();
  }

  void _onError(String e) {
    _addLog(e);
    // Yayın oynuyorsa mpv'nin ara hataları (bozuk bir parça, altyazı vb.)
    // ekrana yazılmaz.
    if (started) return;
    final alt = AppSettings.alternateLiveUrl(url);
    if (settings.autoRetryOtherFormat && !_triedAlternate && alt != null) {
      _triedAlternate = true;
      _addLog('Diğer biçim deneniyor: ${alt.split('.').last}');
      _openUrl(alt);
      return;
    }
    // Hatayı hemen göstermeyip birkaç saniye bekle; bu sürede yayın
    // başlarsa uyarı hiç çıkmaz.
    _errorDelay?.cancel();
    _errorDelay = Timer(const Duration(seconds: 4), () {
      if (!started) {
        error = e;
        _notify();
      }
    });
  }

  /// Bir kanalı ya da filmi açar.
  Future<void> openItem(MediaItem i, {List<MediaItem>? list}) async {
    item = i;
    if (list != null) playlist = list;
    _triedAlternate = false;
    log.clear();
    await _openUrl(i.url);
  }

  /// Adresi doğrudan açar (dizi bölümleri gibi).
  Future<void> openUrl(String u) async {
    _triedAlternate = false;
    log.clear();
    await _openUrl(u);
  }

  Future<void> retry({bool otherFormat = false}) async {
    final alt = AppSettings.alternateLiveUrl(url);
    _triedAlternate = true;
    await _openUrl(otherFormat && alt != null ? alt : url);
  }

  Future<void> _openUrl(String u) async {
    await _prepare();
    url = u;
    started = false;
    error = null;
    buffering = true;
    _firstPos = Duration.zero;
    _watchdog?.cancel();
    _errorDelay?.cancel();
    _notify();

    final headers = <String, String>{...item?.headers ?? const {}};
    final ua = headers.remove('User-Agent') ?? settings.userAgent;
    final native = player.platform;
    if (native is NativePlayer) {
      try {
        await native.setProperty('user-agent', ua);
      } catch (_) {}
    }
    _watchdog =
        Timer(Duration(seconds: settings.networkTimeoutSeconds + 10), () {
      if (!started && error == null) {
        error = 'Yayın ${settings.networkTimeoutSeconds} saniyede başlamadı.';
        _notify();
      }
    });
    if (_disposed) return;
    await player.open(Media(u, httpHeaders: headers));
  }

  /// Listede önceki/sonraki kanala geçer.
  MediaItem? zap(int delta) {
    final cur = item;
    if (playlist.length < 2 || cur == null) return null;
    final idx = playlist.indexWhere((e) => e.url == cur.url);
    final next = playlist[(idx + delta + playlist.length) % playlist.length];
    openItem(next);
    return next;
  }

  Future<void> seek(int seconds) async {
    final pos = player.state.position + Duration(seconds: seconds);
    await player.seek(pos < Duration.zero ? Duration.zero : pos);
  }

  @override
  void dispose() {
    _disposed = true;
    _watchdog?.cancel();
    _errorDelay?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    player.dispose();
    super.dispose();
  }
}
