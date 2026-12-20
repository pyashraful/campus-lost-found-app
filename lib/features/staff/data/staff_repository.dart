import '../../../core/network/api_client.dart';

class StaffStats {
  final int openReports;
  final int matchedReports;
  final int resolvedReports;
  final int pendingClaims;
  final int flaggedReports;
  final int hiddenReports;
  final int users;
  final int suspendedUsers;

  const StaffStats({
    required this.openReports,
    required this.matchedReports,
    required this.resolvedReports,
    required this.pendingClaims,
    required this.flaggedReports,
    required this.hiddenReports,
    required this.users,
    required this.suspendedUsers,
  });

  factory StaffStats.fromJson(Map<String, dynamic> j) => StaffStats(
    openReports: j['open_reports'] as int,
    matchedReports: j['matched_reports'] as int,
    resolvedReports: j['resolved_reports'] as int,
    pendingClaims: j['pending_claims'] as int,
    flaggedReports: j['flagged_reports'] as int,
    hiddenReports: j['hidden_reports'] as int,
    users: j['users'] as int,
    suspendedUsers: j['suspended_users'] as int,
  );
}

class StaffClaim {
  final String id;
  final String reportId;
  final String reportTitle;
  final String claimantName;
  final String evidence;
  final DateTime createdAt;

  const StaffClaim({
    required this.id,
    required this.reportId,
    required this.reportTitle,
    required this.claimantName,
    required this.evidence,
    required this.createdAt,
  });

  factory StaffClaim.fromJson(Map<String, dynamic> j) => StaffClaim(
    id: j['id'].toString(),
    reportId: j['report_id'].toString(),
    reportTitle: j['report_title'].toString(),
    claimantName: j['claimant_name'].toString(),
    evidence: j['evidence_text'].toString(),
    createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
  );
}

class StaffReport {
  final String id;
  final String type;
  final String title;
  final String status;
  final String moderation;
  final String reporterName;

  const StaffReport({
    required this.id,
    required this.type,
    required this.title,
    required this.status,
    required this.moderation,
    required this.reporterName,
  });

  bool get isHidden => moderation == 'HIDDEN';
  bool get isFlagged => moderation == 'FLAGGED';

  factory StaffReport.fromJson(Map<String, dynamic> j) => StaffReport(
    id: j['id'].toString(),
    type: j['type'].toString(),
    title: j['title'].toString(),
    status: j['status'].toString(),
    moderation: j['moderation_status'].toString(),
    reporterName: j['reporter_name'].toString(),
  );
}

class StaffUser {
  final String id;
  final String name;
  final String email;
  final String role;
  final String accountStatus;

  const StaffUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.accountStatus,
  });

  bool get isSuspended => accountStatus == 'SUSPENDED';

  factory StaffUser.fromJson(Map<String, dynamic> j) => StaffUser(
    id: j['id'].toString(),
    name: j['name'].toString(),
    email: j['email'].toString(),
    role: j['role'].toString(),
    accountStatus: j['account_status'].toString(),
  );
}

/// Moderator/admin endpoints. The server enforces the roles; the app only
/// hides screens a user could not use anyway.
class StaffRepository {
  final ApiClient api;

  StaffRepository(this.api);

  Future<StaffStats> stats() async => StaffStats.fromJson(
    await api.get('/admin/stats') as Map<String, dynamic>,
  );

  Future<List<StaffClaim>> pendingClaims() async {
    final json = await api.get('/admin/claims') as List<dynamic>;
    return [
      for (final c in json.cast<Map<String, dynamic>>()) StaffClaim.fromJson(c),
    ];
  }

  Future<List<StaffReport>> reports({String? moderation, String? query}) async {
    final json = await api.get(
      '/admin/reports',
      query: {'moderation_status': moderation, 'q': query},
    ) as List<dynamic>;
    return [
      for (final r in json.cast<Map<String, dynamic>>())
        StaffReport.fromJson(r),
    ];
  }

  Future<void> moderate(String reportId, String status) => api.patch(
    '/admin/reports/$reportId/moderation',
    body: {'moderation_status': status},
  );

  Future<List<StaffUser>> users({String? query}) async {
    final json =
        await api.get('/admin/users', query: {'q': query}) as List<dynamic>;
    return [
      for (final u in json.cast<Map<String, dynamic>>()) StaffUser.fromJson(u),
    ];
  }

  Future<void> updateUser(String id, {String? role, String? accountStatus}) =>
      api.patch(
        '/admin/users/$id',
        body: {
          if (role != null) 'role': role,
          if (accountStatus != null) 'account_status': accountStatus,
        },
      );
}
