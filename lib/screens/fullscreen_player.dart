import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../services/playback.dart';
import '../services/versions.dart';
import '../state/iptv_controller.dart';
import '../widgets/clock.dart';
import '../widgets/item_tile.dart';
import '../widgets/player_settings.dart';
import '../widgets/video_view.dart';
import '../widgets/vod_controls.dart';

/// Tam ekran oynatıcı. Canlı kanalda önizlemedeki oynatıcıyı kullanır;
/// Geri tuşu kanal listesine döner.
class FullscreenPlayer extends StatefulWidget {
  final Playback playback;

  /// true ise oynatıcı bu ekranla birlikte kapatılır (film, dizi).
  final bool ownsPlayback;
  final String? title;

  /// Altyazı araması için dizi adı ve bölüm bilgisi.
  final VodInfo? vod;

  const FullscreenPlayer({
    super.key,
    required this.playback,
    this.ownsPlayback = false,
    this.title,
    this.vod,
  });

  /// Film ya da dizi bölümünü tam ekran açar.
  static Future<void> openVod(BuildContext context,
      {MediaItem? item, String? url, String? title, VodInfo? vod}) {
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
            playback: p, ownsPlayback: true, title: title, vod: vod),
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

  /// Film ve dizide kumandayla seçili düğme; null ise süre çubuğu seçili.
  VodButton? _button;
  int _repeats = 0;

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
      if (!mounted) return;
      // Duraklatılmış filmde denetimler ekranda kalır.
      if (!_live && p.started && !p.playing) return _showInfo();
      setState(() {
        _info = false;
        _button = null;
      });
    });
  }

  // ---- Film ve dizi denetimleri ----
  void _toggle() {
    final wasPlaying = p.playing;
    p.playOrPause();
    _showInfo(wasPlaying ? 'Duraklatıldı' : 'Oynatılıyor');
  }

  void _seek(int seconds) {
    p.seek(seconds);
    _showInfo('${seconds > 0 ? '+' : '-'}${seconds.abs()} sn');
  }

  void _press(VodButton b) {
    switch (b) {
      case VodButton.back:
        _seek(-10);
      case VodButton.play:
        _toggle();
      case VodButton.forward:
        _seek(10);
      case VodButton.speed:
        _chooseSpeed();
      case VodButton.settings:
        _openSettings();
    }
  }

  Future<void> _chooseSpeed() async {
    _showInfo();
    await choosePlaybackSpeed(context, p);
    if (!mounted) return;
    _focus.requestFocus();
    _showInfo();
  }

  Future<void> _openSettings() async {
    _showInfo();
    final item = p.item;
    final all = IptvScope.of(context).movies;
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black38,
      builder: (_) => PlayerSettingsDialog(
        playback: p,
        info: widget.vod ?? VodInfo(item?.name ?? widget.title ?? ''),
        versions: item == null ? const [] : otherVersions(item, all),
      ),
    );
    if (mounted) {
      _focus.requestFocus();
      _showInfo();
    }
  }

  KeyEventResult _onVodKey(KeyEvent e) {
    final k = e.logicalKey;
    final left = k == LogicalKeyboardKey.arrowLeft;
    final right = k == LogicalKeyboardKey.arrowRight;
    final rewind = k == LogicalKeyboardKey.mediaRewind;
    final forward = k == LogicalKeyboardKey.mediaFastForward;
    final onButtons = _info && _button != null;
    if (rewind || forward || ((left || right) && !onButtons)) {
      // Tuş basılı tutuldukça adım büyür.
      _repeats = e is KeyRepeatEvent ? _repeats + 1 : 0;
      final step = _repeats < 8
          ? 10
          : _repeats < 20
              ? 30
              : 60;
      _seek(left || rewind ? -step : step);
      return KeyEventResult.handled;
    }
    if (e is KeyRepeatEvent) return KeyEventResult.handled;
    if (left || right) {
      final i = (_button!.index + (right ? 1 : -1))
          .clamp(0, VodButton.values.length - 1);
      _button = VodButton.values[i];
      _showInfo();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.arrowDown || k == LogicalKeyboardKey.arrowUp) {
      _button = k == LogicalKeyboardKey.arrowUp
          ? null
          : _button ?? VodButton.play;
      _showInfo();
      return KeyEventResult.handled;
    }
    final ok = k == LogicalKeyboardKey.select ||
        k == LogicalKeyboardKey.enter ||
        k == LogicalKeyboardKey.numpadEnter;
    if (ok && p.error != null && !p.started) {
      p.retry();
      return KeyEventResult.handled;
    }
    if (ok && onButtons) {
      _press(_button!);
      return KeyEventResult.handled;
    }
    if (ok ||
        k == LogicalKeyboardKey.space ||
        k == LogicalKeyboardKey.mediaPlayPause ||
        k == LogicalKeyboardKey.mediaPlay ||
        k == LogicalKeyboardKey.mediaPause) {
      _toggle();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.info) {
      _showInfo();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    final canZap = _live && p.playlist.length > 1;
    if (_live && e is KeyRepeatEvent) return KeyEventResult.handled;
    if (_live && k == LogicalKeyboardKey.mediaPlayPause) {
      _toggle();
      return KeyEventResult.handled;
    }
    if (p.canSwitchEngine &&
        e is KeyDownEvent &&
        (k == LogicalKeyboardKey.contextMenu ||
            k == LogicalKeyboardKey.f1 ||
            k == LogicalKeyboardKey.colorF0Red)) {
      final to = p.nextEngine.label;
      p.switchEngine();
      _showInfo('$to ile açılıyor');
      return KeyEventResult.handled;
    }
    // Kanal açılamadıysa OK, ekrandaki "Tekrar dene" gibi çalışır.
    if (_live &&
        p.error != null &&
        !p.started &&
        e is KeyDownEvent &&
        (k == LogicalKeyboardKey.select || k == LogicalKeyboardKey.enter)) {
      p.retry();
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
    if (!_live) return _onVodKey(e);
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _hide?.cancel();
    _focus.dispose();
    if (widget.ownsPlayback) p.dispose();
    super.dispose();
  }

  // Sarma okları ve süre çubuğu her dilde soldan sağa durur.
  @override
  Widget build(BuildContext context) => Directionality(
      textDirection: TextDirection.ltr, child: _screen(context));

  Widget _screen(BuildContext context) {
    final c = IptvScope.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: _onKey,
        child: GestureDetector(
          onTap: () {
            if (!_live && _info && p.playing) {
              setState(() => _info = false);
            } else {
              _showInfo();
            }
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              VideoView(playback: p),
              if (!_live) SubtitleOverlay(playback: p, raised: _info),
              if (!_live && _info && (p.started || p.error == null))
                ListenableBuilder(
                  listenable: p,
                  builder: (context, _) => VodControls(
                    playback: p,
                    title: p.item?.name ?? widget.title ?? '',
                    osd: _osd,
                    focused: _button,
                    onPressed: _press,
                    onInteraction: _showInfo,
                    onClose: () => Navigator.maybePop(context),
                  ),
                ),
              if (_live)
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
