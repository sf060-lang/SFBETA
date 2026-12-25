import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sfbeta/main.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/services/radio.dart';
import 'package:sfbeta/services/radio_output.dart';
import 'package:sfbeta/services/radio_session.dart';
import 'package:sfbeta/services/storage.dart';
import 'package:sfbeta/state/iptv_controller.dart';
import 'package:sfbeta/state/radio_controller.dart';

import 'memory_storage.dart';

class _FakeOutput extends RadioOutput {
  final opened = <String>[];
  final headers = <Map<String, String>>[];
  final muted = <bool>[];
  @override
  Future<void> open(String url,
      {Map<String, String> headers = const {}}) async {
    opened.add(url);
    this.headers.add(headers);
  }

  @override
  Future<void> stop() async {}
  @override
  Future<void> setMuted(bool m) async => muted.add(m);
  @override
  Future<void> dispose() async {}
}

class _FakeSession extends RadioSession {
  final states = <String>[];
  @override
  void show(
          {required String title,
          required String text,
          required String state}) =>
      states.add('$title:$state');
  @override
  void hide() => states.add('hide');
}

RadioDirectory _directory() => RadioDirectory(
    client: MockClient((r) async => http.Response(
        jsonEncode([
          for (final id in ['a', 'b', 'c'])
            {
              'stationuuid': id,
              'name': 'Radyo $id',
              'url_resolved': 'http://example.com/$id'
            }
        ]),
        200)));

RadioStation _station(String id) =>
    RadioStation(id: id, name: id, url: 'http://example.com/$id');

const _channel = MediaItem(
    id: '7',
    name: 'Haber Kanalı',
    url: 'http://tv.example/7.ts',
    group: 'Haber',
    type: ContentType.live,
    headers: {'Referer': 'http://x.example'});

void main() {
  test('Araç Modu bağlantı gelene kadar dener, gelince çalar', () {
    fakeAsync((async) {
      final out = _FakeOutput();
      final c = RadioController(MemoryStorage(),
          directory: _directory(), output: out, session: _FakeSession());
      c.play(_station('a'), queue: [_station('a')], keepTrying: true);
      async.flushMicrotasks();
      out.onStarted!();
      expect(c.status, RadioStatus.playing);
      // Tünel: ses kesilir, uzun süre bağlanılamaz.
      async.elapse(const Duration(minutes: 5));
      expect(c.status, RadioStatus.connecting);
      expect(c.retrying, isTrue);
      expect(out.opened.length, greaterThan(5));
      // Bekleme sırasında gelmeyen, denemede gelen ses.
      out.onStarted!();
      expect(c.status, RadioStatus.playing);
      expect(c.retrying, isFalse);
      // Yayın biterse hemen değil, kısa beklemeyle yeniden açılır.
      final before = out.opened.length;
      out.onEnded!();
      async.elapse(const Duration(seconds: 2));
      expect(out.opened.length, before + 1);
      // Duraklatınca deneme de durur.
      c.pause();
      async.elapse(const Duration(minutes: 5));
      expect(out.opened.length, before + 1);
      expect(c.status, RadioStatus.paused);
      c.dispose();
    });
  });

  test('ses düzenli geldikçe yayın kopmuş sayılmaz', () {
    fakeAsync((async) {
      final out = _FakeOutput();
      final c = RadioController(MemoryStorage(),
          directory: _directory(), output: out, session: _FakeSession());
      c.play(_station('a'), keepTrying: true);
      async.flushMicrotasks();
      for (var i = 0; i < 20; i++) {
        out.onStarted!();
        async.elapse(const Duration(seconds: 10));
      }
      expect(out.opened.length, 1);
      expect(c.status, RadioStatus.playing);
      c.dispose();
    });
  });

  test('direksiyon tuşları listede gezer, duraklatır ve sürdürür', () async {
    final out = _FakeOutput();
    final session = _FakeSession();
    final c = RadioController(MemoryStorage(),
        directory: _directory(), output: out, session: session);
    addTearDown(c.dispose);
    final queue = [_station('a'), _station('b')];
    Future<void> press(String k) async {
      session.onCommand!(k);
      await pumpEventQueue();
    }

    await c.play(queue.first, queue: queue, keepTrying: true);
    await press('next');
    expect(c.current!.id, 'b');
    await press('next');
    expect(c.current!.id, 'a');
    await press('previous');
    expect(c.current!.id, 'b');
    await press('pause');
    expect(c.status, RadioStatus.paused);
    await press('play');
    expect(c.status, RadioStatus.connecting);
    expect(out.opened.last, 'http://example.com/b');
    await press('mute');
    expect(out.muted.last, isTrue);
    await press('unmute');
    expect(out.muted.last, isFalse);
    await press('stop');
    expect(c.current, isNull);
    expect(session.states.first, 'a:connecting');
    expect(session.states.last, 'hide');
  });

  // Haritanın yanındaki dar alan, yarım ekran, alt yarı ve tam ekran.
  for (final size in const [
    Size(320, 560),
    Size(512, 560),
    Size(1024, 300),
    Size(1024, 600)
  ]) {
    testWidgets('Araç Modu ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final storage = MemoryStorage()
        ..sources = const [
          IptvSource(
              id: '1',
              name: 'Test',
              type: SourceType.m3u,
              m3uUrl: 'http://x.example/l.m3u')
        ]
        ..active = '1'
        ..settings = const AppSettings(autoEpg: false)
        ..caches['1'] = ContentCache(
            savedAt: DateTime.now(),
            live: const [_channel],
            movies: const [],
            series: const []);
      final out = _FakeOutput();
      final session = _FakeSession();
      final c = IptvController(storage,
          radio: RadioController(storage,
              directory: _directory(), output: out, session: session));
      await c.init();
      await tester.pumpWidget(SfBetaApp(controller: c));
      await tester.pumpAndSettle();
      final tile = find.text('Araç Modu');
      await tester.scrollUntilVisible(tile, 80,
          scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Radyo a'));
      await tester.pump();
      out.onStarted!();
      await tester.pumpAndSettle();
      expect(find.text('Oynatılıyor'), findsOneWidget);
      await tester.tap(find.byTooltip('Sonraki yayın'));
      await tester.pump();
      expect(c.radio.current!.id, 'b');
      out.onStarted!();
      await tester.pumpAndSettle();

      await tester.tap(find.text('TV (ses)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Haber Kanalı'));
      await tester.pump();
      out.onStarted!();
      await tester.pumpAndSettle();
      expect(out.opened.last, 'http://tv.example/7.ts');
      expect(out.headers.last['Referer'], 'http://x.example');
      expect(out.headers.last['User-Agent'], c.settings.userAgent);
      expect(storage.radios, isEmpty);

      await tester.tap(find.byTooltip('Duraklat'));
      await tester.pumpAndSettle();
      expect(find.text('Duraklatıldı'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await c.radio.stop();
      await tester.pumpAndSettle();
    });
  }
}
