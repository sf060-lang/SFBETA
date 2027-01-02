import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// Yeni sürüm bilgisi (GitHub'daki version.json).
class UpdateInfo {
  final String version;
  final int build;
  final String notes;

  const UpdateInfo(
      {required this.version, required this.build, this.notes = ''});

  factory UpdateInfo.fromJson(Map<String, dynamic> j) => UpdateInfo(
        version: '${j['version'] ?? ''}',
        build: int.tryParse('${j['build'] ?? 0}') ?? 0,
        notes: '${j['notes'] ?? ''}',
      );
}

/// GitHub'daki "son-surum" sayfasından yeni sürümü denetler ve kurar.
class Updater {
  static const base =
      'https://github.com/sf060-lang/SFBETA/releases/download/son-surum';
  static const pageUrl =
      'https://github.com/sf060-lang/SFBETA/releases/tag/son-surum';
  static const _channel = MethodChannel('sfbeta/updater');

  final http.Client _http;

  /// İndirme sırasında bu kadar süre hiç veri gelmezse bağlantı kopmuştur.
  final Duration stallTimeout;
  final Future<Directory> Function() _tempDir;

  Updater(
      {http.Client? client,
      this.stallTimeout = const Duration(seconds: 30),
      Future<Directory> Function()? tempDir})
      : _http = client ?? http.Client(),
        _tempDir = tempDir ?? getTemporaryDirectory;

  /// Android'de bölünmüş APK'ların sürüm kodu 1000'lerle başlar; asıl
  /// derleme numarası son üç hanedir.
  static int baseBuild(int versionCode) => versionCode % 1000;

  static bool isNewer(UpdateInfo info, int installedVersionCode) =>
      info.build > baseBuild(installedVersionCode);

  Future<UpdateInfo> latest() async {
    final res = await _http
        .get(Uri.parse('$base/version.json'))
        .timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('Sürüm bilgisi alınamadı (${res.statusCode})');
    }
    return UpdateInfo.fromJson(
        jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>);
  }

  /// Kurulu APK türüne uygun dosya adı.
  static String apkName(int installedVersionCode) =>
      installedVersionCode >= 1000
          ? 'SFBETA-android-arm64.apk'
          : 'SFBETA-android.apk';

  /// APK'yı cihazın geçici klasörüne indirir.
  Future<File> downloadApk(int installedVersionCode,
      void Function(double progress) onProgress) async {
    final dir = Directory('${(await _tempDir()).path}/updates');
    await dir.create(recursive: true);
    final file = File('${dir.path}/SFBETA-guncelleme.apk');
    final req = http.Request(
        'GET', Uri.parse('$base/${apkName(installedVersionCode)}'));
    final res = await _http
        .send(req)
        .timeout(stallTimeout, onTimeout: () => throw _stalled());
    if (res.statusCode != 200) {
      throw Exception('İndirme başarısız (${res.statusCode})');
    }
    final total = res.contentLength ?? 0;
    var got = 0;
    final sink = file.openWrite();
    try {
      await for (final chunk in res.stream.timeout(stallTimeout)) {
        sink.add(chunk);
        got += chunk.length;
        if (total > 0) onProgress(got / total);
      }
    } on TimeoutException {
      throw _stalled();
    } finally {
      await sink.close();
    }
    return file;
  }

  static Exception _stalled() =>
      Exception('İndirme durdu, sunucudan veri gelmiyor.');

  /// Android: bu uygulamanın APK kurmasına izin var mı?
  Future<bool> canInstall() async =>
      await _channel.invokeMethod<bool>('canInstall') ?? false;

  /// Android: "Bilinmeyen uygulamaları yükle" ayarını açar.
  Future<bool> openInstallSettings() async =>
      await _channel.invokeMethod<bool>('openInstallSettings') ?? false;

  /// Android: sistem yükleyicisini açar.
  Future<void> install(File apk) =>
      _channel.invokeMethod('install', {'path': apk.path});
}
