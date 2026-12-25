import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/playback.dart';
import '../services/radio.dart';
import '../services/radio_output.dart';
import '../services/storage.dart';

enum RadioStatus { connecting, playing, failed }

/// Çalan radyo ve favori radyolar. Ekran değişse de radyo çalmayı sürdürür;
/// kanal, film ya da dizi açılınca susar.
class RadioController extends ChangeNotifier {
  final Storage storage;
  final RadioDirectory directory;
  final RadioOutput _main;

  /// Ana oynatıcı açamazsa denenen ikinci oynatıcı.
  final RadioOutput? _backup;

  RadioController(this.storage,
      {RadioDirectory? directory, RadioOutput? output, RadioOutput? backup})
      : directory = directory ?? RadioDirectory(),
        _main = output ?? MpvRadioOutput(),
        _backup = backup ??
            (output == null && DeviceRadioOutput.supported
                ? DeviceRadioOutput()
                : null) {
    for (final o in [_main, if (_backup != null) _backup]) {
      o.onStarted = () => _onStarted(o);
      o.onEnded = () => _onEnded(o);
    }
  }

  RadioStation? current;
  RadioStatus status = RadioStatus.connecting;
  List<RadioStation> favorites = [];

  /// Süren açma isteği; eskiyen istekler yok sayılır.
  int _request = 0;

  /// Kaçıncı yol deneniyor ([_ways]).
  int _way = 0;
  RadioOutput? _active;

  /// Dizinin bildirdiği güncel adres.
  String? _fresh;
  bool _reconnected = false;
  bool _disposed = false;
  Timer? _limit;
  Timer? _steady;

  Future<void> init() async {
    favorites = await storage.loadRadioFavorites();
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _set(RadioStatus s) {
    status = s;
    _notify();
  }

  /// Radyoyu açmak için sırayla denenen oynatıcı ve adresler.
  List<(RadioOutput, String)> _ways(RadioStation s) => [
        (_main, s.url),
        if (_backup != null) (_backup, s.url),
        for (final u in [s.source, _fresh])
          if (u != null && u != s.url) (_main, u),
      ];

  Future<void> play(RadioStation s) async {
    _reconnected = false;
    _way = 0;
    _fresh = null;
    Playback.beforeOpen = stop;
    current = s;
    directory.countClick(s).then((url) {
      if (current == s) _fresh = url;
    }).ignore();
    await _open(s);
  }

  Future<void> _open(RadioStation s) async {
    final id = ++_request;
    _limit?.cancel();
    _steady?.cancel();
    final before = _active;
    final (output, url) = _ways(s)[_way];
    _active = output;
    _set(RadioStatus.connecting);
    _limit = Timer(const Duration(seconds: 15), () => _next(id));
    if (before != null && before != output) before.stop().ignore();
    try {
      await output.open(url);
    } catch (_) {
      _next(id);
    }
  }

  /// Bu yol olmadı: sıradakini dener, kalmadıysa hata gösterir.
  void _next(int id) {
    final s = current;
    if (id != _request || s == null || status != RadioStatus.connecting) {
      return;
    }
    if (_way + 1 < _ways(s).length) {
      _way++;
      _open(s);
    } else {
      _fail();
    }
  }

  void _fail() {
    _request++;
    _limit?.cancel();
    _steady?.cancel();
    _set(RadioStatus.failed);
    _active?.stop().ignore();
  }

  void _onStarted(RadioOutput o) {
    if (o != _active || current == null || status != RadioStatus.connecting) {
      return;
    }
    _limit?.cancel();
    // Bir süre düzgün çalan radyo sonra koparsa yeniden bağlanılabilsin.
    _steady = Timer(const Duration(seconds: 30), () => _reconnected = false);
    _set(RadioStatus.playing);
  }

  /// Canlı radyo bitmez: çalarken kopan yayına yeniden bağlanılır. Hemen
  /// yine koparsa hata gösterilir.
  void _onEnded(RadioOutput o) {
    final s = current;
    if (o != _active || s == null) return;
    if (status == RadioStatus.connecting) {
      _next(_request);
    } else if (status == RadioStatus.playing) {
      if (_reconnected) {
        _fail();
      } else {
        _reconnected = true;
        _open(s);
      }
    }
  }

  Future<void> stop() async {
    if (current == null) return;
    _request++;
    _limit?.cancel();
    _steady?.cancel();
    current = null;
    _notify();
    try {
      await _active?.stop();
    } catch (_) {}
  }

  bool isFavorite(RadioStation s) => favorites.any((f) => f.id == s.id);

  Future<void> toggleFavorite(RadioStation s) async {
    favorites = isFavorite(s)
        ? [
            for (final f in favorites)
              if (f.id != s.id) f
          ]
        : [...favorites, s];
    _notify();
    await storage.saveRadioFavorites(favorites);
  }

  @override
  void dispose() {
    _disposed = true;
    _limit?.cancel();
    _steady?.cancel();
    _main.dispose().ignore();
    _backup?.dispose().ignore();
    super.dispose();
  }
}
