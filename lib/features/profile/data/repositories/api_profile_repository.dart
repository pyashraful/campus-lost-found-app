import '../../../../core/network/api_client.dart';
import '../../../../core/storage/local_store.dart';
import '../models/user_profile.dart';
import 'profile_repository.dart';

/// Identity comes from `GET /users/me`. The backend has no phone number or
/// notification/privacy preferences, so those live on the device.
class ApiProfileRepository implements ProfileRepository {
  final ApiClient api;
  final LocalStore store;

  ApiProfileRepository({required this.api, required this.store});

  String _key(String userId, String field) => 'profile_${userId}_$field';

  @override
  Future<UserProfile> getProfile() async {
    final json = await api.get('/users/me') as Map<String, dynamic>;
    final id = json['id'].toString();
    final role = switch (json['role']) {
      'ADMIN' => 'Administrator',
      'MODERATOR' => 'Moderator',
      _ => 'Student',
    };
    return UserProfile(
      id: id,
      name: json['name'] as String,
      email: json['email'] as String,
      role: role,
      department: 'Campus member',
      studentId: (json['student_id'] as String?) ?? 'Not provided',
      memberSince: DateTime.parse(json['created_at'] as String).toLocal(),
      isVerified: json['account_status'] == 'ACTIVE',
      phone: store.getString(_key(id, 'phone')),
      matchAlerts: store.getBool(_key(id, 'matchAlerts')) ?? true,
      claimUpdates: store.getBool(_key(id, 'claimUpdates')) ?? true,
      showNameOnReports: store.getBool(_key(id, 'showName')) ?? true,
      sharePhoneWithClaimants: store.getBool(_key(id, 'sharePhone')) ?? false,
    );
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    final id = profile.id;
    final phone = profile.phone;
    if (phone == null || phone.isEmpty) {
      await store.remove(_key(id, 'phone'));
    } else {
      await store.setString(_key(id, 'phone'), phone);
    }
    await store.setBool(_key(id, 'matchAlerts'), profile.matchAlerts);
    await store.setBool(_key(id, 'claimUpdates'), profile.claimUpdates);
    await store.setBool(_key(id, 'showName'), profile.showNameOnReports);
    await store.setBool(
      _key(id, 'sharePhone'),
      profile.sharePhoneWithClaimants,
    );
    return profile;
  }
}
