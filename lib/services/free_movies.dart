import 'dart:convert';

import 'package:http/http.dart' as http;

/// Ücretsiz ve yasal olarak izlenebilen bir film.
class FreeMovie {
  final String id;
  final String title;
  final String? year;
  const FreeMovie(this.id, this.title, this.year);

  String get image => 'https://archive.org/services/img/$id';
  String get label => year == null ? title : '$title ($year)';
}

/// Yapım yılı aralığı.
class FilmPeriod {
  final String label;
  final int? from;
  final int? to;
  const FilmPeriod(this.label, [this.from, this.to]);
}

const filmPeriods = [
  FilmPeriod('Tümü'),
  FilmPeriod('Sessiz dönem', 1890, 1929),
  FilmPeriod('1930-1949', 1930, 1949),
  FilmPeriod('1950-1969', 1950, 1969),
  FilmPeriod('1970 +', 1970, 2100),
];

/// Yeni film ve diziler için resmî platformlar. Uygulama yalnızca arama
/// sayfasını açar; içeriği platformun kendisi sunar.
class WatchPlatform {
  final String name;
  final String Function(String query)? _search;
  final String home;

  /// Üyelik ücreti olmadan izlenebilen içeriği var mı?
  final bool free;
  const WatchPlatform(this.name, this.home,
      {String Function(String query)? search, this.free = false})
      : _search = search;

  /// Arama sayfası; arama metni yoksa ya da platform dışarıdan aramayı
  /// desteklemiyorsa ana sayfa.
  Uri link(String query) => Uri.parse(query.isEmpty || _search == null
      ? home
      : _search(Uri.encodeQueryComponent(query)));
}

String _justWatch(String q) => 'https://www.justwatch.com/tr/arama?q=$q';
String _youtube(String q) => 'https://www.youtube.com/results?search_query=$q';
String _netflix(String q) => 'https://www.netflix.com/search?q=$q';
String _prime(String q) => 'https://www.primevideo.com/search?phrase=$q';

const watchPlatforms = [
  WatchPlatform('Nerede izlenir? (JustWatch)', 'https://www.justwatch.com/tr',
      search: _justWatch, free: true),
  WatchPlatform('YouTube', 'https://www.youtube.com',
      search: _youtube, free: true),
  WatchPlatform('tabii', 'https://www.tabii.com', free: true),
  WatchPlatform('puhutv', 'https://puhutv.com', free: true),
  WatchPlatform('Netflix', 'https://www.netflix.com', search: _netflix),
  WatchPlatform('Prime Video', 'https://www.primevideo.com', search: _prime),
  WatchPlatform('Disney+', 'https://www.disneyplus.com'),
  WatchPlatform('GAİN', 'https://www.gain.tv'),
  WatchPlatform('Exxen', 'https://www.exxen.com'),
  WatchPlatform('MUBI', 'https://mubi.com'),
  WatchPlatform('TV+', 'https://tvplus.com.tr'),
];

/// Internet Archive'ın uzun metrajlı film koleksiyonunda arama yapar.
///
/// Yalnızca açık lisanslı (Creative Commons) ya da telifsiz (public domain)
/// olarak işaretlenmiş filmler istenir; lisansı belirsiz olanlar gösterilmez.
class FreeMovies {
  static const pageSize = 40;
  final http.Client? client;
  const FreeMovies({this.client});

  Future<Map<String, dynamic>> _json(Uri uri) async {
    final c = client ?? http.Client();
    try {
      final r = await c.get(uri).timeout(const Duration(seconds: 25));
      if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
      return jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    } finally {
      if (client == null) c.close();
    }
  }

  static String queryFor(String text, FilmPeriod period) {
    // Arama dilinin özel işaretleri kullanıcı metninden çıkarılır.
    final words = text
        .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
        // Büyük harfli AND, OR ve NOT arama dilinde özel anlam taşır.
        .toLowerCase()
        .trim();
    return [
      'collection:(feature_films)',
      'mediatype:(movies)',
      'licenseurl:(*publicdomain* OR *creativecommons*)',
      if (words.isNotEmpty) 'title:($words)',
      if (period.from != null) 'year:[${period.from} TO ${period.to}]',
    ].join(' AND ');
  }

  Future<List<FreeMovie>> search(String text,
      {FilmPeriod period = const FilmPeriod('Tümü'), int page = 1}) async {
    final data = await _json(Uri.https('archive.org', '/advancedsearch.php', {
      'q': queryFor(text, period),
      'fl[]': ['identifier', 'title', 'year'],
      'sort[]': 'downloads desc',
      'rows': '$pageSize',
      'page': '$page',
      'output': 'json',
    }));
    final docs = (data['response'] as Map?)?['docs'];
    return [
      for (final d in docs is List ? docs : const [])
        if (d is Map && d['identifier'] is String)
          FreeMovie(
              d['identifier'] as String,
              _text(d['title']) ?? d['identifier'] as String,
              _text(d['year']))
    ];
  }

  static String? _text(Object? v) {
    final s = '${v is List ? (v.isEmpty ? '' : v.first) : v ?? ''}'.trim();
    return s.isEmpty ? null : s;
  }

  /// Filmin oynatılacak dosyasının adresi; uygun dosya yoksa null.
  Future<Uri?> streamFor(FreeMovie movie) async {
    final data =
        await _json(Uri.https('archive.org', '/metadata/${movie.id}'));
    final files = data['files'];
    String? best;
    var bestSize = -1;
    for (final f in files is List ? files : const []) {
      final name = f is Map ? f['name'] : null;
      if (name is! String || !name.toLowerCase().endsWith('.mp4')) continue;
      if ((f as Map)['private'] == 'true') continue;
      final size = int.tryParse('${f['size'] ?? ''}') ?? 0;
      // Çok büyük dosyalar yavaş bağlantıda takılır.
      if (size > 4000000000) continue;
      if (size > bestSize) {
        best = name;
        bestSize = size;
      }
    }
    if (best == null) return null;
    return Uri(
        scheme: 'https',
        host: 'archive.org',
        pathSegments: ['download', movie.id, ...best.split('/')]);
  }
}
