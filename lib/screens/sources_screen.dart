import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/iptv_controller.dart';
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AddSourceScreen())),
        icon: const Icon(Icons.add),
        label: const Text('Kaynak ekle'),
      ),
      body: c.sources.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Henüz kaynak yok.\nM3U bağlantını ya da Xtream bilgilerini ekle.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              children: [
                for (final s in c.sources)
                  ListTile(
                    leading: Icon(s.type == SourceType.m3u
                        ? Icons.list_alt
                        : Icons.dns_outlined),
                    title: Text(s.name),
                    subtitle: Text(s.type == SourceType.m3u
                        ? 'M3U listesi'
                        : 'Xtream · ${s.username}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (c.active?.id == s.id)
                          const Icon(Icons.check_circle, color: Colors.green),
                        IconButton(
                          style: tvIconStyle,
                          tooltip: 'Sil',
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

class AddSourceScreen extends StatefulWidget {
  const AddSourceScreen({super.key});

  @override
  State<AddSourceScreen> createState() => _AddSourceScreenState();
}

class _AddSourceScreenState extends State<AddSourceScreen> {
  SourceType _type = SourceType.m3u;
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(text: 'IPTV listem');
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
    final src = IptvSource(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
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
              Text('Eklenemedi: ${'$e'.replaceFirst('Exception: ', '')}')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Bu alan gerekli' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kaynak ekle')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<SourceType>(
              segments: const [
                ButtonSegment(
                    value: SourceType.m3u,
                    icon: Icon(Icons.list_alt),
                    label: Text('M3U')),
                ButtonSegment(
                    value: SourceType.xtream,
                    icon: Icon(Icons.dns_outlined),
                    label: Text('Xtream Codes')),
              ],
              selected: {_type},
              onSelectionChanged: (v) => setState(() => _type = v.first),
            ),
            const SizedBox(height: 16),
            TvField(
                key: const ValueKey('Liste adı'),
                label: 'Liste adı',
                builder: (context, node) => TextFormField(
                      focusNode: node,
                      controller: _name,
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) =>
                          FocusScope.of(context).nextFocus(),
                      decoration: const InputDecoration(labelText: 'Liste adı'),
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
                          labelText: 'M3U bağlantısı ya da dosya',
                          hintText: 'http://... veya dosya seç',
                          suffixIcon: IconButton(
                            style: tvIconStyle,
                            tooltip: 'Dosya seç',
                            icon: const Icon(Icons.folder_open),
                            onPressed: _pickFile,
                          ),
                        ),
                        validator: _required,
                      )),
            ] else ...[
              TvField(
                  key: const ValueKey('Sunucu adresi'),
                  label: 'Sunucu adresi',
                  builder: (context, node) => TextFormField(
                        focusNode: node,
                        controller: _server,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) =>
                            FocusScope.of(context).nextFocus(),
                        decoration: const InputDecoration(
                            labelText: 'Sunucu adresi',
                            hintText: 'http://sunucu.com:8080'),
                        keyboardType: TextInputType.url,
                        validator: _required,
                      )),
              const SizedBox(height: 12),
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
                            const InputDecoration(labelText: 'Kullanıcı adı'),
                        validator: _required,
                      )),
              const SizedBox(height: 12),
              TvField(
                  key: const ValueKey('Şifre'),
                  label: 'Şifre',
                  builder: (context, node) => TextFormField(
                        focusNode: node,
                        controller: _pass,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) =>
                            FocusScope.of(context).nextFocus(),
                        obscureText: _hidePass,
                        decoration: InputDecoration(
                          labelText: 'Şifre',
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
            const SizedBox(height: 12),
            TvField(
                key: const ValueKey(
                    'Yayın rehberi (XMLTV) bağlantısı – isteğe bağlı'),
                label: 'Yayın rehberi (XMLTV) bağlantısı – isteğe bağlı',
                builder: (context, node) => TextFormField(
                      focusNode: node,
                      controller: _epg,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) =>
                          FocusScope.of(context).nextFocus(),
                      decoration: const InputDecoration(
                        labelText:
                            'Yayın rehberi (XMLTV) bağlantısı – isteğe bağlı',
                        helperText:
                            'Boş bırakırsan listedeki ya da sunucudaki rehber kullanılır.',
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
                  : const Icon(Icons.save),
              label: const Text('Kaydet ve aç'),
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
