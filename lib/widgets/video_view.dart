import 'package:flutter/material.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:video_player/video_player.dart';

import '../models/models.dart';
import '../services/playback.dart';

/// Oynatıcının görüntüsü: yükleniyor işareti ve gerçekten açılamayan
/// yayınlar için hata kutusu.
class VideoView extends StatelessWidget {
  final Playback playback;
  final bool showControls;
  final bool compact;
  const VideoView({
    super.key,
    required this.playback,
    this.showControls = false,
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
                  : Video(
                      controller: p.video,
                      controls: showControls
                          ? AdaptiveVideoControls
                          : NoVideoControls,
                    ),
            ),
            if (!p.started && p.error == null && p.url.isNotEmpty)
              const Center(child: CircularProgressIndicator()),
            if (p.error != null && !p.started)
              Container(
                color: Colors.black87,
                padding: EdgeInsets.all(compact ? 8 : 16),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Icon(Icons.error_outline, size: compact ? 28 : 40),
                      const SizedBox(height: 6),
                      const Text('Yayın açılamadı',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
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
                        const SizedBox(height: 8),
                        Text(
                          'Ayrıntı:\n${[
                            ...p.log,
                            if (!p.log.contains(p.error)) p.error!
                          ].join('\n')}',
                          style: const TextStyle(fontSize: 12),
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
