/// Arayüz çevirileri. Her satır: Türkçe|İngilizce|Almanca
///
/// {n} yalnızca sayıya, {} herhangi bir metne uyar; satır sonu \\n ile yazılır.
/// Almanca karşılık yoksa İngilizcesi, o da yoksa Türkçesi gösterilir. Yeni dil
/// için satır sonuna bir sütun, l10n.dart'taki listeye de dilin adı eklenir.
const translationTable = r'''
Süresiz|Unlimited|Unbegrenzt
süresi doldu|expired|abgelaufen
{n} gün kaldı|{n} days left|noch {n} Tage
{n} saat kaldı|{n} hours left|noch {n} Stunden
1 saatten az kaldı|less than 1 hour left|weniger als 1 Stunde
MPV (yazılım)|MPV (software)|MPV (Software)
Android oynatıcı|Android player|Android-Player
Liste bulunamadı.|List not found.|Liste nicht gefunden.
Yeniden adlandır|Rename|Umbenennen
Listeyi yeniden adlandır|Rename list|Liste umbenennen
Listeyi sil|Delete list|Liste löschen
"{}" silinsin mi?|Delete "{}"?|„{}“ löschen?
Kanallar silinmez, yalnızca liste kalkar.|Channels are not deleted, only the list is removed.|Sender bleiben erhalten, nur die Liste wird entfernt.
Vazgeç|Cancel|Abbrechen
Sil|Delete|Löschen
Liste boş.\nBir kanala uzun basıp "Listeye ekle"yi seçerek ekleyebilirsin.|The list is empty.\nLong-press a channel and choose "Add to list".|Die Liste ist leer.\nHalte einen Sender gedrückt und wähle „Zur Liste hinzufügen“.
Listeden çıkar|Remove from list|Aus Liste entfernen
Duraklatıldı|Paused|Pausiert
Oynatılıyor|Playing|Wiedergabe
{} ile açılıyor|Opening with {}|Wird mit {} geöffnet
Ses ya da görüntü sorunu varsa Menü ya da kırmızı tuş: {}|If there is an audio or picture problem, Menu or red button: {}|Bei Ton- oder Bildproblemen Menü oder rote Taste: {}
Şimdi: {}|Now: {}|Jetzt: {}
Sonra {}: {}|Next at {}: {}|Danach {}: {}
Kullanım kılavuzu|User guide|Bedienungsanleitung
Uygulama|App|App
Cihaz|Device|Gerät
Giriş türü|Login type|Anmeldeart
Liste eklenmemiş|No list added|Keine Liste hinzugefügt
Canlı kanal sayısı|Number of live channels|Anzahl Live-Sender
Oynatıcı|Player|Player
Otomatik|Automatic|Automatisch
Canlı yayın biçimi|Live stream format|Live-Stream-Format
Bekleme süresi|Timeout|Wartezeit
{n} saniye|{n} seconds|{n} Sekunden
Cihaz bilgileri|Device information|Geräteinformationen
İyi geceler|Good night|Gute Nacht
Günaydın|Good morning|Guten Morgen
İyi günler|Good afternoon|Guten Tag
İyi akşamlar|Good evening|Guten Abend
Canlı TV|Live TV|Live-TV
{n} kanal|{n} channels|{n} Sender
Şimdi ve sonra|Now and next|Jetzt und danach
Yayın akışı|Schedule|Programmübersicht
Filmler|Movies|Filme
{n} film|{n} movies|{n} Filme
Diziler|Series|Serien
{n} dizi|{n} series|{n} Serien
Favoriler|Favorites|Favoriten
{n} içerik|{n} items|{n} Inhalte
Listelerim|My lists|Meine Listen
{n} liste|{n} lists|{n} Listen
Kaynaklar|Sources|Quellen
{n} kaynak|{n} sources|{n} Quellen
Ayarlar|Settings|Einstellungen
Kilit, güncelleme, oynatma|Lock, updates, playback|Sperre, Updates, Wiedergabe
{}: IPTV süresi doldu|{}: IPTV subscription expired|{}: IPTV-Abo abgelaufen
{}: IPTV süresi bitiyor, {}|{}: IPTV subscription is ending, {}|{}: IPTV-Abo endet bald, {}
Bitiş: {}|Ends: {}|Ende: {}
{}, hoş geldin!|{}, welcome!|{}, willkommen!
Ara|Search|Suchen
Başlamak için kendi IPTV listeni ekle.|Add your own IPTV list to get started.|Füge deine IPTV-Liste hinzu, um zu starten.
Kanallar yükleniyor...|Loading channels...|Sender werden geladen...
{n} canlı kanal|{n} live channels|{n} Live-Sender
Liste güncelleniyor...|Updating list...|Liste wird aktualisiert...
Son güncelleme: {}|Last updated: {}|Zuletzt aktualisiert: {}
Liste ekle|Add list|Liste hinzufügen
Yeni sürüm hazır: {}|New version ready: {}|Neue Version verfügbar: {}
Yüklü sürüm: {}|Installed version: {}|Installierte Version: {}
Güncelle|Update|Aktualisieren
bugün {}|today {}|heute {}
IPTV bitiş: {}|IPTV ends: {}|IPTV-Ende: {}
Gizli kanalları kilitle|Lock hidden channels|Versteckte Sender sperren
Kilidi aç|Unlock|Entsperren
Canlı TV ({n})|Live TV ({n})|Live-TV ({n})
Filmler ({n})|Movies ({n})|Filme ({n})
Diziler ({n})|Series ({n})|Serien ({n})
Favoriler ({n})|Favorites ({n})|Favoriten ({n})
Listelerim ({n})|My lists ({n})|Meine Listen ({n})
Liste yükleniyor...|Loading list...|Liste wird geladen...
Liste açılamadı: {}|Could not open the list: {}|Liste konnte nicht geöffnet werden: {}
Tekrar dene|Try again|Erneut versuchen
Yetişkin grubu işaretini kaldır|Unmark as adult group|Markierung als Erwachsenengruppe entfernen
Yetişkin grubu olarak işaretle|Mark as adult group|Als Erwachsenengruppe markieren
Kilit açıkken bu grup gizlenir.|This group is hidden while the lock is on.|Diese Gruppe ist bei aktiver Sperre versteckt.
Gizlemek için Ayarlar'dan bir şifre belirle.|Set a PIN in Settings to hide it.|Lege in den Einstellungen eine PIN fest, um sie zu verstecken.
Bu listede içerik yok.|This list has no content.|Diese Liste ist leer.
Tümü|All|Alle
Gruplar|Groups|Gruppen
Burada içerik yok.|Nothing here.|Hier ist nichts.
Henüz favorin yok.\nKanalın yanındaki yıldıza dokunarak ekleyebilirsin.|No favorites yet.\nTap the star next to a channel to add it.|Noch keine Favoriten.\nTippe auf den Stern neben einem Sender.
Yeni liste oluştur|Create new list|Neue Liste erstellen
Kendi kanal listelerini oluştur.\nBir kanala uzun basıp "Listeye ekle"yi seçerek doldurabilirsin.|Create your own channel lists.\nLong-press a channel and choose "Add to list".|Erstelle eigene Senderlisten.\nHalte einen Sender gedrückt und wähle „Zur Liste hinzufügen“.
Yalnızca rehberi olan kanallar|Only channels with a guide|Nur Sender mit Programm
Yayın rehberi yükleniyor...|Loading TV guide...|Programm wird geladen...
Bu liste için rehber bulunamadı.\nAyarlar'dan bir XMLTV rehber bağlantısı ekleyebilir ya da kanala uzun basıp yayın akışına bakabilirsin.|No guide found for this list.\nYou can add an XMLTV guide link in Settings, or long-press a channel to see its schedule.|Kein Programm für diese Liste gefunden.\nDu kannst in den Einstellungen einen XMLTV-Link hinzufügen oder einen Sender gedrückt halten.
Rehber kapalı. Ayarlar'dan açabilirsin.|The guide is off. You can turn it on in Settings.|Das Programm ist aus. Du kannst es in den Einstellungen einschalten.
Bu grupta rehberi olan kanal yok.|No channel in this group has a guide.|Kein Sender in dieser Gruppe hat ein Programm.
Rehber bilgisi yok|No guide information|Keine Programminfo
ŞİMDİ|NOW|JETZT
Kanal, film ya da dizi ara|Search channels, movies or series|Sender, Filme oder Serien suchen
Aramak için yazmaya başla.|Start typing to search.|Tippe, um zu suchen.
Sonuç bulunamadı.|No results.|Keine Ergebnisse.
Bölümler alınamadı: {}|Could not load episodes: {}|Folgen konnten nicht geladen werden: {}
Bölüm bulunamadı.|No episodes found.|Keine Folgen gefunden.
{n}. Sezon|Season {n}|Staffel {n}
En son sürümü kullanıyorsun.|You have the latest version.|Du hast die neueste Version.
Yardım|Help|Hilfe
Nasıl kullanılır, sorunlar nasıl çözülür, ne zaman destek istenir?|How to use the app, fix problems and when to ask for support|Bedienung, Problemlösung und wann du Support brauchst
Uygulama sürümü|App version|App-Version
Yeni sürüm denetleniyor...|Checking for a new version...|Suche nach neuer Version...
Denetlenemedi: {}|Could not check: {}|Prüfung fehlgeschlagen: {}
Güncellemeleri buradan denetleyebilirsin.|You can check for updates here.|Hier kannst du nach Updates suchen.
Denetle|Check|Prüfen
Açılışta yeni sürümü denetle|Check for new versions at startup|Beim Start nach Updates suchen
IPTV kaynakları|IPTV sources|IPTV-Quellen
{n} kayıtlı liste|{n} saved lists|{n} gespeicherte Listen
Etkin: {}|Active: {}|Aktiv: {}
Yeni liste ekle|Add new list|Neue Liste hinzufügen
Kanal güncelleme|Channel updates|Sender-Aktualisierung
Kanalları 24 saatte bir güncelle|Update channels every 24 hours|Sender alle 24 Stunden aktualisieren
Uygulama açılırken liste 24 saatten eskiyse yeni kanallar indirilir.|If the list is older than 24 hours when the app opens, new channels are downloaded.|Ist die Liste beim Start älter als 24 Stunden, werden neue Sender geladen.
Son güncelleme|Last update|Letzte Aktualisierung
Henüz yok|Not yet|Noch keine
Şimdi güncelle|Update now|Jetzt aktualisieren
İnternet|Internet|Internet
İnternet hız testi|Internet speed test|Internet-Geschwindigkeitstest
Gecikme, indirme ve yükleme hızını ölç; IPTV için yeterli mi gör.|Measure latency, download and upload speed; see if it is enough for IPTV.|Miss Latenz, Download und Upload und sieh, ob es für IPTV reicht.
Yetişkin içerik kilidi|Adult content lock|Sperre für Erwachseneninhalte
Hava durumu|Weather|Wetter
Hava durumu konumu|Weather location|Wetter-Standort
Konum bulunuyor...|Finding location...|Standort wird gesucht...
Belirlenmedi|Not set|Nicht festgelegt
Konumu kaldır|Remove location|Standort entfernen
Ana sayfada hava durumu gösterilmez.|Weather is not shown on the home page.|Das Wetter wird nicht auf der Startseite angezeigt.
Oynatma|Playback|Wiedergabe
Oynatıcı motoru|Player engine|Player-Engine
İlk denenecek oynatıcıyı seç. Yayın açılmazsa sıradaki oynatıcı kendiliğinden denenir. Otomatik çoğu kanal için uygundur.|Choose the player to try first. If a stream does not open, the next player is tried automatically. Automatic suits most channels.|Wähle den Player, der zuerst versucht wird. Öffnet ein Stream nicht, wird automatisch der nächste versucht. Automatisch passt für die meisten Sender.
Canlı yayın biçimi (Xtream)|Live stream format (Xtream)|Live-Stream-Format (Xtream)
Kanallar açılmıyorsa diğer biçimi dene. TS çoğu sunucuda çalışır.|If channels do not open, try the other format. TS works on most servers.|Wenn Sender nicht öffnen, versuche das andere Format. TS funktioniert meistens.
Açılmazsa diğer biçimi otomatik dene|Try the other format automatically if it fails|Bei Fehler automatisch anderes Format versuchen
Oynatıcı kimliği (User-Agent)|Player identity (User-Agent)|Player-Kennung (User-Agent)
Özel|Custom|Eigene
Sağlayıcının verdiği değer|Value given by your provider|Wert von deinem Anbieter
Bağlantı bekleme süresi|Connection timeout|Verbindungs-Wartezeit
{n} sn|{n} s|{n} Sek.
Yayın rehberi|TV guide|Programmübersicht
Rehberi otomatik yükle|Load the guide automatically|Programm automatisch laden
Büyük rehberler yavaş cihazlarda gecikebilir|Large guides may be slow on weak devices|Große Programme können auf schwachen Geräten langsam sein
Diğer|Other|Weitere
Favorileri temizle|Clear favorites|Favoriten löschen
Favoriler silinsin mi?|Delete all favorites?|Alle Favoriten löschen?
Oynatma ayarlarını sıfırla|Reset playback settings|Wiedergabe-Einstellungen zurücksetzen
Kendi IPTV listeni oynatır. Uygulamada kanal ya da yayın yoktur.|Plays your own IPTV list. The app contains no channels or streams.|Spielt deine eigene IPTV-Liste. Die App enthält keine Sender oder Streams.
Hakkında|About|Über
Şifre belirle|Set a PIN|PIN festlegen
Yetişkin kanalları şifreyle gizlenir. Adında XXX, +18, Adult gibi ifadeler olan gruplar kendiliğinden bulunur.|Adult channels are hidden with a PIN. Groups with names like XXX, +18 or Adult are found automatically.|Erwachsenensender werden per PIN versteckt. Gruppen mit Namen wie XXX, +18 oder Adult werden automatisch erkannt.
Yeni şifre|New PIN|Neue PIN
En az 4 rakamlı bir şifre belirle.|Choose a PIN with at least 4 digits.|Wähle eine PIN mit mindestens 4 Ziffern.
Kilit açıldı: yetişkin kanallar artık gizli.|Lock is on: adult channels are now hidden.|Sperre aktiv: Erwachsenensender sind jetzt versteckt.
Kilit geçici olarak açık|Temporarily unlocked|Vorübergehend entsperrt
Kilit açık: {n} içerik gizli|Lock is on: {n} items hidden|Sperre aktiv: {n} Inhalte versteckt
Gizli kanallar görünüyor. Uygulama kapanınca yeniden kilitlenir.|Hidden channels are visible. They lock again when the app closes.|Versteckte Sender sind sichtbar. Beim Schließen der App werden sie wieder gesperrt.
Görmek için IPTV ekranındaki kilit simgesine dokun.|To see them, tap the lock icon on the IPTV screen.|Tippe zum Anzeigen auf das Schloss im IPTV-Bildschirm.
Kilitle|Lock|Sperren
Gizlenen grupları seç|Choose hidden groups|Versteckte Gruppen wählen
Hangi grupların gizleneceğini elle değiştir|Change by hand which groups are hidden|Selbst festlegen, welche Gruppen versteckt werden
Şifreyi değiştir|Change PIN|PIN ändern
Mevcut şifre|Current PIN|Aktuelle PIN
Şifre yanlış.|Wrong PIN.|Falsche PIN.
Şifre değiştirildi.|PIN changed.|PIN geändert.
Kilidi kaldır|Remove lock|Sperre entfernen
Tüm kanallar herkese görünür|All channels are visible to everyone|Alle Sender sind für jeden sichtbar
Kilit kaldırıldı.|Lock removed.|Sperre entfernt.
Gizlenen gruplar|Hidden groups|Versteckte Gruppen
İşaretli gruplar şifre girilmeden görünmez. Adı yetişkin içeriği andıran gruplar kendiliğinden işaretlenir.|Checked groups are not shown without the PIN. Groups whose names suggest adult content are checked automatically.|Markierte Gruppen sind ohne PIN nicht sichtbar. Gruppen, deren Namen auf Erwachseneninhalte hindeuten, werden automatisch markiert.
Kaynak ekle|Add source|Quelle hinzufügen
M3U listesi|M3U list|M3U-Liste
Kaynak silinsin mi?|Delete this source?|Quelle löschen?
Giriş türünü seç|Choose login type|Anmeldeart wählen
Kullanıcı adın ve parolanla giriş yap.|Log in with your user name and password.|Melde dich mit Benutzername und Passwort an.
Başka liste ya da sunucu|Another list or server|Andere Liste oder anderer Server
Kendi M3U bağlantını, dosyanı ya da Xtream bilgilerini gir.|Enter your own M3U link, file or Xtream details.|Gib deinen M3U-Link, eine Datei oder Xtream-Daten ein.
IPTV listem|My IPTV list|Meine IPTV-Liste
M3U dosyası seç|Choose M3U file|M3U-Datei wählen
Giriş yapılamadı|Could not log in|Anmeldung fehlgeschlagen
Eklenemedi|Could not add|Hinzufügen fehlgeschlagen
Bu alan gerekli|This field is required|Dieses Feld ist erforderlich
Parola|Password|Passwort
Şifre|Password|Passwort
Liste adı|List name|Listenname
M3U bağlantısı ya da dosya|M3U link or file|M3U-Link oder Datei
Dosya seç|Choose file|Datei wählen
Sunucu adresi|Server address|Serveradresse
Kullanıcı adı|User name|Benutzername
Yayın rehberi (XMLTV) bağlantısı – isteğe bağlı|TV guide (XMLTV) link – optional|Programm-Link (XMLTV) – optional
Boş bırakırsan listedeki ya da sunucudaki rehber kullanılır.|If left empty, the guide from the list or server is used.|Leer lassen, um das Programm der Liste oder des Servers zu nutzen.
Giriş yap|Log in|Anmelden
Kaydet ve aç|Save and open|Speichern und öffnen
Bilgilerin yalnızca bu cihazda, şifreli olarak saklanır.|Your details are stored encrypted, only on this device.|Deine Daten werden verschlüsselt und nur auf diesem Gerät gespeichert.
Test tamamlanamadı. Tekrar dene.|The test could not finish. Try again.|Test nicht abgeschlossen. Versuche es erneut.
Test durduruldu.|Test stopped.|Test gestoppt.
Gecikme ölçülüyor...|Measuring latency...|Latenz wird gemessen...
İndirme hızı ölçülüyor...|Measuring download speed...|Download wird gemessen...
Yükleme hızı ölçülüyor...|Measuring upload speed...|Upload wird gemessen...
Test tamamlandı|Test finished|Test abgeschlossen
Bağlantının IPTV için ne kadar uygun olduğunu öğren.|Find out how well your connection suits IPTV.|Finde heraus, wie gut deine Verbindung für IPTV ist.
Gecikme|Latency|Latenz
İndirme|Download|Download
Yükleme|Upload|Upload
ölçülemedi|not measured|nicht gemessen
Durdur|Stop|Stoppen
Testi başlat|Start test|Test starten
Yeniden test et|Test again|Erneut testen
Ölçüm Cloudflare hız sunucularıyla yapılır; IPTV sağlayıcının sunucusunun hızı farklı olabilir.|Measured with Cloudflare speed servers; your IPTV provider's server may be faster or slower.|Gemessen mit Cloudflare-Servern; der Server deines IPTV-Anbieters kann abweichen.
Altyazı alınamadı. Biraz sonra yeniden dene.|Could not get subtitles. Try again a little later.|Untertitel nicht verfügbar. Versuche es später erneut.
Film ya da dizi adı|Movie or series name|Film- oder Serienname
Sonuç çıkmazsa özgün adını yaz|If nothing is found, type the original title|Wenn nichts gefunden wird, Originaltitel eingeben
Dil: {}|Language: {}|Sprache: {}
Bu dilde altyazı bulunamadı. Başka bir dil dene ya da filmin özgün adını yaz.|No subtitles found in this language. Try another language or type the original title.|Keine Untertitel in dieser Sprache. Versuche eine andere Sprache oder den Originaltitel.
Adsız altyazı|Untitled subtitle|Untertitel ohne Namen
{n} indirme|{n} downloads|{n} Downloads
Altyazılar OpenSubtitles.com'dan gelir.|Subtitles come from OpenSubtitles.com.|Untertitel stammen von OpenSubtitles.com.
Dil seç|Choose language|Sprache wählen
Dil ara|Search language|Sprache suchen
Cihazda konum hizmeti kapalı. Şehrini elle seçebilirsin.|Location is turned off on this device. You can choose your city by hand.|Der Standort ist ausgeschaltet. Du kannst deine Stadt selbst wählen.
Konum izni verilmedi. Şehrini elle seçebilirsin.|Location permission was denied. You can choose your city by hand.|Standortzugriff abgelehnt. Du kannst deine Stadt selbst wählen.
Konum bulunamadı. Şehrini elle seçebilirsin.|Location not found. You can choose your city by hand.|Standort nicht gefunden. Du kannst deine Stadt selbst wählen.
Bulunduğun yer|Your location|Dein Standort
Bu cihazda konum bulunamıyor. Şehrini elle seçebilirsin.|Location is not available on this device. You can choose your city by hand.|Auf diesem Gerät ist kein Standort verfügbar. Du kannst deine Stadt selbst wählen.
{}, {} ile deneniyor{}|{}, trying {}{}|{}, versuche {}{}
Ses çalınamadı|No sound|Kein Ton
Açılmadı|Did not open|Nicht geöffnet
Yayın ağır oynuyor|Playing too slowly|Wiedergabe zu langsam
Hız testi sunucusuna bağlanılamadı. İnternet bağlantını kontrol et.|Could not reach the speed test server. Check your internet connection.|Testserver nicht erreichbar. Prüfe deine Internetverbindung.
İndirme hızı ölçülemedi. Bağlantını kontrol et.|Could not measure download speed. Check your connection.|Download konnte nicht gemessen werden. Prüfe deine Verbindung.
Yükleme hızı ölçülemedi.|Could not measure upload speed.|Upload konnte nicht gemessen werden.
Çok iyi: 4K yayınlar bile rahat oynar.|Excellent: even 4K streams play smoothly.|Sehr gut: Sogar 4K läuft flüssig.
İyi: Full HD yayınlar takılmadan oynar.|Good: Full HD streams play without stopping.|Gut: Full HD läuft ohne Unterbrechung.
Orta: HD yayınlar oynar, 4K takılabilir.|Fair: HD streams play, 4K may stutter.|Mittel: HD läuft, 4K kann ruckeln.
Zayıf: SD yayınlar oynar, HD takılabilir.|Weak: SD streams play, HD may stutter.|Schwach: SD läuft, HD kann ruckeln.
Çok zayıf: yayınlar donabilir.|Very weak: streams may freeze.|Sehr schwach: Streams können einfrieren.
Altyazı servisi erişime izin vermedi ({n}).|The subtitle service denied access ({n}).|Der Untertiteldienst hat den Zugriff verweigert ({n}).
Bugünkü altyazı indirme sınırına ulaşıldı. Yarın yeniden dene.|Today's subtitle download limit is reached. Try again tomorrow.|Das heutige Untertitel-Limit ist erreicht. Versuche es morgen erneut.
Çok sık arama yapıldı. Biraz bekleyip yeniden dene.|Too many searches. Wait a little and try again.|Zu viele Suchanfragen. Warte kurz und versuche es erneut.
Altyazı servisi yanıt vermedi ({n}).|The subtitle service did not respond ({n}).|Der Untertiteldienst antwortet nicht ({n}).
Altyazı servisine ulaşılamadı. İnternetini denetle.|Could not reach the subtitle service. Check your internet.|Untertiteldienst nicht erreichbar. Prüfe dein Internet.
Altyazı indirilemedi.|Could not download the subtitles.|Untertitel konnten nicht geladen werden.
Altyazı dosyası okunamadı.|Could not read the subtitle file.|Untertiteldatei konnte nicht gelesen werden.
Sürüm bilgisi alınamadı ({n})|Could not get version information ({n})|Versionsinfo nicht verfügbar ({n})
İndirme başarısız ({n})|Download failed ({n})|Download fehlgeschlagen ({n})
Hava durumu bilgisi alınamadı.|Could not get the weather.|Wetterdaten nicht verfügbar.
Hava durumu servisi yanıt vermedi.|The weather service did not respond.|Der Wetterdienst antwortet nicht.
İnternet bağlantısı yok gibi görünüyor.|There seems to be no internet connection.|Anscheinend keine Internetverbindung.
Hava durumu servisi hata verdi ({n}).|The weather service returned an error ({n}).|Der Wetterdienst meldet einen Fehler ({n}).
Hava durumu bilgisi okunamadı.|Could not read the weather data.|Wetterdaten konnten nicht gelesen werden.
Açık|Clear|Klar
Çoğunlukla açık|Mostly clear|Überwiegend klar
Parçalı bulutlu|Partly cloudy|Teilweise bewölkt
Kapalı|Off|Aus
Sisli|Foggy|Neblig
Çisenti|Drizzle|Nieselregen
Dondurucu çisenti|Freezing drizzle|Gefrierender Nieselregen
Hafif yağmurlu|Light rain|Leichter Regen
Yağmurlu|Rainy|Regen
Şiddetli yağmur|Heavy rain|Starker Regen
Dondurucu yağmur|Freezing rain|Gefrierender Regen
Hafif kar|Light snow|Leichter Schneefall
Karlı|Snowy|Schnee
Yoğun kar|Heavy snow|Starker Schneefall
Kar taneleri|Snow grains|Schneegriesel
Sağanak yağış|Showers|Regenschauer
Şiddetli sağanak|Heavy showers|Starke Schauer
Kar sağanağı|Snow showers|Schneeschauer
Gök gürültülü|Thunderstorm|Gewitter
Dolu ve fırtına|Hail and storm|Hagel und Sturm
Bilinmiyor|Unknown|Unbekannt
Sunucu {n} hatası verdi|The server returned error {n}|Der Server meldet Fehler {n}
Kullanıcı adı veya şifre hatalı|Wrong user name or password|Benutzername oder Passwort falsch
Bölüm {n}|Episode {n}|Folge {n}
Liste güncellendi: {n} yeni içerik eklendi.|List updated: {n} new items added.|Liste aktualisiert: {n} neue Inhalte.
Liste güncellendi.|List updated.|Liste aktualisiert.
Liste güncellenemedi, kayıtlı liste gösteriliyor.|Could not update the list, showing the saved one.|Liste nicht aktualisiert, gespeicherte Liste wird angezeigt.
Liste indirilemedi ({n})|Could not download the list ({n})|Liste konnte nicht geladen werden ({n})
Ayrıntılar|Details|Details
Duyuruyu kapat|Close announcement|Mitteilung schließen
Rehber yükleniyor, birazdan tekrar bak.|The guide is loading, check again shortly.|Das Programm wird geladen, schau gleich nochmal.
Bu kanal için rehber bilgisi yok.|No guide information for this channel.|Keine Programminfo für diesen Sender.
Oynat|Play|Abspielen
Favorilerden çıkar|Remove from favorites|Aus Favoriten entfernen
Favorilere ekle|Add to favorites|Zu Favoriten hinzufügen
Listeye ekle|Add to list|Zur Liste hinzufügen
Yeni liste|New list|Neue Liste
Örn. Spor, Haber, Çocuk|E.g. Sports, News, Kids|Z. B. Sport, Nachrichten, Kinder
Kaydet|Save|Speichern
"{}" hangi listelerde olsun?|Which lists should contain "{}"?|In welchen Listen soll „{}“ sein?
Kanallar ({n})|Channels ({n})|Sender ({n})
Önizleme|Preview|Vorschau
İzlemek için soldan bir kanal seç.\nAynı kanala tekrar basınca tam ekran olur.|Choose a channel on the left to watch.\nPress the same channel again for full screen.|Wähle links einen Sender.\nErneut drücken für Vollbild.
Ses ya da görüntü sorunu mu var? {} ile aç|Audio or picture problem? Open with {}|Ton- oder Bildproblem? Mit {} öffnen
Tekrar bas: tam ekran|Press again: full screen|Erneut drücken: Vollbild
Şimdi|Now|Jetzt
Gizli kanalları görmek için şifreni gir.|Enter your PIN to see hidden channels.|Gib deine PIN ein, um versteckte Sender zu sehen.
Şifre en az 4 rakam olmalı.|The PIN must have at least 4 digits.|Die PIN muss mindestens 4 Ziffern haben.
Şifreler aynı değil.|The PINs do not match.|Die PINs stimmen nicht überein.
Şifre tekrar|Repeat PIN|PIN wiederholen
Tamam|OK|OK
Bu yayın|This stream|Dieser Stream
Bu yayın: {}|This stream: {}|Dieser Stream: {}
Çözünürlük|Resolution|Auflösung
Bu yayın tek çözünürlükte geliyor. Listede başka kalitesi de yok.|This stream has a single resolution, and your list has no other quality of it.|Dieser Stream hat nur eine Auflösung, und deine Liste enthält keine andere Qualität.
Listeden: {}|From your list: {}|Aus deiner Liste: {}
Ses dili|Audio language|Tonsprache
Bu yayında tek ses var. Ses dili yayının içinde gelir, sonradan indirilemez; altyazı kullanabilirsin.|This stream has one audio track. Audio languages come inside the stream and cannot be downloaded later; you can use subtitles.|Dieser Stream hat nur eine Tonspur. Tonsprachen sind im Stream enthalten und können nicht nachgeladen werden; du kannst Untertitel nutzen.
Altyazı|Subtitles|Untertitel
İndirilen: {}|Downloaded: {}|Heruntergeladen: {}
İndirilen altyazı|Downloaded subtitles|Heruntergeladene Untertitel
Bilgi yok|No information|Keine Info
{n} seçenek|{n} options|{n} Optionen
Altyazı ara ve indir|Find and download subtitles|Untertitel suchen und laden
{n} dilde arama|Search in {n} languages|Suche in {n} Sprachen
Altyazıyı yarım saniye öne al|Show subtitles half a second earlier|Untertitel eine halbe Sekunde früher
Altyazıyı yarım saniye geciktir|Show subtitles half a second later|Untertitel eine halbe Sekunde später
{} ile aç|Open with {}|Mit {} öffnen
Şu an: {}. Ses ya da görüntü sorunu varsa dene.|Now: {}. Try this if there is an audio or picture problem.|Jetzt: {}. Bei Ton- oder Bildproblemen versuchen.
Ayar ekranı açılamadı. Ayarlar > Uygulamalar > SFBETA > Bilinmeyen uygulamaları yükle iznini aç ve yeniden dene.|Could not open the settings screen. In Settings > Apps > SFBETA, allow installing unknown apps and try again.|Einstellungen konnten nicht geöffnet werden. Erlaube unter Einstellungen > Apps > SFBETA die Installation unbekannter Apps und versuche es erneut.
Yeni sürüm: {}|New version: {}|Neue Version: {}
İndirme bitince Android kurulum ekranı açılır; orada Yükle'ye bas. Listelerin ve ayarların korunur.|When the download ends, the Android install screen opens; press Install there. Your lists and settings are kept.|Nach dem Download öffnet sich der Installationsbildschirm; drücke dort Installieren. Listen und Einstellungen bleiben erhalten.
İndirme sayfası tarayıcıda açılır.|The download page opens in your browser.|Die Download-Seite öffnet sich im Browser.
Sonra|Later|Später
İndir ve kur|Download and install|Laden und installieren
Sayfayı aç|Open page|Seite öffnen
Güncellemeyi kurmak için SFBETA'ya "Bilinmeyen uygulamaları yükle" izni vermen gerekiyor. İzin ekranında SFBETA için izni aç, sonra Geri'ye basıp "Yeniden dene"yi seç.|To install the update, allow SFBETA to "Install unknown apps". Turn it on for SFBETA on the permission screen, then press Back and choose "Retry".|Erlaube SFBETA für das Update „Unbekannte Apps installieren“. Schalte es für SFBETA ein, drücke Zurück und wähle „Wiederholen“.
Yeniden dene|Retry|Wiederholen
İzni aç|Allow|Erlauben
Yeni sürüm indiriliyor...|Downloading new version...|Neue Version wird geladen...
Kurulum ekranı açıldı. Yükle'ye bas; kurulum bitince SFBETA'yı yeniden aç.|The install screen is open. Press Install, then open SFBETA again.|Der Installationsbildschirm ist offen. Drücke Installieren und öffne SFBETA danach neu.
Kapat|Close|Schließen
Kurulumu yeniden aç|Open install again|Installation erneut öffnen
Güncelleme yapılamadı: {}|Could not update: {}|Update fehlgeschlagen: {}
Güncelleme|Update|Update
{} ile dene|Try with {}|Mit {} versuchen
Ayrıntı:\n{}|Details:\n{}|Details:\n{}
Oynatıcı: {}|Player: {}|Player: {}
Ses: {}|Audio: {}|Ton: {}
Geri|Back|Zurück
10 saniye geri|Back 10 seconds|10 Sekunden zurück
Duraklat|Pause|Pause
10 saniye ileri|Forward 10 seconds|10 Sekunden vor
Çözünürlük, ses dili ve altyazı|Resolution, audio language and subtitles|Auflösung, Tonsprache und Untertitel
Anlık hava durumu için konumunu belirle.|Set your location to see the current weather.|Lege deinen Standort für das aktuelle Wetter fest.
Hava durumu alınıyor...|Getting the weather...|Wetter wird geladen...
Hava durumu alınamadı|Could not get the weather|Wetter nicht verfügbar
Hissedilen {n}°|Feels like {n}°|Gefühlt {n}°
Nem %{}|Humidity {}%|Feuchte {} %
Rüzgâr {n} km/sa|Wind {n} km/h|Wind {n} km/h
Hava durumunu yenile|Refresh weather|Wetter aktualisieren
Konumu değiştir|Change location|Standort ändern
Hava durumu için konumun|Your location for the weather|Dein Standort für das Wetter
Ana sayfada anlık hava durumunu gösterebilmem için konumunu belirle. Konumun yalnızca bu cihazda saklanır.|Set your location so the current weather can be shown on the home page. It is stored only on this device.|Lege deinen Standort fest, damit das Wetter auf der Startseite erscheint. Er wird nur auf diesem Gerät gespeichert.
Şimdi değil|Not now|Nicht jetzt
Şehir seç|Choose city|Stadt wählen
Konumumu bul|Find my location|Standort suchen
Konumun bulunuyor...|Finding your location...|Standort wird gesucht...
Konum: {}|Location: {}|Standort: {}
Bu adla bir yer bulunamadı.|No place found with this name.|Kein Ort mit diesem Namen gefunden.
Şehrini seç|Choose your city|Wähle deine Stadt
Şehir|City|Stadt
Şehir ya da ilçe adı|City or district name|Stadt oder Bezirk
Örn. İstanbul, Kadıköy|E.g. London, Berlin|Z. B. Berlin, Köln
SFBETA Aboneliği|SFBETA subscription|SFBETA-Abo
{} hatası|{} error|{}-Fehler
Kaydırma: {} sn|Shift: {} s|Versatz: {} Sek.
{n}. sezon {n}. bölüm|season {n} episode {n}|Staffel {n} Folge {n}
Altyazı ara|Find subtitles|Untertitel suchen
sağ/sol okla değiştir|change with left/right arrows|mit Pfeil links/rechts ändern
Çok bulutlu|Overcast|Bedeckt
http://... veya dosya seç|http://... or choose a file|http://... oder Datei wählen
{n}. parça|Track {n}|Spur {n}
{n}. görüntü|Video {n}|Bild {n}
Dil|Language|Sprache
SEÇ İZLE|PICK & WATCH|WÄHL & SCHAU
Ücretsiz klasik filmler|Free classic movies|Kostenlose Filmklassiker
Film ara|Search movies|Filme suchen
Yeni film ve dizileri resmî platformlarda ara|Search new movies and series on official platforms|Neue Filme und Serien auf offiziellen Plattformen suchen
Nerede izlenir? (JustWatch)|Where to watch (JustWatch)|Wo läuft es? (JustWatch)
Ücretsiz izle|Watch for free|Kostenlos ansehen
Bu filmler Internet Archive'dan gelir ve açık lisanslı ya da telifsiz olarak işaretlenmiştir.|These movies come from the Internet Archive and are marked as openly licensed or public domain.|Diese Filme stammen vom Internet Archive und sind als frei lizenziert oder gemeinfrei gekennzeichnet.
Film bulunamadı. Özgün adıyla aramayı dene.|No movies found. Try the original title.|Keine Filme gefunden. Versuche den Originaltitel.
Filmler alınamadı. İnternetini denetleyip yeniden dene.|Could not load movies. Check your internet and try again.|Filme konnten nicht geladen werden. Prüfe dein Internet und versuche es erneut.
Bu filmin oynatılabilir dosyası bulunamadı.|No playable file was found for this movie.|Für diesen Film wurde keine abspielbare Datei gefunden.
Bu cihazda bağlantıyı açacak bir uygulama yok. Telefonundan deneyebilirsin.|No app on this device can open the link. Try it on your phone.|Keine App auf diesem Gerät kann den Link öffnen. Versuche es auf dem Handy.
Daha fazla göster|Show more|Mehr anzeigen
Sessiz dönem|Silent era|Stummfilmzeit
Türkçe|Turkish|Türkisch
İngilizce|English|Englisch
Almanca|German|Deutsch
Fransızca|French|Französisch
İspanyolca|Spanish|Spanisch
İtalyanca|Italian|Italienisch
Felemenkçe|Dutch|Niederländisch
Arapça|Arabic|Arabisch
Rusça|Russian|Russisch
Azerbaycanca|Azerbaijani|Aserbaidschanisch
Kürtçe|Kurdish|Kurdisch
Farsça|Persian|Persisch
Yunanca|Greek|Griechisch
Bulgarca|Bulgarian|Bulgarisch
Rumence|Romanian|Rumänisch
Arnavutça|Albanian|Albanisch
Boşnakça|Bosnian|Bosnisch
Sırpça|Serbian|Serbisch
Hırvatça|Croatian|Kroatisch
Makedonca|Macedonian|Mazedonisch
Ukraynaca|Ukrainian|Ukrainisch
Lehçe|Polish|Polnisch
Çekçe|Czech|Tschechisch
Macarca|Hungarian|Ungarisch
Portekizce|Portuguese|Portugiesisch
İsveççe|Swedish|Schwedisch
Danca|Danish|Dänisch
Norveççe|Norwegian|Norwegisch
Fince|Finnish|Finnisch
İbranice|Hebrew|Hebräisch
Hintçe|Hindi|Hindi
Japonca|Japanese|Japanisch
Korece|Korean|Koreanisch
Çince|Chinese|Chinesisch
Nasıl kullanılır?|How do I use it?
Giriş yapma|Logging in
SFBETA aboneliği ya da başka bir liste|SFBETA subscription or another list
Ana ekranda "Liste ekle"ye bas.|On the home screen, press "Add list".
SFBETA abonesiysen "SFBETA Aboneliği"ni seç. Sana verilen kullanıcı adını ve parolayı yaz, "Giriş yap"a bas.|If you have an SFBETA subscription, choose "SFBETA subscription". Type the user name and password you were given and press "Log in".
Başka bir sağlayıcın varsa "Başka liste ya da sunucu"yu seç. M3U bağlantısını ya da Xtream bilgilerini gir, "Kaydet ve aç"a bas.|If you have another provider, choose "Another list or server". Enter the M3U link or Xtream details and press "Save and open".
Büyük ve küçük harfe dikkat et. Göz simgesine basarsan yazdığın parolayı görürsün.|Mind upper and lower case letters. Press the eye icon to see the password you typed.
İkinci bir liste için: Ayarlar > Yeni liste ekle. Listeler arasında geçmek için: Ayarlar > Kaynaklar.|For a second list: Settings > Add new list. To switch between lists: Settings > Sources.
Kanal, film ve dizi izleme|Watching channels, movies and series
Listeden seçme ve tam ekran|Choosing from the list and full screen
Ana ekranda Canlı TV, Filmler ya da Diziler kutusuna bas. Önce grubu, sonra kanalı seç.|On the home screen press Live TV, Movies or Series. Choose the group first, then the channel.
Geniş ekranda kanal önce küçük pencerede açılır. Aynı kanala bir daha basınca tam ekran olur.|On wide screens the channel first opens in a small window. Press the same channel again for full screen.
Tam ekranda yukarı ve aşağı oklar kanal değiştirir. OK, kanal bilgisini gösterir.|In full screen, the up and down arrows change the channel. OK shows channel information.
Film ve dizide OK duraklatır. Sol ve sağ oklar 10 saniye geri ya da ileri sarar; basılı tutarsan daha hızlı sarar.|In movies and series OK pauses. The left and right arrows go back or forward 10 seconds; hold them to go faster.
Geri tuşu listeye döner.|The Back button returns to the list.
Arama|Search
Kanalı, filmi ya da diziyi adıyla bulma|Finding a channel, movie or series by name
Büyütece bas ve kanalın, filmin ya da dizinin adını yaz. Türkçe harf kullanmasan da bulunur.|Press the magnifier and type the name of the channel, movie or series.
Favoriler ve kendi listelerin|Favorites and your own lists
Sevdiğin kanalları toplama|Collecting the channels you like
Kanalın yanındaki yıldıza basınca kanal Favoriler'e eklenir. Bir daha basınca çıkar.|Press the star next to a channel to add it to Favorites. Press it again to remove it.
Film ve dizide kutucuğa uzun bas, "Favorilere ekle"yi seç.|For movies and series, long-press the box and choose "Add to favorites".
Kendi listeni yapmak için kanala uzun bas, "Listeye ekle"yi, sonra "Yeni liste oluştur"u seç. Favorilerin ve listelerin, Canlı TV'yi açınca üstteki sekmelerde durur.|To make your own list, long-press a channel, choose "Add to list" and then "Create new list". Your favorites and lists are in the tabs at the top after you open Live TV.
Şimdi ne var, sonra ne var?|What is on now and next?
EPG kutusunda kanalların yayın akışını görürsün. Bir kanalın bütün akışı için kanala uzun bas, "Yayın akışı"nı seç.|The EPG box shows the schedule of the channels. For a channel's full schedule, long-press it and choose "Schedule".
Rehber bilgisi sağlayıcıdan gelir. Bazı kanallarda bilgi olmayabilir.|Guide information comes from the provider. Some channels may have none.
Rehber hiç görünmüyorsa Ayarlar'da "Rehberi otomatik yükle"nin açık olduğuna bak.|If the guide never appears, check in Settings that "Load the guide automatically" is on.
Kanalları şifreyle gizleme|Hiding channels with a PIN
Ayarlar > Şifre belirle'ye bas ve en az 4 rakamlı bir şifre yaz. Yetişkin grupları gizlenir.|Press Settings > Set a PIN and type a PIN with at least 4 digits. Adult groups are hidden.
Gizlenecek grupları kendin seçmek için: Ayarlar > Gizlenen grupları seç.|To choose the hidden groups yourself: Settings > Choose hidden groups.
Gizli kanalları görmek için IPTV ekranındaki kilit simgesine bas ve şifreni gir. Uygulama kapanınca yeniden kilitlenir.|To see hidden channels, press the lock icon on the IPTV screen and enter your PIN. They lock again when the app closes.
Şifreni unutma: Uygulamada unutulan şifreyi sıfırlama seçeneği yok.|Do not forget your PIN: the app has no option to reset a forgotten PIN.
Bitiş tarihi ve güncelleme|End date and updates
Abonelik süresi, yeni sürüm|Subscription time, new version
IPTV bitiş tarihin ana ekranda görünür. 7 günden az kalınca uyarı çıkar.|Your IPTV end date is on the home screen. A warning appears when fewer than 7 days are left.
Kanal listesi günde bir kendiliğinden yenilenir. Beklemek istemezsen: Ayarlar > Şimdi güncelle.|The channel list refreshes by itself once a day. If you do not want to wait: Settings > Update now.
Uygulamanın yeni sürümü çıkınca ana ekranda "Güncelle" görünür. Listelerin ve ayarların korunur.|When a new version of the app is out, "Update" appears on the home screen. Your lists and settings are kept.
Windows'ta indirme sayfası açılır. SFBETA'yı kapat, yeni dosyaları eskilerinin üzerine çıkar.|On Windows the download page opens. Close SFBETA and extract the new files over the old ones.
Sorun çözme|Solving problems
Giriş yapılamıyor|I cannot log in
"Kullanıcı adı veya şifre hatalı" ya da "Giriş yapılamadı"|"Wrong user name or password" or "Could not log in"
Kullanıcı adını ve parolayı yeniden yaz. Başında ya da sonunda boşluk kalmasın, büyük ve küçük harfler aynı olsun.|Type the user name and password again. Leave no space at the start or end and use the same upper and lower case letters.
Doğru bölümü seçtiğinden emin ol: SFBETA abonesiysen "SFBETA Aboneliği".|Make sure you chose the right section: "SFBETA subscription" if you have an SFBETA subscription.
Cihazında internetin çalıştığına bak. Başka bir uygulamayla dene.|Check that the internet works on your device. Try another app.
"Sunucu ... hatası verdi" yazıyorsa 10-15 dakika bekleyip yeniden dene.|If it says "The server returned error ...", wait 10-15 minutes and try again.
Bilgilerin doğruysa ve hâlâ giremiyorsan destek iste.|If your details are correct and you still cannot log in, ask for support.
Bir kanal açılmıyor|One channel does not open
Biraz bekle. SFBETA sırayla başka oynatıcıları kendisi dener; bu bir dakikayı geçebilir.|Wait a little. SFBETA tries other players one after another; this can take more than a minute.
Başka bir kanal aç. Diğerleri açılıyorsa sorun büyük olasılıkla o kanaldadır; daha sonra yeniden dene.|Open another channel. If others work, the problem is probably that channel; try again later.
Hata ekranında "HLS ile dene" ya da "TS ile dene" düğmesi varsa ona bas.|If the error screen has a "Try with HLS" or "Try with TS" button, press it.
Listeyi yenile: Ayarlar > Şimdi güncelle. Kanalın adresi değişmiş olabilir.|Refresh the list: Settings > Update now. The channel's address may have changed.
Kanal ertesi gün de açılmıyorsa adını not al ve destek iste.|If the channel still does not open the next day, note its name and ask for support.
Hiçbir kanal açılmıyor|No channel opens
Liste geliyor ama yayın yok|The list loads but nothing plays
Ana ekranda IPTV bitiş tarihine bak. Süre dolduysa yenilemek için destek iste.|Check the IPTV end date on the home screen. If it has passed, ask for support to renew it.
Aynı hesap başka bir cihazda açıksa orada kapat, bir dakika bekle ve yeniden dene. Hesabın aynı anda tek cihaza izin veriyor olabilir.|If the same account is open on another device, close it there, wait a minute and try again. Your account may allow only one device at a time.
Ayarlar > İnternet hız testi'ni çalıştır.|Run Settings > Internet speed test.
Ayarlar > Canlı yayın biçimi'nde diğer seçeneği dene (TS ya da HLS).|Under Settings > Live stream format, try the other option (TS or HLS).
Ayarlar > Oynatma ayarlarını sıfırla'ya bas. Listelerin ve favorilerin silinmez.|Press Settings > Reset playback settings. Your lists and favorites are not deleted.
Modemi ve cihazı kapatıp aç. Düzelmezse destek iste.|Turn the modem and the device off and on. If that does not help, ask for support.
Görüntü donuyor ya da takılıyor|The picture freezes or stutters
Yayın sık sık bekliyor|The stream keeps pausing
Ayarlar > İnternet hız testi'ni çalıştır. HD için en az 5, Full HD için 10, 4K için 25 Mbps iyi olur.|Run Settings > Internet speed test. At least 5 Mbps is good for HD, 10 for Full HD and 25 for 4K.
Cihazı modeme yaklaştır ya da kabloyla bağla. Evdeki büyük indirmeleri durdur.|Move the device closer to the modem or use a cable. Stop large downloads at home.
Kanalın varsa daha düşük kalitelisini aç (ör. FHD yerine HD ya da SD).|Open a lower quality version of the channel if there is one (e.g. HD or SD instead of FHD).
Ayarlar > Bağlantı bekleme süresi'ni uzat.|Increase Settings > Connection timeout.
Hız iyi ama her akşam bütün kanallar donuyorsa sunucu yoğun olabilir. Saatini not al ve destek iste.|If the speed is good but all channels freeze every evening, the server may be busy. Note the time and ask for support.
Ses yok ya da görüntü ağır|No sound or slow picture
Ses gelmiyor, ağır çekim, siyah ekran|No audio, slow motion, black screen
Önce televizyonun ve cihazın sesine bak.|First check the volume of the TV and the device.
Kanal sessiz açılırsa 15 saniye bekle. SFBETA sesi çalabilecek başka bir oynatıcı dener.|If a channel opens without sound, wait 15 seconds. SFBETA tries another player that can play the audio.
Kanal ağır çekimde oynuyorsa yaklaşık 15 saniye bekle. SFBETA başka bir oynatıcıya kendiliğinden geçer.|If a channel plays in slow motion, wait about 15 seconds. SFBETA switches to another player by itself.
Tam ekranda Menü ya da kırmızı tuşa bas; bilgisayarda F1. Kanal sıradaki oynatıcıyla açılır ve seçim hatırlanır.|In full screen press Menu or the red button; F1 on a computer. The channel opens with the next player and the choice is remembered.
Küçük pencerede yayının altındaki "Ses ya da görüntü sorunu mu var?" düğmesine bas. Telefonda Ayarlar > Oynatıcı motoru'ndan başka bir oynatıcı seç.|In the small window, press the "Audio or picture problem?" button under the stream. On a phone, choose another player under Settings > Player engine.
Düzelmezse aynı tuşla sıradaki oynatıcıya geç.|If it is still wrong, use the same button to go to the next player.
Yalnızca bir kanalda oluyorsa sorun yayının kendisinde olabilir.|If it happens on only one channel, the problem may be the stream itself.
Film ya da dizi açılmıyor|A movie or series does not open
Canlı kanallar açılıyor|Live channels work
Biraz bekle ve "Tekrar dene"ye bas.|Wait a little and press "Try again".
Aynı hesap başka bir cihazda açıksa orada kapat.|If the same account is open on another device, close it there.
Başka bir film dene. Diğerleri açılıyorsa o dosya sunucuda bozuk ya da silinmiş olabilir.|Try another movie. If others work, that file may be broken or deleted on the server.
"Bölümler alınamadı" yazıyorsa biraz sonra diziyi yeniden aç.|If it says "Could not load episodes", open the series again a little later.
Sorun sürerse filmin ya da dizinin adını, sezonunu ve bölümünü yazıp destek iste.|If the problem continues, ask for support with the name, season and episode.
Kanallar eksik ya da liste boş|Channels are missing or the list is empty
Kanal kayboldu, liste açılmıyor|A channel is gone, the list does not open
Ayarlar > Şimdi güncelle'ye bas ve bitmesini bekle.|Press Settings > Update now and wait for it to finish.
Ayarlar > Kaynaklar'da doğru listenin seçili olduğuna bak.|Check under Settings > Sources that the right list is selected.
Kanal gizli olabilir: IPTV ekranındaki kilit simgesine basıp şifreni gir.|The channel may be hidden: press the lock icon on the IPTV screen and enter your PIN.
"Liste güncellenemedi, kayıtlı liste gösteriliyor" yazıyorsa internetini denetle ve biraz sonra yeniden dene.|If it says "Could not update the list, showing the saved one", check your internet and try again a little later.
Kanal hâlâ yoksa sağlayıcı kaldırmış ya da adını değiştirmiş olabilir. Destek isteyip sorabilirsin.|If the channel is still missing, the provider may have removed or renamed it. You can ask support.
Uygulama güncellenmiyor|The app does not update
İndirme ya da kurulum hatası|Download or install error
Cihazda boş yer olduğuna bak. En az 500 MB boş yer bırak.|Check that the device has free space. Leave at least 500 MB free.
Android izin isterse SFBETA için "Bilinmeyen uygulamaları yükle" iznini aç, Geri'ye bas ve "Yeniden dene"yi seç.|If Android asks for permission, turn on "Install unknown apps" for SFBETA, press Back and choose "Retry".
Yine olmazsa Downloader uygulamasına 6650132 yaz ve son sürümü eskisinin üzerine kur.|If it still fails, type 6650132 in the Downloader app and install the latest version over the old one.
"Uygulama yüklenmedi" çıkarsa SFBETA'yı kaldırıp yeniden kurman gerekebilir. Kaldırınca listelerin ve favorilerin silinir; önce giriş bilgilerini not al.|If you see "App not installed", you may need to uninstall SFBETA and install it again. Uninstalling deletes your lists and favorites; note your login details first.
Destek|Support
Destek saatleri|Support hours
Hafta içi 10:00 - 22:00, hafta sonu 13:00 - 22:00 (Türkiye saati)|Weekdays 10:00 - 22:00, weekends 13:00 - 22:00 (Turkey time)
Hafta içi: 10:00 - 22:00 arasında bize ulaşabilirsin.|Weekdays: you can reach us between 10:00 and 22:00.
Hafta sonu: 13:00 - 22:00 arasında bize ulaşabilirsin.|Weekends: you can reach us between 13:00 and 22:00.
Dikkat: Bu saatlerin dışında desteğe ulaşılamaz. Saatler Türkiye saatidir; başka bir ülkedeysen saat farkını hesaba kat.|Note: support cannot be reached outside these hours. Times are Turkey time; if you are in another country, allow for the time difference.
Ne zaman destek istemeliyim?|When should I ask for support?
Senin düzeltemeyeceğin, sunucuyla ilgili durumlar|Server problems you cannot fix yourself
Aboneliğinin süresi dolduysa ya da ana ekrandaki bitiş tarihi yanlışsa.|If your subscription has ended or the end date on the home screen is wrong.
Kullanıcı adın ve parolan doğru olduğu hâlde giriş yapamıyorsan.|If you cannot log in although your user name and password are correct.
İnternetin çalışıyor ama hiçbir kanal 30 dakikadan uzun süre açılmıyorsa.|If your internet works but no channel opens for more than 30 minutes.
Aynı kanal, film ya da dizi ertesi gün de açılmıyorsa.|If the same channel, movie or series does not open the next day either.
İnternet hızın iyi olduğu hâlde yayınlar her gün aynı saatlerde donuyorsa.|If streams freeze at the same time every day although your internet is fast.
Parolanı unuttuysan, değiştirmek istiyorsan ya da hesabını başkasının kullandığını düşünüyorsan.|If you forgot your password, want to change it, or think someone else is using your account.
Destek için aboneliğini aldığın kişiye ya da firmaya ulaş. Kendi listeni eklediysen o listenin sağlayıcısına yaz.|For support, contact the person or company you got your subscription from. If you added your own list, write to that list's provider.
Destek isterken ne yazmalıyım?|What should I write when asking for support?
Sorunun hızlı çözülmesi için gereken bilgiler|Information needed to solve the problem quickly
Kullanıcı adını yaz. Parolanı kimseye gönderme.|Write your user name. Never send anyone your password.
Kanalın, filmin ya da dizinin tam adını yaz.|Write the full name of the channel, movie or series.
Sorunun başladığı günü ve saati, bir kanalda mı yoksa hepsinde mi olduğunu yaz.|Write the day and time the problem started, and whether it affects one channel or all of them.
Hata ekranının fotoğrafını çek. Tam ekranda görünen "Ayrıntı" bölümü nedeni gösterir.|Take a photo of the error screen. The "Details" part in full screen shows the reason.
Denediklerini ve internet hız testinin sonucunu ekle.|Add what you have tried and the result of the internet speed test.
Aşağıdaki cihaz bilgilerinin de fotoğrafını çekip gönder.|Also take a photo of the device information below and send it.
Hata kodları ne anlama gelir?|What do the error codes mean?
Giriş, liste ve yayın hatalarında çıkan sayılar|Numbers shown in login, list and stream errors
401 ya da 403: Sunucu izin vermedi. Süren dolmuş, hesabın başka cihazda açık ya da bilgilerin yanlış olabilir. Bunları denetle, sonra destek iste.|401 or 403: The server denied access. Your subscription may have ended, your account may be open on another device, or your details may be wrong. Check these, then ask for support.
404: Yayın sunucuda bulunamadı. Listeyi güncelle. Sürerse kanalın adını destekle paylaş.|404: The stream was not found on the server. Update the list. If it continues, tell support the channel name.
500, 502, 503 ya da 504: Sunucuda geçici sorun var. 30 dakika bekle. Sürerse destek iste.|500, 502, 503 or 504: The server has a temporary problem. Wait 30 minutes. If it continues, ask for support.
Zaman aşımı ya da "saniyede başlamadı": Sunucu zamanında yanıt vermedi. İnternet hızını ölç, başka bir kanal dene.|Timeout: The server did not answer in time. Measure your internet speed and try another channel.
"... oynatıcı denendi": Hiçbir oynatıcı yayını açamadı. Yayın büyük olasılıkla kapalıdır.|"... players tried": No player could open the stream. The stream is probably off.
Platformlar kendi uygulamasında ya da tarayıcıda açılır. Yazdığın ad JustWatch, YouTube, Netflix ve Prime Video'da doğrudan aranır; diğerlerinde ana sayfa açılır.|Platforms open in their own app or in the browser. The name you type is searched directly on JustWatch, YouTube, Netflix and Prime Video; the others open their home page.|Plattformen öffnen sich in ihrer App oder im Browser. Dein Suchtext wird bei JustWatch, YouTube, Netflix und Prime Video direkt gesucht; bei den anderen öffnet sich die Startseite.
Ücretsiz içeriği olanlar|With free content|Mit kostenlosen Inhalten
Üyelikle|With a subscription|Mit Abo
Yenilikler|What's new|Neuigkeiten
Sürümlerde neler değişti?|What changed in each version?|Was hat sich geändert?
Neler değişti?|What changed?|Was ist neu?
SFBETA güncellendi. İşte değişenler:|SFBETA has been updated. Here is what changed:|SFBETA wurde aktualisiert. Das ist neu:
Sürüm {}|Version {}|Version {}
Uygulama güncellenince neler değiştiği bu ekranda gösterilir.|After an update, this screen shows what changed.|Nach einem Update zeigt dieser Bildschirm, was sich geändert hat.
Eski sürümlerin yenilikleri de Ayarlar > Yenilikler bölümünde.|Changes in older versions are under Settings > What's new.|Änderungen älterer Versionen stehen unter Einstellungen > Neuigkeiten.
SEÇ İZLE'ye tabii, puhutv, GAİN, Exxen, Disney+, MUBI ve TV+ eklendi.|tabii, puhutv, GAİN, Exxen, Disney+, MUBI and TV+ were added to PICK & WATCH.|tabii, puhutv, GAİN, Exxen, Disney+, MUBI und TV+ wurden zu WÄHL & SCHAU hinzugefügt.
Uygulama dili seçilebilir: Türkçe, İngilizce ve Almanca.|Choose the app language: Turkish, English or German.|App-Sprache wählbar: Türkisch, Englisch und Deutsch.
SEÇ İZLE bölümü: ücretsiz eski filmler ve resmî platformlarda arama.|PICK & WATCH: free classic movies and search on official platforms.|WÄHL & SCHAU: kostenlose Filmklassiker und Suche auf offiziellen Plattformen.
Film ve dizilerde altyazı arama ve indirme.|Find and download subtitles for movies and series.|Untertitel für Filme und Serien suchen und laden.
Film ve dizilerde süre çubuğu, ileri ve geri sarma, duraklatma.|Progress bar, forward, back and pause for movies and series.|Zeitleiste, Vor- und Zurückspulen und Pause für Filme und Serien.
Dişli simgesinden çözünürlük, ses dili ve altyazı seçimi.|Choose resolution, audio language and subtitles from the gear icon.|Auflösung, Tonsprache und Untertitel über das Zahnrad wählen.
Sessiz açılan ya da açılışta takılan kanallar başka oynatıcıya geçer.|Channels that open without sound or get stuck switch to another player.|Sender ohne Ton oder mit Startproblemen wechseln zu einem anderen Player.
Yayın oynarken ekran koruyucu açılmaz.|The screen saver no longer starts during playback.|Der Bildschirmschoner startet nicht mehr während der Wiedergabe.
Ağır çekimde kalan kanallar daha hızlı oynatıcıya geçer.|Channels playing in slow motion switch to a faster player.|Sender in Zeitlupe wechseln zu einem schnelleren Player.
Liste yenilenince eklenen kanal, film ve dizilerin adları gösterilir.|After a list update, the names of new channels, movies and series are shown.|Nach einer Listenaktualisierung werden die Namen neuer Sender, Filme und Serien angezeigt.
Yeni eklenenler|Newly added|Neu hinzugefügt
Ücretsiz VPN|Free VPN|Kostenloses VPN
Güvenilir ücretsiz VPN uygulamalarını kur ve aç.|Install and open trusted free VPN apps.|Vertrauenswürdige kostenlose VPN-Apps installieren und öffnen.
VPN açık|VPN is on|VPN ist an
VPN kapalı|VPN is off|VPN ist aus
Aç|Open|Öffnen
Kur|Install|Installieren
Ücretsiz planda veri sınırı ve reklam yok. Ülkeyi kendisi seçer, tek cihazda çalışır. Bazı televizyonlarda ücretli plan isteyebilir.|The free plan has no data limit and no ads. It picks the country itself and works on one device. Some TVs may require a paid plan.|Der kostenlose Tarif hat kein Datenlimit und keine Werbung. Das Land wird automatisch gewählt, ein Gerät gleichzeitig. Auf manchen Fernsehern ist ein bezahlter Tarif nötig.
Ücretsiz planda ülke seçebilirsin. Aylık veri sınırı var; uzun süre yayın izlemeye yetmeyebilir.|You can choose the country on the free plan. There is a monthly data limit; it may not be enough for long viewing.|Im kostenlosen Tarif kannst du das Land wählen. Es gibt ein monatliches Datenlimit; für langes Streaming reicht es eventuell nicht.
Ücretsiz ve veri sınırı yok. Bağlantını şifreler ama ülke değiştirmez.|Free with no data limit. It encrypts your connection but does not change your country.|Kostenlos und ohne Datenlimit. Verschlüsselt die Verbindung, ändert aber nicht das Land.
VPN'i kendi uygulamasında bağla, sonra SFBETA'ya dön. VPN açıkken SFBETA'nın bağlantısı da ondan geçer.|Connect the VPN in its own app, then return to SFBETA. While the VPN is on, SFBETA's connection goes through it too.|Verbinde das VPN in seiner App und kehre zu SFBETA zurück. Solange es an ist, läuft auch SFBETA darüber.
VPN hızı düşürebilir. Yayın donarsa VPN'i kapatıp yeniden dene.|A VPN can lower your speed. If the stream freezes, turn the VPN off and try again.|Ein VPN kann die Geschwindigkeit senken. Wenn der Stream einfriert, schalte es aus und versuche es erneut.
Bazı IPTV sunucuları yurt dışı bağlantıları kabul etmez. VPN açıkken kanallar açılmazsa önce VPN'i kapat.|Some IPTV servers do not accept connections from abroad. If channels do not open with the VPN on, turn it off first.|Manche IPTV-Server akzeptieren keine Verbindungen aus dem Ausland. Wenn Sender mit VPN nicht öffnen, schalte es zuerst aus.
Bu uygulamalar SFBETA'ya ait değildir; koşullarını kendi sağlayıcıları belirler. Bulunduğun ülkede bazıları engellenmiş olabilir.|These apps do not belong to SFBETA; their providers set the terms. Some may be blocked in your country.|Diese Apps gehören nicht zu SFBETA; die Bedingungen legen ihre Anbieter fest. Einige können in deinem Land gesperrt sein.
Ayarlar > Ücretsiz VPN: güvenilir VPN uygulamalarını kur, aç ve VPN'in açık olup olmadığını gör.|Settings > Free VPN: install and open trusted VPN apps and see whether the VPN is on.|Einstellungen > Kostenloses VPN: vertrauenswürdige VPN-Apps installieren, öffnen und sehen, ob das VPN an ist.
Bu kanal şu an açılamıyor|This channel cannot be opened right now|Dieser Sender kann gerade nicht geöffnet werden
Bu yayın şu an açılamıyor|This stream cannot be opened right now|Dieser Stream kann gerade nicht geöffnet werden
Lütfen daha sonra tekrar deneyin. Sorun devam ederse yayın sağlayıcınıza bildirin.|Please try again later. If the problem continues, tell your provider.|Bitte versuchen Sie es später erneut. Wenn das Problem bestehen bleibt, wenden Sie sich an Ihren Anbieter.
Açılmayan kanalda ne yapman gerektiğini söyleyen daha açık bir yazı çıkar.|A clearer message tells you what to do when a channel does not open.|Eine klarere Meldung sagt dir, was zu tun ist, wenn ein Sender nicht öffnet.
Kanal açılmazsa kumandada OK ile yeniden deneyebilirsin.|If a channel does not open, press OK on the remote to try again.|Wenn ein Sender nicht öffnet, versuche es mit OK auf der Fernbedienung erneut.
Kullanım kılavuzu yenilendi: film ayarları, SEÇ İZLE, dil ve VPN anlatıldı.|The user guide was updated: movie settings, PICK & WATCH, language and VPN.|Die Anleitung wurde aktualisiert: Filmeinstellungen, WÄHL & SCHAU, Sprache und VPN.
Film ve dizi ayarları|Movie and series settings
Sarma, çözünürlük, ses dili, altyazı|Seeking, resolution, audio language, subtitles
Film oynarken aşağı oka bas, dişli simgesine gel ve OK'e bas. Telefonda ekrana, sonra dişliye dokun.|While a movie is playing, press the down arrow, go to the gear icon and press OK. On a phone, tap the screen and then the gear.
"Çözünürlük", yayının ya da listenin sunduğu diğer kaliteleri gösterir. Tek kalite varsa değiştirilemez.|"Resolution" shows the other qualities offered by the stream or the list. If there is only one, it cannot be changed.
"Ses dili", yayının içindeki sesleri gösterir. Yayında olmayan bir dil sonradan indirilemez.|"Audio language" shows the audio tracks inside the stream. A language that is not in the stream cannot be downloaded.
"Altyazı ara ve indir" ile film adını ve dili seçip altyazı indirebilirsin. Yazı sesle uyuşmazsa aynı yerden yarım saniye öne al ya da geciktir.|With "Find and download subtitles" you can choose the movie name and language and download subtitles. If they do not match the audio, move them half a second earlier or later in the same place.
Ücretsiz filmler ve resmî platformlar|Free movies and official platforms
Ayarlar'da SEÇ İZLE kutucuğuna bas. Bu bölüm için IPTV aboneliği gerekmez.|Press the PICK & WATCH box in Settings. You do not need an IPTV subscription for it.
"Ücretsiz izle" altındaki filmler SFBETA'da oynar. Bunlar çoğunlukla eski ve yabancı dilde filmlerdir.|Movies under "Watch for free" play inside SFBETA. They are mostly old movies in foreign languages.
Yeni bir film için adını yaz ve bir platform seç. Platform kendi uygulamasında ya da tarayıcıda açılır; bazıları üyelik ister.|For a new movie, type its name and choose a platform. It opens in its own app or in the browser; some need a subscription.
Uygulama dili|App language
Türkçe, İngilizce ya da Almanca|Turkish, English or German
Ana ekranda dünya simgesine bas ya da Ayarlar'ın en üstündeki "Dil / Language" kutucuğunu aç.|Press the globe icon on the home screen or open "Dil / Language" at the top of Settings.
Dili seçince ekranlar hemen değişir. Kanal ve film adları listeden geldiği gibi kalır.|The screens change as soon as you choose a language. Channel and movie names stay as they are in the list.
VPN uygulaması kurma ve açma|Installing and opening a VPN app
Ayarlar > Ücretsiz VPN'i aç ve bir uygulama seç. Kurulu değilse mağaza ya da indirme sayfası açılır.|Open Settings > Free VPN and choose an app. If it is not installed, the store or download page opens.
VPN'i kendi uygulamasında bağla, sonra SFBETA'ya dön. Android'de ekranın üstünde "VPN açık" yazar.|Connect the VPN in its own app, then return to SFBETA. On Android the top of the screen says "VPN is on".
IPTV izlemek için VPN gerekmez. VPN açıkken yayın donar ya da açılmazsa VPN'i kapat.|You do not need a VPN to watch IPTV. If streams freeze or do not open while it is on, turn the VPN off.
Güncellemeden sonra "Neler değişti?" ekranı çıkar. Sonra yeniden okumak için: Ayarlar > Yenilikler.|After an update the "What changed?" screen appears. To read it again: Settings > What's new.
Listene yeni kanal, film ya da dizi eklenince ana ekranda adları görünür. Tamamı için: Ayarlar > Yeni eklenenler.|When new channels, movies or series are added to your list, their names appear on the home screen. For all of them: Settings > Newly added.
"Bu kanal şu an açılamıyor" yazıyor|It says "This channel cannot be opened right now"
Tam ekranda OK'e basınca kanal yeniden denenir. Telefonda ve bilgisayarda "Tekrar dene"ye bas.|In full screen, press OK to try the channel again. On a phone or computer press "Try again".
VPN açıksa kapatıp yeniden dene. Bazı sunucular VPN bağlantılarını kabul etmez.|If a VPN is on, turn it off and try again. Some servers do not accept VPN connections.
Ayarlar yenilendi: seçenekler başlıklar altında kutucuklar hâlinde.|Settings were redesigned: options are now boxes grouped under headings.|Neue Einstellungen: Optionen als Kacheln unter Überschriften.
Etkin|On|An
Genel|General|Allgemein
Listeler ve kanallar|Lists and channels|Listen und Sender
Kullanım, sorun çözme, destek|How to use, fixes, support|Bedienung, Hilfe, Support
IPTV için yeterli mi?|Fast enough for IPTV?|Schnell genug für IPTV?
Uygulamayı kur ve aç|Install and open the app|App installieren und öffnen
Yetişkin kanalları gizler|Hides adult channels|Blendet Erwachsenensender aus
Gizli kanallar görünüyor|Hidden channels are visible|Versteckte Sender sind sichtbar
{n} içerik gizli|{n} items hidden|{n} Inhalte versteckt
Yetişkin kanalları şifreyle gizlenir. En az 4 rakamlı bir şifre belirle.|Adult channels are hidden with a PIN. Set a PIN with at least 4 digits.|Erwachsenensender werden mit einer PIN versteckt. Lege eine PIN mit mindestens 4 Ziffern fest.
Yalnızca sağlayıcın isterse değiştir.|Change this only if your provider asks for it.|Nur ändern, wenn dein Anbieter es verlangt.
İnternetin yavaşsa süreyi uzat.|Increase this if your internet is slow.|Bei langsamem Internet erhöhen.
Oynatma ayarları sıfırlandı.|Playback settings were reset.|Wiedergabe-Einstellungen zurückgesetzt.
Ana ekrandaki büyük IPTV kutusu kaldırıldı; bölümler hemen görünür.|The large IPTV box on the home screen is gone; the sections show right away.|Das große IPTV-Feld auf der Startseite ist weg; die Bereiche sind sofort sichtbar.
Yeni sıra: Canlı TV, Filmler, Diziler, EPG. Rehber bölümünün adı artık EPG.|New order: Live TV, Movies, Series, EPG. The TV guide section is now called EPG.|Neue Reihenfolge: Live-TV, Filme, Serien, EPG. Der Bereich Programm heißt jetzt EPG.
Favoriler ve Listelerim, Canlı TV'yi açınca üstteki sekmelerde; Kaynaklar ve SEÇ İZLE, Ayarlar'da.|Favorites and My lists are in the tabs at the top after you open Live TV; Sources and PICK & WATCH are in Settings.|Favoriten und Meine Listen sind in den Tabs oben, wenn du Live-TV öffnest; Quellen und WÄHL & SCHAU sind in den Einstellungen.
''';
