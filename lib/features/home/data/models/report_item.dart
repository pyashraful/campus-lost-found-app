import '../../../../core/widgets/status_pill.dart';
export '../../../../core/widgets/status_pill.dart'
    show ItemReportType, ItemReportStatus;

class ReportItem {
  final String id;
  final ItemReportType type;
  final String title;
  final String categoryName;
  final String? description;
  final String locationName;
  final String? locationDetail;
  final DateTime eventDate;

  /// When the report was posted (server time). Older/mock data may not have it.
  final DateTime? createdAt;

  /// True when the signed-in user posted this report (server-provided).
  final bool isMine;
  final ItemReportStatus status;
  final String? imageUrl;
  final String? custodyLocation;
  final String? custodyNote;
  final bool isVerifiedOwner;
  final bool alertSentToOwner;
  final bool hasReward;
  final String? reporterName;
  final String? reporterRole;
  final String? reporterDepartment;
  final String? reporterAvatar;
  final Map<String, String>? attributes;
  final bool isClaimed;
  final bool isBookmarked;

  /// Backend ids / enum, used when creating a report.
  final int? categoryId;
  final int? locationId;
  final String? custodyType;

  const ReportItem({
    required this.id,
    required this.type,
    required this.title,
    required this.categoryName,
    this.description,
    required this.locationName,
    this.locationDetail,
    required this.eventDate,
    this.createdAt,
    this.isMine = false,
    required this.status,
    this.imageUrl,
    this.custodyLocation,
    this.custodyNote,
    this.isVerifiedOwner = false,
    this.alertSentToOwner = false,
    this.hasReward = false,
    this.reporterName,
    this.reporterRole,
    this.reporterDepartment,
    this.reporterAvatar,
    this.attributes,
    this.isClaimed = false,
    this.isBookmarked = false,
    this.categoryId,
    this.locationId,
    this.custodyType,
  });

  /// The moment to show as "posted X ago": the post time, not the date-only
  /// event date (which would read as hours old at midnight).
  DateTime get postedAt => createdAt ?? eventDate;

  ReportItem copyWith({
    String? id,
    ItemReportType? type,
    String? title,
    String? categoryName,
    String? description,
    String? locationName,
    String? locationDetail,
    DateTime? eventDate,
    DateTime? createdAt,
    bool? isMine,
    ItemReportStatus? status,
    String? imageUrl,
    String? custodyLocation,
    String? custodyNote,
    bool? isVerifiedOwner,
    bool? alertSentToOwner,
    bool? hasReward,
    String? reporterName,
    String? reporterRole,
    String? reporterDepartment,
    String? reporterAvatar,
    Map<String, String>? attributes,
    bool? isClaimed,
    bool? isBookmarked,
    int? categoryId,
    int? locationId,
    String? custodyType,
    bool clearImage = false,
  }) {
    return ReportItem(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      categoryName: categoryName ?? this.categoryName,
      description: description ?? this.description,
      locationName: locationName ?? this.locationName,
      locationDetail: locationDetail ?? this.locationDetail,
      eventDate: eventDate ?? this.eventDate,
      createdAt: createdAt ?? this.createdAt,
      isMine: isMine ?? this.isMine,
      status: status ?? this.status,
      imageUrl: clearImage ? null : (imageUrl ?? this.imageUrl),
      custodyLocation: custodyLocation ?? this.custodyLocation,
      custodyNote: custodyNote ?? this.custodyNote,
      isVerifiedOwner: isVerifiedOwner ?? this.isVerifiedOwner,
      alertSentToOwner: alertSentToOwner ?? this.alertSentToOwner,
      hasReward: hasReward ?? this.hasReward,
      reporterName: reporterName ?? this.reporterName,
      reporterRole: reporterRole ?? this.reporterRole,
      reporterDepartment: reporterDepartment ?? this.reporterDepartment,
      reporterAvatar: reporterAvatar ?? this.reporterAvatar,
      attributes: attributes ?? this.attributes,
      isClaimed: isClaimed ?? this.isClaimed,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      categoryId: categoryId ?? this.categoryId,
      locationId: locationId ?? this.locationId,
      custodyType: custodyType ?? this.custodyType,
    );
  }

  /// Builds an item from the backend's `ReportPublic` / `ReportOwner` JSON.
  ///
  /// [resolveMedia] turns the server-relative `image_url` into a full URL.
  factory ReportItem.fromApi(
    Map<String, dynamic> json, {
    String? Function(String?)? resolveMedia,
    bool isClaimed = false,
    bool isBookmarked = false,
  }) {
    final category = json['category'] as Map<String, dynamic>?;
    final location = json['location'] as Map<String, dynamic>?;
    final custody = json['custody_type'] as String?;
    final imageUrl = json['image_url'] as String?;
    return ReportItem(
      id: json['id'].toString(),
      type: json['type'] == 'LOST' ? ItemReportType.lost : ItemReportType.found,
      title: json['title'] as String? ?? 'Untitled item',
      categoryName: category?['name'] as String? ?? 'Other',
      categoryId: category?['id'] as int?,
      description: json['description'] as String?,
      locationName: location?['building'] as String? ?? 'Campus',
      locationDetail: location?['area'] as String?,
      locationId: location?['id'] as int?,
      eventDate:
          DateTime.tryParse(json['event_date']?.toString() ?? '') ??
          DateTime.now(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '')
          ?.toLocal(),
      isMine: json['is_mine'] == true,
      status: _parseStatus(json['status']?.toString()),
      imageUrl: resolveMedia != null ? resolveMedia(imageUrl) : imageUrl,
      reporterName: json['reporter_display_name'] as String?,
      custodyType: custody,
      custodyLocation: _custodyLabel(custody),
      isClaimed: isClaimed,
      isBookmarked: isBookmarked,
    );
  }

  static String? _custodyLabel(String? custody) {
    switch (custody) {
      case 'WITH_FINDER':
        return 'Held by the finder';
      case 'HANDED_TO_STAFF':
        return 'Handed to campus staff';
      case 'WITH_SECURITY':
        return 'With Campus Security';
      default:
        return null;
    }
  }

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
      locationDetail: json['location_detail'] as String?,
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
      reporterRole: json['reporter_role'] as String?,
      reporterDepartment: json['reporter_department'] as String?,
      reporterAvatar: json['reporter_avatar'] as String?,
      attributes: (json['attributes'] as Map<String, dynamic>?)?.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
      isClaimed: json['is_claimed'] as bool? ?? false,
      isBookmarked: json['is_bookmarked'] as bool? ?? false,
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
      'location_detail': locationDetail,
      'event_date': eventDate.toIso8601String(),
      'status': status.name.toUpperCase(),
      'image_url': imageUrl,
      'custody_location': custodyLocation,
      'custody_note': custodyNote,
      'is_verified_owner': isVerifiedOwner,
      'alert_sent_to_owner': alertSentToOwner,
      'has_reward': hasReward,
      'reporter_name': reporterName,
      'reporter_role': reporterRole,
      'reporter_department': reporterDepartment,
      'reporter_avatar': reporterAvatar,
      'attributes': attributes,
      'is_claimed': isClaimed,
      'is_bookmarked': isBookmarked,
    };
  }
}
