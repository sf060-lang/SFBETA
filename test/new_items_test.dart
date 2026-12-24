import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/main.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/screens/new_items_screen.dart';
import 'package:sfbeta/services/storage.dart';
import 'package:sfbeta/state/iptv_controller.dart';

import 'memory_storage.dart';

void main() {
  testWidgets('yeni eklenenlerin adları görünür, kilitli grup görünmez',
      (tester) async {
    tester.view.physicalSize = const Size(360, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final storage = MemoryStorage()..pin = '1234';
    final c = IptvController(storage);
    await tester.runAsync(() async {
      final dir = await Directory.systemTemp.createTemp('yeni');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/liste.m3u');
      await file.writeAsString('#EXTM3U\n'
          '#EXTINF:-1 group-title="Ulusal",Eski Kanal\nhttp://x.example/live/1.ts\n'
          '#EXTINF:-1 group-title="Ulusal",Yepyeni Kanal\nhttp://x.example/live/2.ts\n'
          '#EXTINF:-1 group-title="XXX Adult",Gizli Kanal\nhttp://x.example/live/3.ts\n');
      storage.caches['s1'] = ContentCache(
        savedAt: DateTime.now(),
        live: const [
          MediaItem(
              id: 'http://x.example/live/1.ts',
              name: 'Eski Kanal',
              url: 'http://x.example/live/1.ts',
              group: 'Ulusal',
              type: ContentType.live)
        ],
        movies: const [],
        series: const [],
      );
      await c.init();
      await c.select(IptvSource(
          id: 's1', name: 'Liste', type: SourceType.m3u, m3uUrl: file.path));
      await c.reload();
    });
    expect(c.addedItems.map((i) => i.name), ['Yepyeni Kanal']);
    expect(c.updateMessage, contains('1 yeni içerik'));

    await tester.pumpWidget(SfBetaApp(controller: c));
    await tester.pump();
    await tester.tap(find.text('Yepyeni Kanal'));
    await tester.pumpAndSettle();
    expect(find.byType(NewItemsScreen), findsOneWidget);
    expect(find.text('Canlı TV (1)'), findsOneWidget);
    expect(find.text('Yepyeni Kanal'), findsOneWidget);
    expect(find.text('Gizli Kanal'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
