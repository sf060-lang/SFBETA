import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Hız testinin anlık durumu.
class SpeedProgress {
  final String phase; // ping, download, upload, done
  final double? pingMs;
  final double? jitterMs;
  final double? downloadMbps;
  final double? uploadMbps;

  /// Şu an ölçülen aşamanın anlık hızı.
  final double current;

  /// Aşamanın ilerlemesi (0-1).
  final double progress;

  const SpeedProgress({
    required this.phase,
    this.pingMs,
    this.jitterMs,
    this.downloadMbps,
    this.uploadMbps,
    this.current = 0,
    this.progress = 0,
  });
}

class SpeedTestException implements Exception {
  final String message;
  SpeedTestException(this.message);
  @override
  String toString() => message;
}

/// Cloudflare'in herkese açık hız ölçüm uç noktalarıyla internet hızını ölçer.
class SpeedTest {
  final http.Client Function() newClient;
  final Duration downloadTime;
  final Duration uploadTime;
  final int streams;
  static const host = 'speed.cloudflare.com';

  SpeedTest({
    http.Client Function()? newClient,
    this.downloadTime = const Duration(seconds: 8),
    this.uploadTime = const Duration(seconds: 6),
    this.streams = 4,
  }) : newClient = newClient ?? http.Client.new;

  bool _cancelled = false;
  final _clients = <http.Client>[];

  void cancel() {
    _cancelled = true;
    for (final c in _clients) {
      c.close();
    }
    _clients.clear();
  }

  static double mbps(int bytes, Duration d) {
    final s = d.inMicroseconds / 1e6;
    if (s <= 0) return 0;
    return bytes * 8 / s / 1e6;
  }

  http.Client _client() {
    final c = newClient();
    _clients.add(c);
    return c;
  }

  /// Ping, indirme ve yükleme hızını sırayla ölçer; her adımda [onProgress]
  /// çağrılır.
  Future<SpeedProgress> run(void Function(SpeedProgress p) onProgress) async {
    _cancelled = false;
    try {
      final (ping, jitter) = await measurePing();
      var state =
          SpeedProgress(phase: 'download', pingMs: ping, jitterMs: jitter);
      onProgress(state);
      final down = await measureDownload((cur, prog) => onProgress(
          SpeedProgress(
              phase: 'download',
              pingMs: ping,
              jitterMs: jitter,
              current: cur,
              progress: prog)));
      if (_cancelled) throw SpeedTestException('Test durduruldu.');
      state = SpeedProgress(
          phase: 'upload', pingMs: ping, jitterMs: jitter, downloadMbps: down);
      onProgress(state);
      double? up;
      try {
        up = await measureUpload((cur, prog) => onProgress(SpeedProgress(
            phase: 'upload',
            pingMs: ping,
            jitterMs: jitter,
            downloadMbps: down,
            current: cur,
            progress: prog)));
      } on SpeedTestException {
        if (_cancelled) rethrow;
        up = null; // Yükleme ölçülemezse indirme sonucu yine gösterilir.
      }
      if (_cancelled) throw SpeedTestException('Test durduruldu.');
      final done = SpeedProgress(
          phase: 'done',
          pingMs: ping,
          jitterMs: jitter,
          downloadMbps: down,
          uploadMbps: up,
          progress: 1);
      onProgress(done);
      return done;
    } finally {
      for (final c in _clients) {
        c.close();
      }
      _clients.clear();
    }
  }

  /// Gecikmeyi (ms) ve dalgalanmayı ölçer.
  Future<(double, double)> measurePing({int count = 6}) async {
    final client = _client();
    final times = <double>[];
    for (var i = 0; i < count && !_cancelled; i++) {
      final sw = Stopwatch()..start();
      try {
        final r = await client
            .get(Uri.https(host, '/__down', {'bytes': '0'}))
            .timeout(const Duration(seconds: 5));
        sw.stop();
        if (r.statusCode == 200) times.add(sw.elapsedMicroseconds / 1000);
      } catch (_) {}
    }
    if (times.isEmpty) {
      throw SpeedTestException(
          'Hız testi sunucusuna bağlanılamadı. İnternet bağlantını kontrol et.');
    }
    // İlk istek bağlantı kurulumunu içerir; varsa atla.
    final t = times.length > 2 ? times.sublist(1) : times;
    final sorted = [...t]..sort();
    final median = sorted[sorted.length ~/ 2];
    var jitter = 0.0;
    for (var i = 1; i < t.length; i++) {
      jitter += (t[i] - t[i - 1]).abs();
    }
    jitter = t.length > 1 ? jitter / (t.length - 1) : 0;
    return (median, jitter);
  }

  /// İndirme hızını (Mbps) ölçer.
  Future<double> measureDownload(
      void Function(double current, double progress) onProgress) async {
    var bytes = 0;
    var errors = 0;
    final sw = Stopwatch()..start();
    final end = downloadTime;

    Future<void> worker() async {
      final client = _client();
      while (!_cancelled && sw.elapsed < end) {
        try {
          final req = http.Request(
              'GET', Uri.https(host, '/__down', {'bytes': '25000000'}));
          final res =
              await client.send(req).timeout(const Duration(seconds: 10));
          if (res.statusCode != 200) {
            errors++;
            await res.stream.drain<void>();
            if (errors > 6) return;
            continue;
          }
          await for (final chunk in res.stream) {
            bytes += chunk.length;
            if (_cancelled || sw.elapsed >= end) break;
          }
        } catch (_) {
          if (_cancelled || sw.elapsed >= end) return;
          errors++;
          if (errors > 6) return;
        }
      }
    }

    final ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      onProgress(mbps(bytes, sw.elapsed),
          min(1, sw.elapsedMilliseconds / end.inMilliseconds));
    });
    try {
      await Future.wait([for (var i = 0; i < streams; i++) worker()])
          .timeout(end + const Duration(seconds: 6), onTimeout: () => []);
    } finally {
      ticker.cancel();
      sw.stop();
    }
    if (bytes == 0) {
      throw SpeedTestException(
          'İndirme hızı ölçülemedi. Bağlantını kontrol et.');
    }
    return mbps(bytes, sw.elapsed);
  }

  /// Yükleme hızını (Mbps) ölçer.
  Future<double> measureUpload(
      void Function(double current, double progress) onProgress) async {
    var bytes = 0;
    var errors = 0;
    final sw = Stopwatch()..start();
    final end = uploadTime;
    final rnd = Random();
    final body = Uint8List.fromList(
        List<int>.generate(1000000, (_) => rnd.nextInt(256)));

    Future<void> worker() async {
      final client = _client();
      while (!_cancelled && sw.elapsed < end) {
        try {
          final r = await client
              .post(Uri.https(host, '/__up'),
                  headers: {'Content-Type': 'application/octet-stream'},
                  body: body)
              .timeout(const Duration(seconds: 15));
          if (r.statusCode >= 200 && r.statusCode < 300) {
            bytes += body.length;
            onProgress(mbps(bytes, sw.elapsed),
                min(1, sw.elapsedMilliseconds / end.inMilliseconds));
          } else {
            errors++;
            if (errors > 4) return;
          }
        } catch (_) {
          if (_cancelled) return;
          errors++;
          if (errors > 4) return;
        }
      }
    }

    try {
      await Future.wait(
              [for (var i = 0; i < max(2, streams - 1); i++) worker()])
          .timeout(end + const Duration(seconds: 16), onTimeout: () => []);
    } finally {
      sw.stop();
    }
    if (bytes == 0) {
      throw SpeedTestException('Yükleme hızı ölçülemedi.');
    }
    return mbps(bytes, sw.elapsed);
  }
}

/// İndirme hızına göre IPTV için kısa değerlendirme.
String iptvVerdict(double mbps) {
  if (mbps >= 25) return 'Çok iyi: 4K yayınlar bile rahat oynar.';
  if (mbps >= 10) return 'İyi: Full HD yayınlar takılmadan oynar.';
  if (mbps >= 5) return 'Orta: HD yayınlar oynar, 4K takılabilir.';
  if (mbps >= 2.5) return 'Zayıf: SD yayınlar oynar, HD takılabilir.';
  return 'Çok zayıf: yayınlar donabilir.';
}
