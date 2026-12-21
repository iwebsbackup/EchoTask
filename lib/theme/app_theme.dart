import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

ThemeData buildEchoTheme() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'DM Sans',
    scaffoldBackgroundColor: C.surface,
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: C.primary,
      onPrimary: C.onPrimary,
      primaryContainer: C.primaryContainer,
      onPrimaryContainer: C.onPrimary,
      secondary: C.secondary,
      onSecondary: C.onPrimary,
      secondaryContainer: C.secondaryContainer,
      onSecondaryContainer: C.onSecondaryContainer,
      tertiary: C.tertiary,
      onTertiary: C.onPrimary,
      tertiaryContainer: C.tertiaryContainer,
      onTertiaryContainer: C.onTertiaryContainer,
      error: C.error,
      onError: C.onError,
      errorContainer: C.errorContainer,
      onErrorContainer: C.onErrorContainer,
      surface: C.surface,
      onSurface: C.onSurface,
      onSurfaceVariant: C.onSurfaceVariant,
      outline: C.outline,
      outlineVariant: C.outlineVariant,
    ),
    splashFactory: InkRipple.splashFactory,
  );
}
