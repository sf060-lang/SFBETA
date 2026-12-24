import 'package:flutter/material.dart' hide Text;
import 'package:media_kit_video/media_kit_video.dart';
import 'package:video_player/video_player.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../services/playback.dart';
import '../services/privacy.dart';

/// Oynatıcının görüntüsü: yükleniyor işareti ve gerçekten açılamayan
/// yayınlar için hata kutusu.
class VideoView extends StatelessWidget {
  final Playback playback;
  final bool compact;
  const VideoView({
    super.key,
    required this.playback,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: playback,
      builder: (context, _) {
        final p = playback;
        final alt = AppSettings.alternateLiveUrl(p.url);
        return Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: Colors.black,
              child: p.usingExo
                  ? (p.exo == null
                      ? const SizedBox.shrink()
                      : _ExoView(controller: p.exo!))
                  : p.usingNative
                      ? _NativeView(playback: p)
                      : Video(
                      controller: p.video,
                      // Ekranı açık tutmayı bütün oynatıcılar için
                      // Playback yönetir.
                      wakelock: false,
                      controls: NoVideoControls,
                    ),
            ),
            if (!p.started && p.error == null && p.url.isNotEmpty)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    if (p.attemptText != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                        child: Text(p.attemptText!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: compact ? 13 : 16)),
                      ),
                  ],
                ),
              ),
            if (p.error != null && !p.started)
              Container(
                color: Colors.black87,
                alignment: Alignment.center,
                padding: EdgeInsets.all(compact ? 8 : 16),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Icon(Icons.error_outline, size: compact ? 28 : 40),
                      const SizedBox(height: 6),
                      Text(
                          p.item?.type == ContentType.live
                              ? 'Bu kanal şu an açılamıyor'
                              : 'Bu yayın şu an açılamıyor',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: compact ? 15 : 24,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Text(
                            'Lütfen daha sonra tekrar deneyin. Sorun devam ederse yayın sağlayıcınıza bildirin.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: compact ? 12 : 17, height: 1.35)),
                      ),
                      SizedBox(height: compact ? 8 : 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          FilledButton.icon(
                            onPressed: () => p.retry(),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Tekrar dene'),
                          ),
                          if (alt != null)
                            OutlinedButton(
                              onPressed: () => p.retry(otherFormat: true),
                              child: Text(
                                  '${alt.contains('.m3u8') ? 'HLS' : 'TS'} ile dene'),
                            ),
                        ],
                      ),
                      if (!compact) ...[
                        const SizedBox(height: 14),
                        Text(
                          'Ayrıntı:\n${withoutAddresses([
                            ...p.log,
                            if (!p.log.contains(p.error)) p.error!
                          ].join('\n'))}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.white60),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// VLC ya da sistem oynatıcısının görüntüsü.
class _NativeView extends StatelessWidget {
  final Playback playback;
  const _NativeView({required this.playback});

  @override
  Widget build(BuildContext context) {
    final n = playback.native;
    final id = n?.textureId;
    if (n == null || id == null) return const SizedBox.shrink();
    return Center(
      child: AspectRatio(aspectRatio: n.aspect, child: Texture(textureId: id)),
    );
  }
}

/// ExoPlayer görüntüsü: en-boy oranını koruyarak ortalar.
class _ExoView extends StatelessWidget {
  final VideoPlayerController controller;
  const _ExoView({required this.controller});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, v, _) {
        final ratio =
            v.isInitialized && v.aspectRatio > 0 ? v.aspectRatio : 16 / 9;
        return Center(
          child: AspectRatio(
            aspectRatio: ratio,
            child: VideoPlayer(controller),
          ),
        );
      },
    );
  }
}
