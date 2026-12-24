import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/screens/vpn_screen.dart';
import 'package:sfbeta/services/vpn.dart';

void main() {
  for (final size in const [Size(360, 740), Size(1280, 720)]) {
    testWidgets('VPN ekranı durumu gösterir, uygulamayı açar (${size.width})',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const channel = MethodChannel('sfbeta/apps');
      final opened = <String>[];
      var active = false;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel,
          (call) async {
        final package = (call.arguments as Map?)?['package'] as String?;
        switch (call.method) {
          case 'vpnActive':
            return active;
          case 'installed':
            return package == vpnApps.first.package;
          case 'open':
            opened.add(package!);
            return true;
        }
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null));

      await tester.pumpWidget(const MaterialApp(home: VpnScreen()));
      await tester.pumpAndSettle();
      expect(find.text('VPN kapalı'), findsOneWidget);
      expect(find.text('Aç'), findsOneWidget);
      expect(find.text('Kur'), findsWidgets);
      await tester.tap(find.text('Proton VPN'));
      await tester.pumpAndSettle();
      expect(opened, [vpnApps.first.package]);

      // VPN uygulamasından dönülünce durum yenilenir.
      active = true;
      for (final s in const [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await tester.pumpAndSettle();
      expect(find.text('VPN açık'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
