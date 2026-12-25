import 'package:flutter/material.dart' as m;

import 'translations.dart';

/// Arayüz dili. Metinler kodda Türkçe yazılır; ekrana basılırken seçilen dile
/// çevrilir. Çevirisi olmayan metin olduğu gibi kalır.
class AppLanguage {
  static const names = {
    'tr': 'Türkçe',
    'en': 'English',
    'de': 'Deutsch',
    'fr': 'Français',
    'ar': 'العربية',
    'ru': 'Русский',
  };

  /// Tablodaki sütun sırası (Türkçeden sonra).
  static const _columns = ['en', 'de', 'fr', 'ar', 'ru'];

  static final current = m.ValueNotifier<String>('tr');

  static void use(String? code) {
    final next = names.containsKey(code) ? code! : 'tr';
    if (next == current.value) return;
    _cache.clear();
    _exact.clear();
    _patterns.clear();
    if (next != 'tr') _load(_columns.indexOf(next));
    current.value = next;
  }

  static final _exact = <String, String>{};
  static final _patterns = <(RegExp, String)>[];
  static final _cache = <String, String>{};
  static final _slot = RegExp(r'\{n?\}');

  static void _load(int column) {
    for (final line in translationTable.split('\n')) {
      final cells = line.split('|');
      if (cells.length < 2) continue;
      final source = cells.first.replaceAll(r'\n', '\n');
      final own = column + 1 < cells.length ? cells[column + 1] : '';
      final target =
          (own.isEmpty ? cells[1] : own).replaceAll(r'\n', '\n');
      if (!_slot.hasMatch(source)) {
        _exact[source] = target;
        continue;
      }
      var at = 0;
      final re = StringBuffer('^');
      for (final s in _slot.allMatches(source)) {
        re.write(RegExp.escape(source.substring(at, s.start)));
        re.write(s.group(0) == '{n}' ? r'([\d.,+-]+)' : '(.*?)');
        at = s.end;
      }
      re
        ..write(RegExp.escape(source.substring(at)))
        ..write(r'$');
      _patterns.add((RegExp(re.toString(), dotAll: true), target));
    }
    // Sabit kısmı uzun olan kalıp daha belirgindir; önce o denensin.
    int fixed((RegExp, String) p) =>
        p.$1.pattern.replaceAll(RegExp(r'\(.*?\)'), '').length;
    _patterns.sort((a, b) => fixed(b).compareTo(fixed(a)));
  }

  static String translate(String text, [int depth = 0]) {
    if (current.value == 'tr' || text.isEmpty || depth > 3) return text;
    final known = _exact[text] ?? _cache[text];
    if (known != null) return known;
    final result = _find(text, depth);
    if (_cache.length > 3000) _cache.clear();
    return _cache[text] = result;
  }

  static String _find(String text, int depth) {
    if (text.contains(' · ')) {
      return text
          .split(' · ')
          .map((part) => translate(part, depth + 1))
          .join(' · ');
    }
    for (final (pattern, target) in _patterns) {
      final match = pattern.firstMatch(text);
      if (match == null) continue;
      var i = 0;
      return target.replaceAllMapped(
          _slot, (_) => translate(match.group(++i) ?? '', depth + 1));
    }
    return text;
  }
}

/// Text dışında kullanılan metinler (ipucu, alan etiketi) için.
String tr(String text) => AppLanguage.translate(text);

/// Dil değişince içindeki yazıları yeniler.
class LanguageScope extends m.InheritedNotifier<m.ValueNotifier<String>> {
  LanguageScope({super.key, required super.child})
      : super(notifier: AppLanguage.current);
}

/// Arapçada ekranları sağdan sola dizer.
class LanguageDirection extends m.StatelessWidget {
  final m.Widget child;
  const LanguageDirection({super.key, required this.child});

  @override
  m.Widget build(m.BuildContext context) {
    context.dependOnInheritedWidgetOfExactType<LanguageScope>();
    return m.Directionality(
      textDirection: AppLanguage.current.value == 'ar'
          ? m.TextDirection.rtl
          : m.TextDirection.ltr,
      child: child,
    );
  }
}

/// Flutter'ın Text'i yerine kullanılır: metni seçilen dile çevirir.
///
/// Kanal, film ve liste adları gibi kullanıcıya ait metinlerde [translate]
/// kapatılır.
class Text extends m.StatelessWidget {
  final String data;
  final m.TextStyle? style;
  final m.TextAlign? textAlign;
  final int? maxLines;
  final m.TextOverflow? overflow;
  final bool? softWrap;
  final bool translate;

  const Text(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.translate = true,
  });

  @override
  m.Widget build(m.BuildContext context) {
    context.dependOnInheritedWidgetOfExactType<LanguageScope>();
    return m.Text(
      translate ? AppLanguage.translate(data) : data,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
    );
  }
}
