import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/main.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/services/storage.dart';
import 'package:sfbeta/state/iptv_controller.dart';

import 'package:sfbeta/widgets/item_tile.dart';

import 'memory_storage.dart';

Future<IptvController> _controller() async {
  final s = MemoryStorage()
    ..settings = const AppSettings(autoEpg: false)
    ..sources = const [
      IptvSource(id: 's', name: 'Ev listem', type: SourceType.m3u, m3uUrl: 'x')
    ]
    ..active = 's'
    ..caches['s'] = ContentCache(
      savedAt: DateTime.now(),
      live: [
        for (var i = 0; i < 30; i++)
          MediaItem(
              id: 'l$i',
              name: 'Çok uzun adlı örnek kanal numarası $i HD',
              url: 'http://example.com/live/u/p/$i.ts',
              group: i < 10 ? 'Ulusal' : (i < 20 ? 'Spor' : 'XXX'),
              type: ContentType.live),
      ],
      movies: const [
        MediaItem(
            id: 'm1',
            name: 'Film',
            url: 'u',
            group: 'Aksiyon',
            type: ContentType.movie)
      ],
      series: const [],
    );
  final c = IptvController(s);
  await c.init();
  return c;
}

void main() {
  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    testWidgets('IPTV sekmeleri taşmadan açılır (${size.width.toInt()})',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = await _controller();
      await tester.pumpWidget(SfBetaApp(controller: c));
      await tester.pumpAndSettle();
      expect(find.text('İzlemeye başla'), findsOneWidget);

      await tester.tap(find.text('İzlemeye başla'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Canlı TV (30)'), findsOneWidget);
      if (size.width > 1000) {
        // Geniş ekranda kanal listesi ve sağda önizleme penceresi.
        expect(find.textContaining('İzlemek için soldan bir kanal seç'),
            findsOneWidget);
        expect(find.byTooltip('Tam ekran'), findsNothing);
      }

      for (final tab in ['Rehber', 'Filmler', 'Favoriler', 'Listelerim']) {
        final f = find.textContaining(tab).first;
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }
      expect(find.text('Yeni liste oluştur'), findsOneWidget);
    });
  }

  testWidgets('kilit açıkken XXX grubu görünmez, ana ekranda kilit yok',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = await _controller();
    await c.setPin('1234');
    expect(c.live.length, 20);
    await tester.pumpWidget(SfBetaApp(controller: c));
    await tester.pumpAndSettle();
    await tester.tap(find.text('İzlemeye başla'));
    await tester.pumpAndSettle();
    expect(find.text('XXX'), findsNothing);
    expect(find.byTooltip('Kilidi aç'), findsOneWidget);
  });

  testWidgets('yalnızca yetişkin grubunda kanallar yan yana kutucuk olur',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = await _controller();
    await tester.pumpWidget(SfBetaApp(controller: c));
    await tester.pumpAndSettle();
    await tester.tap(find.text('İzlemeye başla'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spor'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemGridTile), findsNothing);
    expect(find.byType(ItemTile), findsWidgets);
    await tester.tap(find.text('XXX'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemGridTile), findsWidgets);
    expect(find.byType(ItemTile), findsNothing);
    // Kutucuklar yan yana: ilk iki kutucuk aynı satırda.
    final a = tester.getTopLeft(find.byType(ItemGridTile).at(0));
    final b = tester.getTopLeft(find.byType(ItemGridTile).at(1));
    expect(a.dy, b.dy);
    expect(b.dx, greaterThan(a.dx));
  });
}
