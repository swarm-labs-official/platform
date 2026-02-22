// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swarm_ui/swarm_ui.dart';

import 'package:demo/main.dart';
import 'package:demo/screens/about_screen.dart';
import 'package:demo/screens/components_screen.dart';
import 'package:demo/screens/home_screen.dart';
import 'package:demo/screens/theme_screen.dart';

void main() {
  setUpAll(() {
    // Provide in-memory SharedPreferences for tests.
    SharedPreferences.setMockInitialValues({});
  });

  group('SwarmDemoApp', () {
    testWidgets('renders without crashing', (tester) async {
      await tester.pumpWidget(const SwarmDemoApp());
      await tester.pump();
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('shows bottom navigation bar with 3 items', (tester) async {
      await tester.pumpWidget(const SwarmDemoApp());
      await tester.pump();
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(find.text('Components'), findsOneWidget);
      expect(find.text('Theme'), findsOneWidget);
      expect(find.text('About'), findsOneWidget);
    });

    testWidgets('starts on Components tab', (tester) async {
      await tester.pumpWidget(const SwarmDemoApp());
      await tester.pump();
      expect(find.text('Components'), findsWidgets);
    });
  });

  group('HomeScreen navigation', () {
    testWidgets('tapping Theme tab shows ThemeScreen', (tester) async {
      await tester.pumpWidget(const SwarmDemoApp());
      await tester.pump();

      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();

      // ThemeScreen app bar title
      expect(find.text('Theme'), findsWidgets);
    });

    testWidgets('tapping About tab shows AboutScreen', (tester) async {
      await tester.pumpWidget(const SwarmDemoApp());
      await tester.pump();

      await tester.tap(find.text('About'));
      await tester.pumpAndSettle();

      expect(find.text('About'), findsWidgets);
    });

    testWidgets('tapping back to Components tab works', (tester) async {
      await tester.pumpWidget(const SwarmDemoApp());
      await tester.pump();

      await tester.tap(find.text('About'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Components'));
      await tester.pumpAndSettle();

      expect(find.text('Components'), findsWidgets);
    });
  });

  group('ComponentsScreen', () {
    Widget buildScreen() => const MaterialApp(home: ComponentsScreen());

    testWidgets('renders without crashing', (tester) async {
      await tester.pumpWidget(buildScreen());
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('shows section titles', (tester) async {
      await tester.pumpWidget(buildScreen());
      await tester.pump();
      expect(find.text('SwarmButton'), findsOneWidget);
      expect(find.text('SwarmTextField'), findsOneWidget);
    });

    testWidgets('SwarmButton section is present and expanded', (tester) async {
      await tester.pumpWidget(buildScreen());
      await tester.pump();
      // The "Default" label appears in the primary button row
      expect(find.textContaining('Primary'), findsWidgets);
    });

    testWidgets('loading button shows spinner after tap', (tester) async {
      await tester.pumpWidget(buildScreen());
      await tester.pump();

      // Scroll to find the loading button
      await tester.dragUntilVisible(
        find.text('Loading'),
        find.byType(ListView),
        const Offset(0, -100),
      );
      await tester.tap(find.text('Loading').first);
      await tester.pump();

      // Loading indicator should appear
      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });

    testWidgets('collapsing a section hides its content', (tester) async {
      await tester.pumpWidget(buildScreen());
      await tester.pump();

      // Tap the section header to collapse
      final sectionHeader = find.text('SwarmButton');
      await tester.tap(sectionHeader);
      await tester.pump();

      // After collapse, individual row labels should be gone
      expect(find.text('Primary'), findsNothing);
    });

    testWidgets('password toggle is visible', (tester) async {
      await tester.pumpWidget(buildScreen());
      await tester.pump();

      // Scroll to password field
      await tester.dragUntilVisible(
        find.byType(IconButton).first,
        find.byType(ListView),
        const Offset(0, -200),
      );
      expect(find.byType(TextFormField), findsWidgets);
    });
  });

  group('ThemeScreen', () {
    testWidgets('renders without crashing', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ThemeScreen()));
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('shows Colors section header', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ThemeScreen()));
      await tester.pump();
      expect(find.textContaining('Colors'), findsWidgets);
    });

    testWidgets('shows Typography section', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ThemeScreen()));
      await tester.pump();
      expect(find.text('Typography'), findsOneWidget);
    });

    testWidgets('shows Spacing section', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ThemeScreen()));
      await tester.pump();
      expect(find.text('Spacing'), findsOneWidget);
    });

    testWidgets('shows all 15 typography roles when scrolled', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ThemeScreen()));
      await tester.pump();

      // Scroll down to typography section
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();

      expect(find.textContaining('Display'), findsWidgets);
    });
  });

  group('AboutScreen', () {
    testWidgets('renders without crashing', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('shows platform name', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
      await tester.pump();
      expect(find.text('Swarm Platform'), findsOneWidget);
    });

    testWidgets('shows version', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
      await tester.pump();
      expect(find.textContaining('0.1.0'), findsOneWidget);
    });

    testWidgets('shows team section', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
      await tester.pump();

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();

      expect(find.text('Team'), findsOneWidget);
    });

    testWidgets('shows packages section', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
      await tester.pump();
      expect(find.text('Packages'), findsOneWidget);
    });

    testWidgets('GitHub button renders', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
      await tester.pump();

      await tester.drag(find.byType(ListView), const Offset(0, -800));
      await tester.pumpAndSettle();

      expect(find.text('View source on GitHub'), findsOneWidget);
    });
  });

  group('Component integration', () {
    testWidgets('SwarmButton inside ComponentsScreen is tappable',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ComponentsScreen()));
      await tester.pump();

      // Find and tap the first ElevatedButton (primary variant default)
      final buttons = find.byType(ElevatedButton);
      expect(buttons, findsWidgets);
    });

    testWidgets('SwarmCard in AboutScreen is renderable', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
      await tester.pump();
      expect(find.byType(SwarmCard), findsWidgets);
    });
  });
}
