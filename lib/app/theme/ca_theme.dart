import 'package:flutter/material.dart';

import 'ca_colors.dart';

TextTheme _textTheme(Brightness brightness, ColorScheme scheme) {
  final base = brightness == Brightness.light ? ThemeData.light().textTheme : ThemeData.dark().textTheme;
  final sans = base
      .copyWith(
        displaySmall: base.displaySmall?.copyWith(
          fontSize: 30,
          height: 1.25,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        headlineSmall: base.headlineSmall?.copyWith(
          fontSize: 22,
          height: 1.3,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        titleMedium: base.titleMedium?.copyWith(
          fontSize: 16,
          height: 1.4,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        bodyLarge: base.bodyLarge?.copyWith(
          fontSize: 16,
          height: 1.7,
          fontWeight: FontWeight.w400,
          color: scheme.onSurface,
        ),
        bodyMedium: base.bodyMedium?.copyWith(
          fontSize: 15,
          height: 1.45,
          fontWeight: FontWeight.w400,
          color: scheme.onSurface,
        ),
        labelLarge: base.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: scheme.onSurface,
        ),
        labelSmall: base.labelSmall?.copyWith(
          fontSize: 12,
          height: 1.3,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w500,
          color: scheme.onSurfaceVariant,
        ),
      )
      .apply(fontFamily: 'Noto Sans SC');
  return sans.copyWith(
    displaySmall: sans.displaySmall?.copyWith(fontFamily: 'Noto Serif SC', fontWeight: FontWeight.w600),
    headlineSmall: sans.headlineSmall?.copyWith(fontFamily: 'Noto Serif SC', fontWeight: FontWeight.w600),
  );
}

ThemeData _build({required Brightness brightness, required ColorScheme scheme, required CaColors extra}) {
  final text = _textTheme(brightness, scheme);
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    canvasColor: scheme.surface,
    textTheme: text,
    primaryTextTheme: text,
    extensions: [extra],
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: text.headlineSmall,
    ),
    cardTheme: CardThemeData(
      color: brightness == Brightness.light ? const Color(0xFFFFFBF5) : const Color(0xFF1C1814),
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: brightness == Brightness.dark ? 1 : 0.4)),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      side: BorderSide.none,
      labelStyle: text.labelSmall,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStatePropertyAll(text.labelSmall),
      height: 64,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

/// 日间咖啡手册主题。
ThemeData caLightTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF6F4E37),
    onPrimary: Color(0xFFF7F1E8),
    primaryContainer: Color(0xFFE8D7C3),
    onPrimaryContainer: Color(0xFF2C1810),
    secondary: Color(0xFFC45C26),
    onSecondary: Color(0xFFFFF8F2),
    secondaryContainer: Color(0xFFF3D5C4),
    onSecondaryContainer: Color(0xFF2C1810),
    tertiary: Color(0xFF8A9A6A),
    onTertiary: Color(0xFF1A1F12),
    error: Color(0xFFB42318),
    onError: Color(0xFFF7F1E8),
    surface: Color(0xFFF7F1E8),
    onSurface: Color(0xFF2C1810),
    onSurfaceVariant: Color(0xFF6B5748),
    outline: Color(0xFFD4C4B0),
    outlineVariant: Color(0xFFEDE4D8),
    surfaceContainerHighest: Color(0xFFEDE4D8),
    surfaceContainerHigh: Color(0xFFF3EBE1),
    inverseSurface: Color(0xFF2C1810),
    onInverseSurface: Color(0xFFF7F1E8),
    inversePrimary: Color(0xFFC9A227),
    shadow: Color(0xFF2C1810),
    scrim: Color(0xFF2C1810),
  );
  return _build(brightness: Brightness.light, scheme: scheme, extra: CaColors.light);
}

/// 夜间酒吧酒单主题。
ThemeData caDarkTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFC9A227),
    onPrimary: Color(0xFF1A1408),
    primaryContainer: Color(0xFF3A3018),
    onPrimaryContainer: Color(0xFFF3E6C9),
    secondary: Color(0xFF8B2942),
    onSecondary: Color(0xFFF8E8EC),
    secondaryContainer: Color(0xFF3A1822),
    onSecondaryContainer: Color(0xFFF8E8EC),
    tertiary: Color(0xFF8A9A6A),
    onTertiary: Color(0xFF12100E),
    error: Color(0xFFE85D4C),
    onError: Color(0xFF1A1408),
    surface: Color(0xFF12100E),
    onSurface: Color(0xFFF3E6C9),
    onSurfaceVariant: Color(0xFFB8A88A),
    outline: Color(0xFF3F372E),
    outlineVariant: Color(0xFF2A241E),
    surfaceContainerHighest: Color(0xFF2A241E),
    surfaceContainerHigh: Color(0xFF1C1814),
    inverseSurface: Color(0xFFF3E6C9),
    onInverseSurface: Color(0xFF12100E),
    inversePrimary: Color(0xFF6F4E37),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  );
  return _build(brightness: Brightness.dark, scheme: scheme, extra: CaColors.dark);
}
