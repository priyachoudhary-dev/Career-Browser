import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'theme_config.dart';

/// Builds Flutter [ThemeData] from an admin-controlled [ThemeConfig].
///
/// All hardcoded brand constants are gone — every value flows from the
/// server-fetched config (or its bundled fallback). The handful of
/// non-Material tokens (card-back accent, banner shadow, etc.) live on
/// [AppTokens] as an [InheritedWidget] for widgets to consume.
class AppTheme {
  /// Build the Material [ThemeData] for the given [ThemeConfig].
  static ThemeData build(ThemeConfig cfg) =>
      _build(cfg, cfg.colors, Brightness.light);

  /// Dark variant: swaps a handful of admin-controlled colours that don't
  /// read well in dark mode (deeper magenta background, white body text,
  /// near-black card surface) and rebuilds with [Brightness.dark]. All
  /// non-colour tokens (typography, shape, spacing) flow through unchanged.
  static ThemeData buildDark(ThemeConfig cfg) =>
      _build(cfg, _darkColors(cfg.colors), Brightness.dark);

  /// Returns a [ThemeConfig] with the dark-mode palette spliced in. Use
  /// this to feed [AppTokens] when the user has opted into dark mode so
  /// widget-level `AppTokens.of(context).colors` matches the [ThemeData]
  /// MaterialApp is rendering.
  static ThemeConfig darkConfig(ThemeConfig cfg) => ThemeConfig(
        version: cfg.version,
        typography: cfg.typography,
        shape: cfg.shape,
        spacing: cfg.spacing,
        colors: _darkColors(cfg.colors),
      );

  static ThemeData _build(ThemeConfig cfg, ThemeColors c, Brightness brightness) {
    final t = cfg.typography;
    final s = cfg.shape;
    final scale = t.scale;

    // Neutral page canvas, kept separate from the violet accent token
    // (`appBackground`) so the AI poster art stays the only saturated object.
    final canvas = brightness == Brightness.dark
        ? const Color(0xFF0F1018)
        : const Color(0xFFF4F5FA);
    final surf2 = brightness == Brightness.dark
        ? const Color(0xFF171B27)
        : const Color(0xFFEDEFF6);

    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.appBackground,
      onPrimary: Colors.white,
      secondary: c.appBackgroundDeep,
      onSecondary: Colors.white,
      surface: canvas,
      onSurface: c.bodyOnPrimary,
      surfaceContainerLowest: canvas,
      surfaceContainerLow: surf2,
      surfaceContainer: c.cardSurface,
      surfaceContainerHigh: c.cardBackBg,
      surfaceContainerHighest: surf2,
      surfaceTint: Colors.transparent,
      error: c.error,
      onError: c.heading,
      outline: c.heading.withValues(alpha: 0.35),
      outlineVariant: c.heading.withValues(alpha: 0.18),
      inverseSurface: c.cardBackBody,
      onInverseSurface: c.heading,
      inversePrimary: c.appBackground,
      shadow: Colors.black,
      scrim: Colors.black,
    );

    TextStyle font({
      double? size,
      FontWeight weight = FontWeight.w400,
      Color? color,
      double? height,
      double? letterSpacing,
    }) =>
        GoogleFonts.getFont(
          t.fontFamily,
          fontSize: size == null ? null : size * scale,
          fontWeight: weight,
          color: color,
          height: height,
          letterSpacing: letterSpacing,
        );

    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      scaffoldBackgroundColor: canvas,
      canvasColor: canvas,
      splashFactory: InkSparkle.splashFactory,
    );

    final textTheme = base.textTheme.copyWith(
      displayLarge:    font(size: 48, weight: t.headingFw, color: c.heading, height: 1.04, letterSpacing: -1.0),
      displayMedium:   font(size: 38, weight: t.headingFw, color: c.heading, height: 1.06, letterSpacing: -0.8),
      displaySmall:    font(size: 32, weight: t.headingFw, color: c.heading, height: 1.1,  letterSpacing: -0.6),
      headlineLarge:   font(size: 30, weight: t.headingFw, color: c.heading, height: 1.12, letterSpacing: -0.4),
      headlineMedium:  font(size: 24, weight: t.headingFw, color: c.heading, height: 1.18, letterSpacing: -0.3),
      headlineSmall:   font(size: 20, weight: t.headingFw, color: c.heading, height: 1.22, letterSpacing: -0.2),
      titleLarge:      font(size: 19, weight: t.headingFw, color: c.heading, height: 1.25, letterSpacing: -0.1),
      titleMedium:     font(size: 16, weight: FontWeight.w600, color: c.heading, height: 1.3),
      titleSmall:      font(size: 14, weight: FontWeight.w600, color: c.heading, height: 1.3),
      bodyLarge:       font(size: 16, weight: t.bodyFw, color: c.bodyOnPrimary, height: 1.55),
      bodyMedium:      font(size: 14, weight: t.bodyFw, color: c.bodyOnPrimary, height: 1.55),
      bodySmall:       font(size: 12.5, weight: FontWeight.w400, color: c.bodyOnPrimary, height: 1.45),
      labelLarge:      font(size: 14, weight: FontWeight.w600, color: c.heading, letterSpacing: 0.2),
      labelMedium:     font(size: 12, weight: FontWeight.w600, color: c.heading, letterSpacing: 0.3),
      labelSmall:      font(size: 11, weight: FontWeight.w600, color: c.heading, letterSpacing: 0.4),
    );

    return base.copyWith(
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: c.heading,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle:
            font(size: 22, weight: t.headingFw, color: c.heading, letterSpacing: -0.2),
        iconTheme: IconThemeData(color: c.heading),
        actionsIconTheme: IconThemeData(color: c.heading),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.buttonBg,
          foregroundColor: c.buttonFg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(s.radiusMedium)),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          textStyle: font(size: 15, weight: FontWeight.w700),
          elevation: 0,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: c.heading),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.cardSurface,
        hintStyle: font(size: 14, weight: t.bodyFw, color: c.bodyOnPrimary.withValues(alpha: 0.55)),
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(s.radiusMedium),
          borderSide: BorderSide(color: c.cardBorder, width: s.borderWidth),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(s.radiusMedium),
          borderSide: BorderSide(color: c.cardBorder, width: s.borderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(s.radiusMedium),
          borderSide: BorderSide(color: c.cardBackBody, width: s.borderWidth + 0.4),
        ),
      ),
      progressIndicatorTheme:
          ProgressIndicatorThemeData(color: c.heading),
      dividerTheme: DividerThemeData(
        color: c.heading.withValues(alpha: 0.22),
        thickness: 1,
        space: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.chipBg,
        side: BorderSide(color: c.cardBorder, width: 1),
        labelStyle: font(size: 13, weight: FontWeight.w500, color: c.chipFg),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: brightness == Brightness.dark ? const Color(0xFFF3F4FB) : const Color(0xFF1E202B),
        contentTextStyle: font(
          size: 14.5,
          weight: FontWeight.w500,
          color: brightness == Brightness.dark ? const Color(0xFF151420) : Colors.white,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(s.radiusMedium)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.navBarBg,
        indicatorColor: c.navBarActive.withValues(alpha: 0.22),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return font(
            size: 11,
            weight: active ? t.headingFw : FontWeight.w500,
            color: active ? c.navBarActive : c.navBarInactive,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return IconThemeData(color: active ? c.navBarActive : c.navBarInactive);
        }),
      ),
    );
  }

  /// Neutral + violet dark-mode palette. Keeps brand magenta visible (chrome,
  /// accents) but moves the page background to a deep wine, cards to a
  /// near-black, and body text to white so contrast holds up. Admin tokens
  /// the user never sees in light mode (chip/nav/etc.) are nudged in the
  /// same direction.
  static ThemeColors _darkColors(ThemeColors c) {
    const violet = Color(0xFF9B7BFF);
    const surface = Color(0xFF1B1D2A);
    return ThemeColors(
      appBackground:        violet,
      appBackgroundDeep:    Color(0xFF7C5CFF),
      appBackgroundSoft:    Color(0xFFB49BFF),
      heading:              Color(0xFFF3F4FB),
      mutedOnPrimary:       Color(0xFFB0B5CC),
      bodyOnPrimary:        Color(0xFFF3F4FB),
      cardSurface:          surface,
      cardBorder:           Color(0x1FFFFFFF),
      cardFrontHeading:     Colors.white,
      cardBackBg:           surface,
      cardBackHeading:      Color(0xFFF3F4FB),
      cardBackBody:         Color(0xFFB0B5CC),
      cardBackAccent:       violet,
      detailBg:             Color(0xFF0F1018),
      detailHeading:        Color(0xFFF3F4FB),
      detailBody:           Color(0xFFC5C9DE),
      detailSectionAccent:  violet,
      navBarBg:             Color(0xFF171926),
      navBarActive:         violet,
      navBarInactive:       Color(0xFF8A90A8),
      buttonBg:             violet,
      buttonFg:             Colors.white,
      chipBg:               Color(0xFF232636),
      chipFg:               Color(0xFFF3F4FB),
      error:                Color(0xFFFF5A6E),
      success:              Color(0xFF2DD4A7),
    );
  }
}

/// Inherited access to the raw [ThemeConfig], for widgets that need tokens
/// beyond what [ThemeData] exposes (e.g. card-back accent color, the wide
/// banner gradient stops, the muted-on-primary text color).
class AppTokens extends InheritedWidget {
  const AppTokens({super.key, required this.config, required super.child});

  final ThemeConfig config;

  ThemeColors get colors => config.colors;
  ThemeShape  get shape  => config.shape;
  ThemeTypography get typography => config.typography;

  static AppTokens of(BuildContext context) {
    final w = context.dependOnInheritedWidgetOfExactType<AppTokens>();
    assert(w != null, 'AppTokens.of called without an AppTokens ancestor');
    return w!;
  }

  @override
  bool updateShouldNotify(AppTokens oldWidget) => oldWidget.config != config;
}
