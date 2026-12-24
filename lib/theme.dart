import 'package:flutter/material.dart' hide Text;

import 'l10n/l10n.dart';

/// SFBETA renkleri ve teması: canlı mor, pembe, turuncu ve turkuaz tonları.
class SfColors {
  static const purple = Color(0xFF7B2FF7);
  static const pink = Color(0xFFF107A3);
  static const orange = Color(0xFFFF8A00);
  static const cyan = Color(0xFF00D2FF);
  static const green = Color(0xFF00E396);
  static const yellow = Color(0xFFFFC837);
  static const bg = Color(0xFF120A26);
  static const surface = Color(0xFF1E1340);

  static const brand = LinearGradient(
    colors: [purple, pink, orange],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const palette = [
    [Color(0xFF7B2FF7), Color(0xFFF107A3)],
    [Color(0xFF00C6FF), Color(0xFF0072FF)],
    [Color(0xFFFF8A00), Color(0xFFE52E71)],
    [Color(0xFF11998E), Color(0xFF38EF7D)],
    [Color(0xFFFC466B), Color(0xFF3F5EFB)],
    [Color(0xFFF7971E), Color(0xFFFFD200)],
    [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
    [Color(0xFFEE0979), Color(0xFFFF6A00)],
  ];

  /// Bir metin için her seferinde aynı renk çiftini verir.
  static List<Color> forText(String s) {
    var h = 0;
    for (final c in s.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    return palette[h % palette.length];
  }
}

/// Kumandayla odaklanan düğmeye kalın beyaz çerçeve.
final _focusSide = WidgetStateProperty.resolveWith<BorderSide?>((s) =>
    s.contains(WidgetState.focused)
        ? const BorderSide(color: Colors.white, width: 3)
        : null);

/// Kumandayla odaklanan simge düğmesine pembe zemin.
final _focusFill = WidgetStateProperty.resolveWith<Color?>(
    (s) => s.contains(WidgetState.focused) ? SfColors.pink : null);

/// Simge düğmeleri için kumanda odak görünümü (AppBar kendi temasını
/// uyguladığı için düğmeye doğrudan verilir).
final tvIconStyle = ButtonStyle(
  backgroundColor: _focusFill,
  side: _focusSide,
  foregroundColor: WidgetStateProperty.resolveWith<Color?>(
      (s) => s.contains(WidgetState.focused) ? Colors.white : null),
);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: SfColors.purple,
    brightness: Brightness.dark,
  ).copyWith(
    primary: const Color(0xFFB388FF),
    secondary: SfColors.pink,
    tertiary: SfColors.orange,
    surface: SfColors.surface,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: SfColors.bg,
    // Kumandayla gezinirken seçili öğe belirgin görünsün.
    focusColor: SfColors.pink.withValues(alpha: 0.6),
    hoverColor: Colors.white.withValues(alpha: 0.08),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
          fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
    ),
    cardTheme: CardThemeData(
      color: SfColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    listTileTheme: const ListTileThemeData(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14))),
    ),
    tabBarTheme: TabBarThemeData(
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: Colors.transparent,
      labelColor: Colors.white,
      unselectedLabelColor: Colors.white70,
      indicator: BoxDecoration(
        gradient: SfColors.brand,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      tabAlignment: TabAlignment.start,
      overlayColor: WidgetStateProperty.resolveWith<Color?>((s) =>
          s.contains(WidgetState.focused)
              ? Colors.white.withValues(alpha: 0.45)
              : null),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.06),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: SfColors.pink,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ).copyWith(side: _focusSide),
    ),
    outlinedButtonTheme:
        OutlinedButtonThemeData(style: ButtonStyle(side: _focusSide)),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        side: _focusSide,
        backgroundColor: _focusFill,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(backgroundColor: _focusFill, side: _focusSide),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: SfColors.purple,
      contentTextStyle: TextStyle(color: Colors.white),
    ),
    progressIndicatorTheme:
        const ProgressIndicatorThemeData(color: SfColors.pink),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : null),
      trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? SfColors.pink : null),
    ),
  );
}

/// Ekranların arkasındaki koyu, renkli degrade.
class GradientBackground extends StatelessWidget {
  final Widget child;
  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A0B3D), SfColors.bg, Color(0xFF0B1A33)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: child,
    );
  }
}

/// Degrade renkli yazı (logo ve başlıklar için).
class GradientText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Gradient gradient;
  const GradientText(this.text,
      {super.key, required this.style, this.gradient = SfColors.brand});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (r) => gradient.createShader(r),
      child: Text(text, style: style.copyWith(color: Colors.white)),
    );
  }
}
