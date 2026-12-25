import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/playback.dart';
import '../services/radio.dart';
import '../services/radio_output.dart';
import '../services/radio_session.dart';
import '../services/storage.dart';

enum RadioStatus { connecting, playing, paused, failed }

/// Çalan radyo ve favori radyolar. Ekran değişse de radyo çalmayı sürdürür;
/// kanal, film ya da dizi açılınca susar.
class RadioController extends ChangeNotifier {
  final Storage storage;
  final RadioDirectory directory;
  final RadioOutput _output;
  final RadioSession _session;

  RadioController(this.storage,
      {RadioDirectory? directory, RadioOutput? output, RadioSession? session})
      : directory = directory ?? RadioDirectory(),
        _output = output ?? MpvRadioOutput(),
        _session = session ?? RadioSession() {
    _output.onStarted = () {
      if (current == null || status == RadioStatus.paused) return;
      if (_keepTrying) {
        // Ses bir süre gelmezse yayın kopmuş sayılır.
        _attempts = 0;
        final id = _request;
        _limit?.cancel();
        _limit = Timer(silenceLimit, () => _lost(id));
      } else if (status != RadioStatus.playing) {
        _limit?.cancel();
      }
      if (status != RadioStatus.playing) _set(RadioStatus.playing);
    };
    _output.onEnded = _onEnded;
    _session.onCommand = _onCommand;
  }

  RadioStation? current;
  RadioStatus status = RadioStatus.connecting;
  List<RadioStation> favorites = [];

  /// Süren açma isteği; eskiyen istekler yok sayılır.
  int _request = 0;
  bool _reconnected = false;

  /// Araç Modu: yayın kopunca durdurulana dek yeniden denenir.
  bool _keepTrying = false;
  int _attempts = 0;
  static const silenceLimit = Duration(seconds: 20);
  static const _waits = [1, 2, 4, 8, 15];

  bool get retrying =>
      _keepTrying && _attempts > 0 && status == RadioStatus.connecting;

  /// Önceki/sonraki düğmelerinin gezdiği liste.
  List<RadioStation> _queue = const [];
  bool get canSkip => _queue.length > 1;

  bool _disposed = false;
  Timer? _limit;

  Future<void> init() async {
    favorites = await storage.loadRadioFavorites();
    _notify();
  }

  void _notify() {
    if (_disposed) return;
    _report();
    notifyListeners();
  }

  /// Android'e en son bildirilen durum; değişmedikçe yeniden gönderilmez.
  (String, String, String)? _reported;

  void _report() {
    final s = current;
    final next = s == null
        ? null
        : (
            s.name,
            s.details,
            switch (status) {
              RadioStatus.connecting => 'connecting',
              RadioStatus.playing => 'playing',
              RadioStatus.paused || RadioStatus.failed => 'paused',
            }
          );
    if (next == _reported) return;
    _reported = next;
    if (next == null) {
      _session.hide();
    } else {
      _session.show(title: next.$1, text: next.$2, state: next.$3);
    }
  }

  void _onCommand(String command) {
    switch (command) {
      case 'play':
        resume();
      case 'pause':
        pause();
      case 'next':
        next();
      case 'previous':
        previous();
      case 'stop':
        stop();
      case 'mute':
        _output.setMuted(true).ignore();
      case 'unmute':
        _output.setMuted(false).ignore();
    }
  }

  void _set(RadioStatus s) {
    status = s;
    _notify();
  }

  /// [queue] verilirse önceki/sonraki onun içinde gezer. [keepTrying] açıksa
  /// bağlantı gelene kadar yeniden denenir.
  Future<void> play(RadioStation s,
      {List<RadioStation>? queue, bool? keepTrying}) async {
    _reconnected = false;
    _attempts = 0;
    if (queue != null) _queue = List.of(queue);
    if (keepTrying != null) _keepTrying = keepTrying;
    Playback.beforeOpen = stop;
    current = s;
    if (!s.channel) directory.countClick(s).ignore();
    _output.setMuted(false).ignore();
    await _open(s);
  }

  Future<void> next() => _skip(1);
  Future<void> previous() => _skip(-1);

  Future<void> _skip(int step) async {
    final s = current;
    if (s == null || !canSkip) return;
    final at = _queue.indexWhere((e) => e.id == s.id);
    final to = at < 0 ? 0 : (at + step) % _queue.length;
    await play(_queue[to]);
  }

  /// Canlı yayın bekletilmez: durur, sürdürülünce o andan çalar.
  Future<void> pause() async {
    if (current == null || status == RadioStatus.paused) return;
    _request++;
    _limit?.cancel();
    _set(RadioStatus.paused);
    try {
      await _output.stop();
    } catch (_) {}
  }

  Future<void> resume() async {
    final s = current;
    if (s == null) return;
    if (status == RadioStatus.paused || status == RadioStatus.failed) {
      await play(s);
    }
  }

  Future<void> toggle() => status == RadioStatus.paused ||
          status == RadioStatus.failed
      ? resume()
      : pause();

  Future<void> _open(RadioStation s) async {
    final id = ++_request;
    _limit?.cancel();
    _set(RadioStatus.connecting);
    _limit = Timer(silenceLimit, () => _lost(id));
    try {
      await _output.open(s.url, headers: s.headers);
    } catch (_) {
      _lost(id);
    }
  }

  /// Yayın açılamadı ya da koptu.
  void _lost(int id) {
    final s = current;
    if (id != _request || s == null || status == RadioStatus.paused) return;
    if (!_keepTrying) return _fail(id);
    _request++;
    _limit?.cancel();
    final wait = _waits[_attempts.clamp(0, _waits.length - 1)];
    _attempts++;
    _set(RadioStatus.connecting);
    _output.stop().ignore();
    _limit = Timer(Duration(seconds: wait), () => _open(s));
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
    if (s == null ||
        status == RadioStatus.failed ||
        status == RadioStatus.paused) return;
    if (_keepTrying) return _lost(_request);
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
    _keepTrying = false;
    _attempts = 0;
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
    if (current != null) _session.hide();
    _output.dispose().ignore();
    super.dispose();
  }
}
