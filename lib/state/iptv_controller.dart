import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import '../l10n/l10n.dart' show AppLanguage;
import '../models/models.dart';
import '../services/changelog.dart';
import '../services/announcements.dart';
import '../services/m3u_parser.dart';
import '../services/playback.dart';
import '../services/storage.dart';
import '../services/updater.dart';
import '../services/xmltv_parser.dart';
import '../services/xtream_client.dart';
import 'radio_controller.dart';
import 'weather_controller.dart';

/// Uygulamanın IPTV durumunu tutan denetleyici.
class IptvController extends ChangeNotifier {
  final Storage storage;

  /// Uygulama sürümünü okuyup yeni sürümü denetlesin mi (testlerde kapalı).
  final bool appUpdates;
  final Updater updater;
  final WeatherController weather;
  final RadioController radio;
  final AnnouncementService announcementService;
  IptvController(this.storage,
      {this.appUpdates = false,
      Updater? updater,
      WeatherController? weather,
      RadioController? radio,
      AnnouncementService? announcements})
      : updater = updater ?? Updater(),
        radio = radio ?? RadioController(storage),
        announcementService = announcements ?? AnnouncementService(),
        weather = weather ?? WeatherController(storage, online: appUpdates);

  // ---- Uygulama güncellemesi ----
  String appVersion = '';
  int appBuild = 0;
  UpdateInfo? availableUpdate;
  bool checkingUpdate = false;
  String? updateCheckError;

  Future<void> _loadAppInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      appVersion = info.version;
      appBuild = int.tryParse(info.buildNumber) ?? 0;
    } catch (_) {}
  }

  /// GitHub'daki son sürümü denetler. Yeni sürüm varsa [availableUpdate]
  /// dolar. [manual] ise hata da gösterilir.
  Future<UpdateInfo?> checkForUpdate({bool manual = false}) async {
    if (checkingUpdate) return availableUpdate;
    checkingUpdate = true;
    updateCheckError = null;
    notifyListeners();
    try {
      final info = await updater.latest();
      availableUpdate = Updater.isNewer(info, appBuild) ? info : null;
    } catch (e) {
      if (manual) updateCheckError = '$e'.replaceFirst('Exception: ', '');
    } finally {
      checkingUpdate = false;
      notifyListeners();
    }
    return availableUpdate;
  }

  // ---- Yenilikler ----
  /// Güncellemeden sonra gösterilecek yenilikler; yoksa boş.
  List<Release> whatsNew = const [];

  /// Kurulu sürüm son açılıştan beri değiştiyse yenilikleri hazırlar.
  Future<void> loadWhatsNew() async {
    if (appVersion.isEmpty) return;
    try {
      final seen = await storage.loadSeenVersion();
      if (seen == appVersion) return;
      // İlk kurulumda (henüz liste yokken) gösterilecek bir değişiklik yok.
      if (seen != null || sources.isNotEmpty) {
        whatsNew = releasesSince(await loadReleases(), appVersion, seen);
      }
      if (whatsNew.isEmpty) await storage.saveSeenVersion(appVersion);
    } catch (_) {}
  }

  /// Yenilikleri verir ve görüldü olarak saklar.
  List<Release> takeWhatsNew() {
    final result = whatsNew;
    whatsNew = const [];
    if (result.isNotEmpty) storage.saveSeenVersion(appVersion).ignore();
    return result;
  }

  // ---- Duyurular ----
  List<Announcement> _announcements = [];
  Set<String> _dismissed = {};
  Timer? _announcementTimer;

  /// Süresi geçmemiş ve bu cihazda kapatılmamış duyurular.
  List<Announcement> visibleAnnouncements(DateTime now) => [
        for (final a in _announcements)
          if (a.isActive(now) && !_dismissed.contains(a.id)) a
      ];

  Future<void> loadAnnouncements() async {
    try {
      _dismissed = await storage.loadDismissedAnnouncements();
      _announcements = await announcementService.fetch();
      notifyListeners();
    } catch (_) {
      // Duyurular isteğe bağlıdır; hata uygulamayı etkilemez.
    }
  }

  Future<void> dismissAnnouncement(Announcement a) async {
    // Yayından kalkmış duyuruların kaydı birikmesin.
    final known = {for (final e in _announcements) e.id};
    _dismissed = {..._dismissed.where(known.contains), a.id};
    notifyListeners();
    await storage.saveDismissedAnnouncements(_dismissed);
  }

  @override
  void dispose() {
    _announcementTimer?.cancel();
    radio.dispose();
    super.dispose();
  }

  List<IptvSource> sources = [];
  IptvSource? active;

  bool loading = false;
  bool refreshingInBackground = false;
  String? error;

  /// Son güncellemeden sonra kullanıcıya gösterilecek kısa bilgi.
  String? updateMessage;

  /// Son güncellemede eklenenler; kilitliyken gizli gruplar yer almaz.
  List<MediaItem> _added = const [];
  List<MediaItem> get addedItems => _visible(_added);
  DateTime? lastRefresh;

  List<MediaItem> _live = [];
  List<MediaItem> _movies = [];
  List<MediaItem> _series = [];
  Map<ContentType, List<String>> _groupOrder = const {};
  Set<String> favorites = {};
  List<CustomList> customLists = [];

  Map<String, List<EpgProgram>> epg = {};
  bool epgLoading = false;

  XtreamClient? _xtream;
  AppSettings settings = const AppSettings();

  // ---- Yetişkin kilidi ----
  bool pinSet = false;
  bool adultUnlocked = false;
  Set<String> lockedGroups = {};
  Set<String> unlockedGroups = {};

  bool get adultLockActive => pinSet && !adultUnlocked;

  /// Grup, kilit açıkken gizlenmesi gereken bir grup mu?
  bool isGroupAdult(ContentType t, String group) {
    final key = '${t.name}:$group';
    if (lockedGroups.contains(key)) return true;
    if (unlockedGroups.contains(key)) return false;
    return AdultFilter.looksAdult(group);
  }

  bool isHidden(MediaItem i) =>
      adultLockActive &&
      (isGroupAdult(i.type, i.group) ||
          (!unlockedGroups.contains(i.groupKey) &&
              AdultFilter.looksAdult(i.name)));

  List<MediaItem> _visible(List<MediaItem> l) =>
      adultLockActive ? l.where((i) => !isHidden(i)).toList() : l;

  List<MediaItem> get live => _visible(_live);
  List<MediaItem> get movies => _visible(_movies);
  List<MediaItem> get series => _visible(_series);

  int get hiddenCount => adultLockActive
      ? [..._live, ..._movies, ..._series].where(isHidden).length
      : 0;

  Future<void> setPin(String pin) async {
    await storage.setPin(pin);
    pinSet = true;
    adultUnlocked = false;
    notifyListeners();
  }

  Future<bool> removePin(String current) async {
    if (!await storage.checkPin(current)) return false;
    await storage.setPin(null);
    pinSet = false;
    adultUnlocked = false;
    notifyListeners();
    return true;
  }

  Future<bool> unlockAdult(String pin) async {
    if (!await storage.checkPin(pin)) return false;
    adultUnlocked = true;
    notifyListeners();
    return true;
  }

  void lockAdult() {
    adultUnlocked = false;
    notifyListeners();
  }

  /// Bir grubu elle yetişkin olarak işaretler ya da işareti kaldırır.
  Future<void> setGroupAdult(ContentType t, String group, bool adult) async {
    final key = '${t.name}:$group';
    lockedGroups = {...lockedGroups}..remove(key);
    unlockedGroups = {...unlockedGroups}..remove(key);
    if (adult) {
      lockedGroups.add(key);
    } else if (AdultFilter.looksAdult(group)) {
      unlockedGroups.add(key);
    }
    notifyListeners();
    final s = active;
    if (s != null)
      await storage.saveGroupLocks(s.id, lockedGroups, unlockedGroups);
  }

  // ---- Ayarlar ----
  Future<void> updateSettings(AppSettings next) async {
    final formatChanged = next.liveFormat != settings.liveFormat;
    final epgTurnedOn = next.autoEpg && !settings.autoEpg;
    settings = next;
    notifyListeners();
    await storage.saveSettings(next);
    if (active != null && formatChanged) {
      await reload();
    } else if (active != null && epgTurnedOn) {
      _loadEpg(_epgUrl);
    }
  }

  Future<void> setLanguage(String code) async {
    AppLanguage.use(code);
    notifyListeners();
    await storage.saveLanguage(code);
  }

  Future<void> init() async {
    settings = await storage.loadSettings();
    AppLanguage.use(await storage.loadLanguage());
    weather.init();
    radio.init();
    Playback.channelEngines
      ..clear()
      ..addAll(await storage.loadChannelEngines());
    Playback.onChannelEnginesChanged = storage.saveChannelEngines;
    Playback.preferredAudio = await storage.loadAudioLanguage();
    Playback.onPreferredAudioChanged = storage.saveAudioLanguage;
    if (appUpdates) {
      loadAnnouncements();
      _announcementTimer ??= Timer.periodic(
          const Duration(hours: 1), (_) => loadAnnouncements());
      await _loadAppInfo();
      if (settings.autoUpdateCheck) checkForUpdate();
    }
    pinSet = await storage.hasPin();
    sources = await storage.loadSources();
    await loadWhatsNew();
    accounts = await storage.loadAccounts();
    if (sources.isNotEmpty) refreshAccounts();
    final id = await storage.activeSourceId();
    final match = sources.where((s) => s.id == id);
    if (match.isNotEmpty) {
      await select(match.first);
    } else {
      notifyListeners();
    }
  }

  // ---- Abonelik süresi ----
  Map<String, AccountInfo> accounts = {};

  /// Açık olan kaynağın abonelik bilgisi.
  AccountInfo? get activeAccount => accounts[active?.id];

  /// Süresi 7 günden az kalan ya da dolan kaynaklar.
  List<(IptvSource, AccountInfo)> expiringSources(DateTime now) => [
        for (final s in sources)
          if (accounts[s.id]?.needsWarning(now) ?? false) (s, accounts[s.id]!)
      ];

  /// Tüm kaynakların bitiş tarihini sunucudan okur. Okunamayanlar için
  /// kayıtlı bilgi kalır.
  Future<void> refreshAccounts() async {
    await Future.wait([
      for (final s in sources)
        () async {
          try {
            final info = await XtreamClient.forSource(s,
                    userAgent: settings.userAgent)
                ?.accountInfo();
            if (info != null && sources.any((e) => e.id == s.id)) {
              accounts = {...accounts, s.id: info};
              notifyListeners();
            }
          } catch (_) {
            // Süre bilgisi isteğe bağlıdır; hata kanalları engellemez.
          }
        }()
    ]);
    await storage.saveAccounts(accounts);
  }

  // ---- Kaynaklar ----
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
    refreshAccounts();
    await select(s, forceRefresh: true);
  }

  Future<void> removeSource(IptvSource s) async {
    sources = sources.where((e) => e.id != s.id).toList();
    await storage.saveSources(sources);
    await storage.saveFavorites(s.id, {});
    await storage.saveCustomLists(s.id, []);
    await storage.deleteCache(s.id);
    accounts = {...accounts}..remove(s.id);
    await storage.saveAccounts(accounts);
    if (active?.id == s.id) {
      _selection++;
      active = null;
      loading = false;
      refreshingInBackground = false;
      epgLoading = false;
      _clear();
      await storage.setActiveSourceId(null);
    }
    notifyListeners();
  }

  void _clear() {
    _live = [];
    _movies = [];
    _series = [];
    _groupOrder = const {};
    epg = {};
    favorites = {};
    customLists = [];
    lockedGroups = {};
    unlockedGroups = {};
    lastRefresh = null;
    _xtream = null;
  }

  String? _epgUrl;

  /// Kaç kez kaynak değiştirildi? Önceki kaynağın geç gelen listesi ya da
  /// rehberi yenisinin üzerine yazılmasın.
  int _selection = 0;

  /// Kaynağı açar. Önbellek 24 saatten yeniyse onu kullanır, değilse
  /// listeyi sunucudan yeniden indirir.
  Future<void> select(IptvSource s, {bool forceRefresh = false}) async {
    final turn = ++_selection;
    active = s;
    refreshingInBackground = false;
    epgLoading = false;
    await storage.setActiveSourceId(s.id);
    _clear();
    loading = true;
    error = null;
    updateMessage = null;
    _added = const [];
    notifyListeners();

    final favs = await storage.loadFavorites(s.id);
    final lists = await storage.loadCustomLists(s.id);
    final locks = await storage.loadGroupLocks(s.id);
    if (turn != _selection) return;
    favorites = favs;
    customLists = lists;
    lockedGroups = locks.$1;
    unlockedGroups = locks.$2;
    if (s.type == SourceType.xtream) _xtream = _xtreamFor(s);

    final cache = forceRefresh ? null : await storage.loadCache(s.id);
    if (turn != _selection) return;
    if (cache != null) {
      _apply(cache);
      loading = false;
      notifyListeners();
      final stale = !cache.isFresh(DateTime.now());
      // Eski sürümün önbelleğinde sağlayıcının sırası yok; bir kez yenile.
      final noOrder = s.type == SourceType.xtream && cache.groupOrder == null;
      if (noOrder || (stale && settings.autoRefreshDaily)) {
        // Eski liste gösterilirken arka planda güncelle.
        _refreshFromNetwork(background: true);
      } else {
        _loadEpg(_epgUrl);
      }
      return;
    }
    await _refreshFromNetwork(background: false);
  }

  /// Listeyi sunucudan yeniden indirir.
  Future<void> reload() async {
    final s = active;
    if (s == null) return;
    loading = true;
    error = null;
    notifyListeners();
    refreshAccounts();
    await _refreshFromNetwork(background: false);
  }

  XtreamClient _xtreamFor(IptvSource s) => XtreamClient(
      server: s.server!,
      username: s.username!,
      password: s.password!,
      userAgent: settings.userAgent);

  void _apply(ContentCache c) {
    _live = c.live;
    _movies = c.movies;
    _series = c.series;
    _groupOrder = c.groupOrder ?? const {};
    _epgUrl = active?.epgUrl ?? c.epgUrl;
    lastRefresh = c.savedAt;
  }

  Future<void> _refreshFromNetwork({required bool background}) async {
    final s = active;
    if (s == null) return;
    final turn = _selection;
    if (background) {
      refreshingInBackground = true;
      notifyListeners();
    }
    final oldIds = {
      for (final i in [..._live, ..._movies, ..._series]) i.favKey
    };
    final hadOld = oldIds.isNotEmpty;
    // Önceki listede hiç bulunmayan bir tür (ör. filmler o gün alınamadıysa)
    // topluca "yeni" sayılmasın.
    final oldTypes = {
      if (_live.isNotEmpty) ContentType.live,
      if (_movies.isNotEmpty) ContentType.movie,
      if (_series.isNotEmpty) ContentType.series,
    };
    final oldMovies = _movies, oldSeries = _series, oldOrder = _groupOrder;
    try {
      List<MediaItem> live, movies, series;
      String? listEpg;
      Map<ContentType, List<String>>? groupOrder;
      if (s.type == SourceType.m3u) {
        final text = await _readM3u(s.m3uUrl!);
        final r = await Isolate.run(() => M3uParser.parse(text));
        // Boş yanıt ya da hata sayfası kayıtlı listenin yerine geçmesin.
        if (r.items.isEmpty) throw Exception('Listede kanal bulunamadı');
        live = r.items.where((e) => e.type == ContentType.live).toList();
        movies = r.items.where((e) => e.type == ContentType.movie).toList();
        series = r.items.where((e) => e.type == ContentType.series).toList();
        listEpg = r.epgUrl;
      } else {
        final x = _xtream = _xtreamFor(s);
        final results = await Future.wait<List<MediaItem>?>([
          x.liveStreams(format: settings.liveFormat),
          _orNull(x.movies()),
          _orNull(x.series()),
        ]);
        live = results[0]!;
        // Filmler ya da diziler bu kez alınamadıysa öncekiler kalır.
        movies = results[1] ?? oldMovies;
        series = results[2] ?? oldSeries;
        listEpg = x.epgUrl;
        groupOrder = {...oldOrder, ...x.groupOrder};
      }
      final cache = ContentCache(
        savedAt: DateTime.now(),
        live: live,
        movies: movies,
        series: series,
        epgUrl: listEpg,
        groupOrder: groupOrder,
      );
      if (turn != _selection) {
        // Bu arada başka kaynağa geçildi; indirilen liste sonrası için kalır.
        if (sources.any((e) => e.id == s.id)) await storage.saveCache(s.id, cache);
        return;
      }
      _apply(cache);
      error = null;
      if (hadOld) {
        _added = [
          for (final i in [...live, ...movies, ...series])
            if (oldTypes.contains(i.type) && !oldIds.contains(i.favKey)) i
        ];
        final added = addedItems.length;
        updateMessage = added > 0
            ? 'Liste güncellendi: $added yeni içerik eklendi.'
            : 'Liste güncellendi.';
      }
      await storage.saveCache(s.id, cache);
    } catch (e) {
      if (turn != _selection) return;
      final msg = '$e'.replaceFirst('Exception: ', '');
      if (background || _live.isNotEmpty) {
        updateMessage = 'Liste güncellenemedi, kayıtlı liste gösteriliyor.';
      } else {
        error = msg;
      }
    } finally {
      if (turn == _selection) {
        loading = false;
        refreshingInBackground = false;
        notifyListeners();
      }
    }
    if (turn == _selection && error == null) _loadEpg(_epgUrl);
  }

  static Future<List<MediaItem>?> _orNull(Future<List<MediaItem>> f) async {
    try {
      return await f;
    } catch (_) {
      return null;
    }
  }

  void clearUpdateMessage() {
    updateMessage = null;
    notifyListeners();
  }

  Future<String> _readM3u(String location) async {
    if (location.startsWith('http://') || location.startsWith('https://')) {
      final res = await http.get(Uri.parse(location), headers: {
        'User-Agent': settings.userAgent
      }).timeout(const Duration(seconds: 90));
      if (res.statusCode != 200) {
        throw Exception('Liste indirilemedi (${res.statusCode})');
      }
      return utf8.decode(res.bodyBytes, allowMalformed: true);
    }
    // UTF-8 olmayan dosya da açılsın (indirilen listedeki gibi).
    return utf8.decode(await File(location).readAsBytes(),
        allowMalformed: true);
  }

  // ---- Yayın rehberi ----
  Future<void> _loadEpg(String? url) async {
    if (!settings.autoEpg || url == null || url.isEmpty) return;
    final turn = _selection;
    epgLoading = true;
    notifyListeners();
    try {
      final res = await http.get(Uri.parse(url), headers: {
        'User-Agent': settings.userAgent
      }).timeout(const Duration(minutes: 3));
      if (res.statusCode == 200) {
        final raw = res.bodyBytes;
        final now = DateTime.now().toUtc();
        final data = await Isolate.run(() {
          final List<int> bytes =
              (raw.length > 2 && raw[0] == 0x1f && raw[1] == 0x8b)
                  ? gzip.decode(raw)
                  : raw;
          return EpgData.parse(
              utf8.decode(bytes, allowMalformed: true),
              now.subtract(const Duration(hours: 3)),
              now.add(const Duration(hours: 36)));
        });
        if (turn != _selection) return;
        epg = data.programs;
        _matchEpgByName(data.names);
      }
    } catch (_) {
      // Rehber isteğe bağlıdır; hata kanalları engellemez.
    } finally {
      if (turn == _selection) {
        epgLoading = false;
        notifyListeners();
      }
    }
  }

  /// Rehber kimliği olmayan ya da eşleşmeyen kanalları adından eşleştirir.
  void _matchEpgByName(Map<String, String> names) {
    if (names.isEmpty) return;
    final byNorm = <String, String>{};
    names.forEach((n, id) => byNorm.putIfAbsent(_epgNorm(n), () => id));
    // Geriye harf ya da rakam kalmayan adlar birbiriyle eşleşmesin.
    byNorm.remove('');
    _live = [
      for (final i in _live)
        (i.epgId != null && epg.containsKey(i.epgId))
            ? i
            : (byNorm[_epgNorm(i.name)] != null
                ? i.withEpgId(byNorm[_epgNorm(i.name)])
                : i)
    ];
  }

  /// Her alfabenin harfleri kalır; yoksa Rusça ya da Arapça adların hepsi
  /// aynı sayılır ve kanallar başka kanalın programını gösterir.
  static String _epgNorm(String s) => normalize(s)
      .replaceAll(RegExp(r'\b(hd|fhd|uhd|sd|4k|tr|turkey|turkiye)\b'), '')
      .replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}]', unicode: true), '');

  /// Kanalın şu anki ve sonraki programları.
  Future<List<EpgProgram>> programsFor(MediaItem item, {int limit = 12}) async {
    final local = upcoming(item, limit: limit);
    if (local.isNotEmpty) return local;
    if (_xtream != null && item.type == ContentType.live) {
      try {
        return await _xtream!.shortEpg(item.id);
      } catch (_) {}
    }
    return [];
  }

  List<EpgProgram> upcoming(MediaItem item, {int limit = 12}) {
    final list = item.epgId == null ? null : epg[item.epgId];
    if (list == null) return const [];
    final now = DateTime.now().toUtc();
    return list.where((p) => p.stop.isAfter(now)).take(limit).toList();
  }

  EpgProgram? nowPlaying(MediaItem item) {
    final l = upcoming(item, limit: 1);
    return l.isNotEmpty && l.first.isNow(DateTime.now().toUtc())
        ? l.first
        : null;
  }

  EpgProgram? nextProgram(MediaItem item) {
    final l = upcoming(item, limit: 2);
    if (l.isEmpty) return null;
    if (l.first.isNow(DateTime.now().toUtc()))
      return l.length > 1 ? l[1] : null;
    return l.first;
  }

  bool get hasEpg => epg.isNotEmpty;

  Future<List<Episode>> episodesFor(MediaItem show) async {
    if (_xtream != null && show.seriesId != null) {
      return _xtream!.seriesEpisodes(show.seriesId!);
    }
    return [];
  }

  // ---- Listeler ----
  List<MediaItem> itemsOf(ContentType t) => switch (t) {
        ContentType.live => live,
        ContentType.movie => movies,
        ContentType.series => series,
      };

  /// Gruplar sağlayıcının verdiği sırayla.
  List<String> groupsOf(ContentType t) => _orderedGroups(t, itemsOf(t));

  /// Sağlayıcının sırası biliniyorsa ona göre, bilinmiyorsa (M3U) grupların
  /// listede ilk geçtiği sıraya göre dizer. İçeriği olmayan grup gösterilmez.
  List<String> _orderedGroups(ContentType t, List<MediaItem> items) {
    final used = {for (final i in items) i.group};
    return {
      ...?_groupOrder[t]?.where(used.contains),
      ...used,
    }.toList();
  }

  /// Kilit durumundan bağımsız tüm gruplar (Ayarlar'daki grup listesi için).
  List<String> allGroupsOf(ContentType t) {
    final src = switch (t) {
      ContentType.live => _live,
      ContentType.movie => _movies,
      ContentType.series => _series,
    };
    return _orderedGroups(t, src);
  }

  Map<String, MediaItem> get _byKey => {
        for (final i in [..._live, ..._movies, ..._series]) i.favKey: i
      };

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

  Future<void> clearFavorites() async {
    final s = active;
    favorites = {};
    notifyListeners();
    if (s != null) await storage.saveFavorites(s.id, {});
  }

  List<MediaItem> itemsOfList(CustomList l) {
    final map = _byKey;
    return [
      for (final k in l.keys)
        if (map[k] != null && !isHidden(map[k]!)) map[k]!
    ];
  }

  Future<void> _saveLists() async {
    notifyListeners();
    final s = active;
    if (s != null) await storage.saveCustomLists(s.id, customLists);
  }

  Future<CustomList> createList(String name) async {
    final l = CustomList(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name.trim());
    customLists = [...customLists, l];
    await _saveLists();
    return l;
  }

  Future<void> renameList(CustomList l, String name) async {
    customLists = [
      for (final e in customLists)
        e.id == l.id ? e.copyWith(name: name.trim()) : e
    ];
    await _saveLists();
  }

  Future<void> deleteList(CustomList l) async {
    customLists = customLists.where((e) => e.id != l.id).toList();
    await _saveLists();
  }

  bool isInList(CustomList l, MediaItem i) => l.keys.contains(i.favKey);

  Future<void> toggleInList(CustomList l, MediaItem i) async {
    customLists = [
      for (final e in customLists)
        if (e.id != l.id)
          e
        else
          e.copyWith(
              keys: e.keys.contains(i.favKey)
                  ? (List.of(e.keys)..remove(i.favKey))
                  : [...e.keys, i.favKey])
    ];
    await _saveLists();
  }

  Future<void> moveInList(CustomList l, int from, int to) async {
    final keys = List.of(itemsOfList(l).map((e) => e.favKey));
    if (from < 0 || from >= keys.length) return;
    final k = keys.removeAt(from);
    keys.insert(to.clamp(0, keys.length), k);
    // Gizli öğeleri listenin sonunda koru.
    final rest = l.keys.where((x) => !keys.contains(x));
    customLists = [
      for (final e in customLists)
        e.id == l.id ? e.copyWith(keys: [...keys, ...rest]) : e
    ];
    await _saveLists();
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
      'ı': 'i',
      'İ': 'i',
      'ş': 's',
      'Ş': 's',
      'ğ': 'g',
      'Ğ': 'g',
      'ü': 'u',
      'Ü': 'u',
      'ö': 'o',
      'Ö': 'o',
      'ç': 'c',
      'Ç': 'c',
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
  const IptvScope(
      {super.key, required IptvController controller, required super.child})
      : super(notifier: controller);

  static IptvController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<IptvScope>()!.notifier!;
}
