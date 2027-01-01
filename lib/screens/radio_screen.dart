import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../services/radio.dart';
import '../state/iptv_controller.dart';
import '../state/radio_controller.dart';
import '../theme.dart';
import '../widgets/focus_card.dart';
import '../widgets/radio_bar.dart';
import '../widgets/tv_field.dart';

/// Radyo: Türkiye'den ve dünyadan, internetten ücretsiz yayın yapan radyolar.
class RadioScreen extends StatefulWidget {
  const RadioScreen({super.key});

  @override
  State<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends State<RadioScreen> {
  final _query = TextEditingController();
  late final RadioController _radio;
  bool _started = false;

  /// Seçili ülke; null ise bütün dünya.
  String? _country = 'TR';
  bool _favorites = false;
  final _items = <RadioStation>[];

  /// Listelenen arama; sonraki sayfalar da bununla istenir.
  String _searched = '';
  int _page = 0;
  bool _more = false;
  bool _busy = false;
  bool _failed = false;

  /// Geç gelen eski aramanın sonuçları yok sayılır.
  int _request = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _radio = IptvScope.of(context).radio;
    _load(reset: true);
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _load({required bool reset}) async {
    final id = ++_request;
    setState(() {
      _busy = true;
      _failed = false;
      _favorites = false;
      if (reset) {
        _searched = _query.text;
        _items.clear();
        _page = 0;
        _more = false;
      }
    });
    try {
      final (found, more) = await _radio.directory
          .search(text: _searched, country: _country, page: _page);
      if (!mounted || id != _request) return;
      final known = {for (final s in _items) s.id};
      setState(() {
        _page++;
        _items.addAll(found.where((s) => known.add(s.id)));
        _more = more;
        _busy = false;
      });
    } catch (_) {
      if (!mounted || id != _request) return;
      setState(() {
        _failed = true;
        _busy = false;
      });
    }
  }

  void _choose(String? country) {
    _country = country;
    _load(reset: true);
  }

  Future<void> _pickCountry() async {
    final code = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        backgroundColor: SfColors.surface,
        title: const Text('Ülke seç'),
        children: [
          for (final e in radioCountries.entries)
            ListTile(
              autofocus: e.key == (_country ?? 'TR'),
              title: Text(e.value, translate: false),
              onTap: () => Navigator.pop(context, e.key),
            ),
        ],
      ),
    );
    if (code != null && mounted) _choose(code);
  }

  Widget _chip(String label, bool selected, VoidCallback onTap,
          {bool translate = true}) =>
      ChoiceChip(
        label: Text(label, translate: translate),
        selected: selected,
        onSelected: (_) => onTap(),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Radyo')),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: RadioBar(radio: _radio),
          ),
        ),
        body: GradientBackground(
          child: ListenableBuilder(
              listenable: _radio, builder: (context, _) => _content()),
        ),
      );

  Widget _content() {
    final items = _favorites ? _radio.favorites : _items;
    final other = _country != null && _country != 'TR';
    return CustomScrollView(slivers: [
      SliverPadding(
        padding: const EdgeInsets.all(12),
        sliver: SliverList.list(children: [
          TvField(
            label: 'Radyo ara',
            autofocus: true,
            builder: (context, node) => TextField(
              controller: _query,
              focusNode: node,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _load(reset: true),
              decoration: InputDecoration(
                  labelText: tr('Radyo adı'),
                  prefixIcon: const Icon(Icons.search_rounded)),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _chip('Türkiye', !_favorites && _country == 'TR',
                () => _choose('TR'),
                translate: false),
            _chip('Bütün dünya', !_favorites && _country == null,
                () => _choose(null)),
            if (other)
              _chip(radioCountries[_country]!, !_favorites,
                  () => _choose(_country),
                  translate: false),
            _chip('Ülke seç', false, _pickCountry),
            _chip('Favoriler', _favorites, () {
              // Süren aramanın sonucu favorilerin yerine geçmesin.
              setState(() => _favorites = true);
            }),
          ]),
        ]),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 420, mainAxisExtent: 88),
          itemCount: items.length,
          itemBuilder: (context, i) => _StationCard(
              key: ValueKey(items[i].id), radio: _radio, station: items[i]),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            if (_favorites && items.isEmpty)
              const Text(
                  'Henüz favori radyon yok. Radyonun yanındaki yıldıza bas.',
                  textAlign: TextAlign.center),
            if (!_favorites) ...[
              if (_busy) const CircularProgressIndicator(),
              if (_failed) ...[
                const Text(
                    'Radyolar alınamadı. İnternetini denetleyip yeniden dene.',
                    textAlign: TextAlign.center),
                const SizedBox(height: 10),
                FilledButton(
                    onPressed: () => _load(reset: _items.isEmpty),
                    child: const Text('Tekrar dene')),
              ],
              if (!_busy && !_failed && _items.isEmpty)
                const Text('Radyo bulunamadı.', textAlign: TextAlign.center),
              if (!_busy && !_failed && _more)
                FilledButton.tonal(
                    onPressed: () => _load(reset: false),
                    child: const Text('Daha fazla göster')),
            ],
            const SizedBox(height: 16),
            const Text(
                'Radyo listesi radio-browser.info açık dizininden gelir. Yayınlar radyoların kendi ücretsiz internet yayınlarıdır.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.white60)),
          ]),
        ),
      ),
    ]);
  }
}

class _StationCard extends StatelessWidget {
  final RadioController radio;
  final RadioStation station;
  const _StationCard({super.key, required this.radio, required this.station});

  @override
  Widget build(BuildContext context) {
    final s = station;
    final active = radio.current?.id == s.id;
    final favorite = radio.isFavorite(s);
    const blank = ColoredBox(
      color: SfColors.surface,
      child: Center(child: Icon(Icons.radio_rounded, color: Colors.white54)),
    );
    return FocusCard(
      selected: active,
      margin: const EdgeInsets.all(4),
      onTap: () {
        if (!active || radio.status == RadioStatus.failed) {
          radio.play(s);
        } else if (radio.status == RadioStatus.playing) {
          radio.stop();
        }
        // Bağlanırken yeniden basmak açılışı kesmez.
      },
      onLongPress: () => radio.toggleFavorite(s),
      builder: (context, _) => Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 52,
            height: 52,
            child: s.logo == null
                ? blank
                : Image.network(s.logo!,
                    fit: BoxFit.contain,
                    cacheWidth: 150,
                    errorBuilder: (_, __, ___) => blank),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(s.name,
                  translate: false,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700)),
              Text(s.details,
                  translate: false,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.white70)),
            ],
          ),
        ),
        IconButton(
          style: tvIconStyle,
          tooltip: tr(favorite ? 'Favorilerden çıkar' : 'Favorilere ekle'),
          icon: Icon(favorite ? Icons.star_rounded : Icons.star_border_rounded,
              color: favorite ? SfColors.yellow : null),
          onPressed: () => radio.toggleFavorite(s),
        ),
      ]),
    );
  }
}
