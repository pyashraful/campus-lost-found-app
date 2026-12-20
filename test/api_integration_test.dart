import 'dart:convert';
import 'dart:io';

import 'package:campus_lost_found/core/network/api_client.dart';
import 'package:campus_lost_found/core/network/api_exception.dart';
import 'package:campus_lost_found/core/storage/local_store.dart';
import 'package:campus_lost_found/features/auth/data/auth_repository.dart';
import 'package:campus_lost_found/features/auth/presentation/auth_controller.dart';
import 'package:campus_lost_found/features/home/data/models/report_item.dart';
import 'package:campus_lost_found/features/home/data/repositories/api_home_repository.dart';
import 'package:campus_lost_found/features/my_reports/data/models/item_claim.dart';
import 'package:campus_lost_found/features/my_reports/data/repositories/api_claims_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _report = {
  'id': 7,
  'type': 'FOUND',
  'title': 'Black wallet',
  'description': 'Near the library',
  'category': {'id': 2, 'name': 'Wallet'},
  'location': {'id': 3, 'building': 'Library', 'area': 'Ground floor'},
  'event_date': '2026-11-01',
  'status': 'OPEN',
  'image_url': '/media/a.jpg',
  'created_at': '2026-11-01T10:00:00Z',
  'reporter_display_name': 'Sarah',
  'custody_type': 'WITH_SECURITY',
};

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

http.Response _error(int status, String code, String message) => _json({
  'error': {'code': code, 'message': message, 'details': null},
}, status);

Future<LocalStore> _store([Map<String, Object> initial = const {}]) async {
  SharedPreferences.setMockInitialValues(initial);
  return LocalStore.open();
}

void main() {
  group('ApiClient', () {
    test('sends bearer token and builds the versioned URL', () async {
      late http.Request seen;
      final api = ApiClient(
        baseUrl: 'http://host:8000/',
        httpClient: MockClient((request) async {
          seen = request;
          return _json({'ok': true});
        }),
      )..setToken('abc');

      await api.get('/reports', query: {'q': 'wallet', 'type': null});

      expect(seen.url.toString(), 'http://host:8000/api/v1/reports?q=wallet');
      expect(seen.headers['Authorization'], 'Bearer abc');
    });

    test('maps the standard error body to ApiException', () async {
      final api = ApiClient(
        baseUrl: 'http://host',
        httpClient: MockClient(
          (_) async => _error(409, 'CONFLICT', 'You already have a claim'),
        ),
      );
      await expectLater(
        api.post('/x'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.code, 'code', 'CONFLICT')
              .having((e) => e.message, 'message', 'You already have a claim')
              .having((e) => e.statusCode, 'status', 409),
        ),
      );
    });

    test('turns FastAPI validation details into a readable message', () async {
      final api = ApiClient(
        baseUrl: 'http://host',
        httpClient: MockClient(
          (_) async => _json({
            'error': {
              'code': 'VALIDATION_ERROR',
              'message': 'Request validation failed',
              'details': [
                {
                  'loc': ['body', 'password'],
                  'msg': 'Value error, Password must contain a letter and a number',
                },
              ],
            },
          }, 422),
        ),
      );
      await expectLater(
        api.post('/x'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'Password: Password must contain a letter and a number',
          ),
        ),
      );
    });

    test(
      '401 fires onUnauthorized; network failure is an ApiException',
      () async {
        var unauthorized = 0;
        final api = ApiClient(
          baseUrl: 'http://host',
          httpClient: MockClient((request) async {
            if (request.url.path.endsWith('/boom')) {
              throw http.ClientException('down');
            }
            return _error(401, 'UNAUTHORIZED', 'Authentication required');
          }),
        )..onUnauthorized = () => unauthorized++;

        await expectLater(api.get('/me'), throwsA(isA<ApiException>()));
        expect(unauthorized, 1);
        await expectLater(
          api.get('/boom'),
          throwsA(
            isA<ApiException>().having((e) => e.isNetwork, 'network', true),
          ),
        );
      },
    );

    test('mediaUrl prefixes server-relative paths', () {
      final api = ApiClient(baseUrl: 'http://host:8000');
      expect(api.mediaUrl('/media/a.jpg'), 'http://host:8000/media/a.jpg');
      expect(api.mediaUrl('https://cdn/x.png'), 'https://cdn/x.png');
      expect(api.mediaUrl(null), isNull);
    });
  });

  test('ReportItem.fromApi maps the backend report', () {
    final item = ReportItem.fromApi(
      _report,
      resolveMedia: (p) => 'http://host$p',
    );
    expect(item.id, '7');
    expect(item.type, ItemReportType.found);
    expect(item.categoryName, 'Wallet');
    expect(item.categoryId, 2);
    expect(item.locationName, 'Library');
    expect(item.locationDetail, 'Ground floor');
    expect(item.locationId, 3);
    expect(item.imageUrl, 'http://host/media/a.jpg');
    expect(item.reporterName, 'Sarah');
    expect(item.custodyLocation, 'With Campus Security');
    expect(item.status, ItemReportStatus.open);
  });

  group('AuthController', () {
    test('login stores the token and loads the user', () async {
      final store = await _store();
      final api = ApiClient(
        baseUrl: 'http://host',
        httpClient: MockClient((request) async {
          if (request.url.path.endsWith('/auth/login')) {
            expect(jsonDecode(request.body)['email'], 'a@b.edu');
            return _json({'access_token': 'tok', 'token_type': 'bearer'});
          }
          expect(request.headers['Authorization'], 'Bearer tok');
          return _json({'id': 5, 'name': 'Ash', 'email': 'a@b.edu'});
        }),
      );
      final auth = AuthController(
        repository: AuthRepository(api),
        api: api,
        store: store,
      );

      expect(await auth.login('a@b.edu', 'Password123'), isTrue);
      expect(auth.status, AuthStatus.signedIn);
      expect(auth.user!.name, 'Ash');
      expect(store.token, 'tok');

      await auth.logout();
      expect(auth.status, AuthStatus.signedOut);
      expect(store.token, isNull);
      expect(api.token, isNull);
    });

    test('bad credentials surface the server message', () async {
      final store = await _store();
      final api = ApiClient(
        baseUrl: 'http://host',
        httpClient: MockClient(
          (_) async => _error(401, 'UNAUTHORIZED', 'Invalid credentials'),
        ),
      );
      final auth = AuthController(
        repository: AuthRepository(api),
        api: api,
        store: store,
      );
      expect(await auth.login('a@b.edu', 'nope'), isFalse);
      expect(auth.error, 'Invalid credentials');
      expect(auth.status, AuthStatus.unknown);
    });

    test('restore drops a token the server rejects', () async {
      final store = await _store({'auth_token': 'stale'});
      final api = ApiClient(
        baseUrl: 'http://host',
        httpClient: MockClient(
          (_) async => _error(401, 'UNAUTHORIZED', 'Authentication required'),
        ),
      );
      final auth = AuthController(
        repository: AuthRepository(api),
        api: api,
        store: store,
      );
      await auth.restore();
      expect(auth.status, AuthStatus.signedOut);
      expect(store.token, isNull);
    });

    test('register then signs in', () async {
      final store = await _store();
      final paths = <String>[];
      final api = ApiClient(
        baseUrl: 'http://host',
        httpClient: MockClient((request) async {
          paths.add(request.url.path);
          if (request.url.path.endsWith('/auth/register')) {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            expect(body['student_id'], '2021-1');
            return _json({'id': 1}, 201);
          }
          if (request.url.path.endsWith('/auth/login')) {
            return _json({'access_token': 'tok'});
          }
          return _json({'id': 1, 'name': 'New', 'email': 'n@b.edu'});
        }),
      );
      final auth = AuthController(
        repository: AuthRepository(api),
        api: api,
        store: store,
      );
      final ok = await auth.register(
        name: 'New',
        email: 'n@b.edu',
        password: 'Password123',
        studentId: '2021-1',
      );
      expect(ok, isTrue);
      expect(paths, [
        '/api/v1/auth/register',
        '/api/v1/auth/login',
        '/api/v1/auth/me',
      ]);
    });
  });

  group('ApiHomeRepository', () {
    ApiHomeRepository build(
      LocalStore store,
      Future<http.Response> Function(http.Request) handler,
    ) => ApiHomeRepository(
      api: ApiClient(baseUrl: 'http://host', httpClient: MockClient(handler)),
      store: store,
      userId: '5',
    );

    test('getReports sends filters and maps items with claim state', () async {
      final store = await _store();
      final repo = build(store, (request) async {
        final path = request.url.path;
        if (path.endsWith('/categories')) {
          return _json([
            {'id': 2, 'name': 'Wallet'},
          ]);
        }
        if (path.endsWith('/claims/mine')) {
          return _json([
            {'report_id': 7, 'status': 'PENDING'},
          ]);
        }
        expect(request.url.queryParameters['type'], 'FOUND');
        expect(request.url.queryParameters['category_id'], '2');
        expect(request.url.queryParameters['q'], 'black');
        return _json({
          'items': [_report],
          'total': 1,
          'page': 1,
          'page_size': 100,
        });
      });

      final items = await repo.getReports(
        type: ItemReportType.found,
        category: 'Wallet',
        searchQuery: 'black',
      );
      expect(items.single.title, 'Black wallet');
      expect(items.single.isClaimed, isTrue);
    });

    test('fromApi reads the post time and whether the report is mine', () {
      final mine = ReportItem.fromApi({..._report, 'is_mine': true});
      final theirs = ReportItem.fromApi(_report);
      expect(mine.isMine, isTrue);
      expect(theirs.isMine, isFalse);
      expect(mine.createdAt, DateTime.utc(2026, 11, 1, 10).toLocal());
      expect(mine.postedAt, mine.createdAt);
    });

    test('createReport uploads a picked photo as multipart', () async {
      final store = await _store();
      final dir = Directory.systemTemp.createTempSync('photo');
      addTearDown(() => dir.deleteSync(recursive: true));
      final photo = File('${dir.path}/pic.png')..writeAsBytesSync([1, 2, 3, 4]);
      final calls = <String>[];
      late http.Request upload;
      final repo = build(store, (request) async {
        calls.add('${request.method} ${request.url.path}');
        if (request.url.path.endsWith('/image')) {
          upload = request;
          return _json(_report);
        }
        return _json({..._report, 'image_url': null}, 201);
      });
      final created = await repo.createReport(
        ReportItem(
          id: 'tmp',
          type: ItemReportType.lost,
          title: 'Black wallet',
          categoryName: 'Wallet',
          categoryId: 2,
          description: 'Near the library',
          locationName: 'Library',
          locationId: 3,
          eventDate: DateTime(2026, 11, 1),
          status: ItemReportStatus.open,
          imageUrl: photo.path,
        ),
      );
      expect(calls, ['POST /api/v1/reports', 'POST /api/v1/reports/7/image']);
      expect(upload.headers['content-type'], startsWith('multipart/form-data'));
      expect(upload.body, contains('name="image"'));
      expect(upload.body, contains('image/png'));
      expect(created.imageUrl, isNotNull);
    });

    test('a failed photo upload still returns the published report', () async {
      final store = await _store();
      final dir = Directory.systemTemp.createTempSync('photo');
      addTearDown(() => dir.deleteSync(recursive: true));
      final photo = File('${dir.path}/pic.jpg')..writeAsBytesSync([1, 2, 3]);
      final repo = build(store, (request) async {
        if (request.url.path.endsWith('/image')) {
          return _error(422, 'VALIDATION_ERROR', 'Image too large');
        }
        return _json({..._report, 'image_url': null}, 201);
      });
      final created = await repo.createReport(
        ReportItem(
          id: 'tmp',
          type: ItemReportType.lost,
          title: 'Black wallet',
          categoryName: 'Wallet',
          categoryId: 2,
          description: 'Near the library',
          locationName: 'Library',
          locationId: 3,
          eventDate: DateTime(2026, 11, 1),
          status: ItemReportStatus.open,
          imageUrl: photo.path,
        ),
      );
      expect(created.title, 'Black wallet');
      expect(created.imageUrl, isNull);
    });

    test('createReport posts ids, date and custody', () async {
      final store = await _store();
      late Map<String, dynamic> sent;
      final repo = build(store, (request) async {
        sent = jsonDecode(request.body) as Map<String, dynamic>;
        return _json(_report, 201);
      });
      await repo.createReport(
        ReportItem(
          id: 'tmp',
          type: ItemReportType.found,
          title: 'Black wallet',
          categoryName: 'Wallet',
          categoryId: 2,
          description: 'Near the library',
          locationName: 'Library',
          locationId: 3,
          eventDate: DateTime(2026, 11, 1, 23, 30),
          status: ItemReportStatus.open,
          custodyType: 'WITH_SECURITY',
        ),
      );
      expect(sent, {
        'type': 'FOUND',
        'title': 'Black wallet',
        'description': 'Near the library',
        'category_id': 2,
        'location_id': 3,
        'event_date': '2026-11-01',
        'custody_type': 'WITH_SECURITY',
      });
    });

    test('submitClaim sends evidence with contact line', () async {
      final store = await _store();
      late Map<String, dynamic> sent;
      late String path;
      final repo = build(store, (request) async {
        path = request.url.path;
        sent = jsonDecode(request.body) as Map<String, dynamic>;
        return _json({'id': 1}, 201);
      });
      expect(
        await repo.submitClaim(
          itemId: '7',
          proofDescription: 'Initials A.R.',
          contactInfo: 'a@b.edu',
        ),
        isTrue,
      );
      expect(path, '/api/v1/reports/7/claims');
      expect(sent['evidence_text'], 'Initials A.R.\n\nContact: a@b.edu');
    });

    test('resolving an open report passes through MATCHED', () async {
      final store = await _store();
      final statuses = <String>[];
      final repo = build(store, (request) async {
        final status = jsonDecode(request.body)['status'] as String;
        statuses.add(status);
        if (status == 'RESOLVED' && statuses.length == 1) {
          return _error(422, 'VALIDATION_ERROR', 'Cannot change report status');
        }
        return _json({..._report, 'status': status});
      });
      final result = await repo.updateReportStatus(
        '7',
        ItemReportStatus.resolved,
      );
      expect(statuses, ['RESOLVED', 'MATCHED', 'RESOLVED']);
      expect(result!.status, ItemReportStatus.resolved);
    });

    test(
      'deleteReport closes the report; bookmarks persist per user',
      () async {
        final store = await _store();
        String? body;
        final repo = build(store, (request) async {
          body = request.body;
          return _json({..._report, 'status': 'CLOSED'});
        });
        expect(await repo.deleteReport('7'), isTrue);
        expect(jsonDecode(body!), {'status': 'CLOSED'});

        expect(await repo.toggleBookmark('7'), isTrue);
        expect(store.bookmarks('5'), {'7'});
        expect(await repo.toggleBookmark('7'), isFalse);
        expect(store.bookmarks('5'), isEmpty);
      },
    );

    test('getMyReports hides closed reports', () async {
      final store = await _store();
      final repo = build(store, (request) async {
        expect(request.url.queryParameters['mine'], 'true');
        return _json({
          'items': [
            _report,
            {..._report, 'id': 8, 'status': 'CLOSED'},
          ],
          'total': 2,
          'page': 1,
          'page_size': 100,
        });
      });
      final mine = await repo.getMyReports();
      expect(mine.map((r) => r.id), ['7']);
    });
  });

  group('ApiClaimsRepository', () {
    test('maps claim + report status to the claim pipeline', () async {
      Map<String, dynamic> claim(int id, String status, String reportStatus) =>
          {
            'id': id,
            'report_id': 7,
            'status': status,
            'review_note': status == 'REJECTED' ? 'Does not match' : null,
            'created_at': '2026-11-02T08:00:00Z',
            'report': {..._report, 'status': reportStatus},
          };
      final api = ApiClient(
        baseUrl: 'http://host',
        httpClient: MockClient((request) async {
          if (request.method == 'POST') {
            expect(request.url.path, '/api/v1/claims/3/withdraw');
            return _json({'id': 3, 'status': 'WITHDRAWN'});
          }
          return _json([
            claim(1, 'PENDING', 'OPEN'),
            claim(2, 'APPROVED', 'MATCHED'),
            claim(3, 'APPROVED', 'RESOLVED'),
            claim(4, 'REJECTED', 'OPEN'),
          ]);
        }),
      );
      final repo = ApiClaimsRepository(api: api, bookmarks: () => {});
      final claims = await repo.getMyClaims();
      expect(claims.map((c) => c.status), [
        ClaimStatus.underReview,
        ClaimStatus.approved,
        ClaimStatus.returned,
        ClaimStatus.rejected,
      ]);
      expect(claims.last.reviewerNote, 'Does not match');
      expect(await repo.withdrawClaim('3'), isTrue);
    });
  });
}
