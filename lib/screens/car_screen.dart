import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../services/radio.dart';
import '../state/iptv_controller.dart';
import '../state/radio_controller.dart';
import '../theme.dart';
import '../widgets/focus_card.dart';

/// Araç Modu: haritanın yanındaki dar alanda da rahat kullanılan, büyük
/// düğmeli dinleme ekranı. TV kanallarının yalnızca sesi çalar; görüntü
/// sürüşte dikkat dağıtacağı için hiç açılmaz.
class CarScreen extends StatefulWidget {
  const CarScreen({super.key});

  @override
  State<CarScreen> createState() => _CarScreenState();
}

class _CarScreenState extends State<CarScreen> {
  bool _tv = false;

  /// Seçili kanal grubu; null ise favori kanallar.
  String? _group;

  bool _started = false;
  bool _busy = false;
  bool _failed = false;
  List<RadioStation> _popular = const [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _tv = IptvScope.of(context).radio.current?.channel ?? false;
    _loadPopular();
  }

  Future<void> _loadPopular() async {
    final directory = IptvScope.of(context).radio.directory;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final (found, _) = await directory.search(country: 'TR');
      if (mounted) setState(() => _popular = found);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Önce favori radyolar, sonra Türkiye'de en çok dinlenenler.
  List<RadioStation> _stations(RadioController radio) => [
        ...radio.favorites,
        for (final s in _popular)
          if (!radio.isFavorite(s)) s,
      ];

  List<MediaItem> _favoriteChannels(IptvController c) =>
      c.live.where(c.isFavorite).toList();

  /// Favori kanal yoksa listenin ilk grubu açılır.
  String? _shownGroup(IptvController c) {
    final groups = c.groupsOf(ContentType.live);
    if (_group != null && groups.contains(_group)) return _group;
    return _favoriteChannels(c).isEmpty ? groups.firstOrNull : null;
  }

  List<RadioStation> _channels(IptvController c) {
    final group = _shownGroup(c);
    final items = group == null
        ? _favoriteChannels(c)
        : c.live.where((i) => i.group == group);
    final agent = c.settings.userAgent;
    return [
      for (final i in items) RadioStation.fromChannel(i, userAgent: agent)
    ];
  }

  Future<void> _pickGroup(IptvController c) async {
    final groups = c.groupsOf(ContentType.live);
    final hasFavorites = _favoriteChannels(c).isNotEmpty;
    // Boş metin: favoriler.
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: SfColors.surface,
        insetPadding: const EdgeInsets.all(16),
        child: ListView(shrinkWrap: true, children: [
          if (hasFavorites)
            ListTile(
              minTileHeight: 60,
              leading: const Icon(Icons.star_rounded, color: SfColors.yellow),
              title: const Text('Favoriler', style: TextStyle(fontSize: 18)),
              onTap: () => Navigator.pop(context, ''),
            ),
          for (final g in groups)
            ListTile(
              minTileHeight: 60,
              title: Text(g,
                  translate: false, style: const TextStyle(fontSize: 18)),
              onTap: () => Navigator.pop(context, g),
            ),
        ]),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _group = picked.isEmpty ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    return Scaffold(
      appBar: AppBar(toolbarHeight: 48, title: const Text('Araç Modu')),
      body: GradientBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) => ListenableBuilder(
              listenable: c.radio,
              builder: (context, _) {
                final browser = Column(children: [
                  _tabs(),
                  if (_tv && c.live.isNotEmpty) _groupButton(c),
                  Expanded(child: _tv ? _tvList(c) : _radioList(c)),
                ]);
                final low = box.maxHeight < 440;
                // Haritanın altındaki basık alanda oynatıcı listenin yanında.
                if (low && box.maxWidth >= 640) {
                  return Row(children: [
                    Expanded(child: browser),
                    SizedBox(
                        width: 300,
                        child: Center(
                            child: _CarPlayer(radio: c.radio, tall: true))),
                  ]);
                }
                return Column(children: [
                  Expanded(child: browser),
                  _CarPlayer(
                      radio: c.radio, tall: !low && box.maxWidth < 480),
                ]);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabs() => Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
        child: Row(children: [
          _tab('Radyo', Icons.radio_rounded, false),
          const SizedBox(width: 8),
          _tab('TV (ses)', Icons.live_tv_rounded, true),
        ]),
      );

  Widget _tab(String label, IconData icon, bool tv) => Expanded(
        child: FocusCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          selected: _tv == tv,
          autofocus: _tv == tv,
          onTap: () => setState(() => _tv = tv),
          builder: (context, _) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 26),
              const SizedBox(width: 8),
              Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      );

  Widget _groupButton(IptvController c) {
    final group = _shownGroup(c);
    return Tooltip(
      message: tr('Kanal grubu'),
      child: FocusCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        onTap: () => _pickGroup(c),
        builder: (context, _) => Row(children: [
          Icon(group == null ? Icons.star_rounded : Icons.folder_rounded,
              color: group == null ? SfColors.yellow : Colors.white70),
          const SizedBox(width: 10),
          Expanded(
            child: Text(group ?? 'Favoriler',
                translate: group == null,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 17)),
          ),
          const Icon(Icons.expand_more_rounded, size: 28),
        ]),
      ),
    );
  }

  Widget _tvList(IptvController c) {
    if (c.live.isEmpty) {
      return c.loading
          ? const Center(child: CircularProgressIndicator())
          : _message('TV kanalları için önce ana ekrandan IPTV listeni ekle.');
    }
    return _list(c.radio, _channels(c), 'tv:${_shownGroup(c)}');
  }

  Widget _radioList(IptvController c) {
    final items = _stations(c.radio);
    if (items.isNotEmpty) return _list(c.radio, items, 'radyo');
    if (_busy) return const Center(child: CircularProgressIndicator());
    if (!_failed) return _message('Radyo bulunamadı.');
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Radyolar alınamadı. İnternetini denetleyip yeniden dene.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 17)),
          const SizedBox(height: 12),
          FilledButton(
              onPressed: _loadPopular, child: const Text('Tekrar dene')),
        ]),
      ),
    );
  }

  Widget _message(String text) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18)),
        ),
      );

  Widget _list(RadioController radio, List<RadioStation> items, String key) =>
      ListView.builder(
        key: PageStorageKey(key),
        itemExtent: 80,
        itemCount: items.length,
        itemBuilder: (context, i) {
          final s = items[i];
          final active = radio.current?.id == s.id;
          return FocusCard(
            key: ValueKey(s.id),
            selected: active,
            onTap: () => active
                ? radio.toggle()
                : radio.play(s, queue: items, keepTrying: true),
            builder: (context, _) => Row(children: [
              _Logo(s),
              const SizedBox(width: 12),
              Expanded(
                child: Text(s.name,
                    translate: false,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 18, height: 1.15, fontWeight: FontWeight.w700)),
              ),
              if (!s.channel && radio.isFavorite(s))
                const Icon(Icons.star_rounded, color: SfColors.yellow),
              const SizedBox(width: 8),
            ]),
          );
        },
      );
}

class _Logo extends StatelessWidget {
  final RadioStation station;
  const _Logo(this.station);

  @override
  Widget build(BuildContext context) {
    final blank = ColoredBox(
      color: SfColors.surface,
      child: Center(
          child: Icon(
              station.channel ? Icons.live_tv_rounded : Icons.radio_rounded,
              color: Colors.white54)),
    );
    final logo = station.logo;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 52,
        height: 52,
        child: logo == null || logo.isEmpty
            ? blank
            : Image.network(logo,
                fit: BoxFit.contain,
                cacheWidth: 150,
                errorBuilder: (_, __, ___) => blank),
      ),
    );
  }
}

/// Alttaki büyük önceki, duraklat ve sonraki düğmeleri.
class _CarPlayer extends StatelessWidget {
  final RadioController radio;

  /// Yer varsa ad üstte, düğmeler altta durur.
  final bool tall;
  const _CarPlayer({required this.radio, required this.tall});

  String get _status => switch (radio.status) {
        RadioStatus.connecting => radio.retrying
            ? 'Bağlantı koptu, yeniden deneniyor...'
            : 'Bağlanılıyor...',
        RadioStatus.playing => 'Oynatılıyor',
        RadioStatus.paused => 'Duraklatıldı',
        RadioStatus.failed =>
          'Bu radyo şu an açılamıyor. Başka bir radyo dene.',
      };

  Widget _button(String tip, IconData icon, VoidCallback? onTap,
          {bool main = false}) =>
      IconButton(
        style: tvIconStyle,
        tooltip: tr(tip),
        iconSize: tall ? (main ? 60 : 48) : (main ? 44 : 34),
        icon: Icon(icon),
        onPressed: onTap,
      );

  @override
  Widget build(BuildContext context) {
    final s = radio.current;
    if (s == null) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Text('Dinlemek için bir yayın seç',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.white70)),
      );
    }
    final stopped = radio.status == RadioStatus.paused ||
        radio.status == RadioStatus.failed;
    final info = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          tall ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(s.name,
            translate: false,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
        Text(_status,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14)),
      ],
    );
    final buttons = Row(
      mainAxisSize: tall ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _button('Önceki yayın', Icons.skip_previous_rounded,
            radio.canSkip ? radio.previous : null),
        _button(
            stopped ? 'Oynat' : 'Duraklat',
            stopped ? Icons.play_arrow_rounded : Icons.pause_rounded,
            radio.toggle,
            main: true),
        _button('Sonraki yayın', Icons.skip_next_rounded,
            radio.canSkip ? radio.next : null),
      ],
    );
    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
          gradient: SfColors.brand, borderRadius: BorderRadius.circular(20)),
      child: tall
          ? Column(mainAxisSize: MainAxisSize.min, children: [info, buttons])
          : Row(children: [Expanded(child: info), buttons]),
    );
  }
}
