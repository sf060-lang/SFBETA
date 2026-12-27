import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import 'screen_keyboard.dart';

/// Kumandayla kullanılabilen yazı alanı.
///
/// Android'de (telefon, Android TV, Fire TV) alan kumandayla seçildiğinde
/// klavye hemen açılmaz; böylece yukarı/aşağı oklar alanlar arasında geçer.
/// OK tuşuna basınca uygulamanın kumandayla gezilen klavyesi açılır; bazı
/// televizyonlarda cihazın klavyesi hiç açılmaz. Dokununca cihazın klavyesi
/// açılır. Klavyedeki "İleri/Tamam" ile sonraki öğeye geçilir.
class TvField extends StatefulWidget {
  /// Odak düğümünü alıp yazı alanını kuran fonksiyon. Verilen [FocusNode]
  /// yazı alanına geçirilmelidir.
  final Widget Function(BuildContext context, FocusNode node) builder;
  final String label;
  final bool autofocus;

  /// Ekran açılınca doğrudan yazmaya başlansın mı (klavye açılır).
  final bool startEditing;

  const TvField({
    super.key,
    required this.builder,
    required this.label,
    this.autofocus = false,
    this.startEditing = false,
  });

  /// Yazı alanının kumanda modunda çalışıp çalışmadığı.
  static bool get remoteMode => defaultTargetPlatform == TargetPlatform.android;

  @override
  State<TvField> createState() => _TvFieldState();
}

class _TvFieldState extends State<TvField> {
  late final FocusNode _outer = FocusNode(debugLabel: 'alan:${widget.label}');
  late final FocusNode _inner = FocusNode(
      debugLabel: 'yazi:${widget.label}', skipTraversal: TvField.remoteMode);
  bool _outerFocused = false;
  bool _typing = false;

  /// Uygulama kumandayla (ya da tuşlarla) mı kullanılıyor?
  static bool get _byKeys =>
      TvField.remoteMode &&
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  void initState() {
    super.initState();
    if (widget.startEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _byKeys ? _openKeyboard() : _inner.requestFocus();
      });
    }
  }

  @override
  void didUpdateWidget(TvField old) {
    super.didUpdateWidget(old);
    _outer.debugLabel = 'alan:${widget.label}';
    _inner.debugLabel = 'yazi:${widget.label}';
  }

  @override
  void dispose() {
    _outer.dispose();
    _inner.dispose();
    super.dispose();
  }

  /// Kumandayla yazmak için uygulamanın klavyesini açar.
  Future<void> _openKeyboard() async {
    if (_typing) return;
    final field = _inner.context?.findAncestorStateOfType<EditableTextState>();
    if (field == null) {
      _inner.requestFocus();
      return;
    }
    _typing = true;
    _outer.requestFocus();
    final result = await showScreenKeyboard(context, field, widget.label);
    // Odak, kapanan klavyeden bu ekrana dönsün.
    await WidgetsBinding.instance.endOfFrame;
    _typing = false;
    if (!mounted) return;
    if (result == KeyboardResult.system) {
      _inner.requestFocus();
      await WidgetsBinding.instance.endOfFrame;
      if (mounted && _inner.hasFocus) {
        SystemChannels.textInput.invokeMethod<void>('TextInput.show').ignore();
      }
      return;
    }
    _outer.requestFocus();
    if (result != KeyboardResult.done || !field.mounted) return;
    final edit = field.widget;
    if (edit.onSubmitted != null) {
      edit.onSubmitted!(edit.controller.text);
    } else if (edit.textInputAction == TextInputAction.next) {
      _outer.nextFocus();
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (_inner.hasPrimaryFocus &&
        (k == LogicalKeyboardKey.select ||
            k == LogicalKeyboardKey.gameButtonA)) {
      // Cihazın klavyesi açılmadı ya da kapatıldı; alan takılı kalmasın.
      _openKeyboard();
      return KeyEventResult.handled;
    }
    if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
    if (k == LogicalKeyboardKey.select ||
        k == LogicalKeyboardKey.enter ||
        k == LogicalKeyboardKey.numpadEnter ||
        k == LogicalKeyboardKey.gameButtonA) {
      _openKeyboard();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final field = widget.builder(context, _inner);
    if (!TvField.remoteMode) return field;
    return Focus(
      focusNode: _outer,
      autofocus: widget.autofocus,
      onFocusChange: (f) => setState(() => _outerFocused = f),
      onKeyEvent: _onKey,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _outerFocused ? SfColors.pink : Colors.transparent,
            width: 3,
          ),
        ),
        child: field,
      ),
    );
  }
}
