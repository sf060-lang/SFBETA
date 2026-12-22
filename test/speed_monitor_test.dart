import 'package:flutter_test/flutter_test.dart';
import 'package:sfbeta/services/speed_monitor.dart';

/// Saniyede bir örnek verir; çıkan sonuçları sırayla döner.
List<PlaybackSpeed> _run(SpeedMonitor m, int seconds, double rate,
    {bool Function(int s)? steady, double Function(int s, double pos)? jump}) {
  final out = <PlaybackSpeed>[];
  var pos = 0.0;
  for (var s = 0; s < seconds; s++) {
    if (s > 0) pos += rate;
    if (jump != null) pos = jump(s, pos);
    final r = m.add(
        Duration(milliseconds: (pos * 1000).round()), Duration(seconds: s),
        steady: steady?.call(s) ?? true);
    if (r != null) out.add(r);
  }
  return out;
}

void main() {
  test('gerçek hızdaki yayın normal sayılır', () {
    final r = _run(SpeedMonitor(), 30, 1);
    expect(r, isNotEmpty);
    expect(r, everyElement(PlaybackSpeed.normal));
  });

  test('ağır çekim yakalanır', () {
    expect(_run(SpeedMonitor(), 13, 0.6), [PlaybackSpeed.slow]);
  });

  test('tek yavaş ölçüm yetmez', () {
    expect(_run(SpeedMonitor(), 8, 0.6), isEmpty);
  });

  test('HLS canlı penceresinin geri kayması ağır çekim sayılmaz', () {
    final r = _run(SpeedMonitor(), 40, 1,
        jump: (s, pos) => s > 0 && s % 6 == 0 ? pos - 6 : pos);
    expect(r, isNotEmpty);
    expect(r, everyElement(PlaybackSpeed.normal));
  });

  test('ara belleğe alırken ve donmuşken karar verilmez', () {
    expect(_run(SpeedMonitor(), 40, 0.6, steady: (s) => s % 5 != 0), isEmpty);
    expect(_run(SpeedMonitor(), 40, 0), isEmpty);
  });
}
