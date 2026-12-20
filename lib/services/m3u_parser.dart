import '../models/models.dart';

/// M3U / M3U8 oynatma listesi ayrıştırıcısı.
///
/// Desteklenenler: #EXTM3U başlığındaki url-tvg / x-tvg-url, #EXTINF içindeki
/// tvg-id, tvg-name, tvg-logo, group-title öznitelikleri, #EXTGRP satırı.
class M3uParseResult {
  final List<MediaItem> items;
  final String? epgUrl;
  const M3uParseResult(this.items, this.epgUrl);
}

class M3uParser {
  static final _attr = RegExp(r'([a-zA-Z0-9_-]+)="([^"]*)"');

  static M3uParseResult parse(String content) {
    final lines = content
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .split('\n');
    final items = <MediaItem>[];
    String? epgUrl;

    Map<String, String> attrs = {};
    String? title;
    String? extGroup;
    var index = 0;

    for (var raw in lines) {
      final line = raw.trim();
      if (line.isEmpty) continue;

      if (line.startsWith('#EXTM3U')) {
        final a = _readAttrs(line);
        epgUrl = a['url-tvg'] ?? a['x-tvg-url'];
        if (epgUrl != null && epgUrl.contains(',')) {
          epgUrl = epgUrl.split(',').first.trim();
        }
        continue;
      }
      if (line.startsWith('#EXTINF')) {
        attrs = _readAttrs(line);
        title = _readTitle(line);
        continue;
      }
      if (line.startsWith('#EXTGRP:')) {
        extGroup = line.substring(8).trim();
        continue;
      }
      if (line.startsWith('#')) continue; // diğer etiketler (#EXTVLCOPT vb.)

      // Bu satır bir yayın adresi.
      if (title == null && attrs.isEmpty) {
        // #EXTINF olmadan gelen çıplak adres.
        title = line.split('/').last;
      }
      final group = (attrs['group-title']?.isNotEmpty ?? false)
          ? attrs['group-title']!
          : (extGroup ?? 'Diğer');
      final name = (title?.isNotEmpty ?? false)
          ? title!
          : (attrs['tvg-name'] ?? 'Kanal ${index + 1}');
      final logo = attrs['tvg-logo'];
      final tvgId = attrs['tvg-id'];

      items.add(MediaItem(
        id: (tvgId?.isNotEmpty ?? false) ? '$tvgId|$line' : line,
        name: name,
        url: line,
        logo: (logo?.isNotEmpty ?? false) ? logo : null,
        group: group,
        type: detectType(line, group),
        epgId: (tvgId?.isNotEmpty ?? false) ? tvgId : null,
      ));
      index++;
      attrs = {};
      title = null;
      extGroup = null;
    }
    return M3uParseResult(items, epgUrl);
  }

  static Map<String, String> _readAttrs(String line) {
    final map = <String, String>{};
    for (final m in _attr.allMatches(line)) {
      map[m.group(1)!.toLowerCase()] = m.group(2)!.trim();
    }
    return map;
  }

  /// #EXTINF satırında tırnak dışındaki ilk virgülden sonrası başlıktır.
  static String _readTitle(String line) {
    var inQuote = false;
    for (var i = 0; i < line.length; i++) {
      final c = line[i];
      if (c == '"') inQuote = !inQuote;
      if (c == ',' && !inQuote) return line.substring(i + 1).trim();
    }
    return '';
  }

  /// Adres ve grup adına göre içerik türünü tahmin eder.
  static ContentType detectType(String url, String group) {
    final u = url.toLowerCase();
    if (u.contains('/series/')) return ContentType.series;
    if (u.contains('/movie/')) return ContentType.movie;
    final g = group.toLowerCase();
    const seriesWords = ['dizi', 'series', 'serie', 'season', 'sezon'];
    const movieWords = ['film', 'movie', 'vod', 'sinema', 'cinema'];
    if (seriesWords.any(g.contains)) return ContentType.series;
    if (movieWords.any(g.contains)) return ContentType.movie;
    final path = Uri.tryParse(u)?.path ?? u;
    if (path.endsWith('.mp4') ||
        path.endsWith('.mkv') ||
        path.endsWith('.avi')) {
      return ContentType.movie;
    }
    return ContentType.live;
  }
}
