/// SFBETA veri modelleri.
library;

enum ContentType { live, movie, series }

enum SourceType { m3u, xtream }

/// Kullanıcının eklediği IPTV kaynağı. Yalnızca cihazda saklanır.
class IptvSource {
  final String id;
  final String name;
  final SourceType type;

  /// M3U için liste adresi (http/https) ya da yerel dosya yolu.
  final String? m3uUrl;

  /// Xtream Codes için sunucu adresi, kullanıcı adı ve şifre.
  final String? server;
  final String? username;
  final String? password;

  /// İsteğe bağlı XMLTV yayın rehberi adresi.
  final String? epgUrl;

  /// SFBETA aboneliği mi? Sunucu adresi uygulamadan gelir, kullanıcıya
  /// gösterilmez.
  final bool subscription;

  /// SFBETA abonelerinin sunucusu. Adres koda yazılmaz; derlenirken
  /// GitHub'daki SFBETA_SERVER gizli değerinden gelir.
  static const subscriptionServer = String.fromEnvironment('SFBETA_SERVER');

  /// Yalnızca kullanıcı adı ve parolayla açılan SFBETA aboneliği.
  const IptvSource.subscription({
    required this.id,
    required this.name,
    required String this.username,
    required String this.password,
  })  : type = SourceType.xtream,
        server = subscriptionServer,
        m3uUrl = null,
        epgUrl = null,
        subscription = true;

  const IptvSource({
    required this.id,
    required this.name,
    required this.type,
    this.m3uUrl,
    this.server,
    this.username,
    this.password,
    this.epgUrl,
    this.subscription = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'm3uUrl': m3uUrl,
        // Abonelikte adres saklanmaz; sunucu değişirse yeni sürümle güncellenir.
        'server': subscription ? null : server,
        if (subscription) 'subscription': true,
        'username': username,
        'password': password,
        'epgUrl': epgUrl,
      };

  factory IptvSource.fromJson(Map<String, dynamic> j) => IptvSource(
        subscription: j['subscription'] == true,
        id: j['id'] as String,
        name: j['name'] as String,
        type: SourceType.values.byName(j['type'] as String),
        m3uUrl: j['m3uUrl'] as String?,
        server: j['subscription'] == true
            ? subscriptionServer
            : j['server'] as String?,
        username: j['username'] as String?,
        password: j['password'] as String?,
        epgUrl: j['epgUrl'] as String?,
      );
}

/// Aboneliğin sunucudan okunan süre bilgisi.
class AccountInfo {
  /// Bitiş tarihi; null ise süresizdir.
  final DateTime? expiresAt;

  /// Sunucunun bildirdiği durum (Active, Expired, Banned...).
  final String status;

  const AccountInfo({this.expiresAt, this.status = ''});

  /// Bu süreden az kalınca uyarı gösterilir.
  static const warnBefore = Duration(days: 7);

  bool isExpired(DateTime now) =>
      status.toLowerCase() == 'expired' ||
      (expiresAt != null && !expiresAt!.isAfter(now));

  bool needsWarning(DateTime now) =>
      isExpired(now) ||
      (expiresAt != null && expiresAt!.difference(now) < warnBefore);

  /// 28.12.2026 biçiminde bitiş tarihi.
  String get dateText {
    final t = expiresAt?.toLocal();
    if (t == null) return 'Süresiz';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(t.day)}.${two(t.month)}.${t.year}';
  }

  /// Kalan süre: "6 gün kaldı", "5 saat kaldı", "süresi doldu".
  String remainingText(DateTime now) {
    if (isExpired(now)) return 'süresi doldu';
    if (expiresAt == null) return '';
    final left = expiresAt!.difference(now);
    if (left.inDays > 0) return '${left.inDays} gün kaldı';
    if (left.inHours > 0) return '${left.inHours} saat kaldı';
    return '1 saatten az kaldı';
  }

  Map<String, dynamic> toJson() => {
        'expiresAt': expiresAt?.millisecondsSinceEpoch,
        'status': status,
      };

  factory AccountInfo.fromJson(Map<String, dynamic> j) {
    final ms = j['expiresAt'] as int?;
    return AccountInfo(
      expiresAt: ms == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true),
      status: (j['status'] as String?) ?? '',
    );
  }
}

/// Canlı kanal, film ya da (M3U'da) tek bir dizi bölümü.
class MediaItem {
  final String id;
  final String name;
  final String url;
  final String? logo;
  final String group;
  final ContentType type;
  final String? epgId;

  /// Xtream'de dizi kimliği (yalnızca type == series için).
  final String? seriesId;

  /// Listede kanala özel istenen HTTP başlıkları (User-Agent, Referer).
  final Map<String, String> headers;

  const MediaItem({
    required this.id,
    required this.name,
    required this.url,
    required this.group,
    required this.type,
    this.logo,
    this.epgId,
    this.seriesId,
    this.headers = const {},
  });

  /// Favoriler için kaynaktan bağımsız sabit anahtar.
  String get favKey => '${type.name}:$id';

  /// Grup kilidi için anahtar.
  String get groupKey => '${type.name}:$group';

  Map<String, dynamic> toJson() => {
        'i': id,
        'n': name,
        'u': url,
        'g': group,
        't': type.index,
        if (logo != null) 'l': logo,
        if (epgId != null) 'e': epgId,
        if (seriesId != null) 's': seriesId,
        if (headers.isNotEmpty) 'h': headers,
      };

  factory MediaItem.fromJson(Map<String, dynamic> j) => MediaItem(
        id: j['i'] as String,
        name: j['n'] as String,
        url: j['u'] as String,
        group: j['g'] as String,
        type: ContentType.values[j['t'] as int],
        logo: j['l'] as String?,
        epgId: j['e'] as String?,
        seriesId: j['s'] as String?,
        headers:
            j['h'] == null ? const {} : Map<String, String>.from(j['h'] as Map),
      );

  MediaItem withEpgId(String? id) => MediaItem(
        id: this.id,
        name: name,
        url: url,
        group: group,
        type: type,
        logo: logo,
        epgId: id,
        seriesId: seriesId,
        headers: headers,
      );
}

/// Kullanıcının kendi oluşturduğu kanal listesi.
class CustomList {
  final String id;
  final String name;
  final List<String> keys; // MediaItem.favKey değerleri

  const CustomList(
      {required this.id, required this.name, this.keys = const []});

  CustomList copyWith({String? name, List<String>? keys}) =>
      CustomList(id: id, name: name ?? this.name, keys: keys ?? this.keys);

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'keys': keys};

  factory CustomList.fromJson(Map<String, dynamic> j) => CustomList(
        id: j['id'] as String,
        name: j['name'] as String,
        keys: List<String>.from(j['keys'] as List? ?? const []),
      );
}

/// Yetişkin içerik olduğu tahmin edilen grup ya da kanal adları.
class AdultFilter {
  /// Büyük/küçük harf ayrımı kapalıyken de "İ" ile "i" eşleşmez; ayrıca yazılır.
  static final _words = RegExp(
    r'(xxx|\badult|yet[iıİ][sş]k[iıİ]n|\+ ?18|18 ?\+|porn|erot[iıİ]k|erotic|playboy|hustler|brazzers|for adults|\bsexy?\b)',
    caseSensitive: false,
  );

  static bool looksAdult(String text) => _words.hasMatch(text);
}

class Episode {
  final String id;
  final String title;
  final int season;
  final int number;
  final String url;
  final String? plot;

  const Episode({
    required this.id,
    required this.title,
    required this.season,
    required this.number,
    required this.url,
    this.plot,
  });
}

class EpgProgram {
  final String channelId;
  final String title;
  final String? description;
  final DateTime start;
  final DateTime stop;

  const EpgProgram({
    required this.channelId,
    required this.title,
    required this.start,
    required this.stop,
    this.description,
  });

  bool isNow(DateTime t) => !t.isBefore(start) && t.isBefore(stop);
}

/// Canlı yayınlarda Xtream sunucusundan istenecek biçim.
enum LiveFormat { ts, m3u8 }

/// Yayın isteklerinde gönderilecek tarayıcı kimliği (User-Agent).
enum UserAgentMode { vlc, player, custom }

/// Oynatıcı motoru. Otomatik: Android'de canlı kanallar ExoPlayer ile,
/// diğerleri MPV ile oynar.
enum PlayerEngine { auto, exo, mpv, vlc }

/// Yayını açabilen oynatıcılar.
enum VideoEngine {
  exo('ExoPlayer'),
  mpv('MPV'),
  vlc('VLC'),

  /// MPV, donanım çözücü kullanmadan.
  mpvSoft('MPV (yazılım)'),

  /// Android'in kendi oynatıcısı.
  system('Android oynatıcı');

  final String label;
  const VideoEngine(this.label);

  bool get isMpv => this == mpv || this == mpvSoft;
}

class AppSettings {
  final LiveFormat liveFormat;
  final UserAgentMode userAgentMode;
  final String customUserAgent;
  final bool autoEpg;
  final bool autoRetryOtherFormat;
  final int networkTimeoutSeconds;
  final bool autoRefreshDaily;
  final bool autoUpdateCheck;
  final PlayerEngine playerEngine;

  const AppSettings({
    this.liveFormat = LiveFormat.ts,
    this.userAgentMode = UserAgentMode.vlc,
    this.customUserAgent = '',
    this.autoEpg = true,
    this.autoRetryOtherFormat = true,
    this.networkTimeoutSeconds = 30,
    this.autoRefreshDaily = true,
    this.autoUpdateCheck = true,
    this.playerEngine = PlayerEngine.auto,
  });

  static const vlcUserAgent = 'VLC/3.0.21 LibVLC/3.0.21';
  static const playerUserAgent = 'SFBETA/1.1';

  String get userAgent => switch (userAgentMode) {
        UserAgentMode.vlc => vlcUserAgent,
        UserAgentMode.player => playerUserAgent,
        UserAgentMode.custom => customUserAgent.trim().isEmpty
            ? vlcUserAgent
            : customUserAgent.trim(),
      };

  AppSettings copyWith({
    LiveFormat? liveFormat,
    UserAgentMode? userAgentMode,
    String? customUserAgent,
    bool? autoEpg,
    bool? autoRetryOtherFormat,
    int? networkTimeoutSeconds,
    bool? autoRefreshDaily,
    bool? autoUpdateCheck,
    PlayerEngine? playerEngine,
  }) =>
      AppSettings(
        liveFormat: liveFormat ?? this.liveFormat,
        userAgentMode: userAgentMode ?? this.userAgentMode,
        customUserAgent: customUserAgent ?? this.customUserAgent,
        autoEpg: autoEpg ?? this.autoEpg,
        autoRetryOtherFormat: autoRetryOtherFormat ?? this.autoRetryOtherFormat,
        networkTimeoutSeconds:
            networkTimeoutSeconds ?? this.networkTimeoutSeconds,
        autoRefreshDaily: autoRefreshDaily ?? this.autoRefreshDaily,
        autoUpdateCheck: autoUpdateCheck ?? this.autoUpdateCheck,
        playerEngine: playerEngine ?? this.playerEngine,
      );

  /// Oynatma ayarlarını ilk hâline döndürür. Güncelleme ve rehber seçimleri
  /// oynatmayla ilgili olmadığı için korunur.
  AppSettings resetPlayback() => AppSettings(
        autoEpg: autoEpg,
        autoRefreshDaily: autoRefreshDaily,
        autoUpdateCheck: autoUpdateCheck,
      );

  Map<String, dynamic> toJson() => {
        'liveFormat': liveFormat.name,
        'userAgentMode': userAgentMode.name,
        'customUserAgent': customUserAgent,
        'autoEpg': autoEpg,
        'autoRetryOtherFormat': autoRetryOtherFormat,
        'networkTimeoutSeconds': networkTimeoutSeconds,
        'autoRefreshDaily': autoRefreshDaily,
        'autoUpdateCheck': autoUpdateCheck,
        'playerEngine': playerEngine.name,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) {
    const d = AppSettings();
    T pick<T extends Enum>(List<T> values, Object? v, T fallback) =>
        values.where((e) => e.name == v).firstOrNull ?? fallback;
    return AppSettings(
      liveFormat: pick(LiveFormat.values, j['liveFormat'], d.liveFormat),
      userAgentMode:
          pick(UserAgentMode.values, j['userAgentMode'], d.userAgentMode),
      customUserAgent: (j['customUserAgent'] as String?) ?? '',
      autoEpg: (j['autoEpg'] as bool?) ?? d.autoEpg,
      autoRetryOtherFormat:
          (j['autoRetryOtherFormat'] as bool?) ?? d.autoRetryOtherFormat,
      networkTimeoutSeconds:
          (j['networkTimeoutSeconds'] as int?) ?? d.networkTimeoutSeconds,
      autoRefreshDaily: (j['autoRefreshDaily'] as bool?) ?? d.autoRefreshDaily,
      autoUpdateCheck: (j['autoUpdateCheck'] as bool?) ?? d.autoUpdateCheck,
      playerEngine:
          pick(PlayerEngine.values, j['playerEngine'], d.playerEngine),
    );
  }

  /// Xtream canlı yayın adresinde .ts ile .m3u8 arasında geçiş yapar.
  /// Uygun değilse null döner.
  static String? alternateLiveUrl(String url) {
    final m = RegExp(r'^(.*/live/[^/]+/[^/]+/[^/.?]+)\.(ts|m3u8)(\?.*)?$')
        .firstMatch(url);
    if (m == null) return null;
    final other = m.group(2) == 'ts' ? 'm3u8' : 'ts';
    return '${m.group(1)}.$other${m.group(3) ?? ''}';
  }
}
