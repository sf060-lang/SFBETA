import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../theme.dart';

/// Kumandayla seçildiğinde çok belirgin görünen satır/kart:
/// renkli zemin, kalın beyaz çerçeve, parıltı ve hafif büyüme.
class FocusCard extends StatefulWidget {
  final Widget Function(BuildContext context, bool focused) builder;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Seçili (ör. oynayan kanal, açık grup) ama odakta değil.
  final bool selected;
  final bool autofocus;
  final FocusNode? focusNode;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  const FocusCard({
    super.key,
    required this.builder,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.autofocus = false,
    this.focusNode,
    this.padding = const EdgeInsets.fromLTRB(10, 8, 4, 8),
    this.margin = const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  });

  @override
  State<FocusCard> createState() => _FocusCardState();
}

class _FocusCardState extends State<FocusCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final f = _focused;
    final radius = BorderRadius.circular(16);
    return Padding(
      padding: widget.margin,
      child: AnimatedScale(
        scale: f ? 1.03 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: f
                ? const LinearGradient(
                    colors: [SfColors.pink, SfColors.purple],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
            color: f
                ? null
                : widget.selected
                    ? SfColors.pink.withValues(alpha: 0.18)
                    : Colors.white.withValues(alpha: 0.04),
            border: Border.all(
              color: f
                  ? Colors.white
                  : widget.selected
                      ? SfColors.pink
                      : Colors.transparent,
              width: f ? 3 : 2,
            ),
            boxShadow: f
                ? [
                    BoxShadow(
                        color: SfColors.pink.withValues(alpha: 0.6),
                        blurRadius: 18,
                        spreadRadius: 1),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              autofocus: widget.autofocus,
              focusNode: widget.focusNode,
              borderRadius: radius,
              focusColor: Colors.transparent,
              onTap: widget.onTap,
              onLongPress: widget.onLongPress,
              onFocusChange: (v) => setState(() => _focused = v),
              child: Padding(
                padding: widget.padding,
                child: DefaultTextStyle.merge(
                  style: f
                      ? const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)
                      : null,
                  child: widget.builder(context, f),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bir sütunu (Gruplar, Kanallar, Önizleme) çerçeveler; kumanda o sütundayken
/// başlığı ve çerçevesi parlar.
class FocusColumn extends StatefulWidget {
  final String title;
  final IconData icon;
  final Widget child;
  const FocusColumn(
      {super.key,
      required this.title,
      required this.icon,
      required this.child});

  @override
  State<FocusColumn> createState() => _FocusColumnState();
}

class _FocusColumnState extends State<FocusColumn> {
  bool _active = false;

  @override
  Widget build(BuildContext context) {
    final a = _active;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (v) => setState(() => _active = v),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: a
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.12),
          border: Border.all(
            color: a ? SfColors.pink : Colors.white10,
            width: a ? 2.5 : 1,
          ),
        ),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                gradient: a ? SfColors.brand : null,
                color: a ? null : Colors.white.withValues(alpha: 0.06),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(children: [
                Icon(widget.icon,
                    size: 18, color: a ? Colors.white : Colors.white54),
                const SizedBox(width: 8),
                Text(widget.title,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: a ? Colors.white : Colors.white60)),
              ]),
            ),
            Expanded(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 150),
                opacity: a ? 1.0 : 0.8,
                child: widget.child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ayarlar gibi listelerde bir satırı sarar: satırın içindeki herhangi bir
/// öğe (anahtar, düğme, kaydırıcı) kumandayla seçildiğinde bütün satır
/// pembe-mor zemin, beyaz çerçeve ve parıltıyla öne çıkar.
class FocusRow extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry margin;
  const FocusRow(
      {super.key,
      required this.child,
      this.margin = const EdgeInsets.symmetric(horizontal: 10, vertical: 3)});

  @override
  State<FocusRow> createState() => _FocusRowState();
}

class _FocusRowState extends State<FocusRow> {
  // Durum her çizimde odak düğümünden okunur; böylece liste kaydırılıp
  // satırlar yeniden kullanıldığında eski bir çerçeve ekranda kalmaz.
  final _node = FocusNode(
      debugLabel: 'ayar-satiri', canRequestFocus: false, skipTraversal: true);

  bool _shown = false;

  @override
  void initState() {
    super.initState();
    _node.addListener(_changed);
    FocusManager.instance.addListener(_changed);
  }

  void _changed() {
    if (mounted && _node.hasFocus != _shown) setState(() {});
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_changed);
    _node.removeListener(_changed);
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = _shown = _node.hasFocus;
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(16);
    // Ağaç yapısı odaklıyken de odaksızken de aynı kalmalı; yoksa satır
    // seçilince içindeki öğe yeniden kurulur ve odak kaybolur.
    final Widget child = Theme(
      // Satırın kendisi çerçevelendiği için içteki soluk odak boyası kapalı.
      data: theme.copyWith(focusColor: Colors.transparent),
      child: ListTileTheme.merge(
        textColor: f ? Colors.white : null,
        iconColor: f ? Colors.white : null,
        titleTextStyle: f
            ? theme.textTheme.titleMedium
                ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)
            : null,
        subtitleTextStyle: f
            ? theme.textTheme.bodyMedium
                ?.copyWith(color: Colors.white.withValues(alpha: 0.9))
            : null,
        child: DefaultTextStyle.merge(
          style: f ? const TextStyle(color: Colors.white) : const TextStyle(),
          child: widget.child,
        ),
      ),
    );
    return Focus(
      focusNode: _node,
      child: Padding(
        padding: widget.margin,
        child: AnimatedScale(
          scale: f ? 1.02 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: f
                  ? const LinearGradient(
                      colors: [SfColors.pink, SfColors.purple],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    )
                  : null,
              color: f ? null : Colors.white.withValues(alpha: 0.04),
              border: Border.all(
                color: f ? Colors.white : Colors.transparent,
                width: 3,
              ),
              boxShadow: f
                  ? [
                      BoxShadow(
                          color: SfColors.pink.withValues(alpha: 0.6),
                          blurRadius: 18,
                          spreadRadius: 1),
                    ]
                  : null,
            ),
            child: Material(
              type: MaterialType.transparency,
              borderRadius: radius,
              clipBehavior: Clip.antiAlias,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
