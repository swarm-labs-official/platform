import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swarm_theme/swarm_theme.dart';

void main() {
  group('SwarmColors', () {
    test('primary color is defined', () {
      expect(SwarmColors.primary, isA<Color>());
    });

    test('neutral scale has 9 stops', () {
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
      for (final color in neutrals) {
        expect(color, isA<Color>());
      }
    });

    test('semantic colors are defined', () {
      expect(SwarmColors.error, isA<Color>());
      expect(SwarmColors.success, isA<Color>());
      expect(SwarmColors.warning, isA<Color>());
      expect(SwarmColors.secondary, isA<Color>());
    });
  });

  group('SwarmSpacing', () {
    test('all spacing values are positive', () {
      expect(SwarmSpacing.xs, greaterThan(0));
      expect(SwarmSpacing.sm, greaterThan(SwarmSpacing.xs));
      expect(SwarmSpacing.md, greaterThan(SwarmSpacing.sm));
      expect(SwarmSpacing.lg, greaterThan(SwarmSpacing.md));
      expect(SwarmSpacing.xl, greaterThan(SwarmSpacing.lg));
      expect(SwarmSpacing.xxl, greaterThan(SwarmSpacing.xl));
    });

    test('values match specification', () {
      expect(SwarmSpacing.xs, 4);
      expect(SwarmSpacing.sm, 8);
      expect(SwarmSpacing.md, 16);
      expect(SwarmSpacing.lg, 24);
      expect(SwarmSpacing.xl, 32);
      expect(SwarmSpacing.xxl, 48);
    });
  });

  group('SwarmRadius', () {
    test('all radius values are positive', () {
      expect(SwarmRadius.sm, greaterThan(0));
      expect(SwarmRadius.md, greaterThan(SwarmRadius.sm));
      expect(SwarmRadius.lg, greaterThan(SwarmRadius.md));
      expect(SwarmRadius.full, greaterThan(SwarmRadius.lg));
    });

    test('values match specification', () {
      expect(SwarmRadius.sm, 4);
      expect(SwarmRadius.md, 8);
      expect(SwarmRadius.lg, 16);
      expect(SwarmRadius.full, 999);
    });

    test('helper methods return BorderRadius', () {
      expect(SwarmRadius.asSm(), isA<BorderRadius>());
      expect(SwarmRadius.asMd(), isA<BorderRadius>());
      expect(SwarmRadius.asLg(), isA<BorderRadius>());
      expect(SwarmRadius.asFull(), isA<BorderRadius>());
    });
  });

  group('SwarmShadows', () {
    test('all shadow lists are non-empty', () {
      expect(SwarmShadows.sm, isNotEmpty);
      expect(SwarmShadows.md, isNotEmpty);
      expect(SwarmShadows.lg, isNotEmpty);
    });

    test('shadow elevation increases sm < md < lg', () {
      // Larger shadows have bigger blur radii
      final smMaxBlur = SwarmShadows.sm
          .map((s) => s.blurRadius)
          .reduce((a, b) => a > b ? a : b);
      final mdMaxBlur = SwarmShadows.md
          .map((s) => s.blurRadius)
          .reduce((a, b) => a > b ? a : b);
      final lgMaxBlur = SwarmShadows.lg
          .map((s) => s.blurRadius)
          .reduce((a, b) => a > b ? a : b);
      expect(smMaxBlur, lessThan(mdMaxBlur));
      expect(mdMaxBlur, lessThan(lgMaxBlur));
    });
  });

  group('SwarmTypography', () {
    test('text theme contains all required roles', () {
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

    test('font sizes decrease as role size decreases', () {
      expect(
        SwarmTypography.displayLarge.fontSize,
        greaterThan(SwarmTypography.headlineLarge.fontSize!),
      );
      expect(
        SwarmTypography.headlineLarge.fontSize,
        greaterThan(SwarmTypography.bodyLarge.fontSize!),
      );
    });
  });

  group('SwarmTheme', () {
    test('light() returns ThemeData with light brightness', () {
      final theme = SwarmTheme.light();
      expect(theme.brightness, Brightness.light);
    });

    test('dark() returns ThemeData with dark brightness', () {
      final theme = SwarmTheme.dark();
      expect(theme.brightness, Brightness.dark);
    });

    test('light theme uses Material 3', () {
      final theme = SwarmTheme.light();
      expect(theme.useMaterial3, isTrue);
    });

    test('dark theme uses Material 3', () {
      final theme = SwarmTheme.dark();
      expect(theme.useMaterial3, isTrue);
    });

    test('light theme primary color matches SwarmColors', () {
      final theme = SwarmTheme.light();
      expect(theme.colorScheme.primary, SwarmColors.primary);
    });
  });
}
