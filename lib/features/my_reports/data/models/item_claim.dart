import '../../../home/data/models/report_item.dart';

/// Where an ownership claim is in the review → handover pipeline.
enum ClaimStatus { underReview, approved, returned, rejected }

/// An ownership claim the signed-in user filed on someone else's FOUND item.
class ItemClaim {
  final String id;
  final ReportItem item;
  final ClaimStatus status;
  final DateTime submittedAt;
  final String? handoverLocation;
  final DateTime? handoverTime;
  final String? reviewerNote;

  const ItemClaim({
    required this.id,
    required this.item,
    required this.status,
    required this.submittedAt,
    this.handoverLocation,
    this.handoverTime,
    this.reviewerNote,
  });

  /// 0 = submitted, 1 = under review, 2 = ready for handover, 3 = returned.
  int get progressStep {
    switch (status) {
      case ClaimStatus.underReview:
      case ClaimStatus.rejected:
        return 1;
      case ClaimStatus.approved:
        return 2;
      case ClaimStatus.returned:
        return 3;
    }
  }
}
