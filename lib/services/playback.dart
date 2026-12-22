import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:video_player/video_player.dart';

import '../models/models.dart';
import 'speed_monitor.dart';

/// Tek bir oynatıcı: önizleme penceresi ile tam ekran aynı oynatıcıyı
/// paylaşır, böylece tam ekrana geçince yayın yeniden açılmaz.
class Playback extends ChangeNotifier {
  final AppSettings settings;

  Player? _mpv;
  VideoController? _video;

  /// MPV (libmpv) oynatıcısı; yalnızca gerektiğinde oluşturulur.
  Player get player => _mpv ??= _createMpv();
  VideoController get video => _video ??= VideoController(player);

  Player _createMpv() {
    final pl = Player(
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
    _listenMpv(pl);
    return pl;
  }

  /// Android'de canlı kanalları oynatan ExoPlayer (donanım hızlandırmalı).
  VideoPlayerController? exo;

  /// Şu an ExoPlayer mı kullanılıyor?
  bool usingExo = false;

  /// Oynatıcı motorunun adı (bilgi için).
  String get engineName => usingExo ? 'ExoPlayer' : 'MPV';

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

  Playback(this.settings, {this.exoAvailable}) {
    _all.add(this);
  }

  /// Açık oynatıcılar. Birçok IPTV hesabı aynı anda tek bağlantıya izin
  /// verir; yeni bir yayın açılırken diğerleri durdurulur.
  static final _all = <Playback>{};

  /// Son açma isteğinin numarası; eskiyen istekler yarıda bırakılır.
  int _openId = 0;

  // ---- Film ve dizi bölümü açılış denemeleri ----
  int _vodTries = 0;
  Timer? _vodRetry;

  bool get _isLive => item?.type == ContentType.live;

  /// Yayını durdurup sunucu bağlantısını bırakır. Açık yayın varsa true.
  Future<bool> suspend() async {
    if (_disposed || url.isEmpty) return false;
    _openId++;
    url = '';
    item = null;
    started = false;
    error = null;
    buffering = false;
    _stopSpeedCheck();
    _audioCheck?.cancel();
    _watchdog?.cancel();
    _errorDelay?.cancel();
    _vodRetry?.cancel();
    _notify();
    await _disposeExo();
    try {
      await _mpv?.stop();
    } catch (_) {}
    return true;
  }

  /// O an açık olan canlı yayın (sesli "sonraki kanal" komutu için).
  static Playback? get activeLive =>
      _all.where((p) => p._isLive && p.url.isNotEmpty).lastOrNull;

  /// Bütün oynatıcıları kısa süreliğine susturur; dönen işlev sesi geri açar.
  static VoidCallback muteAll() {
    final open = _all.where((p) => p.url.isNotEmpty).toList();
    void set(bool muted) {
      for (final p in open) {
        if (p._disposed) continue;
        p.exo?.setVolume(muted ? 0 : 1);
        p._mpv?.setVolume(muted ? 0 : 100);
      }
    }

    set(true);
    return () => set(false);
  }

  Future<bool> _suspendOthers() async {
    var any = false;
    for (final p in _all.toList()) {
      if (p != this && await p.suspend()) any = true;
    }
    return any;
  }

  /// ExoPlayer'da sesi çıkmadığı için MPV ile açılacak kanalların adresleri.
  /// Uygulama açılırken cihazdan yüklenir.
  static final mpvChannels = <String>{};

  /// Yeni bir kanal [mpvChannels] listesine eklenince çağrılır (kaydetmek için).
  static void Function(Set<String> urls)? onMpvChannelsChanged;

  static void _rememberMpv(String url) {
    if (url.isEmpty || !mpvChannels.add(url)) return;
    onMpvChannelsChanged?.call({...mpvChannels});
  }

  static void _forgetMpv(String url) {
    if (!mpvChannels.remove(url)) return;
    onMpvChannelsChanged?.call({...mpvChannels});
  }

  Timer? _audioCheck;

  // ---- Ağır çekim denetimi ----
  final _speed = SpeedMonitor();
  Timer? _speedCheck;

  /// MPV'de çözme yükü hafifletilsin mi? Ağır çekimde kalan yayınlar için
  /// açılır, yeni kanala geçince kapanır.
  bool _lightDecode = false;

  /// ExoPlayer'da ağır kaldığı için MPV'ye geçildi; MPV gerçek hızda
  /// oynatırsa kanal hatırlanır.
  bool _movedForSpeed = false;

  /// Testlerde ExoPlayer'ı kapatmak için; null ise platforma göre karar verilir.
  final bool? exoAvailable;
  bool _forceMpv = false;
  bool _forceExo = false;
  int _exoReconnects = 0;

  bool prefersExo(MediaItem? i) {
    if (_forceMpv) return false;
    final android = exoAvailable ??
        (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);
    if (!android) return false;
    if (_forceExo) return true;
    return switch (settings.playerEngine) {
      PlayerEngine.mpv => false,
      PlayerEngine.exo => true,
      // Canlı kanallar ExoPlayer ile; film ve diziler MPV ile (daha çok
      // biçim ve ileri/geri sarma denetimleri).
      PlayerEngine.auto =>
        i?.type == ContentType.live && !mpvChannels.contains(i?.url ?? url),
    };
  }

  void _listenMpv(Player player) {
    _subs.add(player.stream.error.listen((e) {
      if (!usingExo) _onError(e);
    }));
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

  void _onExoChange() {
    final c = exo;
    if (c == null || !usingExo) return;
    final v = c.value;
    if (v.hasError) {
      _onExoError(v.errorDescription ?? 'ExoPlayer hatası');
      return;
    }
    if (buffering != v.isBuffering) {
      buffering = v.isBuffering;
      _notify();
    }
    if (v.isInitialized && (v.size.width > 0 || v.position > Duration.zero)) {
      _markStarted();
    }
  }

  Future<void> _disposeExo() async {
    final c = exo;
    exo = null;
    if (c != null) {
      c.removeListener(_onExoChange);
      try {
        await c.dispose();
      } catch (_) {}
    }
  }

  void _onExoError(String e) {
    final failed = exo;
    _addLog('ExoPlayer: $e');
    // Hata veren denetleyiciyi bırak; aynı hata tekrar tekrar gelmesin.
    failed?.removeListener(_onExoChange);
    if (started && _exoReconnects < 3) {
      // Oynayan yayın koptu: aynı motorla yeniden bağlan.
      _exoReconnects++;
      _addLog('Yayın koptu, yeniden bağlanılıyor');
      _openUrl(url, keepStarted: true);
      return;
    }
    if (settings.playerEngine == PlayerEngine.auto &&
        (_isLive || _vodTries < 2)) {
      // ExoPlayer bu yayını açamadı: MPV ile dene.
      _forceMpv = true;
      _addLog('MPV ile deneniyor');
      _openUrl(url);
      return;
    }
    _onError(e, fatal: true);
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
        // Görüntü yetişemezse kareleri atla; yayın ağır çekime düşmesin,
        // ses ve görüntü gerçek hızda kalsın.
        'framedrop': 'decoder+vo',
        'video-sync': 'audio',
        'vd-lavc-threads': '0',
        'vd-lavc-fast': 'yes',
        'vd-lavc-skiploopfilter': 'nonref',
        'cache': 'yes',
        'demuxer-readahead-secs': '5',
        // Çok kanallı (AC3 5.1 vb.) sesi stereoya indir; bazı TV kutuları
        // çok kanallı sesi sessiz çalar.
        'audio-channels': 'stereo',
        // Ses aygıtı açılamazsa görüntü yine de oynasın, sonra yeniden denensin.
        'audio-fallback-to-null': 'yes',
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

  /// mpv'nin dosyayı hiç açamadığını bildiren hataları.
  static final _openFailed = RegExp(
      r'failed to open (?!.*(audio|codec|driver|vdpau))|failed to recognize|no video or audio',
      caseSensitive: false);

  static bool isOpenFailure(String e) => _openFailed.hasMatch(e);

  void _onError(String e, {bool fatal = false}) {
    // Durdurulan yayının geç gelen hatası.
    if (url.isEmpty) return;
    _addLog(e);
    // Yayın oynuyorsa mpv'nin ara hataları (bozuk bir parça, altyazı vb.)
    // ekrana yazılmaz.
    if (started) return;
    if (!_isLive) {
      _onVodError(e, fatal: fatal || isOpenFailure(e));
      return;
    }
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

  /// Film ya da bölüm açılamadı: önce kısa bir bekleyişle yeniden dene
  /// (sunucu önceki bağlantıyı henüz kapatmamış olabilir), sonra Android'de
  /// ExoPlayer'a geç. İkisi de olmazsa hatayı göster.
  void _onVodError(String e, {required bool fatal}) {
    // Ara hatalar dosyanın açılmasını engellemez; hiç başlamazsa
    // zaman aşımı uyarısı çıkar.
    if (!fatal || (_vodRetry?.isActive ?? false)) return;
    final useExo = _vodTries == 1 &&
        !usingExo &&
        canSwitchEngine &&
        settings.playerEngine == PlayerEngine.auto;
    if (_vodTries == 0 || useExo) {
      _vodTries++;
      _addLog(useExo ? 'ExoPlayer ile deneniyor' : 'Yeniden deneniyor');
      final id = _openId;
      _vodRetry = Timer(const Duration(milliseconds: 1500), () {
        if (_disposed || started || id != _openId) return;
        if (useExo) {
          _forceMpv = false;
          _forceExo = true;
        }
        _openUrl(url);
      });
      return;
    }
    _watchdog?.cancel();
    error = e;
    _notify();
  }

  /// Bir kanalı ya da filmi açar.
  Future<void> openItem(MediaItem i, {List<MediaItem>? list}) async {
    item = i;
    if (list != null) playlist = list;
    _triedAlternate = false;
    _forceMpv = false;
    _forceExo = false;
    _lightDecode = false;
    _movedForSpeed = false;
    _vodTries = 0;
    _exoReconnects = 0;
    log.clear();
    await _openUrl(i.url);
  }

  /// Adresi doğrudan açar (dizi bölümleri gibi).
  Future<void> openUrl(String u) async {
    _triedAlternate = false;
    _forceMpv = false;
    _forceExo = false;
    _lightDecode = false;
    _movedForSpeed = false;
    _vodTries = 0;
    _exoReconnects = 0;
    log.clear();
    await _openUrl(u);
  }

  Future<void> retry({bool otherFormat = false}) async {
    final alt = AppSettings.alternateLiveUrl(url);
    _triedAlternate = true;
    _vodTries = 0;
    await _openUrl(otherFormat && alt != null ? alt : url);
  }

  Future<void> _openUrl(String u, {bool keepStarted = false}) async {
    final id = ++_openId;
    _vodRetry?.cancel();
    url = u;
    if (!keepStarted) started = false;
    error = null;
    buffering = true;
    _stopSpeedCheck();
    _firstPos = Duration.zero;
    _watchdog?.cancel();
    _errorDelay?.cancel();
    _notify();

    final headers = <String, String>{...item?.headers ?? const {}};
    final ua = headers.remove('User-Agent') ?? settings.userAgent;
    _watchdog =
        Timer(Duration(seconds: settings.networkTimeoutSeconds + 10), () {
      if (!started && error == null) {
        error = 'Yayın ${settings.networkTimeoutSeconds} saniyede başlamadı.';
        _notify();
      }
    });
    if (await _suspendOthers()) {
      // Sunucunun önceki bağlantıyı kapatmasına kısa bir süre tanı.
      await Future<void>.delayed(const Duration(milliseconds: 700));
    }
    if (_disposed || id != _openId) return;
    if (prefersExo(item)) {
      await _openExo(u, headers, ua, id);
      return;
    }
    if (usingExo) {
      usingExo = false;
      await _disposeExo();
      _notify();
    }
    // Görüntü denetleyicisi yayından önce kurulmalı: donanım çözücüyü o
    // ayarlar. Yoksa yayın yazılımla çözülür ve ağır çekimde kalabilir.
    video;
    await _prepare();
    final native = player.platform;
    if (native is NativePlayer) {
      final props = <String, String>{
        'user-agent': ua,
        'vd-lavc-skiploopfilter': _lightDecode ? 'all' : 'nonref',
        'vd-lavc-skipframe': _lightDecode ? 'nonref' : 'default',
      };
      for (final e in props.entries) {
        try {
          await native.setProperty(e.key, e.value);
        } catch (_) {}
      }
    }
    if (_disposed || id != _openId) return;
    await player.open(Media(u, httpHeaders: headers));
    if (!_disposed && !usingExo && id == _openId) _startSpeedCheck();
  }

  /// Canlı yayının gerçek hızda ilerleyip ilerlemediğini izler.
  void _startSpeedCheck() {
    _stopSpeedCheck();
    if (item?.type != ContentType.live) return;
    final clock = Stopwatch()..start();
    _speedCheck = Timer.periodic(const Duration(seconds: 1), (t) async {
      final c = usingExo ? exo : null;
      Duration? position;
      try {
        position = usingExo ? await c?.position : _mpv?.state.position;
      } catch (_) {
        return;
      }
      // Beklerken kanal ya da motor değişmiş olabilir.
      if (_disposed || !t.isActive || position == null) return;
      final result = _speed.add(position, clock.elapsed,
          steady: started && playing && !_waitingForData);
      if (result == PlaybackSpeed.slow) {
        _onSlow();
      } else if (result == PlaybackSpeed.normal &&
          !usingExo &&
          _movedForSpeed) {
        _movedForSpeed = false;
        _rememberMpv(item?.url ?? url);
      }
    });
  }

  bool get _waitingForData => usingExo
      ? (exo?.value.isBuffering ?? true)
      : (_mpv?.state.buffering ?? true);

  void _stopSpeedCheck() {
    _speedCheck?.cancel();
    _speedCheck = null;
    _speed.reset();
  }

  /// Yayın ağır çekimde: önce diğer motoru, sonra hafif çözmeyi dene.
  /// Her adım kanal başına bir kez denenir; kullanıcının seçtiği motor
  /// değiştirilmez.
  void _onSlow() {
    _stopSpeedCheck();
    if (usingExo) {
      if (settings.playerEngine != PlayerEngine.auto || _forceExo) return;
      _addLog('Yayın ağır ilerliyor; MPV ile açılıyor');
      _movedForSpeed = true;
      switchEngine(remember: false);
      return;
    }
    _movedForSpeed = false;
    if (_lightDecode) return;
    _addLog('Yayın ağır ilerliyor; hafif çözme ile açılıyor');
    _lightDecode = true;
    _openUrl(url);
  }

  Future<void> _openExo(
      String u, Map<String, String> headers, String ua, int id) async {
    // MPV çalıyorsa durdur; aynı anda iki yayın çalmasın.
    if (_mpv != null) {
      try {
        await _mpv!.stop();
      } catch (_) {}
    }
    await _disposeExo();
    if (_disposed || id != _openId) return;
    final lower = u.toLowerCase();
    final c = VideoPlayerController.networkUrl(
      Uri.parse(u),
      httpHeaders: {...headers, 'User-Agent': ua},
      formatHint: lower.contains('.m3u8') ? VideoFormat.hls : null,
      // Görüntü cihazın donanım çözücüsüyle (MediaCodec) açılır.
      viewType: VideoViewType.textureView,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: false),
    );
    exo = c;
    usingExo = true;
    _notify();
    c.addListener(_onExoChange);
    try {
      await c.initialize();
      if (exo != c || _disposed) return;
      await c.play();
      _onExoChange();
      _scheduleAudioCheck(c);
      _startSpeedCheck();
    } catch (e) {
      if (exo == c && !_disposed) _onExoError('$e');
    }
  }

  /// ExoPlayer bazı ses biçimlerini (MP2, AC3 vb.) her cihazda çözemez;
  /// görüntü gelir ama ses çıkmaz. Ses parçası olduğu halde hiçbiri
  /// seçilemediyse kanal MPV ile yeniden açılır ve bu kanal için hatırlanır.
  void _scheduleAudioCheck(VideoPlayerController c) {
    _audioCheck?.cancel();
    var tries = 0;
    _audioCheck = Timer.periodic(const Duration(seconds: 2), (t) async {
      tries++;
      if (exo != c || _disposed || !usingExo) {
        t.cancel();
        return;
      }
      if (!started) {
        if (tries > 10) t.cancel();
        return;
      }
      try {
        final tracks = await c.getAudioTracks();
        if (exo != c) return t.cancel();
        if (tracks.isEmpty) {
          // Parça bilgisi henüz gelmemiş olabilir; birkaç kez bak.
          if (tries > 6) t.cancel();
          return;
        }
        t.cancel();
        if (!tracks.any((a) => a.isSelected)) {
          final codecs = tracks.map((a) => a.codec ?? '?').toSet().join(', ');
          _addLog('ExoPlayer bu sesi çalamıyor ($codecs); MPV ile açılıyor');
          await switchEngine(remember: true);
        }
      } catch (_) {
        t.cancel();
      }
    });
  }

  /// Bu kanalı diğer oynatıcı motoruyla yeniden açar (ses ya da görüntü
  /// sorunu olan kanallar için). [remember] ise seçim bu kanal için saklanır.
  Future<void> switchEngine({bool remember = true}) async {
    if (url.isEmpty) return;
    if (usingExo) {
      if (remember) _rememberMpv(item?.url ?? url);
      _forceMpv = true;
    } else {
      if (remember) _forgetMpv(item?.url ?? url);
      _forceMpv = false;
      _forceExo = true;
    }
    _exoReconnects = 0;
    await _openUrl(url);
  }

  /// Diğer motor bu cihazda kullanılabilir mi?
  bool get canSwitchEngine =>
      exoAvailable ??
      (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);

  /// Oynat/duraklat.
  Future<void> playOrPause() async {
    if (usingExo) {
      final c = exo;
      if (c == null) return;
      c.value.isPlaying ? await c.pause() : await c.play();
      _notify();
      return;
    }
    await player.playOrPause();
  }

  bool get playing => usingExo
      ? (exo?.value.isPlaying ?? false)
      : (_mpv?.state.playing ?? false);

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
    if (usingExo) {
      final c = exo;
      if (c == null) return;
      final pos = c.value.position + Duration(seconds: seconds);
      await c.seekTo(pos < Duration.zero ? Duration.zero : pos);
      return;
    }
    final pos = player.state.position + Duration(seconds: seconds);
    await player.seek(pos < Duration.zero ? Duration.zero : pos);
  }

  @override
  void dispose() {
    _disposed = true;
    _all.remove(this);
    _vodRetry?.cancel();
    _speedCheck?.cancel();
    _audioCheck?.cancel();
    _watchdog?.cancel();
    _errorDelay?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _mpv?.dispose();
    _disposeExo();
    super.dispose();
  }
}
