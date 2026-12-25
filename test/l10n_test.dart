import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/l10n/l10n.dart';
import 'package:sfbeta/l10n/translations.dart';
import 'package:sfbeta/main.dart';
import 'package:sfbeta/services/guide.dart';
import 'package:sfbeta/state/iptv_controller.dart';

import 'memory_storage.dart';

void main() {
  tearDown(() => AppLanguage.use('tr'));

  test('çeviri tablosu tutarlı', () {
    final slot = RegExp(r'\{n?\}');
    List<String> slots(String s) =>
        [for (final m in slot.allMatches(s)) m.group(0)!];
    final seen = <String>{};
    for (final line in translationTable.trim().split('\n')) {
      final cells = line.split('|');
      expect(cells.length, anyOf(2, 6), reason: line);
      expect(seen.add(cells.first), isTrue, reason: 'iki kez: $line');
      for (final c in cells.skip(1)) {
        expect(c.trim(), isNotEmpty, reason: line);
        expect(slots(c), slots(cells.first), reason: line);
      }
    }
  });

  test('metinler ve sayılı kalıplar çevrilir', () {
    expect(tr('Ayarlar'), 'Ayarlar');
    AppLanguage.use('en');
    expect(tr('Ayarlar'), 'Settings');
    expect(tr('12 kanal'), '12 channels');
    expect(tr('İyi akşamlar, hoş geldin!'), 'Good evening, welcome!');
    expect(tr('Açılmadı, VLC ile deneniyor (3/5)'),
        'Did not open, trying VLC (3/5)');
    expect(tr('Oynatıcı: MPV · Ses: 6 kanal'), 'Player: MPV · Audio: 6 channels');
    expect(tr('Spor Kanalı HD'), 'Spor Kanalı HD');
    AppLanguage.use('de');
    expect(tr('Ayarlar'), 'Einstellungen');
    AppLanguage.use('xx');
    expect(AppLanguage.current.value, 'tr');
  });

  test('Fransızca, Arapça ve Rusça seçilir; çevirisi olmayan İngilizce kalır',
      () {
    for (final (code, text) in const [
      ('fr', 'Paramètres'),
      ('ar', 'الإعدادات'),
      ('ru', 'Настройки')
    ]) {
      AppLanguage.use(code);
      expect(tr('Ayarlar'), text);
      expect(tr('Nasıl kullanılır?'), 'How do I use it?');
    }
  });

  testWidgets('Arapçada ekran sağdan sola dizilir', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = IptvController(MemoryStorage());
    await c.init();
    await tester.pumpWidget(SfBetaApp(controller: c));
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.text('Canlı TV')).dx,
        lessThan(tester.getCenter(find.text('Filmler')).dx));
    await c.setLanguage('ar');
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.text('البث المباشر')).dx,
        greaterThan(tester.getCenter(find.text('الأفلام')).dx));
    expect(tester.takeException(), isNull);
  });

  test('kılavuzun tamamı İngilizceye çevrilir', () {
    AppLanguage.use('en');
    for (final s in guideSections) {
      for (final t in s.topics) {
        for (final text in [s.title, t.title, t.summary, ...t.steps]) {
          expect(tr(text), isNot(text), reason: text);
        }
      }
    }
  });

  testWidgets('dil ana sayfadan değişir ve saklanır', (tester) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final storage = MemoryStorage();
    final c = IptvController(storage);
    await c.init();
    await tester.pumpWidget(SfBetaApp(controller: c));
    expect(find.text('Canlı TV'), findsOneWidget);
    await tester.tap(find.byTooltip('Dil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(storage.language, 'en');
    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(find.text('Add your own IPTV list to get started.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
