import 'package:flutter/material.dart';
import 'package:swarm_theme/swarm_theme.dart';

/// Displays all design tokens as interactive swatches and previews.
///
/// Sections:
/// - Color palette (primary, secondary, semantic, neutral scale)
/// - Typography scale (all 15 roles)
/// - Spacing grid
/// - Border radius tokens
/// - Shadow elevation demos
class ThemeScreen extends StatelessWidget {
  /// Creates the [ThemeScreen].
  const ThemeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Theme')),
      body: ListView(
        padding: const EdgeInsets.all(SwarmSpacing.md),
        children: const [
          _SectionHeader('Colors — Brand'),
          _BrandColors(),
          _SectionHeader('Colors — Semantic'),
          _SemanticColors(),
          _SectionHeader('Colors — Neutral Scale'),
          _NeutralScale(),
          _SectionHeader('Typography'),
          _TypographyScale(),
          _SectionHeader('Spacing'),
          _SpacingScale(),
          _SectionHeader('Border Radius'),
          _RadiusScale(),
          _SectionHeader('Shadows'),
          _ShadowScale(),
          SizedBox(height: SwarmSpacing.xxl),
        ],
      ),
    );
  }
}

// ── Section header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: SwarmSpacing.lg,
        bottom: SwarmSpacing.sm,
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
      ),
    );
  }
}

// ── Color sections ────────────────────────────────────────────────────────────

class _BrandColors extends StatelessWidget {
  const _BrandColors();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: SwarmSpacing.sm,
      runSpacing: SwarmSpacing.sm,
      children: const [
        _ColorSwatch(color: SwarmColors.primary, label: 'Primary'),
        _ColorSwatch(color: SwarmColors.primaryLight, label: 'Primary Light'),
        _ColorSwatch(color: SwarmColors.primaryDark, label: 'Primary Dark'),
        _ColorSwatch(color: SwarmColors.secondary, label: 'Secondary'),
        _ColorSwatch(
          color: SwarmColors.secondaryLight,
          label: 'Secondary Light',
        ),
        _ColorSwatch(
          color: SwarmColors.secondaryDark,
          label: 'Secondary Dark',
        ),
      ],
    );
  }
}

class _SemanticColors extends StatelessWidget {
  const _SemanticColors();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: SwarmSpacing.sm,
      runSpacing: SwarmSpacing.sm,
      children: const [
        _ColorSwatch(color: SwarmColors.error, label: 'Error'),
        _ColorSwatch(color: SwarmColors.errorLight, label: 'Error Light'),
        _ColorSwatch(color: SwarmColors.success, label: 'Success'),
        _ColorSwatch(color: SwarmColors.successLight, label: 'Success Light'),
        _ColorSwatch(color: SwarmColors.warning, label: 'Warning'),
        _ColorSwatch(color: SwarmColors.warningLight, label: 'Warning Light'),
      ],
    );
  }
}

class _NeutralScale extends StatelessWidget {
  const _NeutralScale();

  static const List<(Color, String)> _neutrals = [
    (SwarmColors.neutral50, '50'),
    (SwarmColors.neutral100, '100'),
    (SwarmColors.neutral200, '200'),
    (SwarmColors.neutral300, '300'),
    (SwarmColors.neutral400, '400'),
    (SwarmColors.neutral500, '500'),
    (SwarmColors.neutral600, '600'),
    (SwarmColors.neutral700, '700'),
    (SwarmColors.neutral800, '800'),
    (SwarmColors.neutral900, '900'),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _neutrals.map((entry) {
        final (color, label) = entry;
        return Expanded(
          child: Column(
            children: [
              Container(
                height: 48,
                color: color,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ── Typography scale ──────────────────────────────────────────────────────────

class _TypographyScale extends StatelessWidget {
  const _TypographyScale();

  static final List<(String, TextStyle)> _styles = [
    ('Display Large', SwarmTypography.displayLarge),
    ('Display Medium', SwarmTypography.displayMedium),
    ('Display Small', SwarmTypography.displaySmall),
    ('Headline Large', SwarmTypography.headlineLarge),
    ('Headline Medium', SwarmTypography.headlineMedium),
    ('Headline Small', SwarmTypography.headlineSmall),
    ('Title Large', SwarmTypography.titleLarge),
    ('Title Medium', SwarmTypography.titleMedium),
    ('Title Small', SwarmTypography.titleSmall),
    ('Body Large', SwarmTypography.bodyLarge),
    ('Body Medium', SwarmTypography.bodyMedium),
    ('Body Small', SwarmTypography.bodySmall),
    ('Label Large', SwarmTypography.labelLarge),
    ('Label Medium', SwarmTypography.labelMedium),
    ('Label Small', SwarmTypography.labelSmall),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _styles.map((entry) {
        final (label, style) = entry;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              SizedBox(
                width: 128,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
              Expanded(
                child: Text('Swarm Platform', style: style),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ── Spacing scale ─────────────────────────────────────────────────────────────

class _SpacingScale extends StatelessWidget {
  const _SpacingScale();

  static const List<(String, double)> _spacings = [
    ('xs — 4', SwarmSpacing.xs),
    ('sm — 8', SwarmSpacing.sm),
    ('md — 16', SwarmSpacing.md),
    ('lg — 24', SwarmSpacing.lg),
    ('xl — 32', SwarmSpacing.xl),
    ('xxl — 48', SwarmSpacing.xxl),
  ];

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primaryContainer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _spacings.map((entry) {
        final (label, size) = entry;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 80,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
              Container(
                width: size,
                height: size,
                color: color,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ── Radius scale ──────────────────────────────────────────────────────────────

class _RadiusScale extends StatelessWidget {
  const _RadiusScale();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primaryContainer;
    final entries = [
      ('sm — 4', SwarmRadius.sm),
      ('md — 8', SwarmRadius.md),
      ('lg — 16', SwarmRadius.lg),
      ('full — 999', SwarmRadius.full),
    ];
    return Wrap(
      spacing: SwarmSpacing.md,
      runSpacing: SwarmSpacing.md,
      children: entries.map((entry) {
        final (label, radius) = entry;
        return Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(radius),
              ),
            ),
            const SizedBox(height: SwarmSpacing.xs),
            Text(label, style: Theme.of(context).textTheme.labelSmall),
          ],
        );
      }).toList(),
    );
  }
}

// ── Shadow scale ──────────────────────────────────────────────────────────────

class _ShadowScale extends StatelessWidget {
  const _ShadowScale();

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    final entries = [
      ('sm', SwarmShadows.sm),
      ('md', SwarmShadows.md),
      ('lg', SwarmShadows.lg),
    ];
    return Wrap(
      spacing: SwarmSpacing.lg,
      runSpacing: SwarmSpacing.lg,
      children: entries.map((entry) {
        final (label, shadows) = entry;
        return Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: surface,
                borderRadius: SwarmRadius.asMd(),
                boxShadow: shadows,
              ),
            ),
            const SizedBox(height: SwarmSpacing.sm),
            Text(label, style: Theme.of(context).textTheme.labelSmall),
          ],
        );
      }).toList(),
    );
  }
}

// ── Color swatch ──────────────────────────────────────────────────────────────

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    // Calculate luminance for foreground color choice.
    final luminance = color.computeLuminance();
    final fg = luminance > 0.4 ? Colors.black87 : Colors.white;
    final hex =
        '#${color.value.toRadixString(16).substring(2).toUpperCase()}';

    return Container(
      width: 100,
      height: 80,
      decoration: BoxDecoration(
        color: color,
        borderRadius: SwarmRadius.asMd(),
      ),
      padding: const EdgeInsets.all(SwarmSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
          ),
          Text(
            hex,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg.withAlpha(180),
                ),
          ),
        ],
      ),
    );
  }
}
