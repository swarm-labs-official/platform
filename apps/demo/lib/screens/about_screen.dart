import 'package:flutter/material.dart';
import 'package:swarm_theme/swarm_theme.dart';
import 'package:swarm_ui/swarm_ui.dart';

/// About screen — platform info, version, and team.
class AboutScreen extends StatelessWidget {
  /// Creates the [AboutScreen].
  const AboutScreen({super.key});

  static const String _version = '0.1.0';
  static const String _flutterVersion = '>=3.10.0';
  static const String _dartVersion = '>=3.0.0';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.all(SwarmSpacing.md),
        children: [
          // ── Hero ──────────────────────────────────────────────────────────
          Center(
            child: Column(
              children: [
                const SizedBox(height: SwarmSpacing.xl),
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        SwarmColors.primary,
                        SwarmColors.secondary,
                      ],
                    ),
                    borderRadius: SwarmRadius.asLg(),
                    boxShadow: SwarmShadows.md,
                  ),
                  child: const Icon(
                    Icons.layers_outlined,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(height: SwarmSpacing.md),
                Text(
                  'Swarm Platform',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: SwarmSpacing.xs),
                Text(
                  'Components Explorer v$_version',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: SwarmSpacing.xl),
              ],
            ),
          ),

          // ── Info cards ────────────────────────────────────────────────────
          const _InfoSection(
            title: 'Platform',
            items: [
              _InfoItem(
                icon: Icons.flutter_dash,
                label: 'Framework',
                value: 'Flutter $_flutterVersion',
              ),
              _InfoItem(
                icon: Icons.code,
                label: 'Language',
                value: 'Dart $_dartVersion (null-safe)',
              ),
              _InfoItem(
                icon: Icons.account_tree_outlined,
                label: 'Monorepo',
                value: 'Melos',
              ),
              _InfoItem(
                icon: Icons.analytics_outlined,
                label: 'Lints',
                value: 'very_good_analysis',
              ),
            ],
          ),
          const SizedBox(height: SwarmSpacing.md),
          const _InfoSection(
            title: 'Packages',
            items: [
              _InfoItem(
                icon: Icons.palette_outlined,
                label: 'swarm_theme',
                value: 'Colors, typography, spacing, shadows, ThemeData',
              ),
              _InfoItem(
                icon: Icons.memory,
                label: 'swarm_core',
                value: 'Result<T,E>, AppLogger, LocalStorage, AppException',
              ),
              _InfoItem(
                icon: Icons.widgets_outlined,
                label: 'swarm_ui',
                value:
                    'Button, TextField, Card, Avatar, Badge, EmptyState, LoadingIndicator',
              ),
            ],
          ),
          const SizedBox(height: SwarmSpacing.md),
          const _InfoSection(
            title: 'Team',
            items: [
              _InfoItem(
                icon: Icons.architecture,
                label: 'Vera',
                value: 'Architect — monorepo, structure, standards',
              ),
              _InfoItem(
                icon: Icons.cloud_outlined,
                label: 'Cole',
                value: 'DevOps — CI/CD pipelines, branch protection',
              ),
              _InfoItem(
                icon: Icons.engineering,
                label: 'Finn',
                value:
                    'Software Engineer — swarm_theme, swarm_ui (buttons, inputs, cards)',
              ),
              _InfoItem(
                icon: Icons.engineering,
                label: 'Raye',
                value:
                    'Software Engineer — swarm_core, swarm_ui (avatar, badge, empty state)',
              ),
              _InfoItem(
                icon: Icons.bug_report_outlined,
                label: 'Zara',
                value: 'Tester — E2E flows, coverage',
              ),
              _InfoItem(
                icon: Icons.people_outline,
                label: 'Sam',
                value: 'Product Owner — requirements, issues',
              ),
            ],
          ),
          const SizedBox(height: SwarmSpacing.lg),

          // ── CTA ───────────────────────────────────────────────────────────
          SwarmCard(
            padding: SwarmCardPadding.lg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Building with Swarm?',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: SwarmSpacing.xs),
                Text(
                  'Import the packages into your app and start building. '
                  'All components are documented with dartdoc — see the pub '
                  'page or hover in your IDE.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: SwarmSpacing.md),
                SwarmButton(
                  label: 'View source on GitHub',
                  variant: SwarmButtonVariant.secondary,
                  leadingIcon: const Icon(Icons.open_in_new, size: 16),
                  onPressed: () {
                    // In a real app: url_launcher to open GitHub
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: SwarmSpacing.xxl),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.title, required this.items});

  final String title;
  final List<_InfoItem> items;

  @override
  Widget build(BuildContext context) {
    return SwarmCard(
      padding: SwarmCardPadding.none,
      header: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      child: Column(
        children: items
            .map(
              (item) => _InfoItemRow(item: item),
            )
            .toList(),
      ),
    );
  }
}

class _InfoItemRow extends StatelessWidget {
  const _InfoItemRow({required this.item});
  final _InfoItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SwarmSpacing.md,
        vertical: SwarmSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            item.icon,
            size: 18,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: SwarmSpacing.sm),
          SizedBox(
            width: 96,
            child: Text(
              item.label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              item.value,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoItem {
  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;
}
