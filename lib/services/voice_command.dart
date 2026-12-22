import '../models/models.dart';
import '../state/iptv_controller.dart';

enum VoiceAction { play, group, next, previous }

/// Söylenen cümlenin uygulamadaki karşılığı. Yapay zekâ servisi kullanmaz;
/// cümle cihazda kurallarla çözülür.
class VoiceCommand {
  final VoiceAction action;

  /// Aranacak ad; "filmleri göster" gibi genel isteklerde boştur.
  final String query;

  /// Söylendiyse içerik türü ("... filmini aç").
  final ContentType? type;

  const VoiceCommand(this.action, {this.query = '', this.type});

  static const _verbs = {
    'ac', 'acar', 'acin', 'acsana', 'acabilir', 'misin', 'misiniz', 'izle', //
    'izleyelim', 'izlemek', 'istiyorum', 'oynat', 'baslat', 'goster',
    'gosterir', 'getir', 'gec', 'bul', 'lutfen'
  };
  static const _openers = {'bana', 'lutfen', 'hadi', 'haydi', 'simdi'};
  static const _caseEndings = {'yi', 'yu', 'ye', 'ya'};
  static const _typeWords = <String, ContentType>{
    'filmini': ContentType.movie,
    'filmi': ContentType.movie,
    'dizisini': ContentType.series,
    'dizisi': ContentType.series,
    'kanalini': ContentType.live,
    'kanalina': ContentType.live,
    'kanali': ContentType.live,
  };
  static const _groupWords = <String, ContentType>{
    'kanallarini': ContentType.live,
    'kanallarina': ContentType.live,
    'kanallari': ContentType.live,
    'kanallar': ContentType.live,
    'grubunu': ContentType.live,
    'grubu': ContentType.live,
    'filmlerini': ContentType.movie,
    'filmleri': ContentType.movie,
    'filmler': ContentType.movie,
    'dizilerini': ContentType.series,
    'dizileri': ContentType.series,
    'diziler': ContentType.series,
  };

  static VoiceCommand parse(String text) {
    // "Show TV'yi" -> "Show TV"
    final plain = text.replaceAll(RegExp(r"['’`]\p{L}+", unicode: true), ' ');
    final n = _plain(plain);
    if (RegExp(r'\b(sonraki|siradaki|diger) kanal').hasMatch(n) ||
        n.contains('kanali degistir')) {
      return const VoiceCommand(VoiceAction.next);
    }
    if (RegExp(r'\bonceki kanal').hasMatch(n)) {
      return const VoiceCommand(VoiceAction.previous);
    }
    var w = n.split(' ').where((e) => e.isNotEmpty).toList();
    final all = List.of(w);
    while (w.isNotEmpty && _verbs.contains(w.last)) {
      w.removeLast();
    }
    while (w.length > 1 && _openers.contains(w.first)) {
      w.removeAt(0);
    }
    if (w.isEmpty) w = all;
    final last = w.last;
    if (_groupWords.containsKey(last)) {
      return VoiceCommand(VoiceAction.group,
          query: w.take(w.length - 1).join(' '), type: _groupWords[last]);
    }
    ContentType? type;
    if (w.length > 1 && _typeWords.containsKey(last)) {
      type = _typeWords[last];
      w.removeLast();
    }
    if (w.length > 1 && _caseEndings.contains(w.last)) w.removeLast();
    return VoiceCommand(VoiceAction.play, query: w.join(' '), type: type);
  }

  /// Küçük harf, Türkçe karaktersiz, noktalamasız metin.
  static String _plain(String s) => IptvController.normalize(s)
      .replaceAll('\u0307', '')
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
      .trim();

  static const _numbers = {
    'sifir': '0', 'bir': '1', 'iki': '2', 'uc': '3', 'dort': '4', //
    'bes': '5', 'alti': '6', 'yedi': '7', 'sekiz': '8', 'dokuz': '9',
    'on': '10'
  };
  static const _quality = {
    'hd', 'fhd', 'uhd', 'sd', 'qhd', '4k', '8k', 'hevc', 'h264', 'h265', //
    'x265', 'raw', '1080p', '720p', '576p', '50fps', '60fps', 'yedek',
    'backup'
  };

  /// Adı karşılaştırılabilir parçalara ayırır: "TR: TRT1 FHD" -> [trt, 1].
  static List<String> tokens(String name) {
    final noPrefix = name
        .replaceFirst(
            RegExp(r'^\s*[|\[(]?\s*(tr|tur)\s*[|\]):-]+\s*',
                caseSensitive: false),
            '')
        .replaceAll(RegExp('[\u1D00-\u1DBF]'), ' ');
    final out = <String>[];
    for (final t in _plain(noPrefix).split(' ')) {
      if (t.isEmpty || _quality.contains(t)) continue;
      for (final m
          in RegExp(r'\p{N}+|\p{L}+', unicode: true).allMatches(t)) {
        final part = m.group(0)!;
        out.add(_numbers[part] ?? part);
      }
    }
    return out;
  }

  /// 0-100 arası benzerlik; 100 aynı ad demektir.
  static double score(List<String> name, List<String> query,
      {bool fuzzy = false}) {
    if (name.isEmpty || query.isEmpty) return 0;
    final a = name.join(), b = query.join();
    if (a == b) return 100;
    final extra = (name.length - query.length).clamp(0, 10);
    for (var i = 0; i + query.length <= name.length; i++) {
      var same = true;
      for (var j = 0; j < query.length && same; j++) {
        same = name[i + j] == query[j];
      }
      if (same) return (i == 0 ? 85.0 : 70.0) - extra;
    }
    if (query.length > 1 && query.every(name.contains)) return 55.0 - extra;
    if (b.length >= 4 && a.startsWith(b)) {
      final digit = RegExp(r'[0-9]');
      if (!(digit.hasMatch(a[b.length]) && digit.hasMatch(b[b.length - 1]))) {
        return 50;
      }
    }
    if (!fuzzy || b.length < 4 || (a.length - b.length).abs() > 3) return 0;
    // TRT 1 ile TRT 2 birbirine benzer sayılmasın.
    String digits(String s) => s.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits(a) != digits(b)) return 0;
    final longest = a.length > b.length ? a.length : b.length;
    final sim = 1 - _distance(a, b) / longest;
    return sim >= 0.72 ? 45 * sim : 0;
  }

  static int _distance(String a, String b) {
    var prev = List.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final cur = List.filled(b.length + 1, i);
      for (var j = 1; j <= b.length; j++) {
        final sub = prev[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1);
        final gap = (prev[j] < cur[j - 1] ? prev[j] : cur[j - 1]) + 1;
        cur[j] = sub < gap ? sub : gap;
      }
      prev = cur;
    }
    return prev[b.length];
  }
}

/// Bir sesli isteğe uyan içerikler.
class VoiceMatches {
  final double score;
  final List<MediaItem> items;
  const VoiceMatches(this.score, this.items);

  /// Sormadan açılabilecek kadar kesin mi?
  bool get certain => items.length == 1 && score >= 50;

  static VoiceMatches find(List<MediaItem> pool, String query) {
    final q = VoiceCommand.tokens(query);
    if (q.isEmpty) return const VoiceMatches(0, []);
    final names = [for (final i in pool) VoiceCommand.tokens(i.name)];
    for (final fuzzy in const [false, true]) {
      final scores = [
        for (final n in names) VoiceCommand.score(n, q, fuzzy: fuzzy)
      ];
      final best = scores.fold(0.0, (a, b) => a > b ? a : b);
      if (best <= 0) continue;
      final limit = best == 100 ? 100 : best - 15;
      var found = [
        for (var i = 0; i < pool.length; i++)
          if (scores[i] > 0 && scores[i] >= limit) (scores[i], i)
      ]..sort((a, b) =>
          a.$1 == b.$1 ? a.$2.compareTo(b.$2) : b.$1.compareTo(a.$1));
      // Aynı adda hem kanal hem film varsa kanal istenmiştir.
      if (best == 100 &&
          found.any((e) => pool[e.$2].type == ContentType.live)) {
        found = found
            .where((e) => pool[e.$2].type == ContentType.live)
            .toList();
      }
      return VoiceMatches(best, [for (final e in found.take(30)) pool[e.$2]]);
    }
    return const VoiceMatches(0, []);
  }

  /// Adında aranan sözcüklerin hepsi geçen gruplar.
  static List<String> groups(List<String> names, String query) {
    final q = VoiceCommand.tokens(query);
    if (q.isEmpty) return const [];
    return [
      for (final g in names)
        if (q.every((w) => VoiceCommand.tokens(g)
            .any((t) => t == w || (w.length >= 4 && t.startsWith(w)))))
          g
    ];
  }
}
