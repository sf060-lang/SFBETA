import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/main.dart';
import 'package:sfbeta/state/iptv_controller.dart';

import 'memory_storage.dart';

String? _label() => FocusManager.instance.primaryFocus?.debugLabel;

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
    await tester.tap(find.text('Başka liste ya da sunucu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xtream Codes'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextField, 'Sunucu adresi'));
    await tester.pumpAndSettle();
    expect(_label(), 'yazi:Sunucu adresi');
    expect(tester.testTextInput.isVisible, isTrue);

    // Aşağı ok: sonraki alana geçer, klavye açılmaz.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(_label(), 'alan:Kullanıcı adı');
    expect(tester.testTextInput.isVisible, isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(_label(), 'alan:Şifre');

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(_label(), 'alan:Kullanıcı adı');

    // OK tuşu: yazmaya başlar, klavye açılır.
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(_label(), 'yazi:Kullanıcı adı');
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.enterText(
        find.widgetWithText(TextField, 'Kullanıcı adı'), 'serkan');

    // Yazarken aşağı ok da sonraki alana geçer.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(_label(), 'alan:Şifre');

    // Kaydet düğmesine kadar inilebilir.
    for (var i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }
    final f = FocusManager.instance.primaryFocus!;
    expect(f.context!.findAncestorWidgetOfExactType<FilledButton>(), isNotNull);
  });
}
