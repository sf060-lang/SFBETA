import '../models/models.dart';

final _url = RegExp(r"""[a-z][a-z0-9+.-]*://[^\s'"<>]+""", caseSensitive: false);

/// Ekranda gösterilecek hata metninden yayın adreslerini çıkarır. Adreslerde
/// kullanıcı adı ve parola bulunur; ekran fotoğrafıyla paylaşılmasın.
String withoutAddresses(String text) {
  final clean = text.replaceAll(_url, '[adres]');
  // Adres verilmeden yapılan derlemede boştur.
  final host = Uri.parse(IptvSource.subscriptionServer).host;
  return host.isEmpty ? clean : clean.replaceAll(host, '[adres]');
}
