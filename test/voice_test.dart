import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/main.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/services/storage.dart';
import 'package:sfbeta/services/voice_command.dart';
import 'package:sfbeta/services/voice_input.dart';
import 'package:sfbeta/state/iptv_controller.dart';

import 'memory_storage.dart';

MediaItem _item(String name,
        {ContentType type = ContentType.live, String group = 'Ulusal'}) =>
    MediaItem(id: name, name: name, url: 'u/$name', group: group, type: type);

class _FakeVoice extends VoiceInput {
  final List<String> heard;
  _FakeVoice(this.heard);
  @override
  Future<bool> available() async => true;
  @override
  Future<List<String>> listen() async => heard;
}

void main() {
  final pool = [
    _item('TR: TRT 1 FHD'),
    _item('TRT 2 HD'),
    _item('TRT 10'),
    _item('SHOWTV HD'),
    _item('Kanal D HD'),
    _item('ATV HD'),
    _item('ATV 4K'),
    _item('Haber Global'),
    _item('Kara Şövalye', type: ContentType.movie),
  ];
  List<String> names(String said) {
    final c = VoiceCommand.parse(said);
    return VoiceMatches.find(pool, c.query).items.map((e) => e.name).toList();
  }

  test('komutlar çözülür', () {
    expect(VoiceCommand.parse('TRT 1 aç').query, 'trt 1');
    expect(VoiceCommand.parse("Show TV'yi açar mısın").query, 'show tv');
    expect(VoiceCommand.parse('Kanal D').query, 'kanal d');
    expect(VoiceCommand.parse('sonraki kanal').action, VoiceAction.next);
    expect(VoiceCommand.parse('Önceki kanala geç').action, VoiceAction.previous);
    final f = VoiceCommand.parse('Kara Şövalye filmini aç');
    expect((f.query, f.type), ('kara sovalye', ContentType.movie));
    final g = VoiceCommand.parse('spor kanallarını göster');
    expect((g.action, g.query), (VoiceAction.group, 'spor'));
    expect(VoiceCommand.parse('filmleri göster').query, '');
  });

  test('söylenen kanal bulunur', () {
    expect(names('TRT 1 aç'), ['TR: TRT 1 FHD']);
    expect(names('trt bir'), ['TR: TRT 1 FHD']);
    expect(names('Show TV aç'), ['SHOWTV HD']);
    expect(names("Kanal D'yi aç"), ['Kanal D HD']);
    expect(names('Kara Şövalye'), ['Kara Şövalye']);
    // Aynı kanalın iki sürümü varsa ikisi de sunulur.
    expect(names('ATV aç'), ['ATV HD', 'ATV 4K']);
    // Yanlış duyulan ad yaklaşık olarak bulunur ama sorulmadan açılmaz.
    final m = VoiceMatches.find(pool, 'haber globel');
    expect(m.items.single.name, 'Haber Global');
    expect(m.certain, isFalse);
    expect(names('olmayan bir şey'), isEmpty);
  });

  test('gruplar bulunur', () {
    expect(VoiceMatches.groups(['Ulusal', 'TR | SPOR HD', 'Sporcu'], 'spor'),
        ['TR | SPOR HD', 'Sporcu']);
  });

  Future<void> open(WidgetTester tester, List<String> heard) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final old = VoiceInput.instance;
    VoiceInput.instance = _FakeVoice(heard);
    addTearDown(() => VoiceInput.instance = old);
    final s = MemoryStorage()
      ..settings = const AppSettings(autoEpg: false)
      ..sources = const [
        IptvSource(id: 's', name: 'Ev', type: SourceType.m3u, m3uUrl: 'x')
      ]
      ..active = 's'
      ..caches['s'] = ContentCache(
          savedAt: DateTime.now(),
          live: pool.where((e) => e.type == ContentType.live).toList(),
          movies: const [],
          series: const []);
    final c = IptvController(s);
    await c.init();
    await tester.pumpWidget(SfBetaApp(controller: c));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Sesli komut'));
    await tester.pumpAndSettle();
  }

  testWidgets('birden çok sonuçta seçim sorulur', (tester) async {
    await open(tester, ['ATV aç']);
    expect(find.text('Hangisini açayım?'), findsOneWidget);
    expect(find.text('ATV HD'), findsOneWidget);
    expect(find.text('ATV 4K'), findsOneWidget);
  });

  testWidgets('bulunamayan kanal söylenir', (tester) async {
    await open(tester, ['zxqw aç']);
    expect(find.text('"zxqw aç" bulunamadı.'), findsOneWidget);
  });
}
