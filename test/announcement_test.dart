import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sfbeta/main.dart';
import 'package:sfbeta/services/announcements.dart';
import 'package:sfbeta/state/iptv_controller.dart';

import 'memory_storage.dart';

void main() {
  test('duyurular okunur, bozuk kayıtlar atlanır', () {
    final l = Announcement.parse(jsonEncode({
      'duyurular': [
        {
          'id': 'a',
          'baslik': 'Bakım',
          'tur': 'uyari',
          'baslangic': '2027-01-05',
          'bitis': '2027-01-06',
          'baglanti': 'https://example.com/x'
        },
        {'id': 'bos'},
        'yazı',
        {'mesaj': 'Merhaba', 'baglanti': 'javascript:alert(1)'},
      ]
    }));
    expect(l.length, 2);
    expect(l.first.kind, AnnouncementKind.warning);
    expect(l.first.link, isNotNull);
    expect(l.first.isActive(DateTime(2027, 1, 4, 23)), isFalse);
    expect(l.first.isActive(DateTime(2027, 1, 6, 23)), isTrue);
    expect(l.first.isActive(DateTime(2027, 1, 7)), isFalse);
    expect(l.last.link, isNull);
    expect(l.last.isActive(DateTime(2030)), isTrue);
  });

  test('depodaki duyurular.json geçerlidir', () {
    final text = File('duyurular.json').readAsStringSync();
    expect((jsonDecode(text) as Map)['duyurular'], isA<List>());
    Announcement.parse(text);
  });

  testWidgets('duyuru ana sayfada görünür ve kapatılınca kaybolur',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final storage = MemoryStorage();
    final c = IptvController(storage,
        announcements: AnnouncementService(
            client: MockClient((_) async => http.Response.bytes(
                utf8.encode(jsonEncode({
                  'duyurular': [
                    {'id': 'd1', 'baslik': 'Yeni yıl', 'mesaj': 'Mutlu yıllar!'}
                  ]
                })),
                200))));
    await c.init();
    await c.loadAnnouncements();
    await tester.pumpWidget(SfBetaApp(controller: c));
    await tester.pumpAndSettle();
    expect(find.text('Mutlu yıllar!'), findsOneWidget);
    await tester.tap(find.byTooltip('Duyuruyu kapat'));
    await tester.pumpAndSettle();
    expect(find.text('Mutlu yıllar!'), findsNothing);
    expect(storage.dismissed, {'d1'});
  });
}
