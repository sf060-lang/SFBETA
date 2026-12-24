import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../services/changelog.dart';
import '../state/iptv_controller.dart';
import '../theme.dart';
import '../widgets/focus_card.dart';

/// Sürümlerde nelerin değiştiğini gösterir.
class WhatsNewScreen extends StatelessWidget {
  final List<Release> releases;

  /// Güncellemeden sonra kendiliğinden mi açıldı?
  final bool afterUpdate;
  const WhatsNewScreen(
      {super.key, required this.releases, this.afterUpdate = false});

  static Future<void> openAll(BuildContext context) async {
    final all = await loadReleases();
    if (!context.mounted) return;
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => WhatsNewScreen(releases: all)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Yenilikler')),
        body: GradientBackground(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 32),
                children: [
                  if (afterUpdate)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(12, 4, 12, 10),
                      child: Text('SFBETA güncellendi. İşte değişenler:',
                          style: TextStyle(
                              fontSize: 19, fontWeight: FontWeight.w700)),
                    ),
                  for (final (i, r) in releases.indexed)
                    FocusCard(
                      autofocus: i == 0,
                      padding: const EdgeInsets.all(16),
                      // Boş işlev kartı kumandayla gezilebilir yapar.
                      onTap: () {},
                      builder: (context, _) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Sürüm ${r.version}',
                              style: const TextStyle(
                                  color: SfColors.yellow,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800)),
                          for (final change in r.changes)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 3),
                                    child: Icon(Icons.check_circle_rounded,
                                        size: 18, color: SfColors.green),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(change,
                                        style: const TextStyle(
                                            fontSize: 16, height: 1.35)),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (afterUpdate)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: FilledButton(
                          onPressed: () => Navigator.maybePop(context),
                          child: const Text('Tamam')),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
}

/// Güncellemeden sonraki ilk açılışta yenilikler ekranını bir kez açar.
class WhatsNewGate extends StatefulWidget {
  final Widget child;
  const WhatsNewGate({super.key, required this.child});

  @override
  State<WhatsNewGate> createState() => _WhatsNewGateState();
}

class _WhatsNewGateState extends State<WhatsNewGate> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final c = IptvScope.of(context);
    if (c.whatsNew.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Kullanıcı bu arada başka ekrana geçtiyse dönünce gösterilir.
      if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
      final releases = c.takeWhatsNew();
      if (releases.isEmpty) return;
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) =>
                  WhatsNewScreen(releases: releases, afterUpdate: true)));
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
