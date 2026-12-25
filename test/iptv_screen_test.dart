import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
            type: ContentType.movie),
        MediaItem(
            id: 'm2',
            name: 'Çok uzun adlı bir örnek film, ikinci bölüm (2026)',
            url: 'u2',
            group: 'Aksiyon',
            type: ContentType.movie),
      ],
      series: const [
        MediaItem(
            id: 'd1',
            name: 'Dizi bir',
            url: '',
            group: 'Dram',
            type: ContentType.series,
            seriesId: '1'),
        MediaItem(
            id: 'd2',
            name: 'Dizi iki',
            url: '',
            group: 'Dram',
            type: ContentType.series,
            seriesId: '2'),
      ],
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
      // Büyük IPTV kutusu yok; bölümler istenen sırada.
      expect(find.text('IPTV'), findsNothing);
      expect(find.text('İzlemeye başla'), findsNothing);
      final order = [
        for (final s in const ['Canlı TV', 'Filmler', 'Diziler', 'Radyo'])
          tester.getTopLeft(find.text(s))
      ];
      for (var i = 1; i < order.length; i++) {
        final a = order[i - 1], b = order[i];
        // Seçili kutu hafif büyüdüğü için aynı satırda birkaç piksel oynar.
        final sameRow = (b.dy - a.dy).abs() < 20;
        expect(sameRow ? b.dx > a.dx : b.dy > a.dy, isTrue);
      }

      await tester.tap(find.text('Canlı TV'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Canlı TV (30)'), findsOneWidget);
      if (size.width > 1000) {
        // Geniş ekranda kanal listesi ve sağda önizleme penceresi.
        expect(find.textContaining('İzlemek için soldan bir kanal seç'),
            findsOneWidget);
        expect(find.byTooltip('Tam ekran'), findsNothing);
      }

      for (final tab in ['Filmler', 'Diziler', 'EPG', 'Favoriler', 'Listelerim']) {
        final f = find.textContaining(tab).first;
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }
      expect(find.text('Yeni liste oluştur'), findsOneWidget);
    });
  }

  testWidgets('kumandada OK, ilk kutu olan Canlı TV\'yi açar', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = await _controller();
    await tester.pumpWidget(SfBetaApp(controller: c));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.textContaining('Canlı TV (30)'), findsOneWidget);
  });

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
    await tester.tap(find.text('Canlı TV'));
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
    await tester.tap(find.text('Canlı TV'));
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

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    for (final (tab, group) in const [
      ('Filmler', 'Aksiyon'),
      ('Diziler', 'Dram')
    ]) {
      testWidgets('$tab kutucuk olarak dizilir (${size.width.toInt()})',
          (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final c = await _controller();
        await tester.pumpWidget(SfBetaApp(controller: c));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Canlı TV'));
        await tester.pumpAndSettle();
        final t = find.textContaining(tab).first;
        await tester.ensureVisible(t);
        await tester.pumpAndSettle();
        await tester.tap(t);
        await tester.pumpAndSettle();
        if (size.width > 1000) {
          // Geniş ekranda "Tümü" seçiliyken de kutucuk.
          expect(find.byType(ItemGridTile), findsNWidgets(2));
        }
        await tester.tap(find.text(group));
        await tester.pumpAndSettle();
        expect(find.byType(ItemGridTile), findsNWidgets(2));
        expect(find.byType(ItemTile), findsNothing);
        final a = tester.getRect(find.byType(ItemGridTile).at(0));
        final b = tester.getRect(find.byType(ItemGridTile).at(1));
        expect(a.top, b.top);
        expect(b.left, greaterThan(a.left));
        // Afiş biçimi: boyu eninden uzun.
        expect(a.height, greaterThan(a.width));
      });
    }
  }
}
