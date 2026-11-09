import 'package:flutter/foundation.dart';

import '../../data/models/user_profile.dart';
import '../../data/repositories/profile_repository.dart';

class ProfileController extends ChangeNotifier {
  final ProfileRepository repository;

  ProfileController({required this.repository}) {
    load();
  }

  UserProfile? _profile;
  UserProfile? get profile => _profile;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  Future<void> load() async {
    _profile = await repository.getProfile();
    notifyListeners();
  }

  /// Applies [change] to the current profile and saves it. The UI updates
  /// immediately; on failure it rolls back.
  Future<bool> update(UserProfile Function(UserProfile) change) async {
    final current = _profile;
    if (current == null) return false;

    _profile = change(current);
    _isSaving = true;
    notifyListeners();
    try {
      _profile = await repository.updateProfile(_profile!);
      return true;
    } catch (_) {
      _profile = current;
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
