import 'package:flutter_test/flutter_test.dart';
import 'package:campus_lost_found/app.dart';

void main() {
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
  });

  testWidgets('App opens on the auth screen and toggles to Sign Up', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CampusLostFoundApp());
    await tester.pump();

    expect(find.text('Campus Reconnect'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text("Don't have an account?"), findsOneWidget);

    await tester.tap(find.text('Sign Up').first);
    await tester.pumpAndSettle();

    expect(find.text('Already have an account?'), findsOneWidget);
    expect(find.text('Forgot password?'), findsNothing);
  });
}
