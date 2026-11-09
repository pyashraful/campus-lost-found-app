/// The signed-in campus member.
///
/// Identity fields (name, email, student ID, department) come from the campus
/// directory and are read-only in the app; only contact details and
/// preferences can be edited.
class UserProfile {
  final String id;
  final String name;
  final String email;
  final String role;
  final String department;
  final String studentId;
  final String? phone;
  final String? avatarUrl;
  final DateTime memberSince;
  final bool isVerified;

  // Preferences
  final bool matchAlerts;
  final bool claimUpdates;
  final bool showNameOnReports;
  final bool sharePhoneWithClaimants;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.department,
    required this.studentId,
    this.phone,
    this.avatarUrl,
    required this.memberSince,
    this.isVerified = false,
    this.matchAlerts = true,
    this.claimUpdates = true,
    this.showNameOnReports = true,
    this.sharePhoneWithClaimants = false,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.take(2).map((p) => p.isEmpty ? '' : p[0]).join().toUpperCase();
  }

  UserProfile copyWith({
    String? phone,
    String? avatarUrl,
    bool? matchAlerts,
    bool? claimUpdates,
    bool? showNameOnReports,
    bool? sharePhoneWithClaimants,
  }) {
    return UserProfile(
      id: id,
      name: name,
      email: email,
      role: role,
      department: department,
      studentId: studentId,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      memberSince: memberSince,
      isVerified: isVerified,
      matchAlerts: matchAlerts ?? this.matchAlerts,
      claimUpdates: claimUpdates ?? this.claimUpdates,
      showNameOnReports: showNameOnReports ?? this.showNameOnReports,
      sharePhoneWithClaimants:
          sharePhoneWithClaimants ?? this.sharePhoneWithClaimants,
    );
  }
}
