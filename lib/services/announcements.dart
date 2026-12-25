import 'dart:convert';

import 'package:http/http.dart' as http;

enum AnnouncementKind { info, news, warning }

/// Ana sayfada gösterilen duyuru.
class Announcement {
  final String id;
  final String title;
  final String message;
  final AnnouncementKind kind;
  final DateTime? start;

  /// Bu andan sonra gösterilmez.
  final DateTime? end;
  final Uri? link;

  /// Diğer dillerdeki başlık ve mesaj (dil kodu -> metinler).
  final Map<String, ({String title, String message})> translations;

  const Announcement({
    required this.id,
    this.title = '',
    this.message = '',
    this.kind = AnnouncementKind.info,
    this.start,
    this.end,
    this.link,
    this.translations = const {},
  });

  bool isActive(DateTime now) =>
      (start == null || !now.isBefore(start!)) &&
      (end == null || now.isBefore(end!));

  /// Seçilen dildeki metin. Çevirisi yoksa İngilizcesi, o da yoksa aslı.
  ({String title, String message}) textFor(String language) {
    final original = (title: title, message: message);
    if (language == 'tr') return original;
    return translations[language] ?? translations['en'] ?? original;
  }

  static Map<String, ({String title, String message})> _translations(
      dynamic j) {
    if (j is! Map) return const {};
    return {
      for (final e in j.entries)
        if (e.value case final Map m)
          '${e.key}': (
            title: '${m['baslik'] ?? ''}'.trim(),
            message: '${m['mesaj'] ?? ''}'.trim()
          )
    }..removeWhere((_, t) => t.title.isEmpty && t.message.isEmpty);
  }

  static Announcement? fromJson(dynamic j) {
    if (j is! Map) return null;
    String text(String k) => '${j[k] ?? ''}'.trim();
    final title = text('baslik'), message = text('mesaj');
    if (title.isEmpty && message.isEmpty) return null;
    final end = text('bitis');
    var until = DateTime.tryParse(end);
    // Yalnızca gün yazıldıysa o günün sonuna kadar göster.
    if (until != null && end.length <= 10) {
      until = DateTime(until.year, until.month, until.day + 1);
    }
    final link = Uri.tryParse(text('baglanti'));
    final id = text('id');
    return Announcement(
      id: id.isEmpty ? '$title|$message' : id,
      title: title,
      message: message,
      kind: switch (text('tur')) {
        'uyari' => AnnouncementKind.warning,
        'yenilik' => AnnouncementKind.news,
        _ => AnnouncementKind.info,
      },
      start: DateTime.tryParse(text('baslangic')),
      end: until,
      link: link != null && link.isScheme('https') && link.host.isNotEmpty
          ? link
          : null,
      translations: _translations(j['ceviriler']),
    );
  }

  static List<Announcement> parse(String body) {
    final j = jsonDecode(body);
    final list = j is Map ? j['duyurular'] : null;
    return [
      if (list is List)
        for (final e in list)
          if (fromJson(e) case final a?) a
    ];
  }
}

/// Duyuruları projenin GitHub'daki duyurular.json dosyasından okur.
class AnnouncementService {
  static const url =
      'https://raw.githubusercontent.com/sf060-lang/SFBETA/main/duyurular.json';

  final http.Client _http;
  AnnouncementService({http.Client? client}) : _http = client ?? http.Client();

  Future<List<Announcement>> fetch() async {
    final res =
        await _http.get(Uri.parse(url)).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('Duyurular alınamadı (${res.statusCode})');
    }
    return Announcement.parse(utf8.decode(res.bodyBytes));
  }
}
