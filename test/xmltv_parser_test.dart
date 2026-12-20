import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/services/xmltv_parser.dart';
import 'package:sfbeta/state/iptv_controller.dart';

void main() {
  test('saat dilimi UTC\'ye çevrilir', () {
    expect(XmltvParser.parseTime('20261220093000 +0300'),
        DateTime.utc(2026, 12, 20, 6, 30));
    expect(XmltvParser.parseTime('20261220093000'),
        DateTime.utc(2026, 12, 20, 9, 30));
    expect(XmltvParser.parseTime('bozuk'), isNull);
  });

  test('programlar kanala göre sıralı okunur', () {
    final xml = File('test/fixtures/sample_epg.xml').readAsStringSync();
    final epg = XmltvParser.parse(xml);
    expect(epg.keys, containsAll(['haber1.tr', 'spor1.tr']));
    final h = epg['haber1.tr']!;
    expect(h.length, 2);
    expect(h.first.title, 'Erken Haber & Hava');
    expect(h.last.title, 'Sabah Haberleri');
    expect(h.last.description, 'Günün öne çıkan haberleri.');
    expect(h.last.isNow(DateTime.utc(2026, 12, 20, 6, 30)), isTrue);
  });

  test('zaman aralığı filtresi', () {
    final xml = File('test/fixtures/sample_epg.xml').readAsStringSync();
    final epg = XmltvParser.parse(xml,
        from: DateTime.utc(2026, 12, 20, 6, 15),
        to: DateTime.utc(2026, 12, 20, 6, 45));
    expect(epg['haber1.tr']!.single.title, 'Sabah Haberleri');
    expect(epg.containsKey('spor1.tr'), isFalse);
  });

  test('Türkçe karakterli arama normalleştirme', () {
    expect(IptvController.normalize('ÇOCUK Kanalı'), 'cocuk kanali');
  });
}
