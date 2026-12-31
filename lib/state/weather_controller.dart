import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/location.dart';
import '../services/storage.dart';
import '../services/weather.dart';

/// Ana sayfadaki anlık hava durumunu yönetir.
class WeatherController extends ChangeNotifier {
  final Storage storage;
  final WeatherService service;
  final Locator locator;

  /// İlk açılışta konum sorulsun ve hava durumu internetten alınsın mı
  /// (testlerde kapalı).
  final bool online;

  WeatherController(this.storage,
      {WeatherService? service,
      this.locator = const Locator(),
      this.online = true})
      : service = service ?? WeatherService();

  WeatherPlace? place;
  Weather? weather;
  bool loading = false;
  bool locating = false;
  String? error;
  bool _asked = true;

  /// Şu an hava durumu alınan yer.
  WeatherPlace? _loadingFor;
  bool _initialized = false;
  Timer? _timer;

  bool get initialized => _initialized;

  /// İlk açılışta konum henüz sorulmadıysa true.
  bool get shouldAsk => _initialized && online && !_asked && place == null;

  Future<void> init() async {
    place = await storage.loadWeatherPlace();
    _asked = await storage.weatherAsked();
    _initialized = true;
    notifyListeners();
    if (online && place != null) await refresh();
    if (online) {
      _timer = Timer.periodic(const Duration(minutes: 30), (_) {
        if (place != null) refresh();
      });
    }
  }

  /// Konum sorusu gösterildi; bir daha kendiliğinden sorulmaz.
  Future<void> markAsked() async {
    _asked = true;
    await storage.setWeatherAsked();
    notifyListeners();
  }

  Future<void> refresh() async {
    final p = place;
    if (p == null || (loading && identical(p, _loadingFor))) return;
    _loadingFor = p;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final w = await service.current(p);
      // Beklerken konum değiştiyse eski yerin bilgisi yenisine yazılmasın.
      if (identical(p, place)) weather = w;
    } catch (e) {
      if (identical(p, place)) error = '$e';
    } finally {
      if (identical(p, _loadingFor)) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> setPlace(WeatherPlace p) async {
    place = p;
    weather = null;
    await storage.saveWeatherPlace(p);
    await markAsked();
    await refresh();
  }

  Future<void> clearPlace() async {
    place = null;
    weather = null;
    error = null;
    await storage.saveWeatherPlace(null);
    notifyListeners();
  }

  /// Cihaz konumunu bulup kaydeder. Bulunamazsa açıklayıcı hata fırlatır.
  Future<void> useDeviceLocation() async {
    locating = true;
    notifyListeners();
    try {
      final p = await locator.currentPlace();
      await setPlace(p);
    } finally {
      locating = false;
      notifyListeners();
    }
  }

  Future<List<WeatherPlace>> search(String q) => service.searchCity(q);

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
