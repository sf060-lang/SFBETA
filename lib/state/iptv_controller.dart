import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import '../models/models.dart';
import '../services/m3u_parser.dart';
import '../services/storage.dart';
import '../services/xmltv_parser.dart';
import '../services/xtream_client.dart';

/// Uygulamanın IPTV durumunu tutan denetleyici.
class IptvController extends ChangeNotifier {
  final Storage storage;
  IptvController(this.storage);

  List<IptvSource> sources = [];
  IptvSource? active;

  bool loading = false;
  String? error;

  List<MediaItem> live = [];
  List<MediaItem> movies = [];
  List<MediaItem> series = [];
  Set<String> favorites = {};

  Map<String, List<EpgProgram>> epg = {};
  bool epgLoading = false;

  XtreamClient? _xtream;

  AppSettings settings = const AppSettings();

  Future<void> updateSettings(AppSettings next) async {
    final formatChanged = next.liveFormat != settings.liveFormat;
    final epgTurnedOn = next.autoEpg && !settings.autoEpg;
    settings = next;
    notifyListeners();
    await storage.saveSettings(next);
    if (active != null && (formatChanged || epgTurnedOn)) await reload();
  }

  Future<void> clearFavorites() async {
    final s = active;
    favorites = {};
    notifyListeners();
    if (s != null) await storage.saveFavorites(s.id, {});
  }

  Future<void> init() async {
    settings = await storage.loadSettings();
    sources = await storage.loadSources();
    final id = await storage.activeSourceId();
    final match = sources.where((s) => s.id == id);
    if (match.isNotEmpty) {
      await select(match.first);
    } else {
      notifyListeners();
    }
  }

  Future<void> addSource(IptvSource s) async {
    if (s.type == SourceType.xtream) {
      await XtreamClient(
              server: s.server!,
              username: s.username!,
              password: s.password!,
              userAgent: settings.userAgent)
          .authenticate();
    }
    sources = [...sources.where((e) => e.id != s.id), s];
    await storage.saveSources(sources);
    await select(s);
  }

  Future<void> removeSource(IptvSource s) async {
    sources = sources.where((e) => e.id != s.id).toList();
    await storage.saveSources(sources);
    await storage.saveFavorites(s.id, {});
    if (active?.id == s.id) {
      active = null;
      _clear();
      await storage.setActiveSourceId(null);
    }
    notifyListeners();
  }

  void _clear() {
    live = [];
    movies = [];
    series = [];
    epg = {};
    favorites = {};
    _xtream = null;
  }

  Future<void> select(IptvSource s) async {
    active = s;
    await storage.setActiveSourceId(s.id);
    await reload();
  }

  Future<void> reload() async {
    final s = active;
    if (s == null) return;
    loading = true;
    error = null;
    _clear();
    notifyListeners();
    String? epgUrl = s.epgUrl;
    try {
      favorites = await storage.loadFavorites(s.id);
      if (s.type == SourceType.m3u) {
        final text = await _readM3u(s.m3uUrl!);
        final r = M3uParser.parse(text);
        live = r.items.where((e) => e.type == ContentType.live).toList();
        movies = r.items.where((e) => e.type == ContentType.movie).toList();
        series = r.items.where((e) => e.type == ContentType.series).toList();
        epgUrl ??= r.epgUrl;
      } else {
        final x = XtreamClient(
            server: s.server!,
            username: s.username!,
            password: s.password!,
            userAgent: settings.userAgent);
        _xtream = x;
        final results = await Future.wait([
          x.liveStreams(format: settings.liveFormat),
          x.movies().catchError((_) => <MediaItem>[]),
          x.series().catchError((_) => <MediaItem>[]),
        ]);
        live = results[0];
        movies = results[1];
        series = results[2];
        epgUrl ??= x.epgUrl;
      }
    } catch (e) {
      error = '$e'.replaceFirst('Exception: ', '');
    } finally {
      loading = false;
      notifyListeners();
    }
    if (error == null && settings.autoEpg && epgUrl != null && epgUrl.isNotEmpty) {
      _loadEpg(epgUrl);
    }
  }

  Future<String> _readM3u(String location) async {
    if (location.startsWith('http://') || location.startsWith('https://')) {
      final res = await http.get(Uri.parse(location), headers: {
        'User-Agent': settings.userAgent
      }).timeout(const Duration(seconds: 60));
      if (res.statusCode != 200) {
        throw Exception('Liste indirilemedi (${res.statusCode})');
      }
      return utf8.decode(res.bodyBytes, allowMalformed: true);
    }
    return File(location).readAsString();
  }

  Future<void> _loadEpg(String url) async {
    epgLoading = true;
    notifyListeners();
    try {
      final res = await http.get(Uri.parse(url), headers: {
        'User-Agent': settings.userAgent
      }).timeout(const Duration(minutes: 2));
      if (res.statusCode == 200) {
        final raw = res.bodyBytes;
        // .gz sıkıştırılmış XMLTV dosyaları
        final List<int> bytes =
            (raw.length > 2 && raw[0] == 0x1f && raw[1] == 0x8b)
                ? gzip.decode(raw)
                : raw;
        final now = DateTime.now().toUtc();
        epg = XmltvParser.parse(utf8.decode(bytes, allowMalformed: true),
            from: now.subtract(const Duration(hours: 2)),
            to: now.add(const Duration(hours: 24)));
      }
    } catch (_) {
      // Rehber isteğe bağlıdır; hata kanalları engellemez.
    } finally {
      epgLoading = false;
      notifyListeners();
    }
  }

  /// Kanalın şu anki ve sonraki programları.
  Future<List<EpgProgram>> programsFor(MediaItem item) async {
    final now = DateTime.now().toUtc();
    final list = item.epgId == null ? null : epg[item.epgId];
    if (list != null && list.isNotEmpty) {
      return list.where((p) => p.stop.isAfter(now)).take(6).toList();
    }
    if (_xtream != null && item.type == ContentType.live) {
      try {
        return await _xtream!.shortEpg(item.id);
      } catch (_) {}
    }
    return [];
  }

  EpgProgram? nowPlaying(MediaItem item) {
    final list = item.epgId == null ? null : epg[item.epgId];
    if (list == null) return null;
    final now = DateTime.now().toUtc();
    for (final p in list) {
      if (p.isNow(now)) return p;
    }
    return null;
  }

  Future<List<Episode>> episodesFor(MediaItem show) async {
    if (_xtream != null && show.seriesId != null) {
      return _xtream!.seriesEpisodes(show.seriesId!);
    }
    return [];
  }

  List<MediaItem> itemsOf(ContentType t) => switch (t) {
        ContentType.live => live,
        ContentType.movie => movies,
        ContentType.series => series,
      };

  List<String> groupsOf(ContentType t) {
    final seen = <String>{};
    return [
      for (final i in itemsOf(t))
        if (seen.add(i.group)) i.group
    ];
  }

  List<MediaItem> get favoriteItems => [
        ...live,
        ...movies,
        ...series,
      ].where((i) => favorites.contains(i.favKey)).toList();

  bool isFavorite(MediaItem i) => favorites.contains(i.favKey);

  Future<void> toggleFavorite(MediaItem i) async {
    final s = active;
    if (s == null) return;
    favorites = {...favorites};
    if (!favorites.remove(i.favKey)) favorites.add(i.favKey);
    notifyListeners();
    await storage.saveFavorites(s.id, favorites);
  }

  /// Türkçe karakterleri de dikkate alan basit arama.
  List<MediaItem> search(String query, {ContentType? type}) {
    final q = normalize(query);
    if (q.isEmpty) return [];
    final pool = type == null ? [...live, ...movies, ...series] : itemsOf(type);
    return pool.where((i) => normalize(i.name).contains(q)).take(300).toList();
  }

  static String normalize(String s) {
    const map = {
      'ı': 'i', 'İ': 'i', 'ş': 's', 'Ş': 's', 'ğ': 'g', 'Ğ': 'g',
      'ü': 'u', 'Ü': 'u', 'ö': 'o', 'Ö': 'o', 'ç': 'c', 'Ç': 'c',
    };
    final b = StringBuffer();
    for (final ch in s.split('')) {
      b.write(map[ch] ?? ch);
    }
    return b.toString().toLowerCase().trim();
  }
}

/// Denetleyiciyi widget ağacına taşır.
class IptvScope extends InheritedNotifier<IptvController> {
  const IptvScope({super.key, required IptvController controller, required super.child})
      : super(notifier: controller);

  static IptvController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<IptvScope>()!.notifier!;
}
