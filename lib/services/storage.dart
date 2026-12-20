import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

/// Kaynaklar (şifreler dahil) cihazın güvenli deposunda, favoriler ise
/// yerel ayarlarda tutulur. Hiçbir bilgi başka bir sunucuya gönderilmez.
class Storage {
  static const _secure = FlutterSecureStorage();
  static const _sourcesKey = 'sfbeta.sources';
  static const _activeKey = 'sfbeta.active_source';
  static const _favKey = 'sfbeta.favorites';
  static const _settingsKey = 'sfbeta.settings';

  Future<AppSettings> loadSettings() async {
    final raw = (await SharedPreferences.getInstance()).getString(_settingsKey);
    if (raw == null) return const AppSettings();
    try {
      return AppSettings.fromJson(
          Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings s) async =>
      (await SharedPreferences.getInstance())
          .setString(_settingsKey, jsonEncode(s.toJson()));

  Future<List<IptvSource>> loadSources() async {
    final raw = await _secure.read(key: _sourcesKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => IptvSource.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveSources(List<IptvSource> sources) => _secure.write(
      key: _sourcesKey,
      value: jsonEncode(sources.map((s) => s.toJson()).toList()));

  Future<String?> activeSourceId() async =>
      (await SharedPreferences.getInstance()).getString(_activeKey);

  Future<void> setActiveSourceId(String? id) async {
    final p = await SharedPreferences.getInstance();
    if (id == null) {
      await p.remove(_activeKey);
    } else {
      await p.setString(_activeKey, id);
    }
  }

  Future<Set<String>> loadFavorites(String sourceId) async {
    final p = await SharedPreferences.getInstance();
    return (p.getStringList('$_favKey.$sourceId') ?? const []).toSet();
  }

  Future<void> saveFavorites(String sourceId, Set<String> favs) async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList('$_favKey.$sourceId', favs.toList());
  }
}
