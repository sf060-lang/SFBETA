import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/main.dart';
import 'package:sfbeta/models/models.dart';
import 'package:sfbeta/screens/guide_screen.dart';
import 'package:sfbeta/services/guide.dart';
import 'package:sfbeta/state/iptv_controller.dart';

import 'memory_storage.dart';

void main() {
  test('kılavuzda sunucu adresi geçmez', () {
    final host = Uri.parse(IptvSource.subscriptionServer).host;
    for (final s in guideSections) {
      for (final t in s.topics) {
        expect(t.steps, isNotEmpty);
        expect([t.title, t.summary, ...t.steps].join(' '),
            isNot(contains(host)));
      }
    }
  });

  for (final size in const [Size(360, 740), Size(1280, 720)]) {
    testWidgets('kılavuz Ayarlar\'dan açılır (${size.width.toInt()})',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = IptvController(MemoryStorage());
      await c.init();
      await tester.pumpWidget(SfBetaApp(controller: c));
      await tester.tap(find.byTooltip('Ayarlar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kullanım kılavuzu'));
      await tester.pumpAndSettle();
      expect(find.text('Nasıl kullanılır?'), findsOneWidget);

      final topic = find.text('Destek isterken ne yazmalıyım?');
      await tester.scrollUntilVisible(topic, 200,
          scrollable: find.byType(Scrollable).last);
      await tester.ensureVisible(topic);
      await tester.pumpAndSettle();
      await tester.tap(topic);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Cihaz bilgileri'), 200,
          scrollable: find.byType(Scrollable).last);
      expect(find.text('Giriş türü: Liste eklenmemiş'), findsOneWidget);
    });
  }

  testWidgets('uzun konu kumandanın aşağı okuyla sonuna kadar okunur',
      (tester) async {
    tester.view.physicalSize = const Size(960, 540);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final topic = guideSections[1].topics[2];
    await tester.pumpWidget(MaterialApp(home: GuideTopicScreen(topic: topic)));
    await tester.pumpAndSettle();
    for (var i = 0; i < topic.steps.length; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }
    expect(find.text(topic.steps.last).hitTestable(), findsOneWidget);
  });
}
