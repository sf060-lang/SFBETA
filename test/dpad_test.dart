import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/main.dart';
import 'package:sfbeta/state/iptv_controller.dart';
import 'package:sfbeta/widgets/pin_dialog.dart';
import 'package:sfbeta/widgets/screen_keyboard.dart';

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

    Future<void> press(LogicalKeyboardKey k, [int times = 1]) async {
      for (var i = 0; i < times; i++) {
        await tester.sendKeyEvent(k);
        await tester.pump();
      }
    }

    String user() => tester
        .widget<TextField>(find.widgetWithText(TextField, 'Kullanıcı adı'))
        .controller!
        .text;

    // OK tuşu: uygulamanın klavyesi açılır, cihazınki açılmaz.
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(find.byType(ScreenKeyboard), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
    await press(LogicalKeyboardKey.select); // q
    await press(LogicalKeyboardKey.arrowRight);
    await press(LogicalKeyboardKey.select); // w
    await press(LogicalKeyboardKey.arrowDown);
    await press(LogicalKeyboardKey.select); // s
    expect(user(), 'qws');
    await press(LogicalKeyboardKey.backspace);
    expect(user(), 'qw');

    // Klavye simgesi cihazın klavyesini açar.
    await tester.tap(find.byIcon(Icons.keyboard_rounded));
    await tester.pumpAndSettle();
    expect(_label(), 'yazi:Kullanıcı adı');
    expect(tester.testTextInput.isVisible, isTrue);
    // OK, uygulamanın klavyesine döndürür; Tamam sonraki alana geçirir.
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(find.byType(ScreenKeyboard), findsOneWidget);
    await tester.tap(find.descendant(
        of: find.byType(ScreenKeyboard), matching: find.text('Tamam')));
    await tester.pumpAndSettle();
    expect(find.byType(ScreenKeyboard), findsNothing);
    expect(user(), 'qw');
    expect(_label(), 'alan:Şifre');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();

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

  for (final size in const [Size(960, 540), Size(360, 640)]) {
    testWidgets('şifre kumandayla yazılır (${size.width.toInt()})',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      String? pin;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              autofocus: true,
              onPressed: () async =>
                  pin = await askPin(context, title: 'Şifre gir'),
              child: const Text('Aç'),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      // Rakam klavyesi kendiliğinden açılır.
      expect(find.byType(ScreenKeyboard), findsOneWidget);
      expect(tester.takeException(), isNull);
      Future<void> press(LogicalKeyboardKey k) async {
        await tester.sendKeyEvent(k);
        await tester.pump();
      }

      await press(LogicalKeyboardKey.select); // 1
      await press(LogicalKeyboardKey.arrowRight);
      await press(LogicalKeyboardKey.select); // 2
      await press(LogicalKeyboardKey.arrowDown);
      await press(LogicalKeyboardKey.select); // 5
      // Kumandanın rakam tuşu.
      await tester.sendKeyEvent(LogicalKeyboardKey.digit7, character: '7');
      await tester.pump();
      await press(LogicalKeyboardKey.arrowUp);
      await press(LogicalKeyboardKey.arrowUp); // 0
      await press(LogicalKeyboardKey.arrowRight); // Tamam
      await press(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();
      expect(find.byType(ScreenKeyboard), findsNothing);
      expect(pin, '1257');
    });
  }
}
