import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Ücretsiz planı olan, bilinen bir VPN uygulaması.
class VpnApp {
  final String name;
  final String package;
  final String site;
  final String about;
  const VpnApp(this.name, this.package, this.site, this.about);
}

/// SFBETA kendi VPN sunucusunu çalıştırmaz; yalnızca bu uygulamaları kurdurur
/// ve açar.
const vpnApps = [
  VpnApp(
      'Proton VPN',
      'ch.protonvpn.android',
      'https://protonvpn.com/download',
      'Ücretsiz planda veri sınırı ve reklam yok. Ülkeyi kendisi seçer, tek cihazda çalışır. Bazı televizyonlarda ücretli plan isteyebilir.'),
  VpnApp('Windscribe', 'com.windscribe.vpn', 'https://windscribe.com/download',
      'Ücretsiz planda ülke seçebilirsin. Aylık veri sınırı var; uzun süre yayın izlemeye yetmeyebilir.'),
  VpnApp(
      '1.1.1.1 + WARP (Cloudflare)',
      'com.cloudflare.onedotonedotonedotone',
      'https://one.one.one.one',
      'Ücretsiz ve veri sınırı yok. Bağlantını şifreler ama ülke değiştirmez.'),
];

class Vpn {
  static const _channel = MethodChannel('sfbeta/apps');

  static bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// VPN şu an açık mı? Bilinemiyorsa null (Android dışı).
  static Future<bool?> active() async {
    if (!_android) return null;
    try {
      return await _channel.invokeMethod<bool>('vpnActive');
    } catch (_) {
      return null;
    }
  }

  static Future<bool> installed(VpnApp app) async {
    if (!_android) return false;
    try {
      return await _channel
              .invokeMethod<bool>('installed', {'package': app.package}) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// Kuruluysa uygulamayı, değilse mağaza ya da indirme sayfasını açar.
  static Future<bool> open(VpnApp app) async {
    if (_android) {
      try {
        if (await _channel
                .invokeMethod<bool>('open', {'package': app.package}) ??
            false) {
          return true;
        }
      } catch (_) {}
    }
    for (final link in [
      if (_android) 'market://details?id=${app.package}',
      app.site,
    ]) {
      try {
        if (await launchUrl(Uri.parse(link),
            mode: LaunchMode.externalApplication)) {
          return true;
        }
      } catch (_) {}
    }
    return false;
  }
}
