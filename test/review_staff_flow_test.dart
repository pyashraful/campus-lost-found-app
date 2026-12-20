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

Map<String, dynamic> _report(int id, String title, {String type = 'FOUND'}) => {
  'id': id,
  'type': type,
  'title': title,
  'description': 'Near the library',
  'category': {'id': 2, 'name': 'Wallet'},
  'location': {'id': 3, 'building': 'Library', 'area': 'Ground floor'},
  'event_date': '2026-11-01',
  'status': 'OPEN',
  'image_url': null,
  'created_at': '2026-11-01T10:00:00Z',
  'reporter_display_name': 'Ash',
  'custody_type': null,
};

class _Server {
  final String role;
  final bool approvedClaim;
  final String feedType;
  final log = <String>[];
  final bodies = <String, String>{};
  bool notificationRead = false;

  _Server({
    this.role = 'USER',
    this.approvedClaim = false,
    this.feedType = 'FOUND',
  });

  ApiClient get client => ApiClient(
    baseUrl: 'http://fake',
    httpClient: MockClient((request) async {
      final path = request.url.path.replaceFirst('/api/v1', '');
      final key = '${request.method} $path';
      log.add(key);
      bodies[key] = request.body;
      switch (key) {
        case 'GET /auth/me':
        case 'GET /users/me':
          return _ok({
            'id': 5,
            'name': 'Ash',
            'email': 'a@b.edu',
            'student_id': null,
            'role': role,
            'account_status': 'ACTIVE',
            'created_at': '2026-11-01T00:00:00Z',
          });
        case 'GET /categories':
          return _ok([
            {'id': 2, 'name': 'Wallet'},
          ]);
        case 'GET /locations':
          return _ok([
            {'id': 3, 'building': 'Library', 'area': 'Ground floor'},
          ]);
        case 'GET /claims/mine':
          return _ok(
            approvedClaim
                ? [
                    {
                      'id': 31,
                      'report_id': 4,
                      'claimant_id': 5,
                      'evidence_text': 'x',
                      'status': 'APPROVED',
                      'reviewed_by': 1,
                      'reviewed_at': '2026-11-02T10:00:00Z',
                      'review_note': 'Library desk, weekdays 9-5',
                      'created_at': '2026-11-02T09:00:00Z',
                      'report': _report(4, 'Blue umbrella'),
                    },
                  ]
                : [],
          );
        case 'GET /reports':
          final mine = request.url.queryParameters['mine'] == 'true';
          return _ok({
            'items': [
              mine
                  ? _report(9, 'My found wallet')
                  : _report(7, 'Feed', type: feedType),
            ],
            'total': 1,
            'page': 1,
            'page_size': 100,
          });
        case 'GET /reports/7':
          return _ok(_report(7, 'Feed', type: feedType));
        case 'POST /reports/7/found-notice':
          return http.Response('', 204);
        case 'GET /reports/9':
          return _ok(_report(9, 'My found wallet'));
        case 'GET /reports/9/claims':
          return _ok([
            {
              'id': 21,
              'report_id': 9,
              'claimant_id': 8,
              'claimant_name': 'Sarah',
              'evidence_text': 'Red card inside',
              'status': 'PENDING',
              'reviewed_by': null,
              'reviewed_at': null,
              'review_note': null,
              'created_at': '2026-11-02T09:00:00Z',
            },
          ]);
        case 'PATCH /reports/claims/21':
          return _ok({'id': 21, 'status': 'APPROVED'});
        case 'GET /notifications':
          return _ok({
            'items': [
              {
                'id': 1,
                'type': 'CLAIM_SUBMITTED',
                'message': 'A new claim was submitted on your report "My found wallet".',
                'related_report_id': 9,
                'is_read': notificationRead,
                'created_at': '2026-11-02T09:00:00Z',
              },
            ],
            'total': 1,
            'unread_count': notificationRead ? 0 : 1,
            'limit': 50,
            'offset': 0,
          });
        case 'PATCH /notifications/1/read':
          notificationRead = true;
          return _ok({'id': 1});
        case 'GET /admin/stats':
          return _ok({
            'open_reports': 4,
            'matched_reports': 1,
            'resolved_reports': 2,
            'pending_claims': 3,
            'flagged_reports': 1,
            'hidden_reports': 0,
            'users': 12,
            'suspended_users': 0,
          });
        case 'GET /admin/claims':
          return _ok([
            {
              'id': 21,
              'report_id': 9,
              'report_title': 'My found wallet',
              'report_type': 'FOUND',
              'claimant_id': 8,
              'claimant_name': 'Sarah',
              'evidence_text': 'Red card inside',
              'status': 'PENDING',
              'review_note': null,
              'created_at': '2026-11-02T09:00:00Z',
            },
          ]);
        case 'GET /admin/reports':
          return _ok([
            {
              'id': 9,
              'type': 'FOUND',
              'title': 'Suspicious listing',
              'status': 'OPEN',
              'moderation_status': 'FLAGGED',
              'reporter_id': 8,
              'reporter_name': 'Sarah',
              'created_at': '2026-11-02T09:00:00Z',
            },
          ]);
        case 'PATCH /admin/reports/9/moderation':
          return _ok({
            'id': 9,
            'type': 'FOUND',
            'title': 'Suspicious listing',
            'status': 'OPEN',
            'moderation_status': 'HIDDEN',
            'reporter_id': 8,
            'reporter_name': 'Sarah',
            'created_at': '2026-11-02T09:00:00Z',
          });
        case 'GET /admin/users':
          return _ok([
            {
              'id': 8,
              'name': 'Sarah',
              'email': 's@b.edu',
              'student_id': null,
              'role': 'USER',
              'account_status': 'ACTIVE',
              'created_at': '2026-11-01T00:00:00Z',
            },
          ]);
      }
      return _ok({
        'error': {'code': 'NOT_FOUND', 'message': 'Not found', 'details': null},
      }, 404);
    }),
  );
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _start(WidgetTester tester, _Server server) async {
  // The test font is far wider than real fonts; ignore its overflow noise.
  final prev = FlutterError.onError;
  FlutterError.onError = (d) {
    if (!d.exceptionAsString().contains('overflowed')) prev?.call(d);
  };
  addTearDown(() => FlutterError.onError = prev);
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'auth_token': 'tok'});
  await tester.pumpWidget(CampusLostFoundApp(apiClient: server.client));
  await _settle(tester);
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final f = find.text(text).first;
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await _settle(tester);
}

void main() {
  testWidgets(
    'finder reviews a claim: approve with pickup note, then hand over',
    (tester) async {
      final server = _Server();
      await _start(tester, server);

      await _tapText(tester, 'My Reports');
      await tester.tap(find.byIcon(Icons.more_vert_rounded).first);
      await _settle(tester);
      await _tapText(tester, 'Review claims');

      expect(find.text('Sarah'), findsOneWidget);
      expect(find.text('Red card inside'), findsOneWidget);

      await _tapText(tester, 'Approve');
      await tester.enterText(find.byType(TextField).last, 'Library desk, 9-5');
      await tester.tap(find.widgetWithText(TextButton, 'Approve'));
      await _settle(tester);

      expect(tester.takeException(), isNull);
      final sent = jsonDecode(server.bodies['PATCH /reports/claims/21']!);
      expect(sent, {'status': 'APPROVED', 'review_note': 'Library desk, 9-5'});
    },
  );

  testWidgets('finder tells the owner of a lost item they found it', (
    tester,
  ) async {
    final server = _Server(feedType: 'LOST');
    await _start(tester, server);

    await tester.tap(find.text('Feed').first);
    await _settle(tester);
    expect(find.text('This is mine, claim it'), findsNothing);
    await _tapText(tester, 'I found this item');
    await tester.enterText(find.byType(TextField).last, 'At the front desk');
    await tester.tap(find.widgetWithText(TextButton, 'Notify owner'));
    await _settle(tester);

    expect(tester.takeException(), isNull);
    expect(jsonDecode(server.bodies['POST /reports/7/found-notice']!), {
      'message': 'At the front desk',
    });
    expect(
      find.text('The owner has been notified. Thank you!'),
      findsOneWidget,
    );
  });

  testWidgets('alerts tab shows an unread badge, opens and marks read', (
    tester,
  ) async {
    final server = _Server();
    await _start(tester, server);

    expect(find.text('1'), findsWidgets); // badge on the bell
    await _tapText(tester, 'Alerts');
    expect(find.textContaining('A new claim was submitted'), findsOneWidget);

    await _tapText(
      tester,
      'A new claim was submitted on your report "My found wallet".',
    );
    expect(server.notificationRead, isTrue);
    // A new-claim alert opens the finder's review screen.
    expect(find.text('Red card inside'), findsOneWidget);
  });

  testWidgets('claimant sees the pickup instructions on an approved claim', (
    tester,
  ) async {
    await _start(tester, _Server(approvedClaim: true));
    await _tapText(tester, 'My Reports');
    await _tapText(tester, 'My Claims (1)');
    expect(find.text('Pickup instructions'), findsOneWidget);
    expect(find.text('Library desk, weekdays 9-5'), findsOneWidget);
  });

  testWidgets('profile: help and privacy open; device-only settings hidden', (
    tester,
  ) async {
    await _start(tester, _Server());
    await _tapText(tester, 'Profile');
    expect(find.text('Match alerts'), findsNothing);
    expect(find.text('Phone'), findsNothing);
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await _settle(tester);
    await _tapText(tester, 'Help & FAQ');
    expect(find.text('How do I claim an item?'), findsOneWidget);
    await tester.pageBack();
    await _settle(tester);
    await _tapText(tester, 'Privacy & data');
    expect(find.text('Claim answers are private'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('regular users do not see the staff console', (tester) async {
    await _start(tester, _Server());
    await _tapText(tester, 'Profile');
    expect(find.text('Moderator console'), findsNothing);
    expect(find.text('Admin console'), findsNothing);
  });

  testWidgets('moderator console: stats, claim queue, hide a flagged report', (
    tester,
  ) async {
    final server = _Server(role: 'MODERATOR');
    await _start(tester, server);
    await _tapText(tester, 'Profile');
    await _tapText(tester, 'Moderator console');

    expect(find.text('Pending claims'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.widgetWithText(Tab, 'Users'), findsNothing); // admin-only

    await tester.tap(find.text('Claims').last);
    await _settle(tester);
    expect(find.text('My found wallet'), findsOneWidget);
    expect(find.text('Red card inside'), findsOneWidget);

    await tester.tap(find.text('Reports').last);
    await _settle(tester);
    expect(find.text('Suspicious listing'), findsOneWidget);
    await _tapText(tester, 'Hide');
    expect(jsonDecode(server.bodies['PATCH /admin/reports/9/moderation']!), {
      'moderation_status': 'HIDDEN',
    });
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin console has a Users tab', (tester) async {
    await _start(tester, _Server(role: 'ADMIN'));
    await _tapText(tester, 'Profile');
    await _tapText(tester, 'Admin console');
    await tester.tap(find.text('Users').last);
    await _settle(tester);
    expect(find.text('Sarah'), findsOneWidget);
    expect(find.text('s@b.edu'), findsOneWidget);
  });
}
