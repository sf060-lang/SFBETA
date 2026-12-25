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
  final RadioOutput _output;

  RadioController(this.storage,
      {RadioDirectory? directory, RadioOutput? output})
      : directory = directory ?? RadioDirectory(),
        _output = output ?? MpvRadioOutput() {
    _output.onStarted = () {
      if (current == null || status == RadioStatus.playing) return;
      _limit?.cancel();
      _set(RadioStatus.playing);
    };
    _output.onEnded = _onEnded;
  }

  RadioStation? current;
  RadioStatus status = RadioStatus.connecting;
  List<RadioStation> favorites = [];

  /// Süren açma isteği; eskiyen istekler yok sayılır.
  int _request = 0;
  bool _reconnected = false;
  bool _disposed = false;
  Timer? _limit;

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

  Future<void> play(RadioStation s) async {
    _reconnected = false;
    Playback.beforeOpen = stop;
    current = s;
    directory.countClick(s).ignore();
    await _open(s);
  }

  Future<void> _open(RadioStation s) async {
    final id = ++_request;
    _limit?.cancel();
    _set(RadioStatus.connecting);
    _limit = Timer(const Duration(seconds: 20), () => _fail(id));
    try {
      await _output.open(s.url);
    } catch (_) {
      _fail(id);
    }
  }

  void _fail(int id) {
    if (id != _request || current == null) return;
    _limit?.cancel();
    _set(RadioStatus.failed);
    _output.stop().ignore();
  }

  /// Canlı radyo bitmez: çalarken kopan yayına bir kez yeniden bağlanılır.
  void _onEnded() {
    final s = current;
    if (s == null || status == RadioStatus.failed) return;
    if (status == RadioStatus.playing && !_reconnected) {
      _reconnected = true;
      _open(s);
    } else {
      _fail(_request);
    }
  }

  Future<void> stop() async {
    if (current == null) return;
    _request++;
    _limit?.cancel();
    current = null;
    _notify();
    try {
      await _output.stop();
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
    _output.dispose().ignore();
    super.dispose();
  }
}
