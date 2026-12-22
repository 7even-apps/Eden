import 'package:flutter/material.dart';

abstract final class EdenColors {
  static const forest = Color(0xFF0F1F15);
  static const forestSurface = Color(0xFF1A2E21);
  static const cream = Color(0xFFF5F1E6);
  static const creamSurface = Color(0xFFFFFCF5);
  static const ink = Color(0xFF17251B);
  static const leaf = Color(0xFF6CC36A);
  static const edenGreen = Color(0xFF2F7A36);
  static const soil = Color(0xFF8B5A34);
  static const water = Color(0xFF2F74A8);
}

abstract final class EdenFonts {
  static const display = 'Fraunces';
  static const body = 'Inter';
}

@immutable
class EdenPalette extends ThemeExtension<EdenPalette> {
  const EdenPalette({
    required this.background,
    required this.surface,
    required this.foreground,
    required this.mutedForeground,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.border,
    required this.soil,
    required this.water,
    required this.error,
  });

  final Color background;
  final Color surface;
  final Color foreground;
  final Color mutedForeground;
  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color border;
  final Color soil;
  final Color water;
  final Color error;

  static const EdenPalette light = EdenPalette(
    background: EdenColors.cream,
    surface: EdenColors.creamSurface,
    foreground: EdenColors.ink,
    mutedForeground: Color(0xFF5B6B5F),
    primary: EdenColors.edenGreen,
    onPrimary: EdenColors.cream,
    accent: EdenColors.edenGreen,
    border: Color(0x1F17251B),
    soil: EdenColors.soil,
    water: EdenColors.water,
    error: Color(0xFFB3261E),
  );

  static const EdenPalette dark = EdenPalette(
    background: EdenColors.forest,
    surface: EdenColors.forestSurface,
    foreground: EdenColors.cream,
    mutedForeground: Color(0xFFA9B8AC),
    primary: EdenColors.edenGreen,
    onPrimary: EdenColors.cream,
    accent: EdenColors.leaf,
    border: Color(0x1FF5F1E6),
    soil: Color(0xFFC08A5C),
    water: Color(0xFF6FA8D6),
    error: Color(0xFFF2B8B5),
  );

  @override
  EdenPalette copyWith({
    Color? background,
    Color? surface,
    Color? foreground,
    Color? mutedForeground,
    Color? primary,
    Color? onPrimary,
    Color? accent,
    Color? border,
    Color? soil,
    Color? water,
    Color? error,
  }) {
    return EdenPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      foreground: foreground ?? this.foreground,
      mutedForeground: mutedForeground ?? this.mutedForeground,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      border: border ?? this.border,
      soil: soil ?? this.soil,
      water: water ?? this.water,
      error: error ?? this.error,
    );
  }

  @override
  EdenPalette lerp(ThemeExtension<EdenPalette>? other, double t) {
    if (other is! EdenPalette) return this;
    return EdenPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      foreground: Color.lerp(foreground, other.foreground, t)!,
      mutedForeground: Color.lerp(mutedForeground, other.mutedForeground, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      border: Color.lerp(border, other.border, t)!,
      soil: Color.lerp(soil, other.soil, t)!,
      water: Color.lerp(water, other.water, t)!,
      error: Color.lerp(error, other.error, t)!,
    );
  }
}

extension EdenPaletteContext on BuildContext {
  EdenPalette get palette =>
      Theme.of(this).extension<EdenPalette>() ?? EdenPalette.light;
}

abstract final class EdenTheme {
  static ThemeData light() => _build(EdenPalette.light, Brightness.light);

  static ThemeData dark() => _build(EdenPalette.dark, Brightness.dark);

  static TextStyle display(double size, {double weight = 600}) => TextStyle(
    fontFamily: EdenFonts.display,
    fontSize: size,
    fontVariations: [FontVariation('wght', weight)],
    height: 1.1,
  );

  static ThemeData _build(EdenPalette p, Brightness brightness) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: EdenFonts.body,
    );
    final scheme =
        ColorScheme.fromSeed(
          seedColor: EdenColors.edenGreen,
          brightness: brightness,
        ).copyWith(
          primary: p.primary,
          onPrimary: p.onPrimary,
          surface: p.surface,
          onSurface: p.foreground,
          error: p.error,
          outline: p.border,
        );
    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      extensions: [p],
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.foreground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: display(22).copyWith(color: p.foreground),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: EdenFonts.body,
            fontSize: 16,
            fontVariations: [FontVariation('wght', 600)],
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.foreground,
          backgroundColor: p.surface,
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: p.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: EdenFonts.body,
            fontSize: 16,
            fontVariations: [FontVariation('wght', 600)],
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.border),
        ),
      ),
      dividerTheme: DividerThemeData(color: p.border),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
    );
  }
}
