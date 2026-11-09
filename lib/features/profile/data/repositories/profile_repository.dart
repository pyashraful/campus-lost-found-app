import '../models/user_profile.dart';

abstract class ProfileRepository {
  Future<UserProfile> getProfile();

  Future<UserProfile> updateProfile(UserProfile profile);
}

/// In-memory profile for the demo user (matches the reporter name used on
/// that user's reports in MockHomeRepository).
class MockProfileRepository implements ProfileRepository {
  UserProfile _profile = UserProfile(
    id: 'usr-2025-0142',
    name: 'Ashraful M.',
    email: 'ashraful@university.edu',
    role: 'Student',
    department: 'Computer Science · Class of 2025',
    studentId: '2021-1-60-142',
    phone: '+880 1712-345678',
    avatarUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDBDsEj6Kx97iGO_tSuq3f2BOPFekMfFc61HG2wDdluBd8P8jVWfDeFlHt60fadXTxJJ334JoNOkBm-h4RARHOmC49Xf8X_ibppQ-7SqKI_c5qO2sTXoBTeCZJK7XtvgW6JboJRQrvNlRfBD2ClgM-ZlxtABcqt9Qq49FOYfa_yIhCkssTZhVXCPak629jgcMDEMjho58LH2SRZxkN-W92nTL-7e8Z-JD8t4P0ybJjlw3BSKTRalJlS',
    memberSince: DateTime(2021, 9, 1),
    isVerified: true,
  );

  @override
  Future<UserProfile> getProfile() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return _profile;
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    await Future.delayed(const Duration(milliseconds: 250));
    _profile = profile;
    return _profile;
  }
}
