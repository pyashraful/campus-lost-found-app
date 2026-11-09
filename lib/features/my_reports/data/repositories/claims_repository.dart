import '../../../home/data/repositories/home_repository.dart';
import '../models/item_claim.dart';

abstract class ClaimsRepository {
  Future<List<ItemClaim>> getMyClaims();

  Future<bool> withdrawClaim(String claimId);
}

/// Seeds a few claims in different states and also picks up any claim the
/// user files from the item details screen (items marked `isClaimed`).
class MockClaimsRepository implements ClaimsRepository {
  final HomeRepository homeRepository;

  MockClaimsRepository({required this.homeRepository});

  final List<_SeedClaim> _seeds = [
    _SeedClaim(
      id: 'CLM-2041',
      itemId: 'rep-001',
      status: ClaimStatus.approved,
      submittedAt: DateTime.now().subtract(const Duration(hours: 20)),
      handoverLocation: 'Main Library, 2nd Floor Help Desk',
      handoverTime: DateTime.now().add(const Duration(hours: 18)),
    ),
    _SeedClaim(
      id: 'CLM-2057',
      itemId: 'rep-006',
      status: ClaimStatus.underReview,
      submittedAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    _SeedClaim(
      id: 'CLM-1988',
      itemId: 'rep-005',
      status: ClaimStatus.rejected,
      submittedAt: DateTime.now().subtract(const Duration(days: 6)),
      reviewerNote: 'The keychain colour and key count you described did not match the item held at the desk.',
    ),
    _SeedClaim(
      id: 'CLM-1902',
      itemId: 'rep-003',
      status: ClaimStatus.returned,
      submittedAt: DateTime.now().subtract(const Duration(days: 9)),
      handoverLocation: 'Campus Security Office',
      handoverTime: DateTime.now().subtract(const Duration(days: 8)),
    ),
  ];

  final Set<String> _withdrawn = {};

  @override
  Future<List<ItemClaim>> getMyClaims() async {
    final items = await homeRepository.getReports();
    final byId = {for (final item in items) item.id: item};
    final claims = <ItemClaim>[];

    for (final seed in _seeds) {
      final item = byId[seed.itemId];
      if (item == null || _withdrawn.contains(seed.id)) continue;
      claims.add(
        ItemClaim(
          id: seed.id,
          item: item,
          status: seed.status,
          submittedAt: seed.submittedAt,
          handoverLocation: seed.handoverLocation,
          handoverTime: seed.handoverTime,
          reviewerNote: seed.reviewerNote,
        ),
      );
    }

    // Claims filed in this session from the item details screen.
    final seededItemIds = _seeds.map((s) => s.itemId).toSet();
    for (final item in items) {
      final claimId = 'CLM-${item.id}';
      if (!item.isClaimed ||
          seededItemIds.contains(item.id) ||
          _withdrawn.contains(claimId)) {
        continue;
      }
      claims.add(
        ItemClaim(
          id: claimId,
          item: item,
          status: ClaimStatus.underReview,
          submittedAt: DateTime.now(),
        ),
      );
    }

    claims.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return claims;
  }

  @override
  Future<bool> withdrawClaim(String claimId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _withdrawn.add(claimId);
  }
}

class _SeedClaim {
  final String id;
  final String itemId;
  final ClaimStatus status;
  final DateTime submittedAt;
  final String? handoverLocation;
  final DateTime? handoverTime;
  final String? reviewerNote;

  const _SeedClaim({
    required this.id,
    required this.itemId,
    required this.status,
    required this.submittedAt,
    this.handoverLocation,
    this.handoverTime,
    this.reviewerNote,
  });
}
