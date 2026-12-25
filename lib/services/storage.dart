import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'radio.dart';
import 'weather.dart';

/// Kaynaklar (şifreler dahil) cihazın güvenli deposunda, favoriler ise
/// yerel ayarlarda tutulur. Hiçbir bilgi başka bir sunucuya gönderilmez.
class Storage {
  static const _secure = FlutterSecureStorage();
  static const _sourcesKey = 'sfbeta.sources';
  static const _activeKey = 'sfbeta.active_source';
  static const _favKey = 'sfbeta.favorites';
  static const _settingsKey = 'sfbeta.settings';

  Future<AppSettings> loadSettings() async {
    final raw = (await SharedPreferences.getInstance()).getString(_settingsKey);
    if (raw == null) return const AppSettings();
    try {
      return AppSettings.fromJson(
          Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings s) async =>
      (await SharedPreferences.getInstance())
          .setString(_settingsKey, jsonEncode(s.toJson()));

  Future<List<IptvSource>> loadSources() async {
    final raw = await _secure.read(key: _sourcesKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => IptvSource.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveSources(List<IptvSource> sources) => _secure.write(
      key: _sourcesKey,
      value: jsonEncode(sources.map((s) => s.toJson()).toList()));

  Future<String?> activeSourceId() async =>
      (await SharedPreferences.getInstance()).getString(_activeKey);

  Future<void> setActiveSourceId(String? id) async {
    final p = await SharedPreferences.getInstance();
    if (id == null) {
      await p.remove(_activeKey);
    } else {
      await p.setString(_activeKey, id);
    }
  }

  Future<Set<String>> loadFavorites(String sourceId) async {
    final p = await SharedPreferences.getInstance();
    return (p.getStringList('$_favKey.$sourceId') ?? const []).toSet();
  }

  Future<void> saveFavorites(String sourceId, Set<String> favs) async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList('$_favKey.$sourceId', favs.toList());
  }

  // ---- Kendi listeler ----
  static const _listsKey = 'sfbeta.custom_lists';

  Future<List<CustomList>> loadCustomLists(String sourceId) async {
    final raw = (await SharedPreferences.getInstance())
        .getString('$_listsKey.$sourceId');
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => CustomList.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCustomLists(String sourceId, List<CustomList> lists) async =>
      (await SharedPreferences.getInstance()).setString('$_listsKey.$sourceId',
          jsonEncode(lists.map((e) => e.toJson()).toList()));

  // ---- Grup kilitleri (elle kilitlenen / kilidi açılan gruplar) ----
  static const _lockedKey = 'sfbeta.locked_groups';
  static const _unlockedKey = 'sfbeta.unlocked_groups';

  Future<(Set<String>, Set<String>)> loadGroupLocks(String sourceId) async {
    final p = await SharedPreferences.getInstance();
    return (
      (p.getStringList('$_lockedKey.$sourceId') ?? const []).toSet(),
      (p.getStringList('$_unlockedKey.$sourceId') ?? const []).toSet(),
    );
  }

  Future<void> saveGroupLocks(
      String sourceId, Set<String> locked, Set<String> unlocked) async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList('$_lockedKey.$sourceId', locked.toList());
    await p.setStringList('$_unlockedKey.$sourceId', unlocked.toList());
  }

  // ---- Yetişkin kilidi şifresi (yalnızca tuzlu özeti saklanır) ----
  static const _pinKey = 'sfbeta.pin';

  static String hashPin(String pin, String salt) =>
      sha256.convert(utf8.encode('$salt:$pin')).toString();

  Future<bool> hasPin() async => (await _secure.read(key: _pinKey)) != null;

  Future<void> setPin(String? pin) async {
    if (pin == null) {
      await _secure.delete(key: _pinKey);
      return;
    }
    final r = Random.secure();
    final salt = List.generate(16, (_) => r.nextInt(256))
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    await _secure.write(key: _pinKey, value: '$salt:${hashPin(pin, salt)}');
  }

  Future<bool> checkPin(String pin) async {
    final v = await _secure.read(key: _pinKey);
    if (v == null) return true;
    final i = v.indexOf(':');
    return hashPin(pin, v.substring(0, i)) == v.substring(i + 1);
  }

  // ---- İçerik önbelleği (24 saatlik otomatik güncelleme için) ----
  Future<File> _cacheFile(String sourceId) async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/sfbeta_cache_$sourceId.json');
  }

  Future<ContentCache?> loadCache(String sourceId) async {
    try {
      final f = await _cacheFile(sourceId);
      if (!await f.exists()) return null;
      final text = await f.readAsString();
      return await Isolate.run(() => ContentCache.decode(text));
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCache(String sourceId, ContentCache cache) async {
    try {
      final f = await _cacheFile(sourceId);
      final text = await Isolate.run(() => cache.encode());
      await f.writeAsString(text, flush: true);
    } catch (_) {}
  }

  // ---- Varsayılandan başka oynatıcıyla açılan kanallar ----
  static const _mpvKey = 'sfbeta.mpv_channels';

  /// Önceki anahtarlardaki kayıtlar okunmaz: kanalı ağır çekimde oynatan
  /// oynatıcılar da saklanmış olabilir.
  static const _enginesKey = 'sfbeta.channel_engines.v2';
  static const _oldEngineKeys = [_mpvKey, 'sfbeta.channel_engines'];

  Future<Map<String, VideoEngine>> loadChannelEngines() async {
    final p = await SharedPreferences.getInstance();
    for (final k in _oldEngineKeys) {
      await p.remove(k);
    }
    try {
      final saved = jsonDecode(p.getString(_enginesKey) ?? 'null');
      if (saved is! Map) return {};
      final names = VideoEngine.values.asNameMap();
      return {
        for (final e in saved.entries)
          if (names[e.value] case final v?) '${e.key}': v
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> saveChannelEngines(Map<String, VideoEngine> engines) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
        _enginesKey,
        jsonEncode({
          for (final e in engines.entries.take(2000)) e.key: e.value.name
        }));
  }

  // ---- Yenilikleri gösterilen son sürüm ----
  static const _seenKey = 'sfbeta.seen_version';

  Future<String?> loadSeenVersion() async =>
      (await SharedPreferences.getInstance()).getString(_seenKey);

  Future<void> saveSeenVersion(String version) async =>
      (await SharedPreferences.getInstance()).setString(_seenKey, version);

  // ---- Uygulama dili ----
  static const _languageKey = 'sfbeta.language';

  Future<String?> loadLanguage() async =>
      (await SharedPreferences.getInstance()).getString(_languageKey);

  Future<void> saveLanguage(String code) async =>
      (await SharedPreferences.getInstance()).setString(_languageKey, code);

  // ---- Favori radyolar ----
  static const _radioKey = 'sfbeta.radio_favorites';

  Future<List<RadioStation>> loadRadioFavorites() async {
    final raw = (await SharedPreferences.getInstance()).getString(_radioKey);
    if (raw == null) return [];
    try {
      return [
        for (final e in jsonDecode(raw) as List)
          if (RadioStation.fromJson(e) case final s?) s
      ];
    } catch (_) {
      return [];
    }
  }

  Future<void> saveRadioFavorites(List<RadioStation> stations) async =>
      (await SharedPreferences.getInstance()).setString(
          _radioKey, jsonEncode([for (final s in stations) s.toJson()]));

  // ---- Film ve dizilerde son seçilen ses dili ----
  static const _audioKey = 'sfbeta.audio_language';

  Future<String?> loadAudioLanguage() async =>
      (await SharedPreferences.getInstance()).getString(_audioKey);

  Future<void> saveAudioLanguage(String language) async =>
      (await SharedPreferences.getInstance()).setString(_audioKey, language);

  // ---- Abonelik bitiş tarihleri (kaynak kimliğine göre) ----
  static const _accountsKey = 'sfbeta.accounts';

  Future<Map<String, AccountInfo>> loadAccounts() async {
    final raw = (await SharedPreferences.getInstance()).getString(_accountsKey);
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map).map((k, v) => MapEntry('$k',
          AccountInfo.fromJson(Map<String, dynamic>.from(v as Map))));
    } catch (_) {
      return {};
    }
  }

  Future<void> saveAccounts(Map<String, AccountInfo> accounts) async =>
      (await SharedPreferences.getInstance()).setString(_accountsKey,
          jsonEncode(accounts.map((k, v) => MapEntry(k, v.toJson()))));

  // ---- Kapatılan duyurular ----
  static const _dismissedKey = 'sfbeta.dismissed_announcements';

  Future<Set<String>> loadDismissedAnnouncements() async =>
      ((await SharedPreferences.getInstance()).getStringList(_dismissedKey) ??
              const [])
          .toSet();

  Future<void> saveDismissedAnnouncements(Set<String> ids) async =>
      (await SharedPreferences.getInstance())
          .setStringList(_dismissedKey, ids.toList());

  // ---- Hava durumu konumu (yalnızca bu cihazda) ----
  static const _placeKey = 'sfbeta.weather_place';
  static const _placeAskedKey = 'sfbeta.weather_asked';

  Future<WeatherPlace?> loadWeatherPlace() async {
    final raw = (await SharedPreferences.getInstance()).getString(_placeKey);
    if (raw == null) return null;
    try {
      return WeatherPlace.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveWeatherPlace(WeatherPlace? place) async {
    final p = await SharedPreferences.getInstance();
    if (place == null) {
      await p.remove(_placeKey);
    } else {
      await p.setString(_placeKey, jsonEncode(place.toJson()));
    }
  }

  Future<bool> weatherAsked() async =>
      (await SharedPreferences.getInstance()).getBool(_placeAskedKey) ?? false;

  Future<void> setWeatherAsked() async =>
      (await SharedPreferences.getInstance()).setBool(_placeAskedKey, true);

  Future<void> deleteCache(String sourceId) async {
    try {
      final f = await _cacheFile(sourceId);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
}

/// Cihazda saklanan kanal, film ve dizi listesi.
class ContentCache {
  final DateTime savedAt;
  final List<MediaItem> live;
  final List<MediaItem> movies;
  final List<MediaItem> series;
  final String? epgUrl;

  /// Grupların sağlayıcıdaki sırası; M3U'da ve eski önbellekte null.
  final Map<ContentType, List<String>>? groupOrder;

  const ContentCache({
    required this.savedAt,
    required this.live,
    required this.movies,
    required this.series,
    this.epgUrl,
    this.groupOrder,
  });

  String encode() => jsonEncode({
        'v': 1,
        'savedAt': savedAt.toIso8601String(),
        'epgUrl': epgUrl,
        if (groupOrder != null)
          'groups': {
            for (final e in groupOrder!.entries) e.key.name: e.value
          },
        'live': live.map((e) => e.toJson()).toList(),
        'movies': movies.map((e) => e.toJson()).toList(),
        'series': series.map((e) => e.toJson()).toList(),
      });

  static ContentCache decode(String text) {
    final j = jsonDecode(text) as Map<String, dynamic>;
    List<MediaItem> items(String k) => (j[k] as List)
        .map((e) => MediaItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final groups = j['groups'];
    return ContentCache(
      savedAt: DateTime.parse(j['savedAt'] as String),
      epgUrl: j['epgUrl'] as String?,
      groupOrder: groups is Map
          ? {
              for (final t in ContentType.values)
                if (groups[t.name] is List)
                  t: List<String>.from(groups[t.name] as List)
            }
          : null,
      live: items('live'),
      movies: items('movies'),
      series: items('series'),
    );
  }

  bool isFresh(DateTime now) =>
      now.difference(savedAt) < const Duration(hours: 24);
}
