import '../models/models.dart';

final _url = RegExp(r"""[a-z][a-z0-9+.-]*://[^\s'"<>]+""", caseSensitive: false);

/// Ekranda gösterilecek hata metninden yayın adreslerini çıkarır. Adreslerde
/// kullanıcı adı ve parola bulunur; ekran fotoğrafıyla paylaşılmasın.
String withoutAddresses(String text) => text
    .replaceAll(_url, '[adres]')
    .replaceAll(Uri.parse(IptvSource.subscriptionServer).host, '[adres]');
