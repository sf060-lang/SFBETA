import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../services/privacy.dart';
import '../state/iptv_controller.dart';
import '../widgets/focus_card.dart';
import '../widgets/tv_field.dart';
import 'iptv_screen.dart';
import '../theme.dart';

/// Kayıtlı IPTV kaynakları ve yeni kaynak ekleme.
class SourcesScreen extends StatelessWidget {
  const SourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Kaynaklar')),
      floatingActionButton: c.sources.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const LoginChoiceScreen())),
              icon: const Icon(Icons.add),
              label: const Text('Kaynak ekle'),
            ),
      body: c.sources.isEmpty
          ? const LoginChoice()
          : ListView(
              children: [
                for (final s in c.sources)
                  ListTile(
                    leading: Icon(s.subscription
                        ? Icons.workspace_premium_rounded
                        : s.type == SourceType.m3u
                            ? Icons.list_alt
                            : Icons.dns_outlined),
                    title: Text(s.name),
                    subtitle: Text(s.subscription
                        ? 'SFBETA Aboneliği · ${s.username}'
                        : s.type == SourceType.m3u
                            ? 'M3U listesi'
                            : 'Xtream · ${s.username}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (c.active?.id == s.id)
                          const Icon(Icons.check_circle, color: Colors.green),
                        IconButton(
                          style: tvIconStyle,
                          tooltip: tr('Sil'),
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Kaynak silinsin mi?'),
                                content: Text(s.name),
                                actions: [
                                  TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text('Vazgeç')),
                                  FilledButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text('Sil')),
                                ],
                              ),
                            );
                            if (ok == true) await c.removeSource(s);
                          },
                        ),
                      ],
                    ),
                    onTap: () async {
                      c.select(s);
                      if (context.mounted) {
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const IptvScreen()));
                      }
                    },
                  ),
              ],
            ),
    );
  }
}

/// Giriş türü seçimi: SFBETA aboneliği ya da başka bir liste.
class LoginChoiceScreen extends StatelessWidget {
  const LoginChoiceScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Giriş türünü seç')),
        body: const LoginChoice(),
      );
}

class LoginChoice extends StatelessWidget {
  const LoginChoice({super.key});

  @override
  Widget build(BuildContext context) {
    Widget card(String title, String text, IconData icon, List<Color> colors,
            {required bool subscription}) =>
        FocusCard(
          autofocus: subscription,
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.all(20),
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => AddSourceScreen(subscription: subscription))),
          builder: (context, focused) => Row(children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: colors),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: Colors.white, size: 34),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(text, style: const TextStyle(fontSize: 15)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 30),
          ]),
        );

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(children: [
            card('SFBETA Aboneliği', 'Kullanıcı adın ve parolanla giriş yap.',
                Icons.workspace_premium_rounded, SfColors.palette[0],
                subscription: true),
            card(
                'Başka liste ya da sunucu',
                'Kendi M3U bağlantını, dosyanı ya da Xtream bilgilerini gir.',
                Icons.dns_rounded,
                SfColors.palette[2],
                subscription: false),
          ]),
        ),
      ),
    );
  }
}

class AddSourceScreen extends StatefulWidget {
  /// SFBETA aboneliği girişi: yalnızca liste adı, kullanıcı adı ve parola.
  final bool subscription;
  const AddSourceScreen({super.key, this.subscription = false});

  @override
  State<AddSourceScreen> createState() => _AddSourceScreenState();
}

class _AddSourceScreenState extends State<AddSourceScreen> {
  SourceType _type = SourceType.xtream;
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
      text: widget.subscription ? 'SFBETA' : 'IPTV listem');
  final _m3u = TextEditingController();
  final _server = TextEditingController();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  final _epg = TextEditingController();
  bool _busy = false;
  bool _hidePass = true;

  Future<void> _pickFile() async {
    final r = await FilePicker.pickFiles(
      type: FileType.any,
      dialogTitle: 'M3U dosyası seç',
    );
    final path = r.isEmpty ? null : r.first.path;
    if (path != null) setState(() => _m3u.text = path);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final c = IptvScope.of(context);
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final src = widget.subscription
        ? IptvSource.subscription(
            id: id,
            name: _name.text.trim(),
            username: _user.text.trim(),
            password: _pass.text.trim(),
          )
        : IptvSource(
            id: id,
            name: _name.text.trim(),
            type: _type,
            m3uUrl: _type == SourceType.m3u ? _m3u.text.trim() : null,
            server: _type == SourceType.xtream ? _server.text.trim() : null,
            username: _type == SourceType.xtream ? _user.text.trim() : null,
            password: _type == SourceType.xtream ? _pass.text : null,
            epgUrl: _epg.text.trim().isEmpty ? null : _epg.text.trim(),
          );
    try {
      await c.addSource(src);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const IptvScreen()),
        (r) => r.isFirst,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:
              Text(withoutAddresses(
                  '${widget.subscription ? 'Giriş yapılamadı' : 'Eklenemedi'}: '
                  '${'$e'.replaceFirst('Exception: ', '')}'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? tr('Bu alan gerekli') : null;

  @override
  Widget build(BuildContext context) {
    final sub = widget.subscription;
    final passLabel = sub ? 'Parola' : 'Şifre';
    return Scaffold(
      appBar: AppBar(
          title: Text(sub ? 'SFBETA Aboneliği' : 'Başka liste ya da sunucu')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (!sub) SegmentedButton<SourceType>(
              segments: const [
                ButtonSegment(
                    value: SourceType.xtream,
                    icon: Icon(Icons.dns_outlined),
                    label: Text('Xtream Codes')),
                ButtonSegment(
                    value: SourceType.m3u,
                    icon: Icon(Icons.list_alt),
                    label: Text('M3U')),
              ],
              selected: {_type},
              onSelectionChanged: (v) => setState(() => _type = v.first),
            ),
            if (!sub) const SizedBox(height: 16),
            TvField(
                key: const ValueKey('Liste adı'),
                label: 'Liste adı',
                builder: (context, node) => TextFormField(
                      focusNode: node,
                      controller: _name,
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) =>
                          FocusScope.of(context).nextFocus(),
                      decoration: InputDecoration(labelText: tr('Liste adı')),
                      validator: _required,
                    )),
            const SizedBox(height: 12),
            if (_type == SourceType.m3u) ...[
              TvField(
                  key: const ValueKey('M3U bağlantısı ya da dosya'),
                  label: 'M3U bağlantısı ya da dosya',
                  builder: (context, node) => TextFormField(
                        focusNode: node,
                        controller: _m3u,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) =>
                            FocusScope.of(context).nextFocus(),
                        decoration: InputDecoration(
                          labelText: tr('M3U bağlantısı ya da dosya'),
                          hintText: tr('http://... veya dosya seç'),
                          suffixIcon: IconButton(
                            style: tvIconStyle,
                            tooltip: tr('Dosya seç'),
                            icon: const Icon(Icons.folder_open),
                            onPressed: _pickFile,
                          ),
                        ),
                        validator: _required,
                      )),
            ] else ...[
              if (!sub) TvField(
                  key: const ValueKey('Sunucu adresi'),
                  label: 'Sunucu adresi',
                  builder: (context, node) => TextFormField(
                        focusNode: node,
                        controller: _server,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) =>
                            FocusScope.of(context).nextFocus(),
                        decoration: InputDecoration(
                            labelText: tr('Sunucu adresi'),
                            hintText: tr('http://sunucu.com:8080')),
                        keyboardType: TextInputType.url,
                        validator: _required,
                      )),
              if (!sub) const SizedBox(height: 12),
              TvField(
                  key: const ValueKey('Kullanıcı adı'),
                  label: 'Kullanıcı adı',
                  builder: (context, node) => TextFormField(
                        focusNode: node,
                        controller: _user,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) =>
                            FocusScope.of(context).nextFocus(),
                        decoration:
                            InputDecoration(labelText: tr('Kullanıcı adı')),
                        validator: _required,
                      )),
              const SizedBox(height: 12),
              TvField(
                  key: ValueKey(passLabel),
                  label: passLabel,
                  builder: (context, node) => TextFormField(
                        focusNode: node,
                        controller: _pass,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) =>
                            FocusScope.of(context).nextFocus(),
                        obscureText: _hidePass,
                        decoration: InputDecoration(
                          labelText: tr(passLabel),
                          suffixIcon: IconButton(
                            style: tvIconStyle,
                            icon: Icon(_hidePass
                                ? Icons.visibility
                                : Icons.visibility_off),
                            onPressed: () =>
                                setState(() => _hidePass = !_hidePass),
                          ),
                        ),
                        validator: _required,
                      )),
            ],
            if (!sub) const SizedBox(height: 12),
            if (!sub) TvField(
                key: const ValueKey(
                    'Yayın rehberi (XMLTV) bağlantısı – isteğe bağlı'),
                label: 'Yayın rehberi (XMLTV) bağlantısı – isteğe bağlı',
                builder: (context, node) => TextFormField(
                      focusNode: node,
                      controller: _epg,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) =>
                          FocusScope.of(context).nextFocus(),
                      decoration: InputDecoration(
                        labelText:
                            tr('Yayın rehberi (XMLTV) bağlantısı – isteğe bağlı'),
                        helperText:
                            tr('Boş bırakırsan listedeki ya da sunucudaki rehber kullanılır.'),
                      ),
                    )),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _busy ? null : _save,
              icon: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Icon(sub ? Icons.login_rounded : Icons.save),
              label: Text(sub ? 'Giriş yap' : 'Kaydet ve aç'),
            ),
            const SizedBox(height: 12),
            const Text(
              'Bilgilerin yalnızca bu cihazda, şifreli olarak saklanır.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
