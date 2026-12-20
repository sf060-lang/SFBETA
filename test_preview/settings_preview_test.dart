import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sfbeta/main.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/screens/speed_test_screen.dart';
import 'package:sfbeta/services/speed_test.dart';
import 'package:sfbeta/services/weather.dart';
import 'package:sfbeta/state/iptv_controller.dart';
import 'package:sfbeta/state/weather_controller.dart';
import 'package:sfbeta/theme.dart';

import '../test/memory_storage.dart';

Future<void> _font(String family, List<String> files) async {
  final l = FontLoader(family);
  for (final f in files) {
    l.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await l.load();
}

Future<void> _fonts() async {
  final fonts =
      '${Platform.environment['HOME']}/sdk/flutter/bin/cache/artifacts/material_fonts';
  await _font('Roboto', [
    '$fonts/Roboto-Regular.ttf',
    '$fonts/Roboto-Bold.ttf',
    '$fonts/Roboto-Medium.ttf'
  ]);
  await _font('MaterialIcons', ['$fonts/MaterialIcons-Regular.otf']);
}

http.Client _wx() => MockClient((req) async => http.Response(
    jsonEncode({
      'current': {
        'temperature_2m': 12.6,
        'apparent_temperature': 10.2,
        'relative_humidity_2m': 71,
        'is_day': 1,
        'weather_code': 2,
        'wind_speed_10m': 14.4,
      }
    }),
    200));

void main() {
  testWidgets('ana sayfa ve ayarlar önizlemesi', (t) async {
    await _fonts();
    t.view.physicalSize = const Size(1280, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = MemoryStorage()
      ..settings = const AppSettings(autoEpg: false)
      ..asked = true
      ..place = const WeatherPlace(
          name: 'Kadıköy', region: 'İstanbul', latitude: 40.99, longitude: 29.03);
    final w = WeatherController(s,
        service: WeatherService(client: _wx()), online: false);
    final c = IptvController(s, weather: w);
    await t.runAsync(() => w.init());
    await t.runAsync(() => w.refresh());
    await c.init();
    await t.pumpWidget(SfBetaApp(controller: c));
    await t.pumpAndSettle();
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('anasayfa.png'));
    await t.tap(find.byTooltip('Ayarlar'));
    await t.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pumpAndSettle();
    }
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('ayarlar.png'));
  });

  testWidgets('hız testi önizlemesi', (t) async {
    await _fonts();
    t.view.physicalSize = const Size(1280, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: SpeedTestScreen(newTest: () => _Done()),
    ));
    await t.tap(find.text('Testi başlat'));
    await t.pumpAndSettle();
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('hiztesti.png'));
  });
}

class _Done extends SpeedTest {
  @override
  Future<SpeedProgress> run(void Function(SpeedProgress p) onProgress) async {
    const p = SpeedProgress(
        phase: 'done',
        pingMs: 18,
        jitterMs: 2,
        downloadMbps: 48.3,
        uploadMbps: 9.6,
        progress: 1);
    onProgress(p);
    return p;
  }
}
