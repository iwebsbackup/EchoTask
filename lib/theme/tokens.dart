import 'package:material_ui/material_ui.dart';

/// EchoDesk colours (light theme from the design system).
class C {
  C._();
  static const primary = Color(0xFF00288E);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFF1E40AF);
  static const secondary = Color(0xFF525C87);
  static const secondaryContainer = Color(0xFFE1E5F8);
  static const onSecondaryContainer = Color(0xFF191B26);
  static const tertiary = Color(0xFF920028);
  static const tertiaryContainer = Color(0xFFFFEDEC);
  static const onTertiaryContainer = Color(0xFF68001A);
  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onErrorContainer = Color(0xFF93000A);

  static const surface = Color(0xFFF8F9FB);
  static const surfaceLowest = Color(0xFFFFFFFF);
  static const surfaceLow = Color(0xFFF2F4F6);
  static const surfaceContainer = Color(0xFFEDEEF0);
  static const surfaceHighest = Color(0xFFE1E2E4);
  static const onSurface = Color(0xFF191C1E);
  static const onSurfaceVariant = Color(0xFF444653);
  static const outline = Color(0xFF757684);
  static const outlineVariant = Color(0xFFC4C5D5);

  static const accent = Color(0xFFE11D48);
  static const success = Color(0xFF15803D);
  static const onSuccess = Color(0xFFFFFFFF);
  static const successContainer = Color(0xFFDCFCE7);
  static const onSuccessContainer = Color(0xFF14532D);
  static const warning = Color(0xFFB45309);
  static const warningContainer = Color(0xFFFEF3C7);
  static const onWarningContainer = Color(0xFF78350F);
  static const info = Color(0xFF0369A1);
  static const infoContainer = Color(0xFFE0F2FE);
  static const onInfoContainer = Color(0xFF0C4A6E);
}

/// Radii.
class R {
  R._();
  static const double xs = 4;
  static const double sm = 6;
  static const double md = 8;
  static const double lg = 12;
  static const double xl = 16;
  static const double full = 999;
}

/// Typography tokens: Outfit (headlines), DM Sans (body), IBM Plex Mono (ids, times).
class T {
  T._();

  static TextStyle _v(
    String family,
    double size,
    double lh,
    double w, {
    double ls = 0,
    Color color = C.onSurface,
    bool tab = false,
  }) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      height: lh / size,
      letterSpacing: ls,
      color: color,
      fontVariations: [FontVariation('wght', w)],
      fontFeatures: tab ? const [FontFeature.tabularFigures()] : null,
    );
  }

  static TextStyle _mono(
    double size,
    double lh,
    FontWeight w, {
    double ls = 0,
    Color color = C.onSurface,
  }) {
    return TextStyle(
      fontFamily: 'IBM Plex Mono',
      fontSize: size,
      height: lh / size,
      fontWeight: w,
      letterSpacing: ls,
      color: color,
    );
  }

  static TextStyle get displayLgMobile =>
      _v('Outfit', 28, 34, 700, ls: -0.4, tab: true);
  static TextStyle get headlineLg =>
      _v('Outfit', 24, 30, 600, ls: -0.3, tab: true);
  static TextStyle get headlineMd => _v('Outfit', 20, 26, 600, ls: -0.2);
  static TextStyle get titleLg => _v('Outfit', 18, 24, 600, ls: -0.1);
  static TextStyle get titleMd => _v('DM Sans', 16, 22, 600);
  static TextStyle get bodyLg => _v('DM Sans', 15, 22, 400);
  static TextStyle get bodyMd => _v('DM Sans', 14, 20, 400);
  static TextStyle get bodySm => _v('DM Sans', 13, 18, 400);
  static TextStyle get labelLg => _v('DM Sans', 14, 18, 600, ls: 0.1);
  static TextStyle get labelMd => _v('DM Sans', 12, 16, 600, ls: 0.2);
  static TextStyle get labelSm => _v('DM Sans', 12, 14, 500, ls: 0.2);
  static TextStyle get monoMd => _mono(13, 18, FontWeight.w500);
  static TextStyle get monoSm => _mono(12, 14, FontWeight.w500, ls: 0.2);
}
