import 'dart:convert';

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
}
