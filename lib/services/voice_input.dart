import 'dart:io';

import 'package:flutter/services.dart';

/// Android'in kendi konuşma penceresi. Uygulama mikrofona doğrudan erişmez;
/// yalnızca tanınan yazıyı alır.
class VoiceInput {
  /// Testlerde değiştirilebilir.
  static VoiceInput instance = VoiceInput();

  static const _channel = MethodChannel('sfbeta/voice');

  /// Cihazda konuşma tanıma var mı? (Fire TV'de genellikle yoktur.)
  Future<bool> available() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('available') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Konuşmayı dinler; en olası metinden başlayarak seçenekleri döner.
  /// Vazgeçilirse liste boştur.
  Future<List<String>> listen() async =>
      await _channel.invokeListMethod<String>('listen') ?? const [];
}
