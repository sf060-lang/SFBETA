# SFBETA

Kendi IPTV listeni oynatan uygulama. Tek kod tabanı (Flutter) ile Android, iOS ve Windows'ta çalışır.
Uygulamanın içinde hiçbir kanal ya da yayın yoktur; içerik, senin eklediğin listeden gelir.

## Özellikler

- **Ana ekran:** IPTV ve Listelerim bölümleri.
- **Kaynak ekleme:** M3U/M3U8 bağlantısı, cihazdaki M3U dosyası ya da Xtream Codes (sunucu, kullanıcı adı, şifre).
- **İçerik:** Canlı TV, Filmler, Diziler (sezon ve bölümler) gruplara ayrılmış olarak.
- **Oynatıcı:** media_kit (libmpv) ile HLS (m3u8), MPEG-TS, MP4, MKV; canlı kanallarda önceki/sonraki kanal.
- **Arama:** Türkçe karakterlere duyarsız kanal, film ve dizi araması.
- **Favoriler:** Yıldızla ekle, Favoriler sekmesinde gör.
- **Yayın rehberi (EPG):** XMLTV bağlantısı (.xml ya da .xml.gz), listedeki `url-tvg` ya da Xtream sunucusunun rehberi.
- **Ayarlar:** Listeler, canlı yayın biçimi (TS / HLS), oynatıcı kimliği (User-Agent), bağlantı süresi, rehber.
- **Gizlilik:** Şifre dahil tüm bilgiler yalnızca cihazda, şifreli depoda saklanır.

## Hazır kurulum dosyaları (GitHub Actions)

`.github/workflows/build.yml` proje GitHub'a gönderildiğinde dosyaları GitHub'ın kendi bilgisayarlarında derler
ve "SFBETA son sürüm" adlı Release sayfasına koyar:

- **SFBETA-android.apk:** Tüm Android telefon, tablet ve TV kutularında çalışır.
- **SFBETA-android-arm64.apk:** Yeni telefonlar için daha küçük sürüm.
- **SFBETA-windows.zip:** Aç, klasördeki `sfbeta.exe`'yi çalıştır. Kurulum gerekmez.
- **SFBETA-ios-imzasiz.ipa:** Apple imzası olmadığı için iPhone'a doğrudan kurulmaz. Sideloadly ya da AltStore gibi
  bir araçla kendi Apple hesabınla imzalayıp kurabilirsin (ücretsiz hesapta 7 günde bir yenilenir).

APK her derlemede GitHub'ın geçici anahtarıyla imzalanır. Yeni bir sürümü kurmadan önce eskisini kaldırman gerekebilir.

## Kendin derlemek istersen

### Gerekenler

- Flutter 3.27 veya üstü (3.50.3 ile test edildi): https://docs.flutter.dev/get-started/install
- Android için Android Studio (Android SDK).
- iOS için Mac ve Xcode.
- Windows için Windows 10/11 ve Visual Studio 2022 ("Desktop development with C++" bileşeni).

## İlk kurulum (her bilgisayarda bir kez)

Android, iOS ve Windows klasörleri hazır ve SFBETA için ayarlı geliyor. Proje klasöründe:

```
flutter pub get
flutter test
```

Testler M3U, XMLTV ve Xtream okumayı ve ana ekranı dener (17 test).

## Android

```
flutter build apk --release
```

APK dosyası: `build/app/outputs/flutter-apk/app-release.apk`. Telefona kopyalayıp kurabilirsin
(Ayarlar'da "bilinmeyen kaynaklardan yükleme" izni gerekir). Android TV kutuları için de aynı APK kullanılır.

## iOS (Mac gerekir)

```
cd ios && pod install && cd ..
flutter build ios --release
```

Ardından `ios/Runner.xcworkspace` dosyasını Xcode'da aç, Signing & Capabilities bölümünde Apple hesabını seç
ve iPhone'una çalıştır. Ücretsiz Apple hesabıyla kurulan uygulama 7 günde bir yeniden kurulmalıdır.

## Windows (Windows bilgisayar gerekir)

```
flutter build windows --release
```

Çalışan uygulama: `build\windows\x64\runner\Release\sfbeta.exe`. Bu klasörün tamamını başka bir bilgisayara
kopyalayarak da çalıştırabilirsin.

## Kullanım

1. Ana ekranda **IPTV**'ye dokun.
2. **M3U** ya da **Xtream Codes** seç, bilgilerini gir, **Kaydet ve aç**'a dokun.
3. Canlı TV, Filmler ve Diziler sekmelerinden grubu, sonra kanalı seç.
4. Arama için üstteki büyütece, favori için yıldıza dokun.

## Canlı kanal açılmıyorsa

1. Ayarlar > Canlı yayın biçimi'nden diğer biçimi seç (TS ya da HLS).
2. Ayarlar > Oynatıcı kimliği'ni değiştir. Sağlayıcın özel bir değer verdiyse Özel'i seçip onu yaz.
3. Oynatıcıdaki hata ekranında "Ayrıntı" kısmında sunucunun cevabı yazar; sorun çözülmezse bu metni paylaş.

## Proje yapısı

```
lib/
  main.dart                  Uygulama girişi
  models/models.dart         Kaynak, kanal, bölüm, EPG modelleri
  services/m3u_parser.dart   M3U ayrıştırıcı
  services/xtream_client.dart Xtream Codes API
  services/xmltv_parser.dart XMLTV rehber ayrıştırıcı
  services/storage.dart      Cihazda saklama
  state/iptv_controller.dart Uygulama durumu
  screens/                   Ekranlar (ana ekran, listeler, IPTV, arama, dizi, oynatıcı, ayarlar)
  widgets/item_tile.dart     Kanal satırı
test/                        Ayrıştırıcı testleri ve örnek M3U/EPG dosyaları
tool/configure_platforms.dart Platform ayarları (flutter create ile klasörleri yeniden üretirsen çalıştır)
```
