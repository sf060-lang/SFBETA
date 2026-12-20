import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/services/m3u_parser.dart';

void main() {
  final text = File('test/fixtures/sample.m3u').readAsStringSync();
  final r = M3uParser.parse(text);

  test('başlıktaki EPG adresi okunur', () {
    expect(r.epgUrl, 'http://example.com/epg.xml');
  });

  test('tüm girdiler okunur', () {
    expect(r.items.length, 6);
  });

  test('öznitelikler ve başlık doğru okunur', () {
    final h = r.items[0];
    expect(h.name, 'Haber 1 HD');
    expect(h.group, 'Haber');
    expect(h.epgId, 'haber1.tr');
    expect(h.logo, 'http://example.com/logo/haber1.png');
    expect(h.type, ContentType.live);
    expect(h.url, 'http://example.com/live/haber1.m3u8');
  });

  test('başlıktaki virgül korunur, boş logo yok sayılır', () {
    final s = r.items[1];
    expect(s.name, 'Spor, Canlı');
    expect(s.logo, isNull);
    expect(s.url.endsWith('.ts'), isTrue);
  });

  test('#EXTGRP grubu ve Türkçe karakterler', () {
    final c = r.items[2];
    expect(c.name, 'Çocuk Kanalı');
    expect(c.group, 'Çocuk');
  });

  test('film ve dizi türleri ayrılır', () {
    expect(r.items[3].type, ContentType.movie);
    expect(r.items[3].group, 'Filmler | Aksiyon');
    expect(r.items[4].type, ContentType.series);
  });

  test('EXTINF olmayan adres de eklenir', () {
    final n = r.items[5];
    expect(n.group, 'Diğer');
    expect(n.type, ContentType.live);
    expect(n.name, 'ciplak.m3u8');
  });

  test('Windows satır sonları', () {
    final r2 = M3uParser.parse(text.replaceAll('\n', '\r\n'));
    expect(r2.items.length, 6);
    expect(r2.items[0].url, 'http://example.com/live/haber1.m3u8');
  });
}
