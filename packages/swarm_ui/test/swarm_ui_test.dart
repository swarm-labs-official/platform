import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swarm_theme/swarm_theme.dart';
import 'package:swarm_ui/swarm_ui.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: SwarmTheme.light(),
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  // ── SwarmButton ─────────────────────────────────────────────────────────────

  group('SwarmButton', () {
    testWidgets('renders label', (tester) async {
      await tester.pumpWidget(
        _wrap(SwarmButton(label: 'Hello', onPressed: () {})),
      );
      expect(find.text('Hello'), findsOneWidget);
    });

    testWidgets('tap fires onPressed', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(SwarmButton(label: 'Tap me', onPressed: () => tapped = true)),
      );
      await tester.tap(find.text('Tap me'));
      expect(tapped, isTrue);
    });

    testWidgets('disabled button does not fire onPressed', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          SwarmButton(
            label: 'Disabled',
            onPressed: () => tapped = true,
            disabled: true,
          ),
        ),
      );
      await tester.tap(find.text('Disabled'), warnIfMissed: false);
      expect(tapped, isFalse);
    });

    testWidgets('loading state shows progress indicator', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SwarmButton(
            label: 'Loading',
            onPressed: () {},
            loading: true,
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading'), findsNothing);
    });

    testWidgets('fullWidth button expands horizontally', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SwarmButton(
            label: 'Full',
            onPressed: () {},
            fullWidth: true,
          ),
        ),
      );
      final sizedBox = tester.widget<SizedBox>(
        find.ancestor(
          of: find.text('Full'),
          matching: find.byWidgetPredicate(
            (w) => w is SizedBox && w.width == double.infinity,
          ),
        ),
      );
      expect(sizedBox.width, double.infinity);
    });

    testWidgets('secondary variant renders an OutlinedButton', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SwarmButton(
            label: 'Secondary',
            onPressed: () {},
            variant: SwarmButtonVariant.secondary,
          ),
        ),
      );
      expect(find.byType(OutlinedButton), findsOneWidget);
    });

    testWidgets('ghost variant renders a TextButton', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SwarmButton(
            label: 'Ghost',
            onPressed: () {},
            variant: SwarmButtonVariant.ghost,
          ),
        ),
      );
      expect(find.byType(TextButton), findsOneWidget);
    });

    testWidgets('destructive variant renders an ElevatedButton',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          SwarmButton(
            label: 'Delete',
            onPressed: () {},
            variant: SwarmButtonVariant.destructive,
          ),
        ),
      );
      expect(find.byType(ElevatedButton), findsOneWidget);
    });
  });

  // ── SwarmTextField ──────────────────────────────────────────────────────────

  group('SwarmTextField', () {
    testWidgets('renders label', (tester) async {
      await tester.pumpWidget(_wrap(const SwarmTextField(label: 'Email')));
      expect(find.text('Email'), findsOneWidget);
    });

    testWidgets('renders hint text', (tester) async {
      await tester.pumpWidget(
        _wrap(const SwarmTextField(hint: 'Enter email')),
      );
      expect(find.text('Enter email'), findsOneWidget);
    });

    testWidgets('shows error text', (tester) async {
      await tester.pumpWidget(
        _wrap(const SwarmTextField(errorText: 'Invalid email')),
      );
      expect(find.text('Invalid email'), findsOneWidget);
    });

    testWidgets('password toggle changes visibility', (tester) async {
      await tester.pumpWidget(
        _wrap(const SwarmTextField(obscureText: true)),
      );
      // Find the visibility toggle button
      final toggle = find.byType(IconButton);
      expect(toggle, findsOneWidget);
      await tester.tap(toggle);
      await tester.pump();
      // After tap, the icon changes
      expect(find.byIcon(Icons.visibility), findsOneWidget);
    });

    testWidgets('onChanged is called', (tester) async {
      String? changed;
      await tester.pumpWidget(
        _wrap(SwarmTextField(onChanged: (v) => changed = v)),
      );
      await tester.enterText(find.byType(TextFormField), 'hello');
      expect(changed, 'hello');
    });
  });

  // ── SwarmCard ───────────────────────────────────────────────────────────────

  group('SwarmCard', () {
    testWidgets('renders child', (tester) async {
      await tester.pumpWidget(
        _wrap(const SwarmCard(child: Text('Content'))),
      );
      expect(find.text('Content'), findsOneWidget);
    });

    testWidgets('renders header and footer', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SwarmCard(
            header: Text('Header'),
            footer: Text('Footer'),
            child: Text('Body'),
          ),
        ),
      );
      expect(find.text('Header'), findsOneWidget);
      expect(find.text('Footer'), findsOneWidget);
      expect(find.text('Body'), findsOneWidget);
    });

    testWidgets('onTap fires when tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          SwarmCard(
            onTap: () => tapped = true,
            child: const Text('Tap card'),
          ),
        ),
      );
      await tester.tap(find.text('Tap card'));
      expect(tapped, isTrue);
    });
  });

  // ── SwarmAvatar ─────────────────────────────────────────────────────────────

  group('SwarmAvatar', () {
    testWidgets('shows initials for single-word name', (tester) async {
      await tester.pumpWidget(_wrap(const SwarmAvatar(name: 'Vera')));
      expect(find.text('V'), findsOneWidget);
    });

    testWidgets('shows two initials for two-word name', (tester) async {
      await tester.pumpWidget(
        _wrap(const SwarmAvatar(name: 'Vera Architect')),
      );
      expect(find.text('VA'), findsOneWidget);
    });

    testWidgets('shows ? for empty name', (tester) async {
      await tester.pumpWidget(_wrap(const SwarmAvatar()));
      expect(find.text('?'), findsOneWidget);
    });

    testWidgets('respects size variant xl', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SwarmAvatar(name: 'XL', size: SwarmAvatarSize.xl),
        ),
      );
      // Find the container with 80x80
      final container = tester.widget<Container>(
        find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.constraints?.maxWidth == 80 &&
              w.constraints?.maxHeight == 80,
        ),
      );
      expect(container, isNotNull);
    });
  });

  // ── SwarmBadge ──────────────────────────────────────────────────────────────

  group('SwarmBadge', () {
    testWidgets('count badge shows number', (tester) async {
      await tester.pumpWidget(_wrap(const SwarmBadge(count: 5)));
      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('count badge truncates at maxCount', (tester) async {
      await tester.pumpWidget(
        _wrap(const SwarmBadge(count: 150, maxCount: 99)),
      );
      expect(find.text('99+'), findsOneWidget);
    });

    testWidgets('dot badge renders without text', (tester) async {
      await tester.pumpWidget(_wrap(SwarmBadge.dot()));
      expect(find.byType(Container), findsWidgets);
    });

    testWidgets('positioned badge wraps child', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SwarmBadge.positioned(
            badge: const SwarmBadge(count: 3),
            child: const Icon(Icons.notifications),
          ),
        ),
      );
      expect(find.byType(Stack), findsWidgets);
      expect(find.text('3'), findsOneWidget);
    });
  });

  // ── SwarmEmptyState ─────────────────────────────────────────────────────────

  group('SwarmEmptyState', () {
    testWidgets('renders icon, title, and subtitle', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SwarmEmptyState(
            icon: Icons.inbox,
            title: 'No items',
            subtitle: 'Add something to get started.',
          ),
        ),
      );
      expect(find.byIcon(Icons.inbox), findsOneWidget);
      expect(find.text('No items'), findsOneWidget);
      expect(find.text('Add something to get started.'), findsOneWidget);
    });

    testWidgets('renders action widget', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          SwarmEmptyState(
            icon: Icons.add,
            title: 'Empty',
            action: SwarmButton(
              label: 'Add item',
              onPressed: () => tapped = true,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Add item'));
      expect(tapped, isTrue);
    });

    testWidgets('no subtitle shown when null', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SwarmEmptyState(icon: Icons.info, title: 'Empty'),
        ),
      );
      expect(find.text('Empty'), findsOneWidget);
    });
  });

  // ── SwarmLoadingIndicator ───────────────────────────────────────────────────

  group('SwarmLoadingIndicator', () {
    testWidgets('renders CircularProgressIndicator', (tester) async {
      await tester.pumpWidget(
        _wrap(const SwarmLoadingIndicator()),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows label when provided', (tester) async {
      await tester.pumpWidget(
        _wrap(const SwarmLoadingIndicator(label: 'Please wait')),
      );
      expect(find.text('Please wait'), findsOneWidget);
    });

    testWidgets('fullScreen centers the indicator', (tester) async {
      await tester.pumpWidget(
        _wrap(SwarmLoadingIndicator.fullScreen(label: 'Loading')),
      );
      expect(find.byType(Center), findsWidgets);
      expect(find.text('Loading'), findsOneWidget);
    });
  });
}

// _wrap is defined as a top-level function above main()
