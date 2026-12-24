import 'dart:async';

import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import 'item_tile.dart';

/// Her dakika başında yeniden çizilen parça (saat, kalan süre).
class MinuteBuilder extends StatefulWidget {
  final Widget Function(BuildContext context, DateTime now) builder;
  const MinuteBuilder({super.key, required this.builder});

  @override
  State<MinuteBuilder> createState() => _MinuteBuilderState();
}

class _MinuteBuilderState extends State<MinuteBuilder> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  void _schedule() {
    final now = DateTime.now();
    final rest = 60000 - (now.second * 1000 + now.millisecond);
    _timer = Timer(Duration(milliseconds: rest + 50), () {
      if (!mounted) return;
      setState(() {});
      _schedule();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, DateTime.now());
}

/// Saat (24 saat biçiminde).
class ClockText extends StatelessWidget {
  final TextStyle? style;
  const ClockText({super.key, this.style});

  @override
  Widget build(BuildContext context) => MinuteBuilder(
        builder: (_, now) => Text(hm(now.toUtc()),
            maxLines: 1,
            softWrap: false,
            style: const TextStyle(fontWeight: FontWeight.w800).merge(style)),
      );
}
