import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Yayın oynarken ekranın kararmasını ve ekran koruyucunun açılmasını önler.
class ScreenAwake {
  /// Yayın durunca ekran bu süre daha açık tutulur; kısa kesintilerde ekran
  /// koruyucu araya girmesin.
  static const releaseDelay = Duration(seconds: 30);

  /// Testlerde cihaza gitmeden izlemek için değiştirilir.
  @visibleForTesting
  static Future<void> Function(bool on) apply =
      (on) => WakelockPlus.toggle(enable: on);

  static bool _on = false;
  static Timer? _release;

  static void want(bool on) {
    if (on) {
      _release?.cancel();
      _release = null;
      if (!_on) _set(true);
    } else if (_on) {
      _release ??= Timer(releaseDelay, () {
        _release = null;
        _set(false);
      });
    }
  }

  static Future<void> _set(bool on) async {
    _on = on;
    try {
      await apply(on);
    } catch (_) {
      // Açılamadıysa bir sonraki bildirimde yeniden denensin.
      if (on) _on = false;
    }
  }
}
