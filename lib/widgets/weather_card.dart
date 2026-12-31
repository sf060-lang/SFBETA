import 'dart:async';

import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../services/location.dart';
import '../services/weather.dart';
import '../state/weather_controller.dart';
import '../theme.dart';
import 'focus_card.dart';
import 'tv_field.dart';

/// Ana sayfadaki anlık hava durumu kartı. İlk açılışta konumu sorar.
class WeatherCard extends StatefulWidget {
  final WeatherController weather;
  const WeatherCard({super.key, required this.weather});

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  bool _prompting = false;

  @override
  void initState() {
    super.initState();
    widget.weather.addListener(_maybeAsk);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeAsk());
  }

  @override
  void dispose() {
    widget.weather.removeListener(_maybeAsk);
    super.dispose();
  }

  void _maybeAsk() {
    final w = widget.weather;
    if (!mounted || _prompting || !w.shouldAsk) return;
    _prompting = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await w.markAsked();
      if (!mounted) return;
      await askWeatherLocation(context, w, firstTime: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.weather;
    return ListenableBuilder(
      listenable: w,
      builder: (context, _) {
        if (!w.initialized) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: FocusCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            onTap: () => w.place == null
                ? askWeatherLocation(context, w)
                : _menu(context, w),
            builder: (context, focused) => _content(w, focused),
          ),
        );
      },
    );
  }

  Widget _content(WeatherController w, bool focused) {
    final sub = TextStyle(
        color: Colors.white.withValues(alpha: focused ? 0.95 : 0.7),
        fontSize: 13);
    if (w.place == null) {
      return Row(children: [
        const Icon(Icons.location_on_rounded, color: SfColors.cyan, size: 34),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Hava durumu',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text('Anlık hava durumu için konumunu belirle.', style: sub),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded),
      ]);
    }
    final wx = w.weather;
    return Row(children: [
      if (wx != null)
        Icon(wx.icon, size: 44, color: focused ? Colors.white : SfColors.yellow)
      else if (w.loading)
        const SizedBox(
            width: 44,
            height: 44,
            child: Padding(
              padding: EdgeInsets.all(10),
              child: CircularProgressIndicator(strokeWidth: 3),
            ))
      else
        const Icon(Icons.cloud_off_rounded, size: 40, color: Colors.white54),
      const SizedBox(width: 14),
      if (wx != null)
        Text('${wx.temperature.round()}°',
            style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900)),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              wx?.description ??
                  (w.loading
                      ? 'Hava durumu alınıyor...'
                      : 'Hava durumu alınamadı'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              wx == null
                  ? (w.error ?? w.place!.label)
                  : [
                      w.place!.name,
                      if (wx.feelsLike != null)
                        'Hissedilen ${wx.feelsLike!.round()}°',
                      if (wx.humidity != null) 'Nem %${wx.humidity}',
                      if (wx.windKmh != null)
                        'Rüzgâr ${wx.windKmh!.round()} km/sa',
                    ].join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: sub,
            ),
          ],
        ),
      ),
      const Icon(Icons.more_vert_rounded),
    ]);
  }

  Future<void> _menu(BuildContext context, WeatherController w) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            autofocus: true,
            leading: const Icon(Icons.refresh_rounded),
            title: const Text('Hava durumunu yenile'),
            onTap: () => Navigator.pop(ctx, 'refresh'),
          ),
          ListTile(
            leading: const Icon(Icons.edit_location_alt_rounded),
            title: const Text('Konumu değiştir'),
            onTap: () => Navigator.pop(ctx, 'change'),
          ),
        ]),
      ),
    );
    if (!context.mounted) return;
    if (choice == 'refresh') w.refresh();
    if (choice == 'change') askWeatherLocation(context, w);
  }
}

/// Konumun nasıl belirleneceğini sorar: cihaz konumu ya da şehir seçimi.
Future<void> askWeatherLocation(BuildContext context, WeatherController w,
    {bool firstTime = false}) async {
  final choice = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon:
          const Icon(Icons.wb_sunny_rounded, color: SfColors.yellow, size: 40),
      title: const Text('Hava durumu için konumun'),
      content: const Text(
          'Ana sayfada anlık hava durumunu gösterebilmem için konumunu belirle. '
          'Konumun yalnızca bu cihazda saklanır.'),
      actions: [
        if (firstTime)
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Şimdi değil')),
        OutlinedButton.icon(
          onPressed: () => Navigator.pop(ctx, 'city'),
          icon: const Icon(Icons.location_city_rounded),
          label: const Text('Şehir seç'),
        ),
        FilledButton.icon(
          autofocus: true,
          onPressed: () => Navigator.pop(ctx, 'gps'),
          icon: const Icon(Icons.my_location_rounded),
          label: const Text('Konumumu bul'),
        ),
      ],
    ),
  );
  if (!context.mounted || choice == null) return;
  if (choice == 'gps') {
    final messenger = ScaffoldMessenger.of(context);
    messenger
        .showSnackBar(const SnackBar(content: Text('Konumun bulunuyor...')));
    try {
      await w.useDeviceLocation();
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
          SnackBar(content: Text('Konum: ${w.place?.label ?? 'bulundu'}')));
      return;
    } on LocationException catch (e) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
    if (!context.mounted) return;
  }
  final place = await pickCity(context, w);
  if (place != null) await w.setPlace(place);
}

/// Şehir arama penceresi.
Future<WeatherPlace?> pickCity(BuildContext context, WeatherController w) =>
    showDialog<WeatherPlace>(
      context: context,
      builder: (_) => _CityDialog(weather: w),
    );

class _CityDialog extends StatefulWidget {
  final WeatherController weather;
  const _CityDialog({required this.weather});

  @override
  State<_CityDialog> createState() => _CityDialogState();
}

class _CityDialogState extends State<_CityDialog> {
  final _text = TextEditingController();
  List<WeatherPlace> _results = [];
  bool _searching = false;
  String? _error;
  Timer? _debounce;
  int _seq = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _schedule(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () => _search(q));
  }

  Future<void> _search(String q) async {
    _debounce?.cancel();
    final seq = ++_seq;
    if (q.trim().length < 2) {
      setState(() {
        _results = [];
        _searching = false;
        _error = null;
      });
      return;
    }
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      final r = await widget.weather.search(q);
      if (!mounted || seq != _seq) return;
      setState(() {
        _results = r;
        _error = r.isEmpty ? 'Bu adla bir yer bulunamadı.' : null;
      });
    } catch (e) {
      if (!mounted || seq != _seq) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted && seq == _seq) setState(() => _searching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Şehrini seç'),
      content: SizedBox(
        width: 460,
        height: 380,
        child: Column(children: [
          TvField(
            label: 'Şehir',
            autofocus: true,
            builder: (context, node) => TextField(
              focusNode: node,
              controller: _text,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: tr('Şehir ya da ilçe adı'),
                hintText: tr('Örn. İstanbul, Kadıköy'),
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searching
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2)))
                    : null,
              ),
              onChanged: _schedule,
              onSubmitted: _search,
            ),
          ),
          const SizedBox(height: 8),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child:
                  Text(_error!, style: const TextStyle(color: Colors.white70)),
            ),
          Expanded(
            child: ListView(
              children: [
                for (final p in _results)
                  FocusCard(
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    onTap: () => Navigator.pop(context, p),
                    builder: (context, focused) => Row(children: [
                      const Icon(Icons.place_rounded),
                      const SizedBox(width: 10),
                      Expanded(child: Text(p.label)),
                    ]),
                  ),
              ],
            ),
          ),
        ]),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Vazgeç')),
      ],
    );
  }
}
