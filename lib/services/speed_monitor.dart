/// Yayının gerçek hızda ilerleyip ilerlemediği.
enum PlaybackSpeed { normal, slow }

/// Oynatma konumunu gerçek saatle karşılaştırarak ağır çekimi yakalar.
///
/// Yayın 10 saniyede yalnızca 7 saniye ilerliyorsa cihaz yetişemiyor
/// demektir. Kısa takılmalar ve ara belleğe alma ağır çekim sayılmaz.
class SpeedMonitor {
  /// Bir ölçümün süresi.
  static const window = Duration(seconds: 6);

  /// Bu oranın altı ağır çekim sayılır.
  static const threshold = 0.85;

  /// Ağır çekim kararı için art arda gereken yavaş ölçüm sayısı.
  static const neededWindows = 2;

  Duration? _lastPosition;
  Duration? _lastClock;
  int _media = 0;
  int _wall = 0;
  int _slowWindows = 0;

  void reset() {
    _lastPosition = null;
    _lastClock = null;
    _media = 0;
    _wall = 0;
    _slowWindows = 0;
  }

  /// Bir örnek ekler. [clock] sürekli ilerleyen bir sayaçtır. [steady],
  /// yayın duraklatılmamış ve ara belleğe alınmıyorsa true olmalıdır.
  /// Ölçüm tamamlanınca sonucu, tamamlanmadıysa null döner.
  PlaybackSpeed? add(Duration position, Duration clock,
      {required bool steady}) {
    if (!steady) {
      reset();
      return null;
    }
    final lastPosition = _lastPosition;
    final lastClock = _lastClock;
    _lastPosition = position;
    _lastClock = clock;
    if (lastPosition == null || lastClock == null) return null;

    final wall = (clock - lastClock).inMilliseconds;
    final media = (position - lastPosition).inMilliseconds;
    // Uygulama arka plandayken geçen süre ölçülmez.
    if (wall <= 0 || wall > 5000) return null;
    // Geri ya da ileri sıçrama (HLS penceresinin kayması, zaman damgası
    // atlaması) ve tamamen durma ağır çekim değildir.
    if (media <= wall * 0.05 || media > wall * 2) return null;

    _wall += wall;
    _media += media;
    if (_wall < window.inMilliseconds) return null;

    final slow = _media / _wall < threshold;
    _wall = 0;
    _media = 0;
    if (!slow) {
      _slowWindows = 0;
      return PlaybackSpeed.normal;
    }
    _slowWindows++;
    if (_slowWindows < neededWindows) return null;
    _slowWindows = 0;
    return PlaybackSpeed.slow;
  }
}
