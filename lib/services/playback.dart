import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart' hide NativePlayer;
import 'package:media_kit/media_kit.dart' as mk show NativePlayer;
import 'package:media_kit_video/media_kit_video.dart';
import 'package:video_player/video_player.dart';

import '../models/models.dart';
import 'native_player.dart';
import 'screen_awake.dart';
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

  /// VLC ya da Android'in kendi oynatıcısı (yedek).
  NativePlayer? native;

  /// Yayını açan ya da açmaya çalışan oynatıcı.
  VideoEngine engine = VideoEngine.mpv;

  bool get usingExo => engine == VideoEngine.exo;
  bool get usingMpv =>
      engine == VideoEngine.mpv || engine == VideoEngine.mpvSoft;
  bool get usingNative => !usingExo && !usingMpv;

  /// Oynatıcının adı (bilgi için).
  String get engineName => engine.label;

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

  /// Yayın açılırken ve oynarken ekran koruyucu devreye girmez; durdurulan
  /// ya da hiç açılamayan yayında girebilir.
  bool get _needsScreen =>
      !_disposed &&
      url.isNotEmpty &&
      error == null &&
      (!started || buffering || playing);

  static void _updateScreen() =>
      ScreenAwake.want(_all.any((p) => p._needsScreen));

  /// Son açma isteğinin numarası; eskiyen istekler yarıda bırakılır.
  int _openId = 0;

  // ---- Film ve dizi bölümü açılış denemeleri ----
  int _vodTries = 0;
  Timer? _vodRetry;

  // ---- Oynatıcılar arasında geçiş ----
  /// Kanalın sağlayıcıdan gelen adresi (diğer biçim denense de değişmez).
  String _baseUrl = '';

  /// Bu yayını açamayan oynatıcılar.
  final _tried = <VideoEngine>{};

  /// Varsayılanın yerine kullanılacak oynatıcı.
  VideoEngine? _forced;

  /// Oynatıcıyı kullanıcı mı değiştirdi?
  bool _manual = false;

  /// Oynatıcı kendiliğinden değiştirildi mi? [_reason] nedenini söyler.
  bool _failedOver = false;
  String _reason = '';

  /// Bu kanalı ağır çekimde oynatan oynatıcılar.
  final _slowOn = <VideoEngine>{};

  /// Bu kanalı açan ama sesini çalamayan oynatıcılar.
  final _silentOn = <VideoEngine>{};

  /// Yayının sesi (bilgi için): biçim ve kanal sayısı.
  String? audioInfo;

  /// Yayını kullanıcı mı duraklattı?
  bool _paused = false;

  /// ExoPlayer bağlantı hatasından sonra bir kez yeniden denendi mi?
  bool _exoRetried = false;

  /// Yedek oynatıcı ağır kalınca ExoPlayer'a dönülebilir mi? Yalnızca
  /// ExoPlayer'ın hatası geçici olabilecekse.
  bool _exoWorthRevisit = false;

  /// Hiçbir oynatıcı daha iyi oynatamadı; artık değiştirilmez.
  bool _settled = false;
  Future<void>? _exoClosing;
  Timer? _rememberTimer;

  /// MPV yeni yayına geçerken eskisinden kalan hatalar dikkate alınmaz.
  bool _mpvOpening = false;
  String? _hwdec;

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
    _vodRetry?.cancel();
    _rememberTimer?.cancel();
    _notify();
    await _stopPlayers();
    return true;
  }

  Future<bool> _suspendOthers() async {
    var any = false;
    for (final p in _all.toList()) {
      if (p != this && await p.suspend()) any = true;
    }
    return any;
  }

  /// Varsayılandan başka bir oynatıcıyla açılan kanallar (adres -> oynatıcı).
  /// Uygulama açılırken cihazdan yüklenir.
  static final channelEngines = <String, VideoEngine>{};

  /// [channelEngines] değişince çağrılır (kaydetmek için).
  static void Function(Map<String, VideoEngine> engines)?
      onChannelEnginesChanged;

  void _remember(VideoEngine e) {
    final u = item?.url ?? _baseUrl;
    if (u.isEmpty) return;
    if (e == _plainDefault(item)) {
      _forget(u);
    } else if (channelEngines[u] != e) {
      channelEngines[u] = e;
      onChannelEnginesChanged?.call({...channelEngines});
    }
  }

  static void _forget(String u) {
    if (channelEngines.remove(u) != null) {
      onChannelEnginesChanged?.call({...channelEngines});
    }
  }

  Timer? _audioCheck;

  // ---- Ağır çekim denetimi ----
  final _speed = SpeedMonitor();
  Timer? _speedCheck;

  /// MPV'de çözme yükü hafifletilsin mi? Ağır çekimde kalan yayınlar için
  /// açılır, yeni kanala geçince kapanır.
  bool _lightDecode = false;

  /// Testlerde Android oynatıcılarını açıp kapatmak için; null ise platforma
  /// göre karar verilir.
  final bool? exoAvailable;
  int _reconnects = 0;

  bool get _android =>
      exoAvailable ??
      (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);

  /// Bu cihazdaki oynatıcılar, deneme sırasıyla.
  List<VideoEngine> get engines => _android
      ? const [
          VideoEngine.exo,
          VideoEngine.mpv,
          VideoEngine.vlc,
          VideoEngine.mpvSoft,
          VideoEngine.system,
        ]
      : const [VideoEngine.mpv, VideoEngine.mpvSoft];

  /// Henüz denenmemiş ilk oynatıcı.
  static VideoEngine? firstUntried(
          List<VideoEngine> engines, Set<VideoEngine> tried) =>
      engines.where((e) => !tried.contains(e)).firstOrNull;

  /// Kanal ağır çekimde oynarken geçilecek oynatıcı; daha iyisi kalmadıysa
  /// null. Yazılımla çözme daha da ağır olacağı için denenmez.
  static VideoEngine? nextAfterSlow(
      List<VideoEngine> engines, Set<VideoEngine> tried,
      {bool revisitExo = false}) {
    if (revisitExo && engines.contains(VideoEngine.exo)) {
      return VideoEngine.exo;
    }
    return firstUntried(engines, {...tried, VideoEngine.mpvSoft});
  }

  /// Ayarlara göre ilk denenecek oynatıcı. Otomatik: canlı kanallar ExoPlayer
  /// ile; film ve diziler MPV ile (daha çok biçim, ileri/geri sarma).
  VideoEngine _plainDefault(MediaItem? i) {
    if (!_android) return VideoEngine.mpv;
    return switch (settings.playerEngine) {
      PlayerEngine.exo => VideoEngine.exo,
      PlayerEngine.mpv => VideoEngine.mpv,
      PlayerEngine.vlc => VideoEngine.vlc,
      PlayerEngine.auto =>
        i?.type == ContentType.live ? VideoEngine.exo : VideoEngine.mpv,
    };
  }

  /// İçeriğin açılacağı oynatıcı.
  VideoEngine engineFor(MediaItem? i) {
    if (_forced != null) return _forced!;
    if (settings.playerEngine == PlayerEngine.auto) {
      final known = channelEngines[i?.url ?? _baseUrl];
      if (known != null && engines.contains(known)) return known;
    }
    return _plainDefault(i);
  }

  /// Yükleniyor işaretinin altında gösterilen bilgi.
  String? get attemptText {
    if (!_failedOver || started || error != null) return null;
    final count = _slowOn.isEmpty && _tried.length < engines.length
        ? ' (${_tried.length + 1}/${engines.length})'
        : '';
    return '$_reason, ${engine.label} ile deneniyor$count';
  }

  void _listenMpv(Player player) {
    _subs.add(player.stream.error.listen((e) {
      _onMpvError(e);
    }));
    _subs.add(player.stream.log.listen((l) {
      if (l.level == 'error' || l.level == 'fatal') {
        _addLog('${l.prefix}: ${l.text.trim()}');
      }
    }));
    _subs.add(player.stream.buffering.listen((b) {
      if (!usingMpv) return;
      buffering = b;
      _notify();
    }));
    _subs.add(player.stream.playing.listen((_) => _updateScreen()));
    // Görüntü boyutu, ses ya da ilerleyen zaman: yayın oynuyor demektir.
    _subs.add(player.stream.width.listen((w) {
      if (w != null && w > 0) _mpvStarted();
    }));
    _subs.add(player.stream.audioParams.listen((p) {
      if ((p.sampleRate ?? 0) > 0) _mpvStarted();
    }));
    _subs.add(player.stream.position.listen((p) {
      if (p == Duration.zero) return;
      if (_firstPos == Duration.zero) {
        _firstPos = p;
      } else if (p != _firstPos) {
        _mpvStarted();
      }
    }));
  }

  /// Bırakılan yayından geç gelen bilgi yeni yayını başlamış göstermesin.
  void _mpvStarted() {
    if (usingMpv && !_mpvOpening) _markStarted();
  }

  void _onExoChange() {
    final c = exo;
    if (c == null || !usingExo) return;
    final v = c.value;
    _updateScreen();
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
      _exoClosing = () async {
        try {
          await c.dispose();
        } catch (_) {}
      }();
    }
    await _exoClosing;
  }

  /// Cihazın yayını çözemediğini bildiren ExoPlayer hataları. Bunlar yeniden
  /// denemekle geçmez; diğerleri (bağlantı, sunucu) geçici olabilir.
  static final _decoderError = RegExp(
      r'mediacodec|decoder|renderer|format_unsupported|unrecognizedinput',
      caseSensitive: false);

  static bool isDecoderError(String e) => _decoderError.hasMatch(e);

  void _onExoError(String e) {
    // Hata veren denetleyiciyi hemen bırak: aynı hata hem dinleyiciden hem
    // açılıştan gelir, iki kez sayılırsa sıradaki oynatıcı atlanır.
    _disposeExo();
    _exoWorthRevisit = !isDecoderError(e);
    if (!started && !_exoRetried && _exoWorthRevisit && url.isNotEmpty) {
      // Kanal değiştirirken sunucu önceki bağlantıyı henüz kapatmamış
      // olabilir. Başka oynatıcıya geçmeden önce bir kez daha dene.
      _exoRetried = true;
      _addLog('ExoPlayer: $e');
      _addLog('Yeniden deneniyor');
      final id = _openId;
      _vodRetry?.cancel();
      _vodRetry = Timer(const Duration(milliseconds: 1500), () {
        if (!_disposed && !started && id == _openId) _openUrl(url);
      });
      return;
    }
    _onEngineError('ExoPlayer: $e');
  }

  /// ExoPlayer, VLC ya da sistem oynatıcısı hata verdi.
  void _onEngineError(String e) {
    if (url.isEmpty) return;
    _addLog(e);
    if (started && _reconnects < 3) {
      // Oynayan yayın koptu: aynı oynatıcıyla yeniden bağlan.
      _reconnects++;
      _addLog('Yayın koptu, yeniden bağlanılıyor');
      _openUrl(url, keepStarted: true);
      return;
    }
    _advance(e);
  }

  void _onNativeEvent(NativePlayer from, String type, String? message) {
    if (from != native || _disposed || !usingNative) return;
    switch (type) {
      case 'started':
        if (started && !buffering) return;
        buffering = false;
        _markStarted();
      case 'error':
        _onEngineError(message ?? '${engine.label} hatası');
        return;
      case 'ended':
        // Canlı yayın bitmez; bağlantı kopmuştur.
        if (_isLive) {
          _onEngineError('${engine.label}: yayın kesildi');
          return;
        }
      default:
        buffering = from.buffering;
    }
    _notify();
  }

  Future<void> _disposeNative() async {
    final n = native;
    native = null;
    await n?.dispose();
  }

  Future<void> _stopPlayers() async {
    await _disposeExo();
    await _disposeNative();
    try {
      await _mpv?.stop();
    } catch (_) {}
  }

  /// Bu oynatıcı yayını açamadı: sıradakine geç. Hepsi denendiyse hatayı
  /// göster.
  void _advance(String e) {
    if (_disposed || url.isEmpty) return;
    _tried.add(engine);
    final u = item?.url ?? _baseUrl;
    if (channelEngines[u] == engine) _forget(u);
    final next = _settled
        ? null
        : _slowOn.isEmpty
            ? firstUntried(engines, _tried)
            : nextAfterSlow(engines, _tried);
    if (next == null) {
      if (_slowOn.isNotEmpty && !_settled) {
        // Kalanlar hiç açamadı; ağır da olsa açabilene geri dön.
        _settle();
        return;
      }
      if (_silentOn.isNotEmpty && !_settled) {
        // Hiçbiri sesli açamadı; sessiz de olsa açabilene geri dön.
        _settled = true;
        _switchTo(_silentOn.first, 'Ses çalınamadı');
        return;
      }
      _watchdog?.cancel();
      _addLog('${_tried.length} oynatıcı denendi');
      error = e;
      buffering = false;
      _notify();
      return;
    }
    _switchTo(next, 'Açılmadı');
  }

  void _switchTo(VideoEngine next, String reason) {
    _addLog('$reason; ${next.label} ile deneniyor');
    _failedOver = true;
    _reason = reason;
    _forced = next;
    _openUrl(_baseUrl);
  }

  /// Denenecek daha iyi oynatıcı yok: yayını MPV'nin hafif çözmesiyle ya da
  /// açabilen tek oynatıcıyla sürdür.
  void _settle() {
    _settled = true;
    final mpv = _slowOn.contains(VideoEngine.mpv);
    final last = mpv ? VideoEngine.mpv : _slowOn.first;
    if (last == engine && !engine.isMpv) return;
    _lightDecode = last.isMpv;
    _switchTo(last, 'Yayın ağır oynuyor');
  }

  Future<void> _prepare() async {
    if (_ready) return;
    _ready = true;
    final mpv = player.platform;
    if (mpv is mk.NativePlayer) {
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
      if (_android) {
        // TV kutularının grafik işlemcisi zayıftır; görüntüyü en hafif
        // yöntemle çiz.
        props.addAll(const {
          // OpenSL ES sesi açamazsa AudioTrack denensin.
          'ao': 'opensles,audiotrack',
          'scale': 'bilinear',
          'cscale': 'bilinear',
          'dscale': 'bilinear',
          'dither-depth': 'no',
          'correct-downscaling': 'no',
          'linear-downscaling': 'no',
          'sigmoid-upscaling': 'no',
          'hdr-compute-peak': 'no',
        });
      }
      for (final e in props.entries) {
        try {
          await mpv.setProperty(e.key, e.value);
        } catch (_) {}
      }
    }
  }

  void _notify() {
    _updateScreen();
    if (!_disposed) notifyListeners();
  }

  void _addLog(String line) {
    if (line.isEmpty) return;
    log.add(line);
    if (log.length > 30) log.removeAt(0);
  }

  void _markStarted() {
    _watchdog?.cancel();
    if (started && error == null) return;
    started = true;
    error = null;
    _notify();
    if (_mayRemember && usingNative) {
      // Bir süre sorunsuz oynarsa kanal bir dahaki sefere doğrudan bu
      // oynatıcıyla açılır. ExoPlayer ve MPV'de gerçek hızda oynadığı
      // ölçülünce hatırlanır.
      final id = _openId;
      _rememberTimer?.cancel();
      _rememberTimer = Timer(const Duration(seconds: 10), () {
        if (!_disposed && started && id == _openId) _remember(engine);
      });
    }
  }

  /// Kendiliğinden geçilen oynatıcı bu kanal için saklanabilir mi?
  bool get _mayRemember =>
      _failedOver &&
      !_settled &&
      _isLive &&
      settings.playerEngine == PlayerEngine.auto;

  /// mpv'nin dosyayı hiç açamadığını bildiren hataları.
  static final _openFailed = RegExp(
      r'failed to open (?!.*(audio|codec|driver|vdpau))|failed to recognize|no video or audio',
      caseSensitive: false);

  static bool isOpenFailure(String e) => _openFailed.hasMatch(e);

  void _onMpvError(String e) {
    // Durdurulan ya da bırakılan yayının geç gelen hatası.
    if (url.isEmpty || !usingMpv || _mpvOpening) return;
    _addLog(e);
    // Yayın oynuyorsa mpv'nin ara hataları (bozuk bir parça, altyazı vb.)
    // ekrana yazılmaz. Açılışı engellemeyen hatalarda da beklenir; yayın
    // hiç başlamazsa zaman aşımı devreye girer.
    if (started || !isOpenFailure(e)) return;
    if (_vodRetry?.isActive ?? false) return;
    if (_isLive) {
      final alt = AppSettings.alternateLiveUrl(url);
      if (settings.autoRetryOtherFormat && !_triedAlternate && alt != null) {
        _triedAlternate = true;
        _addLog('Diğer biçim deneniyor: ${alt.split('.').last}');
        _openUrl(alt);
        return;
      }
    } else if (_vodTries == 0) {
      // Sunucu önceki bağlantıyı henüz kapatmamış olabilir; bir kez daha dene.
      _vodTries++;
      _addLog('Yeniden deneniyor');
      final id = _openId;
      _vodRetry = Timer(const Duration(milliseconds: 1500), () {
        if (!_disposed && !started && id == _openId) _openUrl(url);
      });
      return;
    }
    _advance(e);
  }

  void _resetAttempts() {
    _triedAlternate = false;
    _tried.clear();
    _forced = null;
    _manual = false;
    _failedOver = false;
    _lightDecode = false;
    _reason = '';
    _slowOn.clear();
    _silentOn.clear();
    _exoRetried = false;
    _exoWorthRevisit = false;
    _settled = false;
    _vodTries = 0;
    _reconnects = 0;
  }

  /// Bir kanalı ya da filmi açar.
  Future<void> openItem(MediaItem i, {List<MediaItem>? list}) async {
    item = i;
    if (list != null) playlist = list;
    _resetAttempts();
    log.clear();
    _baseUrl = i.url;
    await _openUrl(i.url);
  }

  /// Adresi doğrudan açar (dizi bölümleri gibi).
  Future<void> openUrl(String u) async {
    _resetAttempts();
    log.clear();
    _baseUrl = u;
    await _openUrl(u);
  }

  Future<void> retry({bool otherFormat = false}) async {
    final alt = AppSettings.alternateLiveUrl(url);
    _resetAttempts();
    _triedAlternate = otherFormat;
    await _openUrl(otherFormat && alt != null ? alt : _baseUrl);
  }

  Future<void> _openUrl(String u, {bool keepStarted = false}) async {
    final id = ++_openId;
    final before = engine;
    final target = engineFor(item);
    _mpvOpening = true;
    engine = target;
    _vodRetry?.cancel();
    _rememberTimer?.cancel();
    _audioCheck?.cancel();
    url = u;
    if (!keepStarted) started = false;
    error = null;
    buffering = true;
    audioInfo = null;
    _paused = false;
    _stopSpeedCheck();
    _firstPos = Duration.zero;
    _watchdog?.cancel();
    _notify();

    final headers = <String, String>{...item?.headers ?? const {}};
    final ua = headers.remove('User-Agent') ?? settings.userAgent;
    // Denenecek başka oynatıcı varsa kanalda uzun süre beklenmez.
    final hasNext = firstUntried(engines, {..._tried, target}) != null;
    final timeout = settings.networkTimeoutSeconds;
    final limit = _isLive && hasNext
        ? (timeout ~/ 2 < 12 ? 12 : timeout ~/ 2)
        : timeout + 10;
    _watchdog = Timer(Duration(seconds: limit), () {
      if (_disposed || started || error != null || id != _openId) return;
      if (target == VideoEngine.exo) _exoWorthRevisit = true;
      _advance('${target.label}: yayın $limit saniyede başlamadı.');
    });

    final others = await _suspendOthers();
    await _disposeExo();
    await _disposeNative();
    final switching = before != target && (_failedOver || _manual);
    if (!target.isMpv && _mpv != null) {
      try {
        await _mpv!.stop();
      } catch (_) {}
    }
    if (others || switching) {
      // Sunucunun önceki bağlantıyı kapatmasına kısa bir süre tanı.
      await Future<void>.delayed(const Duration(milliseconds: 700));
    }
    if (_disposed || id != _openId) return;
    switch (target) {
      case VideoEngine.exo:
        await _openExo(u, headers, ua, id);
      case VideoEngine.vlc || VideoEngine.system:
        await _openNative(target, u, headers, ua, id);
      case VideoEngine.mpv || VideoEngine.mpvSoft:
        await _openMpv(target, u, headers, ua, id);
    }
  }

  Future<void> _openMpv(VideoEngine target, String u,
      Map<String, String> headers, String ua, int id) async {
    // Görüntü denetleyicisi yayından önce kurulmalı: donanım çözücüyü o
    // ayarlar. Yoksa yayın yazılımla çözülür ve ağır çekimde kalabilir.
    video;
    await _prepare();
    final mpv = player.platform;
    if (mpv is mk.NativePlayer) {
      try {
        _hwdec ??= await mpv.getProperty('hwdec');
      } catch (_) {}
      final props = <String, String>{
        'user-agent': ua,
        // Yazılımla çözme: donanım çözücünün açamadığı yayınlar için.
        if (target == VideoEngine.mpvSoft)
          'hwdec': 'no'
        else if (_hwdec?.isNotEmpty ?? false)
          'hwdec': _hwdec!,
        'vd-lavc-skiploopfilter': _lightDecode ? 'all' : 'nonref',
        'vd-lavc-skipframe': _lightDecode ? 'nonref' : 'default',
      };
      for (final e in props.entries) {
        try {
          await mpv.setProperty(e.key, e.value);
        } catch (_) {}
      }
    }
    if (_disposed || id != _openId) return;
    await player.open(Media(u, httpHeaders: headers));
    if (_disposed || id != _openId) return;
    _mpvOpening = false;
    _startSpeedCheck();
  }

  Future<void> _openNative(VideoEngine target, String u,
      Map<String, String> headers, String ua, int id) async {
    late final NativePlayer n;
    n = NativePlayer((type, message) => _onNativeEvent(n, type, message));
    native = n;
    try {
      await n.open(target.name, u,
          headers: {...headers, 'User-Agent': ua},
          timeout: settings.networkTimeoutSeconds);
      if (native == n && !_disposed) _notify();
    } catch (e) {
      if (native == n && !_disposed) _onEngineError('${target.label}: $e');
    }
  }

  /// Canlı yayının gerçek hızda ilerleyip ilerlemediğini izler.
  void _startSpeedCheck() {
    _stopSpeedCheck();
    if (item?.type != ContentType.live) return;
    final clock = Stopwatch()..start();
    // Açılış: yayın gerçekten ilerlemeye başladı mı, sesi çıkıyor mu?
    Duration? first;
    var moved = false;
    var still = 0;
    var played = 0;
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
      if (started && !moved && !_paused) {
        final from = first ??= position;
        if ((position - from).abs() >= const Duration(milliseconds: 500)) {
          moved = true;
        } else if (isStuckAtStart(++still, buffering: _waitingForData)) {
          _onStuck();
          return;
        }
      }
      if (moved && usingMpv && ++played == 6) {
        final silent = await _mpvSilent();
        if (_disposed || !t.isActive) return;
        if (silent && _onSilent('MPV sesi çalamadı')) return;
      }
      final result = _speed.add(position, clock.elapsed,
          steady: started && playing && !_waitingForData);
      if (result == PlaybackSpeed.slow) {
        _onSlow();
      } else if (result == PlaybackSpeed.normal &&
          _mayRemember) {
        _remember(engine);
      }
    });
  }

  /// İlk kare geldiği halde yayın bu kadar saniyedir hiç ilerlemediyse
  /// oynatıcı açılışta takılmıştır (ör. ses çıkışı açılamadığında).
  static bool isStuckAtStart(int seconds, {required bool buffering}) =>
      seconds >= (buffering ? 15 : 8);

  void _onStuck() {
    _stopSpeedCheck();
    if (usingExo) _exoWorthRevisit = false;
    _advance('${engine.label}: yayın açıldı ama ilerlemedi.');
  }

  /// MPV'de ses parçası olduğu halde ses çözülemiyor ya da ses aygıtı
  /// açılamıyor mu?
  Future<bool> _mpvSilent() async {
    final pl = _mpv;
    final mpv = pl?.platform;
    if (pl == null || mpv is! mk.NativePlayer) return false;
    final hasAudio =
        pl.state.tracks.audio.any((a) => a.id != 'auto' && a.id != 'no');
    final params = pl.state.audioParams;
    final rate = params.sampleRate ?? 0;
    if (rate > 0) {
      _setAudioInfo(params.format, params.channelCount);
    }
    try {
      final output = await mpv.getProperty('current-ao');
      return hasAudio && (rate == 0 || output == 'null');
    } catch (_) {
      return false;
    }
  }

  /// Görüntü var ama ses yok: sesi çalabilecek oynatıcıya geç. Başka
  /// oynatıcı kalmadıysa yayın olduğu gibi sürer ve false döner.
  bool _onSilent(String why) {
    if (_settled) return false;
    final tried = {..._tried, engine};
    final next = nextAfterSlow(engines, tried);
    if (next == null) return false;
    _stopSpeedCheck();
    _audioCheck?.cancel();
    _addLog(why);
    _tried.add(engine);
    _silentOn.add(engine);
    if (usingExo) _exoWorthRevisit = false;
    final u = item?.url ?? _baseUrl;
    if (channelEngines[u] == engine) _forget(u);
    _switchTo(next, 'Ses çalınamadı');
    return true;
  }

  void _setAudioInfo(String? codec, int? channels) {
    final text = [
      if (codec != null && codec.isNotEmpty) codec,
      if (channels != null) '$channels kanal',
    ].join(', ');
    if (text.isEmpty || text == audioInfo) return;
    audioInfo = text;
    _notify();
  }

  bool get _waitingForData => usingExo
      ? (exo?.value.isBuffering ?? true)
      : (_mpv?.state.buffering ?? true);

  void _stopSpeedCheck() {
    _speedCheck?.cancel();
    _speedCheck = null;
    _speed.reset();
  }

  /// Yayın ağır çekimde oynuyor: daha hızlı oynatabilecek oynatıcıya geç.
  /// Kullanıcının kendi seçtiği oynatıcı değiştirilmez.
  void _onSlow() {
    _stopSpeedCheck();
    if (_settled) return;
    _slowOn.add(engine);
    if (_manual ||
        (settings.playerEngine != PlayerEngine.auto && !_failedOver)) {
      if (usingMpv) _settle();
      return;
    }
    _tried.add(engine);
    // Ağır oynatan oynatıcı bu kanal için saklanmış olabilir.
    final u = item?.url ?? _baseUrl;
    if (channelEngines[u] == engine) _forget(u);
    final revisit = _exoWorthRevisit && !_slowOn.contains(VideoEngine.exo);
    _exoWorthRevisit = false;
    final next = nextAfterSlow(engines, _tried, revisitExo: revisit);
    if (next == null) {
      _settle();
      return;
    }
    _switchTo(next, 'Yayın ağır oynuyor');
  }

  Future<void> _openExo(
      String u, Map<String, String> headers, String ua, int id) async {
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

  /// ExoPlayer'ın sesiyle ilgili sorun; sorun yoksa null.
  ///
  /// - Yayında ses parçası bulunamadı (bazı TS yayınlarında tanınmaz).
  /// - Parça var ama cihaz çözemiyor (MP2, AC3 vb.).
  /// - Çok kanallı ses (5.1): ExoPlayer bunu çözmeden televizyona yollar ve
  ///   televizyon desteklemiyorsa hata vermeden sessiz kalır. MPV ve VLC
  ///   stereoya indirir. Kullanıcının seçtiği oynatıcıda buna karışılmaz.
  static String? exoAudioProblem(
      {required int tracks,
      required bool selected,
      int? channels,
      bool chosen = false}) {
    if (tracks == 0) return 'ses parçası bulunamadı';
    if (!selected) return 'cihaz bu sesi çözemiyor';
    if ((channels ?? 0) > 2 && !chosen) return 'çok kanallı ses';
    return null;
  }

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
        if (exo != c || _disposed) return t.cancel();
        // Parça bilgisi henüz gelmemiş olabilir; birkaç kez bak.
        if (tracks.isEmpty && tries < 4) return;
        t.cancel();
        final active = tracks.where((a) => a.isSelected).firstOrNull;
        final codecs = tracks.map((a) => a.codec ?? '?').toSet().join(', ');
        if (active != null) _setAudioInfo(active.codec, active.channelCount);
        final problem = exoAudioProblem(
            tracks: tracks.length,
            selected: active != null,
            channels: active?.channelCount,
            chosen: _manual || settings.playerEngine != PlayerEngine.auto);
        if (problem != null) _onSilent('ExoPlayer: $problem ($codecs)');
      } catch (_) {
        t.cancel();
      }
    });
  }

  /// Elle geçişte sıradaki oynatıcı.
  VideoEngine get nextEngine =>
      engines[(engines.indexOf(engine) + 1) % engines.length];

  /// Bu kanalı sıradaki oynatıcıyla yeniden açar (ses ya da görüntü sorunu
  /// olan kanallar için) ve seçimi bu kanal için saklar.
  Future<void> switchEngine() async {
    if (url.isEmpty) return;
    final next = nextEngine;
    _resetAttempts();
    _manual = true;
    _forced = next;
    _remember(next);
    await _openUrl(_baseUrl);
  }

  bool get canSwitchEngine => engines.length > 1;

  /// Oynat/duraklat.
  Future<void> playOrPause() async {
    if (usingExo) {
      final c = exo;
      if (c == null) return;
      _paused = c.value.isPlaying;
      c.value.isPlaying ? await c.pause() : await c.play();
      _notify();
      return;
    }
    if (usingNative) {
      final n = native;
      if (n == null) return;
      n.playing ? await n.pause() : await n.play();
      return;
    }
    _paused = _mpv?.state.playing ?? false;
    await player.playOrPause();
  }

  bool get playing => usingExo
      ? (exo?.value.isPlaying ?? false)
      : usingNative
          ? (native?.playing ?? false)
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
    if (usingNative) {
      await native?.seekBy(seconds);
      return;
    }
    final pos = player.state.position + Duration(seconds: seconds);
    await player.seek(pos < Duration.zero ? Duration.zero : pos);
  }

  @override
  void dispose() {
    _disposed = true;
    _all.remove(this);
    _updateScreen();
    _vodRetry?.cancel();
    _rememberTimer?.cancel();
    _speedCheck?.cancel();
    _audioCheck?.cancel();
    _watchdog?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _mpv?.dispose();
    _disposeExo();
    _disposeNative();
    super.dispose();
  }
}
