import 'package:flutter/material.dart';

/// Strongly-typed view of the theme JSON served by `/api/theme`.
///
/// Mirrors the schema in `backend/src/theme.js`. Unknown keys are ignored,
/// missing keys fall back to bundled defaults so the app never crashes on a
/// partially-populated server response.
class ThemeConfig {
  const ThemeConfig({
    required this.version,
    required this.typography,
    required this.shape,
    required this.spacing,
    required this.colors,
  });

  final int version;
  final ThemeTypography typography;
  final ThemeShape shape;
  final ThemeSpacing spacing;
  final ThemeColors colors;

  static const ThemeConfig bundled = ThemeConfig(
    version: 1,
    typography: ThemeTypography(
      fontFamily: 'Outfit',
      headingWeight: 700,
      bodyWeight: 300,
      scale: 1.0,
    ),
    shape: ThemeShape(
      radiusSmall: 8,
      radiusMedium: 14,
      radiusLarge: 28,
      borderWidth: 1.2,
    ),
    spacing: ThemeSpacing(base: 8),
    // "Playful Discovery" palette — neutral canvas so the AI posters are the
    // hero; a single violet accent (used app-wide via the appBackground token,
    // which many widgets consume as the accent colour). The real page canvas is
    // a neutral grey supplied by AppTheme, not this token.
    colors: ThemeColors(
      appBackground:        Color(0xFF7C5CFF),
      appBackgroundDeep:    Color(0xFF6A48F5),
      appBackgroundSoft:    Color(0xFF9B7BFF),
      heading:              Color(0xFF151420),
      mutedOnPrimary:       Color(0xFF5C6178),
      bodyOnPrimary:        Color(0xFF151420),
      cardSurface:          Color(0xFFFFFFFF),
      cardBorder:           Color(0x14151420),
      cardFrontHeading:     Color(0xFFFFFFFF),
      cardBackBg:           Color(0xFFFFFFFF),
      cardBackHeading:      Color(0xFF151420),
      cardBackBody:         Color(0xFF2C2F3D),
      cardBackAccent:       Color(0xFF7C5CFF),
      detailBg:             Color(0xFFF4F5FA),
      detailHeading:        Color(0xFF151420),
      detailBody:           Color(0xFF454A5E),
      detailSectionAccent:  Color(0xFF7C5CFF),
      navBarBg:             Color(0xFFFFFFFF),
      navBarActive:         Color(0xFF7C5CFF),
      navBarInactive:       Color(0xFF8B90A6),
      buttonBg:             Color(0xFF7C5CFF),
      buttonFg:             Color(0xFFFFFFFF),
      chipBg:               Color(0xFFF1F0F7),
      chipFg:               Color(0xFF151420),
      error:                Color(0xFFE23048),
      success:              Color(0xFF12B886),
    ),
  );

  factory ThemeConfig.fromJson(Map<String, dynamic> json) {
    final t = (json['typography'] as Map?) ?? const {};
    final s = (json['shape'] as Map?) ?? const {};
    final sp = (json['spacing'] as Map?) ?? const {};
    final c = (json['colors'] as Map?) ?? const {};
    final defaults = bundled;
    return ThemeConfig(
      version: (json['version'] as num?)?.toInt() ?? defaults.version,
      typography: ThemeTypography(
        fontFamily:    (t['fontFamily']    as String?) ?? defaults.typography.fontFamily,
        headingWeight: (t['headingWeight'] as num?)?.toInt() ?? defaults.typography.headingWeight,
        bodyWeight:    (t['bodyWeight']    as num?)?.toInt() ?? defaults.typography.bodyWeight,
        scale:         (t['scale']         as num?)?.toDouble() ?? defaults.typography.scale,
      ),
      shape: ThemeShape(
        radiusSmall:  (s['radiusSmall']  as num?)?.toDouble() ?? defaults.shape.radiusSmall,
        radiusMedium: (s['radiusMedium'] as num?)?.toDouble() ?? defaults.shape.radiusMedium,
        radiusLarge:  (s['radiusLarge']  as num?)?.toDouble() ?? defaults.shape.radiusLarge,
        borderWidth:  (s['borderWidth']  as num?)?.toDouble() ?? defaults.shape.borderWidth,
      ),
      spacing: ThemeSpacing(
        base: (sp['base'] as num?)?.toDouble() ?? defaults.spacing.base,
      ),
      colors: ThemeColors(
        appBackground:        _hex(c['appBackground'],        defaults.colors.appBackground),
        appBackgroundDeep:    _hex(c['appBackgroundDeep'],    defaults.colors.appBackgroundDeep),
        appBackgroundSoft:    _hex(c['appBackgroundSoft'],    defaults.colors.appBackgroundSoft),
        heading:              _hex(c['heading'],              defaults.colors.heading),
        mutedOnPrimary:       _hex(c['mutedOnPrimary'],       defaults.colors.mutedOnPrimary),
        bodyOnPrimary:        _hex(c['bodyOnPrimary'],        defaults.colors.bodyOnPrimary),
        cardSurface:          _hex(c['cardSurface'],          defaults.colors.cardSurface),
        cardBorder:           _hex(c['cardBorder'],           defaults.colors.cardBorder),
        cardFrontHeading:     _hex(c['cardFrontHeading'],     defaults.colors.cardFrontHeading),
        cardBackBg:           _hex(c['cardBackBg'],           defaults.colors.cardBackBg),
        cardBackHeading:      _hex(c['cardBackHeading'],      defaults.colors.cardBackHeading),
        cardBackBody:         _hex(c['cardBackBody'],         defaults.colors.cardBackBody),
        cardBackAccent:       _hex(c['cardBackAccent'],       defaults.colors.cardBackAccent),
        detailBg:             _hex(c['detailBg'],             defaults.colors.detailBg),
        detailHeading:        _hex(c['detailHeading'],        defaults.colors.detailHeading),
        detailBody:           _hex(c['detailBody'],           defaults.colors.detailBody),
        detailSectionAccent:  _hex(c['detailSectionAccent'],  defaults.colors.detailSectionAccent),
        navBarBg:             _hex(c['navBarBg'],             defaults.colors.navBarBg),
        navBarActive:         _hex(c['navBarActive'],         defaults.colors.navBarActive),
        navBarInactive:       _hex(c['navBarInactive'],       defaults.colors.navBarInactive),
        buttonBg:             _hex(c['buttonBg'],             defaults.colors.buttonBg),
        buttonFg:             _hex(c['buttonFg'],             defaults.colors.buttonFg),
        chipBg:               _hex(c['chipBg'],               defaults.colors.chipBg),
        chipFg:               _hex(c['chipFg'],               defaults.colors.chipFg),
        error:                _hex(c['error'],                defaults.colors.error),
        success:              _hex(c['success'],              defaults.colors.success),
      ),
    );
  }

  /// Parse `#RRGGBB` or `#AARRGGBB` (admin-edited) into a Flutter [Color].
  static Color _hex(Object? raw, Color fallback) {
    if (raw is! String) return fallback;
    var s = raw.trim();
    if (s.startsWith('#')) s = s.substring(1);
    if (s.length == 6) s = 'FF$s';
    if (s.length != 8) return fallback;
    final v = int.tryParse(s, radix: 16);
    if (v == null) return fallback;
    return Color(v);
  }
}

class ThemeTypography {
  const ThemeTypography({
    required this.fontFamily,
    required this.headingWeight,
    required this.bodyWeight,
    required this.scale,
  });
  final String fontFamily;
  final int headingWeight;
  final int bodyWeight;
  final double scale;

  FontWeight get headingFw => _w(headingWeight);
  FontWeight get bodyFw => _w(bodyWeight);

  static FontWeight _w(int n) {
    switch ((n / 100).round() * 100) {
      case 100: return FontWeight.w100;
      case 200: return FontWeight.w200;
      case 300: return FontWeight.w300;
      case 400: return FontWeight.w400;
      case 500: return FontWeight.w500;
      case 600: return FontWeight.w600;
      case 700: return FontWeight.w700;
      case 800: return FontWeight.w800;
      case 900: return FontWeight.w900;
      default:  return FontWeight.w400;
    }
  }
}

class ThemeShape {
  const ThemeShape({
    required this.radiusSmall,
    required this.radiusMedium,
    required this.radiusLarge,
    required this.borderWidth,
  });
  final double radiusSmall;
  final double radiusMedium;
  final double radiusLarge;
  final double borderWidth;
}

class ThemeSpacing {
  const ThemeSpacing({required this.base});
  final double base;
}

class ThemeColors {
  const ThemeColors({
    required this.appBackground,
    required this.appBackgroundDeep,
    required this.appBackgroundSoft,
    required this.heading,
    required this.mutedOnPrimary,
    required this.bodyOnPrimary,
    required this.cardSurface,
    required this.cardBorder,
    required this.cardFrontHeading,
    required this.cardBackBg,
    required this.cardBackHeading,
    required this.cardBackBody,
    required this.cardBackAccent,
    required this.detailBg,
    required this.detailHeading,
    required this.detailBody,
    required this.detailSectionAccent,
    required this.navBarBg,
    required this.navBarActive,
    required this.navBarInactive,
    required this.buttonBg,
    required this.buttonFg,
    required this.chipBg,
    required this.chipFg,
    required this.error,
    required this.success,
  });

  final Color appBackground;
  final Color appBackgroundDeep;
  final Color appBackgroundSoft;
  final Color heading;
  final Color mutedOnPrimary;
  final Color bodyOnPrimary;
  final Color cardSurface;
  final Color cardBorder;
  final Color cardFrontHeading;
  final Color cardBackBg;
  final Color cardBackHeading;
  final Color cardBackBody;
  final Color cardBackAccent;
  final Color detailBg;
  final Color detailHeading;
  final Color detailBody;
  final Color detailSectionAccent;
  final Color navBarBg;
  final Color navBarActive;
  final Color navBarInactive;
  final Color buttonBg;
  final Color buttonFg;
  final Color chipBg;
  final Color chipFg;
  final Color error;
  final Color success;
}
