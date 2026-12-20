import '../../../core/network/api_client.dart';

/// A claim as the report's owner (or staff) sees it.
class ReceivedClaim {
  final String id;
  final String claimantName;
  final String evidence;
  final String status; // PENDING | APPROVED | REJECTED | WITHDRAWN
  final String? note;
  final DateTime createdAt;

  const ReceivedClaim({
    required this.id,
    required this.claimantName,
    required this.evidence,
    required this.status,
    required this.createdAt,
    this.note,
  });

  bool get isPending => status == 'PENDING';
  bool get isApproved => status == 'APPROVED';

  factory ReceivedClaim.fromJson(Map<String, dynamic> json) => ReceivedClaim(
    id: json['id'].toString(),
    claimantName: (json['claimant_name'] ?? 'Student').toString(),
    evidence: (json['evidence_text'] ?? '').toString(),
    status: json['status'].toString(),
    note: json['review_note'] as String?,
    createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
  );
}

/// Finder-side actions: see claims on a report, approve/reject, hand over.
class ReviewRepository {
  final ApiClient api;

  ReviewRepository(this.api);

  Future<List<ReceivedClaim>> claimsFor(String reportId) async {
    final json = await api.get('/reports/$reportId/claims') as List<dynamic>;
    return [
      for (final c in json.cast<Map<String, dynamic>>())
        ReceivedClaim.fromJson(c),
    ];
  }

  /// [note] is the pickup instruction when approving, or the reason when
  /// rejecting; the claimant is shown it.
  Future<void> reviewClaim(
    String claimId, {
    required bool approve,
    String? note,
  }) async {
    final text = note?.trim() ?? '';
    await api.patch(
      '/reports/claims/$claimId',
      body: {
        'status': approve ? 'APPROVED' : 'REJECTED',
        if (text.isNotEmpty) 'review_note': text,
      },
    );
  }

  Future<void> handover(
    String reportId,
    String claimId, {
    String custodyType = 'WITH_FINDER',
  }) async {
    await api.post(
      '/reports/$reportId/handover',
      body: {'claim_id': int.parse(claimId), 'custody_type': custodyType},
    );
  }

  Future<void> flagReport(String reportId) async {
    await api.post('/reports/$reportId/flag');
  }

  /// Tells the owner of a LOST report that you have found their item.
  Future<void> sendFoundNotice(String reportId, String message) async {
    await api.post(
      '/reports/$reportId/found-notice',
      body: {'message': message.trim()},
    );
  }
}
