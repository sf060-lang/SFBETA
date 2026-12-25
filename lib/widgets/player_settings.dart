import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../screens/subtitle_search_screen.dart';
import '../services/languages.dart';
import '../services/playback.dart';
import '../services/subtitles.dart';
import '../services/versions.dart';
import '../theme.dart';

/// Altyazı aramasında kullanılacak ad ve bölüm bilgisi.
class VodInfo {
  final String title;
  final int? season;
  final int? episode;
  const VodInfo(this.title, {this.season, this.episode});
}

class _Choice<T> {
  final String label;
  final bool selected;
  final T value;
  const _Choice(this.label, this.selected, this.value);
}

/// Seçenekleri sağdaki pencerede gösterir; iptalde null döner.
Future<T?> _pick<T>(BuildContext context, String title, String? note,
    List<_Choice<T>> choices) {
  final first = choices.indexWhere((c) => c.selected);
  return showDialog<T>(
    context: context,
    barrierColor: Colors.black38,
    builder: (context) => _Panel(title: title, children: [
      if (note != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Text(note,
              style: const TextStyle(fontSize: 14, color: Colors.white70)),
        ),
      for (final (i, c) in choices.indexed)
        ListTile(
          autofocus: i == (first < 0 ? 0 : first),
          leading: Icon(
              c.selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: c.selected ? SfColors.pink : null),
          title: Text(c.label),
          onTap: () => Navigator.pop(context, c.value),
        ),
    ]),
  );
}

/// Film ve dizinin oynatma hızını seçtirir.
Future<void> choosePlaybackSpeed(BuildContext context, Playback p) async {
  final v = await _pick<double>(context, 'Oynatma hızı', null, [
    for (final v in Playback.speeds)
      _Choice(Playback.speedLabel(v), v == p.speed, v),
  ]);
  if (v != null) await p.setSpeed(v);
}

/// Oynatırken açılan ayarlar: çözünürlük, ses dili, altyazı ve oynatıcı.
class PlayerSettingsDialog extends StatefulWidget {
  final Playback playback;
  final VodInfo info;

  /// Aynı filmin listedeki başka kalitedeki kopyaları.
  final List<MediaItem> versions;
  final SubtitleService subtitles;

  const PlayerSettingsDialog({
    super.key,
    required this.playback,
    required this.info,
    this.versions = const [],
    this.subtitles = const SubtitleService(),
  });

  @override
  State<PlayerSettingsDialog> createState() => _PlayerSettingsDialogState();
}

class _PlayerSettingsDialogState extends State<PlayerSettingsDialog> {
  List<TrackOption> _video = const [];
  List<TrackOption> _audio = const [];
  List<TrackOption> _subs = const [];

  Playback get p => widget.playback;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final video = await p.tracks(TrackKind.video);
    final audio = await p.tracks(TrackKind.audio);
    final subs = await p.tracks(TrackKind.subtitle);
    if (!mounted) return;
    setState(() {
      _video = video;
      _audio = audio;
      _subs = subs;
    });
  }

  Future<T?> _choose<T>(
          String title, String? note, List<_Choice<T>> choices) =>
      _pick(context, title, note, choices);

  Future<void> _resolution() async {
    final size = p.videoSize;
    final current = size == null
        ? 'Bu yayın'
        : 'Bu yayın: ${resolutionLabel(size.$1, size.$2)}';
    final several = _video.length > 1;
    // null: iptal; ('', ...) otomatik.
    final pick = await _choose<(TrackOption?, MediaItem?)>(
      'Çözünürlük',
      several || widget.versions.isNotEmpty
          ? null
          : 'Bu yayın tek çözünürlükte geliyor. Listede başka kalitesi de yok.',
      [
        if (several) ...[
          const _Choice('Otomatik', false, (null, null)),
          for (final t in _video) _Choice(t.label, t.selected, (t, null)),
        ] else
          _Choice(current, true, (null, null)),
        for (final v in widget.versions)
          _Choice('Listeden: ${v.name}', false, (null, v)),
      ],
    );
    if (pick == null || !mounted) return;
    final (track, version) = pick;
    if (version != null) {
      // Aynı filmin diğer kopyası kaldığı yerden açılır.
      final at = p.position;
      Navigator.pop(context);
      await p.openItem(version, resumeAt: at);
    } else if (several) {
      await p.selectTrack(TrackKind.video, track);
      await _load();
    }
  }

  Future<void> _audioLanguage() async {
    final pick = await _choose<TrackOption>(
      'Ses dili',
      _audio.length > 1
          ? null
          : 'Bu yayında tek ses var. Ses dili yayının içinde gelir, sonradan indirilemez; altyazı kullanabilirsin.',
      [
        for (final t in _audio)
          _Choice(t.label, t.selected || _audio.length == 1, t)
      ],
    );
    if (pick == null || _audio.length < 2) return;
    await p.selectTrack(TrackKind.audio, pick);
    await _load();
  }

  Future<void> _subtitle() async {
    final loaded = p.subtitles != null;
    final any = loaded || _subs.any((t) => t.selected);
    final pick = await _choose<(bool, TrackOption?)>('Altyazı', null, [
      _Choice('Kapalı', !any, (false, null)),
      if (loaded)
        _Choice('İndirilen: ${p.subtitleName ?? ''}', true, (true, null)),
      for (final t in _subs)
        _Choice(t.label, !loaded && t.selected, (false, t)),
    ]);
    if (pick == null || pick.$1) return;
    if (pick.$2 == null) await p.setSubtitles(null);
    await p.selectTrack(TrackKind.subtitle, pick.$2);
    await _load();
  }

  Future<void> _search() async {
    final found = await Navigator.push<(List<SubtitleCue>, String)>(
      context,
      MaterialPageRoute(
        builder: (_) => SubtitleSearchScreen(
            info: widget.info, service: widget.subtitles),
      ),
    );
    if (found == null) return;
    await p.setSubtitles(found.$1, found.$2);
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: p,
        builder: (context, _) {
          final size = p.videoSize;
          final audio = _audio.where((t) => t.selected).firstOrNull ??
              (_audio.length == 1 ? _audio.first : null);
          final sub = p.subtitles != null
              ? p.subtitleName ?? 'İndirilen altyazı'
              : _subs.where((t) => t.selected).firstOrNull?.label ?? 'Kapalı';
          final delay = p.subtitleDelay.inMilliseconds / 1000;
          return _Panel(title: 'Ayarlar', children: [
            ListTile(
              autofocus: true,
              leading: const Icon(Icons.high_quality_rounded),
              title: const Text('Çözünürlük'),
              subtitle: Text(size == null
                  ? 'Bilinmiyor'
                  : resolutionLabel(size.$1, size.$2)),
              onTap: _resolution,
            ),
            ListTile(
              leading: const Icon(Icons.speed_rounded),
              title: const Text('Oynatma hızı'),
              subtitle: Text(Playback.speedLabel(p.speed)),
              onTap: () => choosePlaybackSpeed(context, p),
            ),
            ListTile(
              leading: const Icon(Icons.record_voice_over_rounded),
              title: const Text('Ses dili'),
              subtitle: Text(audio?.label ??
                  (_audio.isEmpty ? 'Bilgi yok' : '${_audio.length} seçenek')),
              onTap: _audio.isEmpty ? null : _audioLanguage,
            ),
            ListTile(
              leading: const Icon(Icons.subtitles_rounded),
              title: const Text('Altyazı'),
              subtitle: Text(sub, maxLines: 2, overflow: TextOverflow.ellipsis),
              onTap: _subtitle,
            ),
            if (widget.subtitles.available)
              ListTile(
                leading: const Icon(Icons.download_rounded),
                title: const Text('Altyazı ara ve indir'),
                subtitle: Text('${languageNames.length} dilde arama'),
                onTap: _search,
              ),
            if (p.subtitles != null) ...[
              ListTile(
                leading: const Icon(Icons.remove_rounded),
                title: const Text('Altyazıyı yarım saniye öne al'),
                subtitle: Text(
                    'Kaydırma: ${delay > 0 ? '+' : ''}${delay.toStringAsFixed(1)} sn'),
                onTap: () =>
                    p.shiftSubtitles(const Duration(milliseconds: -500)),
              ),
              ListTile(
                leading: const Icon(Icons.add_rounded),
                title: const Text('Altyazıyı yarım saniye geciktir'),
                onTap: () =>
                    p.shiftSubtitles(const Duration(milliseconds: 500)),
              ),
            ],
            if (p.canSwitchEngine)
              ListTile(
                leading: const Icon(Icons.smart_display_rounded),
                title: Text('${p.nextEngine.label} ile aç'),
                subtitle: Text(
                    'Şu an: ${p.engineName}. Ses ya da görüntü sorunu varsa dene.'),
                onTap: () {
                  Navigator.pop(context);
                  p.switchEngine();
                },
              ),
          ]);
        },
      );
}

/// Sağ kenarda açılan, kumandayla gezilebilen pencere.
class _Panel extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Panel({required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerRight,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Material(
                color: SfColors.surface,
                borderRadius: BorderRadius.circular(22),
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: Text(title,
                            style: const TextStyle(
                                fontSize: 21, fontWeight: FontWeight.w800)),
                      ),
                      ...children,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
