import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/theme.dart';
import 'package:sfbeta/widgets/focus_card.dart';

BoxDecoration _decoOf(WidgetTester t, String label) {
  final c = t.widget<AnimatedContainer>(find
      .ancestor(of: find.text(label), matching: find.byType(AnimatedContainer))
      .first);
  return c.decoration! as BoxDecoration;
}

void main() {
  testWidgets('kumandayla seçilen satır ve sütun belirgin olur', (t) async {
    await t.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: Scaffold(
        body: Row(children: [
          Expanded(
            child: FocusColumn(
              title: 'Gruplar',
              icon: Icons.folder,
              child: ListView(children: [
                FocusCard(
                    autofocus: true,
                    onTap: () {},
                    builder: (_, __) => const Text('A')),
                FocusCard(onTap: () {}, builder: (_, __) => const Text('B')),
              ]),
            ),
          ),
          Expanded(
            child: FocusColumn(
              title: 'Kanallar',
              icon: Icons.tv,
              child: ListView(children: [
                FocusCard(onTap: () {}, builder: (_, __) => const Text('C')),
              ]),
            ),
          ),
        ]),
      ),
    ));
    await t.pumpAndSettle();

    // A odakta: beyaz kalın çerçeve ve renkli zemin.
    final a = _decoOf(t, 'A');
    expect((a.border! as Border).top.color, Colors.white);
    expect((a.border! as Border).top.width, 3);
    expect(a.gradient, isNotNull);
    expect(_decoOf(t, 'B').gradient, isNull);

    // Etkin sütunun başlığı renkli.
    final groups = _decoOf(t, 'Gruplar');
    expect(groups.gradient, isNotNull);
    expect(_decoOf(t, 'Kanallar').gradient, isNull);

    // Sağa geçince diğer sütun parlar.
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    expect(_decoOf(t, 'Kanallar').gradient, isNotNull);
    expect(_decoOf(t, 'Gruplar').gradient, isNull);
    expect((_decoOf(t, 'C').border! as Border).top.color, Colors.white);
    expect(_decoOf(t, 'A').gradient, isNull);
  });

  testWidgets('aşağı ok yıldıza değil karta gider', (t) async {
    final opened = <int>[], starred = <int>[];
    await t.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: Scaffold(
        body: Column(children: [
          for (var i = 0; i < 3; i++)
            FocusCard(
              autofocus: i == 0,
              onTap: () => opened.add(i),
              builder: (_, __) => Row(children: [
                Expanded(child: Text('K$i')),
                IconButton(
                    onPressed: () => starred.add(i),
                    icon: const Icon(Icons.star)),
              ]),
            ),
        ]),
      ),
    ));
    await t.pumpAndSettle();
    Future<void> press(LogicalKeyboardKey k) async {
      await t.sendKeyEvent(k);
      await t.pumpAndSettle();
    }

    await press(LogicalKeyboardKey.arrowRight);
    expect(_decoOf(t, 'K0').gradient, isNull);
    await press(LogicalKeyboardKey.enter);
    expect(starred, [0]);
    await press(LogicalKeyboardKey.arrowDown);
    expect(_decoOf(t, 'K1').gradient, isNotNull);
    await press(LogicalKeyboardKey.enter);
    expect(opened, [1]);
    await press(LogicalKeyboardKey.arrowRight);
    await press(LogicalKeyboardKey.arrowLeft);
    await press(LogicalKeyboardKey.enter);
    expect(opened, [1, 1]);
    expect(starred, [0]);
  });
}
