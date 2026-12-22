import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/models.dart';

/// Xtream Codes API istemcisi (player_api.php).
class XtreamClient {
  final String server;
  final String username;
  final String password;
  final http.Client _http;
  final String? userAgent;

  XtreamClient({
    required String server,
    required this.username,
    required this.password,
    this.userAgent,
    http.Client? client,
  })  : server = normalizeServer(server),
        _http = client ?? http.Client();

  /// Kaynağın Xtream istemcisi. M3U bağlantısı da bir Xtream sunucusunun
  /// get.php adresiyse aynı sunucudan bilgi okunabilir; değilse null döner.
  static XtreamClient? forSource(IptvSource s,
      {String? userAgent, http.Client? client}) {
    if (s.type == SourceType.xtream) {
      return XtreamClient(
          server: s.server!,
          username: s.username!,
          password: s.password!,
          userAgent: userAgent,
          client: client);
    }
    final uri = Uri.tryParse(s.m3uUrl?.trim() ?? '');
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      return null;
    }
    if (uri.host.isEmpty || !uri.path.endsWith('/get.php')) return null;
    final Map<String, String> q;
    try {
      q = uri.queryParameters;
    } catch (_) {
      return null;
    }
    final u = q['username'] ?? '', p = q['password'] ?? '';
    if (u.isEmpty || p.isEmpty) return null;
    final base = uri.path.substring(0, uri.path.length - '/get.php'.length);
    return XtreamClient(
        server: '${uri.origin}$base',
        username: u,
        password: p,
        userAgent: userAgent,
        client: client);
  }

  static String normalizeServer(String s) {
    var v = s.trim();
    if (!v.startsWith('http://') && !v.startsWith('https://')) {
      v = 'http://$v';
    }
    while (v.endsWith('/')) {
      v = v.substring(0, v.length - 1);
    }
    return v;
  }

  String get _u => Uri.encodeComponent(username);
  String get _p => Uri.encodeComponent(password);

  Uri _api([Map<String, String> extra = const {}]) =>
      Uri.parse('$server/player_api.php').replace(queryParameters: {
        'username': username,
        'password': password,
        ...extra,
      });

  String get epgUrl => '$server/xmltv.php?username=$_u&password=$_p';

  Future<dynamic> _get(Map<String, String> params) async {
    final res = await _http
        .get(_api(params),
            headers: userAgent == null ? null : {'User-Agent': userAgent!})
        .timeout(const Duration(seconds: 60));
    if (res.statusCode != 200) {
      throw Exception('Sunucu ${res.statusCode} hatası verdi');
    }
    return jsonDecode(utf8.decode(res.bodyBytes, allowMalformed: true));
  }

  /// Giriş bilgilerini doğrular.
  Future<void> authenticate() async {
    final data = await _get({});
    final info = data is Map ? data['user_info'] : null;
    final auth = info is Map ? info['auth'] : null;
    if (auth != 1 && auth != '1') {
      throw Exception('Kullanıcı adı veya şifre hatalı');
    }
  }

  /// Aboneliğin bitiş tarihi. Sunucu bilgi vermezse null döner.
  Future<AccountInfo?> accountInfo() async {
    final data = await _get({});
    final info = data is Map ? data['user_info'] : null;
    if (info is! Map || !info.containsKey('exp_date')) return null;
    return AccountInfo(
      expiresAt: _expDate(info['exp_date']),
      status: _str(info['status']) ?? '',
    );
  }

  /// Genelde saniye cinsinden zaman damgası, bazı panellerde tarih yazısı.
  static DateTime? _expDate(dynamic v) {
    final s = _str(v)?.trim();
    if (s == null) return null;
    final n = int.tryParse(s);
    if (n == null) return DateTime.tryParse(s);
    return n <= 0
        ? null
        : DateTime.fromMillisecondsSinceEpoch(n * 1000, isUtc: true);
  }

  /// Grupların sunucudaki sırası (listeler okundukça dolar).
  final groupOrder = <ContentType, List<String>>{};

  /// Kanalları sağlayıcının verdiği numaraya göre dizer. Numaralar eksik ya
  /// da tekrarlıysa sunucunun gönderdiği sıra korunur.
  static List<dynamic> _byNumber(List<dynamic> data) {
    final nums = [
      for (final s in data) int.tryParse('${s is Map ? s['num'] : ''}')
    ];
    if (nums.contains(null) || nums.toSet().length != nums.length) return data;
    final order = List.generate(data.length, (i) => i)
      ..sort((a, b) => nums[a]!.compareTo(nums[b]!));
    return [for (final i in order) data[i]];
  }

  Future<Map<String, String>> _categories(
      String action, ContentType type) async {
    final data = await _get({'action': action});
    final map = <String, String>{};
    if (data is List) {
      for (final c in data) {
        map['${c['category_id']}'] = '${c['category_name'] ?? 'Diğer'}';
      }
    }
    groupOrder[type] = map.values.toSet().toList();
    return map;
  }

  Future<List<MediaItem>> liveStreams(
      {LiveFormat format = LiveFormat.ts}) async {
    final cats = await _categories('get_live_categories', ContentType.live);
    final data = await _get({'action': 'get_live_streams'});
    if (data is! List) return [];
    return [
      for (final s in _byNumber(data))
        MediaItem(
          id: '${s['stream_id']}',
          name: '${s['name'] ?? ''}',
          url: '$server/live/$_u/$_p/${s['stream_id']}.${format.name}',
          logo: _str(s['stream_icon']),
          group: cats['${s['category_id']}'] ?? 'Diğer',
          type: ContentType.live,
          epgId: _str(s['epg_channel_id']),
        ),
    ];
  }

  Future<List<MediaItem>> movies() async {
    final cats = await _categories('get_vod_categories', ContentType.movie);
    final data = await _get({'action': 'get_vod_streams'});
    if (data is! List) return [];
    return [
      for (final s in data)
        MediaItem(
          id: '${s['stream_id']}',
          name: '${s['name'] ?? ''}',
          url:
              '$server/movie/$_u/$_p/${s['stream_id']}.${_ext(s['container_extension'])}',
          logo: _str(s['stream_icon']),
          group: cats['${s['category_id']}'] ?? 'Diğer',
          type: ContentType.movie,
        ),
    ];
  }

  Future<List<MediaItem>> series() async {
    final cats = await _categories('get_series_categories', ContentType.series);
    final data = await _get({'action': 'get_series'});
    if (data is! List) return [];
    return [
      for (final s in data)
        MediaItem(
          id: '${s['series_id']}',
          name: '${s['name'] ?? ''}',
          url: '',
          logo: _str(s['cover']),
          group: cats['${s['category_id']}'] ?? 'Diğer',
          type: ContentType.series,
          seriesId: '${s['series_id']}',
        ),
    ];
  }

  Future<List<Episode>> seriesEpisodes(String seriesId) async {
    final data =
        await _get({'action': 'get_series_info', 'series_id': seriesId});
    final eps = <Episode>[];
    final episodes = data is Map ? data['episodes'] : null;
    void addSeason(String season, dynamic list) {
      // Bazı paneller bölümleri {"0": {...}} biçiminde gönderir.
      final all = list is Map ? list.values : (list is List ? list : const []);
      for (final e in all) {
        if (e is! Map) continue;
        eps.add(Episode(
          id: '${e['id']}',
          title: '${e['title'] ?? 'Bölüm ${e['episode_num']}'}',
          season: int.tryParse('${e['season'] ?? season}') ?? 0,
          number: int.tryParse('${e['episode_num']}') ?? 0,
          url:
              '$server/series/$_u/$_p/${e['id']}.${_ext(e['container_extension'])}',
          plot: _str(e['info'] is Map ? e['info']['plot'] : null),
        ));
      }
    }

    if (episodes is Map) {
      episodes.forEach((season, list) => addSeason('$season', list));
    } else if (episodes is List) {
      // Sezon numaraları sıralıysa paneller sezonları dizi olarak gönderir.
      for (var i = 0; i < episodes.length; i++) {
        final s = episodes[i];
        addSeason('${i + 1}', s is Map && s.containsKey('id') ? [s] : s);
      }
    }
    eps.sort((a, b) => a.season != b.season
        ? a.season.compareTo(b.season)
        : a.number.compareTo(b.number));
    return eps;
  }

  /// Bir kanalın kısa yayın akışı (XMLTV olmayan sunucular için).
  Future<List<EpgProgram>> shortEpg(String streamId) async {
    final data = await _get(
        {'action': 'get_short_epg', 'stream_id': streamId, 'limit': '6'});
    final list = data is Map ? data['epg_listings'] : null;
    if (list is! List) return [];
    String dec(dynamic v) {
      final s = '${v ?? ''}';
      try {
        return utf8.decode(base64.decode(s));
      } catch (_) {
        return s;
      }
    }

    DateTime? ts(dynamic v) {
      final n = int.tryParse('${v ?? ''}');
      return n == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(n * 1000, isUtc: true);
    }

    return [
      for (final e in list)
        if (ts(e['start_timestamp']) != null && ts(e['stop_timestamp']) != null)
          EpgProgram(
            channelId: streamId,
            title: dec(e['title']),
            description: dec(e['description']),
            start: ts(e['start_timestamp'])!,
            stop: ts(e['stop_timestamp'])!,
          ),
    ];
  }

  /// Dosya uzantısı; sunucu boş gönderirse mp4 varsayılır.
  static String _ext(dynamic v) {
    final s = (_str(v) ?? '').trim().replaceFirst(RegExp(r'^\.+'), '');
    return s.isEmpty ? 'mp4' : s;
  }

  static String? _str(dynamic v) {
    final s = v?.toString();
    return (s == null || s.isEmpty || s == 'null') ? null : s;
  }
}
