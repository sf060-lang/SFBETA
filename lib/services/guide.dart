import 'package:flutter/material.dart';

/// Kullanım kılavuzunun bir konusu. Her adım ayrı bir satırda gösterilir.
class GuideTopic {
  final String title;
  final String summary;
  final IconData icon;
  final List<String> steps;

  /// Destek isterken iletilecek cihaz ve sürüm bilgileri de gösterilsin mi?
  final bool showDeviceInfo;

  const GuideTopic(this.title, this.summary, this.icon, this.steps,
      {this.showDeviceInfo = false});
}

class GuideSection {
  final String title;
  final List<GuideTopic> topics;
  const GuideSection(this.title, this.topics);
}

/// Ekran ve düğme adları uygulamadakiyle aynı olmalı; bir ad değişirse burayı
/// da değiştir.
const guideSections = [
  GuideSection('Nasıl kullanılır?', [
    GuideTopic('Giriş yapma', 'SFBETA aboneliği ya da başka bir liste',
        Icons.login_rounded, [
      'Ana ekranda "Liste ekle"ye bas.',
      'SFBETA abonesiysen "SFBETA Aboneliği"ni seç. Sana verilen kullanıcı adını ve parolayı yaz, "Giriş yap"a bas.',
      'Başka bir sağlayıcın varsa "Başka liste ya da sunucu"yu seç. M3U bağlantısını ya da Xtream bilgilerini gir, "Kaydet ve aç"a bas.',
      'Büyük ve küçük harfe dikkat et. Göz simgesine basarsan yazdığın parolayı görürsün.',
      'İkinci bir liste için: Ayarlar > Yeni liste ekle. Listeler arasında geçmek için: Ayarlar > Kaynaklar.',
      'Listeler arasında hızlı geçmek için ana ekranda büyütecin yanındaki kullanıcı simgesine bas ve listeni seç.',
    ]),
    GuideTopic('Kanal, film ve dizi izleme', 'Listeden seçme ve tam ekran',
        Icons.live_tv_rounded, [
      'Ana ekranda Canlı TV, Filmler ya da Diziler kutusuna bas. Önce grubu, sonra kanalı seç.',
      'Geniş ekranda kanal önce küçük pencerede açılır. Aynı kanala bir daha basınca tam ekran olur.',
      'Tam ekranda yukarı ve aşağı oklar kanal değiştirir. OK, kanal bilgisini gösterir.',
      'Film ve dizide OK duraklatır. Sol ve sağ oklar 10 saniye geri ya da ileri sarar; basılı tutarsan daha hızlı sarar.',
      'Geri tuşu listeye döner.',
    ]),
    GuideTopic('Film ve dizi ayarları', 'Sarma, çözünürlük, ses dili, altyazı',
        Icons.tune_rounded, [
      'Film oynarken aşağı oka bas, dişli simgesine gel ve OK\'e bas. Telefonda ekrana, sonra dişliye dokun.',
      'Oynatma hızını değiştirmek için hız simgesine bas ve 0.5x ile 2x arasında seç. Yeni bir film ya da bölüm normal hızda başlar.',
      '"Çözünürlük", yayının ya da listenin sunduğu diğer kaliteleri gösterir. Tek kalite varsa değiştirilemez.',
      '"Ses dili", yayının içindeki sesleri gösterir. Yayında olmayan bir dil sonradan indirilemez.',
      '"Altyazı ara ve indir" ile film adını ve dili seçip altyazı indirebilirsin. Yazı sesle uyuşmazsa aynı yerden yarım saniye öne al ya da geciktir.',
    ]),
    GuideTopic('Televizyonda yazı yazma', 'Kumandayla ekran klavyesi',
        Icons.keyboard_rounded, [
      'Yazı alanına gelip OK\'e bas. Açılan klavyede oklarla gez, OK ile harf seç, bitince Tamam\'a bas.',
      'Yukarı ok simgesi büyük harfe, #+= işaretlere geçer. Silme tuşunu basılı tutarsan arka arkaya siler.',
      'Klavye simgesi televizyonun kendi klavyesini açar. O açılmazsa OK\'e yeniden bas, uygulamanın klavyesi gelir.',
    ]),
    GuideTopic('Arama', 'Kanalı, filmi ya da diziyi adıyla bulma',
        Icons.search_rounded, [
      'Büyütece bas ve kanalın, filmin ya da dizinin adını yaz. Türkçe harf kullanmasan da bulunur.',
    ]),
    GuideTopic('Favoriler ve kendi listelerin', 'Sevdiğin kanalları toplama',
        Icons.star_rounded, [
      'Kanalın yanındaki yıldıza basınca kanal Favoriler\'e eklenir. Bir daha basınca çıkar.',
      'Film ve dizide kutucuğa uzun bas, "Favorilere ekle"yi seç.',
      'Kendi listeni yapmak için kanala uzun bas, "Listeye ekle"yi, sonra "Yeni liste oluştur"u seç. Favorilerin ve listelerin, Canlı TV\'yi açınca üstteki sekmelerde durur.',
    ]),
    GuideTopic('Yayın rehberi', 'Şimdi ne var, sonra ne var?',
        Icons.event_note_rounded, [
      'Canlı TV\'yi aç, üstteki EPG sekmesinde kanalların yayın akışını görürsün. Bir kanalın bütün akışı için kanala uzun bas, "Yayın akışı"nı seç.',
      'Rehber bilgisi sağlayıcıdan gelir. Bazı kanallarda bilgi olmayabilir.',
      'Rehber hiç görünmüyorsa Ayarlar\'da "Rehberi otomatik yükle"nin açık olduğuna bak.',
    ]),
    GuideTopic('Radyo', 'Türkiye ve dünya radyoları', Icons.radio_rounded, [
      'Ana ekranda Radyo kutusuna bas. Türkiye radyoları açılır; başka bir ülke için "Ülke seç"e bas ya da radyonun adını yaz.',
      'Çalan radyoyu durdurmak için aynı radyoya ya da alttaki durdurma düğmesine bas. Yıldıza basınca radyo Favoriler\'e eklenir.',
      'Kumandada satırdayken sağ oka basınca yıldıza geçersin; OK radyoyu favorilere ekler.',
      'Radyo, ana ekrana dönünce de çalar. Kanal, film ya da dizi açınca susar. Radyo için IPTV aboneliği gerekmez.',
    ]),
    GuideTopic('SEÇ İZLE', 'Ücretsiz filmler ve resmî platformlar',
        Icons.local_movies_rounded, [
      'Ayarlar\'da SEÇ İZLE kutucuğuna bas. Bu bölüm için IPTV aboneliği gerekmez.',
      '"Ücretsiz izle" altındaki filmler SFBETA\'da oynar. Bunlar çoğunlukla eski ve yabancı dilde filmlerdir.',
      'Yeni bir film için adını yaz ve bir platform seç. Platform kendi uygulamasında ya da tarayıcıda açılır; bazıları üyelik ister.',
    ]),
    GuideTopic('Uygulama dili', 'Altı dilden birini seçme',
        Icons.language_rounded, [
      'Ana ekranda dünya simgesine bas ya da Ayarlar\'ın en üstündeki "Dil / Language" kutucuğunu aç.',
      'Dili seçince ekranlar hemen değişir. Kanal ve film adları listeden geldiği gibi kalır.',
    ]),
    GuideTopic('Ücretsiz VPN', 'VPN uygulaması kurma ve açma',
        Icons.vpn_key_rounded, [
      'Ayarlar > Ücretsiz VPN\'i aç ve bir uygulama seç. Kurulu değilse mağaza ya da indirme sayfası açılır.',
      'VPN\'i kendi uygulamasında bağla, sonra SFBETA\'ya dön. Android\'de ekranın üstünde "VPN açık" yazar.',
      'IPTV izlemek için VPN gerekmez. VPN açıkken yayın donar ya da açılmazsa VPN\'i kapat.',
    ]),
    GuideTopic('Yetişkin içerik kilidi', 'Kanalları şifreyle gizleme',
        Icons.lock_rounded, [
      'Ayarlar > Şifre belirle\'ye bas ve en az 4 rakamlı bir şifre yaz. Yetişkin grupları gizlenir.',
      'Gizlenecek grupları kendin seçmek için: Ayarlar > Gizlenen grupları seç.',
      'Gizli kanalları görmek için IPTV ekranındaki kilit simgesine bas ve şifreni gir. Uygulama kapanınca yeniden kilitlenir.',
      'Şifreni unutma: Uygulamada unutulan şifreyi sıfırlama seçeneği yok.',
    ]),
    GuideTopic('Bitiş tarihi ve güncelleme', 'Abonelik süresi, yeni sürüm',
        Icons.event_available_rounded, [
      'IPTV bitiş tarihin ana ekranda görünür. 7 günden az kalınca uyarı çıkar.',
      'Kanal listesi günde bir kendiliğinden yenilenir. Beklemek istemezsen: Ayarlar > Şimdi güncelle.',
      'Uygulamanın yeni sürümü çıkınca ana ekranda "Güncelle" görünür. Listelerin ve ayarların korunur.',
      'Güncellemeden sonra "Neler değişti?" ekranı çıkar. Sonra yeniden okumak için: Ayarlar > Yenilikler.',
      'Listene yeni kanal, film ya da dizi eklenince ana ekranda adları görünür. Tamamı için: Ayarlar > Yeni eklenenler.',
      'Windows\'ta indirme sayfası açılır. SFBETA\'yı kapat, yeni dosyaları eskilerinin üzerine çıkar.',
    ]),
  ]),
  GuideSection('Sorun çözme', [
    GuideTopic('Giriş yapılamıyor',
        '"Kullanıcı adı veya şifre hatalı" ya da "Giriş yapılamadı"',
        Icons.no_accounts_rounded, [
      'Kullanıcı adını ve parolayı yeniden yaz. Başında ya da sonunda boşluk kalmasın, büyük ve küçük harfler aynı olsun.',
      'Doğru bölümü seçtiğinden emin ol: SFBETA abonesiysen "SFBETA Aboneliği".',
      'Cihazında internetin çalıştığına bak. Başka bir uygulamayla dene.',
      '"Sunucu ... hatası verdi" yazıyorsa 10-15 dakika bekleyip yeniden dene.',
      'Bilgilerin doğruysa ve hâlâ giremiyorsan destek iste.',
    ]),
    GuideTopic('Bir kanal açılmıyor', '"Bu kanal şu an açılamıyor" yazıyor',
        Icons.tv_off_rounded, [
      'Biraz bekle. SFBETA sırayla başka oynatıcıları kendisi dener; bu bir dakikayı geçebilir.',
      'Başka bir kanal aç. Diğerleri açılıyorsa sorun büyük olasılıkla o kanaldadır; daha sonra yeniden dene.',
      'Tam ekranda OK\'e basınca kanal yeniden denenir. Telefonda ve bilgisayarda "Tekrar dene"ye bas.',
      'Hata ekranında "HLS ile dene" ya da "TS ile dene" düğmesi varsa ona bas.',
      'Listeyi yenile: Ayarlar > Şimdi güncelle. Kanalın adresi değişmiş olabilir.',
      'Kanal ertesi gün de açılmıyorsa adını not al ve destek iste.',
    ]),
    GuideTopic('Hiçbir kanal açılmıyor', 'Liste geliyor ama yayın yok',
        Icons.wifi_off_rounded, [
      'Ana ekranda IPTV bitiş tarihine bak. Süre dolduysa yenilemek için destek iste.',
      'Aynı hesap başka bir cihazda açıksa orada kapat, bir dakika bekle ve yeniden dene. Hesabın aynı anda tek cihaza izin veriyor olabilir.',
      'VPN açıksa kapatıp yeniden dene. Bazı sunucular VPN bağlantılarını kabul etmez.',
      'Ayarlar > İnternet hız testi\'ni çalıştır.',
      'Ayarlar > Canlı yayın biçimi\'nde diğer seçeneği dene (TS ya da HLS).',
      'Ayarlar > Oynatma ayarlarını sıfırla\'ya bas. Listelerin ve favorilerin silinmez.',
      'Modemi ve cihazı kapatıp aç. Düzelmezse destek iste.',
    ]),
    GuideTopic('Görüntü donuyor ya da takılıyor', 'Yayın sık sık bekliyor',
        Icons.hourglass_bottom_rounded, [
      'Ayarlar > İnternet hız testi\'ni çalıştır. HD için en az 5, Full HD için 10, 4K için 25 Mbps iyi olur.',
      'Cihazı modeme yaklaştır ya da kabloyla bağla. Evdeki büyük indirmeleri durdur.',
      'Kanalın varsa daha düşük kalitelisini aç (ör. FHD yerine HD ya da SD).',
      'Ayarlar > Bağlantı bekleme süresi\'ni uzat.',
      'Hız iyi ama her akşam bütün kanallar donuyorsa sunucu yoğun olabilir. Saatini not al ve destek iste.',
    ]),
    GuideTopic('Ses yok ya da görüntü ağır', 'Ses gelmiyor, ağır çekim, siyah ekran',
        Icons.volume_off_rounded, [
      'Önce televizyonun ve cihazın sesine bak.',
      'Kanal sessiz açılırsa 15 saniye bekle. SFBETA sesi çalabilecek başka bir oynatıcı dener.',
      'Kanal ağır çekimde oynuyorsa yaklaşık 15 saniye bekle. SFBETA başka bir oynatıcıya kendiliğinden geçer.',
      'Tam ekranda Menü ya da kırmızı tuşa bas; bilgisayarda F1. Kanal sıradaki oynatıcıyla açılır ve seçim hatırlanır.',
      'Küçük pencerede yayının altındaki "Ses ya da görüntü sorunu mu var?" düğmesine bas. Telefonda Ayarlar > Oynatıcı motoru\'ndan başka bir oynatıcı seç.',
      'Düzelmezse aynı tuşla sıradaki oynatıcıya geç.',
      'Yalnızca bir kanalda oluyorsa sorun yayının kendisinde olabilir.',
    ]),
    GuideTopic('Film ya da dizi açılmıyor', 'Canlı kanallar açılıyor',
        Icons.movie_filter_rounded, [
      'Biraz bekle ve "Tekrar dene"ye bas.',
      'Aynı hesap başka bir cihazda açıksa orada kapat.',
      'Başka bir film dene. Diğerleri açılıyorsa o dosya sunucuda bozuk ya da silinmiş olabilir.',
      '"Bölümler alınamadı" yazıyorsa biraz sonra diziyi yeniden aç.',
      'Sorun sürerse filmin ya da dizinin adını, sezonunu ve bölümünü yazıp destek iste.',
    ]),
    GuideTopic('Kanallar eksik ya da liste boş', 'Kanal kayboldu, liste açılmıyor',
        Icons.playlist_remove_rounded, [
      'Ayarlar > Şimdi güncelle\'ye bas ve bitmesini bekle.',
      'Ayarlar > Kaynaklar\'da doğru listenin seçili olduğuna bak.',
      'Kanal gizli olabilir: IPTV ekranındaki kilit simgesine basıp şifreni gir.',
      '"Liste güncellenemedi, kayıtlı liste gösteriliyor" yazıyorsa internetini denetle ve biraz sonra yeniden dene.',
      'Kanal hâlâ yoksa sağlayıcı kaldırmış ya da adını değiştirmiş olabilir. Destek isteyip sorabilirsin.',
    ]),
    GuideTopic('Uygulama güncellenmiyor', 'İndirme ya da kurulum hatası',
        Icons.system_update_rounded, [
      'Cihazda boş yer olduğuna bak. En az 500 MB boş yer bırak.',
      'Android izin isterse SFBETA için "Bilinmeyen uygulamaları yükle" iznini aç, Geri\'ye bas ve "Yeniden dene"yi seç.',
      'Yine olmazsa Downloader uygulamasına 6650132 yaz ve son sürümü eskisinin üzerine kur.',
      '"Uygulama yüklenmedi" çıkarsa SFBETA\'yı kaldırıp yeniden kurman gerekebilir. Kaldırınca listelerin ve favorilerin silinir; önce giriş bilgilerini not al.',
    ]),
  ]),
  GuideSection('Destek', [
    GuideTopic(
        'Destek saatleri',
        'Hafta içi 10:00 - 22:00, hafta sonu 13:00 - 22:00 (Türkiye saati)',
        Icons.schedule_rounded, [
      'Hafta içi: 10:00 - 22:00 arasında bize ulaşabilirsin.',
      'Hafta sonu: 13:00 - 22:00 arasında bize ulaşabilirsin.',
      'Dikkat: Bu saatlerin dışında desteğe ulaşılamaz. Saatler Türkiye saatidir; başka bir ülkedeysen saat farkını hesaba kat.',
    ]),
    GuideTopic('Ne zaman destek istemeliyim?',
        'Senin düzeltemeyeceğin, sunucuyla ilgili durumlar',
        Icons.support_agent_rounded, [
      'Aboneliğinin süresi dolduysa ya da ana ekrandaki bitiş tarihi yanlışsa.',
      'Kullanıcı adın ve parolan doğru olduğu hâlde giriş yapamıyorsan.',
      'İnternetin çalışıyor ama hiçbir kanal 30 dakikadan uzun süre açılmıyorsa.',
      'Aynı kanal, film ya da dizi ertesi gün de açılmıyorsa.',
      'İnternet hızın iyi olduğu hâlde yayınlar her gün aynı saatlerde donuyorsa.',
      'Parolanı unuttuysan, değiştirmek istiyorsan ya da hesabını başkasının kullandığını düşünüyorsan.',
      'Destek için aboneliğini aldığın kişiye ya da firmaya ulaş. Kendi listeni eklediysen o listenin sağlayıcısına yaz.',
    ]),
    GuideTopic('Destek isterken ne yazmalıyım?',
        'Sorunun hızlı çözülmesi için gereken bilgiler',
        Icons.fact_check_rounded, [
      'Kullanıcı adını yaz. Parolanı kimseye gönderme.',
      'Kanalın, filmin ya da dizinin tam adını yaz.',
      'Sorunun başladığı günü ve saati, bir kanalda mı yoksa hepsinde mi olduğunu yaz.',
      'Hata ekranının fotoğrafını çek. Tam ekranda görünen "Ayrıntı" bölümü nedeni gösterir.',
      'Denediklerini ve internet hız testinin sonucunu ekle.',
      'Aşağıdaki cihaz bilgilerinin de fotoğrafını çekip gönder.',
    ], showDeviceInfo: true),
    GuideTopic('Hata kodları ne anlama gelir?',
        'Giriş, liste ve yayın hatalarında çıkan sayılar',
        Icons.help_center_rounded, [
      '401 ya da 403: Sunucu izin vermedi. Süren dolmuş, hesabın başka cihazda açık ya da bilgilerin yanlış olabilir. Bunları denetle, sonra destek iste.',
      '404: Yayın sunucuda bulunamadı. Listeyi güncelle. Sürerse kanalın adını destekle paylaş.',
      '500, 502, 503 ya da 504: Sunucuda geçici sorun var. 30 dakika bekle. Sürerse destek iste.',
      'Zaman aşımı ya da "saniyede başlamadı": Sunucu zamanında yanıt vermedi. İnternet hızını ölç, başka bir kanal dene.',
      '"... oynatıcı denendi": Hiçbir oynatıcı yayını açamadı. Yayın büyük olasılıkla kapalıdır.',
    ]),
  ]),
];
