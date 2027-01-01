import 'package:flutter/material.dart' hide Text;
import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../services/free_movies.dart';
import '../theme.dart';
import '../widgets/focus_card.dart';
import '../widgets/tv_field.dart';
import 'fullscreen_player.dart';

/// SEÇ İZLE: IPTV listesinden bağımsız film arama. Eski filmler ücretsiz ve
/// yasal bir arşivden uygulamada oynar; yeni film ve diziler resmî
/// platformlarda aranır.
class PickWatchScreen extends StatefulWidget {
  final FreeMovies movies;
  const PickWatchScreen({super.key, this.movies = const FreeMovies()});

  @override
  State<PickWatchScreen> createState() => _PickWatchScreenState();
}

class _PickWatchScreenState extends State<PickWatchScreen> {
  final _query = TextEditingController();
  FilmPeriod _period = filmPeriods.first;
  final _items = <FreeMovie>[];

  /// Listelenen arama; sonraki sayfalar da bununla istenir.
  String _searched = '';
  int _page = 0;
  bool _more = false;
  bool _busy = false;
  String? _error;

  /// Geç gelen eski aramanın sonuçları yok sayılır.
  int _request = 0;
  bool _opening = false;

  @override
  void initState() {
    super.initState();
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
      _error = null;
      if (reset) {
        _searched = _query.text;
        _items.clear();
        _page = 0;
        _more = false;
      }
    });
    try {
      final found = await widget.movies
          .search(_searched, period: _period, page: _page + 1);
      if (!mounted || id != _request) return;
      setState(() {
        _page++;
        _items.addAll(found);
        _more = found.length == FreeMovies.pageSize;
        _busy = false;
      });
    } catch (_) {
      if (!mounted || id != _request) return;
      setState(() {
        _error = 'Filmler alınamadı. İnternetini denetleyip yeniden dene.';
        _busy = false;
      });
    }
  }

  void _say(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  Future<void> _play(FreeMovie movie) async {
    if (_opening) return;
    _opening = true;
    try {
      final uri = await widget.movies.streamFor(movie);
      if (!mounted) return;
      if (uri == null) {
        _say('Bu filmin oynatılabilir dosyası bulunamadı.');
        return;
      }
      await FullscreenPlayer.openVod(context,
          item: MediaItem(
            id: 'arsiv:${movie.id}',
            name: movie.label,
            url: '$uri',
            logo: movie.image,
            group: 'SEÇ İZLE',
            type: ContentType.movie,
          ));
    } catch (_) {
      if (mounted) {
        _say('Filmler alınamadı. İnternetini denetleyip yeniden dene.');
      }
    } finally {
      _opening = false;
    }
  }

  Future<void> _open(WatchPlatform platform) async {
    var ok = false;
    try {
      ok = await launchUrl(platform.link(_query.text.trim()),
          mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok && mounted) {
      _say(
          'Bu cihazda bağlantıyı açacak bir uygulama yok. Telefonundan deneyebilirsin.');
    }
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 18, 8, 6),
        child: Text(text,
            style: const TextStyle(
                color: SfColors.yellow,
                fontSize: 18,
                fontWeight: FontWeight.w800)),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('SEÇ İZLE')),
        body: GradientBackground(
          child: CustomScrollView(slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              sliver: SliverList.list(children: [
                TvField(
                  label: 'Film ara',
                  autofocus: true,
                  builder: (context, node) => TextField(
                    controller: _query,
                    focusNode: node,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _load(reset: true),
                    decoration: InputDecoration(
                        labelText: tr('Film ya da dizi adı'),
                        prefixIcon: const Icon(Icons.search_rounded)),
                  ),
                ),
                _title('Yeni film ve dizileri resmî platformlarda ara'),
                for (final free in const [true, false]) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
                    child: Text(free ? 'Ücretsiz içeriği olanlar' : 'Üyelikle',
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                  Wrap(spacing: 10, runSpacing: 10, children: [
                    for (final p in watchPlatforms.where((p) => p.free == free))
                      OutlinedButton.icon(
                        onPressed: () => _open(p),
                        icon: const Icon(Icons.open_in_new_rounded, size: 18),
                        label: Text(p.name),
                      ),
                  ]),
                ],
                const Padding(
                  padding: EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: Text(
                      'Platformlar kendi uygulamasında ya da tarayıcıda açılır. Yazdığın ad JustWatch, YouTube, Netflix ve Prime Video\'da doğrudan aranır; diğerlerinde ana sayfa açılır.',
                      style: TextStyle(fontSize: 13, color: Colors.white70)),
                ),
                _title('Ücretsiz izle'),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final p in filmPeriods)
                    ChoiceChip(
                      label: Text(p.label),
                      selected: p == _period,
                      onSelected: (_) {
                        _period = p;
                        _load(reset: true);
                      },
                    ),
                ]),
                const SizedBox(height: 8),
              ]),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200, mainAxisExtent: 250),
                itemCount: _items.length,
                itemBuilder: (context, i) => _MovieCard(
                    movie: _items[i], onTap: () => _play(_items[i])),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  if (_busy) const CircularProgressIndicator(),
                  if (_error != null) ...[
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 10),
                    FilledButton(
                        onPressed: () => _load(reset: _items.isEmpty),
                        child: const Text('Tekrar dene')),
                  ],
                  if (!_busy && _error == null && _items.isEmpty)
                    const Text(
                        'Film bulunamadı. Özgün adıyla aramayı dene.',
                        textAlign: TextAlign.center),
                  if (!_busy && _error == null && _more)
                    FilledButton.tonal(
                        onPressed: () => _load(reset: false),
                        child: const Text('Daha fazla göster')),
                  const SizedBox(height: 16),
                  const Text(
                      'Bu filmler Internet Archive\'dan gelir ve açık lisanslı ya da telifsiz olarak işaretlenmiştir.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Colors.white60)),
                ]),
              ),
            ),
          ]),
        ),
      );
}

class _MovieCard extends StatelessWidget {
  final FreeMovie movie;
  final VoidCallback onTap;
  const _MovieCard({required this.movie, required this.onTap});

  @override
  Widget build(BuildContext context) => FocusCard(
        padding: const EdgeInsets.all(8),
        margin: const EdgeInsets.all(5),
        onTap: onTap,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  movie.image,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  cacheWidth: 300,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: SfColors.surface,
                    child: Center(
                        child: Icon(Icons.movie_rounded,
                            size: 46, color: Colors.white38)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 38,
              child: Text(movie.label,
                  translate: false,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
}
