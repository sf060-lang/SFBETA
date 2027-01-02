import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../services/speed_test.dart';
import '../theme.dart';

/// İnternet hız testi ekranı.
class SpeedTestScreen extends StatefulWidget {
  final SpeedTest Function()? newTest;
  const SpeedTestScreen({super.key, this.newTest});

  @override
  State<SpeedTestScreen> createState() => _SpeedTestScreenState();
}

class _SpeedTestScreenState extends State<SpeedTestScreen> {
  SpeedTest? _test;
  SpeedProgress? _p;
  String? _error;
  bool get _running => _test != null;

  @override
  void dispose() {
    _test?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final t = widget.newTest?.call() ?? SpeedTest();
    setState(() {
      _test = t;
      _p = const SpeedProgress(phase: 'ping');
      _error = null;
    });
    try {
      await t.run((p) {
        if (mounted && _test == t) setState(() => _p = p);
      });
    } on SpeedTestException catch (e) {
      if (mounted && _test == t) setState(() => _error = e.message);
    } catch (_) {
      if (mounted && _test == t) {
        setState(() => _error = 'Test tamamlanamadı. Tekrar dene.');
      }
    } finally {
      if (mounted && _test == t) setState(() => _test = null);
    }
  }

  void _stop() {
    _test?.cancel();
    setState(() {
      _test = null;
      _error = 'Test durduruldu.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = _p;
    // Durdurulan ya da yarıda kalan test hâlâ ölçüyormuş gibi görünmesin.
    final phase = _running || p?.phase == 'done' ? p?.phase : null;
    final phaseText = switch (phase) {
      'ping' => 'Gecikme ölçülüyor...',
      'download' => 'İndirme hızı ölçülüyor...',
      'upload' => 'Yükleme hızı ölçülüyor...',
      'done' => 'Test tamamlandı',
      _ => 'Bağlantının IPTV için ne kadar uygun olduğunu öğren.',
    };
    final big = _running && (p?.phase == 'download' || p?.phase == 'upload')
        ? p!.current
        : p?.downloadMbps;
    return Scaffold(
      appBar: AppBar(title: const Text('İnternet hız testi')),
      body: GradientBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: SfColors.brand,
                      boxShadow: [
                        BoxShadow(
                            color: SfColors.pink.withValues(alpha: 0.45),
                            blurRadius: 30),
                      ],
                    ),
                    child: Stack(alignment: Alignment.center, children: [
                      if (_running)
                        SizedBox(
                          width: 200,
                          height: 200,
                          child: CircularProgressIndicator(
                            value: p == null || p.phase == 'ping'
                                ? null
                                : p.progress,
                            strokeWidth: 8,
                            color: Colors.white,
                            backgroundColor: Colors.white24,
                          ),
                        ),
                      Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(
                          big == null ? '--' : big.toStringAsFixed(1),
                          style: const TextStyle(
                              fontSize: 52,
                              fontWeight: FontWeight.w900,
                              color: Colors.white),
                        ),
                        const Text('Mbps',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 16)),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  Text(phaseText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      _Stat(
                          icon: Icons.network_ping_rounded,
                          label: 'Gecikme',
                          value: p?.pingMs == null
                              ? '--'
                              : '${p!.pingMs!.round()} ms',
                          color: SfColors.cyan),
                      _Stat(
                          icon: Icons.download_rounded,
                          label: 'İndirme',
                          value: p?.downloadMbps == null
                              ? '--'
                              : '${p!.downloadMbps!.toStringAsFixed(1)} Mbps',
                          color: SfColors.green),
                      _Stat(
                          icon: Icons.upload_rounded,
                          label: 'Yükleme',
                          value: p?.uploadMbps == null
                              ? (p?.phase == 'done' ? 'ölçülemedi' : '--')
                              : '${p!.uploadMbps!.toStringAsFixed(1)} Mbps',
                          color: SfColors.orange),
                    ],
                  ),
                  if (p?.phase == 'done' && p?.downloadMbps != null) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(children: [
                        const Icon(Icons.live_tv_rounded,
                            color: SfColors.yellow),
                        const SizedBox(width: 10),
                        Expanded(child: Text(iptvVerdict(p!.downloadMbps!))),
                      ]),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    Text(_error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: SfColors.orange)),
                  ],
                  const SizedBox(height: 22),
                  _running
                      ? OutlinedButton.icon(
                          autofocus: true,
                          onPressed: _stop,
                          icon: const Icon(Icons.stop_rounded),
                          label: const Text('Durdur'),
                        )
                      : FilledButton.icon(
                          autofocus: true,
                          style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 28, vertical: 16)),
                          onPressed: _start,
                          icon: const Icon(Icons.speed_rounded),
                          label: Text(
                              p == null ? 'Testi başlat' : 'Yeniden test et'),
                        ),
                  const SizedBox(height: 12),
                  const Text(
                    'Ölçüm Cloudflare hız sunucularıyla yapılır; IPTV sağlayıcının sunucusunun hızı farklı olabilir.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _Stat(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Column(children: [
        Icon(icon, color: color),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white70)),
        Text(value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ]),
    );
  }
}
