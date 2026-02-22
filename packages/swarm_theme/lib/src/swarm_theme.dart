import 'package:flutter/material.dart';

import 'swarm_colors.dart';
import 'swarm_radius.dart';
import 'swarm_shadows.dart';
import 'swarm_spacing.dart';
import 'swarm_typography.dart';

/// Swarm Platform theme factory.
///
/// Produces production-grade [ThemeData] for both light and dark modes,
/// applying the Swarm visual identity:
/// - Electric Violet primary + Warm Amber secondary
/// - Nunito typography (via `swarm_typography.dart`)
/// - Warm neutrals — no cold greys
/// - Generous radius everywhere (cards 12px, sheets 20px, buttons pill)
/// - Soft shadow elevation on cards and inputs
///
/// ```dart
/// MaterialApp(
///   theme: SwarmTheme.light(),
///   darkTheme: SwarmTheme.dark(),
///   themeMode: ThemeMode.system,
/// )
/// ```
abstract final class SwarmTheme {
  /// Creates the Swarm light [ThemeData].
  static ThemeData light() {
    final colorScheme = _lightColorScheme;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: SwarmColors.backgroundLight,
      textTheme: SwarmTypography.textTheme,
      primaryTextTheme: SwarmTypography.textTheme,

      // ── App bar ────────────────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: SwarmColors.surfaceLight,
        foregroundColor: SwarmColors.neutral900,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: SwarmColors.neutral200,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: SwarmTypography.titleLarge.copyWith(
          color: SwarmColors.neutral900,
        ),
      ),

      // ── Card ──────────────────────────────────────────────────────────────
      cardTheme: CardThemeData(
        elevation: 0,
        color: SwarmColors.surfaceLight,
        shadowColor: SwarmColors.neutral900.withAlpha(20),
        shape: RoundedRectangleBorder(
          borderRadius: SwarmRadius.asMd(),
          side: const BorderSide(color: SwarmColors.neutral200),
        ),
        // Subtle shadow to lift cards off the background
        margin: EdgeInsets.zero,
      ),

      // ── Input decoration ───────────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SwarmColors.neutral50,
        border: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.neutral200, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.neutral200, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.error, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.neutral300),
        ),
        labelStyle: SwarmTypography.labelMedium.copyWith(
          color: SwarmColors.neutral600,
        ),
        hintStyle: SwarmTypography.bodyMedium.copyWith(
          color: SwarmColors.neutral400,
        ),
        errorStyle: SwarmTypography.bodySmall.copyWith(
          color: SwarmColors.error,
        ),
        helperStyle: SwarmTypography.bodySmall.copyWith(
          color: SwarmColors.neutral500,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SwarmSpacing.md,
          vertical: SwarmSpacing.sm + 2,
        ),
      ),

      // ── Elevated button ────────────────────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: SwarmColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: SwarmRadius.asFull(),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: SwarmSpacing.lg,
            vertical: SwarmSpacing.sm + 2,
          ),
          textStyle: SwarmTypography.labelLarge,
        ),
      ),

      // ── Outlined button ────────────────────────────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: SwarmColors.primary,
          side: const BorderSide(color: SwarmColors.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: SwarmRadius.asFull(),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: SwarmSpacing.lg,
            vertical: SwarmSpacing.sm + 2,
          ),
          textStyle: SwarmTypography.labelLarge,
        ),
      ),

      // ── Text button ────────────────────────────────────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: SwarmColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: SwarmRadius.asFull(),
          ),
          textStyle: SwarmTypography.labelLarge,
        ),
      ),

      // ── Bottom navigation ──────────────────────────────────────────────────
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: SwarmColors.primary,
        unselectedItemColor: SwarmColors.neutral400,
        backgroundColor: SwarmColors.surfaceLight,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),

      // ── Chip ──────────────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: SwarmRadius.asFull(),
        ),
        labelStyle: SwarmTypography.labelMedium,
        backgroundColor: SwarmColors.neutral100,
        selectedColor: SwarmColors.primaryContainer,
        side: const BorderSide(color: SwarmColors.neutral200),
        padding: const EdgeInsets.symmetric(
          horizontal: SwarmSpacing.sm,
          vertical: SwarmSpacing.xs,
        ),
      ),

      // ── Dialog ────────────────────────────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: SwarmColors.surfaceLight,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: SwarmRadius.asLg()),
        titleTextStyle: SwarmTypography.headlineSmall.copyWith(
          color: SwarmColors.neutral900,
        ),
        contentTextStyle: SwarmTypography.bodyMedium.copyWith(
          color: SwarmColors.neutral700,
        ),
      ),

      // ── Bottom sheet ───────────────────────────────────────────────────────
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: SwarmColors.surfaceLight,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: SwarmRadius.topLg),
        showDragHandle: true,
        dragHandleColor: SwarmColors.neutral300,
        elevation: 0,
      ),

      // ── Divider ────────────────────────────────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: SwarmColors.neutral200,
        thickness: 1,
        space: 1,
      ),

      // ── Snack bar ──────────────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: SwarmColors.neutral800,
        contentTextStyle: SwarmTypography.bodyMedium.copyWith(
          color: SwarmColors.neutral100,
        ),
        shape: RoundedRectangleBorder(borderRadius: SwarmRadius.asMd()),
        behavior: SnackBarBehavior.floating,
        elevation: 4,
      ),

      // ── List tile ──────────────────────────────────────────────────────────
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SwarmSpacing.md,
          vertical: SwarmSpacing.xs,
        ),
        titleTextStyle: SwarmTypography.bodyLarge.copyWith(
          color: SwarmColors.neutral900,
        ),
        subtitleTextStyle: SwarmTypography.bodySmall.copyWith(
          color: SwarmColors.neutral500,
        ),
        iconColor: SwarmColors.neutral600,
        shape: RoundedRectangleBorder(borderRadius: SwarmRadius.asMd()),
      ),
    );
  }

  /// Creates the Swarm dark [ThemeData].
  static ThemeData dark() {
    final colorScheme = _darkColorScheme;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: SwarmColors.backgroundDark,
      textTheme: SwarmTypography.textTheme,
      primaryTextTheme: SwarmTypography.textTheme,

      appBarTheme: AppBarTheme(
        backgroundColor: SwarmColors.surfaceDark,
        foregroundColor: SwarmColors.neutral100,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: Colors.black26,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: SwarmTypography.titleLarge.copyWith(
          color: SwarmColors.neutral100,
        ),
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        color: SwarmColors.surfaceDark,
        shape: RoundedRectangleBorder(
          borderRadius: SwarmRadius.asMd(),
          side: const BorderSide(color: SwarmColors.neutral800),
        ),
        margin: EdgeInsets.zero,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SwarmColors.neutral900,
        border: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.neutral800, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.neutral800, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.primaryLight, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.error, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: SwarmRadius.asMd(),
          borderSide: const BorderSide(color: SwarmColors.neutral800),
        ),
        labelStyle: SwarmTypography.labelMedium.copyWith(
          color: SwarmColors.neutral400,
        ),
        hintStyle: SwarmTypography.bodyMedium.copyWith(
          color: SwarmColors.neutral600,
        ),
        errorStyle: SwarmTypography.bodySmall.copyWith(
          color: SwarmColors.error,
        ),
        helperStyle: SwarmTypography.bodySmall.copyWith(
          color: SwarmColors.neutral500,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SwarmSpacing.md,
          vertical: SwarmSpacing.sm + 2,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: SwarmColors.primaryLight,
          foregroundColor: SwarmColors.neutral900,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: SwarmRadius.asFull(),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: SwarmSpacing.lg,
            vertical: SwarmSpacing.sm + 2,
          ),
          textStyle: SwarmTypography.labelLarge,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: SwarmColors.primaryLight,
          side: const BorderSide(color: SwarmColors.primaryLight, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: SwarmRadius.asFull(),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: SwarmSpacing.lg,
            vertical: SwarmSpacing.sm + 2,
          ),
          textStyle: SwarmTypography.labelLarge,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: SwarmColors.primaryLight,
          shape: RoundedRectangleBorder(borderRadius: SwarmRadius.asFull()),
          textStyle: SwarmTypography.labelLarge,
        ),
      ),

      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: SwarmColors.primaryLight,
        unselectedItemColor: SwarmColors.neutral500,
        backgroundColor: SwarmColors.surfaceDark,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),

      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: SwarmRadius.asFull()),
        labelStyle: SwarmTypography.labelMedium,
        backgroundColor: SwarmColors.neutral800,
        selectedColor: SwarmColors.primary.withAlpha(80),
        side: const BorderSide(color: SwarmColors.neutral700),
        padding: const EdgeInsets.symmetric(
          horizontal: SwarmSpacing.sm,
          vertical: SwarmSpacing.xs,
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: SwarmColors.surfaceDark,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: SwarmRadius.asLg()),
        titleTextStyle: SwarmTypography.headlineSmall.copyWith(
          color: SwarmColors.neutral100,
        ),
        contentTextStyle: SwarmTypography.bodyMedium.copyWith(
          color: SwarmColors.neutral300,
        ),
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: SwarmColors.surfaceDark,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: SwarmRadius.topLg),
        showDragHandle: true,
        dragHandleColor: SwarmColors.neutral700,
        elevation: 0,
      ),

      dividerTheme: const DividerThemeData(
        color: SwarmColors.neutral800,
        thickness: 1,
        space: 1,
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: SwarmColors.neutral100,
        contentTextStyle: SwarmTypography.bodyMedium.copyWith(
          color: SwarmColors.neutral900,
        ),
        shape: RoundedRectangleBorder(borderRadius: SwarmRadius.asMd()),
        behavior: SnackBarBehavior.floating,
        elevation: 4,
      ),

      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SwarmSpacing.md,
          vertical: SwarmSpacing.xs,
        ),
        titleTextStyle: SwarmTypography.bodyLarge.copyWith(
          color: SwarmColors.neutral100,
        ),
        subtitleTextStyle: SwarmTypography.bodySmall.copyWith(
          color: SwarmColors.neutral500,
        ),
        iconColor: SwarmColors.neutral400,
        shape: RoundedRectangleBorder(borderRadius: SwarmRadius.asMd()),
      ),
    );
  }

  // ── Color schemes ─────────────────────────────────────────────────────────

  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: SwarmColors.primary,
    onPrimary: Colors.white,
    primaryContainer: SwarmColors.primaryContainer,
    onPrimaryContainer: SwarmColors.primaryDark,
    secondary: SwarmColors.secondary,
    onSecondary: SwarmColors.neutral900,
    secondaryContainer: SwarmColors.secondaryContainer,
    onSecondaryContainer: SwarmColors.secondaryDark,
    tertiary: SwarmColors.success,
    onTertiary: Colors.white,
    error: SwarmColors.error,
    onError: Colors.white,
    errorContainer: SwarmColors.errorContainer,
    onErrorContainer: Color(0xFF7F1D1D),
    surface: SwarmColors.surfaceLight,
    onSurface: SwarmColors.neutral900,
    onSurfaceVariant: SwarmColors.neutral600,
    outline: SwarmColors.neutral200,
    outlineVariant: SwarmColors.neutral100,
    shadow: Colors.black,
    inverseSurface: SwarmColors.neutral900,
    onInverseSurface: SwarmColors.neutral100,
    inversePrimary: SwarmColors.primaryLight,
    surfaceTint: SwarmColors.primaryContainer,
  );

  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: SwarmColors.primaryLight,
    onPrimary: SwarmColors.neutral900,
    primaryContainer: SwarmColors.primaryDark,
    onPrimaryContainer: SwarmColors.primaryLight,
    secondary: SwarmColors.secondaryLight,
    onSecondary: SwarmColors.neutral900,
    secondaryContainer: SwarmColors.secondaryDark,
    onSecondaryContainer: SwarmColors.secondaryLight,
    tertiary: SwarmColors.success,
    onTertiary: SwarmColors.neutral900,
    error: SwarmColors.error,
    onError: Colors.white,
    errorContainer: Color(0xFF7F1D1D),
    onErrorContainer: SwarmColors.errorContainer,
    surface: SwarmColors.surfaceDark,
    onSurface: SwarmColors.neutral100,
    onSurfaceVariant: SwarmColors.neutral400,
    outline: SwarmColors.neutral700,
    outlineVariant: SwarmColors.neutral800,
    shadow: Colors.black,
    inverseSurface: SwarmColors.neutral100,
    onInverseSurface: SwarmColors.neutral900,
    inversePrimary: SwarmColors.primary,
    surfaceTint: SwarmColors.primaryDark,
  );
}
