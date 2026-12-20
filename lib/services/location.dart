import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import 'weather.dart';

class LocationException implements Exception {
  final String message;
  LocationException(this.message);
  @override
  String toString() => message;
}

/// Cihazın konumunu bulur. Konum yalnızca hava durumu için kullanılır.
class Locator {
  const Locator();

  Future<WeatherPlace> currentPlace() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw LocationException(
            'Cihazda konum hizmeti kapalı. Şehrini elle seçebilirsin.');
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        throw LocationException(
            'Konum izni verilmedi. Şehrini elle seçebilirsin.');
      }
      Position? pos;
      try {
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: Duration(seconds: 20),
          ),
        );
      } catch (_) {
        pos = await Geolocator.getLastKnownPosition();
      }
      if (pos == null) {
        throw LocationException('Konum bulunamadı. Şehrini elle seçebilirsin.');
      }
      final name = await _placeName(pos.latitude, pos.longitude);
      return WeatherPlace(
        name: name.$1 ?? 'Bulunduğun yer',
        region: name.$2,
        latitude: pos.latitude,
        longitude: pos.longitude,
      );
    } on LocationException {
      rethrow;
    } catch (_) {
      throw LocationException(
          'Bu cihazda konum bulunamıyor. Şehrini elle seçebilirsin.');
    }
  }

  /// Koordinatın şehir/ilçe adını bulmaya çalışır; olmazsa boş döner.
  Future<(String?, String?)> _placeName(double lat, double lon) async {
    try {
      final marks = await Geocoding(locale: const Locale('tr', 'TR'))
          .placemarkFromCoordinates(lat, lon)
          .timeout(const Duration(seconds: 10));
      if (marks.isEmpty) return (null, null);
      final m = marks.first;
      String? pick(List<String?> xs) =>
          xs.firstWhere((x) => x != null && x.trim().isNotEmpty,
              orElse: () => null);
      return (
        pick([m.subAdministrativeArea, m.locality, m.administrativeArea]),
        pick([m.administrativeArea]),
      );
    } catch (_) {
      return (null, null);
    }
  }
}
