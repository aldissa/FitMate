import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens from the Stitch "Kinetic Precision" system.
///
/// `fitnessGreen`, `calorieCoral` and `hydrationBlue` are the brand fills.
/// `greenText`, `coralText` and `blueText` are the same hues tuned so they stay
/// readable as text or icons on the light theme's white surfaces.
@immutable
class KineticTokens extends ThemeExtension<KineticTokens> {
  final Color bg;
  final Color surface;
  final Color surfaceElevated;
  final Color textPrimary;
  final Color textSecondary;
  final Color fitnessGreen;
  final Color onFitnessGreen;
  final Color calorieCoral;
  final Color hydrationBlue;
  final Color greenText;
  final Color coralText;
  final Color blueText;
  final Color innerBorder;
  final Color glassOverlay;

  const KineticTokens({
    required this.bg,
    required this.surface,
    required this.surfaceElevated,
    required this.textPrimary,
    required this.textSecondary,
    required this.fitnessGreen,
    required this.onFitnessGreen,
    required this.calorieCoral,
    required this.hydrationBlue,
    required this.greenText,
    required this.coralText,
    required this.blueText,
    required this.innerBorder,
    required this.glassOverlay,
  });

  static const dark = KineticTokens(
    bg: Color(0xFF111318),
    surface: Color(0xFF1B1F27),
    surfaceElevated: Color(0xFF292F39),
    textPrimary: Color(0xFFF4F6F8),
    textSecondary: Color(0xFF9AA4B2),
    fitnessGreen: Color(0xFF74D99B),
    onFitnessGreen: Color(0xFF0B1F14),
    calorieCoral: Color(0xFFFF8A73),
    hydrationBlue: Color(0xFF7DB8FF),
    greenText: Color(0xFF74D99B),
    coralText: Color(0xFFFF8A73),
    blueText: Color(0xFF7DB8FF),
    innerBorder: Color(0x14F4F6F8), // rgba(244, 246, 248, 0.08)
    glassOverlay: Color(0xD91B1F27), // 85% opacity
  );

  static const light = KineticTokens(
    bg: Color(0xFFF6F8F7),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFE9EFEB),
    textPrimary: Color(0xFF202A24),
    textSecondary: Color(0xFF5B6B62),
    fitnessGreen: Color(0xFF74D99B),
    onFitnessGreen: Color(0xFF0B1F14),
    calorieCoral: Color(0xFFFF8A73),
    hydrationBlue: Color(0xFF7DB8FF),
    greenText: Color(0xFF006D3F),
    coralText: Color(0xFFB5402B),
    blueText: Color(0xFF1F66B5),
    innerBorder: Color(0x0F202A24), // rgba(32, 42, 36, 0.06)
    glassOverlay: Color(0xD9FFFFFF), // 85% opacity
  );

  @override
  KineticTokens copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceElevated,
    Color? textPrimary,
    Color? textSecondary,
    Color? fitnessGreen,
    Color? onFitnessGreen,
    Color? calorieCoral,
    Color? hydrationBlue,
    Color? greenText,
    Color? coralText,
    Color? blueText,
    Color? innerBorder,
    Color? glassOverlay,
  }) {
    return KineticTokens(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      fitnessGreen: fitnessGreen ?? this.fitnessGreen,
      onFitnessGreen: onFitnessGreen ?? this.onFitnessGreen,
      calorieCoral: calorieCoral ?? this.calorieCoral,
      hydrationBlue: hydrationBlue ?? this.hydrationBlue,
      greenText: greenText ?? this.greenText,
      coralText: coralText ?? this.coralText,
      blueText: blueText ?? this.blueText,
      innerBorder: innerBorder ?? this.innerBorder,
      glassOverlay: glassOverlay ?? this.glassOverlay,
    );
  }

  @override
  KineticTokens lerp(ThemeExtension<KineticTokens>? other, double t) {
    if (other is! KineticTokens) return this;
    return KineticTokens(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      fitnessGreen: Color.lerp(fitnessGreen, other.fitnessGreen, t)!,
      onFitnessGreen: Color.lerp(onFitnessGreen, other.onFitnessGreen, t)!,
      calorieCoral: Color.lerp(calorieCoral, other.calorieCoral, t)!,
      hydrationBlue: Color.lerp(hydrationBlue, other.hydrationBlue, t)!,
      greenText: Color.lerp(greenText, other.greenText, t)!,
      coralText: Color.lerp(coralText, other.coralText, t)!,
      blueText: Color.lerp(blueText, other.blueText, t)!,
      innerBorder: Color.lerp(innerBorder, other.innerBorder, t)!,
      glassOverlay: Color.lerp(glassOverlay, other.glassOverlay, t)!,
    );
  }
}

class KineticTypography {
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  /// Rest timer and other large live readouts.
  static TextStyle timer(Color color) => GoogleFonts.inter(
        fontSize: 44,
        fontWeight: FontWeight.w700,
        height: 1.0,
        letterSpacing: -0.03 * 44,
        color: color,
        fontFeatures: tabular,
      );

  static TextStyle displayLgMobile(Color color) => GoogleFonts.inter(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        height: 48 / 40,
        letterSpacing: -0.025 * 40,
        color: color,
        fontFeatures: tabular,
      );

  static TextStyle headlineLg(Color color) => GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        height: 40 / 32,
        letterSpacing: -0.02 * 32,
        color: color,
      );

  static TextStyle headlineMd(Color color) => GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 32 / 24,
        letterSpacing: -0.015 * 24,
        color: color,
      );

  static TextStyle numericStat(Color color) => GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 32 / 28,
        letterSpacing: -0.02 * 28,
        color: color,
        fontFeatures: tabular,
      );

  static TextStyle titleLg(Color color) => GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 28 / 20,
        letterSpacing: -0.01 * 20,
        color: color,
      );

  static TextStyle titleMd(Color color) => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 24 / 16,
        letterSpacing: -0.005 * 16,
        color: color,
      );

  static TextStyle bodyLg(Color color) => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 24 / 16,
        color: color,
      );

  static TextStyle bodyMd(Color color) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
        color: color,
      );

  static TextStyle bodySm(Color color) => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 16 / 12,
        letterSpacing: 0.01 * 12,
        color: color,
      );

  static TextStyle labelLg(Color color) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        letterSpacing: 0.01 * 14,
        color: color,
      );

  static TextStyle labelMd(Color color) => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 16 / 12,
        letterSpacing: 0.02 * 12,
        color: color,
      );

  static TextStyle labelSm(Color color) => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 14 / 11,
        letterSpacing: 0.04 * 11,
        color: color,
      );
}

class KineticTheme {
  static const double radiusCard = 24.0;
  static const double radiusInput = 16.0;
  static const double radiusPill = 9999.0;

  static ThemeData buildDark() {
    const tokens = KineticTokens.dark;
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF90F6B5),
      onPrimary: Color(0xFF00391E),
      primaryContainer: Color(0xFF74D99B),
      onPrimaryContainer: Color(0xFF0B1F14),
      secondary: Color(0xFFFFB4A5),
      onSecondary: Color(0xFF601306),
      secondaryContainer: Color(0xFF822C1C),
      onSecondaryContainer: Color(0xFFFF9F8C),
      tertiary: Color(0xFFD0E2FF),
      onTertiary: Color(0xFF00325A),
      tertiaryContainer: Color(0xFF7DB8FF),
      onTertiaryContainer: Color(0xFF005391),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      surface: Color(0xFF0F131B),
      onSurface: Color(0xFFDFE2ED),
      outline: Color(0xFF889489),
      outlineVariant: Color(0xFF3E4941),
    );
    return _build(Brightness.dark, scheme, tokens, ThemeData.dark().textTheme);
  }

  static ThemeData buildLight() {
    const tokens = KineticTokens.light;
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF006D3F),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFF74D99B),
      onPrimaryContainer: Color(0xFF0B1F14),
      secondary: Color(0xFFC44D36),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFFF8A73),
      onSecondaryContainer: Color(0xFF3F0400),
      tertiary: Color(0xFF1F66B5),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFF7DB8FF),
      onTertiaryContainer: Color(0xFF001C37),
      error: Color(0xFFBA1A1A),
      onError: Color(0xFFFFFFFF),
      surface: Color(0xFFF6F8F7),
      onSurface: Color(0xFF202A24),
      outline: Color(0xFF5B6B62),
      outlineVariant: Color(0xFFD6DFD9),
    );
    return _build(Brightness.light, scheme, tokens, ThemeData.light().textTheme);
  }

  static ThemeData _build(
    Brightness brightness,
    ColorScheme scheme,
    KineticTokens tokens,
    TextTheme base,
  ) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.bg,
      textTheme: GoogleFonts.interTextTheme(base),
      extensions: [tokens],
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: tokens.surfaceElevated,
        contentTextStyle: KineticTypography.bodyMd(tokens.textPrimary),
        actionTextColor: tokens.greenText,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusInput),
          side: BorderSide(color: tokens.innerBorder),
        ),
      ),
    );
  }
}

extension KineticContextExt on BuildContext {
  KineticTokens get kinetic =>
      Theme.of(this).extension<KineticTokens>() ?? KineticTokens.dark;
}
