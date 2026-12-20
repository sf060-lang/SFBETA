import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../models/models.dart';
import '../state/iptv_controller.dart';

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
    configuration: const PlayerConfiguration(bufferSize: 64 * 1024 * 1024),
  );
  late final VideoController _video = VideoController(_player);

  late MediaItem? _item = widget.item;
  late String _title = widget.title;
  Future<List<EpgProgram>>? _epg;
  String? _error;

  @override
  void initState() {
    super.initState();
    _player.stream.error.listen((e) {
      if (mounted) setState(() => _error = e);
    });
    _open(widget.url);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadEpg();
  }

  void _loadEpg() {
    final i = _item;
    if (i != null && i.type == ContentType.live) {
      _epg = IptvScope.of(context).programsFor(i);
    }
  }

  Future<void> _open(String url) async {
    setState(() => _error = null);
    await _player.open(Media(url, httpHeaders: const {
      'User-Agent': 'SFBETA/1.0',
    }));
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
      _loadEpg();
    });
    _open(next.url);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    final isLive = _item?.type == ContentType.live;
    final wide = MediaQuery.of(context).size.width > 900;

    final video = AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        children: [
          Video(controller: _video),
          if (_error != null)
            Positioned.fill(
              child: Container(
                color: Colors.black54,
                alignment: Alignment.center,
                padding: const EdgeInsets.all(16),
                child: Text('Yayın açılamadı: $_error',
                    textAlign: TextAlign.center),
              ),
            ),
        ],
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

    return Scaffold(
      appBar: AppBar(
        title: Text(_title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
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
