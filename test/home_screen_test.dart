import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/main.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/state/iptv_controller.dart';

import 'memory_storage.dart';

void main() {
  testWidgets('ana ekranda IPTV bölümü var, liste ekleme açılır',
      (tester) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = IptvController(MemoryStorage());
    await c.init();
    await tester.pumpWidget(SfBetaApp(controller: c));
    expect(find.text('SFBETA'), findsOneWidget);
    expect(find.text('IPTV'), findsOneWidget);
    expect(find.text('Başlamak için kendi IPTV listeni ekle.'), findsOneWidget);
    expect(find.text('Ayarlar'), findsOneWidget);
    expect(find.text('Listelerim'), findsOneWidget);

    await tester.tap(find.text('Liste ekle').first);
    await tester.pumpAndSettle();
    expect(find.text('Kaynaklar'), findsOneWidget);

    await tester.tap(find.text('Kaynak ekle'));
    await tester.pumpAndSettle();
    expect(find.text('M3U'), findsOneWidget);
    expect(find.text('Xtream Codes'), findsOneWidget);

    await tester.tap(find.text('Xtream Codes'));
    await tester.pumpAndSettle();
    expect(find.text('Sunucu adresi'), findsOneWidget);
    expect(find.text('Şifre'), findsOneWidget);
  });

  testWidgets('Ayarlar ekranı açılır ve biçim değişir', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = IptvController(MemoryStorage());
    await c.init();
    await tester.pumpWidget(SfBetaApp(controller: c));
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();
    expect(find.text('Şifre belirle'), findsOneWidget);
    expect(find.text('İnternet hız testi'), findsOneWidget);
    await tester.scrollUntilVisible(
        find.text('Kanalları 24 saatte bir güncelle'), 200);
    expect(find.text('Kanalları 24 saatte bir güncelle'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('HLS (m3u8)'), 200);
    await tester.ensureVisible(find.text('HLS (m3u8)'));
    await tester.pumpAndSettle();
    expect(c.settings.liveFormat, LiveFormat.ts);
    await tester.tap(find.text('HLS (m3u8)'));
    await tester.pumpAndSettle();
    expect(c.settings.liveFormat, LiveFormat.m3u8);
  });
}
