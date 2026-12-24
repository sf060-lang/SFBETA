import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// Hava durumu için seçilen yer. Yalnızca bu cihazda saklanır.
class WeatherPlace {
  final String name;
  final String? region;
  final String? country;
  final double latitude;
  final double longitude;

  const WeatherPlace({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.region,
    this.country,
  });

  String get label {
    final parts = <String>[name];
    if (region != null && region!.isNotEmpty && region != name) {
      parts.add(region!);
    }
    if (country != null && country!.isNotEmpty) parts.add(country!);
    return parts.join(', ');
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'region': region,
        'country': country,
        'lat': latitude,
        'lon': longitude,
      };

  factory WeatherPlace.fromJson(Map<String, dynamic> j) => WeatherPlace(
        name: j['name'] as String? ?? '',
        region: j['region'] as String?,
        country: j['country'] as String?,
        latitude: (j['lat'] as num).toDouble(),
        longitude: (j['lon'] as num).toDouble(),
      );
}

/// Anlık hava durumu.
class Weather {
  final double temperature;
  final double? feelsLike;
  final int? humidity;
  final double? windKmh;
  final int code;
  final bool isDay;
  final DateTime fetchedAt;

  const Weather({
    required this.temperature,
    required this.code,
    required this.isDay,
    required this.fetchedAt,
    this.feelsLike,
    this.humidity,
    this.windKmh,
  });

  String get description => describeWeather(code).$1;
  IconData get icon => describeWeather(code, isDay: isDay).$2;
}

class WeatherException implements Exception {
  final String message;
  WeatherException(this.message);
  @override
  String toString() => message;
}

/// Open-Meteo (anahtar gerektirmeyen ücretsiz hava durumu servisi) istemcisi.
class WeatherService {
  final http.Client _client;
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  static const _timeout = Duration(seconds: 15);

  /// Şehir adına göre yer arar.
  Future<List<WeatherPlace>> searchCity(String query) async {
    final q = query.trim();
    if (q.length < 2) return [];
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': q,
      'count': '10',
      'language': 'tr',
      'format': 'json',
    });
    final res = await _get(uri);
    final results = (res['results'] as List?) ?? const [];
    return [
      for (final r in results.whereType<Map<String, dynamic>>())
        if (r['latitude'] is num && r['longitude'] is num)
          WeatherPlace(
            name: r['name'] as String? ?? q,
            region: r['admin1'] as String?,
            country: r['country'] as String?,
            latitude: (r['latitude'] as num).toDouble(),
            longitude: (r['longitude'] as num).toDouble(),
          ),
    ];
  }

  /// Seçilen yerin anlık hava durumunu getirir.
  Future<Weather> current(WeatherPlace place) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': place.latitude.toStringAsFixed(4),
      'longitude': place.longitude.toStringAsFixed(4),
      'current':
          'temperature_2m,apparent_temperature,relative_humidity_2m,is_day,weather_code,wind_speed_10m',
      'wind_speed_unit': 'kmh',
      'timezone': 'auto',
    });
    final res = await _get(uri);
    final cur = res['current'];
    if (cur is! Map<String, dynamic> || cur['temperature_2m'] is! num) {
      throw WeatherException('Hava durumu bilgisi alınamadı.');
    }
    num? n(String k) => cur[k] is num ? cur[k] as num : null;
    return Weather(
      temperature: n('temperature_2m')!.toDouble(),
      feelsLike: n('apparent_temperature')?.toDouble(),
      humidity: n('relative_humidity_2m')?.round(),
      windKmh: n('wind_speed_10m')?.toDouble(),
      code: n('weather_code')?.toInt() ?? 0,
      isDay: (n('is_day') ?? 1) == 1,
      fetchedAt: DateTime.now(),
    );
  }

  Future<Map<String, dynamic>> _get(Uri uri) async {
    final http.Response res;
    try {
      res = await _client.get(uri).timeout(_timeout);
    } on TimeoutException {
      throw WeatherException('Hava durumu servisi yanıt vermedi.');
    } catch (_) {
      throw WeatherException('İnternet bağlantısı yok gibi görünüyor.');
    }
    if (res.statusCode != 200) {
      throw WeatherException(
          'Hava durumu servisi hata verdi (${res.statusCode}).');
    }
    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (body is! Map<String, dynamic>) {
      throw WeatherException('Hava durumu bilgisi okunamadı.');
    }
    return body;
  }
}

/// WMO hava kodunu Türkçe açıklama ve simgeye çevirir.
(String, IconData) describeWeather(int code, {bool isDay = true}) {
  final clearIcon = isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round;
  return switch (code) {
    0 => ('Açık', clearIcon),
    1 => ('Çoğunlukla açık', clearIcon),
    2 => (
        'Parçalı bulutlu',
        isDay ? Icons.wb_cloudy_rounded : Icons.nights_stay_rounded
      ),
    3 => ('Çok bulutlu', Icons.cloud_rounded),
    45 || 48 => ('Sisli', Icons.foggy),
    51 || 53 || 55 => ('Çisenti', Icons.grain_rounded),
    56 || 57 => ('Dondurucu çisenti', Icons.ac_unit_rounded),
    61 => ('Hafif yağmurlu', Icons.water_drop_rounded),
    63 => ('Yağmurlu', Icons.water_drop_rounded),
    65 => ('Şiddetli yağmur', Icons.water_drop_rounded),
    66 || 67 => ('Dondurucu yağmur', Icons.ac_unit_rounded),
    71 => ('Hafif kar', Icons.ac_unit_rounded),
    73 => ('Karlı', Icons.ac_unit_rounded),
    75 => ('Yoğun kar', Icons.ac_unit_rounded),
    77 => ('Kar taneleri', Icons.ac_unit_rounded),
    80 || 81 => ('Sağanak yağış', Icons.umbrella_rounded),
    82 => ('Şiddetli sağanak', Icons.umbrella_rounded),
    85 || 86 => ('Kar sağanağı', Icons.ac_unit_rounded),
    95 => ('Gök gürültülü', Icons.thunderstorm_rounded),
    96 || 99 => ('Dolu ve fırtına', Icons.thunderstorm_rounded),
    _ => ('Bilinmiyor', Icons.cloud_queue_rounded),
  };
}
