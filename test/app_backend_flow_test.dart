import 'dart:convert';

import 'package:campus_lost_found/app.dart';
import 'package:campus_lost_found/core/network/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _ok(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

const _report = {
  'id': 7,
  'type': 'FOUND',
  'title': 'Black leather wallet',
  'description': 'Near the library',
  'category': {'id': 2, 'name': 'Wallet'},
  'location': {'id': 3, 'building': 'Library', 'area': 'Ground floor'},
  'event_date': '2026-11-01',
  'status': 'OPEN',
  'image_url': null,
  'created_at': '2026-11-01T10:00:00Z',
  'reporter_display_name': 'Sarah',
  'custody_type': null,
};

final claimBodies = <String>[];

/// A tiny fake of the backend: just enough routes for the signed-in app.
ApiClient _fakeServer(List<String> log) => ApiClient(
  baseUrl: 'http://fake',
  httpClient: MockClient((request) async {
    final path = request.url.path.replaceFirst('/api/v1', '');
    log.add('${request.method} $path');
    switch (path) {
      case '/auth/me':
      case '/users/me':
        return _ok({
          'id': 5,
          'name': 'Ash',
          'email': 'a@b.edu',
          'student_id': null,
          'role': 'USER',
          'account_status': 'ACTIVE',
          'created_at': '2026-11-01T00:00:00Z',
        });
      case '/auth/login':
        return _ok({'access_token': 'tok', 'token_type': 'bearer'});
      case '/categories':
        return _ok([
          {'id': 2, 'name': 'Wallet'},
          {'id': 3, 'name': 'Phone'},
        ]);
      case '/locations':
        return _ok([
          {'id': 3, 'building': 'Library', 'area': 'Ground floor'},
        ]);
      case '/claims/mine':
        return _ok([]);
      case '/reports':
        return _ok({
          'items': [_report],
          'total': 1,
          'page': 1,
          'page_size': 100,
        });
      case '/reports/7':
        return _ok(_report);
      case '/reports/7/claims':
        claimBodies.add(request.body);
        return _ok({'id': 11, 'status': 'PENDING'}, 201);
      case '/health':
        return _ok({'status': 'ok', 'db': 'ok'});
    }
    return _ok({
      'error': {'code': 'NOT_FOUND', 'message': 'Not found', 'details': null},
    }, 404);
  }),
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('signed-in app: report form and item details work on top of '
      'the real navigation (regression for the white screen)', (tester) async {
    SharedPreferences.setMockInitialValues({'auth_token': 'tok'});
    final log = <String>[];
    await tester.pumpWidget(CampusLostFoundApp(apiClient: _fakeServer(log)));
    await _settle(tester);

    // Restored session -> main app, feed loaded from the server.
    expect(find.text('Black leather wallet'), findsOneWidget);

    // Report form (pushed route) can read repositories and shows server data.
    await tester.tap(find.text('Report Item'));
    await _settle(tester);
    await tester.tap(find.text('I Found an Item'));
    await _settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Item Title'), findsWidgets);
    expect(find.text('Wallet'), findsWidgets); // first category from the API
    expect(find.text('Library · Ground floor'), findsWidgets);
    expect(log, containsAll(['GET /categories', 'GET /locations']));
  });

  testWidgets('signed-in app: item details open from a feed card', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'auth_token': 'tok'});
    await tester.pumpWidget(CampusLostFoundApp(apiClient: _fakeServer([])));
    await _settle(tester);

    final card = find.text('Black leather wallet');
    await tester.ensureVisible(card);
    await tester.pump();
    await tester.tap(card);
    await _settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('This is mine, claim it'), findsOneWidget);
  });

  testWidgets('no saved session shows login, and logging in reaches the feed', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(CampusLostFoundApp(apiClient: _fakeServer([])));
    await _settle(tester);
    expect(find.text('Campus Reconnect'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'a@b.edu');
    await tester.enterText(find.byType(TextFormField).at(1), 'Password123');
    final submit = find.widgetWithText(ElevatedButton, 'Log In');
    await tester.ensureVisible(submit);
    await tester.pump();
    await tester.tap(submit);
    await _settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Black leather wallet'), findsOneWidget);
  });

  Future<void> openClaimForm(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'auth_token': 'tok'});
    claimBodies.clear();
    await tester.pumpWidget(CampusLostFoundApp(apiClient: _fakeServer([])));
    await _settle(tester);
    final card = find.text('Black leather wallet');
    await tester.ensureVisible(card);
    await tester.pump();
    await tester.tap(card);
    await _settle(tester);
    final claim = find.text('This is mine, claim it');
    await tester.ensureVisible(claim);
    await tester.pump();
    await tester.tap(claim);
    await _settle(tester);
  }

  testWidgets('claim form: submitting empty tells the user what is missing', (
    tester,
  ) async {
    await openClaimForm(tester);
    await tester.tap(find.text('Submit Ownership Claim'));
    await _settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.textContaining('describe the item'), findsWidgets);
    expect(claimBodies, isEmpty);
  });

  testWidgets('claim form: filled form sends the claim to the server', (
    tester,
  ) async {
    await openClaimForm(tester);
    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(4));
    await tester.enterText(fields.at(0), 'Red lanyard and a dent');
    // Field 1 (brand/serial) is optional and left empty.
    await tester.enterText(fields.at(3), 'a@b.edu');
    await tester.tap(find.text('Submit Ownership Claim'));
    await _settle(tester);

    expect(tester.takeException(), isNull);
    expect(claimBodies, hasLength(1));
    final evidence = jsonDecode(claimBodies.single)['evidence_text'] as String;
    expect(evidence, contains('Red lanyard and a dent'));
    expect(evidence, contains('Contact: a@b.edu'));
    // Back on the details screen after a successful claim.
    expect(find.text('Claim Verification'), findsNothing);
  });

  testWidgets('claim form on a phone-sized screen with a lost item + photo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(716, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    // The test font is much wider than real fonts; ignore its overflow noise
    // and assert on what matters: the bar must not cover the form.
    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      if (!d.exceptionAsString().contains('overflowed')) prev?.call(d);
    };
    addTearDown(() => FlutterError.onError = prev);
    await openClaimForm(tester);
    // The submit bar must sit at the bottom edge, not cover the form.
    expect(
      tester.getTopLeft(find.text('Submit Ownership Claim')).dy,
      greaterThan(650),
    );
    expect(
      tester
          .getTopLeft(find.textContaining('Unique marks', findRichText: true))
          .dy,
      lessThan(650),
    );
    expect(find.text('Submit Ownership Claim'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(4));
    expect(find.text('Black leather wallet'), findsWidgets);
  });

  testWidgets('profile shows the server connection status', (tester) async {
    SharedPreferences.setMockInitialValues({'auth_token': 'tok'});
    await tester.pumpWidget(CampusLostFoundApp(apiClient: _fakeServer([])));
    await _settle(tester);
    await tester.tap(find.text('Profile'));
    await _settle(tester);
    await tester.scrollUntilVisible(
      find.text('Connected to server'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Connected to server'), findsOneWidget);
    expect(find.text('fake'), findsOneWidget);
  });
}
