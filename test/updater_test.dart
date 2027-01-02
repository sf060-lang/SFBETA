import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sfbeta/services/updater.dart';
import 'package:sfbeta/state/iptv_controller.dart';

import 'memory_storage.dart';

Updater _updater(int build, {int status = 200}) => Updater(
      client: MockClient((req) async {
        expect(req.url.toString(), '${Updater.base}/version.json');
        return http.Response(
            jsonEncode({'version': '1.4.0', 'build': build, 'notes': 'Yeni'}),
            status);
      }),
    );

void main() {
  test('sürüm karşılaştırma ve APK seçimi', () {
    const u = UpdateInfo(version: '1.4.0', build: 12);
    expect(Updater.isNewer(u, 11), isTrue);
    expect(Updater.isNewer(u, 12), isFalse);
    expect(Updater.isNewer(u, 2011), isTrue); // arm64 bölünmüş APK
    expect(Updater.isNewer(u, 2012), isFalse);
    expect(Updater.apkName(11), 'SFBETA-android.apk');
    expect(Updater.apkName(2011), 'SFBETA-android-arm64.apk');
  });

  test('yeni sürüm varsa bulunur', () async {
    final c = IptvController(MemoryStorage(), updater: _updater(12))
      ..appBuild = 7;
    final u = await c.checkForUpdate();
    expect(u?.version, '1.4.0');
    expect(c.availableUpdate?.notes, 'Yeni');
  });

  test('aynı sürümde güncelleme gösterilmez', () async {
    final c = IptvController(MemoryStorage(), updater: _updater(7))
      ..appBuild = 7;
    expect(await c.checkForUpdate(), isNull);
  });

  test('elle denetimde hata bildirilir', () async {
    final c = IptvController(MemoryStorage(), updater: _updater(9, status: 404))
      ..appBuild = 7;
    expect(await c.checkForUpdate(manual: true), isNull);
    expect(c.updateCheckError, contains('404'));
  });

  group('indirme', () {
    late Directory temp;
    setUp(() async => temp = await Directory.systemTemp.createTemp('sfbeta'));
    tearDown(() => temp.delete(recursive: true));

    Updater updater(Stream<List<int>> Function() body) => Updater(
        client: MockClient.streaming((req, _) async =>
            http.StreamedResponse(body(), 200, contentLength: 4)),
        stallTimeout: const Duration(milliseconds: 100),
        tempDir: () async => temp);

    test('dosya tam iner ve ilerleme bildirilir', () async {
      final progress = <double>[];
      final file = await updater(() => Stream.fromIterable([
            [1, 2],
            [3, 4]
          ])).downloadApk(7, progress.add);
      expect(await file.readAsBytes(), [1, 2, 3, 4]);
      expect(progress, [0.5, 1]);
    });

    test('veri kesilirse sonsuza kadar beklenmez', () async {
      final body = StreamController<List<int>>()..add([1, 2]);
      await expectLater(
          updater(() => body.stream).downloadApk(7, (_) {}),
          throwsA(predicate((e) => '$e'.contains('İndirme durdu'))));
    });
  });
}
