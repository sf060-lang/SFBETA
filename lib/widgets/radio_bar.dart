import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../state/radio_controller.dart';
import '../theme.dart';

/// Çalan radyo: adı, durumu ve durdurma düğmesi. Radyo çalmıyorsa boştur.
class RadioBar extends StatelessWidget {
  final RadioController radio;
  const RadioBar({super.key, required this.radio});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: radio,
        builder: (context, _) {
          final s = radio.current;
          if (s == null) return const SizedBox.shrink();
          final failed = radio.status == RadioStatus.failed;
          final paused = radio.status == RadioStatus.paused;
          return Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: failed ? null : SfColors.brand,
              color: failed ? SfColors.surface : null,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(children: [
              if (radio.status == RadioStatus.connecting)
                const SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                        strokeWidth: 3, color: Colors.white))
              else
                Icon(failed ? Icons.error_outline_rounded : Icons.radio_rounded,
                    size: 26, color: failed ? SfColors.yellow : Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(s.name,
                        translate: false,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                    Text(
                        switch (radio.status) {
                          RadioStatus.connecting => 'Radyoya bağlanılıyor...',
                          RadioStatus.playing =>
                            s.channel ? 'Oynatılıyor' : 'Radyo çalıyor',
                          RadioStatus.paused => 'Duraklatıldı',
                          RadioStatus.failed =>
                            'Bu radyo şu an açılamıyor. Başka bir radyo dene.',
                        },
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ),
              if (failed || paused)
                IconButton(
                  style: tvIconStyle,
                  tooltip: tr(paused ? 'Oynat' : 'Tekrar dene'),
                  icon: Icon(
                      paused ? Icons.play_arrow_rounded : Icons.refresh_rounded,
                      size: 28),
                  onPressed: radio.resume,
                ),
              IconButton(
                style: tvIconStyle,
                tooltip: tr('Radyoyu durdur'),
                icon: const Icon(Icons.stop_rounded, size: 28),
                onPressed: radio.stop,
              ),
            ]),
          );
        },
      );
}
