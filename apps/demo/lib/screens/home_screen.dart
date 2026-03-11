import 'package:demo/screens/about_screen.dart';
import 'package:demo/screens/components_screen.dart';
import 'package:demo/screens/theme_screen.dart';
import 'package:flutter/material.dart';

/// Bottom-navigation host screen.
///
/// Owns the [BottomNavigationBar] and switches between:
/// - [ComponentsScreen] — interactive component demos
/// - [ThemeScreen]      — color swatches, typography, spacing grid
/// - [AboutScreen]      — platform info
class HomeScreen extends StatefulWidget {
  /// Creates the [HomeScreen].
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const List<_NavDestination> _destinations = [
    _NavDestination(
      label: 'Components',
      icon: Icons.widgets_outlined,
      activeIcon: Icons.widgets,
    ),
    _NavDestination(
      label: 'Theme',
      icon: Icons.palette_outlined,
      activeIcon: Icons.palette,
    ),
    _NavDestination(
      label: 'About',
      icon: Icons.info_outline,
      activeIcon: Icons.info,
    ),
  ];

  static const List<Widget> _screens = [
    ComponentsScreen(),
    ThemeScreen(),
    AboutScreen(),
  ];

  void _onItemTapped(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: theme.dividerColor,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          items: _destinations.map((d) {
            return BottomNavigationBarItem(
              icon: Icon(d.icon),
              activeIcon: Icon(d.activeIcon),
              label: d.label,
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _NavDestination {
  const _NavDestination({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}
