import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sfbeta/main.dart';
import 'package:sfbeta/screens/speed_test_screen.dart';
import 'package:sfbeta/services/location.dart';
import 'package:sfbeta/services/speed_test.dart';
import 'package:sfbeta/services/weather.dart';
import 'package:sfbeta/state/iptv_controller.dart';
import 'package:sfbeta/state/weather_controller.dart';
import 'package:sfbeta/theme.dart';
import 'package:sfbeta/widgets/focus_card.dart';

import 'memory_storage.dart';

http.Client weatherClient() => MockClient((req) async {
      if (req.url.host == 'geocoding-api.open-meteo.com') {
        expect(req.url.queryParameters['name'], 'Kadıköy');
        return http.Response.bytes(
            utf8.encode(jsonEncode({
              'results': [
                {
                  'name': 'Kadıköy',
                  'latitude': 40.99,
                  'longitude': 29.03,
                  'country': 'Türkiye',
                  'admin1': 'İstanbul',
                }
              ]
            })),
            200);
      }
      if (req.url.host == 'api.open-meteo.com') {
        expect(req.url.queryParameters['current'], contains('weather_code'));
        return http.Response(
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
            200);
      }
      return http.Response('', 404);
    });

class FakeLocator extends Locator {
  final bool fail;
  const FakeLocator({this.fail = false});
  @override
  Future<WeatherPlace> currentPlace() async {
    if (fail) throw LocationException('Konum izni verilmedi.');
    return const WeatherPlace(
        name: 'Beşiktaş', region: 'İstanbul', latitude: 41.04, longitude: 29.0);
  }
}

void main() {
  test('şehir aranır ve anlık hava durumu okunur', () async {
    final s = WeatherService(client: weatherClient());
    final places = await s.searchCity('Kadıköy');
    expect(places.single.label, 'Kadıköy, İstanbul, Türkiye');
    final w = await s.current(places.single);
    expect(w.temperature, 12.6);
    expect(w.humidity, 71);
    expect(w.description, 'Parçalı bulutlu');
  });

  test('hava kodları Türkçe açıklanır', () {
    expect(describeWeather(0).$1, 'Açık');
    expect(describeWeather(63).$1, 'Yağmurlu');
    expect(describeWeather(95).$1, 'Gök gürültülü');
    expect(describeWeather(0, isDay: false).$2, Icons.nightlight_round);
  });

  test('konum cihazda saklanır, ilk açılışta bir kez sorulur', () async {
    final st = MemoryStorage();
    final w = WeatherController(st,
        service: WeatherService(client: weatherClient()),
        locator: const FakeLocator());
    await w.init();
    expect(w.shouldAsk, isTrue);
    await w.useDeviceLocation();
    expect(w.shouldAsk, isFalse);
    expect(st.place!.name, 'Beşiktaş');
    expect(w.weather!.temperature, 12.6);
    w.dispose();

    final again = WeatherController(st,
        service: WeatherService(client: weatherClient()),
        locator: const FakeLocator());
    await again.init();
    expect(again.shouldAsk, isFalse);
    expect(again.place!.name, 'Beşiktaş');
    expect(again.weather, isNotNull);
    again.dispose();
  });

  test('konum değişince eski yerin geç gelen bilgisi gösterilmez', () async {
    final replies = <String, Completer<http.Response>>{};
    final w = WeatherController(MemoryStorage(),
        service: WeatherService(
            client: MockClient((req) =>
                (replies[req.url.queryParameters['latitude']!] = Completer())
                    .future)),
        online: false);
    await w.init();
    http.Response degrees(double t) => http.Response(
        jsonEncode({
          'current': {'temperature_2m': t}
        }),
        200);
    final first = w.setPlace(
        const WeatherPlace(name: 'A', latitude: 1, longitude: 1));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final second = w.setPlace(
        const WeatherPlace(name: 'B', latitude: 2, longitude: 2));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    replies['1.0000']!.complete(degrees(5));
    await first;
    expect(w.weather, isNull);
    expect(w.loading, isTrue);
    replies['2.0000']!.complete(degrees(20));
    await second;
    expect(w.weather!.temperature, 20);
    expect(w.loading, isFalse);
    w.dispose();
  });

  test('konum bulunamazsa açıklayıcı hata verilir', () async {
    final w = WeatherController(MemoryStorage(),
        service: WeatherService(client: weatherClient()),
        locator: const FakeLocator(fail: true));
    await w.init();
    await expectLater(w.useDeviceLocation(), throwsA(isA<LocationException>()));
    w.dispose();
  });

  test('hız hesaplanır ve IPTV için yorumlanır', () {
    expect(SpeedTest.mbps(1250000, const Duration(seconds: 1)), 10);
    expect(iptvVerdict(30), contains('4K'));
    expect(iptvVerdict(12), contains('Full HD'));
    expect(iptvVerdict(1), contains('donabilir'));
  });

  test('hız testi gecikme, indirme ve yükleme ölçer', () async {
    final t = SpeedTest(
      newClient: () => MockClient((req) async {
        if (req.method == 'POST') return http.Response('', 200);
        final n = int.parse(req.url.queryParameters['bytes']!);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return http.Response.bytes(List.filled(n == 0 ? 0 : 200000, 1), 200);
      }),
      downloadTime: const Duration(milliseconds: 300),
      uploadTime: const Duration(milliseconds: 300),
      streams: 2,
    );
    final phases = <String>{};
    final r = await t.run((p) => phases.add(p.phase));
    expect(r.pingMs, greaterThan(0));
    expect(r.downloadMbps, greaterThan(0));
    expect(r.uploadMbps, greaterThan(0));
    expect(phases, containsAll(['download', 'upload', 'done']));
  });

  testWidgets('hız testi ekranı sonucu gösterir', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: SpeedTestScreen(
        newTest: () => _InstantTest(),
      ),
    ));
    expect(find.text('Testi başlat'), findsOneWidget);
    await tester.tap(find.text('Testi başlat'));
    await tester.pumpAndSettle();
    expect(find.text('Test tamamlandı'), findsOneWidget);
    expect(find.text('48.0 Mbps'), findsOneWidget);
    expect(find.textContaining('4K'), findsOneWidget);
  });

  testWidgets('yarıda kalan hız testi ölçüyormuş gibi görünmez',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: SpeedTestScreen(newTest: () => _FailingTest()),
    ));
    await tester.tap(find.text('Testi başlat'));
    await tester.pumpAndSettle();
    expect(find.text('Bağlantı koptu.'), findsOneWidget);
    expect(find.text('İndirme hızı ölçülüyor...'), findsNothing);
    expect(find.text('Yeniden test et'), findsOneWidget);
  });

  testWidgets('ana sayfada hava durumu kartı görünür', (tester) async {
    final st = MemoryStorage()
      ..asked = true
      ..place = const WeatherPlace(
          name: 'Kadıköy',
          region: 'İstanbul',
          latitude: 40.99,
          longitude: 29.03);
    final w = WeatherController(st,
        service: WeatherService(client: weatherClient()),
        locator: const FakeLocator(),
        online: false);
    final c = IptvController(st, weather: w);
    await tester.runAsync(() => w.init());
    await tester.runAsync(() => w.refresh());
    await tester.pumpWidget(SfBetaApp(controller: c));
    await tester.pump();
    expect(find.text('13°'), findsOneWidget);
    expect(find.text('Parçalı bulutlu'), findsOneWidget);
    expect(find.textContaining('Kadıköy'), findsOneWidget);
    w.dispose();
  });

  testWidgets('ayarlarda oklarla sona kadar inilir, hep tek kutucuk parlar',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = IptvController(MemoryStorage());
    await c.init();
    await tester.pumpWidget(SfBetaApp(controller: c));
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();

    Finder lit() => find.descendant(
        of: find.byType(FocusCard),
        matching: find.byWidgetPredicate((w) =>
            w is AnimatedContainer &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).gradient != null));

    var reachedEnd = false;
    var lastTitle = '';
    for (var i = 0; i < 40 && !reachedEnd; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      final n = lit().evaluate().length;
      expect(n, lessThanOrEqualTo(1), reason: '$i. adımda $n satır parlıyor');
      if (n == 1) {
        final texts = find
            .descendant(of: lit(), matching: find.byType(Text))
            .evaluate()
            .map((e) => (e.widget as Text).data ?? '')
            .toList();
        lastTitle = texts.isEmpty ? '' : texts.first;
        if (texts.contains('Hava durumu konumu')) reachedEnd = true;
      }
    }
    expect(reachedEnd, isTrue, reason: 'son görülen satır: $lastTitle');

    var reachedTop = false;
    for (var i = 0; i < 40 && !reachedTop; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      final n = lit().evaluate().length;
      expect(n, lessThanOrEqualTo(1), reason: 'yukarı $i: $n satır parlıyor');
      if (n == 1 &&
          find
              .descendant(of: lit(), matching: find.text('Dil / Language'))
              .evaluate()
              .isNotEmpty) {
        reachedTop = true;
      }
    }
    expect(reachedTop, isTrue);

    // Sağdaki sütundan inerken iki kutucuklu İnternet satırı atlanmaz.
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    }
    await tester.pumpAndSettle();
    var sawInternet = false;
    for (var i = 0; i < 10 && !sawInternet; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      sawInternet = find
          .descendant(of: lit(), matching: find.text('Ücretsiz VPN'))
          .evaluate()
          .isNotEmpty;
    }
    expect(sawInternet, isTrue);
  });
}

class _FailingTest extends SpeedTest {
  @override
  Future<SpeedProgress> run(void Function(SpeedProgress p) onProgress) async {
    onProgress(const SpeedProgress(phase: 'download', pingMs: 18));
    throw SpeedTestException('Bağlantı koptu.');
  }
}

class _InstantTest extends SpeedTest {
  @override
  Future<SpeedProgress> run(void Function(SpeedProgress p) onProgress) async {
    const done = SpeedProgress(
        phase: 'done',
        pingMs: 18,
        jitterMs: 2,
        downloadMbps: 48,
        uploadMbps: 9.5,
        progress: 1);
    onProgress(done);
    return done;
  }
}
