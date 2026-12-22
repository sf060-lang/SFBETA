import 'package:flutter/material.dart';

import '../models/models.dart';
import '../screens/fullscreen_player.dart';
import '../screens/iptv_screen.dart';
import '../services/playback.dart';
import '../services/voice_command.dart';
import '../services/voice_input.dart';
import '../state/iptv_controller.dart';
import '../theme.dart';
import 'item_tile.dart';
import 'live_browser.dart';

/// Sesli komut düğmesi. Cihazda konuşma tanıma yoksa görünmez.
class VoiceButton extends StatefulWidget {
  const VoiceButton({super.key});

  @override
  State<VoiceButton> createState() => _VoiceButtonState();
}

class _VoiceButtonState extends State<VoiceButton> {
  bool _available = false;
  bool _listening = false;

  @override
  void initState() {
    super.initState();
    VoiceInput.instance.available().then((v) {
      if (mounted && v) setState(() => _available = true);
    });
  }

  Future<void> _listen() async {
    if (_listening) return;
    setState(() => _listening = true);
    // Oynayan kanalın sesi konuşmaya karışmasın.
    final restore = Playback.muteAll();
    var heard = const <String>[];
    var failed = false;
    try {
      heard = await VoiceInput.instance.listen();
    } catch (_) {
      failed = true;
    }
    restore();
    if (!mounted) return;
    setState(() => _listening = false);
    if (failed) {
      _say(context, 'Ses tanıma açılamadı.');
    } else if (heard.isNotEmpty) {
      await runVoiceCommand(context, heard);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_available) return const SizedBox.shrink();
    return IconButton(
      style: tvIconStyle,
      tooltip: 'Sesli komut',
      icon: Icon(_listening ? Icons.hearing_rounded : Icons.mic_rounded,
          size: 28),
      onPressed: _listen,
    );
  }
}

void _say(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

/// Tanınan cümleyi uygular. [heard] en olası metinle başlar.
Future<void> runVoiceCommand(BuildContext context, List<String> heard) async {
  final c = IptvScope.of(context);
  VoiceMatches? best;
  for (final text in heard.take(5)) {
    final cmd = VoiceCommand.parse(text);
    switch (cmd.action) {
      case VoiceAction.next || VoiceAction.previous:
        final p = Playback.activeLive;
        final item = p?.zap(cmd.action == VoiceAction.next ? 1 : -1);
        _say(context, item?.name ?? 'Önce bir kanal aç.');
        return;
      case VoiceAction.group:
        if (_openGroup(context, c, cmd)) return;
      case VoiceAction.play:
        break;
    }
    final query = cmd.query.isEmpty ? text : cmd.query;
    var m = cmd.action == VoiceAction.play && cmd.type != null
        ? VoiceMatches.find(c.itemsOf(cmd.type!), query)
        : const VoiceMatches(0, []);
    if (m.items.isEmpty) {
      m = VoiceMatches.find([...c.live, ...c.movies, ...c.series], query);
    }
    if (best == null || m.score > best.score) best = m;
    if (m.score == 100) break;
  }
  if (best == null || best.items.isEmpty) {
    _say(context, '"${heard.first}" bulunamadı.');
    return;
  }
  final item = best.certain
      ? best.items.first
      : await _choose(context, heard.first, best.items);
  if (item != null && context.mounted) _open(context, c, item);
}

void _open(BuildContext context, IptvController c, MediaItem item) {
  if (item.type != ContentType.live) {
    ItemTile.open(context, item);
    return;
  }
  // Kanal doğrudan tam ekran açılır; yukarı/aşağı oklar aynı grupta gezer.
  final p = Playback(c.settings)
    ..openItem(item, list: c.live.where((e) => e.group == item.group).toList());
  Navigator.push(
    context,
    MaterialPageRoute(
        builder: (_) => FullscreenPlayer(playback: p, ownsPlayback: true)),
  );
}

bool _openGroup(BuildContext context, IptvController c, VoiceCommand cmd) {
  void push(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  final type = cmd.type ?? ContentType.live;
  if (cmd.query.isEmpty) {
    push(IptvScreen(
        initialTab: switch (type) {
      ContentType.live => IptvScreen.tabLive,
      ContentType.movie => IptvScreen.tabMovies,
      ContentType.series => IptvScreen.tabSeries,
    }));
    return true;
  }
  final groups = VoiceMatches.groups(c.groupsOf(type), cmd.query).toSet();
  if (groups.isEmpty) return false;
  final items = c.itemsOf(type).where((i) => groups.contains(i.group)).toList();
  final title = groups.length == 1 ? groups.first : cmd.query.toUpperCase();
  push(type == ContentType.live
      ? LiveBrowserScreen(
          items: items,
          title: title,
          grid: groups.every((g) => c.isGroupAdult(type, g)))
      : Scaffold(
          appBar: AppBar(title: Text(title)),
          body: GradientBackground(child: ItemList(items: items, grid: true)),
        ));
  return true;
}

Future<MediaItem?> _choose(
    BuildContext context, String heard, List<MediaItem> items) {
  return showDialog<MediaItem>(
    context: context,
    builder: (d) => AlertDialog(
      backgroundColor: SfColors.surface,
      title: const Text('Hangisini açayım?'),
      contentPadding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
      content: SizedBox(
        width: 560,
        height: 380,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('Duyulan: "$heard"',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70)),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) => ItemTile(
                  item: items[i],
                  autofocus: i == 0,
                  onTap: () => Navigator.pop(d, items[i]),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(d), child: const Text('Vazgeç')),
      ],
    ),
  );
}
