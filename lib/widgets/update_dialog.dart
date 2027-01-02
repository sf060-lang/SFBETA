import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n.dart';
import '../services/updater.dart';
import '../state/iptv_controller.dart';
import '../theme.dart';

/// Yeni sürümü gösterir; Android'de indirip sistem yükleyicisini açar,
/// diğer platformlarda indirme sayfasını açar.
Future<void> showUpdateDialog(BuildContext context) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => IptvScope(
      controller: IptvScope.of(context),
      child: const _UpdateDialog(),
    ),
  );
}

enum _Step { ready, needPermission, downloading, installing, error }

class _UpdateDialog extends StatefulWidget {
  const _UpdateDialog();

  @override
  State<_UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<_UpdateDialog> {
  _Step _step = _Step.ready;
  double _progress = 0;
  String? _error;

  bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> _start() async {
    final c = IptvScope.of(context);
    if (!_android) {
      await launchUrl(Uri.parse(Updater.pageUrl),
          mode: LaunchMode.externalApplication);
      if (mounted) Navigator.pop(context);
      return;
    }
    try {
      if (!await c.updater.canInstall()) {
        setState(() => _step = _Step.needPermission);
        return;
      }
      setState(() {
        _step = _Step.downloading;
        _progress = 0;
      });
      final File apk = await c.updater.downloadApk(c.appBuild, (p) {
        if (mounted) setState(() => _progress = p);
      });
      setState(() => _step = _Step.installing);
      await c.updater.install(apk);
    } catch (e) {
      // Pencere indirme sürerken Geri ile kapatılmış olabilir.
      if (!mounted) return;
      setState(() {
        _step = _Step.error;
        _error = '$e'.replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _openPermission() async {
    final c = IptvScope.of(context);
    final ok = await c.updater.openInstallSettings();
    if (!ok && mounted) {
      setState(() {
        _step = _Step.error;
        _error =
            'Ayar ekranı açılamadı. Ayarlar > Uygulamalar > SFBETA > Bilinmeyen uygulamaları yükle iznini aç ve yeniden dene.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    final u = c.availableUpdate;
    final List<Widget> body;
    final List<Widget> actions;

    switch (_step) {
      case _Step.ready:
        body = [
          Text('Yeni sürüm: ${u?.version ?? ''}',
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          Text('Yüklü sürüm: ${c.appVersion}'),
          if (u != null && u.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text('Neler değişti?',
                style: TextStyle(fontWeight: FontWeight.bold)),
            for (final line in u.notes.split('\n'))
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(line),
              ),
          ],
          const SizedBox(height: 8),
          Text(_android
              ? 'İndirme bitince Android kurulum ekranı açılır; orada Yükle\'ye bas. Listelerin ve ayarların korunur.'
              : 'İndirme sayfası tarayıcıda açılır.'),
        ];
        actions = [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Sonra')),
          FilledButton.icon(
            autofocus: true,
            onPressed: _start,
            icon: const Icon(Icons.system_update_alt_rounded),
            label: Text(_android ? 'İndir ve kur' : 'Sayfayı aç'),
          ),
        ];
      case _Step.needPermission:
        body = const [
          Text(
              'Güncellemeyi kurmak için SFBETA\'ya "Bilinmeyen uygulamaları yükle" izni vermen gerekiyor. '
              'İzin ekranında SFBETA için izni aç, sonra Geri\'ye basıp "Yeniden dene"yi seç.'),
        ];
        actions = [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Vazgeç')),
          OutlinedButton(onPressed: _start, child: const Text('Yeniden dene')),
          FilledButton(
              autofocus: true,
              onPressed: _openPermission,
              child: const Text('İzni aç')),
        ];
      case _Step.downloading:
        body = [
          const Text('Yeni sürüm indiriliyor...'),
          const SizedBox(height: 12),
          LinearProgressIndicator(value: _progress > 0 ? _progress : null),
          const SizedBox(height: 6),
          Text('%${(_progress * 100).round()}'),
        ];
        actions = const [];
      case _Step.installing:
        body = const [
          Text(
              'Kurulum ekranı açıldı. Yükle\'ye bas; kurulum bitince SFBETA\'yı yeniden aç.'),
        ];
        actions = [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Kapat')),
          OutlinedButton(
              onPressed: _start, child: const Text('Kurulumu yeniden aç')),
        ];
      case _Step.error:
        body = [Text('Güncelleme yapılamadı: ${_error ?? ''}')];
        actions = [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Kapat')),
          FilledButton(
              autofocus: true,
              onPressed: _start,
              child: const Text('Yeniden dene')),
        ];
    }

    return AlertDialog(
      backgroundColor: SfColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Row(children: [
        Icon(Icons.system_update_rounded, color: SfColors.green),
        SizedBox(width: 8),
        Text('Güncelleme'),
      ]),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: body,
        ),
      ),
      actions: actions,
    );
  }
}
