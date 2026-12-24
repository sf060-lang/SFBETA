import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../screens/fullscreen_player.dart';
import '../services/playback.dart';
import '../state/iptv_controller.dart';
import '../theme.dart';
import 'focus_card.dart';
import 'item_tile.dart';
import 'video_view.dart';

/// Canlı kanallar: liste solda, seçilen kanal sağdaki küçük pencerede oynar.
/// Oynayan kanala tekrar basınca tam ekrana geçer; Geri ile listeye dönülür.
class LiveBrowser extends StatefulWidget {
  final List<MediaItem> items;
  final MediaItem? initial;

  /// Kanallar yan yana kutucuklar olarak gösterilsin (yetişkin grupları).
  final bool grid;
  const LiveBrowser(
      {super.key, required this.items, this.initial, this.grid = false});

  @override
  State<LiveBrowser> createState() => _LiveBrowserState();
}

class _LiveBrowserState extends State<LiveBrowser> {
  Playback? _playback;
  final _previewFocus = FocusNode(debugLabel: 'onizleme');
  bool _previewFocused = false;

  Playback _ensure() => _playback ??= Playback(IptvScope.of(context).settings);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final first = widget.initial;
    if (first != null && _playback == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _select(first);
      });
    }
  }

  @override
  void didUpdateWidget(LiveBrowser old) {
    super.didUpdateWidget(old);
    _playback?.playlist = widget.items;
  }

  @override
  void dispose() {
    _previewFocus.dispose();
    _playback?.dispose();
    super.dispose();
  }

  void _select(MediaItem item) {
    final p = _ensure();
    if (p.item?.url == item.url && p.url.isNotEmpty) {
      _fullscreen();
      return;
    }
    p.openItem(item, list: widget.items);
    setState(() {});
  }

  Future<void> _fullscreen() async {
    final p = _playback;
    if (p == null || p.item == null) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FullscreenPlayer(playback: p)),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = _playback;
    final list = ListenableBuilder(
      listenable: p ?? ValueNotifier(0),
      builder: (context, _) => widget.grid
          ? ItemGrid(
              items: widget.items,
              tile: (_, item) => ItemGridTile(
                item: item,
                playlist: widget.items,
                selected: p?.item?.url == item.url,
                autofocus:
                    widget.initial != null && widget.initial!.url == item.url,
                onTap: () => _select(item),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: widget.items.length,
              itemBuilder: (_, i) {
                final item = widget.items[i];
                return ItemTile(
                  item: item,
                  playlist: widget.items,
                  selected: p?.item?.url == item.url,
                  autofocus:
                      widget.initial != null && widget.initial!.url == item.url,
                  onTap: () => _select(item),
                );
              },
            ),
    );

    final preview = _Preview(
      playback: p,
      focusNode: _previewFocus,
      focused: _previewFocused,
      onFocus: (f) => setState(() => _previewFocused = f),
      onOpen: _fullscreen,
    );

    return LayoutBuilder(builder: (context, box) {
      if (box.maxWidth >= 640) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: widget.grid
                    ? (box.maxWidth * 0.6).clamp(300.0, 700.0)
                    : (box.maxWidth * 0.5).clamp(300.0, 560.0),
                child: FocusColumn(
                    title: 'Kanallar (${widget.items.length})',
                    icon: Icons.live_tv_rounded,
                    child: list)),
            Expanded(
                child: FocusColumn(
                    title: 'Önizleme',
                    icon: Icons.smart_display_rounded,
                    child: preview)),
          ],
        );
      }
      return Column(
        children: [
          if (p != null) preview,
          Expanded(child: list),
        ],
      );
    });
  }
}

class _Preview extends StatelessWidget {
  final Playback? playback;
  final FocusNode focusNode;
  final bool focused;
  final ValueChanged<bool> onFocus;
  final VoidCallback onOpen;

  const _Preview({
    required this.playback,
    required this.focusNode,
    required this.focused,
    required this.onFocus,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final p = playback;
    final c = IptvScope.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            focusNode: focusNode,
            onFocusChange: onFocus,
            onTap: p == null ? null : onOpen,
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: focused ? Colors.white : Colors.white12,
                    width: focused ? 4 : 2),
                boxShadow: focused
                    ? [
                        BoxShadow(
                            color: SfColors.pink.withValues(alpha: 0.7),
                            blurRadius: 20,
                            spreadRadius: 2),
                      ]
                    : null,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: p == null
                      ? const ColoredBox(
                          color: Colors.black,
                          child: Center(
                            child: Text(
                              'İzlemek için soldan bir kanal seç.\nAynı kanala tekrar basınca tam ekran olur.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      : VideoView(playback: p, compact: true),
                ),
              ),
            ),
          ),
          if (p != null)
            ListenableBuilder(
              listenable: p,
              builder: (context, _) {
                final item = p.item;
                if (item == null) return const SizedBox.shrink();
                final progs = c.upcoming(item, limit: 4);
                final now = DateTime.now().toUtc();
                return Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (p.canSwitchEngine)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: OutlinedButton.icon(
                            onPressed: () => p.switchEngine(),
                            icon: const Icon(Icons.volume_up_rounded),
                            label: Text(
                                'Ses ya da görüntü sorunu mu var? ${p.nextEngine.label} ile aç'),
                          ),
                        ),
                      Row(children: [
                        Expanded(
                          child: Text(item.name, translate: false,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                        const Icon(Icons.fullscreen_rounded,
                            size: 18, color: Colors.white54),
                        const SizedBox(width: 4),
                        const Text('Tekrar bas: tam ekran',
                            style:
                                TextStyle(fontSize: 12, color: Colors.white54)),
                      ]),
                      const SizedBox(height: 6),
                      for (final pr in progs)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  '${pr.isNow(now) ? 'Şimdi' : hm(pr.start)}  ${pr.title}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      color: pr.isNow(now)
                                          ? SfColors.cyan
                                          : Colors.white70,
                                      fontWeight: pr.isNow(now)
                                          ? FontWeight.bold
                                          : FontWeight.normal)),
                              if (pr.isNow(now)) ...[
                                const SizedBox(height: 4),
                                EpgProgress(program: pr),
                              ],
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// Bir kanal listesini önizlemeli ekran olarak açar (favoriler, arama,
/// rehber, kendi listeler için).
class LiveBrowserScreen extends StatelessWidget {
  final List<MediaItem> items;
  final MediaItem? initial;
  final String title;
  final bool grid;
  const LiveBrowserScreen(
      {super.key,
      required this.items,
      this.initial,
      this.title = 'Canlı TV',
      this.grid = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: GradientBackground(
        child: LiveBrowser(
            items: items.isEmpty && initial != null ? [initial!] : items,
            initial: initial,
            grid: grid),
      ),
    );
  }
}
