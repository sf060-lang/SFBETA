import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/l10n/l10n.dart' show AppLanguage, tr;
import 'package:sfbeta/main.dart';
import 'package:sfbeta/services/changelog.dart';
import 'package:sfbeta/state/iptv_controller.dart';

import 'memory_storage.dart';

void main() {
  final all = parseReleases(File('yenilikler.json').readAsStringSync());

  test('yayınlanan sürümün yenilikleri yazılmış ve çevrilmiş', () {
    final version = RegExp(r'^version: ([\d.]+)\+', multiLine: true)
        .firstMatch(File('pubspec.yaml').readAsStringSync())!
        .group(1);
    expect(all.first.version, version);
    AppLanguage.use('en');
    addTearDown(() => AppLanguage.use('tr'));
    for (final r in all) {
      expect(r.changes, isNotEmpty);
      for (final c in r.changes) {
        expect(tr(c), isNot(c), reason: c);
      }
    }
  });

  test('son görülen sürümden sonrakiler seçilir', () {
    List<String> since(String current, String? seen) =>
        [for (final r in releasesSince(all, current, seen)) r.version];
    expect(since('1.17.0', '1.15.7'), ['1.17.0', '1.16.0']);
    expect(since('1.17.0', '1.17.0'), isEmpty);
    expect(since('1.17.0', null), ['1.17.0']);
    expect(since('1.17.0', '1.2.0'), ['1.17.0']);
    expect(since('9.9.9', '1.17.0'), isEmpty);
  });

  test('ilk kurulumda gösterilmez', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final storage = MemoryStorage();
    final c = IptvController(storage)..appVersion = all.first.version;
    await c.loadWhatsNew();
    expect(c.whatsNew, isEmpty);
    expect(storage.seenVersion, all.first.version);
  });

  testWidgets('güncellemeden sonra bir kez açılır', (tester) async {
    final storage = MemoryStorage()..seenVersion = all[1].version;
    final c = IptvController(storage)
      ..appVersion = all.first.version
      ..whatsNew = releasesSince(all, all.first.version, all[1].version);
    await tester.pumpWidget(SfBetaApp(controller: c));
    await tester.pumpAndSettle();
    expect(find.text('Sürüm ${all.first.version}'), findsOneWidget);
    expect(find.text(all.first.changes.first), findsOneWidget);
    expect(storage.seenVersion, all.first.version);
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();
    expect(find.text('Yenilikler'), findsNothing);
    expect(c.whatsNew, isEmpty);
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
