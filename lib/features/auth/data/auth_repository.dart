import '../../../core/network/api_client.dart';

/// The signed-in account as returned by `GET /users/me`.
class AuthUser {
  final String id;
  final String name;
  final String email;

  /// USER, MODERATOR or ADMIN (the server enforces what each may do).
  final String role;

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'USER',
  });

  bool get isStaff => role == 'MODERATOR' || role == 'ADMIN';
  bool get isAdmin => role == 'ADMIN';

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'].toString(),
    name: json['name'] as String,
    email: json['email'] as String,
    role: (json['role'] ?? 'USER').toString(),
  );
}

class AuthRepository {
  final ApiClient api;

  AuthRepository(this.api);

  /// Returns the access token.
  Future<String> login({
    required String email,
    required String password,
  }) async {
    final json = await api.post(
      '/auth/login',
      body: {'email': email, 'password': password},
    ) as Map<String, dynamic>;
    return json['access_token'] as String;
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    String? studentId,
  }) async {
    await api.post(
      '/auth/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
        if (studentId != null && studentId.isNotEmpty) 'student_id': studentId,
      },
    );
  }

  Future<AuthUser> me() async {
    final json = await api.get('/auth/me') as Map<String, dynamic>;
    return AuthUser.fromJson(json);
  }
}
