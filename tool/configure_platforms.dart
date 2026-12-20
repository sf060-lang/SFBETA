// `flutter create` sonrası platform ayarlarını SFBETA için düzenler:
// - Android: İnternet izni, http (şifresiz) yayınlara izin, uygulama adı.
// - iOS: http yayınlarına izin (App Transport Security), uygulama adı.
// Çalıştırma: dart run tool/configure_platforms.dart
import 'dart:io';

void main() {
  _android();
  _ios();
  _windows();
  stdout.writeln('Platform ayarları tamamlandı.');
}

void _android() {
  final f = File('android/app/src/main/AndroidManifest.xml');
  if (!f.existsSync()) {
    stdout.writeln('Android klasörü yok, atlandı.');
    return;
  }
  var s = f.readAsStringSync();
  if (!s.contains('android.permission.INTERNET')) {
    s = s.replaceFirstMapped(
        RegExp(r'<manifest[^>]*>'),
        (m) =>
            '${m[0]}\n    <uses-permission android:name="android.permission.INTERNET"/>');
  }
  if (!s.contains('usesCleartextTraffic')) {
    s = s.replaceFirst('<application',
        '<application\n        android:usesCleartextTraffic="true"');
  }
  s = s.replaceFirst(RegExp(r'android:label="[^"]*"'), 'android:label="SFBETA"');
  f.writeAsStringSync(s);
  stdout.writeln('Android manifest güncellendi.');
}

void _ios() {
  final f = File('ios/Runner/Info.plist');
  if (!f.existsSync()) {
    stdout.writeln('iOS klasörü yok, atlandı.');
    return;
  }
  var s = f.readAsStringSync();
  if (!s.contains('NSAppTransportSecurity')) {
    s = s.replaceFirst('<dict>', '''<dict>
	<key>NSAppTransportSecurity</key>
	<dict>
		<key>NSAllowsArbitraryLoads</key>
		<true/>
	</dict>''');
  }
  s = s.replaceAllMapped(
      RegExp(r'(<key>CFBundleDisplayName</key>\s*<string>)[^<]*(</string>)'),
      (m) => '${m[1]}SFBETA${m[2]}');
  f.writeAsStringSync(s);
  stdout.writeln('iOS Info.plist güncellendi.');
}

void _windows() {
  final f = File('windows/runner/main.cpp');
  if (!f.existsSync()) {
    stdout.writeln('Windows klasörü yok, atlandı.');
    return;
  }
  final s = f.readAsStringSync().replaceFirst(
      RegExp(r'window\.Create\(L"[^"]*"'), 'window.Create(L"SFBETA"');
  f.writeAsStringSync(s);
  stdout.writeln('Windows pencere başlığı güncellendi.');
}
