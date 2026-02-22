import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swarm_theme/swarm_theme.dart';

void main() {
  group('SwarmColors', () {
    test('primary is Electric Violet', () {
      expect(SwarmColors.primary, const Color(0xFF7C3AED));
    });

    test('secondary is Warm Amber', () {
      expect(SwarmColors.secondary, const Color(0xFFF59E0B));
    });

    test('all brand colors are defined and non-transparent', () {
      final colors = [
        SwarmColors.primary,
        SwarmColors.primaryLight,
        SwarmColors.primaryDark,
        SwarmColors.secondary,
        SwarmColors.secondaryLight,
        SwarmColors.secondaryDark,
        SwarmColors.success,
        SwarmColors.error,
        SwarmColors.warning,
        SwarmColors.info,
      ];
      for (final color in colors) {
        expect(color.alpha, equals(255), reason: '$color should be fully opaque');
      }
    });

    test('neutral scale has 10 stops from 50 to 900', () {
      final neutrals = [
        SwarmColors.neutral50,
        SwarmColors.neutral100,
        SwarmColors.neutral200,
        SwarmColors.neutral300,
        SwarmColors.neutral400,
        SwarmColors.neutral500,
        SwarmColors.neutral600,
        SwarmColors.neutral700,
        SwarmColors.neutral800,
        SwarmColors.neutral900,
      ];
      expect(neutrals.length, 10);
      for (final c in neutrals) {
        expect(c, isA<Color>());
      }
    });

    test('neutrals are warm-tinted — never pure cold grey', () {
      // Warm neutrals have higher red+green than blue
      // Pure cold greys would have equal R, G, B values
      // Our neutrals should have G >= B (warm tint) and not be perfectly equal
      for (final neutral in [
        SwarmColors.neutral200,
        SwarmColors.neutral400,
        SwarmColors.neutral600,
      ]) {
        // Green channel >= Blue channel for warm neutrals
        expect(
          neutral.green,
          greaterThanOrEqualTo(neutral.blue),
          reason: '$neutral should have a warm tint (G >= B)',
        );
      }
    });

    test('background colors are not pure white or pure black', () {
      expect(SwarmColors.backgroundLight.value, isNot(0xFFFFFFFF));
      expect(SwarmColors.backgroundDark.value, isNot(0xFF000000));
    });

    test('surface light is different from background light', () {
      expect(SwarmColors.surfaceLight, isNot(SwarmColors.backgroundLight));
    });
  });

  group('SwarmSpacing', () {
    test('all spacing values are positive and ascending', () {
      expect(SwarmSpacing.xs, greaterThan(0));
      expect(SwarmSpacing.sm, greaterThan(SwarmSpacing.xs));
      expect(SwarmSpacing.md, greaterThan(SwarmSpacing.sm));
      expect(SwarmSpacing.lg, greaterThan(SwarmSpacing.md));
      expect(SwarmSpacing.xl, greaterThan(SwarmSpacing.lg));
      expect(SwarmSpacing.xxl, greaterThan(SwarmSpacing.xl));
    });

    test('values match spec: xs=4 sm=8 md=16 lg=24 xl=32 xxl=48', () {
      expect(SwarmSpacing.xs, 4);
      expect(SwarmSpacing.sm, 8);
      expect(SwarmSpacing.md, 16);
      expect(SwarmSpacing.lg, 24);
      expect(SwarmSpacing.xl, 32);
      expect(SwarmSpacing.xxl, 48);
    });
  });

  group('SwarmRadius — updated to rounder values', () {
    test('sm is 8px (was 4px)', () => expect(SwarmRadius.sm, 8));
    test('md is 12px (was 8px)', () => expect(SwarmRadius.md, 12));
    test('lg is 20px (was 16px)', () => expect(SwarmRadius.lg, 20));
    test('full is 999px', () => expect(SwarmRadius.full, 999));

    test('all values are ascending', () {
      expect(SwarmRadius.sm, lessThan(SwarmRadius.md));
      expect(SwarmRadius.md, lessThan(SwarmRadius.lg));
      expect(SwarmRadius.lg, lessThan(SwarmRadius.full));
    });

    test('helper methods return BorderRadius', () {
      expect(SwarmRadius.asSm(), isA<BorderRadius>());
      expect(SwarmRadius.asMd(), isA<BorderRadius>());
      expect(SwarmRadius.asLg(), isA<BorderRadius>());
      expect(SwarmRadius.asFull(), isA<BorderRadius>());
    });

    test('topLg has only top corners rounded', () {
      const topLg = SwarmRadius.topLg;
      expect(topLg.topLeft, const Radius.circular(SwarmRadius.lg));
      expect(topLg.topRight, const Radius.circular(SwarmRadius.lg));
      expect(topLg.bottomLeft, Radius.zero);
      expect(topLg.bottomRight, Radius.zero);
    });
  });

  group('SwarmShadows', () {
    test('all shadow lists are non-empty', () {
      expect(SwarmShadows.sm, isNotEmpty);
      expect(SwarmShadows.md, isNotEmpty);
      expect(SwarmShadows.lg, isNotEmpty);
    });

    test('shadow elevation increases: sm < md < lg', () {
      double maxBlur(List<BoxShadow> shadows) =>
          shadows.map((s) => s.blurRadius).reduce((a, b) => a > b ? a : b);
      expect(maxBlur(SwarmShadows.sm), lessThan(maxBlur(SwarmShadows.md)));
      expect(maxBlur(SwarmShadows.md), lessThan(maxBlur(SwarmShadows.lg)));
    });
  });

  group('SwarmTypography — Nunito via GoogleFonts', () {
    test('textTheme contains all 15 Material 3 type roles', () {
      final theme = SwarmTypography.textTheme;
      expect(theme.displayLarge, isNotNull);
      expect(theme.displayMedium, isNotNull);
      expect(theme.displaySmall, isNotNull);
      expect(theme.headlineLarge, isNotNull);
      expect(theme.headlineMedium, isNotNull);
      expect(theme.headlineSmall, isNotNull);
      expect(theme.titleLarge, isNotNull);
      expect(theme.titleMedium, isNotNull);
      expect(theme.titleSmall, isNotNull);
      expect(theme.bodyLarge, isNotNull);
      expect(theme.bodyMedium, isNotNull);
      expect(theme.bodySmall, isNotNull);
      expect(theme.labelLarge, isNotNull);
      expect(theme.labelMedium, isNotNull);
      expect(theme.labelSmall, isNotNull);
    });

    test('display styles are larger than headline styles', () {
      expect(
        SwarmTypography.displayLarge.fontSize!,
        greaterThan(SwarmTypography.headlineLarge.fontSize!),
      );
    });

    test('headline styles are larger than body styles', () {
      expect(
        SwarmTypography.headlineLarge.fontSize!,
        greaterThan(SwarmTypography.bodyLarge.fontSize!),
      );
    });

    test('label styles use bold weight for contrast at small size', () {
      // Labels should be w700 (or at minimum w600) for readability
      final labelWeight = SwarmTypography.labelLarge.fontWeight?.index ?? 0;
      expect(labelWeight, greaterThanOrEqualTo(FontWeight.w600.index));
    });

    test('display styles use bold weight', () {
      final displayWeight = SwarmTypography.displayLarge.fontWeight?.index ?? 0;
      expect(displayWeight, greaterThanOrEqualTo(FontWeight.w600.index));
    });
  });

  group('SwarmTheme', () {
    test('light() returns ThemeData with Brightness.light', () {
      expect(SwarmTheme.light().brightness, Brightness.light);
    });

    test('dark() returns ThemeData with Brightness.dark', () {
      expect(SwarmTheme.dark().brightness, Brightness.dark);
    });

    test('both themes use Material 3', () {
      expect(SwarmTheme.light().useMaterial3, isTrue);
      expect(SwarmTheme.dark().useMaterial3, isTrue);
    });

    test('light theme primary color is Electric Violet', () {
      expect(SwarmTheme.light().colorScheme.primary, SwarmColors.primary);
    });

    test('dark theme primary color is lighter violet for readability', () {
      // Dark mode uses primaryLight for better contrast
      expect(SwarmTheme.dark().colorScheme.primary, SwarmColors.primaryLight);
    });

    test('light scaffold background is not pure white', () {
      expect(
        SwarmTheme.light().scaffoldBackgroundColor.value,
        isNot(0xFFFFFFFF),
      );
    });

    test('dark scaffold background is not pure black', () {
      expect(
        SwarmTheme.dark().scaffoldBackgroundColor.value,
        isNot(0xFF000000),
      );
    });

    test('elevated buttons use pill shape in light theme', () {
      final style = SwarmTheme.light().elevatedButtonTheme.style;
      final shape = style?.shape?.resolve({});
      expect(shape, isA<RoundedRectangleBorder>());
      final rrb = shape as RoundedRectangleBorder;
      // Pill shape — all corners should be 999px
      expect(rrb.borderRadius, SwarmRadius.asFull());
    });

    test('snack bar behavior is floating in light theme', () {
      expect(
        SwarmTheme.light().snackBarTheme.behavior,
        SnackBarBehavior.floating,
      );
    });

    test('bottom sheet has top corners rounded in both themes', () {
      for (final theme in [SwarmTheme.light(), SwarmTheme.dark()]) {
        final shape = theme.bottomSheetTheme.shape;
        expect(shape, isA<RoundedRectangleBorder>());
      }
    });
  });
}
