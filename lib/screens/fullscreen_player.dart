import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/models.dart';
import '../services/playback.dart';
import '../state/iptv_controller.dart';
import '../widgets/clock.dart';
import '../widgets/item_tile.dart';
import '../widgets/video_view.dart';

/// Tam ekran oynatıcı. Canlı kanalda önizlemedeki oynatıcıyı kullanır;
/// Geri tuşu kanal listesine döner.
class FullscreenPlayer extends StatefulWidget {
  final Playback playback;

  /// true ise oynatıcı bu ekranla birlikte kapatılır (film, dizi).
  final bool ownsPlayback;
  final String? title;

  const FullscreenPlayer({
    super.key,
    required this.playback,
    this.ownsPlayback = false,
    this.title,
  });

  /// Film ya da dizi bölümünü tam ekran açar.
  static Future<void> openVod(BuildContext context,
      {MediaItem? item, String? url, String? title}) {
    final p = Playback(IptvScope.of(context).settings);
    if (item != null) {
      p.openItem(item);
    } else if (url != null) {
      p.openUrl(url);
    }
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FullscreenPlayer(
            playback: p, ownsPlayback: true, title: title ?? item?.name),
      ),
    );
  }

  @override
  State<FullscreenPlayer> createState() => _FullscreenPlayerState();
}

class _FullscreenPlayerState extends State<FullscreenPlayer> {
  final _focus = FocusNode(debugLabel: 'tam-ekran');
  bool _info = true;
  String? _osd;
  Timer? _hide;

  Playback get p => widget.playback;
  bool get _live => p.item?.type == ContentType.live;

  @override
  void initState() {
    super.initState();
    _showInfo();
  }

  void _showInfo([String? osd]) {
    _hide?.cancel();
    setState(() {
      _info = true;
      _osd = osd;
    });
    _hide = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _info = false);
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    final canZap = _live && p.playlist.length > 1;
    if (e is KeyRepeatEvent &&
        !(k == LogicalKeyboardKey.arrowLeft ||
            k == LogicalKeyboardKey.arrowRight)) {
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.mediaPlayPause ||
        (!_live &&
            (k == LogicalKeyboardKey.select ||
                k == LogicalKeyboardKey.enter ||
                k == LogicalKeyboardKey.space))) {
      final wasPlaying = p.playing;
      p.playOrPause();
      _showInfo(wasPlaying ? 'Duraklatıldı' : 'Oynatılıyor');
      return KeyEventResult.handled;
    }
    if (p.canSwitchEngine &&
        (k == LogicalKeyboardKey.contextMenu ||
            k == LogicalKeyboardKey.f1 ||
            k == LogicalKeyboardKey.colorF0Red)) {
      final to = p.nextEngine.label;
      p.switchEngine();
      _showInfo('$to ile açılıyor');
      return KeyEventResult.handled;
    }
    if (_live &&
        (k == LogicalKeyboardKey.select ||
            k == LogicalKeyboardKey.enter ||
            k == LogicalKeyboardKey.info)) {
      _showInfo();
      return KeyEventResult.handled;
    }
    if (canZap &&
        (k == LogicalKeyboardKey.arrowDown ||
            k == LogicalKeyboardKey.channelUp ||
            k == LogicalKeyboardKey.pageUp)) {
      p.zap(1);
      _showInfo();
      return KeyEventResult.handled;
    }
    if (canZap &&
        (k == LogicalKeyboardKey.arrowUp ||
            k == LogicalKeyboardKey.channelDown ||
            k == LogicalKeyboardKey.pageDown)) {
      p.zap(-1);
      _showInfo();
      return KeyEventResult.handled;
    }
    if (!_live &&
        (k == LogicalKeyboardKey.arrowRight ||
            k == LogicalKeyboardKey.mediaFastForward)) {
      p.seek(10);
      _showInfo('+10 sn');
      return KeyEventResult.handled;
    }
    if (!_live &&
        (k == LogicalKeyboardKey.arrowLeft ||
            k == LogicalKeyboardKey.mediaRewind)) {
      p.seek(-10);
      _showInfo('-10 sn');
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _hide?.cancel();
    _focus.dispose();
    if (widget.ownsPlayback) p.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: _onKey,
        child: GestureDetector(
          onTap: () => _showInfo(),
          child: Stack(
            fit: StackFit.expand,
            children: [
              VideoView(playback: p, showControls: !_live),
              Positioned(
                left: 24,
                right: 24,
                bottom: 24,
                child: ListenableBuilder(
                  listenable: p,
                  builder: (context, _) {
                    if (!_info) return const SizedBox.shrink();
                    final item = p.item;
                    final now = item == null ? null : c.nowPlaying(item);
                    final next = item == null ? null : c.nextProgram(item);
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          if (item != null)
                            Logo(
                                url: item.logo,
                                type: item.type,
                                name: item.name,
                                size: 56),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(widget.title ?? item?.name ?? '',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold)),
                                if (_osd != null)
                                  Text(_osd!,
                                      style: const TextStyle(fontSize: 15)),
                                Text(
                                    'Oynatıcı: ${p.engineName}${p.audioInfo == null ? '' : ' · Ses: ${p.audioInfo}'}${p.canSwitchEngine ? ' · Ses ya da görüntü sorunu varsa Menü ya da kırmızı tuş: ${p.nextEngine.label}' : ''}',
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.white60)),
                                if (now != null) ...[
                                  Text('Şimdi: ${now.title}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 4),
                                  EpgProgress(program: now),
                                ],
                                if (next != null)
                                  Text('Sonra ${hm(next.start)}: ${next.title}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          color: Colors.white70)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          const ClockText(style: TextStyle(fontSize: 24)),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
