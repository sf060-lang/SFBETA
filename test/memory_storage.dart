import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/services/radio.dart';
import 'package:sfbeta/services/storage.dart';
import 'package:sfbeta/services/weather.dart';

/// Testler için cihaz deposu yerine bellek kullanan depo.
class MemoryStorage extends Storage {
  List<IptvSource> sources = [];
  String? active;
  final favs = <String, Set<String>>{};
  final lists = <String, List<CustomList>>{};
  final locks = <String, (Set<String>, Set<String>)>{};
  final caches = <String, ContentCache>{};
  AppSettings settings = const AppSettings();
  String? pin;

  @override
  Future<List<IptvSource>> loadSources() async => sources;
  @override
  Future<void> saveSources(List<IptvSource> s) async => sources = s;
  @override
  Future<String?> activeSourceId() async => active;
  @override
  Future<void> setActiveSourceId(String? id) async => active = id;
  @override
  Future<Set<String>> loadFavorites(String sourceId) async =>
      favs[sourceId] ?? {};
  @override
  Future<void> saveFavorites(String sourceId, Set<String> f) async =>
      favs[sourceId] = f;
  @override
  Future<AppSettings> loadSettings() async => settings;
  @override
  Future<void> saveSettings(AppSettings s) async => settings = s;
  @override
  Future<List<CustomList>> loadCustomLists(String sourceId) async =>
      lists[sourceId] ?? [];
  @override
  Future<void> saveCustomLists(String sourceId, List<CustomList> l) async =>
      lists[sourceId] = l;
  @override
  Future<(Set<String>, Set<String>)> loadGroupLocks(String sourceId) async =>
      locks[sourceId] ?? (<String>{}, <String>{});
  @override
  Future<void> saveGroupLocks(
          String sourceId, Set<String> locked, Set<String> unlocked) async =>
      locks[sourceId] = (locked, unlocked);
  @override
  Future<bool> hasPin() async => pin != null;
  @override
  Future<void> setPin(String? p) async => pin = p;
  @override
  Future<bool> checkPin(String p) async => pin == null || pin == p;
  @override
  Future<ContentCache?> loadCache(String sourceId) async => caches[sourceId];
  @override
  Future<void> saveCache(String sourceId, ContentCache cache) async =>
      caches[sourceId] = cache;
  @override
  Future<void> deleteCache(String sourceId) async => caches.remove(sourceId);
  Map<String, AccountInfo> accounts = {};
  @override
  Future<Map<String, AccountInfo>> loadAccounts() async => {...accounts};
  @override
  Future<void> saveAccounts(Map<String, AccountInfo> a) async =>
      accounts = {...a};
  Set<String> dismissed = {};
  @override
  Future<Set<String>> loadDismissedAnnouncements() async => {...dismissed};
  @override
  Future<void> saveDismissedAnnouncements(Set<String> ids) async =>
      dismissed = {...ids};
  WeatherPlace? place;
  bool asked = false;
  @override
  Future<WeatherPlace?> loadWeatherPlace() async => place;
  @override
  Future<void> saveWeatherPlace(WeatherPlace? p) async => place = p;
  @override
  Future<bool> weatherAsked() async => asked;
  @override
  Future<void> setWeatherAsked() async => asked = true;
  String? seenVersion;
  @override
  Future<String?> loadSeenVersion() async => seenVersion;
  @override
  Future<void> saveSeenVersion(String version) async => seenVersion = version;

  String? language;
  @override
  Future<String?> loadLanguage() async => language;
  @override
  Future<void> saveLanguage(String code) async => language = code;

  List<RadioStation> radios = [];
  @override
  Future<List<RadioStation>> loadRadioFavorites() async => radios;
  @override
  Future<void> saveRadioFavorites(List<RadioStation> s) async => radios = s;

  String? audioLanguage;
  @override
  Future<String?> loadAudioLanguage() async => audioLanguage;
  @override
  Future<void> saveAudioLanguage(String language) async =>
      audioLanguage = language;

  Map<String, VideoEngine> engines = {};
  @override
  Future<Map<String, VideoEngine>> loadChannelEngines() async => engines;
  @override
  Future<void> saveChannelEngines(Map<String, VideoEngine> e) async =>
      engines = e;
}
