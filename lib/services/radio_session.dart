import 'dart:io';

import 'package:flutter/services.dart';

/// Çalan yayının Android'e bildirilmesi: bildirim, arka planda kesilmeyen ses
/// ve direksiyon/kulaklık tuşları. Diğer cihazlarda bir şey yapmaz.
class RadioSession {
  static const _channel = MethodChannel('sfbeta/radio');

  /// play, pause, next, previous, stop, mute, unmute
  void Function(String command)? onCommand;

  RadioSession() {
    if (!Platform.isAndroid) return;
    _channel.setMethodCallHandler((call) async => onCommand?.call(call.method));
  }

  void show({required String title, required String text, required String state}) =>
      _send('show', {'title': title, 'text': text, 'state': state});

  void hide() => _send('hide');

  void _send(String method, [Map<String, String>? data]) {
    if (!Platform.isAndroid) return;
    // Bildirim gösterilemese de yayın çalmayı sürdürür.
    _channel.invokeMethod<void>(method, data).catchError((_) {});
  }
}
