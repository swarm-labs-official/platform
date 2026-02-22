import 'package:flutter/material.dart';

import 'package:swarm_theme/src/swarm_colors.dart';
import 'package:swarm_theme/src/swarm_radius.dart';
import 'package:swarm_theme/src/swarm_spacing.dart';
import 'package:swarm_theme/src/swarm_typography.dart';

/// Swarm Platform theme factory.
///
/// Call [SwarmTheme.light] or [SwarmTheme.dark] to get a fully configured
/// [ThemeData] for use in your [MaterialApp].
///
/// ```dart
/// MaterialApp(
///   theme: SwarmTheme.light(),
///   darkTheme: SwarmTheme.dark(),
/// )
/// ```
abstract final class SwarmTheme {
  /// Creates the light [ThemeData].
  static ThemeData light() {
    const primarySwatch = SwarmColors.primary;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: primarySwatch,
        primaryContainer: SwarmColors.primaryLight,
        onPrimaryContainer: SwarmColors.primaryDark,
        secondary: SwarmColors.secondary,
        onSecondary: Colors.white,
        secondaryContainer: SwarmColors.secondaryLight,
        onSecondaryContainer: SwarmColors.secondaryDark,
        error: SwarmColors.error,
        errorContainer: SwarmColors.errorLight,
        onSurface: SwarmColors.neutral900,
        onSurfaceVariant: SwarmColors.neutral600,
        outline: SwarmColors.neutral300,
        outlineVariant: SwarmColors.neutral200,
      ),
      scaffoldBackgroundColor: SwarmColors.backgroundLight,
      textTheme: SwarmTypography.textTheme,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: SwarmRadius.asMd(),
          side: const BorderSide(color: SwarmColors.neutral200),
        ),
        color: SwarmColors.surfaceLight,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SwarmColors.neutral50,
        border: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.neutral300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.neutral300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.error, width: 2),
        ),
        labelStyle: SwarmTypography.bodyMedium.copyWith(
          color: SwarmColors.neutral600,
        ),
        hintStyle: SwarmTypography.bodyMedium.copyWith(
          color: SwarmColors.neutral400,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SwarmSpacing.md,
          vertical: SwarmSpacing.sm,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: SwarmColors.primary,
        unselectedItemColor: SwarmColors.neutral500,
        backgroundColor: SwarmColors.surfaceLight,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
      dividerTheme: const DividerThemeData(
        color: SwarmColors.neutral200,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: SwarmColors.surfaceLight,
        foregroundColor: SwarmColors.neutral900,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: SwarmTypography.titleLarge.copyWith(
          color: SwarmColors.neutral900,
        ),
      ),
    );
  }

  /// Creates the dark [ThemeData].
  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: SwarmColors.primaryLight,
        onPrimary: SwarmColors.neutral900,
        primaryContainer: SwarmColors.primaryDark,
        onPrimaryContainer: SwarmColors.primaryLight,
        secondary: SwarmColors.secondaryLight,
        onSecondary: SwarmColors.neutral900,
        secondaryContainer: SwarmColors.secondaryDark,
        onSecondaryContainer: SwarmColors.secondaryLight,
        error: SwarmColors.error,
        onError: Colors.white,
        errorContainer: SwarmColors.errorLight,
        surface: SwarmColors.surfaceDark,
        onSurface: SwarmColors.neutral100,
        onSurfaceVariant: SwarmColors.neutral400,
        outline: SwarmColors.neutral700,
        outlineVariant: SwarmColors.neutral800,
      ),
      scaffoldBackgroundColor: SwarmColors.backgroundDark,
      textTheme: SwarmTypography.textTheme,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: SwarmRadius.asMd(),
          side: const BorderSide(color: SwarmColors.neutral800),
        ),
        color: SwarmColors.surfaceDark,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SwarmColors.neutral900,
        border: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.neutral700),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.neutral700),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide:
              const BorderSide(color: SwarmColors.primaryLight, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.error, width: 2),
        ),
        labelStyle: SwarmTypography.bodyMedium.copyWith(
          color: SwarmColors.neutral400,
        ),
        hintStyle: SwarmTypography.bodyMedium.copyWith(
          color: SwarmColors.neutral600,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SwarmSpacing.md,
          vertical: SwarmSpacing.sm,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: SwarmColors.primaryLight,
        unselectedItemColor: SwarmColors.neutral500,
        backgroundColor: SwarmColors.surfaceDark,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
      dividerTheme: const DividerThemeData(
        color: SwarmColors.neutral800,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: SwarmColors.surfaceDark,
        foregroundColor: SwarmColors.neutral100,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: SwarmTypography.titleLarge.copyWith(
          color: SwarmColors.neutral100,
        ),
      ),
    );
  }
}
