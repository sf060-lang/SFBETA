import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// Ekranda bir süre görünen altyazı satırı.
class SubtitleCue {
  final Duration start;
  final Duration end;
  final String text;
  const SubtitleCue(this.start, this.end, this.text);
}

final _timing = RegExp(
    r'(?:(\d+):)?(\d{1,2}):(\d{1,2})[,.](\d{1,3})\s*-->\s*(?:(\d+):)?(\d{1,2}):(\d{1,2})[,.](\d{1,3})');

Duration _time(RegExpMatch m, int i) => Duration(
      hours: int.parse(m.group(i) ?? '0'),
      minutes: int.parse(m.group(i + 1)!),
      seconds: int.parse(m.group(i + 2)!),
      milliseconds: int.parse(m.group(i + 3)!.padRight(3, '0')),
    );

/// SRT ve WebVTT altyazılarını okur; başlangıç zamanına göre sıralı döner.
List<SubtitleCue> parseSubtitles(String source) {
  final cues = <SubtitleCue>[];
  final text = source.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  for (final block in text.split(RegExp(r'\n[ \t]*\n'))) {
    final lines = block.split('\n');
    final at = lines.indexWhere(_timing.hasMatch);
    if (at < 0) continue;
    final m = _timing.firstMatch(lines[at])!;
    final body = lines
        .skip(at + 1)
        .join('\n')
        // Biçim etiketleri: <i>, {\an8} vb.
        .replaceAll(RegExp(r'<[^>]*>|\{\\[^}]*\}'), '')
        .trim();
    final start = _time(m, 1);
    final end = _time(m, 5);
    if (body.isNotEmpty && end > start) {
      cues.add(SubtitleCue(start, end, body));
    }
  }
  cues.sort((a, b) => a.start.compareTo(b.start));
  return cues;
}

/// [position] anında görünmesi gereken altyazı.
String? subtitleAt(List<SubtitleCue> cues, Duration position) {
  final now = [
    for (final c in cues)
      if (c.start <= position && position < c.end) c.text
  ];
  return now.isEmpty ? null : now.join('\n');
}

/// Film ve dizi adından altyazı aramasına uygun ad: ülke öneki, kalite ve
/// yıl bilgisi çıkarılır.
String subtitleQuery(String title) {
  var s = title
      .replaceFirst(RegExp(r'^\s*[\[(|]?\s*[A-Z]{2,3}\s*[\])|:]+\s*'), '')
      .replaceAll(RegExp(r'\[[^\]]*\]|\([^)]*\)'), ' ')
      .replaceAll(
          RegExp(
              // \b yalnızca İngilizce harfleri tanır; "Altyazılı" ı ile biter.
              r'\b(4k|uhd|fhd|hd|sd|2160p|1080p|720p|480p|hevc|x26[45]|h26[45]|hdr|dublaj|altyaz[ıi]l[ıi]|dual)(?![\p{L}\p{N}_])',
              caseSensitive: false,
              unicode: true),
          ' ')
      .replaceAll(RegExp(r'[._|]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp(r'[\s-]+$'), '')
      .trim();
  if (s.isEmpty) s = title.trim();
  return s;
}

/// Arama sonucundaki bir altyazı dosyası.
class SubtitleResult {
  final int fileId;
  final String name;
  final String language;
  final int downloads;
  const SubtitleResult(
      {required this.fileId,
      required this.name,
      required this.language,
      required this.downloads});
}

class SubtitleException implements Exception {
  final String message;
  const SubtitleException(this.message);
  @override
  String toString() => message;
}

/// OpenSubtitles.com'dan altyazı arar ve indirir. Anahtar derleme sırasında
/// verilir; yoksa bu özellik uygulamada görünmez.
class SubtitleService {
  static const _builtInKey = String.fromEnvironment('SFBETA_ALTYAZI');
  static const _base = 'https://api.opensubtitles.com/api/v1';

  final String apiKey;
  final http.Client? client;

  /// Bir indirilen altyazı bir daha indirilmesin (günlük sınır var).
  final Directory? cacheDir;

  const SubtitleService(
      {this.apiKey = _builtInKey, this.client, this.cacheDir});

  bool get available => apiKey.isNotEmpty;

  Map<String, String> get _headers => {
        'Api-Key': apiKey,
        'User-Agent': 'SFBETA v1',
        'X-User-Agent': 'SFBETA v1',
        'Accept': 'application/json',
      };

  Future<http.Response> _send(
      Future<http.Response> Function(http.Client c) request) async {
    final c = client ?? http.Client();
    try {
      final r = await request(c).timeout(const Duration(seconds: 20));
      if (r.statusCode == 200) return r;
      throw SubtitleException(switch (r.statusCode) {
        401 || 403 => 'Altyazı servisi erişime izin vermedi (${r.statusCode}).',
        406 => 'Bugünkü altyazı indirme sınırına ulaşıldı. Yarın yeniden dene.',
        429 => 'Çok sık arama yapıldı. Biraz bekleyip yeniden dene.',
        _ => 'Altyazı servisi yanıt vermedi (${r.statusCode}).',
      });
    } on SubtitleException {
      rethrow;
    } catch (_) {
      throw const SubtitleException(
          'Altyazı servisine ulaşılamadı. İnternetini denetle.');
    } finally {
      if (client == null) c.close();
    }
  }

  Future<List<SubtitleResult>> search(String query, String language,
      {int? season, int? episode}) async {
    final uri = Uri.parse('$_base/subtitles').replace(queryParameters: {
      if (episode != null) 'episode_number': '$episode',
      'languages': language,
      'query': query.trim().toLowerCase(),
      if (season != null) 'season_number': '$season',
    });
    final r = await _send((c) => c.get(uri, headers: _headers));
    final data = (jsonDecode(utf8.decode(r.bodyBytes)) as Map)['data'];
    final results = <SubtitleResult>[];
    for (final e in data is List ? data : const []) {
      final a = e is Map ? e['attributes'] : null;
      final files = a is Map ? a['files'] : null;
      if (a is! Map || files is! List || files.isEmpty) continue;
      final file = files.first;
      final id = file is Map ? file['file_id'] : null;
      if (id is! int) continue;
      final details = a['feature_details'];
      final release = '${a['release'] ?? ''}'.trim();
      final movie = details is Map
          ? '${details['movie_name'] ?? details['title'] ?? ''}'.trim()
          : '';
      results.add(SubtitleResult(
        fileId: id,
        name: [
          if (movie.isNotEmpty) movie,
          if (release.isNotEmpty) release,
        ].join('\n'),
        language: '${a['language'] ?? language}',
        downloads: a['download_count'] is int ? a['download_count'] as int : 0,
      ));
    }
    results.sort((a, b) => b.downloads.compareTo(a.downloads));
    return results;
  }

  Future<File?> _cacheFile(int id) async {
    try {
      final dir = cacheDir ??
          Directory('${(await getTemporaryDirectory()).path}/altyazi');
      await dir.create(recursive: true);
      return File('${dir.path}/$id.srt');
    } catch (_) {
      return null;
    }
  }

  Future<List<SubtitleCue>> download(SubtitleResult s) async {
    final cached = await _cacheFile(s.fileId);
    if (cached != null && await cached.exists()) {
      final cues = parseSubtitles(await cached.readAsString());
      if (cues.isNotEmpty) return cues;
    }
    final r = await _send((c) => c.post(Uri.parse('$_base/download'),
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode({'file_id': s.fileId})));
    final link = (jsonDecode(utf8.decode(r.bodyBytes)) as Map)['link'];
    final uri = link is String ? Uri.tryParse(link) : null;
    if (uri == null || !uri.isScheme('https')) {
      throw const SubtitleException('Altyazı indirilemedi.');
    }
    final file = await _send((c) => c.get(uri));
    var text = utf8.decode(file.bodyBytes, allowMalformed: true);
    if (text.startsWith('\uFEFF')) text = text.substring(1);
    final cues = parseSubtitles(text);
    if (cues.isEmpty) {
      throw const SubtitleException('Altyazı dosyası okunamadı.');
    }
    try {
      await cached?.writeAsString(text);
    } catch (_) {}
    return cues;
  }
}
