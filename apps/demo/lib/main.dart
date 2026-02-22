import 'package:flutter/material.dart';
import 'package:swarm_core/swarm_core.dart';
import 'package:swarm_theme/swarm_theme.dart';

import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialise platform services before first frame.
  await LocalStorage.init();
  AppLogger.info('Swarm Components Explorer started', name: 'main');

  runApp(const SwarmDemoApp());
}

/// Root application widget for the Swarm Components Explorer.
///
/// Sets up [SwarmTheme] for both light and dark modes, and hosts the
/// [HomeScreen] which provides the bottom-navigation shell.
class SwarmDemoApp extends StatelessWidget {
  /// Creates the [SwarmDemoApp].
  const SwarmDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Swarm Components Explorer',
      debugShowCheckedModeBanner: false,
      theme: SwarmTheme.light(),
      darkTheme: SwarmTheme.dark(),
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}
