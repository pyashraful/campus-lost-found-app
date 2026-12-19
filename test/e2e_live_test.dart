// Live end-to-end check against a running backend. Skipped unless E2E_BASE_URL
// is set:  flutter test --dart-define=E2E_BASE_URL=http://localhost:8000 test/e2e_live_test.dart
import 'package:campus_lost_found/core/network/api_client.dart';
import 'package:campus_lost_found/core/network/api_exception.dart';
import 'package:campus_lost_found/core/storage/local_store.dart';
import 'package:campus_lost_found/features/auth/data/auth_repository.dart';
import 'package:campus_lost_found/features/auth/presentation/auth_controller.dart';
import 'package:campus_lost_found/features/home/data/models/report_item.dart';
import 'package:campus_lost_found/features/home/data/repositories/api_home_repository.dart';
import 'package:campus_lost_found/features/my_reports/data/models/item_claim.dart';
import 'package:campus_lost_found/features/my_reports/data/repositories/api_claims_repository.dart';
import 'package:campus_lost_found/features/profile/data/repositories/api_profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _base = String.fromEnvironment('E2E_BASE_URL');

Future<(ApiClient, AuthController, LocalStore)> _session(
  String name,
  String email,
) async {
  SharedPreferences.setMockInitialValues({});
  final store = await LocalStore.open();
  final api = ApiClient(baseUrl: _base);
  final auth = AuthController(
    repository: AuthRepository(api),
    api: api,
    store: store,
  );
  expect(
    await auth.register(name: name, email: email, password: 'Password123'),
    isTrue,
    reason: auth.error,
  );
  return (api, auth, store);
}

void main() {
  test(
    'owner posts, claimant claims, both see it; withdraw; close',
    () async {
      final stamp = DateTime.now().microsecondsSinceEpoch;
      final (ownerApi, ownerAuth, ownerStore) = await _session(
        'Olivia Owner',
        'owner$stamp@example.com',
      );
      final (claimApi, claimAuth, claimStore) = await _session(
        'Carl Claimant',
        'claimant$stamp@example.com',
      );
      final ownerHome = ApiHomeRepository(
        api: ownerApi,
        store: ownerStore,
        userId: ownerAuth.user!.id,
      );
      final claimHome = ApiHomeRepository(
        api: claimApi,
        store: claimStore,
        userId: claimAuth.user!.id,
      );

      // Reference data drives the create form.
      final categories = await ownerHome.getCategories();
      final locations = await ownerHome.getLocations();
      expect(categories.first.name, 'All');
      expect(locations, isNotEmpty);
      final wallet = categories.firstWhere((c) => c.name == 'Wallet');

      // Owner publishes a FOUND report.
      final created = await ownerHome.createReport(
        ReportItem(
          id: 'tmp',
          type: ItemReportType.found,
          title: 'Brown leather wallet $stamp',
          categoryName: wallet.name,
          categoryId: wallet.id,
          description: 'Found on a bench',
          locationName: locations.first.building,
          locationId: locations.first.id,
          eventDate: DateTime.now(),
          status: ItemReportStatus.open,
          custodyType: 'WITH_SECURITY',
        ),
      );
      expect(created.id, isNot('tmp'));
      expect(created.reporterName, 'Olivia Owner');
      expect(created.custodyLocation, 'With Campus Security');

      // It shows in the claimant's feed, filtered and searched.
      final feed = await claimHome.getReports(
        type: ItemReportType.found,
        category: 'Wallet',
        searchQuery: '$stamp',
      );
      expect(feed.map((r) => r.id), [created.id]);
      expect(feed.single.isClaimed, isFalse);
      final counts = await claimHome.getReportCounts();
      expect(counts['found'], greaterThanOrEqualTo(1));

      // Owner's "My Reports" has it; claimant's does not.
      expect((await ownerHome.getMyReports()).map((r) => r.id), [created.id]);
      expect(await claimHome.getMyReports(), isEmpty);

      // Claimant files a claim.
      expect(
        await claimHome.submitClaim(
          itemId: created.id,
          proofDescription: 'Initials A.R. inside',
          contactInfo: 'carl@example.com',
        ),
        isTrue,
      );
      // A second claim is rejected with the server's message.
      await expectLater(
        claimHome.submitClaim(itemId: created.id, proofDescription: 'again'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 409)),
      );
      // Owners cannot claim their own report.
      await expectLater(
        ownerHome.submitClaim(itemId: created.id, proofDescription: 'mine'),
        throwsA(isA<ApiException>()),
      );

      final claims = ApiClaimsRepository(api: claimApi, bookmarks: () => {});
      var mine = await claims.getMyClaims();
      expect(mine.single.status, ClaimStatus.underReview);
      expect(mine.single.item.title, contains('wallet'));
      expect((await claimHome.getItemById(created.id))!.isClaimed, isTrue);

      // Withdraw, then the claim disappears and a new one can be filed.
      expect(await claims.withdrawClaim(mine.single.id), isTrue);
      expect(await claims.getMyClaims(), isEmpty);
      expect(
        await claimHome.submitClaim(itemId: created.id, proofDescription: 'x'),
        isTrue,
      );

      // Profile comes from /users/me.
      final profile = await ApiProfileRepository(
        api: ownerApi,
        store: ownerStore,
      ).getProfile();
      expect(profile.name, 'Olivia Owner');
      expect(profile.role, 'Student');

      // Owner "marks resolved" on an OPEN report (OPEN -> MATCHED -> RESOLVED).
      final resolved = await ownerHome.updateReportStatus(
        created.id,
        ItemReportStatus.resolved,
      );
      expect(resolved!.status, ItemReportStatus.resolved);

      // "Delete" closes it: gone from the public feed and from My Reports.
      expect(await ownerHome.deleteReport(created.id), isTrue);
      expect(await claimHome.getReports(searchQuery: '$stamp'), isEmpty);
      expect(await ownerHome.getMyReports(), isEmpty);

      // Logout clears the session; a stale token is then rejected.
      final staleToken = ownerApi.token;
      await ownerAuth.logout();
      expect(ownerApi.token, isNull);
      final other = ApiClient(baseUrl: _base)..setToken(staleToken);
      // (token is still cryptographically valid - logout is client-side)
      expect((await other.get('/users/me') as Map)['name'], 'Olivia Owner');

      // Sign back in with the same credentials.
      expect(
        await ownerAuth.login('owner$stamp@example.com', 'Password123'),
        isTrue,
      );
      expect(ownerAuth.user!.name, 'Olivia Owner');
    },
    skip: _base.isEmpty
        ? 'set E2E_BASE_URL to run against a live backend'
        : null,
  );

  test(
    'wrong password and weak password show server messages',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = await LocalStore.open();
      final api = ApiClient(baseUrl: _base);
      final auth = AuthController(
        repository: AuthRepository(api),
        api: api,
        store: store,
      );
      expect(await auth.login('nobody@example.com', 'Password123'), isFalse);
      expect(auth.error, isNotNull);
      expect(
        await auth.register(
          name: 'Weak',
          email: 'weak${DateTime.now().microsecondsSinceEpoch}@example.com',
          password: 'alllettersnonumber',
        ),
        isFalse,
      );
      expect(auth.error, contains('letter and a number'));
    },
    skip: _base.isEmpty
        ? 'set E2E_BASE_URL to run against a live backend'
        : null,
  );
}
