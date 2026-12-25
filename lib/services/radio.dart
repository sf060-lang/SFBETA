import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/models.dart';

/// İnternetten ücretsiz yayın yapan bir radyo.
class RadioStation {
  final String id;
  final String name;
  final String url;
  final String? logo;

  /// İki harfli ülke kodu (TR); bilinmiyorsa boş.
  final String country;
  final String tags;
  final int bitrate;

  /// Yayının istediği HTTP başlıkları (IPTV kanalları için).
  final Map<String, String> headers;

  /// Yalnızca sesi dinlenen bir TV kanalı mı?
  final bool channel;

  const RadioStation({
    required this.id,
    required this.name,
    required this.url,
    this.logo,
    this.country = '',
    this.tags = '',
    this.bitrate = 0,
    this.headers = const {},
  }) : channel = false;

  /// TV kanalı; yalnızca sesi çalınır. Radyo favorilerine kaydedilmez, çünkü
  /// adresi abonelik bilgisi içerir.
  RadioStation.fromChannel(MediaItem item, {required String userAgent})
      : id = item.favKey,
        name = item.name,
        url = item.url,
        logo = item.logo,
        country = '',
        tags = item.group,
        bitrate = 0,
        headers = {'User-Agent': userAgent, ...item.headers},
        channel = true;

  /// Radio Browser kaydını ya da cihazda saklanan favoriyi okur; oynatılacak
  /// adresi olmayan kayıtlar null döner.
  static RadioStation? fromJson(dynamic j) {
    if (j is! Map) return null;
    String text(String k) => '${j[k] ?? ''}'.trim();
    bool web(String s) {
      final u = Uri.tryParse(s);
      return u != null &&
          (u.isScheme('http') || u.isScheme('https')) &&
          u.host.isNotEmpty;
    }

    final id = text('stationuuid'), name = text('name');
    final url = [text('url_resolved'), text('url')].where(web).firstOrNull;
    if (id.isEmpty || name.isEmpty || url == null) return null;
    final logo = text('favicon');
    return RadioStation(
      id: id,
      name: name,
      url: url,
      logo: web(logo) ? logo : null,
      country: text('countrycode').toUpperCase(),
      tags: text('tags')
          .split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .take(3)
          .join(', '),
      bitrate: int.tryParse(text('bitrate')) ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'stationuuid': id,
        'name': name,
        'url_resolved': url,
        'favicon': logo,
        'countrycode': country,
        'tags': tags,
        'bitrate': bitrate,
      };

  /// Adın altındaki bilgi: ülke, tür ve kalite.
  String get details => [
        if (country.isNotEmpty) radioCountries[country] ?? country,
        if (tags.isNotEmpty) tags,
        if (bitrate > 0) '$bitrate kbps',
      ].join(' · ');
}

/// Ülkelerin kendi dillerindeki adları; bu yüzden çevrilmez.
const radioCountries = <String, String>{
  'TR': 'Türkiye',
  'AZ': 'Azərbaycan',
  'CY': 'Kıbrıs / Κύπρος',
  'DE': 'Deutschland',
  'AT': 'Österreich',
  'CH': 'Schweiz / Suisse',
  'FR': 'France',
  'BE': 'België / Belgique',
  'NL': 'Nederland',
  'GB': 'United Kingdom',
  'IE': 'Ireland',
  'US': 'United States',
  'CA': 'Canada',
  'AU': 'Australia',
  'ES': 'España',
  'PT': 'Portugal',
  'IT': 'Italia',
  'GR': 'Ελλάδα',
  'BG': 'България',
  'RO': 'România',
  'AL': 'Shqipëria',
  'XK': 'Kosova',
  'MK': 'Северна Македонија',
  'BA': 'Bosna i Hercegovina',
  'RS': 'Srbija',
  'HR': 'Hrvatska',
  'PL': 'Polska',
  'CZ': 'Česko',
  'HU': 'Magyarország',
  'SE': 'Sverige',
  'NO': 'Norge',
  'DK': 'Danmark',
  'FI': 'Suomi',
  'RU': 'Россия',
  'UA': 'Україна',
  'KZ': 'Қазақстан',
  'UZ': 'Oʻzbekiston',
  'GE': 'საქართველო',
  'SA': 'السعودية',
  'AE': 'الإمارات',
  'EG': 'مصر',
  'IQ': 'العراق',
  'SY': 'سوريا',
  'LB': 'لبنان',
  'JO': 'الأردن',
  'PS': 'فلسطين',
  'QA': 'قطر',
  'KW': 'الكويت',
  'MA': 'المغرب',
  'DZ': 'الجزائر',
  'TN': 'تونس',
  'LY': 'ليبيا',
  'IR': 'ایران',
  'PK': 'پاکستان',
  'IN': 'India',
  'JP': '日本',
  'KR': '대한민국',
  'CN': '中国',
  'BR': 'Brasil',
  'AR': 'Argentina',
  'MX': 'México',
  'ZA': 'South Africa',
};

/// Ücretsiz radyoların açık dizini: radio-browser.info.
class RadioDirectory {
  static const pageSize = 60;
  static const _agent = {'User-Agent': 'SFBETA/1.0'};

  /// Aynı verinin kopyaları; biri yanıt vermezse sıradaki denenir.
  static const hosts = [
    'de1.api.radio-browser.info',
    'fi1.api.radio-browser.info',
    'all.api.radio-browser.info',
  ];

  final http.Client _http;
  int _host = 0;
  RadioDirectory({http.Client? client}) : _http = client ?? http.Client();

  Future<dynamic> _json(String path, [Map<String, String>? query]) async {
    Object? last;
    for (var i = 0; i < hosts.length; i++) {
      final host = hosts[_host];
      try {
        final r = await _http
            .get(Uri.https(host, path, query), headers: _agent)
            .timeout(const Duration(seconds: 12));
        if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
        return jsonDecode(utf8.decode(r.bodyBytes));
      } catch (e) {
        last = e;
        _host = (_host + 1) % hosts.length;
      }
    }
    throw last!;
  }

  /// En çok dinlenenden başlayarak radyolar. [country] null ise bütün dünya.
  /// Dönen ikinci değer, sonraki sayfa olup olmadığıdır.
  Future<(List<RadioStation>, bool)> search(
      {String text = '', String? country, int page = 0}) async {
    final data = await _json('/json/stations/search', {
      if (text.trim().isNotEmpty) 'name': text.trim(),
      if (country != null) 'countrycode': country,
      'hidebroken': 'true',
      'order': 'clickcount',
      'reverse': 'true',
      'limit': '$pageSize',
      'offset': '${page * pageSize}',
    });
    final list = data is List ? data : const [];
    return (
      [
        for (final e in list)
          if (RadioStation.fromJson(e) case final s?) s
      ],
      list.length == pageSize
    );
  }

  /// Dizin, dinlenme sayısını uygulamaların bildirmesini ister.
  Future<void> countClick(RadioStation s) async {
    try {
      await _json('/json/url/${Uri.encodeComponent(s.id)}');
    } catch (_) {}
  }
}
