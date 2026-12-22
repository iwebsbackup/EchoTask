import 'package:material_ui/material_ui.dart';

/// EchoDesk colours (light theme from the design system).
class C {
  C._();
  static const primary = Color(0xFF004331);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFF0D5C46);
  static const secondary = Color(0xFF4A6459);
  static const secondaryContainer = Color(0xFFCCE9DB);
  static const onSecondaryContainer = Color(0xFF1C352C);
  static const tertiary = Color(0xFF9E4300);
  static const tertiaryContainer = Color(0xFFFFDBCB);
  static const onTertiaryContainer = Color(0xFF552100);
  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onErrorContainer = Color(0xFF93000A);

  static const surface = Color(0xFFFFFFFF);
  static const surfaceLowest = Color(0xFFFFFFFF);
  static const surfaceLow = Color(0xFFF3F4EE);
  static const surfaceContainer = Color(0xFFEEEEE8);
  static const surfaceHighest = Color(0xFFE2E3DD);
  static const onSurface = Color(0xFF1A1C19);
  static const onSurfaceVariant = Color(0xFF3F4944);
  static const outline = Color(0xFF6F7974);
  static const outlineVariant = Color(0xFFBFC9C2);

  static const surfaceHigh = Color(0xFFE8E9E2);
  static const onAccent = Color(0xFF232323);
  static const accent = Color(0xFFD96B27);
  static const success = Color(0xFF15803D);
  static const onSuccess = Color(0xFFFFFFFF);
  static const successContainer = Color(0xFFDCFCE7);
  static const onSuccessContainer = Color(0xFF14532D);
  static const warning = Color(0xFFA14B07);
  static const warningContainer = Color(0xFFFEF3C7);
  static const onWarningContainer = Color(0xFF78350F);
  static const info = Color(0xFF0F5E78);
  static const infoContainer = Color(0xFFE0F2FE);
  static const onInfoContainer = Color(0xFF0C4A6E);
}

/// Radii.
class R {
  R._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double full = 999;
}

/// Typography tokens: Space Grotesk (headlines), Geist (body), Space Mono (ids, times).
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
      fontFamily: 'Space Mono',
      fontSize: size,
      height: lh / size,
      fontWeight: w,
      letterSpacing: ls,
      color: color,
    );
  }

  static TextStyle get displayLgMobile =>
      _v('Space Grotesk', 28, 34, 700, ls: -0.4, tab: true);
  static TextStyle get headlineLg =>
      _v('Space Grotesk', 24, 30, 700, ls: -0.3, tab: true);
  static TextStyle get screenTitle =>
      _v('Space Grotesk', 26, 32, 700, ls: -0.4);
  static TextStyle get headlineMd => _v('Space Grotesk', 20, 26, 600, ls: -0.2);
  static TextStyle get titleLg => _v('Space Grotesk', 17, 22, 600, ls: -0.1);
  static TextStyle get titleMd => _v('Geist', 15, 20, 600);
  static TextStyle get bodyLg => _v('Geist', 15, 22, 400);
  static TextStyle get bodyMd => _v('Geist', 14, 20, 400);
  static TextStyle get bodySm => _v('Geist', 12, 16, 400);
  static TextStyle get labelLg => _v('Geist', 14, 18, 600, ls: 0.1);
  static TextStyle get labelMd => _v('Geist', 12, 16, 600, ls: 0.2);
  static TextStyle get labelSm => _v('Geist', 12, 14, 500, ls: 0.2);
  static TextStyle get monoMd => _mono(13, 18, FontWeight.w700);
  static TextStyle get monoSm => _mono(12, 14, FontWeight.w400, ls: 0.2);
}