import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../theme.dart';

/// Klavye nasıl kapandı? Geri tuşunda null döner.
enum KeyboardResult { done, system }

enum _Act { shift, symbols, language, left, right, erase, system, done }

class _Key {
  final String text;
  final _Act? act;
  final IconData? icon;

  /// Satırdaki payı; bütün satırların toplamı eşittir.
  final int width;
  const _Key(this.text, {this.act, this.icon, this.width = 1});
}

/// Kumandayla kullanılan ekran klavyesi. Bazı televizyonlarda (ör. Vestel)
/// cihazın kendi klavyesi açılmadığı için uygulama kendisininkini gösterir.
///
/// Yazılanlar [field] alanına anında işlenir; alanın kuralları (yalnızca
/// rakam, en çok uzunluk) geçerli kalır.
Future<KeyboardResult?> showScreenKeyboard(
        BuildContext context, EditableTextState field, String label) =>
    showDialog<KeyboardResult>(
      context: context,
      barrierColor: Colors.black38,
      builder: (_) => ScreenKeyboard(field: field, label: label),
    );

class ScreenKeyboard extends StatefulWidget {
  final EditableTextState field;
  final String label;
  const ScreenKeyboard({super.key, required this.field, required this.label});

  @override
  State<ScreenKeyboard> createState() => _ScreenKeyboardState();
}

class _ScreenKeyboardState extends State<ScreenKeyboard> {
  // Her satır 12 tuş.
  static const _digits = '1234567890@/';
  static const _symbols = ['!"#\$%&\'()*+,', '=?[]{}<>|^~`', ';:€£₺°•·…–«»'];
  static const _layouts = {
    'tr': ['qwertyuıopğü', 'asdfghjklşi:', 'zxcvbnmöç.-_'],
    'en': ['qwertyuiop!?', 'asdfghjkl:;,', 'zxcvbnm.-_&='],
    'de': ['qwertzuiopüß', 'asdfghjklöä:', 'yxcvbnm.-_&='],
    'fr': ['qwertyuiopéè', 'asdfghjklàç:', 'zxcvbnm.-_êô'],
    'ru': ['йцукенгшщзхъ', 'фывапролджэё', 'ячсмитьбю.-_'],
    'ar': ['ضصثقفغعهخحجد', 'شسيبلاتنمكطذ', 'ئءؤرىةوزظأ.-'],
  };

  late String _text;
  late int _at;
  bool _upper = false;
  bool _signs = false;

  /// Rusça ve Arapçada Latin harflerine geçilebilir.
  late bool _latin;
  int _row = 0, _col = 0;

  /// Seçili tuşun satırdaki yeri; dar tuşlardan geçince korunur.
  double _x = 0.5;

  /// Gizli yazıda son harf kısa süre görünür.
  bool _peek = false;
  Timer? _peekTimer;

  EditableText get _widget => widget.field.widget;
  bool get _number => _widget.keyboardType.index == TextInputType.number.index;
  bool get _url => _widget.keyboardType.index == TextInputType.url.index;

  String get _language => _layouts.containsKey(AppLanguage.current.value)
      ? AppLanguage.current.value
      : 'en';
  bool get _otherScript => _language == 'ru' || _language == 'ar';

  @override
  void initState() {
    super.initState();
    _text = _widget.controller.text;
    _at = _text.length;
    _latin = _url || _widget.obscureText;
    // İlk seçili tuş: harflerin ya da rakamların başı.
    _row = _number ? 0 : (_url ? 2 : 1);
  }

  @override
  void dispose() {
    _peekTimer?.cancel();
    super.dispose();
  }

  List<List<_Key>> get _rows {
    if (_number) {
      return const [
        [_Key('1'), _Key('2'), _Key('3')],
        [_Key('4'), _Key('5'), _Key('6')],
        [_Key('7'), _Key('8'), _Key('9')],
        [
          _Key('', act: _Act.erase, icon: Icons.backspace_outlined),
          _Key('0'),
          _Key('Tamam', act: _Act.done),
        ],
      ];
    }
    final letters = _signs
        ? _symbols
        : _layouts[_otherScript && _latin ? 'en' : _language]!;
    return [
      if (_url)
        const [
          _Key('http://', width: 2),
          _Key('https://', width: 2),
          _Key('www.', width: 2),
          _Key('.com', width: 2),
          _Key(':8080', width: 2),
          _Key('.m3u', width: 2),
        ],
      for (final line in [_digits, ...letters])
        [for (final ch in line.split('')) _Key(_case(ch))],
      [
        const _Key('', act: _Act.shift, icon: Icons.keyboard_capslock_rounded),
        _Key(_signs ? 'abc' : '#+=', act: _Act.symbols),
        if (_otherScript)
          const _Key('', act: _Act.language, icon: Icons.language_rounded),
        const _Key('', act: _Act.left, icon: Icons.chevron_left_rounded),
        const _Key('', act: _Act.right, icon: Icons.chevron_right_rounded),
        _Key(' ', width: _otherScript ? 3 : 4),
        const _Key('', act: _Act.erase, icon: Icons.backspace_outlined),
        const _Key('', act: _Act.system, icon: Icons.keyboard_rounded),
        const _Key('Tamam', act: _Act.done, width: 2),
      ],
    ];
  }

  String _case(String ch) {
    if (!_upper || _signs || ch == 'ß') return ch;
    if (ch == 'i' && _language == 'tr') return 'İ';
    return ch.toUpperCase();
  }

  // ---- Yazma ----
  void _apply(String text, int at) {
    if (!widget.field.mounted) return;
    widget.field.userUpdateTextEditingValue(
        TextEditingValue(
            text: text, selection: TextSelection.collapsed(offset: at)),
        SelectionChangedCause.keyboard);
    // Alan yazılanı kabul etmemiş ya da kısaltmış olabilir.
    final now = _widget.controller.text;
    setState(() {
      _at = now == text ? at : _at.clamp(0, now.length);
      _text = now;
    });
  }

  void _insert(String s) {
    _apply(_text.replaceRange(_at, _at, s), _at + s.length);
    _peekTimer?.cancel();
    _peek = true;
    _peekTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _peek = false);
    });
  }

  void _erase() {
    if (_at == 0) return;
    // İki birimlik karakterler (ör. emoji) bütün silinir.
    final low = _text.codeUnitAt(_at - 1);
    final from = low >= 0xDC00 && low <= 0xDFFF && _at > 1 ? _at - 2 : _at - 1;
    _peek = false;
    _apply(_text.replaceRange(from, _at, ''), from);
  }

  void _press(_Key k) {
    switch (k.act) {
      case null:
        _insert(k.text);
      case _Act.shift:
        setState(() => _upper = !_upper);
      case _Act.symbols:
        setState(() => _signs = !_signs);
      case _Act.language:
        setState(() => _latin = !_latin);
      case _Act.left:
        if (_at > 0) setState(() => _at--);
      case _Act.right:
        if (_at < _text.length) setState(() => _at++);
      case _Act.erase:
        _erase();
      case _Act.system:
        Navigator.pop(context, KeyboardResult.system);
      case _Act.done:
        Navigator.pop(context, KeyboardResult.done);
    }
  }

  // ---- Kumanda ----
  static double _center(List<_Key> row, int col) {
    var x = 0.0, total = 0.0;
    for (final (i, k) in row.indexed) {
      if (i < col) x += k.width;
      total += k.width;
    }
    return (x + row[col].width / 2) / total;
  }

  void _move(int rows, int cols) {
    final all = _rows;
    setState(() {
      if (cols != 0) {
        _col = (_col + cols) % all[_row].length;
        _x = _center(all[_row], _col);
        return;
      }
      _row = (_row + rows) % all.length;
      final row = all[_row];
      var best = 0;
      for (var i = 1; i < row.length; i++) {
        if ((_center(row, i) - _x).abs() <
            (_center(row, best) - _x).abs() - 1e-9) {
          best = i;
        }
      }
      _col = best;
    });
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.arrowUp || k == LogicalKeyboardKey.arrowDown) {
      _move(k == LogicalKeyboardKey.arrowUp ? -1 : 1, 0);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.arrowLeft ||
        k == LogicalKeyboardKey.arrowRight) {
      _move(0, k == LogicalKeyboardKey.arrowLeft ? -1 : 1);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.select ||
        k == LogicalKeyboardKey.enter ||
        k == LogicalKeyboardKey.numpadEnter ||
        k == LogicalKeyboardKey.gameButtonA) {
      final key = _rows[_row][_col];
      // Basılı tutunca yalnızca silme yinelenir.
      if (e is KeyDownEvent || key.act == _Act.erase) _press(key);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.backspace) {
      _erase();
      return KeyEventResult.handled;
    }
    // Kumandanın rakam tuşları ya da takılı bir USB klavye.
    final ch = e.character;
    if (ch != null && ch.isNotEmpty && ch.codeUnitAt(0) >= 32 && ch != '\x7f') {
      _insert(ch);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  // ---- Görünüm ----
  Widget _key(_Key k, bool on, double height) {
    final lit = (k.act == _Act.shift && _upper) ||
        (k.act == _Act.symbols && _signs);
    return Expanded(
      flex: k.width,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _press(k),
        child: Container(
          height: height,
          margin: const EdgeInsets.all(2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on
                ? SfColors.pink
                : lit || k.act == _Act.done
                    ? SfColors.purple
                    : Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: on ? Colors.white : Colors.transparent, width: 2.5),
          ),
          child: k.icon != null
              ? Icon(k.icon, size: height * 0.5)
              : FittedBox(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(k.text == ' ' ? '␣' : k.text,
                        translate: k.act == _Act.done,
                        style: TextStyle(
                            fontSize: height * 0.42,
                            fontWeight: FontWeight.w700)),
                  ),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    final height =
        (MediaQuery.sizeOf(context).height * 0.5 / rows.length - 4)
            .clamp(28.0, 52.0);
    var shown = _text;
    if (_widget.obscureText) {
      shown = '•' * _text.length;
      if (_peek && _at > 0) {
        shown = shown.replaceRange(_at - 1, _at, _text[_at - 1]);
      }
    }
    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: _number ? 360 : 820),
              child: Material(
                color: SfColors.surface,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(6, 0, 6, 2),
                        child: Text(widget.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 13, color: Colors.white70)),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
                        // Uzun adreste imlecin olduğu yer görünür kalır.
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          reverse: true,
                          child: RichText(
                            textDirection: TextDirection.ltr,
                            text: TextSpan(
                              style: const TextStyle(
                                  fontSize: 22,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600),
                              children: [
                                TextSpan(text: shown.substring(0, _at)),
                                const TextSpan(
                                    text: '|',
                                    style: TextStyle(color: SfColors.pink)),
                                TextSpan(text: shown.substring(_at)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Column(children: [
                          for (final (r, row) in rows.indexed)
                            Row(children: [
                              for (final (c, k) in row.indexed)
                                _key(k, r == _row && c == _col, height),
                            ]),
                        ]),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
