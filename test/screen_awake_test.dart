import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/services/screen_awake.dart';

void main() {
  testWidgets('ekran, yayın durduktan bir süre sonra serbest bırakılır',
      (tester) async {
    final calls = <bool>[];
    final old = ScreenAwake.apply;
    ScreenAwake.apply = (on) async => calls.add(on);
    addTearDown(() => ScreenAwake.apply = old);

    ScreenAwake.want(true);
    ScreenAwake.want(true);
    expect(calls, [true]);

    // Kısa kesintide ekran açık kalır.
    ScreenAwake.want(false);
    await tester.pump(const Duration(seconds: 10));
    ScreenAwake.want(true);
    await tester.pump(const Duration(minutes: 5));
    expect(calls, [true]);

    ScreenAwake.want(false);
    await tester.pump(ScreenAwake.releaseDelay);
    expect(calls, [true, false]);
  });
}
