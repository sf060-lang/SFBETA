import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/main.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/services/storage.dart';
import 'package:sfbeta/state/iptv_controller.dart';

class _MemoryStorage extends Storage {
  List<IptvSource> sources = [];
  @override
  Future<List<IptvSource>> loadSources() async => sources;
  @override
  Future<void> saveSources(List<IptvSource> s) async => sources = s;
  @override
  Future<String?> activeSourceId() async => null;
  @override
  Future<void> setActiveSourceId(String? id) async {}
  @override
  Future<Set<String>> loadFavorites(String sourceId) async => {};
  @override
  Future<void> saveFavorites(String sourceId, Set<String> favs) async {}
  @override
  Future<AppSettings> loadSettings() async => const AppSettings();
  @override
  Future<void> saveSettings(AppSettings s) async {}
}

void main() {
  testWidgets('ana ekranda IPTV bölümü var, liste ekleme açılır',
      (tester) async {
    final c = IptvController(_MemoryStorage());
    await c.init();
    await tester.pumpWidget(SfBetaApp(controller: c));
    expect(find.text('SFBETA'), findsOneWidget);
    expect(find.text('IPTV'), findsOneWidget);
    expect(find.text('Kendi listeni ekle'), findsOneWidget);
    expect(find.text('Ayarlar'), findsOneWidget);

    await tester.tap(find.text('IPTV'));
    await tester.pumpAndSettle();
    expect(find.text('Listelerim'), findsOneWidget);

    await tester.tap(find.text('Liste ekle'));
    await tester.pumpAndSettle();
    expect(find.text('M3U'), findsOneWidget);
    expect(find.text('Xtream Codes'), findsOneWidget);

    await tester.tap(find.text('Xtream Codes'));
    await tester.pumpAndSettle();
    expect(find.text('Sunucu adresi'), findsOneWidget);
    expect(find.text('Şifre'), findsOneWidget);
  });

  testWidgets('Ayarlar ekranı açılır ve biçim değişir', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    addTearDown(tester.view.reset);
    final c = IptvController(_MemoryStorage());
    await c.init();
    await tester.pumpWidget(SfBetaApp(controller: c));
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    expect(find.text('Canlı yayın biçimi (Xtream)'), findsOneWidget);
    expect(c.settings.liveFormat, LiveFormat.ts);
    await tester.tap(find.text('HLS (m3u8)'));
    await tester.pumpAndSettle();
    expect(c.settings.liveFormat, LiveFormat.m3u8);
  });
}
