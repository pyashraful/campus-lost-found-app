import '../../../../core/widgets/status_pill.dart';

class ReportItem {
  final String id;
  final ItemReportType type;
  final String title;
  final String categoryName;
  final String? description;
  final String locationName;
  final DateTime eventDate;
  final ItemReportStatus status;
  final String? imageUrl;
  final String? custodyLocation;
  final String? custodyNote;
  final bool isVerifiedOwner;
  final bool alertSentToOwner;
  final bool hasReward;
  final String? reporterName;

  const ReportItem({
    required this.id,
    required this.type,
    required this.title,
    required this.categoryName,
    this.description,
    required this.locationName,
    required this.eventDate,
    required this.status,
    this.imageUrl,
    this.custodyLocation,
    this.custodyNote,
    this.isVerifiedOwner = false,
    this.alertSentToOwner = false,
    this.hasReward = false,
    this.reporterName,
  });

  factory ReportItem.fromJson(Map<String, dynamic> json) {
    return ReportItem(
      id: json['id']?.toString() ?? '',
      type: (json['type']?.toString().toUpperCase() == 'LOST')
          ? ItemReportType.lost
          : ItemReportType.found,
      title: json['title'] as String? ?? 'Untitled Item',
      categoryName: json['category'] as String? ?? 'General',
      description: json['description'] as String?,
      locationName: json['location'] as String? ?? 'Campus',
      eventDate: json['event_date'] != null
          ? DateTime.tryParse(json['event_date'].toString()) ?? DateTime.now()
          : DateTime.now(),
      status: _parseStatus(json['status']?.toString()),
      imageUrl: json['image_url'] as String?,
      custodyLocation: json['custody_location'] as String?,
      custodyNote: json['custody_note'] as String?,
      isVerifiedOwner: json['is_verified_owner'] as bool? ?? false,
      alertSentToOwner: json['alert_sent_to_owner'] as bool? ?? false,
      hasReward: json['has_reward'] as bool? ?? false,
      reporterName: json['reporter_name'] as String?,
    );
  }

  static ItemReportStatus _parseStatus(String? statusStr) {
    switch (statusStr?.toUpperCase()) {
      case 'MATCHED':
        return ItemReportStatus.matched;
      case 'RESOLVED':
        return ItemReportStatus.resolved;
      case 'CLOSED':
        return ItemReportStatus.closed;
      default:
        return ItemReportStatus.open;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type == ItemReportType.lost ? 'LOST' : 'FOUND',
      'title': title,
      'category': categoryName,
      'description': description,
      'location': locationName,
      'event_date': eventDate.toIso8601String(),
      'status': status.name.toUpperCase(),
      'image_url': imageUrl,
      'custody_location': custodyLocation,
      'custody_note': custodyNote,
      'is_verified_owner': isVerifiedOwner,
      'alert_sent_to_owner': alertSentToOwner,
      'has_reward': hasReward,
      'reporter_name': reporterName,
    };
  }
}
