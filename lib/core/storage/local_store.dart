import 'package:shared_preferences/shared_preferences.dart';

/// Small on-device key/value store: the login token, bookmarks, and the
/// profile settings the backend does not keep (phone, notification prefs).
class LocalStore {
  final SharedPreferences _prefs;

  LocalStore(this._prefs);

  static Future<LocalStore> open() async =>
      LocalStore(await SharedPreferences.getInstance());

  static const _tokenKey = 'auth_token';

  String? get token => _prefs.getString(_tokenKey);

  Future<void> saveToken(String token) => _prefs.setString(_tokenKey, token);

  Future<void> clearToken() => _prefs.remove(_tokenKey);

  // Bookmarks are per user so accounts on one device do not mix.
  Set<String> bookmarks(String userId) =>
      (_prefs.getStringList('bookmarks_$userId') ?? const []).toSet();

  Future<void> saveBookmarks(String userId, Set<String> ids) =>
      _prefs.setStringList('bookmarks_$userId', ids.toList());

  String? getString(String key) => _prefs.getString(key);

  bool? getBool(String key) => _prefs.getBool(key);

  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  Future<void> remove(String key) => _prefs.remove(key);
}
