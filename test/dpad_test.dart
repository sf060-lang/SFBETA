import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/main.dart';
import 'package:sfbeta/state/iptv_controller.dart';

import 'memory_storage.dart';

String? _focusedLabel(WidgetTester tester) {
  final f = FocusManager.instance.primaryFocus;
  if (f?.context == null) return null;
  final field = f!.context!.findAncestorWidgetOfExactType<TextField>();
  return field?.decoration?.labelText;
}

void main() {
  testWidgets('kumandanın aşağı/yukarı okları yazı alanları arasında geçer',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = IptvController(MemoryStorage());
    await c.init();
    await tester.pumpWidget(SfBetaApp(controller: c));
    await tester.pumpAndSettle();

    // Ana ekranda bir öğe baştan odaklı olmalı.
    expect(FocusManager.instance.primaryFocus?.context, isNotNull);

    await tester.tap(find.text('Liste ekle').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaynak ekle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xtream Codes'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextField, 'Sunucu adresi'));
    await tester.pumpAndSettle();
    expect(_focusedLabel(tester), 'Sunucu adresi');

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(_focusedLabel(tester), 'Kullanıcı adı');

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(_focusedLabel(tester), 'Şifre');

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(_focusedLabel(tester), 'Kullanıcı adı');

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(_focusedLabel(tester), 'Sunucu adresi');
  });
}
