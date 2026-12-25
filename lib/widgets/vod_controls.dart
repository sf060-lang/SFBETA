import 'dart:async';

import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../services/playback.dart';
import '../theme.dart';

/// 1:02:03 ya da 04:05 biçiminde süre.
String clockTime(Duration d) {
  final s = d.isNegative ? 0 : d.inSeconds;
  String two(int n) => n.toString().padLeft(2, '0');
  final h = s ~/ 3600;
  return h > 0
      ? '$h:${two(s ~/ 60 % 60)}:${two(s % 60)}'
      : '${two(s ~/ 60)}:${two(s % 60)}';
}

/// Film ve dizi denetim çubuğundaki düğmeler, soldan sağa.
enum VodButton { back, play, forward, speed, settings }

/// Film ve dizi denetimleri: süre çubuğu, sarma, durdurma ve ayarlar.
///
/// Kumanda tuşlarını tam ekran oynatıcı yönetir ve seçili düğmeyi [focused]
/// ile bildirir; null ise süre çubuğu seçilidir. Dokunma ve fare burada
/// karşılanır.
class VodControls extends StatefulWidget {
  final Playback playback;
  final String title;
  final String? osd;
  final VodButton? focused;
  final void Function(VodButton) onPressed;

  /// Çubuk sürüklenirken denetimlerin kapanmaması için çağrılır.
  final VoidCallback onInteraction;
  final VoidCallback onClose;

  const VodControls({
    super.key,
    required this.playback,
    required this.title,
    required this.focused,
    required this.onPressed,
    required this.onInteraction,
    required this.onClose,
    this.osd,
  });

  @override
  State<VodControls> createState() => _VodControlsState();
}

class _VodControlsState extends State<VodControls> {
  late final Timer _refresh;
  double? _drag;

  Playback get p => widget.playback;

  @override
  void initState() {
    super.initState();
    _refresh = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _refresh.cancel();
    super.dispose();
  }

  Widget _button(VodButton b, IconData icon, String label) {
    final on = widget.focused == b;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Material(
        color: on ? SfColors.pink : Colors.white.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
              color: on ? Colors.white : Colors.transparent, width: 3),
        ),
        child: InkWell(
          canRequestFocus: false,
          borderRadius: BorderRadius.circular(16),
          onTap: () => widget.onPressed(b),
          child: Tooltip(
            message: label,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Icon(icon, size: 30),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = p.duration.inMilliseconds.toDouble();
    final now = p.position.inMilliseconds.toDouble();
    final value = total <= 0 ? 0.0 : (_drag ?? now).clamp(0.0, total);
    final size = p.videoSize;
    final info = [
      'Oynatıcı: ${p.engineName}',
      if (size != null) '${size.$1}×${size.$2}',
      if (p.speed != 1) 'Hız: ${Playback.speedLabel(p.speed)}',
      if (p.audioInfo != null) 'Ses: ${p.audioInfo}',
    ].join(' · ');
    return Stack(children: [
      Positioned(
        left: 12,
        top: 12,
        child: SafeArea(
          child: ExcludeFocus(
            child: IconButton.filledTonal(
              tooltip: tr('Geri'),
              onPressed: widget.onClose,
              icon: const Icon(Icons.arrow_back_rounded),
            ),
          ),
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [Color(0xF0000000), Color(0xB0000000), Color(0x00000000)],
              stops: [0, 0.7, 1],
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 40, 24, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(widget.osd ?? info,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(fontSize: 13, color: Colors.white70)),
                  Row(children: [
                    Text(clockTime(Duration(milliseconds: (_drag ?? now).round())),
                        style: const TextStyle(fontSize: 16)),
                    Expanded(
                      child: ExcludeFocus(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: widget.focused == null ? 7 : 4,
                            activeTrackColor: SfColors.pink,
                            thumbColor: Colors.white,
                          ),
                          child: Slider(
                            value: value,
                            max: total <= 0 ? 1 : total,
                            onChanged: total <= 0
                                ? null
                                : (v) {
                                    widget.onInteraction();
                                    setState(() => _drag = v);
                                  },
                            onChangeEnd: (v) {
                              p.seekTo(Duration(milliseconds: v.round()));
                              setState(() => _drag = null);
                            },
                          ),
                        ),
                      ),
                    ),
                    Text(total <= 0 ? '--:--' : clockTime(p.duration),
                        style: const TextStyle(fontSize: 16)),
                  ]),
                  const SizedBox(height: 4),
                  Center(
                    child: FittedBox(
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        _button(VodButton.back, Icons.replay_10_rounded,
                            '10 saniye geri'),
                        _button(
                            VodButton.play,
                            p.playing
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            p.playing ? 'Duraklat' : 'Oynat'),
                        _button(VodButton.forward, Icons.forward_10_rounded,
                            '10 saniye ileri'),
                        _button(
                            VodButton.speed, Icons.speed_rounded, 'Oynatma hızı'),
                        _button(VodButton.settings, Icons.settings_rounded,
                            'Çözünürlük, ses dili ve altyazı'),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ]);
  }
}

/// İndirilen altyazıyı görüntünün üzerine yazar.
class SubtitleOverlay extends StatefulWidget {
  final Playback playback;

  /// Denetimler açıkken altyazı yukarı kayar.
  final bool raised;
  const SubtitleOverlay(
      {super.key, required this.playback, this.raised = false});

  @override
  State<SubtitleOverlay> createState() => _SubtitleOverlayState();
}

class _SubtitleOverlayState extends State<SubtitleOverlay> {
  late final Timer _timer;
  String? _text;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      final t = widget.playback.subtitleText;
      if (mounted && t != _text) setState(() => _text = t);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _text;
    if (text == null) return const SizedBox.shrink();
    final width = MediaQuery.sizeOf(context).width;
    return IgnorePointer(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, 0, 24, widget.raised ? 210 : 36),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: (width / 34).clamp(18, 40),
              height: 1.25,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              shadows: const [
                Shadow(blurRadius: 4),
                Shadow(blurRadius: 4),
                Shadow(blurRadius: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
