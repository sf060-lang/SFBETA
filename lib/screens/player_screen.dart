import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../models/models.dart';
import '../state/iptv_controller.dart';
import '../theme.dart';

/// HLS (m3u8), MPEG-TS, MP4, MKV yayınlarını oynatan ekran.
/// Canlı kanallarda önceki/sonraki kanala geçiş ve yayın akışı gösterilir.
class PlayerScreen extends StatefulWidget {
  final String title;
  final String url;
  final MediaItem? item;
  final List<MediaItem> playlist;

  const PlayerScreen({
    super.key,
    required this.title,
    required this.url,
    this.item,
    this.playlist = const [],
  });

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late final Player _player = Player(
    configuration: const PlayerConfiguration(
      bufferSize: 64 * 1024 * 1024,
      logLevel: MPVLogLevel.warn,
      // IPTV yayınlarında kullanılan tüm ağ protokolleri.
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
  late final VideoController _video = VideoController(_player);

  final _subs = <StreamSubscription>[];
  late MediaItem? _item = widget.item;
  late String _title = widget.title;
  late String _url = widget.url;
  Future<List<EpgProgram>>? _epg;

  String? _error;
  final _log = <String>[];
  bool _buffering = true;
  bool _hasVideo = false;
  bool _triedAlternate = false;
  Timer? _watchdog;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _setup();
    }
  }

  late AppSettings _settings;

  Future<void> _setup() async {
    final s = _settings = IptvScope.of(context).settings;
    _subs.add(_player.stream.error.listen(_onError));
    _subs.add(_player.stream.log.listen((l) {
      if (l.level == 'error' || l.level == 'warn' || l.level == 'fatal') {
        _addLog('${l.prefix}: ${l.text.trim()}');
      }
    }));
    _subs.add(_player.stream.buffering.listen((b) {
      if (mounted) setState(() => _buffering = b);
    }));
    _subs.add(_player.stream.width.listen((w) {
      if (w != null && w > 0) {
        _watchdog?.cancel();
        if (mounted) setState(() => _hasVideo = true);
      }
    }));

    final native = _player.platform;
    if (native is NativePlayer) {
      final props = <String, String>{
        'user-agent': s.userAgent,
        'network-timeout': '${s.networkTimeoutSeconds}',
        // Kopan yayınlara yeniden bağlan.
        'stream-lavf-o':
            'reconnect=1,reconnect_streamed=1,reconnect_on_network_error=1,reconnect_delay_max=5',
        // Canlı yayında diske önbellek gerekmez.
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
    _loadEpg();
    await _open(_url);
  }

  void _addLog(String line) {
    if (line.isEmpty) return;
    _log.add(line);
    if (_log.length > 30) _log.removeAt(0);
  }

  void _onError(String e) {
    _addLog(e);
    final s = _settings;
    final alt = AppSettings.alternateLiveUrl(_url);
    if (!_hasVideo &&
        s.autoRetryOtherFormat &&
        !_triedAlternate &&
        alt != null) {
      _triedAlternate = true;
      _addLog('Diğer biçim deneniyor: ${alt.split('.').last}');
      _open(alt);
      return;
    }
    if (mounted) setState(() => _error = e);
  }

  Future<void> _open(String url) async {
    final s = _settings;
    _url = url;
    _watchdog?.cancel();
    setState(() {
      _error = null;
      _buffering = true;
      _hasVideo = false;
    });
    final headers = <String, String>{
      ..._item?.headers ?? const {},
    };
    final ua = headers.remove('User-Agent');
    final native = _player.platform;
    if (native is NativePlayer) {
      try {
        await native.setProperty('user-agent', ua ?? s.userAgent);
      } catch (_) {}
    }
    // Belirli süre içinde görüntü gelmezse kullanıcıya bildir.
    _watchdog = Timer(Duration(seconds: s.networkTimeoutSeconds + 5), () {
      if (!_hasVideo && mounted && _error == null) {
        _onError('Yayın ${s.networkTimeoutSeconds} saniyede başlamadı.');
      }
    });
    await _player.open(Media(url, httpHeaders: headers));
  }

  void _loadEpg() {
    final i = _item;
    if (i != null && i.type == ContentType.live) {
      _epg = IptvScope.of(context).programsFor(i);
    }
  }

  void _zap(int delta) {
    final list = widget.playlist;
    final cur = _item;
    if (list.isEmpty || cur == null) return;
    final idx = list.indexWhere((e) => e.url == cur.url);
    final next = list[(idx + delta + list.length) % list.length];
    setState(() {
      _item = next;
      _title = next.name;
      _triedAlternate = false;
      _log.clear();
      _loadEpg();
    });
    _showOsd(next.name);
    _open(next.url);
  }

  // ---- Kumanda (D-pad) ve tam ekran ----
  final _videoFocus = FocusNode(debugLabel: 'video');
  bool _videoFocused = false;
  bool _full = false;
  String? _osd;
  Timer? _osdTimer;

  void _showOsd(String text) {
    _osdTimer?.cancel();
    setState(() => _osd = text);
    _osdTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _osd = null);
    });
  }

  void _toggleFull() {
    setState(() => _full = !_full);
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _videoFocus.requestFocus());
  }

  Future<void> _seek(int seconds) async {
    final pos = _player.state.position + Duration(seconds: seconds);
    await _player.seek(pos < Duration.zero ? Duration.zero : pos);
    _showOsd(seconds > 0 ? '+$seconds sn' : '$seconds sn');
  }

  KeyEventResult _onVideoKey(FocusNode node, KeyEvent e) {
    // Hata ekranındaki düğmeler gibi içteki öğeler odaktaysa karışma.
    if (!node.hasPrimaryFocus || e is KeyUpEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    final isLive = _item?.type == ContentType.live;
    final canZap = isLive && widget.playlist.length > 1;
    if (e is KeyRepeatEvent &&
        !(k == LogicalKeyboardKey.arrowLeft ||
            k == LogicalKeyboardKey.arrowRight)) {
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.select ||
        k == LogicalKeyboardKey.enter ||
        k == LogicalKeyboardKey.numpadEnter ||
        k == LogicalKeyboardKey.space ||
        k == LogicalKeyboardKey.mediaPlayPause) {
      _player.playOrPause();
      _showOsd(_player.state.playing ? 'Duraklatıldı' : 'Oynatılıyor');
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.channelUp ||
        k == LogicalKeyboardKey.pageUp ||
        (canZap && k == LogicalKeyboardKey.arrowDown)) {
      if (canZap) _zap(1);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.channelDown ||
        k == LogicalKeyboardKey.pageDown ||
        (canZap && k == LogicalKeyboardKey.arrowUp)) {
      if (canZap) _zap(-1);
      return KeyEventResult.handled;
    }
    if (!isLive &&
        (k == LogicalKeyboardKey.arrowRight ||
            k == LogicalKeyboardKey.mediaFastForward)) {
      _seek(10);
      return KeyEventResult.handled;
    }
    if (!isLive &&
        (k == LogicalKeyboardKey.arrowLeft ||
            k == LogicalKeyboardKey.mediaRewind)) {
      _seek(-10);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.contextMenu ||
        k == LogicalKeyboardKey.keyF ||
        k == LogicalKeyboardKey.info) {
      _toggleFull();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _osdTimer?.cancel();
    _videoFocus.dispose();
    _watchdog?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    final isLive = _item?.type == ContentType.live;
    final wide = MediaQuery.of(context).size.width > 900;
    final alt = AppSettings.alternateLiveUrl(_url);

    final videoStack = AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        children: [
          Positioned.fill(child: Video(controller: _video)),
          if (_buffering && _error == null && !_hasVideo)
            const Center(child: CircularProgressIndicator()),
          if (_error != null)
            Positioned.fill(
              child: Container(
                color: Colors.black87,
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const Icon(Icons.error_outline, size: 40),
                      const SizedBox(height: 8),
                      const Text('Yayın açılamadı',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          FilledButton.icon(
                            onPressed: () {
                              _triedAlternate = false;
                              _open(_url);
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Tekrar dene'),
                          ),
                          if (alt != null)
                            OutlinedButton(
                              onPressed: () {
                                _triedAlternate = true;
                                _open(alt);
                              },
                              child: Text(
                                  '${alt.contains('.m3u8') ? 'HLS (m3u8)' : 'TS'} ile dene'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ayrıntı:\n${[
                          ..._log,
                          if (!_log.contains(_error)) _error!
                        ].join('\n')}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    final video = Focus(
      focusNode: _videoFocus,
      autofocus: true,
      onFocusChange: (f) => setState(() => _videoFocused = f),
      onKeyEvent: _onVideoKey,
      child: GestureDetector(
        onDoubleTap: _toggleFull,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
                color: _videoFocused && !_full
                    ? SfColors.pink
                    : Colors.transparent,
                width: 3),
          ),
          child: Stack(
            children: [
              videoStack,
              if (_osd != null)
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(_osd!,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    final info = ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (isLive && widget.playlist.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton.icon(
                  onPressed: () => _zap(-1),
                  icon: const Icon(Icons.skip_previous),
                  label: const Text('Önceki')),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                  onPressed: () => _zap(1),
                  icon: const Icon(Icons.skip_next),
                  label: const Text('Sonraki')),
            ],
          ),
        if (isLive) ...[
          const SizedBox(height: 12),
          Text('Yayın akışı', style: Theme.of(context).textTheme.titleMedium),
          FutureBuilder<List<EpgProgram>>(
            future: _epg,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(12),
                  child: LinearProgressIndicator(),
                );
              }
              final list = snap.data ?? [];
              if (list.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(c.epgLoading
                      ? 'Rehber yükleniyor...'
                      : 'Bu kanal için rehber bilgisi yok.'),
                );
              }
              final now = DateTime.now().toUtc();
              return Column(
                children: [
                  for (final p in list)
                    ListTile(
                      dense: true,
                      selected: p.isNow(now),
                      leading: Text(_hm(p.start)),
                      title: Text(p.title),
                      subtitle: p.description == null || p.description!.isEmpty
                          ? null
                          : Text(p.description!,
                              maxLines: 2, overflow: TextOverflow.ellipsis),
                    ),
                ],
              );
            },
          ),
        ],
      ],
    );

    if (_full) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _toggleFull();
        },
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Center(child: video),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Tam ekran',
            icon: const Icon(Icons.fullscreen_rounded),
            onPressed: _toggleFull,
          ),
          if (_item != null)
            IconButton(
              tooltip: 'Favori',
              icon: Icon(c.isFavorite(_item!) ? Icons.star : Icons.star_border,
                  color: c.isFavorite(_item!) ? Colors.amber : null),
              onPressed: () => c.toggleFavorite(_item!),
            ),
        ],
      ),
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: Center(child: video)),
                if (isLive) SizedBox(width: 360, child: info),
              ],
            )
          : Column(
              children: [
                video,
                Expanded(child: info),
              ],
            ),
    );
  }

  static String _hm(DateTime utc) {
    final t = utc.toLocal();
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }
}
