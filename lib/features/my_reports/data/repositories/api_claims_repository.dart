import '../../../../core/network/api_client.dart';
import '../../../home/data/models/report_item.dart';
import '../models/item_claim.dart';
import 'claims_repository.dart';

/// Claims the signed-in user filed, from `GET /claims/mine`.
class ApiClaimsRepository implements ClaimsRepository {
  final ApiClient api;
  final Set<String> Function() bookmarks;

  ApiClaimsRepository({required this.api, required this.bookmarks});

  @override
  Future<List<ItemClaim>> getMyClaims() async {
    final json = await api.get('/claims/mine') as List<dynamic>;
    final saved = bookmarks();
    return [for (final c in json.cast<Map<String, dynamic>>()) _map(c, saved)];
  }

  ItemClaim _map(Map<String, dynamic> json, Set<String> saved) {
    final report = json['report'] as Map<String, dynamic>;
    final reportId = report['id'].toString();
    final item = ReportItem.fromApi(
      report,
      resolveMedia: api.mediaUrl,
      isClaimed: true,
      isBookmarked: saved.contains(reportId),
    );
    final ClaimStatus status;
    switch (json['status']) {
      case 'APPROVED':
        // Approval is not proof of handover: it is "returned" only once the
        // owner has completed the handover and the report is resolved.
        status = item.status == ItemReportStatus.resolved
            ? ClaimStatus.returned
            : ClaimStatus.approved;
      case 'REJECTED':
        status = ClaimStatus.rejected;
      default:
        status = ClaimStatus.underReview;
    }
    return ItemClaim(
      id: json['id'].toString(),
      item: item,
      status: status,
      submittedAt: DateTime.parse(json['created_at'] as String).toLocal(),
      reviewerNote: json['review_note'] as String?,
      handoverLocation:
          status == ClaimStatus.approved || status == ClaimStatus.returned
          ? item.custodyLocation
          : null,
    );
  }

  @override
  Future<bool> withdrawClaim(String claimId) async {
    await api.post('/claims/$claimId/withdraw');
    return true;
  }
}
