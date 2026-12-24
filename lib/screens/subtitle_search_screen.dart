import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../services/languages.dart';
import '../services/subtitles.dart';
import '../theme.dart';
import '../widgets/focus_card.dart';
import '../widgets/player_settings.dart';
import '../widgets/tv_field.dart';

/// İnternetten altyazı arar; seçilen altyazıyı indirip geri döndürür.
class SubtitleSearchScreen extends StatefulWidget {
  final VodInfo info;
  final SubtitleService service;
  const SubtitleSearchScreen(
      {super.key, required this.info, required this.service});

  @override
  State<SubtitleSearchScreen> createState() => _SubtitleSearchScreenState();
}

class _SubtitleSearchScreenState extends State<SubtitleSearchScreen> {
  /// Son seçilen dil; uygulama açık kaldıkça hatırlanır.
  static String _language = 'tr';

  late final _query =
      TextEditingController(text: subtitleQuery(widget.info.title));
  List<SubtitleResult>? _results;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _search();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() work) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await work();
    } on SubtitleException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Altyazı alınamadı. Biraz sonra yeniden dene.';
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _search() => _run(() async {
        if (_query.text.trim().isEmpty) return;
        _results = null;
        _results = await widget.service.search(_query.text, _language,
            season: widget.info.season, episode: widget.info.episode);
      });

  Future<void> _download(SubtitleResult s) => _run(() async {
        final cues = await widget.service.download(s);
        final lang = languageNames[normalizeLanguage(s.language)] ?? s.language;
        if (mounted) Navigator.pop(context, (cues, lang));
      });

  Future<void> _pickLanguage() async {
    final code = await showDialog<String>(
        context: context, builder: (_) => LanguagePicker(selected: _language));
    if (code == null || !mounted) return;
    setState(() => _language = code);
    await _search();
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    final part = widget.info.season == null
        ? ''
        : ' · ${widget.info.season}. sezon ${widget.info.episode}. bölüm';
    return Scaffold(
      appBar: AppBar(title: Text('Altyazı ara$part')),
      body: GradientBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 32),
              children: [
                TvField(
                  label: 'Film ya da dizi adı',
                  builder: (context, node) => TextField(
                    controller: _query,
                    focusNode: node,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _search(),
                    decoration: InputDecoration(
                        labelText: tr('Film ya da dizi adı'),
                        helperText: tr('Sonuç çıkmazsa özgün adını yaz')),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(spacing: 10, runSpacing: 10, children: [
                  FilledButton.icon(
                    autofocus: true,
                    onPressed: _pickLanguage,
                    icon: const Icon(Icons.translate_rounded),
                    label: Text('Dil: ${languageNames[_language]}'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _search,
                    icon: const Icon(Icons.search_rounded),
                    label: const Text('Ara'),
                  ),
                ]),
                const SizedBox(height: 12),
                if (_busy)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(_error!, style: const TextStyle(fontSize: 16)),
                  ),
                if (!_busy && results != null && results.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                        'Bu dilde altyazı bulunamadı. Başka bir dil dene ya da filmin özgün adını yaz.',
                        style: TextStyle(fontSize: 16)),
                  ),
                for (final s in results ?? const <SubtitleResult>[])
                  FocusCard(
                    padding: const EdgeInsets.all(12),
                    onTap: () => _download(s),
                    builder: (context, _) => Row(children: [
                      const Icon(Icons.download_rounded),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                            s.name.isEmpty ? 'Adsız altyazı' : s.name,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis),
                      ),
                      const SizedBox(width: 12),
                      Text('${s.downloads} indirme',
                          style: const TextStyle(fontSize: 13)),
                    ]),
                  ),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Altyazılar OpenSubtitles.com\'dan gelir.',
                      style: TextStyle(fontSize: 13, color: Colors.white60)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Arama kutulu dil listesi.
class LanguagePicker extends StatefulWidget {
  final String selected;
  const LanguagePicker({super.key, required this.selected});

  @override
  State<LanguagePicker> createState() => _LanguagePickerState();
}

class _LanguagePickerState extends State<LanguagePicker> {
  String _filter = '';

  static String _plain(String s) => s
      .replaceAll('İ', 'i')
      .replaceAll('I', 'i')
      .toLowerCase()
      .replaceAll('ı', 'i')
      .replaceAll('ç', 'c')
      .replaceAll('ş', 's')
      .replaceAll('ğ', 'g')
      .replaceAll('ü', 'u')
      .replaceAll('ö', 'o');

  @override
  Widget build(BuildContext context) {
    final want = _plain(_filter.trim());
    final list = [
      for (final e in languageNames.entries)
        if (_plain(e.value).contains(want) || e.key == want) e
    ];
    return AlertDialog(
      title: const Text('Dil seç'),
      content: SizedBox(
        width: 420,
        height: 420,
        child: Column(children: [
          TvField(
            label: 'Dil ara',
            builder: (context, node) => TextField(
              focusNode: node,
              onChanged: (v) => setState(() => _filter = v),
              decoration: InputDecoration(
                  labelText: tr('Dil ara'),
                  prefixIcon: Icon(Icons.search_rounded)),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(children: [
              for (final e in list)
                ListTile(
                  autofocus: e.key == widget.selected,
                  selected: e.key == widget.selected,
                  title: Text(e.value),
                  onTap: () => Navigator.pop(context, e.key),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}
