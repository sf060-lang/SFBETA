import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sfbeta/main.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/services/storage.dart';
import 'package:sfbeta/services/xtream_client.dart';
import 'package:sfbeta/state/iptv_controller.dart';
import 'package:sfbeta/widgets/clock.dart';

import 'memory_storage.dart';

XtreamClient _client(Map<String, dynamic> userInfo) => XtreamClient(
    server: 'example.com',
    username: 'u',
    password: 'p',
    client: MockClient((_) async =>
        http.Response(jsonEncode({'user_info': userInfo}), 200)));

void main() {
  final now = DateTime.utc(2026, 12, 22, 12);

  test('bitiş tarihi sunucudan okunur', () async {
    final end = DateTime.utc(2027, 1, 5);
    final a = await _client({
      'auth': 1,
      'status': 'Active',
      'exp_date': '${end.millisecondsSinceEpoch ~/ 1000}'
    }).accountInfo();
    expect(a!.expiresAt, end);
    expect(a.needsWarning(now), isFalse);
  });

  test('süresiz ve bilgisiz hesap', () async {
    final a = await _client({'auth': 1, 'exp_date': null}).accountInfo();
    expect(a!.dateText, 'Süresiz');
    expect(a.needsWarning(now), isFalse);
    expect(await _client({'auth': 1}).accountInfo(), isNull);
  });

  test('uyarı yalnızca 7 günden az kalınca çıkar', () {
    AccountInfo left(Duration d) => AccountInfo(expiresAt: now.add(d));
    expect(left(const Duration(days: 7)).needsWarning(now), isFalse);
    final six = left(const Duration(days: 6, hours: 23));
    expect(six.needsWarning(now), isTrue);
    expect(six.remainingText(now), '6 gün kaldı');
    expect(left(const Duration(hours: 5)).remainingText(now), '5 saat kaldı');
    final over = left(const Duration(hours: -1));
    expect(over.isExpired(now), isTrue);
    expect(over.remainingText(now), 'süresi doldu');
  });

  test('kaydedilen bilgi aynen okunur', () {
    final a = AccountInfo(expiresAt: now, status: 'Active');
    final b = AccountInfo.fromJson(
        jsonDecode(jsonEncode(a.toJson())) as Map<String, dynamic>);
    expect(b.expiresAt, a.expiresAt);
    expect(b.status, 'Active');
  });

  test('get.php biçimindeki M3U bağlantısından hesap bulunur', () {
    XtreamClient? of(String url) => XtreamClient.forSource(
        IptvSource(id: 'i', name: 'n', type: SourceType.m3u, m3uUrl: url));
    final x = of('http://ornek.com:8080/get.php?username=a&password=b&type=m3u');
    expect(x!.server, 'http://ornek.com:8080');
    expect(x.username, 'a');
    expect(x.password, 'b');
    expect(of('http://ornek.com/liste.m3u'), isNull);
    expect(of('/sdcard/liste.m3u'), isNull);
  });

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    testWidgets('ana ekranda saat, tarih ve uyarı (${size.width.toInt()})',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final info = AccountInfo(
          expiresAt: DateTime.now().add(const Duration(days: 3, hours: 2)));
      final s = MemoryStorage()
        ..settings = const AppSettings(autoEpg: false)
        ..sources = const [
          IptvSource(id: 's', name: 'Ev', type: SourceType.m3u, m3uUrl: 'x')
        ]
        ..active = 's'
        ..accounts = {'s': info}
        ..caches['s'] = ContentCache(
            savedAt: DateTime.now(),
            live: const [],
            movies: const [],
            series: const []);
      final c = IptvController(s);
      await c.init();
      await tester.pumpWidget(SfBetaApp(controller: c));
      await tester.pump();
      expect(find.byType(ClockText), findsOneWidget);
      expect(find.textContaining('IPTV bitiş: ${info.dateText}'),
          findsOneWidget);
      expect(find.text('Ev: IPTV süresi bitiyor, 3 gün kaldı'), findsOneWidget);
    });
  }
}
