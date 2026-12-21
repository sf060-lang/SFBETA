import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/main.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/services/storage.dart';
import 'package:sfbeta/state/iptv_controller.dart';

import '../test/memory_storage.dart';

String _where() {
  final ctx = FocusManager.instance.primaryFocus?.context;
  if (ctx == null) return 'yok';
  final names = <String>[];
  ctx.visitAncestorElements((e) {
    final n = e.widget.runtimeType.toString();
    if (['FocusCard', 'IconButton', 'Tab', 'TabBar', 'AppBar', 'InkWell', 'FocusColumn', 'LiveBrowser', '_Preview', 'ItemTile'].contains(n)) names.add(n);
    return names.length < 6;
  });
  return names.join(' < ');
}

Future<void> _font(String family, List<String> files) async {
  final l = FontLoader(family);
  for (final f in files) {
    l.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await l.load();
}

void main() {
  testWidgets('önizleme görüntüsü', (t) async {
    final fonts = '${Platform.environment['HOME']}/sdk/flutter/bin/cache/artifacts/material_fonts';
    await _font('Roboto', ['$fonts/Roboto-Regular.ttf', '$fonts/Roboto-Bold.ttf', '$fonts/Roboto-Medium.ttf']);
    await _font('MaterialIcons', ['$fonts/MaterialIcons-Regular.otf']);
    t.view.physicalSize = const Size(960, 540);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = MemoryStorage()
      ..settings = const AppSettings(autoEpg: false)
      ..sources = const [IptvSource(id: 's', name: 'Ev listem', type: SourceType.m3u, m3uUrl: 'x')]
      ..active = 's'
      ..caches['s'] = ContentCache(
        savedAt: DateTime.now(),
        live: [
          for (final (n, g) in [('TRT 1 HD', 'Ulusal'), ('Show TV', 'Ulusal'), ('TR: Kanal D HD 1080p Yedek Yayın (Avrupa)', 'Ulusal'), ('ATV', 'Ulusal'), ('Star TV', 'Ulusal'), ('TRT Spor', 'Spor'), ('beIN Sports 1', 'Spor'), ('CNN Türk', 'Haber'), ('NTV', 'Haber')])
            MediaItem(id: n, name: n, url: 'http://example.com/live/u/p/$n.ts', group: g, type: ContentType.live),
        ],
        movies: const [],
        series: const [],
      );
    final c = IptvController(s);
    await c.init();
    await t.pumpWidget(SfBetaApp(controller: c));
    await t.pumpAndSettle();
    await t.tap(find.text('İzlemeye başla'));
    await t.pumpAndSettle();
    // Kumandayla: kanallar sütununa geçip ikinci kanala in.
    debugPrint('F0 ${_where()}');
    // Kumanda: aşağı (Ulusal), OK, sağa (kanallar), aşağı (Show TV).
    for (final k in [LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.select, LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowDown]) {
      await t.sendKeyEvent(k);
      await t.pumpAndSettle();
      debugPrint('F ${k.keyLabel} ${_where()}');
    }
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('onizleme_tv.png'));
  });
}
