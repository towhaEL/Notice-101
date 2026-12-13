import 'package:flutter/material.dart';

/// Brand palette from the brief.
abstract final class AppPalette {
  static const primary = Color(0xFF0891B2);
  static const tint = Color(0xFFE6F6FA);
  static const ink = Color(0xFF0F2530);
  static const danger = Color(0xFFE5484D);
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const radius = 12.0;
}

abstract final class AppTheme {
  static ThemeData light() => _build(
    ColorScheme.fromSeed(seedColor: AppPalette.primary).copyWith(
      primary: AppPalette.primary,
      onPrimary: Colors.white,
      primaryContainer: AppPalette.tint,
      onPrimaryContainer: AppPalette.ink,
      surface: Colors.white,
      onSurface: AppPalette.ink,
      onSurfaceVariant: const Color(0xFF5B6E78),
      outlineVariant: const Color(0xFFDCE5E9),
      surfaceContainerHighest: const Color(0xFFE4ECEF),
      error: AppPalette.danger,
      errorContainer: const Color(0xFFFDE8E8),
      inverseSurface: AppPalette.ink,
    ),
  );

  static ThemeData dark() => _build(
    ColorScheme.fromSeed(
      seedColor: AppPalette.primary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFF38BDD8),
      onPrimary: AppPalette.ink,
      primaryContainer: const Color(0xFF133C4C),
      onPrimaryContainer: AppPalette.tint,
      surface: AppPalette.ink,
      onSurface: AppPalette.tint,
      onSurfaceVariant: const Color(0xFF9DB3BC),
      outlineVariant: const Color(0xFF24414E),
      surfaceContainerHighest: const Color(0xFF1C3744),
      error: const Color(0xFFFF6B6F),
      errorContainer: const Color(0xFF4A1C1F),
    ),
  );

  static ThemeData _build(ColorScheme scheme) => ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      centerTitle: false,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: scheme.onSurface,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    chipTheme: ChipThemeData(
      showCheckmark: false,
      shape: const StadiumBorder(),
      selectedColor: scheme.primary,
      secondaryLabelStyle: TextStyle(color: scheme.onPrimary),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
