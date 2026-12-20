import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:campus_lost_found/app.dart';

void main() {
  _routeTests();
  testWidgets('Campus Lost & Found home screen smoke test', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CampusLostFoundApp(showAuth: false));
    // Initial frame
    await tester.pump();
    // Allow mock repository future delay to complete
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    // Verify that the top bar title 'Home' is displayed.
    expect(find.text('Home'), findsWidgets);

    // Verify that the segmented filter buttons are displayed.
    expect(find.text('All (28)'), findsOneWidget);
    expect(find.text('Lost (12)'), findsOneWidget);
    expect(find.text('Found (16)'), findsOneWidget);

    // Verify Report Item FAB is present.
    expect(find.text('Report Item'), findsOneWidget);

    await _settleMockDelays(tester);
  });

  testWidgets('App opens on the auth screen and toggles to Sign Up', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const CampusLostFoundApp());
    // Opening the local store and finding no saved session is async.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.text('Campus Reconnect'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text("Don't have an account?"), findsOneWidget);

    await tester.tap(find.text('Sign Up').first);
    await tester.pumpAndSettle();

    expect(find.text('Already have an account?'), findsOneWidget);
    expect(find.text('Forgot password?'), findsNothing);
  });

  testWidgets('My Reports tab lists own reports and claims', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CampusLostFoundApp(showAuth: false));
    await _settleMockDelays(tester);

    await tester.tap(find.text('My Reports'));
    await _settleMockDelays(tester);

    expect(find.text('My Activity'), findsOneWidget);
    expect(find.text('My Reports (3)'), findsOneWidget);
    expect(find.text('My Claims (4)'), findsOneWidget);
    expect(find.text('Grey North Face Backpack'), findsOneWidget);

    await tester.tap(find.text('My Claims (4)'));
    await _settleMockDelays(tester);

    expect(find.text('Blue Hydro Flask Bottle (32oz)'), findsOneWidget);
    expect(find.text('Ready for pickup'), findsOneWidget);
  });

  testWidgets('Profile tab shows identity and toggles a preference', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CampusLostFoundApp(showAuth: false));
    await _settleMockDelays(tester);

    await tester.tap(find.text('Profile'));
    await _settleMockDelays(tester);

    expect(find.text('Ashraful M.'), findsOneWidget);
    expect(find.text('ashraful@university.edu'), findsOneWidget);

    final matchAlerts = find.widgetWithText(InkWell, 'Match alerts');
    // Scroll past it so the tile isn't hidden under the bottom nav bar.
    await tester.scrollUntilVisible(find.text('SUPPORT'), 200);
    Switch switchIn() => tester.widget<Switch>(
      find.descendant(of: matchAlerts, matching: find.byType(Switch)),
    );
    expect(switchIn().value, isTrue);

    await tester.tap(matchAlerts);
    await _settleMockDelays(tester);
    expect(switchIn().value, isFalse);
  });
}

/// Lets the mock repositories' simulated network delays finish.
Future<void> _settleMockDelays(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void _routeTests() {
  // Regression: screens pushed on top of the app (report form, item details)
  // must still see the repositories and controllers.
  for (final option in ['I Lost an Item', 'I Found an Item']) {
    testWidgets('"$option" opens the report form', (tester) async {
      await tester.pumpWidget(const CampusLostFoundApp(showAuth: false));
      await _settleMockDelays(tester);

      await tester.tap(find.text('Report Item'));
      await _settleMockDelays(tester);
      await tester.tap(find.text(option));
      await _settleMockDelays(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Category'), findsWidgets);
      expect(find.text('Item Title'), findsWidgets);
    });
  }

  testWidgets('Item details open from a feed card', (tester) async {
    await tester.pumpWidget(const CampusLostFoundApp(showAuth: false));
    await _settleMockDelays(tester);

    final card = find.text('Black JBL Flip 6 Bluetooth Speaker').first;
    await tester.ensureVisible(card);
    await tester.pump();
    await tester.tap(card);
    await _settleMockDelays(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('This is mine, claim it'), findsOneWidget);
  });
}
