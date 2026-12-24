import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../services/vpn.dart';
import '../theme.dart';
import '../widgets/focus_card.dart';

/// Ücretsiz VPN uygulamalarını kurdurur, açar ve VPN'in durumunu gösterir.
class VpnScreen extends StatefulWidget {
  const VpnScreen({super.key});

  @override
  State<VpnScreen> createState() => _VpnScreenState();
}

class _VpnScreenState extends State<VpnScreen> with WidgetsBindingObserver {
  bool? _active;
  final _installed = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// VPN uygulamasından dönünce durum yenilenir.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final active = await Vpn.active();
    final installed = <String>{
      for (final a in vpnApps)
        if (await Vpn.installed(a)) a.package
    };
    if (!mounted) return;
    setState(() {
      _active = active;
      _installed
        ..clear()
        ..addAll(installed);
    });
  }

  Future<void> _open(VpnApp app) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await Vpn.open(app)) {
      messenger.showSnackBar(const SnackBar(
          content: Text(
              'Bu cihazda bağlantıyı açacak bir uygulama yok. Telefonundan deneyebilirsin.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = _active;
    return Scaffold(
      appBar: AppBar(title: const Text('Ücretsiz VPN')),
      body: GradientBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 32),
              children: [
                if (active != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    child: Row(children: [
                      Icon(
                          active
                              ? Icons.verified_user_rounded
                              : Icons.shield_outlined,
                          color: active ? SfColors.green : Colors.white54,
                          size: 34),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(active ? 'VPN açık' : 'VPN kapalı',
                            style: const TextStyle(
                                fontSize: 19, fontWeight: FontWeight.w800)),
                      ),
                    ]),
                  ),
                for (final (i, app) in vpnApps.indexed)
                  FocusCard(
                    autofocus: i == 0,
                    padding: const EdgeInsets.all(14),
                    onTap: () => _open(app),
                    builder: (context, _) => Row(children: [
                      const Icon(Icons.vpn_key_rounded,
                          size: 32, color: SfColors.cyan),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(app.name,
                                translate: false,
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(height: 3),
                            Text(app.about,
                                style: const TextStyle(
                                    fontSize: 14, height: 1.35)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(_installed.contains(app.package) ? 'Aç' : 'Kur',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                    ]),
                  ),
                for (final note in const [
                  'VPN\'i kendi uygulamasında bağla, sonra SFBETA\'ya dön. VPN açıkken SFBETA\'nın bağlantısı da ondan geçer.',
                  'VPN hızı düşürebilir. Yayın donarsa VPN\'i kapatıp yeniden dene.',
                  'Bazı IPTV sunucuları yurt dışı bağlantıları kabul etmez. VPN açıkken kanallar açılmazsa önce VPN\'i kapat.',
                  'Bu uygulamalar SFBETA\'ya ait değildir; koşullarını kendi sağlayıcıları belirler. Bulunduğun ülkede bazıları engellenmiş olabilir.',
                ])
                  FocusCard(
                    padding: const EdgeInsets.all(12),
                    // Boş işlev, notun kumandayla okunmasını sağlar.
                    onTap: () {},
                    builder: (context, _) => Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline_rounded, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(note,
                              style:
                                  const TextStyle(fontSize: 14, height: 1.35)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
