import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/storage/local_store.dart';
import '../data/auth_repository.dart';

enum AuthStatus { unknown, signedOut, signedIn }

/// Owns the login session: restores a saved token on launch, signs in/up and
/// out, and drops back to signed-out if the server rejects the token.
class AuthController extends ChangeNotifier {
  final AuthRepository repository;
  final ApiClient api;
  final LocalStore store;

  AuthController({
    required this.repository,
    required this.api,
    required this.store,
  }) {
    api.onUnauthorized = _onUnauthorized;
  }

  AuthStatus _status = AuthStatus.unknown;
  AuthStatus get status => _status;

  AuthUser? _user;
  AuthUser? get user => _user;

  bool _isBusy = false;
  bool get isBusy => _isBusy;

  String? _error;
  String? get error => _error;

  /// Called once at startup.
  Future<void> restore() async {
    final saved = store.token;
    if (saved == null) {
      _status = AuthStatus.signedOut;
      notifyListeners();
      return;
    }
    api.setToken(saved);
    try {
      _user = await repository.me();
      _status = AuthStatus.signedIn;
    } on ApiException catch (e) {
      // Only a rejected token ends the session; if the server is simply
      // unreachable we still cannot show data, so fall back to login.
      if (e.isUnauthorized) await store.clearToken();
      api.setToken(null);
      _status = AuthStatus.signedOut;
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) => _run(() async {
    final token = await repository.login(email: email, password: password);
    await _startSession(token);
  });

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String? studentId,
  }) => _run(() async {
    await repository.register(
      name: name,
      email: email,
      password: password,
      studentId: studentId,
    );
    final token = await repository.login(email: email, password: password);
    await _startSession(token);
  });

  Future<void> logout() async {
    await store.clearToken();
    api.setToken(null);
    _user = null;
    _status = AuthStatus.signedOut;
    notifyListeners();
  }

  Future<void> _startSession(String token) async {
    api.setToken(token);
    _user = await repository.me();
    await store.saveToken(token);
    _status = AuthStatus.signedIn;
  }

  Future<bool> _run(Future<void> Function() action) async {
    _isBusy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on ApiException catch (e) {
      api.setToken(null);
      _error = e.message;
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  void _onUnauthorized() {
    if (_status != AuthStatus.signedIn) return;
    logout();
  }
}
