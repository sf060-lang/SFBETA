import 'package:flutter/material.dart';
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
}
