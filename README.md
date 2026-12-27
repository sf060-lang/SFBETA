# SFBETA

Kendi IPTV listeni oynatan uygulama. Tek kod tabanı (Flutter) ile Android, iOS ve Windows'ta çalışır.
Uygulamanın içinde hiçbir kanal ya da yayın yoktur; içerik, senin eklediğin listeden gelir.

## Özellikler

- **Renkli ana ekran:** Ekranı kaplayan Canlı TV, Filmler, Diziler ve Radyo kutuları; arama, kullanıcı değiştirme, dil ve ayarlar üstteki simgelerde.
- **SFBETA Aboneliği:** Aboneler yalnızca liste adı, kullanıcı adı ve parola yazarak giriş yapar; sunucu adresi uygulamadan gelir.
- **Başka liste ya da sunucu:** M3U/M3U8 bağlantısı, cihazdaki M3U dosyası ya da Xtream Codes (sunucu, kullanıcı adı, şifre).
- **İçerik:** Canlı TV, Filmler, Diziler (sezon ve bölümler) gruplara ayrılmış olarak.
- **Sağlayıcının sırası:** Kanallar ve gruplar, yayın sağlayıcının verdiği sırayla gösterilir.
- **Favoriler:** Kanalın yanındaki yıldızla ekle, Favoriler sekmesinde gör.
- **Kendi listelerin:** Kanala uzun bas, "Listeye ekle"yi seç. Listeleri yeniden adlandırabilir, sıralayabilir, silebilirsin.
- **Yetişkin kilidi:** Ayarlar'dan şifre belirle. Adında XXX, +18, Adult gibi ifadeler olan gruplar kendiliğinden gizlenir;
  istediğin grubu elle de gizleyebilirsin. Kilit simgesine dokunup şifreyi girince görünür olurlar.
- **Otomatik güncelleme:** Kanal listesi cihazda saklanır; uygulama açılırken 24 saatten eskiyse yeni kanallar indirilir.
- **Yayın rehberi (EPG):** Kanal satırında şimdi ve sonra ne olduğu, EPG sekmesinde tüm kanalların akışı.
  XMLTV bağlantısı (.xml ya da .xml.gz), listedeki `url-tvg` ya da Xtream sunucusunun rehberi kullanılır.
- **Oynatıcı:** Android'de beş oynatıcı vardır: ExoPlayer, MPV, VLC, MPV (yazılım) ve Android'in kendi oynatıcısı; Windows ve iOS'ta MPV ile MPV (yazılım). Yayın açılmazsa sıradaki oynatıcı kendiliğinden denenir, işe yarayan oynatıcı o kanal için hatırlanır. HLS (m3u8), MPEG-TS, MP4, MKV; canlı kanallarda önceki/sonraki kanal. Ayarlar'dan motor seçilebilir.
- **Hava durumu:** İlk açılışta konum sorulur (cihaz konumu ya da şehir seçimi); ana sayfada anlık hava durumu
  gösterilir. Konum yalnızca cihazda saklanır, veriler anahtarsız Open-Meteo servisinden gelir.
- **Saat ve IPTV bitiş tarihi:** Ana sayfanın sağ üst köşesinde (telefonda başlığın altında) gösterilir. Süresi 7 günden az kalan
  her kaynak için uyarı çıkar. Tarih, Xtream hesabından ya da `get.php` biçimindeki M3U bağlantısının sunucusundan okunur.
- **Yenilikler:** Uygulama güncellenince ilk açılışta değişenler gösterilir; hepsi Ayarlar > Yenilikler'dedir. Her yeni sürümde `yenilikler.json` dosyasının başına o sürümün maddeleri yazılmalıdır (test bunu denetler).
- **Yeni eklenenler:** Liste yenilenince eklenen kanal, film ve dizilerin adları ana sayfadaki bilgi kutusundan ve Ayarlar'dan açılır.
- **Ücretsiz VPN:** Ayarlar'da Proton VPN, Windscribe ve Cloudflare WARP'ı kurdurur ya da açar, Android'de VPN'in açık olup olmadığını gösterir. SFBETA'nın kendi VPN sunucusu yoktur.
- **Uygulama dili:** Türkçe, İngilizce ve Almanca. Ana sayfadaki dünya simgesinden ya da Ayarlar'dan değişir. Çeviriler `lib/l10n/translations.dart` dosyasındadır; kodda metinler Türkçe yazılır.
- **Radyo:** Türkiye'den ve dünyadan ücretsiz internet radyoları (radio-browser.info açık dizini); ülke seçme, arama, favoriler.
- **Duyuru çevirisi:** `duyurular.json` içindeki her duyurunun `ceviriler` alanına en, de, fr, ar ve ru metinleri yazılır.
- **SEÇ İZLE (Ayarlar'da):** IPTV listesinden bağımsız film arama. Eski filmler Internet Archive'dan (yalnızca açık lisanslı ya da telifsiz işaretli olanlar) uygulamada oynar; yeni film ve diziler için yalnızca yasal platformlar (JustWatch, YouTube, tabii, puhutv, Netflix vb.) açılır.
- **Film ve dizi denetimleri:** Süre çubuğu, 10 saniye geri/ileri (basılı tutunca hızlanır), duraklatma ve ayarlar. Ayarlarda çözünürlük (yayındaki seçenekler ya da aynı filmin listedeki başka kalitesi), ses dili ve altyazı seçilir. Seçilen ses dili sonraki bölümlerde de kullanılır.
- **Altyazı indirme (isteğe bağlı):** OpenSubtitles.com'dan dile göre altyazı arar. Çalışması için depoya `SFBETA_ALTYAZI` adlı gizli değer olarak bir OpenSubtitles API anahtarı eklenmelidir; yoksa seçenek uygulamada görünmez.
- **Ses ve açılış denetimi:** Canlı kanalda ses parçası bulunamazsa, çözülemezse ya da ses çok kanallıysa (5.1) kanal sesi stereoya indirebilen oynatıcıyla açılır. İlk kareden sonra ilerlemeyen yayın da sıradaki oynatıcıya geçer. Tam ekrandaki bilgi kutusunda oynatıcı ve ses biçimi yazar.
- **Ekran koruyucu:** Yayın oynarken hangi oynatıcı kullanılırsa kullanılsın ekran koruyucu açılmaz. Yayın duraklatılınca ya da kapanınca 30 saniye sonra cihazın kendi ayarı yeniden geçerli olur.
- **Ağır çekim denetimi:** Canlı yayın gerçek hızın gerisinde kalırsa kanal kendiliğinden daha hızlı oynatabilecek oynatıcıyla yeniden açılır; hiçbiri yetişemezse MPV'nin hafif çözmesi kullanılır. Bir oynatıcı, kanalı gerçek hızda oynattığı ölçülmeden o kanal için hatırlanmaz.
- **İnternet hız testi:** Ayarlar'da gecikme, indirme ve yükleme hızını ölçer; bağlantının IPTV için yeterli olup olmadığını söyler.
- **Filmler ve diziler kutucuk görünümünde:** Afişler yan yana dizilir; favorilerin köşesinde yıldız görünür. Favorilere eklemek için kutucuğa uzun bas.
- **Yetişkin grupları kutucuk görünümünde:** Kilit açıkken yetişkin bir grup seçilince kanallar sağda yan yana kutucuklar olarak gelir; diğer canlı kanal grupları sıralı listede kalır.
- **Kumandaya uygun:** Seçili satır, sütun ve ayar seçeneği renkli zemin ve beyaz çerçeveyle belirgin görünür.
- **Kullanım kılavuzu:** Ayarlar'ın en üstünde. Kullanımı, sık görülen sorunların çözümünü ve ne zaman destek istenmesi gerektiğini anlatır. Metinler `lib/services/guide.dart` dosyasındadır.
- **Duyurular:** Ana sayfada `duyurular.json` dosyasındaki duyurular görünür (aşağıda "Duyuru yayınlama").
- **Arama:** Türkçe karakterlere duyarsız kanal, film ve dizi araması.
- **Ayarlar:** Başlıklar altında toplanmış kutucuklar. Yetişkin kilidi, otomatik güncelleme, canlı yayın biçimi (TS / HLS), oynatıcı kimliği (User-Agent), bağlantı süresi, rehber.
- **Uygulama içi güncelleme:** Açılışta ve Ayarlar > Uygulama sürümü'nden yeni sürüm denetlenir. Android'de "Güncelle" ile APK indirilir ve kurulum ekranı açılır
  (ilk seferde "Bilinmeyen uygulamaları yükle" izni istenir). Windows ve iOS'ta indirme sayfası açılır.
- **Kumanda:** Yazı alanları seçilince klavye hemen açılmaz; OK'e basınca uygulamanın kendi ekran klavyesi açılır (cihazın klavyesi açılmayan televizyonlar için), yukarı/aşağı oklar alanlar arasında geçer.
- **Gizlilik:** Kaynak şifreleri ve kilit şifresi (yalnızca özeti) cihazın şifreli deposunda saklanır.

## Hazır kurulum dosyaları (GitHub Actions)

`.github/workflows/build.yml` proje GitHub'a gönderildiğinde dosyaları GitHub'ın kendi bilgisayarlarında derler
ve "SFBETA son sürüm" adlı Release sayfasına koyar:

- **SFBETA-android.apk:** Tüm Android telefon, tablet ve TV kutularında çalışır.
- **SFBETA-android-arm64.apk:** Yeni telefonlar için daha küçük sürüm.
- **SFBETA-windows.zip:** Aç, klasördeki `sfbeta.exe`'yi çalıştır. Kurulum gerekmez.
- **SFBETA-ios-imzasiz.ipa:** Apple imzası olmadığı için iPhone'a doğrudan kurulmaz. Sideloadly ya da AltStore gibi
  bir araçla kendi Apple hesabınla imzalayıp kurabilirsin (ücretsiz hesapta 7 günde bir yenilenir).

İki APK da her derlemede aynı anahtarla imzalanır, bu yüzden yeni sürüm eskisinin üstüne kurulur. Anahtar depoda yalnızca
şifreli durur (`android/imza/anahtar.enc`); parolası `SFBETA_IMZA` gizli değerindedir. Anahtar bulunamazsa ya da imza farklıysa
derleme durur, yeni anahtar üretilmez (`scripts/imza.sh`). Parolanın bir kopyasını güvenli bir yerde sakla; kaybolursa ve gizli değer
silinirse yeni sürümler eskisinin üstüne kurulamaz.

### Fire TV / Android TV (Downloader)

Downloader uygulamasına şu adresi ya da bu adres için oluşturduğun kısa kodu yaz:

```
https://github.com/sf060-lang/SFBETA/releases/download/son-surum/SFBETA-android.apk
```

Adres her sürümde aynı kalır, bu yüzden kısa kod da değişmez.

### Kumanda tuşları

- **Seçili öğe:** Kumandayla seçilen satır pembe-mor zemin ve beyaz çerçeveyle, bulunduğun sütun (Gruplar, Kanallar, Önizleme) renkli başlıkla görünür.
- **Canlı TV:** Kanal listesi solda kalır, seçtiğin kanal sağdaki küçük pencerede oynar. Aynı kanala tekrar basınca tam ekran olur, Geri ile listeye dönülür.
- **Yukarı / aşağı:** Öğeler ve yazı alanları arasında geçiş. Tam ekranda canlı kanalı değiştirir.
- **OK (yazı alanında):** Uygulamanın klavyesini açar; klavyedeki Tamam sonraki alana geçer.
- **OK:** Seçili öğeyi açar. Tam ekran canlı yayında kanal bilgisini gösterir, filmde duraklatır.
- **Sol / sağ:** Film ve dizilerde 10 saniye geri ya da ileri sarar.
- **Kanal +/-:** Kanal değiştirir.
- **Geri:** Tam ekrandan kanal listesine döner.


## Duyuru yayınlama

`duyurular.json` dosyasını GitHub'da kalem simgesiyle açıp düzenle ve kaydet. Yeni sürüm gerekmez; uygulamalar açılışta ve saatte bir
dosyayı okur. Dosya herkese açıktır, kişisel bilgi yazma.

```json
{
  "duyurular": [
    {
      "id": "2027-01-bakim",
      "baslik": "Bakım çalışması",
      "mesaj": "Bu gece 02.00-04.00 arasında kısa kesintiler olabilir.",
      "tur": "uyari",
      "baslangic": "2027-01-05",
      "bitis": "2027-01-06",
      "baglanti": ""
    }
  ]
}
```

- `id`: Her duyuruda farklı olmalı. Kullanıcı kapattığı duyuruyu bir daha görmez; aynı duyuruyu yeniden göstermek için `id`'yi değiştir.
- `tur`: `bilgi`, `yenilik` ya da `uyari`.
- `baslangic`, `bitis`, `baglanti` isteğe bağlıdır. Bitiş günü dahildir; bağlantı `https` ile başlamalıdır.
- Aynı anda en çok 3 duyuru görünür.

## Sunucu adresi

SFBETA Aboneliği'nin sunucu adresi koda yazılmaz. GitHub'da Settings > Secrets and variables > Actions bölümündeki
`SFBETA_SERVER` gizli değerinden alınır (ör. `https://sunucu.example:443`). Değer yoksa derleme durur, yayındaki sürüm değişmez.
Adresi değiştirince Actions sekmesinden derlemeyi yeniden çalıştır.

Kendi bilgisayarında `flutter build` ve `flutter test` komutlarına `--dart-define=SFBETA_SERVER=...` ekle; testler için
`http://sunucu.example:80` yeterlidir.

## Kendin derlemek istersen

### Gerekenler

- Flutter 3.41 veya üstü (3.50.3 ile test edildi): https://docs.flutter.dev/get-started/install
- Android için Android Studio (Android SDK).
- iOS için Mac ve Xcode.
- Windows için Windows 10/11 ve Visual Studio 2022 ("Desktop development with C++" bileşeni).

## İlk kurulum (her bilgisayarda bir kez)

Android, iOS ve Windows klasörleri hazır ve SFBETA için ayarlı geliyor. Proje klasöründe:

```
flutter pub get
flutter test --dart-define=SFBETA_SERVER=http://sunucu.example:80
```

Testler M3U, XMLTV ve Xtream okumayı, listeleri, kilidi, otomatik güncellemeyi ve ekranları dener (34 test).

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
2. **Xtream Codes** ya da **M3U** seç, bilgilerini gir, **Kaydet ve aç**'a dokun.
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
  widgets/                   Kanal satırı, rehber, liste ve şifre pencereleri
  theme.dart                 Renkler ve tema
test/                        Ayrıştırıcı testleri ve örnek M3U/EPG dosyaları
tool/icon.png               Uygulama simgesi
tool/configure_platforms.dart Platform ayarları (flutter create ile klasörleri yeniden üretirsen çalıştır)
```
