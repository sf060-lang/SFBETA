import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sfbeta/main.dart';
import 'package:sfbeta/screens/radio_screen.dart';
import 'package:sfbeta/services/radio.dart';
import 'package:sfbeta/services/radio_output.dart';
import 'package:sfbeta/state/iptv_controller.dart';
import 'package:sfbeta/state/radio_controller.dart';

import 'memory_storage.dart';

class _FakeOutput extends RadioOutput {
  final opened = <String>[];
  int stops = 0;
  @override
  Future<void> open(String url) async => opened.add(url);
  @override
  Future<void> stop() async => stops++;
  @override
  Future<void> dispose() async {}
}

Map<String, dynamic> _json(String id, String name) => {
      'stationuuid': id,
      'name': name,
      'url': 'http://example.com/$id.pls',
      'url_resolved': 'http://example.com/$id',
      'favicon': '',
      'countrycode': 'TR',
      'tags': 'pop,haber,rock,caz',
      'bitrate': 128
    };

RadioStation _station(String id) => RadioStation.fromJson(_json(id, 'R$id'))!;

RadioDirectory _directory(List<Uri> calls) =>
    RadioDirectory(client: MockClient((r) async {
      calls.add(r.url);
      return http.Response.bytes(
          utf8.encode(jsonEncode([_json('a', 'Radyo Bir'), _json('b', 'İki')])),
          200);
    }));

void main() {
  test('kayıt okunur, oynatılamayan atlanır, favori olarak saklanır', () {
    final s = _station('1');
    expect(s.url, 'http://example.com/1');
    expect(s.source, 'http://example.com/1.pls');
    expect(RadioStation.fromJson(s.toJson())!.source, s.source);
    expect(s.logo, isNull);
    expect(s.details, 'Türkiye · pop, haber, rock · 128 kbps');
    expect(RadioStation.fromJson(jsonDecode(jsonEncode(s.toJson())))!.details,
        s.details);
    expect(
        RadioStation.fromJson(
            {'stationuuid': 'x', 'name': 'X', 'url': 'javascript:1'}),
        isNull);
  });

  test('yanıt vermeyen sunucuda sıradaki denenir', () async {
    final hosts = <String>[];
    final d = RadioDirectory(client: MockClient((r) async {
      hosts.add(r.url.host);
      if (hosts.length == 1) return http.Response('', 503);
      expect(r.url.queryParameters['countrycode'], 'FR');
      expect(r.headers['User-Agent'], startsWith('SFBETA'));
      return http.Response(jsonEncode([_json('a', 'A')]), 200);
    }));
    final (found, more) = await d.search(country: 'FR');
    expect(found.single.name, 'A');
    expect(more, isFalse);
    expect(hosts, RadioDirectory.hosts.take(2));
  });

  test('çalar, kopunca bir kez bağlanır, sonra hata verir, durur', () async {
    final out = _FakeOutput();
    final c = RadioController(MemoryStorage(),
        directory: _directory([]), output: out);
    addTearDown(c.dispose);
    await c.play(_station('1'));
    expect(c.status, RadioStatus.connecting);
    out.onStarted!();
    expect(c.status, RadioStatus.playing);
    out.onEnded!();
    expect(c.status, RadioStatus.connecting);
    expect(out.opened.length, 2);
    out.onStarted!();
    out.onEnded!();
    expect(c.status, RadioStatus.failed);
    await c.stop();
    expect(c.current, isNull);
  });

  test('açılmayan radyoda ikinci oynatıcı, sonra özgün adres denenir',
      () async {
    final out = _FakeOutput(), backup = _FakeOutput();
    final c = RadioController(MemoryStorage(),
        directory: _directory([]), output: out, backup: backup);
    addTearDown(c.dispose);
    await c.play(_station('1'));
    out.onEnded!();
    expect(backup.opened, ['http://example.com/1']);
    // Bırakılan oynatıcının geç olayı yeni denemeyi bozmaz.
    out.onEnded!();
    expect(c.status, RadioStatus.connecting);
    backup.onEnded!();
    expect(out.opened, ['http://example.com/1', 'http://example.com/1.pls']);
    out.onStarted!();
    expect(c.status, RadioStatus.playing);

    await c.play(_station('2'));
    out.onEnded!();
    backup.onEnded!();
    out.onEnded!();
    expect(c.status, RadioStatus.failed);
  });

  testWidgets('kumandada OK radyoyu açar, yıldıza yan okla geçilir',
      (tester) async {
    tester.view.physicalSize = const Size(960, 540);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final out = _FakeOutput();
    final storage = MemoryStorage();
    final c = IptvController(storage,
        radio:
            RadioController(storage, directory: _directory([]), output: out));
    await c.init();
    await tester.pumpWidget(IptvScope(
        controller: c, child: const MaterialApp(home: RadioScreen())));
    await tester.pumpAndSettle();
    for (final chip in const ['Türkiye', 'Bütün dünya', 'Ülke seç']) {
      out.opened.clear();
      Focus.of(tester.element(find.text(chip))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump(const Duration(milliseconds: 300));
      expect(out.opened, hasLength(1), reason: chip);
      expect(storage.radios, isEmpty, reason: chip);
      await c.radio.stop();
      await tester.pumpAndSettle();
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(storage.radios, hasLength(1));
    expect(c.radio.current, isNull);
  });

  testWidgets('daha fazla göster ekrandaki aramayı sürdürür', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final calls = <Uri>[];
    final storage = MemoryStorage();
    final c = IptvController(storage,
        radio: RadioController(storage,
            output: _FakeOutput(),
            directory: RadioDirectory(client: MockClient((r) async {
              calls.add(r.url);
              final from = int.parse(r.url.queryParameters['offset']!);
              return http.Response(
                  jsonEncode([
                    for (var i = 0; i < RadioDirectory.pageSize; i++)
                      _json('${from + i}', 'R${from + i}')
                  ]),
                  200);
            }))));
    await c.init();
    await tester.pumpWidget(IptvScope(
        controller: c, child: const MaterialApp(home: RadioScreen())));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'caz');
    await tester.pumpAndSettle();
    final more = find.text('Daha fazla göster');
    await tester.scrollUntilVisible(more, 300,
        scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(more);
    await tester.pumpAndSettle();
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(calls, hasLength(2));
    expect(calls.last.queryParameters['offset'], '60');
    expect(calls.last.queryParameters.containsKey('name'), isFalse);
  });

  for (final size in const [Size(360, 740), Size(1280, 720)]) {
    testWidgets('Radyo ana ekrandan açılır ve çalar (${size.width.toInt()})',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final calls = <Uri>[];
      final out = _FakeOutput();
      final storage = MemoryStorage();
      final c = IptvController(storage,
          radio: RadioController(storage,
              directory: _directory(calls), output: out));
      await c.init();
      await tester.pumpWidget(SfBetaApp(controller: c));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Radyo'), 100,
          scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(find.text('Radyo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Radyo'));
      await tester.pumpAndSettle();
      expect(calls.single.queryParameters['countrycode'], 'TR');

      await tester.tap(find.text('Bütün dünya'));
      await tester.pumpAndSettle();
      expect(calls.last.queryParameters.containsKey('countrycode'), isFalse);

      await tester.tap(find.byTooltip('Favorilere ekle').first);
      await tester.pumpAndSettle();
      expect(storage.radios.single.name, 'Radyo Bir');

      await tester.tap(find.text('Radyo Bir'));
      await tester.pump();
      out.onStarted!();
      await tester.pumpAndSettle();
      expect(out.opened, ['http://example.com/a']);
      expect(find.text('Radyo çalıyor'), findsOneWidget);

      // Ana ekranda da çalar ve oradan durdurulur.
      await tester.pageBack();
      await tester.pumpAndSettle();
      final stop = find.byTooltip('Radyoyu durdur');
      await tester.scrollUntilVisible(stop, -100,
          scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(stop);
      await tester.pumpAndSettle();
      expect(c.radio.current, isNull);
      expect(tester.takeException(), isNull);
    });
  }
}
