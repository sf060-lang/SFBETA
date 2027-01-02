/// Arayüz çevirileri. Her satır: Türkçe|İngilizce|Almanca|Fransızca|Arapça|
/// Rusça
///
/// {n} yalnızca sayıya, {} herhangi bir metne uyar; satır sonu \\n ile yazılır.
/// Bir dilde karşılık yoksa İngilizcesi, o da yoksa Türkçesi gösterilir. Yeni dil
/// için satır sonuna bir sütun, l10n.dart'taki listeye de dilin adı eklenir.
const translationTable = r'''
Süresiz|Unlimited|Unbegrenzt|Illimité|غير محدود|Без ограничений
süresi doldu|expired|abgelaufen|expiré|انتهت المدة|срок истёк
{n} gün kaldı|{n} days left|noch {n} Tage|{n} jours restants|متبقٍ {n} يوم|осталось дней: {n}
{n} saat kaldı|{n} hours left|noch {n} Stunden|{n} heures restantes|متبقٍ {n} ساعة|осталось часов: {n}
1 saatten az kaldı|less than 1 hour left|weniger als 1 Stunde|moins d'une heure restante|متبقٍ أقل من ساعة|осталось меньше часа
MPV (yazılım)|MPV (software)|MPV (Software)|MPV (logiciel)|MPV (برمجي)|MPV (программный)
Android oynatıcı|Android player|Android-Player|Lecteur Android|مشغّل أندرويد|Плеер Android
Liste bulunamadı.|List not found.|Liste nicht gefunden.|Liste introuvable.|القائمة غير موجودة.|Список не найден.
Yeniden adlandır|Rename|Umbenennen|Renommer|إعادة تسمية|Переименовать
Listeyi yeniden adlandır|Rename list|Liste umbenennen|Renommer la liste|إعادة تسمية القائمة|Переименовать список
Listeyi sil|Delete list|Liste löschen|Supprimer la liste|حذف القائمة|Удалить список
"{}" silinsin mi?|Delete "{}"?|„{}“ löschen?|Supprimer « {} » ?|حذف "{}"؟|Удалить «{}»?
Kanallar silinmez, yalnızca liste kalkar.|Channels are not deleted, only the list is removed.|Sender bleiben erhalten, nur die Liste wird entfernt.|Les chaînes ne sont pas supprimées, seule la liste est retirée.|لن تُحذف القنوات، ستُزال القائمة فقط.|Каналы не удаляются, удаляется только список.
Vazgeç|Cancel|Abbrechen|Annuler|إلغاء|Отмена
Sil|Delete|Löschen|Supprimer|حذف|Удалить
Liste boş.\nBir kanala uzun basıp "Listeye ekle"yi seçerek ekleyebilirsin.|The list is empty.\nLong-press a channel and choose "Add to list".|Die Liste ist leer.\nHalte einen Sender gedrückt und wähle „Zur Liste hinzufügen“.|La liste est vide.\nAppuyez longuement sur une chaîne et choisissez « Ajouter à la liste ».|القائمة فارغة.\nاضغط مطولًا على قناة واختر "إضافة إلى قائمة".|Список пуст.\nНажмите и удерживайте канал, затем выберите «Добавить в список».
Listeden çıkar|Remove from list|Aus Liste entfernen|Retirer de la liste|إزالة من القائمة|Убрать из списка
Duraklatıldı|Paused|Pausiert|En pause|متوقف مؤقتًا|Пауза
Oynatılıyor|Playing|Wiedergabe|Lecture en cours|قيد التشغيل|Воспроизведение
{} ile açılıyor|Opening with {}|Wird mit {} geöffnet|Ouverture avec {}|جارٍ الفتح باستخدام {}|Открывается через {}
Ses ya da görüntü sorunu varsa Menü ya da kırmızı tuş: {}|If there is an audio or picture problem, Menu or red button: {}|Bei Ton- oder Bildproblemen Menü oder rote Taste: {}|En cas de problème de son ou d'image, touche Menu ou rouge : {}|عند وجود مشكلة في الصوت أو الصورة، زر القائمة أو الزر الأحمر: {}|Если проблема со звуком или изображением, кнопка «Меню» или красная: {}
Şimdi: {}|Now: {}|Jetzt: {}|Maintenant : {}|الآن: {}|Сейчас: {}
Sonra {}: {}|Next at {}: {}|Danach {}: {}|Ensuite à {} : {}|التالي في {}: {}|Далее в {}: {}
Kullanım kılavuzu|User guide|Bedienungsanleitung|Guide d'utilisation|دليل الاستخدام|Руководство
Uygulama|App|App|Application|التطبيق|Приложение
Cihaz|Device|Gerät|Appareil|الجهاز|Устройство
Giriş türü|Login type|Anmeldeart|Type de connexion|نوع تسجيل الدخول|Тип входа
Liste eklenmemiş|No list added|Keine Liste hinzugefügt|Aucune liste ajoutée|لم تُضف قائمة|Список не добавлен
Canlı kanal sayısı|Number of live channels|Anzahl Live-Sender|Nombre de chaînes en direct|عدد القنوات المباشرة|Количество каналов
Oynatıcı|Player|Player|Lecteur|المشغّل|Плеер
Otomatik|Automatic|Automatisch|Automatique|تلقائي|Автоматически
Canlı yayın biçimi|Live stream format|Live-Stream-Format|Format du direct|صيغة البث المباشر|Формат прямого эфира
Bekleme süresi|Timeout|Wartezeit|Délai d'attente|مهلة الانتظار|Время ожидания
{n} saniye|{n} seconds|{n} Sekunden|{n} secondes|{n} ثانية|{n} сек.
Cihaz bilgileri|Device information|Geräteinformationen|Informations sur l'appareil|معلومات الجهاز|Сведения об устройстве
İyi geceler|Good night|Gute Nacht|Bonne nuit|طابت ليلتك|Доброй ночи
Günaydın|Good morning|Guten Morgen|Bonjour|صباح الخير|Доброе утро
İyi günler|Good afternoon|Guten Tag|Bon après-midi|طاب يومك|Добрый день
İyi akşamlar|Good evening|Guten Abend|Bonsoir|مساء الخير|Добрый вечер
Canlı TV|Live TV|Live-TV|TV en direct|البث المباشر|Прямой эфир
{n} kanal|{n} channels|{n} Sender|{n} chaînes|{n} قناة|Каналов: {n}
Şimdi ve sonra|Now and next|Jetzt und danach|En ce moment et ensuite|الآن والتالي|Сейчас и далее
Yayın akışı|Schedule|Programmübersicht|Programme|جدول البرامج|Программа передач
Filmler|Movies|Filme|Films|الأفلام|Фильмы
{n} film|{n} movies|{n} Filme|{n} films|{n} فيلم|Фильмов: {n}
Diziler|Series|Serien|Séries|المسلسلات|Сериалы
{n} dizi|{n} series|{n} Serien|{n} séries|{n} مسلسل|Сериалов: {n}
Favoriler|Favorites|Favoriten|Favoris|المفضلة|Избранное
{n} içerik|{n} items|{n} Inhalte|{n} éléments|{n} عنصر|Элементов: {n}
Listelerim|My lists|Meine Listen|Mes listes|قوائمي|Мои списки
{n} liste|{n} lists|{n} Listen|{n} listes|{n} قائمة|Списков: {n}
Kaynaklar|Sources|Quellen|Sources|المصادر|Источники
{n} kaynak|{n} sources|{n} Quellen|{n} sources|{n} مصدر|Источников: {n}
Ayarlar|Settings|Einstellungen|Paramètres|الإعدادات|Настройки
Kilit, güncelleme, oynatma|Lock, updates, playback|Sperre, Updates, Wiedergabe|Verrouillage, mises à jour, lecture|القفل والتحديثات والتشغيل|Блокировка, обновления, плеер
{}: IPTV süresi doldu|{}: IPTV subscription expired|{}: IPTV-Abo abgelaufen|{} : abonnement IPTV expiré|{}: انتهى اشتراك IPTV|{}: подписка IPTV истекла
{}: IPTV süresi bitiyor, {}|{}: IPTV subscription is ending, {}|{}: IPTV-Abo endet bald, {}|{} : l'abonnement IPTV se termine, {}|{}: اشتراك IPTV على وشك الانتهاء، {}|{}: подписка IPTV заканчивается, {}
Bitiş: {}|Ends: {}|Ende: {}|Fin : {}|ينتهي: {}|Окончание: {}
{}, hoş geldin!|{}, welcome!|{}, willkommen!|{}, bienvenue !|{}، أهلًا بك!|{}, добро пожаловать!
Ara|Search|Suchen|Rechercher|بحث|Поиск
Başlamak için kendi IPTV listeni ekle.|Add your own IPTV list to get started.|Füge deine IPTV-Liste hinzu, um zu starten.|Ajoutez votre propre liste IPTV pour commencer.|أضف قائمة IPTV الخاصة بك للبدء.|Чтобы начать, добавьте свой список IPTV.
Kanallar yükleniyor...|Loading channels...|Sender werden geladen...|Chargement des chaînes...|جارٍ تحميل القنوات...|Загрузка каналов...
{n} canlı kanal|{n} live channels|{n} Live-Sender|{n} chaînes en direct|{n} قناة مباشرة|Каналов в эфире: {n}
Liste güncelleniyor...|Updating list...|Liste wird aktualisiert...|Mise à jour de la liste...|جارٍ تحديث القائمة...|Обновление списка...
Son güncelleme: {}|Last updated: {}|Zuletzt aktualisiert: {}|Dernière mise à jour : {}|آخر تحديث: {}|Последнее обновление: {}
Liste ekle|Add list|Liste hinzufügen|Ajouter une liste|إضافة قائمة|Добавить плейлист
Yeni sürüm hazır: {}|New version ready: {}|Neue Version verfügbar: {}|Nouvelle version disponible : {}|إصدار جديد متاح: {}|Доступна новая версия: {}
Yüklü sürüm: {}|Installed version: {}|Installierte Version: {}|Version installée : {}|الإصدار المثبّت: {}|Установлена версия: {}
Güncelle|Update|Aktualisieren|Mettre à jour|تحديث|Обновить
bugün {}|today {}|heute {}|aujourd'hui {}|اليوم {}|сегодня {}
IPTV bitiş: {}|IPTV ends: {}|IPTV-Ende: {}|Fin IPTV : {}|انتهاء IPTV: {}|IPTV до: {}
Gizli kanalları kilitle|Lock hidden channels|Versteckte Sender sperren|Verrouiller les chaînes masquées|قفل القنوات المخفية|Заблокировать скрытые каналы
Kilidi aç|Unlock|Entsperren|Déverrouiller|إلغاء القفل|Разблокировать
Canlı TV ({n})|Live TV ({n})|Live-TV ({n})|TV en direct ({n})|البث المباشر ({n})|Прямой эфир ({n})
Filmler ({n})|Movies ({n})|Filme ({n})|Films ({n})|الأفلام ({n})|Фильмы ({n})
Diziler ({n})|Series ({n})|Serien ({n})|Séries ({n})|المسلسلات ({n})|Сериалы ({n})
Favoriler ({n})|Favorites ({n})|Favoriten ({n})|Favoris ({n})|المفضلة ({n})|Избранное ({n})
Listelerim ({n})|My lists ({n})|Meine Listen ({n})|Mes listes ({n})|قوائمي ({n})|Мои списки ({n})
Liste yükleniyor...|Loading list...|Liste wird geladen...|Chargement de la liste...|جارٍ تحميل القائمة...|Загрузка списка...
Liste açılamadı: {}|Could not open the list: {}|Liste konnte nicht geöffnet werden: {}|Impossible d'ouvrir la liste : {}|تعذّر فتح القائمة: {}|Не удалось открыть список: {}
Tekrar dene|Try again|Erneut versuchen|Réessayer|إعادة المحاولة|Повторить
Yetişkin grubu işaretini kaldır|Unmark as adult group|Markierung als Erwachsenengruppe entfernen|Retirer la marque « groupe adulte »|إلغاء تحديدها كمجموعة للبالغين|Снять отметку «для взрослых»
Yetişkin grubu olarak işaretle|Mark as adult group|Als Erwachsenengruppe markieren|Marquer comme groupe adulte|تحديدها كمجموعة للبالغين|Отметить как группу для взрослых
Kilit açıkken bu grup gizlenir.|This group is hidden while the lock is on.|Diese Gruppe ist bei aktiver Sperre versteckt.|Ce groupe est masqué quand le verrouillage est actif.|تُخفى هذه المجموعة عند تفعيل القفل.|Группа скрыта, пока включена блокировка.
Gizlemek için Ayarlar'dan bir şifre belirle.|Set a PIN in Settings to hide it.|Lege in den Einstellungen eine PIN fest, um sie zu verstecken.|Définissez un code dans les Paramètres pour le masquer.|لإخفائها عيّن رمزًا سريًا من الإعدادات.|Чтобы скрыть её, задайте PIN-код в настройках.
Bu listede içerik yok.|This list has no content.|Diese Liste ist leer.|Cette liste est vide.|لا يوجد محتوى في هذه القائمة.|В этом списке ничего нет.
Tümü|All|Alle|Tout|الكل|Все
Gruplar|Groups|Gruppen|Groupes|المجموعات|Группы
Burada içerik yok.|Nothing here.|Hier ist nichts.|Rien ici.|لا يوجد محتوى هنا.|Здесь ничего нет.
Henüz favorin yok.\nKanalın yanındaki yıldıza dokunarak ekleyebilirsin.|No favorites yet.\nTap the star next to a channel to add it.|Noch keine Favoriten.\nTippe auf den Stern neben einem Sender.|Aucun favori pour l'instant.\nTouchez l'étoile à côté d'une chaîne pour l'ajouter.|لا توجد مفضلات بعد.\nالمس النجمة بجانب القناة لإضافتها.|Избранного пока нет.\nНажмите на звезду рядом с каналом, чтобы добавить его.
Yeni liste oluştur|Create new list|Neue Liste erstellen|Créer une liste|إنشاء قائمة جديدة|Создать список
Kendi kanal listelerini oluştur.\nBir kanala uzun basıp "Listeye ekle"yi seçerek doldurabilirsin.|Create your own channel lists.\nLong-press a channel and choose "Add to list".|Erstelle eigene Senderlisten.\nHalte einen Sender gedrückt und wähle „Zur Liste hinzufügen“.|Créez vos propres listes de chaînes.\nAppuyez longuement sur une chaîne et choisissez « Ajouter à la liste ».|أنشئ قوائم القنوات الخاصة بك.\nاضغط مطولًا على قناة واختر "إضافة إلى قائمة".|Создавайте свои списки каналов.\nНажмите и удерживайте канал, затем выберите «Добавить в список».
Yalnızca rehberi olan kanallar|Only channels with a guide|Nur Sender mit Programm|Seulement les chaînes avec guide|القنوات التي لها دليل فقط|Только каналы с программой
Yayın rehberi yükleniyor...|Loading TV guide...|Programm wird geladen...|Chargement du guide TV...|جارٍ تحميل دليل البرامج...|Загрузка телепрограммы...
Bu liste için rehber bulunamadı.\nAyarlar'dan bir XMLTV rehber bağlantısı ekleyebilir ya da kanala uzun basıp yayın akışına bakabilirsin.|No guide found for this list.\nYou can add an XMLTV guide link in Settings, or long-press a channel to see its schedule.|Kein Programm für diese Liste gefunden.\nDu kannst in den Einstellungen einen XMLTV-Link hinzufügen oder einen Sender gedrückt halten.|Aucun guide trouvé pour cette liste.\nVous pouvez ajouter un lien XMLTV dans les Paramètres, ou appuyer longuement sur une chaîne pour voir son programme.|لم يُعثر على دليل لهذه القائمة.\nيمكنك إضافة رابط XMLTV من الإعدادات، أو الضغط مطولًا على قناة لعرض جدول برامجها.|Для этого списка программа не найдена.\nДобавьте ссылку XMLTV в настройках или удерживайте канал, чтобы открыть его программу.
Rehber kapalı. Ayarlar'dan açabilirsin.|The guide is off. You can turn it on in Settings.|Das Programm ist aus. Du kannst es in den Einstellungen einschalten.|Le guide est désactivé. Vous pouvez l'activer dans les Paramètres.|الدليل متوقف. يمكنك تفعيله من الإعدادات.|Программа отключена. Включить её можно в настройках.
Bu grupta rehberi olan kanal yok.|No channel in this group has a guide.|Kein Sender in dieser Gruppe hat ein Programm.|Aucune chaîne de ce groupe n'a de guide.|لا توجد قناة لها دليل في هذه المجموعة.|В этой группе нет каналов с программой.
Rehber bilgisi yok|No guide information|Keine Programminfo|Pas d'information de programme|لا توجد معلومات عن البرامج|Нет данных о программе
ŞİMDİ|NOW|JETZT|EN COURS|الآن|СЕЙЧАС
Kanal, film ya da dizi ara|Search channels, movies or series|Sender, Filme oder Serien suchen|Rechercher chaînes, films ou séries|ابحث عن قناة أو فيلم أو مسلسل|Поиск каналов, фильмов и сериалов
Aramak için yazmaya başla.|Start typing to search.|Tippe, um zu suchen.|Commencez à écrire pour rechercher.|ابدأ الكتابة للبحث.|Начните вводить текст для поиска.
Sonuç bulunamadı.|No results.|Keine Ergebnisse.|Aucun résultat.|لا توجد نتائج.|Ничего не найдено.
Bölümler alınamadı: {}|Could not load episodes: {}|Folgen konnten nicht geladen werden: {}|Impossible de charger les épisodes : {}|تعذّر تحميل الحلقات: {}|Не удалось загрузить серии: {}
Bölüm bulunamadı.|No episodes found.|Keine Folgen gefunden.|Aucun épisode trouvé.|لم يُعثر على حلقات.|Серии не найдены.
{n}. Sezon|Season {n}|Staffel {n}|Saison {n}|الموسم {n}|Сезон {n}
En son sürümü kullanıyorsun.|You have the latest version.|Du hast die neueste Version.|Vous avez la dernière version.|لديك أحدث إصدار.|У вас последняя версия.
Yardım|Help|Hilfe|Aide|المساعدة|Помощь
Nasıl kullanılır, sorunlar nasıl çözülür, ne zaman destek istenir?|How to use the app, fix problems and when to ask for support|Bedienung, Problemlösung und wann du Support brauchst|Utilisation, résolution des problèmes et quand demander de l'aide|طريقة الاستخدام وحل المشكلات ومتى تطلب الدعم|Как пользоваться, решать проблемы и когда обращаться в поддержку
Uygulama sürümü|App version|App-Version|Version de l'application|إصدار التطبيق|Версия приложения
Yeni sürüm denetleniyor...|Checking for a new version...|Suche nach neuer Version...|Recherche d'une nouvelle version...|جارٍ البحث عن إصدار جديد...|Проверка новой версии...
Denetlenemedi: {}|Could not check: {}|Prüfung fehlgeschlagen: {}|Vérification impossible : {}|تعذّر التحقق: {}|Не удалось проверить: {}
Güncellemeleri buradan denetleyebilirsin.|You can check for updates here.|Hier kannst du nach Updates suchen.|Vous pouvez vérifier les mises à jour ici.|يمكنك التحقق من التحديثات هنا.|Здесь можно проверить обновления.
Denetle|Check|Prüfen|Vérifier|تحقق|Проверить
Açılışta yeni sürümü denetle|Check for new versions at startup|Beim Start nach Updates suchen|Vérifier les nouvelles versions au démarrage|التحقق من الإصدار الجديد عند التشغيل|Проверять обновления при запуске
IPTV kaynakları|IPTV sources|IPTV-Quellen|Sources IPTV|مصادر IPTV|Источники IPTV
{n} kayıtlı liste|{n} saved lists|{n} gespeicherte Listen|{n} listes enregistrées|{n} قائمة محفوظة|Сохранено списков: {n}
Etkin: {}|Active: {}|Aktiv: {}|Active : {}|النشطة: {}|Активен: {}
Yeni liste ekle|Add new list|Neue Liste hinzufügen|Ajouter une nouvelle liste|إضافة قائمة جديدة|Добавить новый плейлист
Kanal güncelleme|Channel updates|Sender-Aktualisierung|Mise à jour des chaînes|تحديث القنوات|Обновление каналов
Kanalları 24 saatte bir güncelle|Update channels every 24 hours|Sender alle 24 Stunden aktualisieren|Mettre à jour les chaînes toutes les 24 heures|تحديث القنوات كل 24 ساعة|Обновлять каналы каждые 24 часа
Uygulama açılırken liste 24 saatten eskiyse yeni kanallar indirilir.|If the list is older than 24 hours when the app opens, new channels are downloaded.|Ist die Liste beim Start älter als 24 Stunden, werden neue Sender geladen.|Si la liste a plus de 24 heures à l'ouverture, les nouvelles chaînes sont téléchargées.|إذا مضى على القائمة أكثر من 24 ساعة عند فتح التطبيق، تُنزَّل القنوات الجديدة.|Если при запуске списку больше 24 часов, загружаются новые каналы.
Son güncelleme|Last update|Letzte Aktualisierung|Dernière mise à jour|آخر تحديث|Последнее обновление
Henüz yok|Not yet|Noch keine|Pas encore|ليس بعد|Ещё не было
Şimdi güncelle|Update now|Jetzt aktualisieren|Mettre à jour maintenant|التحديث الآن|Обновить сейчас
İnternet|Internet|Internet|Internet|الإنترنت|Интернет
İnternet hız testi|Internet speed test|Internet-Geschwindigkeitstest|Test de vitesse Internet|اختبار سرعة الإنترنت|Тест скорости интернета
Gecikme, indirme ve yükleme hızını ölç; IPTV için yeterli mi gör.|Measure latency, download and upload speed; see if it is enough for IPTV.|Miss Latenz, Download und Upload und sieh, ob es für IPTV reicht.|Mesurez la latence et les débits ; voyez s'ils suffisent pour l'IPTV.|قِس زمن الاستجابة وسرعة التنزيل والرفع، واعرف إن كانت كافية لـ IPTV.|Измерьте задержку и скорость и узнайте, хватает ли их для IPTV.
Yetişkin içerik kilidi|Adult content lock|Sperre für Erwachseneninhalte|Verrouillage du contenu adulte|قفل محتوى البالغين|Блокировка контента для взрослых
Hava durumu|Weather|Wetter|Météo|الطقس|Погода
Hava durumu konumu|Weather location|Wetter-Standort|Lieu pour la météo|موقع الطقس|Место для погоды
Konum bulunuyor...|Finding location...|Standort wird gesucht...|Recherche du lieu...|جارٍ تحديد الموقع...|Определение места...
Belirlenmedi|Not set|Nicht festgelegt|Non défini|غير محدد|Не задано
Konumu kaldır|Remove location|Standort entfernen|Supprimer le lieu|إزالة الموقع|Удалить место
Ana sayfada hava durumu gösterilmez.|Weather is not shown on the home page.|Das Wetter wird nicht auf der Startseite angezeigt.|La météo n'est pas affichée sur l'accueil.|لن يظهر الطقس في الصفحة الرئيسية.|Погода не показывается на главном экране.
Oynatma|Playback|Wiedergabe|Lecture|التشغيل|Воспроизведение
Oynatıcı motoru|Player engine|Player-Engine|Moteur de lecture|محرّك التشغيل|Движок плеера
İlk denenecek oynatıcıyı seç. Yayın açılmazsa sıradaki oynatıcı kendiliğinden denenir. Otomatik çoğu kanal için uygundur.|Choose the player to try first. If a stream does not open, the next player is tried automatically. Automatic suits most channels.|Wähle den Player, der zuerst versucht wird. Öffnet ein Stream nicht, wird automatisch der nächste versucht. Automatisch passt für die meisten Sender.|Choisissez le lecteur à essayer en premier. Si un flux ne s'ouvre pas, le suivant est essayé automatiquement. « Automatique » convient à la plupart des chaînes.|اختر المشغّل الذي يُجرَّب أولًا. إذا لم يُفتح البث يُجرَّب التالي تلقائيًا. الوضع التلقائي يناسب معظم القنوات.|Выберите плеер, который пробуется первым. Если поток не открылся, автоматически пробуется следующий. Для большинства каналов подходит «Автоматически».
Canlı yayın biçimi (Xtream)|Live stream format (Xtream)|Live-Stream-Format (Xtream)|Format du direct (Xtream)|صيغة البث المباشر (Xtream)|Формат прямого эфира (Xtream)
Kanallar açılmıyorsa diğer biçimi dene. TS çoğu sunucuda çalışır.|If channels do not open, try the other format. TS works on most servers.|Wenn Sender nicht öffnen, versuche das andere Format. TS funktioniert meistens.|Si les chaînes ne s'ouvrent pas, essayez l'autre format. TS fonctionne sur la plupart des serveurs.|إذا لم تُفتح القنوات فجرّب الصيغة الأخرى. تعمل TS على معظم الخوادم.|Если каналы не открываются, попробуйте другой формат. TS работает на большинстве серверов.
Açılmazsa diğer biçimi otomatik dene|Try the other format automatically if it fails|Bei Fehler automatisch anderes Format versuchen|Essayer automatiquement l'autre format en cas d'échec|تجربة الصيغة الأخرى تلقائيًا عند الفشل|При ошибке автоматически пробовать другой формат
Oynatıcı kimliği (User-Agent)|Player identity (User-Agent)|Player-Kennung (User-Agent)|Identité du lecteur (User-Agent)|هوية المشغّل (User-Agent)|Идентификатор плеера (User-Agent)
Özel|Custom|Eigene|Personnalisé|مخصص|Своё значение
Sağlayıcının verdiği değer|Value given by your provider|Wert von deinem Anbieter|Valeur fournie par votre fournisseur|القيمة التي يعطيها مزوّدك|Значение от вашего провайдера
Bağlantı bekleme süresi|Connection timeout|Verbindungs-Wartezeit|Délai de connexion|مهلة الاتصال|Время ожидания соединения
{n} sn|{n} s|{n} Sek.|{n} s|{n} ث|{n} с
Yayın rehberi|TV guide|Programmübersicht|Guide TV|دليل البرامج|Телепрограмма
Rehberi otomatik yükle|Load the guide automatically|Programm automatisch laden|Charger le guide automatiquement|تحميل الدليل تلقائيًا|Загружать программу автоматически
Büyük rehberler yavaş cihazlarda gecikebilir|Large guides may be slow on weak devices|Große Programme können auf schwachen Geräten langsam sein|Les gros guides peuvent être lents sur les appareils modestes|قد تكون الأدلة الكبيرة بطيئة على الأجهزة الضعيفة|Большая программа может грузиться медленно на слабых устройствах
Diğer|Other|Weitere|Autre|أخرى|Другое
Favorileri temizle|Clear favorites|Favoriten löschen|Effacer les favoris|مسح المفضلة|Очистить избранное
Favoriler silinsin mi?|Delete all favorites?|Alle Favoriten löschen?|Supprimer tous les favoris ?|حذف كل المفضلة؟|Удалить всё избранное?
Oynatma ayarlarını sıfırla|Reset playback settings|Wiedergabe-Einstellungen zurücksetzen|Réinitialiser les réglages de lecture|إعادة ضبط إعدادات التشغيل|Сбросить настройки воспроизведения
Kendi IPTV listeni oynatır. Uygulamada kanal ya da yayın yoktur.|Plays your own IPTV list. The app contains no channels or streams.|Spielt deine eigene IPTV-Liste. Die App enthält keine Sender oder Streams.|Lit votre propre liste IPTV. L'application ne contient ni chaînes ni flux.|يشغّل قائمة IPTV الخاصة بك. لا يحتوي التطبيق على قنوات أو بث.|Воспроизводит ваш список IPTV. В приложении нет каналов и трансляций.
Hakkında|About|Über|À propos|حول|О приложении
Şifre belirle|Set a PIN|PIN festlegen|Définir un code|تعيين رمز سري|Задать PIN-код
Yetişkin kanalları şifreyle gizlenir. Adında XXX, +18, Adult gibi ifadeler olan gruplar kendiliğinden bulunur.|Adult channels are hidden with a PIN. Groups with names like XXX, +18 or Adult are found automatically.|Erwachsenensender werden per PIN versteckt. Gruppen mit Namen wie XXX, +18 oder Adult werden automatisch erkannt.|Les chaînes adultes sont masquées par un code. Les groupes nommés XXX, +18 ou Adult sont détectés automatiquement.|تُخفى قنوات البالغين برمز سري. تُكتشف تلقائيًا المجموعات التي تحمل أسماء مثل XXX أو +18 أو Adult.|Каналы для взрослых скрываются PIN-кодом. Группы с названиями вроде XXX, +18 или Adult находятся автоматически.
Yeni şifre|New PIN|Neue PIN|Nouveau code|رمز جديد|Новый PIN-код
En az 4 rakamlı bir şifre belirle.|Choose a PIN with at least 4 digits.|Wähle eine PIN mit mindestens 4 Ziffern.|Choisissez un code d'au moins 4 chiffres.|اختر رمزًا من 4 أرقام على الأقل.|Задайте PIN-код не короче 4 цифр.
Kilit açıldı: yetişkin kanallar artık gizli.|Lock is on: adult channels are now hidden.|Sperre aktiv: Erwachsenensender sind jetzt versteckt.|Verrouillage actif : les chaînes adultes sont masquées.|القفل مفعّل: قنوات البالغين مخفية الآن.|Блокировка включена: каналы для взрослых скрыты.
Kilit geçici olarak açık|Temporarily unlocked|Vorübergehend entsperrt|Déverrouillé temporairement|القفل مفتوح مؤقتًا|Временно разблокировано
Kilit açık: {n} içerik gizli|Lock is on: {n} items hidden|Sperre aktiv: {n} Inhalte versteckt|Verrouillage actif : {n} éléments masqués|القفل مفعّل: {n} عنصر مخفي|Блокировка включена: скрыто элементов {n}
Gizli kanallar görünüyor. Uygulama kapanınca yeniden kilitlenir.|Hidden channels are visible. They lock again when the app closes.|Versteckte Sender sind sichtbar. Beim Schließen der App werden sie wieder gesperrt.|Les chaînes masquées sont visibles. Elles se verrouillent de nouveau à la fermeture.|القنوات المخفية ظاهرة. ستُقفل مجددًا عند إغلاق التطبيق.|Скрытые каналы видны. После закрытия приложения они снова блокируются.
Görmek için IPTV ekranındaki kilit simgesine dokun.|To see them, tap the lock icon on the IPTV screen.|Tippe zum Anzeigen auf das Schloss im IPTV-Bildschirm.|Pour les voir, touchez le cadenas sur l'écran IPTV.|لعرضها المس رمز القفل في شاشة IPTV.|Чтобы увидеть их, нажмите на замок на экране IPTV.
Kilitle|Lock|Sperren|Verrouiller|قفل|Заблокировать
Gizlenen grupları seç|Choose hidden groups|Versteckte Gruppen wählen|Choisir les groupes masqués|اختيار المجموعات المخفية|Выбрать скрытые группы
Hangi grupların gizleneceğini elle değiştir|Change by hand which groups are hidden|Selbst festlegen, welche Gruppen versteckt werden|Modifier manuellement les groupes masqués|تغيير المجموعات المخفية يدويًا|Вручную изменить скрываемые группы
Şifreyi değiştir|Change PIN|PIN ändern|Changer le code|تغيير الرمز|Изменить PIN-код
Mevcut şifre|Current PIN|Aktuelle PIN|Code actuel|الرمز الحالي|Текущий PIN-код
Şifre yanlış.|Wrong PIN.|Falsche PIN.|Code incorrect.|الرمز غير صحيح.|Неверный PIN-код.
Şifre değiştirildi.|PIN changed.|PIN geändert.|Code modifié.|تم تغيير الرمز.|PIN-код изменён.
Kilidi kaldır|Remove lock|Sperre entfernen|Supprimer le verrouillage|إزالة القفل|Снять блокировку
Tüm kanallar herkese görünür|All channels are visible to everyone|Alle Sender sind für jeden sichtbar|Toutes les chaînes sont visibles par tous|كل القنوات ظاهرة للجميع|Все каналы видны всем
Kilit kaldırıldı.|Lock removed.|Sperre entfernt.|Verrouillage supprimé.|أُزيل القفل.|Блокировка снята.
Gizlenen gruplar|Hidden groups|Versteckte Gruppen|Groupes masqués|المجموعات المخفية|Скрытые группы
İşaretli gruplar şifre girilmeden görünmez. Adı yetişkin içeriği andıran gruplar kendiliğinden işaretlenir.|Checked groups are not shown without the PIN. Groups whose names suggest adult content are checked automatically.|Markierte Gruppen sind ohne PIN nicht sichtbar. Gruppen, deren Namen auf Erwachseneninhalte hindeuten, werden automatisch markiert.|Les groupes cochés ne s'affichent pas sans le code. Ceux dont le nom évoque du contenu adulte sont cochés automatiquement.|لا تظهر المجموعات المحددة دون الرمز. تُحدَّد تلقائيًا المجموعات التي يوحي اسمها بمحتوى للبالغين.|Отмеченные группы не видны без PIN-кода. Группы с названиями, похожими на контент для взрослых, отмечаются автоматически.
Kaynak ekle|Add source|Quelle hinzufügen|Ajouter une source|إضافة مصدر|Добавить источник
M3U listesi|M3U list|M3U-Liste|Liste M3U|قائمة M3U|Список M3U
Kaynak silinsin mi?|Delete this source?|Quelle löschen?|Supprimer cette source ?|حذف هذا المصدر؟|Удалить этот источник?
Giriş türünü seç|Choose login type|Anmeldeart wählen|Choisissez le type de connexion|اختر نوع تسجيل الدخول|Выберите тип входа
Kullanıcı adın ve parolanla giriş yap.|Log in with your user name and password.|Melde dich mit Benutzername und Passwort an.|Connectez-vous avec votre nom d'utilisateur et votre mot de passe.|سجّل الدخول باسم المستخدم وكلمة المرور.|Войдите с именем пользователя и паролем.
Başka liste ya da sunucu|Another list or server|Andere Liste oder anderer Server|Autre liste ou serveur|قائمة أو خادم آخر|Другой список или сервер
Kendi M3U bağlantını, dosyanı ya da Xtream bilgilerini gir.|Enter your own M3U link, file or Xtream details.|Gib deinen M3U-Link, eine Datei oder Xtream-Daten ein.|Saisissez votre lien M3U, votre fichier ou vos données Xtream.|أدخل رابط M3U أو ملفك أو بيانات Xtream.|Укажите ссылку M3U, файл или данные Xtream.
IPTV listem|My IPTV list|Meine IPTV-Liste|Ma liste IPTV|قائمة IPTV الخاصة بي|Мой список IPTV
M3U dosyası seç|Choose M3U file|M3U-Datei wählen|Choisir un fichier M3U|اختيار ملف M3U|Выбрать файл M3U
Giriş yapılamadı|Could not log in|Anmeldung fehlgeschlagen|Connexion impossible|تعذّر تسجيل الدخول|Не удалось войти
Eklenemedi|Could not add|Hinzufügen fehlgeschlagen|Ajout impossible|تعذّرت الإضافة|Не удалось добавить
Bu alan gerekli|This field is required|Dieses Feld ist erforderlich|Ce champ est obligatoire|هذا الحقل مطلوب|Обязательное поле
Parola|Password|Passwort|Mot de passe|كلمة المرور|Пароль
Şifre|Password|Passwort|Mot de passe|كلمة المرور|Пароль
Liste adı|List name|Listenname|Nom de la liste|اسم القائمة|Название списка
M3U bağlantısı ya da dosya|M3U link or file|M3U-Link oder Datei|Lien ou fichier M3U|رابط أو ملف M3U|Ссылка или файл M3U
Dosya seç|Choose file|Datei wählen|Choisir un fichier|اختيار ملف|Выбрать файл
Sunucu adresi|Server address|Serveradresse|Adresse du serveur|عنوان الخادم|Адрес сервера
Kullanıcı adı|User name|Benutzername|Nom d'utilisateur|اسم المستخدم|Имя пользователя
Yayın rehberi (XMLTV) bağlantısı – isteğe bağlı|TV guide (XMLTV) link – optional|Programm-Link (XMLTV) – optional|Lien du guide TV (XMLTV) – facultatif|رابط دليل البرامج (XMLTV) – اختياري|Ссылка на телепрограмму (XMLTV) – необязательно
Boş bırakırsan listedeki ya da sunucudaki rehber kullanılır.|If left empty, the guide from the list or server is used.|Leer lassen, um das Programm der Liste oder des Servers zu nutzen.|Si vide, le guide de la liste ou du serveur est utilisé.|إذا تُرك فارغًا يُستخدم دليل القائمة أو الخادم.|Если оставить пустым, используется программа из списка или с сервера.
Giriş yap|Log in|Anmelden|Se connecter|تسجيل الدخول|Войти
Kaydet ve aç|Save and open|Speichern und öffnen|Enregistrer et ouvrir|حفظ وفتح|Сохранить и открыть
Bilgilerin yalnızca bu cihazda, şifreli olarak saklanır.|Your details are stored encrypted, only on this device.|Deine Daten werden verschlüsselt und nur auf diesem Gerät gespeichert.|Vos données sont chiffrées et enregistrées uniquement sur cet appareil.|تُحفظ بياناتك مشفّرة على هذا الجهاز فقط.|Ваши данные хранятся в зашифрованном виде только на этом устройстве.
Test tamamlanamadı. Tekrar dene.|The test could not finish. Try again.|Test nicht abgeschlossen. Versuche es erneut.|Le test n'a pas pu se terminer. Réessayez.|لم يكتمل الاختبار. حاول مجددًا.|Тест не завершён. Попробуйте ещё раз.
Test durduruldu.|Test stopped.|Test gestoppt.|Test arrêté.|أُوقف الاختبار.|Тест остановлен.
Gecikme ölçülüyor...|Measuring latency...|Latenz wird gemessen...|Mesure de la latence...|جارٍ قياس زمن الاستجابة...|Измерение задержки...
İndirme hızı ölçülüyor...|Measuring download speed...|Download wird gemessen...|Mesure du téléchargement...|جارٍ قياس سرعة التنزيل...|Измерение скорости загрузки...
Yükleme hızı ölçülüyor...|Measuring upload speed...|Upload wird gemessen...|Mesure de l'envoi...|جارٍ قياس سرعة الرفع...|Измерение скорости отдачи...
Test tamamlandı|Test finished|Test abgeschlossen|Test terminé|اكتمل الاختبار|Тест завершён
Bağlantının IPTV için ne kadar uygun olduğunu öğren.|Find out how well your connection suits IPTV.|Finde heraus, wie gut deine Verbindung für IPTV ist.|Découvrez si votre connexion convient à l'IPTV.|اعرف مدى ملاءمة اتصالك لـ IPTV.|Узнайте, подходит ли ваше соединение для IPTV.
Gecikme|Latency|Latenz|Latence|زمن الاستجابة|Задержка
İndirme|Download|Download|Téléchargement|التنزيل|Загрузка
Yükleme|Upload|Upload|Envoi|الرفع|Отдача
ölçülemedi|not measured|nicht gemessen|non mesuré|لم يُقَس|не измерено
Durdur|Stop|Stoppen|Arrêter|إيقاف|Остановить
Testi başlat|Start test|Test starten|Lancer le test|بدء الاختبار|Начать тест
Yeniden test et|Test again|Erneut testen|Refaire le test|إعادة الاختبار|Повторить тест
Ölçüm Cloudflare hız sunucularıyla yapılır; IPTV sağlayıcının sunucusunun hızı farklı olabilir.|Measured with Cloudflare speed servers; your IPTV provider's server may be faster or slower.|Gemessen mit Cloudflare-Servern; der Server deines IPTV-Anbieters kann abweichen.|Mesuré avec les serveurs Cloudflare ; le serveur de votre fournisseur IPTV peut avoir une vitesse différente.|يُقاس عبر خوادم Cloudflare، وقد تختلف سرعة خادم مزوّد IPTV لديك.|Измеряется через серверы Cloudflare; скорость сервера вашего провайдера IPTV может отличаться.
Altyazı alınamadı. Biraz sonra yeniden dene.|Could not get subtitles. Try again a little later.|Untertitel nicht verfügbar. Versuche es später erneut.|Sous-titres indisponibles. Réessayez un peu plus tard.|تعذّر الحصول على الترجمة. حاول بعد قليل.|Не удалось получить субтитры. Попробуйте чуть позже.
Film ya da dizi adı|Movie or series name|Film- oder Serienname|Nom du film ou de la série|اسم الفيلم أو المسلسل|Название фильма или сериала
Sonuç çıkmazsa özgün adını yaz|If nothing is found, type the original title|Wenn nichts gefunden wird, Originaltitel eingeben|Sans résultat, saisissez le titre original|إذا لم تظهر نتيجة فاكتب الاسم الأصلي|Если ничего не найдено, введите оригинальное название
Dil: {}|Language: {}|Sprache: {}|Langue : {}|اللغة: {}|Язык: {}
Bu dilde altyazı bulunamadı. Başka bir dil dene ya da filmin özgün adını yaz.|No subtitles found in this language. Try another language or type the original title.|Keine Untertitel in dieser Sprache. Versuche eine andere Sprache oder den Originaltitel.|Aucun sous-titre dans cette langue. Essayez une autre langue ou le titre original.|لا توجد ترجمة بهذه اللغة. جرّب لغة أخرى أو اكتب الاسم الأصلي.|На этом языке субтитров нет. Попробуйте другой язык или оригинальное название.
Adsız altyazı|Untitled subtitle|Untertitel ohne Namen|Sous-titre sans nom|ترجمة بلا اسم|Субтитры без названия
{n} indirme|{n} downloads|{n} Downloads|{n} téléchargements|{n} تنزيل|Загрузок: {n}
Altyazılar OpenSubtitles.com'dan gelir.|Subtitles come from OpenSubtitles.com.|Untertitel stammen von OpenSubtitles.com.|Les sous-titres proviennent d'OpenSubtitles.com.|الترجمات من OpenSubtitles.com.|Субтитры предоставлены OpenSubtitles.com.
Dil seç|Choose language|Sprache wählen|Choisir la langue|اختيار اللغة|Выбрать язык
Dil ara|Search language|Sprache suchen|Rechercher une langue|بحث عن لغة|Поиск языка
Cihazda konum hizmeti kapalı. Şehrini elle seçebilirsin.|Location is turned off on this device. You can choose your city by hand.|Der Standort ist ausgeschaltet. Du kannst deine Stadt selbst wählen.|La localisation est désactivée sur cet appareil. Vous pouvez choisir votre ville.|خدمة الموقع متوقفة على هذا الجهاز. يمكنك اختيار مدينتك يدويًا.|Геолокация на устройстве выключена. Вы можете выбрать город вручную.
Konum izni verilmedi. Şehrini elle seçebilirsin.|Location permission was denied. You can choose your city by hand.|Standortzugriff abgelehnt. Du kannst deine Stadt selbst wählen.|Accès à la localisation refusé. Vous pouvez choisir votre ville.|لم يُمنح إذن الموقع. يمكنك اختيار مدينتك يدويًا.|Доступ к геолокации не предоставлен. Вы можете выбрать город вручную.
Konum bulunamadı. Şehrini elle seçebilirsin.|Location not found. You can choose your city by hand.|Standort nicht gefunden. Du kannst deine Stadt selbst wählen.|Lieu introuvable. Vous pouvez choisir votre ville.|لم يُعثر على الموقع. يمكنك اختيار مدينتك يدويًا.|Место не найдено. Вы можете выбрать город вручную.
Bulunduğun yer|Your location|Dein Standort|Votre position|موقعك|Ваше местоположение
Bu cihazda konum bulunamıyor. Şehrini elle seçebilirsin.|Location is not available on this device. You can choose your city by hand.|Auf diesem Gerät ist kein Standort verfügbar. Du kannst deine Stadt selbst wählen.|La localisation n'est pas disponible sur cet appareil. Vous pouvez choisir votre ville.|لا يمكن تحديد الموقع على هذا الجهاز. يمكنك اختيار مدينتك يدويًا.|На этом устройстве геолокация недоступна. Вы можете выбрать город вручную.
{}, {} ile deneniyor{}|{}, trying {}{}|{}, versuche {}{}|{}, essai avec {}{}|{}، جارٍ التجربة باستخدام {}{}|{}, пробуем {}{}
Ses çalınamadı|No sound|Kein Ton|Pas de son|لا يوجد صوت|Нет звука
Açılmadı|Did not open|Nicht geöffnet|Ouverture impossible|لم يُفتح|Не открылось
Yayın ağır oynuyor|Playing too slowly|Wiedergabe zu langsam|Lecture trop lente|التشغيل بطيء جدًا|Слишком медленное воспроизведение
Hız testi sunucusuna bağlanılamadı. İnternet bağlantını kontrol et.|Could not reach the speed test server. Check your internet connection.|Testserver nicht erreichbar. Prüfe deine Internetverbindung.|Serveur de test inaccessible. Vérifiez votre connexion Internet.|تعذّر الاتصال بخادم اختبار السرعة. تحقق من اتصال الإنترنت.|Сервер теста недоступен. Проверьте подключение к интернету.
İndirme hızı ölçülemedi. Bağlantını kontrol et.|Could not measure download speed. Check your connection.|Download konnte nicht gemessen werden. Prüfe deine Verbindung.|Mesure du téléchargement impossible. Vérifiez votre connexion.|تعذّر قياس سرعة التنزيل. تحقق من اتصالك.|Не удалось измерить скорость загрузки. Проверьте подключение.
Yükleme hızı ölçülemedi.|Could not measure upload speed.|Upload konnte nicht gemessen werden.|Mesure de l'envoi impossible.|تعذّر قياس سرعة الرفع.|Не удалось измерить скорость отдачи.
Çok iyi: 4K yayınlar bile rahat oynar.|Excellent: even 4K streams play smoothly.|Sehr gut: Sogar 4K läuft flüssig.|Excellent : même la 4K est fluide.|ممتاز: حتى بث 4K يعمل بسلاسة.|Отлично: даже 4K идёт плавно.
İyi: Full HD yayınlar takılmadan oynar.|Good: Full HD streams play without stopping.|Gut: Full HD läuft ohne Unterbrechung.|Bon : la Full HD se lit sans coupure.|جيد: يعمل بث Full HD دون تقطيع.|Хорошо: Full HD идёт без остановок.
Orta: HD yayınlar oynar, 4K takılabilir.|Fair: HD streams play, 4K may stutter.|Mittel: HD läuft, 4K kann ruckeln.|Moyen : la HD fonctionne, la 4K peut saccader.|متوسط: يعمل بث HD وقد يتقطع 4K.|Средне: HD идёт, 4K может прерываться.
Zayıf: SD yayınlar oynar, HD takılabilir.|Weak: SD streams play, HD may stutter.|Schwach: SD läuft, HD kann ruckeln.|Faible : la SD fonctionne, la HD peut saccader.|ضعيف: يعمل بث SD وقد يتقطع HD.|Слабо: SD идёт, HD может прерываться.
Çok zayıf: yayınlar donabilir.|Very weak: streams may freeze.|Sehr schwach: Streams können einfrieren.|Très faible : les flux peuvent se figer.|ضعيف جدًا: قد يتجمد البث.|Очень слабо: трансляции могут зависать.
Altyazı servisi erişime izin vermedi ({n}).|The subtitle service denied access ({n}).|Der Untertiteldienst hat den Zugriff verweigert ({n}).|Le service de sous-titres a refusé l'accès ({n}).|رفضت خدمة الترجمة الوصول ({n}).|Сервис субтитров отказал в доступе ({n}).
Bugünkü altyazı indirme sınırına ulaşıldı. Yarın yeniden dene.|Today's subtitle download limit is reached. Try again tomorrow.|Das heutige Untertitel-Limit ist erreicht. Versuche es morgen erneut.|Limite quotidienne de sous-titres atteinte. Réessayez demain.|بلغت حد تنزيل الترجمات لليوم. حاول غدًا.|Достигнут дневной лимит субтитров. Попробуйте завтра.
Çok sık arama yapıldı. Biraz bekleyip yeniden dene.|Too many searches. Wait a little and try again.|Zu viele Suchanfragen. Warte kurz und versuche es erneut.|Trop de recherches. Patientez un peu et réessayez.|عمليات بحث كثيرة. انتظر قليلًا وحاول مجددًا.|Слишком много запросов. Подождите и попробуйте ещё раз.
Altyazı servisi yanıt vermedi ({n}).|The subtitle service did not respond ({n}).|Der Untertiteldienst antwortet nicht ({n}).|Le service de sous-titres n'a pas répondu ({n}).|لم تستجب خدمة الترجمة ({n}).|Сервис субтитров не ответил ({n}).
Altyazı servisine ulaşılamadı. İnternetini denetle.|Could not reach the subtitle service. Check your internet.|Untertiteldienst nicht erreichbar. Prüfe dein Internet.|Service de sous-titres inaccessible. Vérifiez votre connexion.|تعذّر الوصول إلى خدمة الترجمة. تحقق من الإنترنت.|Сервис субтитров недоступен. Проверьте интернет.
Altyazı indirilemedi.|Could not download the subtitles.|Untertitel konnten nicht geladen werden.|Téléchargement des sous-titres impossible.|تعذّر تنزيل الترجمة.|Не удалось скачать субтитры.
Altyazı dosyası okunamadı.|Could not read the subtitle file.|Untertiteldatei konnte nicht gelesen werden.|Lecture du fichier de sous-titres impossible.|تعذّرت قراءة ملف الترجمة.|Не удалось прочитать файл субтитров.
Sürüm bilgisi alınamadı ({n})|Could not get version information ({n})|Versionsinfo nicht verfügbar ({n})|Informations de version indisponibles ({n})|تعذّر الحصول على معلومات الإصدار ({n})|Не удалось получить сведения о версии ({n})
İndirme başarısız ({n})|Download failed ({n})|Download fehlgeschlagen ({n})|Échec du téléchargement ({n})|فشل التنزيل ({n})|Ошибка загрузки ({n})
İndirme durdu, sunucudan veri gelmiyor.|The download stopped; no data is coming from the server.|Der Download wurde angehalten; der Server sendet keine Daten.|Le téléchargement s'est arrêté ; le serveur n'envoie plus de données.|توقف التنزيل، لا تصل بيانات من الخادم.|Загрузка остановилась: сервер не передаёт данные.
Hava durumu bilgisi alınamadı.|Could not get the weather.|Wetterdaten nicht verfügbar.|Météo indisponible.|تعذّر الحصول على حالة الطقس.|Не удалось получить погоду.
Hava durumu servisi yanıt vermedi.|The weather service did not respond.|Der Wetterdienst antwortet nicht.|Le service météo n'a pas répondu.|لم تستجب خدمة الطقس.|Сервис погоды не ответил.
İnternet bağlantısı yok gibi görünüyor.|There seems to be no internet connection.|Anscheinend keine Internetverbindung.|Il semble qu'il n'y ait pas de connexion Internet.|يبدو أنه لا يوجد اتصال بالإنترنت.|Похоже, нет подключения к интернету.
Hava durumu servisi hata verdi ({n}).|The weather service returned an error ({n}).|Der Wetterdienst meldet einen Fehler ({n}).|Le service météo a renvoyé une erreur ({n}).|أعادت خدمة الطقس خطأ ({n}).|Сервис погоды вернул ошибку ({n}).
Hava durumu bilgisi okunamadı.|Could not read the weather data.|Wetterdaten konnten nicht gelesen werden.|Lecture des données météo impossible.|تعذّرت قراءة بيانات الطقس.|Не удалось прочитать данные о погоде.
Açık|Clear|Klar|Dégagé|صافٍ|Ясно
Çoğunlukla açık|Mostly clear|Überwiegend klar|Plutôt dégagé|صافٍ غالبًا|Преимущественно ясно
Parçalı bulutlu|Partly cloudy|Teilweise bewölkt|Partiellement nuageux|غائم جزئيًا|Переменная облачность
Kapalı|Off|Aus|Désactivé|متوقف|Выключено
Sisli|Foggy|Neblig|Brouillard|ضبابي|Туман
Çisenti|Drizzle|Nieselregen|Bruine|رذاذ|Морось
Dondurucu çisenti|Freezing drizzle|Gefrierender Nieselregen|Bruine verglaçante|رذاذ متجمد|Ледяная морось
Hafif yağmurlu|Light rain|Leichter Regen|Pluie légère|مطر خفيف|Небольшой дождь
Yağmurlu|Rainy|Regen|Pluie|ممطر|Дождь
Şiddetli yağmur|Heavy rain|Starker Regen|Forte pluie|مطر غزير|Сильный дождь
Dondurucu yağmur|Freezing rain|Gefrierender Regen|Pluie verglaçante|مطر متجمد|Ледяной дождь
Hafif kar|Light snow|Leichter Schneefall|Neige légère|ثلج خفيف|Небольшой снег
Karlı|Snowy|Schnee|Neige|ثلج|Снег
Yoğun kar|Heavy snow|Starker Schneefall|Forte neige|ثلج كثيف|Сильный снег
Kar taneleri|Snow grains|Schneegriesel|Neige en grains|حبيبات ثلجية|Снежные зёрна
Sağanak yağış|Showers|Regenschauer|Averses|زخات مطر|Ливень
Şiddetli sağanak|Heavy showers|Starke Schauer|Fortes averses|زخات غزيرة|Сильный ливень
Kar sağanağı|Snow showers|Schneeschauer|Averses de neige|زخات ثلجية|Снегопад с порывами
Gök gürültülü|Thunderstorm|Gewitter|Orage|عاصفة رعدية|Гроза
Dolu ve fırtına|Hail and storm|Hagel und Sturm|Grêle et orage|برد وعاصفة|Град и гроза
Bilinmiyor|Unknown|Unbekannt|Inconnu|غير معروف|Неизвестно
Sunucu {n} hatası verdi|The server returned error {n}|Der Server meldet Fehler {n}|Le serveur a renvoyé l'erreur {n}|أعاد الخادم الخطأ {n}|Сервер вернул ошибку {n}
Kullanıcı adı veya şifre hatalı|Wrong user name or password|Benutzername oder Passwort falsch|Nom d'utilisateur ou mot de passe incorrect|اسم المستخدم أو كلمة المرور غير صحيحة|Неверное имя пользователя или пароль
Bölüm {n}|Episode {n}|Folge {n}|Épisode {n}|الحلقة {n}|Серия {n}
Liste güncellendi: {n} yeni içerik eklendi.|List updated: {n} new items added.|Liste aktualisiert: {n} neue Inhalte.|Liste mise à jour : {n} nouveaux éléments.|تم تحديث القائمة: أُضيف {n} عنصر جديد.|Список обновлён: новых элементов {n}.
Liste güncellendi.|List updated.|Liste aktualisiert.|Liste mise à jour.|تم تحديث القائمة.|Список обновлён.
Liste güncellenemedi, kayıtlı liste gösteriliyor.|Could not update the list, showing the saved one.|Liste nicht aktualisiert, gespeicherte Liste wird angezeigt.|Mise à jour impossible, la liste enregistrée est affichée.|تعذّر تحديث القائمة، تُعرض القائمة المحفوظة.|Не удалось обновить список, показан сохранённый.
Listede kanal bulunamadı|No channels found in the list|In der Liste wurden keine Sender gefunden|Aucune chaîne trouvée dans la liste|لم يتم العثور على قنوات في القائمة|В списке не найдено каналов
Liste indirilemedi ({n})|Could not download the list ({n})|Liste konnte nicht geladen werden ({n})|Téléchargement de la liste impossible ({n})|تعذّر تنزيل القائمة ({n})|Не удалось скачать список ({n})
Ayrıntılar|Details|Details|Détails|التفاصيل|Подробнее
Duyuruyu kapat|Close announcement|Mitteilung schließen|Fermer l'annonce|إغلاق الإعلان|Закрыть объявление
Rehber yükleniyor, birazdan tekrar bak.|The guide is loading, check again shortly.|Das Programm wird geladen, schau gleich nochmal.|Le guide se charge, revenez dans un instant.|جارٍ تحميل الدليل، تحقق بعد قليل.|Программа загружается, загляните чуть позже.
Bu kanal için rehber bilgisi yok.|No guide information for this channel.|Keine Programminfo für diesen Sender.|Pas de programme pour cette chaîne.|لا توجد معلومات برامج لهذه القناة.|Для этого канала нет программы.
Oynat|Play|Abspielen|Lire|تشغيل|Воспроизвести
Favorilerden çıkar|Remove from favorites|Aus Favoriten entfernen|Retirer des favoris|إزالة من المفضلة|Убрать из избранного
Favorilere ekle|Add to favorites|Zu Favoriten hinzufügen|Ajouter aux favoris|إضافة إلى المفضلة|Добавить в избранное
Listeye ekle|Add to list|Zur Liste hinzufügen|Ajouter à la liste|إضافة إلى قائمة|Добавить в список
Yeni liste|New list|Neue Liste|Nouvelle liste|قائمة جديدة|Новый список
Örn. Spor, Haber, Çocuk|E.g. Sports, News, Kids|Z. B. Sport, Nachrichten, Kinder|Ex. Sport, Infos, Enfants|مثال: رياضة، أخبار، أطفال|Напр. Спорт, Новости, Детям
Kaydet|Save|Speichern|Enregistrer|حفظ|Сохранить
"{}" hangi listelerde olsun?|Which lists should contain "{}"?|In welchen Listen soll „{}“ sein?|Dans quelles listes placer « {} » ?|في أي قوائم تريد وضع "{}"؟|В какие списки добавить «{}»?
Kanallar ({n})|Channels ({n})|Sender ({n})|Chaînes ({n})|القنوات ({n})|Каналы ({n})
Önizleme|Preview|Vorschau|Aperçu|معاينة|Предпросмотр
İzlemek için soldan bir kanal seç.\nAynı kanala tekrar basınca tam ekran olur.|Choose a channel on the left to watch.\nPress the same channel again for full screen.|Wähle links einen Sender.\nErneut drücken für Vollbild.|Choisissez une chaîne dans la liste pour regarder.\nAppuyez encore sur la même chaîne pour le plein écran.|اختر قناة من القائمة للمشاهدة.\nاضغط على القناة نفسها مجددًا لملء الشاشة.|Выберите канал в списке.\nНажмите на него ещё раз для полного экрана.
Ses ya da görüntü sorunu mu var? {} ile aç|Audio or picture problem? Open with {}|Ton- oder Bildproblem? Mit {} öffnen|Problème de son ou d'image ? Ouvrir avec {}|مشكلة في الصوت أو الصورة؟ افتح باستخدام {}|Проблема со звуком или изображением? Открыть через {}
Tekrar bas: tam ekran|Press again: full screen|Erneut drücken: Vollbild|Appuyez encore : plein écran|اضغط مجددًا: ملء الشاشة|Нажмите ещё раз: полный экран
Şimdi|Now|Jetzt|Maintenant|الآن|Сейчас
Gizli kanalları görmek için şifreni gir.|Enter your PIN to see hidden channels.|Gib deine PIN ein, um versteckte Sender zu sehen.|Saisissez votre code pour voir les chaînes masquées.|أدخل رمزك لعرض القنوات المخفية.|Введите PIN-код, чтобы увидеть скрытые каналы.
Şifre en az 4 rakam olmalı.|The PIN must have at least 4 digits.|Die PIN muss mindestens 4 Ziffern haben.|Le code doit comporter au moins 4 chiffres.|يجب ألا يقل الرمز عن 4 أرقام.|PIN-код должен быть не короче 4 цифр.
Şifreler aynı değil.|The PINs do not match.|Die PINs stimmen nicht überein.|Les codes ne correspondent pas.|الرمزان غير متطابقين.|PIN-коды не совпадают.
Şifre tekrar|Repeat PIN|PIN wiederholen|Répéter le code|تكرار الرمز|Повторите PIN-код
Tamam|OK|OK|OK|حسنًا|ОК
Bu yayın|This stream|Dieser Stream|Ce flux|هذا البث|Эта трансляция
Bu yayın: {}|This stream: {}|Dieser Stream: {}|Ce flux : {}|هذا البث: {}|Эта трансляция: {}
Çözünürlük|Resolution|Auflösung|Résolution|الدقة|Разрешение
Bu yayın tek çözünürlükte geliyor. Listede başka kalitesi de yok.|This stream has a single resolution, and your list has no other quality of it.|Dieser Stream hat nur eine Auflösung, und deine Liste enthält keine andere Qualität.|Ce flux n'a qu'une résolution et votre liste n'en propose pas d'autre.|لهذا البث دقة واحدة، ولا توجد له جودة أخرى في قائمتك.|У этой трансляции одно разрешение, другого качества в списке нет.
Listeden: {}|From your list: {}|Aus deiner Liste: {}|De votre liste : {}|من قائمتك: {}|Из вашего списка: {}
Ses dili|Audio language|Tonsprache|Langue audio|لغة الصوت|Язык звука
Bu yayında tek ses var. Ses dili yayının içinde gelir, sonradan indirilemez; altyazı kullanabilirsin.|This stream has one audio track. Audio languages come inside the stream and cannot be downloaded later; you can use subtitles.|Dieser Stream hat nur eine Tonspur. Tonsprachen sind im Stream enthalten und können nicht nachgeladen werden; du kannst Untertitel nutzen.|Ce flux n'a qu'une piste audio. Les langues audio font partie du flux et ne peuvent pas être téléchargées ; vous pouvez utiliser des sous-titres.|لهذا البث مسار صوت واحد. لغات الصوت جزء من البث ولا يمكن تنزيلها لاحقًا، ويمكنك استخدام الترجمة.|В трансляции одна звуковая дорожка. Языки звука входят в саму трансляцию, скачать их нельзя; можно использовать субтитры.
Altyazı|Subtitles|Untertitel|Sous-titres|الترجمة|Субтитры
İndirilen: {}|Downloaded: {}|Heruntergeladen: {}|Téléchargés : {}|تم تنزيلها: {}|Скачано: {}
İndirilen altyazı|Downloaded subtitles|Heruntergeladene Untertitel|Sous-titres téléchargés|ترجمة منزّلة|Скачанные субтитры
Bilgi yok|No information|Keine Info|Pas d'information|لا توجد معلومات|Нет данных
{n} seçenek|{n} options|{n} Optionen|{n} options|{n} خيار|Вариантов: {n}
Altyazı ara ve indir|Find and download subtitles|Untertitel suchen und laden|Rechercher et télécharger des sous-titres|البحث عن ترجمة وتنزيلها|Найти и скачать субтитры
{n} dilde arama|Search in {n} languages|Suche in {n} Sprachen|Rechercher en {n} langues|البحث بـ {n} لغة|Языков для поиска: {n}
Altyazıyı yarım saniye öne al|Show subtitles half a second earlier|Untertitel eine halbe Sekunde früher|Avancer les sous-titres d'une demi-seconde|تقديم الترجمة نصف ثانية|Показывать субтитры на полсекунды раньше
Altyazıyı yarım saniye geciktir|Show subtitles half a second later|Untertitel eine halbe Sekunde später|Retarder les sous-titres d'une demi-seconde|تأخير الترجمة نصف ثانية|Показывать субтитры на полсекунды позже
{} ile aç|Open with {}|Mit {} öffnen|Ouvrir avec {}|فتح باستخدام {}|Открыть через {}
Şu an: {}. Ses ya da görüntü sorunu varsa dene.|Now: {}. Try this if there is an audio or picture problem.|Jetzt: {}. Bei Ton- oder Bildproblemen versuchen.|Actuel : {}. À essayer en cas de problème de son ou d'image.|الحالي: {}. جرّبه عند وجود مشكلة في الصوت أو الصورة.|Сейчас: {}. Попробуйте при проблемах со звуком или изображением.
Ayar ekranı açılamadı. Ayarlar > Uygulamalar > SFBETA > Bilinmeyen uygulamaları yükle iznini aç ve yeniden dene.|Could not open the settings screen. In Settings > Apps > SFBETA, allow installing unknown apps and try again.|Einstellungen konnten nicht geöffnet werden. Erlaube unter Einstellungen > Apps > SFBETA die Installation unbekannter Apps und versuche es erneut.|Impossible d'ouvrir l'écran des réglages. Dans Paramètres > Applications > SFBETA, autorisez l'installation d'applications inconnues et réessayez.|تعذّر فتح شاشة الإعدادات. من الإعدادات > التطبيقات > SFBETA اسمح بتثبيت التطبيقات غير المعروفة ثم حاول مجددًا.|Не удалось открыть настройки. В разделе Настройки > Приложения > SFBETA разрешите установку неизвестных приложений и повторите.
Yeni sürüm: {}|New version: {}|Neue Version: {}|Nouvelle version : {}|إصدار جديد: {}|Новая версия: {}
İndirme bitince Android kurulum ekranı açılır; orada Yükle'ye bas. Listelerin ve ayarların korunur.|When the download ends, the Android install screen opens; press Install there. Your lists and settings are kept.|Nach dem Download öffnet sich der Installationsbildschirm; drücke dort Installieren. Listen und Einstellungen bleiben erhalten.|À la fin du téléchargement, l'écran d'installation Android s'ouvre ; appuyez sur Installer. Vos listes et réglages sont conservés.|عند انتهاء التنزيل تُفتح شاشة تثبيت أندرويد، فاضغط على تثبيت. ستبقى قوائمك وإعداداتك محفوظة.|После загрузки откроется экран установки Android; нажмите «Установить». Списки и настройки сохранятся.
İndirme sayfası tarayıcıda açılır.|The download page opens in your browser.|Die Download-Seite öffnet sich im Browser.|La page de téléchargement s'ouvre dans le navigateur.|تُفتح صفحة التنزيل في المتصفح.|Страница загрузки откроется в браузере.
Sonra|Later|Später|Plus tard|لاحقًا|Позже
İndir ve kur|Download and install|Laden und installieren|Télécharger et installer|تنزيل وتثبيت|Скачать и установить
Sayfayı aç|Open page|Seite öffnen|Ouvrir la page|فتح الصفحة|Открыть страницу
Güncellemeyi kurmak için SFBETA'ya "Bilinmeyen uygulamaları yükle" izni vermen gerekiyor. İzin ekranında SFBETA için izni aç, sonra Geri'ye basıp "Yeniden dene"yi seç.|To install the update, allow SFBETA to "Install unknown apps". Turn it on for SFBETA on the permission screen, then press Back and choose "Retry".|Erlaube SFBETA für das Update „Unbekannte Apps installieren“. Schalte es für SFBETA ein, drücke Zurück und wähle „Wiederholen“.|Pour installer la mise à jour, autorisez SFBETA à « Installer des applications inconnues ». Activez l'autorisation, appuyez sur Retour puis choisissez « Recommencer ».|لتثبيت التحديث اسمح لـ SFBETA بـ "تثبيت تطبيقات غير معروفة". فعّل الإذن ثم اضغط رجوع واختر "أعد المحاولة".|Чтобы установить обновление, разрешите SFBETA «Установку неизвестных приложений». Включите разрешение, нажмите «Назад» и выберите «Ещё раз».
Yeniden dene|Retry|Wiederholen|Recommencer|أعد المحاولة|Ещё раз
İzni aç|Allow|Erlauben|Autoriser|السماح|Разрешить
Yeni sürüm indiriliyor...|Downloading new version...|Neue Version wird geladen...|Téléchargement de la nouvelle version...|جارٍ تنزيل الإصدار الجديد...|Загрузка новой версии...
Kurulum ekranı açıldı. Yükle'ye bas; kurulum bitince SFBETA'yı yeniden aç.|The install screen is open. Press Install, then open SFBETA again.|Der Installationsbildschirm ist offen. Drücke Installieren und öffne SFBETA danach neu.|L'écran d'installation est ouvert. Appuyez sur Installer, puis rouvrez SFBETA.|شاشة التثبيت مفتوحة. اضغط على تثبيت ثم افتح SFBETA من جديد.|Открыт экран установки. Нажмите «Установить», затем снова откройте SFBETA.
Kapat|Close|Schließen|Fermer|إغلاق|Закрыть
Kurulumu yeniden aç|Open install again|Installation erneut öffnen|Rouvrir l'installation|إعادة فتح التثبيت|Открыть установку снова
Güncelleme yapılamadı: {}|Could not update: {}|Update fehlgeschlagen: {}|Mise à jour impossible : {}|تعذّر التحديث: {}|Не удалось обновить: {}
Güncelleme|Update|Update|Mise à jour|التحديث|Обновление
{} ile dene|Try with {}|Mit {} versuchen|Essayer avec {}|تجربة باستخدام {}|Попробовать {}
Ayrıntı:\n{}|Details:\n{}|Details:\n{}|Détails :\n{}|التفاصيل:\n{}|Подробности:\n{}
Oynatıcı: {}|Player: {}|Player: {}|Lecteur : {}|المشغّل: {}|Плеер: {}
Ses: {}|Audio: {}|Ton: {}|Audio : {}|الصوت: {}|Звук: {}
Geri|Back|Zurück|Retour|رجوع|Назад
10 saniye geri|Back 10 seconds|10 Sekunden zurück|Reculer de 10 secondes|رجوع 10 ثوانٍ|Назад на 10 секунд
Duraklat|Pause|Pause|Pause|إيقاف مؤقت|Пауза
10 saniye ileri|Forward 10 seconds|10 Sekunden vor|Avancer de 10 secondes|تقديم 10 ثوانٍ|Вперёд на 10 секунд
Çözünürlük, ses dili ve altyazı|Resolution, audio language and subtitles|Auflösung, Tonsprache und Untertitel|Résolution, langue audio et sous-titres|الدقة ولغة الصوت والترجمة|Разрешение, язык звука и субтитры
Anlık hava durumu için konumunu belirle.|Set your location to see the current weather.|Lege deinen Standort für das aktuelle Wetter fest.|Définissez votre lieu pour voir la météo actuelle.|حدّد موقعك لعرض الطقس الحالي.|Укажите место, чтобы видеть текущую погоду.
Hava durumu alınıyor...|Getting the weather...|Wetter wird geladen...|Chargement de la météo...|جارٍ الحصول على الطقس...|Загрузка погоды...
Hava durumu alınamadı|Could not get the weather|Wetter nicht verfügbar|Météo indisponible|تعذّر الحصول على الطقس|Погода недоступна
Hissedilen {n}°|Feels like {n}°|Gefühlt {n}°|Ressenti {n}°|الإحساس {n}°|Ощущается как {n}°
Nem %{}|Humidity {}%|Feuchte {} %|Humidité {} %|الرطوبة {}%|Влажность {}%
Rüzgâr {n} km/sa|Wind {n} km/h|Wind {n} km/h|Vent {n} km/h|الرياح {n} كم/س|Ветер {n} км/ч
Hava durumunu yenile|Refresh weather|Wetter aktualisieren|Actualiser la météo|تحديث الطقس|Обновить погоду
Konumu değiştir|Change location|Standort ändern|Changer de lieu|تغيير الموقع|Изменить место
Hava durumu için konumun|Your location for the weather|Dein Standort für das Wetter|Votre lieu pour la météo|موقعك للطقس|Ваше место для погоды
Ana sayfada anlık hava durumunu gösterebilmem için konumunu belirle. Konumun yalnızca bu cihazda saklanır.|Set your location so the current weather can be shown on the home page. It is stored only on this device.|Lege deinen Standort fest, damit das Wetter auf der Startseite erscheint. Er wird nur auf diesem Gerät gespeichert.|Définissez votre lieu pour afficher la météo sur l'accueil. Il est enregistré uniquement sur cet appareil.|حدّد موقعك ليظهر الطقس الحالي في الصفحة الرئيسية. يُحفظ على هذا الجهاز فقط.|Укажите место, чтобы показывать погоду на главном экране. Оно хранится только на этом устройстве.
Şimdi değil|Not now|Nicht jetzt|Pas maintenant|ليس الآن|Не сейчас
Şehir seç|Choose city|Stadt wählen|Choisir une ville|اختيار مدينة|Выбрать город
Konumumu bul|Find my location|Standort suchen|Trouver ma position|تحديد موقعي|Определить моё место
Konumun bulunuyor...|Finding your location...|Standort wird gesucht...|Recherche de votre position...|جارٍ تحديد موقعك...|Определяем ваше место...
Konum: {}|Location: {}|Standort: {}|Lieu : {}|الموقع: {}|Место: {}
Bu adla bir yer bulunamadı.|No place found with this name.|Kein Ort mit diesem Namen gefunden.|Aucun lieu trouvé avec ce nom.|لم يُعثر على مكان بهذا الاسم.|Место с таким названием не найдено.
Şehrini seç|Choose your city|Wähle deine Stadt|Choisissez votre ville|اختر مدينتك|Выберите свой город
Şehir|City|Stadt|Ville|المدينة|Город
Şehir ya da ilçe adı|City or district name|Stadt oder Bezirk|Nom de la ville ou du quartier|اسم المدينة أو الحي|Название города или района
Örn. İstanbul, Kadıköy|E.g. London, Berlin|Z. B. Berlin, Köln|Ex. Paris, Lyon|مثال: الرياض، القاهرة|Напр. Москва, Казань
SFBETA Aboneliği|SFBETA subscription|SFBETA-Abo|Abonnement SFBETA|اشتراك SFBETA|Подписка SFBETA
{} hatası|{} error|{}-Fehler|Erreur {}|خطأ {}|Ошибка {}
Kaydırma: {} sn|Shift: {} s|Versatz: {} Sek.|Décalage : {} s|الإزاحة: {} ث|Сдвиг: {} с
{n}. sezon {n}. bölüm|season {n} episode {n}|Staffel {n} Folge {n}|saison {n} épisode {n}|الموسم {n} الحلقة {n}|сезон {n} серия {n}
Altyazı ara|Find subtitles|Untertitel suchen|Rechercher des sous-titres|البحث عن ترجمة|Найти субтитры
sağ/sol okla değiştir|change with left/right arrows|mit Pfeil links/rechts ändern|changer avec les flèches gauche/droite|غيّر بالسهمين الأيمن والأيسر|меняйте стрелками влево/вправо
Çok bulutlu|Overcast|Bedeckt|Couvert|غائم|Пасмурно
http://... veya dosya seç|http://... or choose a file|http://... oder Datei wählen|http://... ou choisissez un fichier|http://... أو اختر ملفًا|http://... или выберите файл
{n}. parça|Track {n}|Spur {n}|Piste {n}|المسار {n}|Дорожка {n}
{n}. görüntü|Video {n}|Bild {n}|Vidéo {n}|الفيديو {n}|Видео {n}
Dil|Language|Sprache|Langue|اللغة|Язык
SEÇ İZLE|PICK & WATCH|WÄHL & SCHAU|CHOISIS & REGARDE|اختر وشاهد|ВЫБЕРИ И СМОТРИ
Ücretsiz klasik filmler|Free classic movies|Kostenlose Filmklassiker|Films classiques gratuits|أفلام كلاسيكية مجانية|Бесплатная киноклассика
Film ara|Search movies|Filme suchen|Rechercher un film|بحث عن فيلم|Поиск фильмов
Yeni film ve dizileri resmî platformlarda ara|Search new movies and series on official platforms|Neue Filme und Serien auf offiziellen Plattformen suchen|Rechercher les nouveaux films et séries sur les plateformes officielles|ابحث عن الأفلام والمسلسلات الجديدة في المنصات الرسمية|Искать новые фильмы и сериалы на официальных платформах
Nerede izlenir? (JustWatch)|Where to watch (JustWatch)|Wo läuft es? (JustWatch)|Où regarder ? (JustWatch)|أين تشاهد؟ (JustWatch)|Где посмотреть? (JustWatch)
Ücretsiz izle|Watch for free|Kostenlos ansehen|Regarder gratuitement|شاهد مجانًا|Смотреть бесплатно
Bu filmler Internet Archive'dan gelir ve açık lisanslı ya da telifsiz olarak işaretlenmiştir.|These movies come from the Internet Archive and are marked as openly licensed or public domain.|Diese Filme stammen vom Internet Archive und sind als frei lizenziert oder gemeinfrei gekennzeichnet.|Ces films viennent d'Internet Archive et sont indiqués comme libres de droits ou sous licence ouverte.|هذه الأفلام من Internet Archive ومصنّفة كأعمال مفتوحة الترخيص أو ملك عام.|Эти фильмы взяты из Internet Archive и отмечены как общественное достояние или открытая лицензия.
Film bulunamadı. Özgün adıyla aramayı dene.|No movies found. Try the original title.|Keine Filme gefunden. Versuche den Originaltitel.|Aucun film trouvé. Essayez le titre original.|لم يُعثر على أفلام. جرّب الاسم الأصلي.|Фильмы не найдены. Попробуйте оригинальное название.
Filmler alınamadı. İnternetini denetleyip yeniden dene.|Could not load movies. Check your internet and try again.|Filme konnten nicht geladen werden. Prüfe dein Internet und versuche es erneut.|Chargement des films impossible. Vérifiez votre connexion et réessayez.|تعذّر تحميل الأفلام. تحقق من الإنترنت وحاول مجددًا.|Не удалось загрузить фильмы. Проверьте интернет и повторите.
Bu filmin oynatılabilir dosyası bulunamadı.|No playable file was found for this movie.|Für diesen Film wurde keine abspielbare Datei gefunden.|Aucun fichier lisible trouvé pour ce film.|لم يُعثر على ملف قابل للتشغيل لهذا الفيلم.|Для этого фильма нет воспроизводимого файла.
Bu cihazda bağlantıyı açacak bir uygulama yok. Telefonundan deneyebilirsin.|No app on this device can open the link. Try it on your phone.|Keine App auf diesem Gerät kann den Link öffnen. Versuche es auf dem Handy.|Aucune application de cet appareil ne peut ouvrir le lien. Essayez sur votre téléphone.|لا يوجد تطبيق على هذا الجهاز لفتح الرابط. جرّب من هاتفك.|На устройстве нет приложения для этой ссылки. Попробуйте на телефоне.
Daha fazla göster|Show more|Mehr anzeigen|Afficher plus|عرض المزيد|Показать ещё
Sessiz dönem|Silent era|Stummfilmzeit|Cinéma muet|عصر السينما الصامتة|Эпоха немого кино
Türkçe|Turkish|Türkisch|Turc|التركية|Турецкий
İngilizce|English|Englisch|Anglais|الإنجليزية|Английский
Almanca|German|Deutsch|Allemand|الألمانية|Немецкий
Fransızca|French|Französisch|Français|الفرنسية|Французский
İspanyolca|Spanish|Spanisch|Espagnol|الإسبانية|Испанский
İtalyanca|Italian|Italienisch|Italien|الإيطالية|Итальянский
Felemenkçe|Dutch|Niederländisch|Néerlandais|الهولندية|Нидерландский
Arapça|Arabic|Arabisch|Arabe|العربية|Арабский
Rusça|Russian|Russisch|Russe|الروسية|Русский
Azerbaycanca|Azerbaijani|Aserbaidschanisch|Azerbaïdjanais|الأذربيجانية|Азербайджанский
Kürtçe|Kurdish|Kurdisch|Kurde|الكردية|Курдский
Farsça|Persian|Persisch|Persan|الفارسية|Персидский
Yunanca|Greek|Griechisch|Grec|اليونانية|Греческий
Bulgarca|Bulgarian|Bulgarisch|Bulgare|البلغارية|Болгарский
Rumence|Romanian|Rumänisch|Roumain|الرومانية|Румынский
Arnavutça|Albanian|Albanisch|Albanais|الألبانية|Албанский
Boşnakça|Bosnian|Bosnisch|Bosnien|البوسنية|Боснийский
Sırpça|Serbian|Serbisch|Serbe|الصربية|Сербский
Hırvatça|Croatian|Kroatisch|Croate|الكرواتية|Хорватский
Makedonca|Macedonian|Mazedonisch|Macédonien|المقدونية|Македонский
Ukraynaca|Ukrainian|Ukrainisch|Ukrainien|الأوكرانية|Украинский
Lehçe|Polish|Polnisch|Polonais|البولندية|Польский
Çekçe|Czech|Tschechisch|Tchèque|التشيكية|Чешский
Macarca|Hungarian|Ungarisch|Hongrois|المجرية|Венгерский
Portekizce|Portuguese|Portugiesisch|Portugais|البرتغالية|Португальский
İsveççe|Swedish|Schwedisch|Suédois|السويدية|Шведский
Danca|Danish|Dänisch|Danois|الدنماركية|Датский
Norveççe|Norwegian|Norwegisch|Norvégien|النرويجية|Норвежский
Fince|Finnish|Finnisch|Finnois|الفنلندية|Финский
İbranice|Hebrew|Hebräisch|Hébreu|العبرية|Иврит
Hintçe|Hindi|Hindi|Hindi|الهندية|Хинди
Japonca|Japanese|Japanisch|Japonais|اليابانية|Японский
Korece|Korean|Koreanisch|Coréen|الكورية|Корейский
Çince|Chinese|Chinesisch|Chinois|الصينية|Китайский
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
Canlı TV'yi aç, üstteki EPG sekmesinde kanalların yayın akışını görürsün. Bir kanalın bütün akışı için kanala uzun bas, "Yayın akışı"nı seç.|Open Live TV; the EPG tab at the top shows the schedule of the channels. For a channel's full schedule, long-press the channel and choose "Schedule".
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
Platformlar kendi uygulamasında ya da tarayıcıda açılır. Yazdığın ad JustWatch, YouTube, Netflix ve Prime Video'da doğrudan aranır; diğerlerinde ana sayfa açılır.|Platforms open in their own app or in the browser. The name you type is searched directly on JustWatch, YouTube, Netflix and Prime Video; the others open their home page.|Plattformen öffnen sich in ihrer App oder im Browser. Dein Suchtext wird bei JustWatch, YouTube, Netflix und Prime Video direkt gesucht; bei den anderen öffnet sich die Startseite.|Les plateformes s'ouvrent dans leur application ou dans le navigateur. Le nom saisi est recherché directement sur JustWatch, YouTube, Netflix et Prime Video ; les autres ouvrent leur page d'accueil.|تُفتح المنصات في تطبيقاتها أو في المتصفح. يُبحث عن الاسم مباشرة في JustWatch وYouTube وNetflix وPrime Video، أما البقية فتُفتح صفحتها الرئيسية.|Платформы открываются в своём приложении или в браузере. Название сразу ищется в JustWatch, YouTube, Netflix и Prime Video; у остальных открывается главная страница.
Ücretsiz içeriği olanlar|With free content|Mit kostenlosen Inhalten|Avec du contenu gratuit|بها محتوى مجاني|С бесплатным контентом
Üyelikle|With a subscription|Mit Abo|Avec abonnement|باشتراك|По подписке
Yenilikler|What's new|Neuigkeiten|Nouveautés|الجديد|Что нового
Sürümlerde neler değişti?|What changed in each version?|Was hat sich geändert?|Qu'est-ce qui a changé dans chaque version ?|ما الذي تغيّر في كل إصدار؟|Что изменилось в версиях?
Neler değişti?|What changed?|Was ist neu?|Qu'est-ce qui a changé ?|ما الذي تغيّر؟|Что изменилось?
SFBETA güncellendi. İşte değişenler:|SFBETA has been updated. Here is what changed:|SFBETA wurde aktualisiert. Das ist neu:|SFBETA a été mis à jour. Voici les changements :|تم تحديث SFBETA. إليك ما تغيّر:|SFBETA обновлён. Вот что изменилось:
Sürüm {}|Version {}|Version {}|Version {}|الإصدار {}|Версия {}
Uygulama güncellenince neler değiştiği bu ekranda gösterilir.|After an update, this screen shows what changed.|Nach einem Update zeigt dieser Bildschirm, was sich geändert hat.|Après une mise à jour, cet écran montre les changements.|تعرض هذه الشاشة ما تغيّر بعد كل تحديث.|После обновления этот экран показывает изменения.
Eski sürümlerin yenilikleri de Ayarlar > Yenilikler bölümünde.|Changes in older versions are under Settings > What's new.|Änderungen älterer Versionen stehen unter Einstellungen > Neuigkeiten.|Les changements des anciennes versions sont dans Paramètres > Nouveautés.|تجد تغييرات الإصدارات السابقة في الإعدادات > الجديد.|Изменения прошлых версий – в разделе Настройки > Что нового.
SEÇ İZLE'ye tabii, puhutv, GAİN, Exxen, Disney+, MUBI ve TV+ eklendi.|tabii, puhutv, GAİN, Exxen, Disney+, MUBI and TV+ were added to PICK & WATCH.|tabii, puhutv, GAİN, Exxen, Disney+, MUBI und TV+ wurden zu WÄHL & SCHAU hinzugefügt.|tabii, puhutv, GAİN, Exxen, Disney+, MUBI et TV+ ont été ajoutés à CHOISIS & REGARDE.|أُضيفت tabii وpuhutv وGAİN وExxen وDisney+ وMUBI وTV+ إلى "اختر وشاهد".|В «ВЫБЕРИ И СМОТРИ» добавлены tabii, puhutv, GAİN, Exxen, Disney+, MUBI и TV+.
Uygulama dili seçilebilir: Türkçe, İngilizce ve Almanca.|Choose the app language: Turkish, English or German.|App-Sprache wählbar: Türkisch, Englisch und Deutsch.|Choix de la langue : turc, anglais ou allemand.|يمكن اختيار لغة التطبيق: التركية أو الإنجليزية أو الألمانية.|Выбор языка приложения: турецкий, английский или немецкий.
SEÇ İZLE bölümü: ücretsiz eski filmler ve resmî platformlarda arama.|PICK & WATCH: free classic movies and search on official platforms.|WÄHL & SCHAU: kostenlose Filmklassiker und Suche auf offiziellen Plattformen.|CHOISIS & REGARDE : films classiques gratuits et recherche sur les plateformes officielles.|اختر وشاهد: أفلام كلاسيكية مجانية وبحث في المنصات الرسمية.|ВЫБЕРИ И СМОТРИ: бесплатная киноклассика и поиск на официальных платформах.
Film ve dizilerde altyazı arama ve indirme.|Find and download subtitles for movies and series.|Untertitel für Filme und Serien suchen und laden.|Recherche et téléchargement de sous-titres pour films et séries.|البحث عن ترجمات الأفلام والمسلسلات وتنزيلها.|Поиск и загрузка субтитров для фильмов и сериалов.
Film ve dizilerde süre çubuğu, ileri ve geri sarma, duraklatma.|Progress bar, forward, back and pause for movies and series.|Zeitleiste, Vor- und Zurückspulen und Pause für Filme und Serien.|Barre de progression, avance, retour et pause pour films et séries.|شريط الوقت والتقديم والترجيع والإيقاف المؤقت للأفلام والمسلسلات.|Шкала времени, перемотка и пауза для фильмов и сериалов.
Dişli simgesinden çözünürlük, ses dili ve altyazı seçimi.|Choose resolution, audio language and subtitles from the gear icon.|Auflösung, Tonsprache und Untertitel über das Zahnrad wählen.|Choix de la résolution, de la langue audio et des sous-titres avec la roue dentée.|اختيار الدقة ولغة الصوت والترجمة من رمز الترس.|Выбор разрешения, языка звука и субтитров через значок шестерёнки.
Sessiz açılan ya da açılışta takılan kanallar başka oynatıcıya geçer.|Channels that open without sound or get stuck switch to another player.|Sender ohne Ton oder mit Startproblemen wechseln zu einem anderen Player.|Les chaînes sans son ou bloquées au démarrage passent à un autre lecteur.|القنوات التي تُفتح دون صوت أو تتعطل عند البدء تنتقل إلى مشغّل آخر.|Каналы без звука или зависшие при запуске переключаются на другой плеер.
Yayın oynarken ekran koruyucu açılmaz.|The screen saver no longer starts during playback.|Der Bildschirmschoner startet nicht mehr während der Wiedergabe.|L'économiseur d'écran ne se lance plus pendant la lecture.|لا تظهر شاشة التوقف أثناء التشغيل.|Заставка больше не включается во время просмотра.
Ağır çekimde kalan kanallar daha hızlı oynatıcıya geçer.|Channels playing in slow motion switch to a faster player.|Sender in Zeitlupe wechseln zu einem schnelleren Player.|Les chaînes au ralenti passent à un lecteur plus rapide.|القنوات البطيئة تنتقل إلى مشغّل أسرع.|Каналы с замедленным видео переключаются на более быстрый плеер.
Liste yenilenince eklenen kanal, film ve dizilerin adları gösterilir.|After a list update, the names of new channels, movies and series are shown.|Nach einer Listenaktualisierung werden die Namen neuer Sender, Filme und Serien angezeigt.|Après une mise à jour de la liste, les noms des nouveaux contenus sont affichés.|بعد تحديث القائمة تظهر أسماء القنوات والأفلام والمسلسلات الجديدة.|После обновления списка показываются названия новых каналов, фильмов и сериалов.
Yeni eklenenler|Newly added|Neu hinzugefügt|Ajouts récents|المضاف حديثًا|Недавно добавленные
Ücretsiz VPN|Free VPN|Kostenloses VPN|VPN gratuit|VPN مجاني|Бесплатный VPN
Güvenilir ücretsiz VPN uygulamalarını kur ve aç.|Install and open trusted free VPN apps.|Vertrauenswürdige kostenlose VPN-Apps installieren und öffnen.|Installez et ouvrez des applications VPN gratuites et fiables.|ثبّت وافتح تطبيقات VPN مجانية موثوقة.|Устанавливайте и открывайте надёжные бесплатные VPN.
VPN açık|VPN is on|VPN ist an|VPN activé|VPN مفعّل|VPN включён
VPN kapalı|VPN is off|VPN ist aus|VPN désactivé|VPN متوقف|VPN выключен
Aç|Open|Öffnen|Ouvrir|فتح|Открыть
Kur|Install|Installieren|Installer|تثبيت|Установить
Ücretsiz planda veri sınırı ve reklam yok. Ülkeyi kendisi seçer, tek cihazda çalışır. Bazı televizyonlarda ücretli plan isteyebilir.|The free plan has no data limit and no ads. It picks the country itself and works on one device. Some TVs may require a paid plan.|Der kostenlose Tarif hat kein Datenlimit und keine Werbung. Das Land wird automatisch gewählt, ein Gerät gleichzeitig. Auf manchen Fernsehern ist ein bezahlter Tarif nötig.|L'offre gratuite n'a ni limite de données ni publicité. Elle choisit elle-même le pays et fonctionne sur un appareil. Certains téléviseurs peuvent exiger une offre payante.|الخطة المجانية بلا حد للبيانات وبلا إعلانات. تختار البلد تلقائيًا وتعمل على جهاز واحد. قد تتطلب بعض أجهزة التلفاز خطة مدفوعة.|В бесплатном тарифе нет лимита трафика и рекламы. Страна выбирается автоматически, работает на одном устройстве. На некоторых телевизорах может понадобиться платный тариф.
Ücretsiz planda ülke seçebilirsin. Aylık veri sınırı var; uzun süre yayın izlemeye yetmeyebilir.|You can choose the country on the free plan. There is a monthly data limit; it may not be enough for long viewing.|Im kostenlosen Tarif kannst du das Land wählen. Es gibt ein monatliches Datenlimit; für langes Streaming reicht es eventuell nicht.|L'offre gratuite permet de choisir le pays. Il y a une limite mensuelle de données ; elle peut ne pas suffire pour regarder longtemps.|يمكنك اختيار البلد في الخطة المجانية. يوجد حد شهري للبيانات وقد لا يكفي للمشاهدة الطويلة.|В бесплатном тарифе можно выбрать страну. Есть месячный лимит трафика; для долгого просмотра его может не хватить.
Ücretsiz ve veri sınırı yok. Bağlantını şifreler ama ülke değiştirmez.|Free with no data limit. It encrypts your connection but does not change your country.|Kostenlos und ohne Datenlimit. Verschlüsselt die Verbindung, ändert aber nicht das Land.|Gratuit et sans limite de données. Il chiffre votre connexion mais ne change pas de pays.|مجاني وبلا حد للبيانات. يشفّر اتصالك لكنه لا يغيّر البلد.|Бесплатно и без лимита трафика. Шифрует соединение, но не меняет страну.
VPN'i kendi uygulamasında bağla, sonra SFBETA'ya dön. VPN açıkken SFBETA'nın bağlantısı da ondan geçer.|Connect the VPN in its own app, then return to SFBETA. While the VPN is on, SFBETA's connection goes through it too.|Verbinde das VPN in seiner App und kehre zu SFBETA zurück. Solange es an ist, läuft auch SFBETA darüber.|Connectez le VPN dans son application, puis revenez à SFBETA. Tant qu'il est actif, la connexion de SFBETA passe aussi par lui.|فعّل VPN من تطبيقه ثم عُد إلى SFBETA. ما دام مفعّلًا يمر اتصال SFBETA عبره أيضًا.|Подключите VPN в его приложении и вернитесь в SFBETA. Пока VPN включён, соединение SFBETA тоже идёт через него.
VPN hızı düşürebilir. Yayın donarsa VPN'i kapatıp yeniden dene.|A VPN can lower your speed. If the stream freezes, turn the VPN off and try again.|Ein VPN kann die Geschwindigkeit senken. Wenn der Stream einfriert, schalte es aus und versuche es erneut.|Un VPN peut réduire la vitesse. Si le flux se fige, désactivez-le et réessayez.|قد يقلل VPN السرعة. إذا تجمد البث فأوقفه وحاول مجددًا.|VPN может снизить скорость. Если трансляция зависает, выключите его и повторите.
Bazı IPTV sunucuları yurt dışı bağlantıları kabul etmez. VPN açıkken kanallar açılmazsa önce VPN'i kapat.|Some IPTV servers do not accept connections from abroad. If channels do not open with the VPN on, turn it off first.|Manche IPTV-Server akzeptieren keine Verbindungen aus dem Ausland. Wenn Sender mit VPN nicht öffnen, schalte es zuerst aus.|Certains serveurs IPTV refusent les connexions depuis l'étranger. Si les chaînes ne s'ouvrent pas avec le VPN, désactivez-le d'abord.|بعض خوادم IPTV لا تقبل الاتصالات من الخارج. إذا لم تُفتح القنوات مع VPN فأوقفه أولًا.|Некоторые серверы IPTV не принимают соединения из-за рубежа. Если каналы не открываются с VPN, сначала выключите его.
Bu uygulamalar SFBETA'ya ait değildir; koşullarını kendi sağlayıcıları belirler. Bulunduğun ülkede bazıları engellenmiş olabilir.|These apps do not belong to SFBETA; their providers set the terms. Some may be blocked in your country.|Diese Apps gehören nicht zu SFBETA; die Bedingungen legen ihre Anbieter fest. Einige können in deinem Land gesperrt sein.|Ces applications n'appartiennent pas à SFBETA ; leurs conditions dépendent de leurs fournisseurs. Certaines peuvent être bloquées dans votre pays.|هذه التطبيقات لا تتبع SFBETA، ويحدد مزوّدوها شروطها. قد يكون بعضها محجوبًا في بلدك.|Эти приложения не принадлежат SFBETA; условия устанавливают их поставщики. Некоторые могут быть заблокированы в вашей стране.
Ayarlar > Ücretsiz VPN: güvenilir VPN uygulamalarını kur, aç ve VPN'in açık olup olmadığını gör.|Settings > Free VPN: install and open trusted VPN apps and see whether the VPN is on.|Einstellungen > Kostenloses VPN: vertrauenswürdige VPN-Apps installieren, öffnen und sehen, ob das VPN an ist.|Paramètres > VPN gratuit : installez et ouvrez des VPN fiables et voyez si le VPN est actif.|الإعدادات > VPN مجاني: ثبّت تطبيقات VPN موثوقة وافتحها واعرف إن كان VPN مفعّلًا.|Настройки > Бесплатный VPN: устанавливайте и открывайте надёжные VPN и смотрите, включён ли VPN.
Bu kanal şu an açılamıyor|This channel cannot be opened right now|Dieser Sender kann gerade nicht geöffnet werden|Cette chaîne ne peut pas être ouverte pour le moment|تعذّر فتح هذه القناة الآن|Этот канал сейчас не открывается
Bu yayın şu an açılamıyor|This stream cannot be opened right now|Dieser Stream kann gerade nicht geöffnet werden|Ce flux ne peut pas être ouvert pour le moment|تعذّر فتح هذا البث الآن|Эта трансляция сейчас не открывается
Lütfen daha sonra tekrar deneyin. Sorun devam ederse yayın sağlayıcınıza bildirin.|Please try again later. If the problem continues, tell your provider.|Bitte versuchen Sie es später erneut. Wenn das Problem bestehen bleibt, wenden Sie sich an Ihren Anbieter.|Veuillez réessayer plus tard. Si le problème persiste, prévenez votre fournisseur.|يرجى المحاولة لاحقًا. إذا استمرت المشكلة فأبلغ مزوّد الخدمة.|Попробуйте позже. Если проблема не исчезнет, сообщите своему провайдеру.
Açılmayan kanalda ne yapman gerektiğini söyleyen daha açık bir yazı çıkar.|A clearer message tells you what to do when a channel does not open.|Eine klarere Meldung sagt dir, was zu tun ist, wenn ein Sender nicht öffnet.|Un message plus clair indique quoi faire quand une chaîne ne s'ouvre pas.|رسالة أوضح تخبرك بما يجب فعله عندما لا تُفتح القناة.|Более понятное сообщение подсказывает, что делать, если канал не открывается.
Kanal açılmazsa kumandada OK ile yeniden deneyebilirsin.|If a channel does not open, press OK on the remote to try again.|Wenn ein Sender nicht öffnet, versuche es mit OK auf der Fernbedienung erneut.|Si une chaîne ne s'ouvre pas, appuyez sur OK pour réessayer.|إذا لم تُفتح القناة فاضغط OK في جهاز التحكم لإعادة المحاولة.|Если канал не открылся, нажмите OK на пульте, чтобы повторить.
Kullanım kılavuzu yenilendi: film ayarları, SEÇ İZLE, dil ve VPN anlatıldı.|The user guide was updated: movie settings, PICK & WATCH, language and VPN.|Die Anleitung wurde aktualisiert: Filmeinstellungen, WÄHL & SCHAU, Sprache und VPN.|Guide mis à jour : réglages des films, CHOISIS & REGARDE, langue et VPN.|تم تحديث دليل الاستخدام: إعدادات الأفلام و"اختر وشاهد" واللغة وVPN.|Руководство обновлено: настройки фильмов, «ВЫБЕРИ И СМОТРИ», язык и VPN.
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
Altı dilden birini seçme|Choosing one of six languages|Eine von sechs Sprachen wählen|Choisir parmi six langues|اختيار واحدة من ست لغات|Выбор одного из шести языков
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
Ayarlar yenilendi: seçenekler başlıklar altında kutucuklar hâlinde.|Settings were redesigned: options are now boxes grouped under headings.|Neue Einstellungen: Optionen als Kacheln unter Überschriften.|Paramètres repensés : les options sont des cases regroupées par titres.|إعدادات بتصميم جديد: الخيارات مربعات مجمّعة تحت عناوين.|Новые настройки: параметры собраны плитками под заголовками.
Etkin|On|An|Activé|مفعّل|Включено
Genel|General|Allgemein|Général|عام|Общие
Listeler ve kanallar|Lists and channels|Listen und Sender|Listes et chaînes|القوائم والقنوات|Списки и каналы
Kullanım, sorun çözme, destek|How to use, fixes, support|Bedienung, Hilfe, Support|Utilisation, dépannage, assistance|الاستخدام وحل المشكلات والدعم|Использование, решение проблем, поддержка
IPTV için yeterli mi?|Fast enough for IPTV?|Schnell genug für IPTV?|Assez rapide pour l'IPTV ?|هل السرعة كافية لـ IPTV؟|Хватает ли скорости для IPTV?
Uygulamayı kur ve aç|Install and open the app|App installieren und öffnen|Installer et ouvrir l'application|تثبيت التطبيق وفتحه|Установить и открыть приложение
Yetişkin kanalları gizler|Hides adult channels|Blendet Erwachsenensender aus|Masque les chaînes adultes|يخفي قنوات البالغين|Скрывает каналы для взрослых
Gizli kanallar görünüyor|Hidden channels are visible|Versteckte Sender sind sichtbar|Les chaînes masquées sont visibles|القنوات المخفية ظاهرة|Скрытые каналы видны
{n} içerik gizli|{n} items hidden|{n} Inhalte versteckt|{n} éléments masqués|{n} عنصر مخفي|Скрыто элементов: {n}
Yetişkin kanalları şifreyle gizlenir. En az 4 rakamlı bir şifre belirle.|Adult channels are hidden with a PIN. Set a PIN with at least 4 digits.|Erwachsenensender werden mit einer PIN versteckt. Lege eine PIN mit mindestens 4 Ziffern fest.|Les chaînes adultes sont masquées par un code. Définissez un code d'au moins 4 chiffres.|تُخفى قنوات البالغين برمز سري. عيّن رمزًا من 4 أرقام على الأقل.|Каналы для взрослых скрываются PIN-кодом. Задайте код не короче 4 цифр.
Yalnızca sağlayıcın isterse değiştir.|Change this only if your provider asks for it.|Nur ändern, wenn dein Anbieter es verlangt.|À modifier seulement si votre fournisseur le demande.|لا تغيّره إلا إذا طلب مزوّدك ذلك.|Меняйте, только если об этом просит провайдер.
İnternetin yavaşsa süreyi uzat.|Increase this if your internet is slow.|Bei langsamem Internet erhöhen.|Augmentez-le si votre connexion est lente.|زد المدة إذا كان الإنترنت بطيئًا.|Увеличьте, если интернет медленный.
Oynatma ayarları sıfırlandı.|Playback settings were reset.|Wiedergabe-Einstellungen zurückgesetzt.|Réglages de lecture réinitialisés.|أُعيد ضبط إعدادات التشغيل.|Настройки воспроизведения сброшены.
Ana ekrandaki büyük IPTV kutusu kaldırıldı; bölümler hemen görünür.|The large IPTV box on the home screen is gone; the sections show right away.|Das große IPTV-Feld auf der Startseite ist weg; die Bereiche sind sofort sichtbar.|La grande case IPTV de l'accueil a disparu ; les rubriques s'affichent tout de suite.|أُزيل مربع IPTV الكبير من الصفحة الرئيسية، وتظهر الأقسام مباشرة.|Большой блок IPTV на главном экране убран; разделы видны сразу.
Yeni sıra: Canlı TV, Filmler, Diziler, EPG. Rehber bölümünün adı artık EPG.|New order: Live TV, Movies, Series, EPG. The TV guide section is now called EPG.|Neue Reihenfolge: Live-TV, Filme, Serien, EPG. Der Bereich Programm heißt jetzt EPG.|Nouvel ordre : TV en direct, Films, Séries, EPG. Le guide TV s'appelle maintenant EPG.|ترتيب جديد: البث المباشر، الأفلام، المسلسلات، EPG. أصبح اسم قسم الدليل EPG.|Новый порядок: Прямой эфир, Фильмы, Сериалы, EPG. Раздел программы теперь называется EPG.
Favoriler ve Listelerim, Canlı TV'yi açınca üstteki sekmelerde; Kaynaklar ve SEÇ İZLE, Ayarlar'da.|Favorites and My lists are in the tabs at the top after you open Live TV; Sources and PICK & WATCH are in Settings.|Favoriten und Meine Listen sind in den Tabs oben, wenn du Live-TV öffnest; Quellen und WÄHL & SCHAU sind in den Einstellungen.|Favoris et Mes listes sont dans les onglets en haut de TV en direct ; Sources et CHOISIS & REGARDE sont dans les Paramètres.|المفضلة وقوائمي في التبويبات أعلى البث المباشر، والمصادر و"اختر وشاهد" في الإعدادات.|Избранное и Мои списки – во вкладках вверху раздела «Прямой эфир»; Источники и «ВЫБЕРИ И СМОТРИ» – в настройках.
Radyo|Radio|Radio|Radio|الراديو|Радио
Türkiye ve dünya radyoları|Radio from Türkiye and the world|Radio aus der Türkei und aller Welt|Radios de Turquie et du monde|إذاعات تركيا والعالم|Радио Турции и мира
Radyo adı|Station name|Name des Senders|Nom de la radio|اسم الإذاعة|Название радиостанции
Bütün dünya|Whole world|Ganze Welt|Monde entier|العالم كله|Весь мир
Ülke seç|Choose country|Land wählen|Choisir un pays|اختيار بلد|Выбрать страну
Radyoya bağlanılıyor...|Connecting to the station...|Verbindung zum Sender...|Connexion à la radio...|جارٍ الاتصال بالإذاعة...|Подключение к радио...
Radyo çalıyor|Radio is playing|Radio läuft|Radio en cours de lecture|الراديو يعمل|Радио играет
Bu radyo şu an açılamıyor. Başka bir radyo dene.|This station cannot be opened right now. Try another one.|Dieser Radiosender ist gerade nicht erreichbar. Versuche einen anderen.|Cette radio ne peut pas être ouverte pour le moment. Essayez-en une autre.|تعذّر فتح هذه الإذاعة الآن. جرّب إذاعة أخرى.|Эта радиостанция сейчас не открывается. Попробуйте другую.
Radyoyu durdur|Stop the radio|Radio stoppen|Arrêter la radio|إيقاف الراديو|Остановить радио
Henüz favori radyon yok. Radyonun yanındaki yıldıza bas.|No favorite stations yet. Press the star next to a station.|Noch keine Lieblingssender. Drücke den Stern neben einem Sender.|Aucune radio favorite. Appuyez sur l'étoile à côté d'une radio.|لا توجد إذاعات مفضلة بعد. اضغط على النجمة بجانب الإذاعة.|Любимых радиостанций пока нет. Нажмите на звезду рядом со станцией.
Radyolar alınamadı. İnternetini denetleyip yeniden dene.|Could not load the stations. Check your internet and try again.|Radiosender konnten nicht geladen werden. Prüfe dein Internet und versuche es erneut.|Chargement des radios impossible. Vérifiez votre connexion et réessayez.|تعذّر تحميل الإذاعات. تحقق من الإنترنت وحاول مجددًا.|Не удалось загрузить радиостанции. Проверьте интернет и повторите.
Radyo bulunamadı.|No stations found.|Keine Radiosender gefunden.|Aucune radio trouvée.|لم يُعثر على إذاعات.|Радиостанции не найдены.
Radyo listesi radio-browser.info açık dizininden gelir. Yayınlar radyoların kendi ücretsiz internet yayınlarıdır.|The station list comes from the open directory radio-browser.info. The streams are the stations' own free internet broadcasts.|Die Senderliste stammt aus dem offenen Verzeichnis radio-browser.info. Es sind die eigenen kostenlosen Internet-Streams der Sender.|La liste vient de l'annuaire ouvert radio-browser.info. Ce sont les diffusions Internet gratuites des radios elles-mêmes.|قائمة الإذاعات من الدليل المفتوح radio-browser.info. البث هو البث المجاني للإذاعات نفسها عبر الإنترنت.|Список станций взят из открытого каталога radio-browser.info. Это собственные бесплатные интернет-трансляции станций.
Ana ekranda Radyo kutusuna bas. Türkiye radyoları açılır; başka bir ülke için "Ülke seç"e bas ya da radyonun adını yaz.|Press the Radio box on the home screen. Stations from Türkiye open; for another country press "Choose country" or type the station's name.
Çalan radyoyu durdurmak için aynı radyoya ya da alttaki durdurma düğmesine bas. Yıldıza basınca radyo Favoriler'e eklenir.|To stop the radio, press the same station again or the stop button at the bottom. Press the star to add a station to Favorites.
Radyo, ana ekrana dönünce de çalar. Kanal, film ya da dizi açınca susar. Radyo için IPTV aboneliği gerekmez.|The radio keeps playing when you return to the home screen. It stops when you open a channel, movie or series. You do not need an IPTV subscription for it.
Yeni Radyo bölümü: Türkiye'den ve dünyadan ücretsiz internet radyoları.|New Radio section: free internet stations from Türkiye and around the world.|Neuer Bereich Radio: kostenlose Internetradios aus der Türkei und aller Welt.|Nouvelle rubrique Radio : radios Internet gratuites de Turquie et du monde.|قسم الراديو الجديد: إذاعات إنترنت مجانية من تركيا والعالم.|Новый раздел «Радио»: бесплатные интернет-станции Турции и всего мира.
Yeni diller: Fransızca, Arapça ve Rusça.|New languages: French, Arabic and Russian.|Neue Sprachen: Französisch, Arabisch und Russisch.|Nouvelles langues : français, arabe et russe.|لغات جديدة: الفرنسية والعربية والروسية.|Новые языки: французский, арабский и русский.
Ana ekrandaki duyurular seçtiğin dilde görünür.|Announcements on the home screen appear in your language.|Mitteilungen auf der Startseite erscheinen in deiner Sprache.|Les annonces de l'accueil s'affichent dans votre langue.|تظهر إعلانات الصفحة الرئيسية بلغتك المختارة.|Объявления на главном экране показываются на выбранном языке.
Radyolar: kumandada OK artık yıldıza değil radyoya basar.|Radio: OK on the remote now opens the station instead of pressing the star.|Radio: OK auf der Fernbedienung öffnet jetzt den Sender statt den Stern zu drücken.|Radio : OK sur la télécommande ouvre maintenant la radio au lieu d'appuyer sur l'étoile.|الراديو: زر OK في جهاز التحكم يفتح الآن الإذاعة بدلًا من الضغط على النجمة.|Радио: OK на пульте теперь открывает станцию, а не нажимает звезду.
Açılmayan radyoda ikinci oynatıcı ve radyonun diğer adresi kendiliğinden denenir.|If a station does not open, a second player and the station's other address are tried automatically.|Öffnet ein Sender nicht, werden automatisch ein zweiter Player und die andere Adresse des Senders versucht.|Si une radio ne s'ouvre pas, un second lecteur et l'autre adresse de la radio sont essayés automatiquement.|إذا لم تُفتح إذاعة، يُجرَّب تلقائيًا مشغّل ثانٍ والعنوان الآخر للإذاعة.|Если станция не открывается, автоматически пробуются второй плеер и другой её адрес.
Kumandada satırdayken sağ oka basınca yıldıza geçersin; OK radyoyu favorilere ekler.|On a remote, press the right arrow on a station to reach the star; OK then adds the station to Favorites.
Yeni ana ekran: Canlı TV, Filmler, Diziler ve Radyo ekranı kaplar. Ayarlar üstteki çarkta, EPG Canlı TV içinde.|New home screen: Live TV, Movies, Series and Radio fill the screen. Settings are under the gear at the top, EPG is inside Live TV.|Neue Startseite: Live-TV, Filme, Serien und Radio füllen den Bildschirm. Einstellungen über das Zahnrad oben, EPG in Live-TV.|Nouvel écran d'accueil : TV en direct, Films, Séries et Radio remplissent l'écran. Réglages via la roue dentée en haut, EPG dans TV en direct.|شاشة رئيسية جديدة: البث المباشر والأفلام والمسلسلات والراديو تملأ الشاشة. الإعدادات من الترس في الأعلى، وEPG داخل البث المباشر.|Новый главный экран: ТВ, фильмы, сериалы и радио занимают весь экран. Настройки — под шестерёнкой вверху, EPG — внутри раздела ТВ.
Türkiye ve dünya|Türkiye and the world|Türkei und die Welt|Turquie et monde|تركيا والعالم|Турция и весь мир
Kullanıcı değiştir|Switch user|Benutzer wechseln|Changer d'utilisateur|تبديل المستخدم|Сменить пользователя
Yeni kullanıcı ekle|Add new user|Neuen Benutzer hinzufügen|Ajouter un utilisateur|إضافة مستخدم جديد|Добавить пользователя
{}: liste yüklenemedi. Daha sonra tekrar dene.|{}: the list could not be loaded. Try again later.|{}: Die Liste konnte nicht geladen werden. Versuche es später erneut.|{} : impossible de charger la liste. Réessayez plus tard.|{}: تعذّر تحميل القائمة. حاول لاحقًا.|{}: не удалось загрузить список. Повторите позже.
Oynatma hızı|Playback speed|Wiedergabegeschwindigkeit|Vitesse de lecture|سرعة التشغيل|Скорость воспроизведения
Hız: {}|Speed: {}|Tempo: {}|Vitesse : {}|السرعة: {}|Скорость: {}
Normal|Normal|Normal|Normale|عادية|Обычная
Ana ekranda Kullanıcı değiştir: büyütecin yanındaki simgeyle başka listene geç ya da yeni kullanıcı ekle.|Switch user on the home screen: use the icon next to the magnifier to change to another list or add a new user.|Benutzer wechseln auf der Startseite: Über das Symbol neben der Lupe zu einer anderen Liste wechseln oder einen Benutzer hinzufügen.|Changer d'utilisateur sur l'accueil : l'icône à côté de la loupe permet de passer à une autre liste ou d'ajouter un utilisateur.|تبديل المستخدم في الشاشة الرئيسية: انتقل إلى قائمة أخرى أو أضف مستخدمًا من الرمز بجانب العدسة.|Смена пользователя на главном экране: значок рядом с лупой открывает другой список или добавляет пользователя.
Film ve dizilerde oynatma hızı: yavaş oynat ya da 2 kata kadar hızlandır.|Playback speed for movies and series: slow down or speed up to 2x.|Wiedergabegeschwindigkeit für Filme und Serien: langsamer oder bis zu 2x schneller.|Vitesse de lecture des films et séries : ralentir ou accélérer jusqu'à 2x.|سرعة تشغيل الأفلام والمسلسلات: أبطئ أو سرّع حتى الضعف.|Скорость фильмов и сериалов: замедление или ускорение до 2x.
Listeler arasında hızlı geçmek için ana ekranda büyütecin yanındaki kullanıcı simgesine bas ve listeni seç.|To switch between lists quickly, press the user icon next to the magnifier on the home screen and choose your list.
Oynatma hızını değiştirmek için hız simgesine bas ve 0.5x ile 2x arasında seç. Yeni bir film ya da bölüm normal hızda başlar.|To change the playback speed, press the speed icon and choose between 0.5x and 2x. A new movie or episode starts at normal speed.
Televizyonda yazı yazmak için uygulamanın kendi klavyesi: cihazın klavyesi açılmayan televizyonlarda da (ör. Vestel) kumandayla yazabilirsin.|A built-in keyboard for TVs: type with the remote even on TVs where the device keyboard does not open (e.g. Vestel).|Eigene Bildschirmtastatur für Fernseher: Tippe mit der Fernbedienung, auch wenn die Gerätetastatur nicht erscheint (z. B. Vestel).|Clavier intégré pour téléviseurs : écrivez avec la télécommande même si le clavier de l'appareil ne s'ouvre pas (p. ex. Vestel).|لوحة مفاتيح مدمجة للتلفاز: اكتب بجهاز التحكم حتى إن لم تُفتح لوحة مفاتيح الجهاز (مثل Vestel).|Встроенная клавиатура для телевизоров: печатайте пультом, даже если клавиатура устройства не открывается (например, Vestel).
Televizyonda yazı yazma|Typing on a TV
Kumandayla ekran klavyesi|On-screen keyboard with the remote
Yazı alanına gelip OK'e bas. Açılan klavyede oklarla gez, OK ile harf seç, bitince Tamam'a bas.|Go to the text field and press OK. Move around the keyboard with the arrows, press OK to choose a letter and press OK on the last key when you finish.
Yukarı ok simgesi büyük harfe, #+= işaretlere geçer. Silme tuşunu basılı tutarsan arka arkaya siler.|The up arrow key switches to capital letters, #+= to symbols. Hold the delete key to erase continuously.
Klavye simgesi televizyonun kendi klavyesini açar. O açılmazsa OK'e yeniden bas, uygulamanın klavyesi gelir.|The keyboard icon opens the TV's own keyboard. If it does not open, press OK again to get the app's keyboard.
Adı büyük harfle yazılmış YETİŞKİN ve EROTİK grupları da şifreyle gizlenir.|Groups named YETİŞKİN or EROTİK in capital letters are now hidden by the PIN too.|Auch in Großbuchstaben geschriebene Gruppen wie YETİŞKİN und EROTİK werden jetzt per PIN ausgeblendet.|Les groupes écrits en majuscules, comme YETİŞKİN et EROTİK, sont eux aussi masqués par le code.|المجموعات المكتوبة بأحرف كبيرة مثل YETİŞKİN و EROTİK تُخفى الآن أيضًا برمز القفل.|Группы с названиями заглавными буквами, например YETİŞKİN и EROTİK, теперь тоже скрываются паролем.
Güncelleme indirilirken bağlantı kesilirse pencere takılı kalmaz, Yeniden dene çıkar.|If the connection drops while an update is downloading, the window no longer gets stuck; Try again appears.|Bricht die Verbindung beim Laden eines Updates ab, hängt das Fenster nicht mehr; du kannst es erneut versuchen.|Si la connexion est coupée pendant le téléchargement d'une mise à jour, la fenêtre ne reste plus bloquée ; vous pouvez réessayer.|إذا انقطع الاتصال أثناء تنزيل التحديث فلن تتجمد النافذة، ويمكنك إعادة المحاولة.|Если при загрузке обновления связь прервётся, окно больше не зависнет: можно будет повторить.
İnternet hız testi durdurulunca ya da yarıda kalınca hâlâ ölçüyormuş gibi görünmez.|A stopped or unfinished internet speed test no longer looks as if it were still measuring.|Ein gestoppter oder abgebrochener Geschwindigkeitstest sieht nicht mehr so aus, als würde er noch messen.|Un test de vitesse arrêté ou interrompu ne semble plus être encore en cours.|اختبار سرعة الإنترنت المتوقف أو غير المكتمل لم يعد يبدو كأنه ما زال يقيس.|Остановленный или прерванный тест скорости больше не выглядит так, будто измерение продолжается.
Yayın rehberinde Rusça, Arapça gibi adı Latin harfli olmayan kanallar başka kanalın programını göstermez.|In the TV guide, channels whose names are not in Latin letters, such as Russian or Arabic ones, no longer show another channel's programme.|Im Programmführer zeigen Sender mit nicht lateinischem Namen, etwa russische oder arabische, nicht mehr das Programm eines anderen Senders.|Dans le guide, les chaînes dont le nom n'est pas en lettres latines, par exemple russes ou arabes, n'affichent plus le programme d'une autre chaîne.|في دليل البرامج لن تعرض القنوات التي لا يُكتب اسمها بحروف لاتينية، مثل الروسية أو العربية، برنامج قناة أخرى.|В программе передач каналы с названиями не латиницей, например русские или арабские, больше не показывают программу другого канала.
Radyo ve SEÇ İZLE'de "Daha fazla göster", arama kutusuna yeni yazılanı değil, ekrandaki aramayı sürdürür.|In Radio and SEÇ İZLE, "Show more" continues the search on the screen, not the text newly typed in the search box.|In Radio und SEÇ İZLE setzt „Mehr anzeigen“ die angezeigte Suche fort, nicht den neu eingegebenen Text.|Dans Radio et SEÇ İZLE, « Afficher plus » poursuit la recherche affichée, et non le texte que vous venez de saisir.|في الراديو و SEÇ İZLE يتابع خيار "عرض المزيد" البحث المعروض على الشاشة، لا النص المكتوب حديثًا في مربع البحث.|В разделах «Радио» и SEÇ İZLE кнопка «Показать ещё» продолжает поиск, показанный на экране, а не новый текст в строке поиска.
Hava durumu konumunu değiştirince eski şehrin havası yeni şehrin adıyla görünmez.|After you change the weather location, the old city's weather no longer appears under the new city's name.|Nach dem Ändern des Wetter-Standorts erscheint nicht mehr das Wetter der alten Stadt unter dem neuen Namen.|Après un changement de lieu, la météo de l'ancienne ville ne s'affiche plus sous le nom de la nouvelle.|بعد تغيير موقع الطقس لن يظهر طقس المدينة القديمة باسم المدينة الجديدة.|После смены места погода старого города больше не показывается под названием нового.
"Oynatma ayarlarını sıfırla" artık yalnızca oynatma ayarlarını sıfırlar; güncelleme ve rehber seçimlerin korunur.|"Reset playback settings" now resets only playback settings; your update and guide choices are kept.|„Wiedergabe-Einstellungen zurücksetzen“ setzt nur noch die Wiedergabe zurück; deine Einstellungen für Updates und Programmführer bleiben.|« Réinitialiser les réglages de lecture » ne concerne plus que la lecture ; vos choix de mise à jour et de guide sont conservés.|خيار "إعادة ضبط إعدادات التشغيل" يعيد الآن ضبط إعدادات التشغيل فقط، وتبقى اختياراتك للتحديث والدليل.|«Сбросить настройки воспроизведения» теперь сбрасывает только воспроизведение; настройки обновлений и программы передач сохраняются.
Günlük güncellemede filmler ya da diziler alınamazsa listeden silinmez, öncekiler kalır.|If movies or series cannot be fetched during the daily update, they are no longer removed; the previous ones stay.|Können Filme oder Serien beim täglichen Update nicht geladen werden, verschwinden sie nicht mehr; die bisherigen bleiben.|Si les films ou les séries ne peuvent pas être récupérés lors de la mise à jour quotidienne, ils ne disparaissent plus ; les précédents restent.|إذا تعذّر جلب الأفلام أو المسلسلات في التحديث اليومي فلن تُحذف من القائمة، بل تبقى السابقة.|Если при ежедневном обновлении фильмы или сериалы не загрузились, они не исчезают: остаются прежние.
M3U sunucusu boş ya da hatalı yanıt verirse kayıtlı kanal listen kaybolmaz.|If the M3U server sends an empty or faulty reply, your saved channel list is not lost.|Antwortet der M3U-Server leer oder fehlerhaft, geht deine gespeicherte Senderliste nicht verloren.|Si le serveur M3U renvoie une réponse vide ou erronée, votre liste de chaînes enregistrée n'est pas perdue.|إذا أرسل خادم M3U ردًا فارغًا أو خاطئًا فلن تفقد قائمة القنوات المحفوظة.|Если сервер M3U пришлёт пустой или ошибочный ответ, сохранённый список каналов не пропадёт.
Altyazı ararken film adındaki "Altyazılı" sözü aramaya karışmaz, altyazı daha kolay bulunur.|When searching for subtitles, the word "Altyazılı" (subtitled) in a film title is ignored, so subtitles are easier to find.|Bei der Untertitelsuche wird das Wort „Altyazılı“ (mit Untertiteln) im Filmtitel ignoriert; Untertitel werden leichter gefunden.|Lors de la recherche de sous-titres, le mot « Altyazılı » (sous-titré) dans le titre du film est ignoré ; les sous-titres se trouvent plus facilement.|عند البحث عن الترجمة يتم تجاهل كلمة "Altyazılı" (مترجم) في اسم الفيلم، فيسهل العثور على الترجمة.|При поиске субтитров слово «Altyazılı» (с субтитрами) в названии фильма не учитывается, поэтому субтитры найти легче.
Canlı kanalda bağlantı kesilince görüntü donup kalmaz, kanala kendiliğinden yeniden bağlanılır.|When a live channel loses its connection, the picture no longer freezes; the app reconnects by itself.|Bricht die Verbindung eines Live-Senders ab, friert das Bild nicht mehr ein; die App verbindet sich von selbst neu.|Quand une chaîne en direct perd la connexion, l'image ne reste plus figée ; l'application se reconnecte d'elle-même.|عند انقطاع الاتصال بقناة مباشرة لا تتجمد الصورة، بل يعيد التطبيق الاتصال تلقائيًا.|При обрыве связи с каналом изображение больше не зависает: приложение само подключается заново.
Yeniden bağlanılamazsa donuk görüntü yerine açıklama ve Tekrar dene çıkar.|If it cannot reconnect, a message and Try again appear instead of a frozen picture.|Gelingt das nicht, erscheinen statt des Standbilds ein Hinweis und Erneut versuchen.|Si la reconnexion échoue, un message et Réessayer s'affichent au lieu d'une image figée.|إذا تعذرت إعادة الاتصال، تظهر رسالة وزر إعادة المحاولة بدلًا من صورة متجمدة.|Если подключиться не удалось, вместо застывшего кадра появятся пояснение и кнопка повтора.
Küçük Android dosyasında (arm64) güncellemenin kurulmaması düzeltildi. Bu sürümde "Uygulama yüklenmedi" çıkarsa SFBETA'yı bir kez silip yeniden kur.|Fixed updates not installing with the small Android file (arm64). If this version says "App not installed", remove SFBETA once and install it again.|Behoben: Updates ließen sich mit der kleinen Android-Datei (arm64) nicht installieren. Erscheint bei dieser Version "App nicht installiert", entferne SFBETA einmal und installiere es neu.|Correction : les mises à jour ne s'installaient pas avec le petit fichier Android (arm64). Si « Application non installée » s'affiche pour cette version, supprimez SFBETA une fois puis réinstallez-le.|إصلاح عدم تثبيت التحديثات مع ملف أندرويد الصغير (arm64). إذا ظهر "لم يتم تثبيت التطبيق" في هذا الإصدار، احذف SFBETA مرة واحدة ثم ثبّته من جديد.|Исправлено: обновления не устанавливались с маленьким файлом Android (arm64). Если для этой версии появится «Приложение не установлено», один раз удалите SFBETA и установите заново.
''';
